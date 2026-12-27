#!/usr/bin/env python3
"""Builds the public findings website from findings/findings.json (MH-656).

    python3 scripts/site/build.py [--out _site] [--snapshot-date YYYY-MM-DD] [--commit SHA]

Writes a static site (no server, no build tool): `index.html` with every finding of findings.json as one card,
`style.css`, `app.js` (search and filters in the browser), `findings.json` (the data as published) and `.nojekyll`.
Nothing is added to or taken from the findings: each card is printed from its record, and
an act's domain is its recorded metadata (scripts/corpus/legal_domains.py, MH-955), and an act without one stops the
build. scripts/site/test_site.py checks that the page holds exactly the ids of findings.json. The snapshot date and commit
default to the last commit (`git log -1`); proof and corpus links point at files of that commit on GitHub.
.github/workflows/pages.yml runs this on every push to main and deploys the result to GitHub Pages.
"""
import argparse
import html
import json
import shutil
import subprocess
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(ROOT / "scripts"))
sys.path.insert(0, str(ROOT / "scripts" / "corpus"))
from check_findings import PROOF_PREDICATE  # noqa: E402
from legal_domains import Registry  # noqa: E402

REPO = "https://github.com/mirzaherdic/bih-law-lean"
JURISDICTIONS = {"state": "BiH (state)", "fbih": "Federation of BiH", "rs": "Republika Srpska",
                 "brcko": "Brčko District"}
STATUS = {"certified": "Certified", "candidate": "Candidate", "rejected": "Rejected"}
STATUS_ORDER = ["certified", "candidate", "rejected"]
KINDS = {
    "duty_conflict": ("Duty conflict", "two duties no conduct can honour together"),
    "permission_conflict": ("Permission conflict", "one norm allows what another forbids"),
    "impossible_duty": ("Impossible duty", "a duty some situation in its scope cannot meet"),
    "dead_rule": ("Dead rule", "a rule whose conditions can never hold together"),
    "definition_defect": ("Definition defect", "a definition no meaning satisfies, or several do"),
    "gap": ("Gap", "a situation of the act's own domain no norm gives an outcome for"),
    "inverted_rule": ("Inverted rule", "a rule that works against its stated purpose"),
    "competence": ("Competence", "a body regulating outside its competence"),
    "other": ("Other", "another defect"),
}
SCOPES = {"intra_act": "Within one act", "law_vs_bylaw": "Law vs bylaw", "amendment": "Amendment",
          "law_vs_law": "Law vs law", "entity_vs_state": "Entity vs state",
          "cross_jurisdiction": "Across jurisdictions"}
SCOPE_ORDER = list(SCOPES)
DEFECT_LABELS = {
    "gap": [("domain", "Intended domain"), ("domain_norm", "Declared in"), ("situation", "Situation with no outcome"),
            ("searched", "Provisions read"), ("not_discretion", "Why not silence or a discretion")],
    "dead_rule": [("condition", "Condition no situation meets"), ("rule_norm", "In"),
                  ("why_unsatisfiable", "Why")],
    "impossible_duty": [("duty_norm", "Duty"), ("situation", "Situation in its scope"),
                        ("why_impossible", "Why it cannot be met")],
    "definition_defect": [("term", "Term"), ("definition_norms", "Defined in"), ("failure", "Failure"),
                          ("why", "Why"), ("reading", "Reading it rests on")],
    "inverted_rule": [("purpose", "Stated purpose"), ("purpose_norm", "In"), ("rule_norm", "Rule"),
                      ("situation", "Situation"), ("why_inverted", "Why it works against the purpose")],
}

DISCLAIMER = (
    "<strong>Not legal advice, and not reviewed by a lawyer.</strong> These findings come from an automated research "
    "project. <em>Certified</em> means that a Lean theorem proves the conflict (or the defect) on formal versions of "
    "the cited provisions and that a second formalization, written separately, proves it too; it rests on the "
    "project's reading of the texts and says nothing about how a court or authority would decide. "
    "<em>Candidates</em> are unverified leads and <em>rejected</em> findings are shown with the reason. Many texts "
    "used are unofficial consolidations: check every citation and quote against the official gazette, and have a "
    "qualified lawyer review a finding before relying on it.")


def esc(s) -> str:
    return html.escape(str(s), quote=True)


def where(j: str) -> str:
    return JURISDICTIONS.get(j) or (j.replace("canton:", "Canton ") if j.startswith("canton:") else j)


def jurisdiction_order(j: str) -> tuple:
    keys = list(JURISDICTIONS)
    return (keys.index(j) if j in keys else len(keys), j)


def git(*args: str) -> str:
    try:
        return subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip()
    except (OSError, subprocess.CalledProcessError):
        return ""


def corpus_dirs() -> dict:
    """(jurisdiction, act title) and act title -> corpus directory relative to the repository."""
    out = {}
    for meta in sorted((ROOT / "corpus").glob("*/*/meta.json")):
        try:
            m = json.loads(meta.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            continue
        rel = meta.parent.relative_to(ROOT).as_posix()
        if m.get("title"):
            out[(m.get("jurisdiction"), m["title"])] = rel
            out.setdefault((None, m["title"]), rel)
    return out


def module_path(module: str) -> str:
    return module.replace(".", "/") + ".lean"


def blob(ref: str, path: str) -> str:
    return f"{REPO}/blob/{ref}/{path}"


def tree(ref: str, path: str) -> str:
    return f"{REPO}/tree/{ref}/{path}"


def norm_ref(f: dict, i: int) -> str:
    n = f["norms"][i - 1]
    return f"[{i}] {n['act']}, {n['article']}"


def defect_html(f: dict) -> str:
    defect = f.get("defect")
    if not defect or f["kind"] not in DEFECT_LABELS:
        return ""
    rows = []
    for key, label in DEFECT_LABELS[f["kind"]]:
        if key not in defect:
            continue
        v = defect[key]
        if key.endswith("_norm"):
            v = norm_ref(f, v)
        elif key.endswith("_norms"):
            v = "; ".join(norm_ref(f, i) for i in v)
        elif isinstance(v, list):
            v = "; ".join(v)
        rows.append(f"<dt>{esc(label)}</dt><dd>{esc(v)}</dd>")
    return f'<h4>The claim</h4><dl class="defect">{"".join(rows)}</dl>'


def proof_html(f: dict, ref: str) -> str:
    """What has been proved, with links to the Lean modules at the snapshot commit."""
    lean = f.get("lean") or {}

    def link(module: str, theorem: str) -> str:
        path = module_path(module)
        if (ROOT / path).exists():
            return f'<a href="{esc(blob(ref, path))}"><code>{esc(theorem)}</code></a>'
        return f"<code>{esc(theorem)}</code>"

    if f["status"] == "rejected":
        if lean.get("module"):
            return f"Rejection backed by the Lean theorem {link(lean['module'], lean['theorem'])}."
        return "Rejected by reading (no Lean theorem)."
    if f["kind"] not in PROOF_PREDICATE:
        return "No Lean proof predicate for this kind yet: it can stay a candidate only."
    if not lean.get("module"):
        return "Not formalized yet."
    first = link(lean["module"], lean["theorem"])
    cross = lean.get("cross_check")
    if cross:
        return (f"Proved by {first}; cross-checked by {link(cross['module'], cross['theorem'])} "
                f"(written separately, {esc(cross.get('issue', ''))}).")
    if f["status"] == "certified":
        return f"Proved by {first} (one formalization)."
    second = "BihLaw.Findings." + f["id"].replace("BIH-", "Bih") + "CrossCheck"
    if (ROOT / module_path(second)).exists():
        return (f"Proved once by {first}; the cross-check ({link(second, second)}) did not confirm it as stated, "
                "see the explanation.")
    return f"Proved once by {first}; awaiting its independent cross-check."


def status_label(f: dict) -> str:
    if f["status"] == "candidate" and (f.get("lean") or {}).get("module"):
        return "Candidate · proved once"
    return STATUS[f["status"]]


def norm_html(i: int, n: dict, ref: str, dirs: dict) -> str:
    src = f'<a href="{esc(n["url"])}" rel="noopener">official source</a>' if n.get("url") else ""
    d = dirs.get((n["jurisdiction"], n["act"])) or dirs.get((None, n["act"]))
    text = f'<a href="{esc(tree(ref, d))}">text in the corpus</a>' if d else ""
    links = " · ".join(x for x in (src, text) if x)
    return (f'<li><div class="cite"><span class="num">[{i}]</span> <strong>{esc(n["article"])}</strong>, '
            f'{esc(n["act"])} <span class="muted">({esc(where(n["jurisdiction"]))}, {esc(n["rank"])})</span></div>'
            f'<div class="gazette muted">{esc(n["gazette"])}{" · " + links if links else ""}</div>'
            f'<blockquote lang="bs">{esc(n["quote"])}</blockquote></li>')


def card(f: dict, ref: str, dirs: dict, registry: Registry) -> tuple[str, dict]:
    juris = sorted({n["jurisdiction"] for n in f["norms"]}, key=jurisdiction_order)
    domains = sorted({registry.main_domain(n) for n in f["norms"]}, key=registry.order.index)
    kind_name, kind_def = KINDS.get(f["kind"], (f["kind"], ""))
    facets = {"jurisdiction": juris, "domain": domains, "kind": [f["kind"]], "status": [f["status"]],
              "scope": [f["scope"]]}
    attrs = " ".join(f'data-{k}="{esc("|".join(v))}"' for k, v in facets.items())
    tags = [f'<span class="badge status-{esc(f["status"])}">{esc(status_label(f))}</span>',
            f'<span class="tag" title="{esc(kind_def)}">{esc(kind_name)}</span>',
            f'<span class="tag">{esc(SCOPES.get(f["scope"], f["scope"]))}</span>']
    tags += [f'<span class="tag tag-j">{esc(where(j))}</span>' for j in juris]
    tags += [f'<span class="tag tag-d">{esc(d)}</span>' for d in domains]
    acts = sorted({n["act"] for n in f["norms"]})
    by_act: dict = {}
    for n in f["norms"]:
        arts = by_act.setdefault(n["act"], [])
        if n["article"] not in arts:
            arts.append(n["article"])
    articles = "; ".join(f'{act}: {", ".join(arts)}' for act, arts in by_act.items())
    reason = (f'<p class="reason"><strong>Why rejected:</strong> {esc(f["rejected_reason"])}</p>'
              if f["status"] == "rejected" and f.get("rejected_reason") else "")
    open_terms = ""
    if f.get("open_terms"):
        items = "".join(f'<li><q lang="bs">{esc(t["term"])}</q> ({esc(t["article"])}): decided by '
                        f'{esc(t["decided_by"])}. {esc(t["why"])}</li>' for t in f["open_terms"])
        open_terms = ("<h4>Open terms</h4><p>The proof rests on these human determinations:</p>"
                      f"<ul>{items}</ul>")
    review = ""
    if f.get("legal_review"):
        r = f["legal_review"]
        review = (f'<p class="review"><strong>Legal review:</strong> {esc(r["verdict"])} ({esc(r["reviewer"])}, '
                  f'{esc(r["date"])}): {esc(r["note"])}</p>')
    explanation = f'<h4>Explanation</h4><p class="explanation">{esc(f["explanation"])}</p>'
    if f.get("explanation_bs"):
        explanation += f'<p class="explanation" lang="bs">{esc(f["explanation_bs"])}</p>'
    norms = "".join(norm_html(i, n, ref, dirs) for i, n in enumerate(f["norms"], 1))
    out = (f'<article class="finding" id="{esc(f["id"])}" {attrs} data-found="{esc(f["found_at"])}">'
           f'<header><a class="fid" href="#{esc(f["id"])}">{esc(f["id"])}</a> {" ".join(tags)}</header>'
           f'<h3>{esc(f["title"])}</h3>'
           f'<p class="articles"><strong>Provisions:</strong> {esc(articles)}</p>'
           f'<p class="proof"><strong>Proof:</strong> {proof_html(f, ref)}</p>'
           f'{reason}{review}'
           f'<details><summary>Quotes, sources and explanation</summary>'
           f'<h4>Provisions quoted</h4><ol class="norms">{norms}</ol>'
           f'{defect_html(f)}{explanation}{open_terms}'
           f'<p class="muted small">Found in {esc(f["found_in"])} on {esc(f["found_at"])} · '
           f'Acts: {esc("; ".join(acts))}</p>'
           f'</details></article>')
    return out, facets


def options(name: str, label: str, counts: Counter, order: list, names) -> str:
    keys = sorted(counts, key=lambda k: (order.index(k) if k in order else len(order), k))
    opts = "".join(f'<option value="{esc(k)}">{esc(names(k))} ({counts[k]})</option>' for k in keys)
    return (f'<label class="filter"><span>{esc(label)}</span><select name="{name}" data-facet="{name}">'
            f'<option value="">All</option>{opts}</select></label>')


def render(findings: list[dict], snapshot: str, commit: str) -> str:
    ref = commit or "main"
    dirs = corpus_dirs()
    registry = Registry()
    order = sorted(findings, key=lambda f: (STATUS_ORDER.index(f["status"]) if f["status"] in STATUS_ORDER else 9,
                                            f["id"]))
    cards, counts = [], {k: Counter() for k in ("jurisdiction", "domain", "kind", "status", "scope")}
    for f in order:
        c, facets = card(f, ref, dirs, registry)
        cards.append(c)
        for k, vs in facets.items():
            counts[k].update(vs)
    st = counts["status"]
    filters = "".join([
        options("status", "Status", counts["status"], STATUS_ORDER, lambda k: STATUS.get(k, k)),
        options("jurisdiction", "Jurisdiction", counts["jurisdiction"], list(JURISDICTIONS), where),
        options("domain", "Domain", counts["domain"], registry.order, lambda k: k),
        options("kind", "Type", counts["kind"], list(KINDS), lambda k: KINDS.get(k, (k,))[0]),
        options("scope", "Scope", counts["scope"], SCOPE_ORDER, lambda k: SCOPES.get(k, k)),
    ])
    commit_html = (f' (commit <a href="{esc(REPO)}/commit/{esc(commit)}"><code>{esc(commit[:10])}</code></a>)'
                   if commit else "")
    return f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Contradictions in the legislation of Bosnia and Herzegovina: findings</title>
<meta name="description" content="Searchable findings of conflicts and defects in the laws of Bosnia and Herzegovina, its entities, Brčko District and cantons, with the exact provisions, sources and Lean proofs.">
<link rel="icon" href="data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 16 16%22%3E%3Crect width=%2216%22 height=%2216%22 rx=%223%22 fill=%22%2394651f%22/%3E%3C/svg%3E">
<link rel="stylesheet" href="style.css">
</head>
<body>
<a class="skip" href="#results">Skip to the findings</a>
<header class="site">
<div class="wrap">
<nav class="site-nav" aria-label="Site navigation"><strong>● bih-law-lean</strong><span><a href="#results">Findings</a><a href="{esc(blob(ref, 'docs/method.md'))}">Method</a><a href="findings.json">JSON</a><a href="{esc(REPO)}">GitHub</a></span></nav>
<h1>Making law computable.</h1>
<p class="lede">Conflicts between norms and other defects found in the laws and bylaws of the state, the Federation
of BiH, Republika Srpska, Brčko District and the cantons, each with the exact provisions, quotes, official sources
and, where proved, the Lean theorem.</p>
<section class="metrics" aria-label="Finding statistics">
<div class="metric"><span>Total findings</span><strong>{len(findings):,}</strong></div>
<div class="metric"><span>Certified</span><strong>{st['certified']:,}</strong></div>
<div class="metric"><span>Candidates</span><strong>{st['candidate']:,}</strong></div>
<div class="metric"><span>Rejected</span><strong>{st['rejected']:,}</strong></div>
</section>
<p class="snapshot">Snapshot of <time datetime="{esc(snapshot)}">{esc(snapshot)}</time>{commit_html}:
<strong>{len(findings)}</strong> findings, {st['certified']} certified, {st['candidate']} candidates,
{st['rejected']} rejected. <a href="findings.json" download>Download the data (findings.json)</a> ·
<a href="{esc(REPO)}">Repository</a> · <a href="{esc(blob(ref, 'docs/method.md'))}">Method</a></p>
<div class="disclaimer" role="note">{DISCLAIMER}</div>
</div>
</header>
<main class="wrap">
<form class="controls" id="controls" role="search" onsubmit="return false">
<label class="search"><span>Search</span>
<input type="search" name="q" id="q" placeholder="Words, act, article (čl. 12), BIH-0001…" autocomplete="off"></label>
<div class="filters">{filters}
<label class="filter"><span>Sort</span><select name="sort" id="sort">
<option value="status">Status, then id</option><option value="id">Id</option>
<option value="new">Newest first</option></select></label>
</div>
<div class="bar"><p id="count" aria-live="polite">{len(findings)} of {len(findings)} findings</p>
<button type="reset" id="reset">Clear filters</button></div>
</form>
<p class="nojs muted">Search and filters need JavaScript; without it every finding is listed below.</p>
<section id="results" aria-label="Findings" data-total="{len(findings)}">
{chr(10).join(cards)}
</section>
<p id="empty" class="empty" hidden>No finding matches. <button type="button" id="reset2">Clear filters</button></p>
</main>
<footer class="site"><div class="wrap">
<p>{DISCLAIMER}</p>
<p>Generated from <code>findings/findings.json</code> by <code>scripts/site/build.py</code>
on the snapshot of {esc(snapshot)}. Status, type and scope are those of the record; the domain is the
main legal domain recorded for each cited act (<code>corpus/legal-domains.json</code>). Every finding is listed: nothing is added or left out.</p>
</div></footer>
<script src="app.js"></script>
</body>
</html>
"""


def build(out: Path, snapshot: str, commit: str, findings_path: Path = ROOT / "findings" / "findings.json") -> int:
    raw = findings_path.read_bytes()
    findings = json.loads(raw)
    out.mkdir(parents=True, exist_ok=True)
    (out / "index.html").write_text(render(findings, snapshot, commit), encoding="utf-8")
    for name in ("style.css", "app.js"):
        shutil.copyfile(HERE / "static" / name, out / name)
    (out / "findings.json").write_bytes(raw)
    (out / ".nojekyll").write_text("", encoding="utf-8")
    return len(findings)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--out", default=str(ROOT / "_site"))
    ap.add_argument("--snapshot-date", help="default: the date of the last commit")
    ap.add_argument("--commit", help="default: the last commit")
    a = ap.parse_args()
    commit = a.commit if a.commit is not None else git("rev-parse", "HEAD")
    snapshot = a.snapshot_date or git("log", "-1", "--format=%cs") or "unknown"
    n = build(Path(a.out), snapshot, commit)
    print(f"{a.out}: {n} findings, snapshot {snapshot}, commit {commit[:10] or '-'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
