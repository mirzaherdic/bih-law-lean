#!/usr/bin/env python3
"""Checks the findings (findings/records/) and the Lean sources. Exit 1 with one line per problem.

- every finding has the fields docs/method/findings.md requires, with allowed values;
- ids are unique (BIH-0001, BIH-0002, ...);
- a certified finding names a theorem that exists in its module, and that module is
  imported by BihLaw/Findings.lean; so does any candidate with `lean` set (proven once);
- a certified finding has `lean.cross_check` (module, theorem, issue): a second module written
  blind (docs/method/cross-check.md "Cross-check"), other than `lean.module`;
- a finding whose Lean module uses `OpenTerm` (BihLaw/Defeasible.lean, MH-261) lists each open term in
  `open_terms` (term, article, decided_by, why): its theorem rests on a human determination;
- kinds without a Lean proof predicate (`competence`, `other` and the defect kinds `gap`, `inverted_rule` of
  MH-346) are never `certified` and those defect kinds have no `lean`; `dead_rule` and `impossible_duty` have one
  (`DeadRule`, `ImpossibleDuty` in BihLaw/Defects.lean, MH-357), and so has `definition_defect`
  (`DefinitionUnsatisfiable` or `DefinitionIndeterminate` in BihLaw/Definitions.lean, as `defect.failure` says,
  MH-363); their theorem's statement (and the cross-check's) must conclude it; each defect kind states its claim in `defect`, with the fields its kind needs (the
  intended domain of a gap, the condition of a dead rule, ...), norm indices into `norms` and sub-quotes
  verbatim in the cited norm's quote (docs/method/defects.md "Defects other than conflicts");
- each norm's quote is verbatim in the provision it cites, in the act of corpus/<jurisdiction>/ whose meta.json has
  the norm's `act` as title (MH-371; scripts/corpus/check_norms.py reads the provision and compares); a norm whose act
  is not in corpus/ or whose provision cannot be read needs a `quote_exceptions` entry (norm number, reason);
- `legal_review`, when present (set by a human lawyer only), has reviewer, date, verdict and note;
- no `sorry`, `admit`, new `axiom`, `native_decide` or other proof shortcut anywhere under BihLaw/ (the
  source scan of scripts/audit/scan.py; `python3 scripts/audit/run.py` also audits the built theorems' axioms);
- every findings/lint.json entry (MH-258, MH-259) has the required fields of its category, and its theorem exists in a generated module
  imported by BihLaw/Lint/Generated.lean; the generated Lean files are current (scripts/lint/gen_lean.py).
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.append(str(ROOT / "scripts"))
import findings_store  # noqa: E402
# kind -> the Lean predicate its theorem proves; only these kinds can be `certified` (docs/method/defects.md)
PROOF_PREDICATE = {"duty_conflict": "GenuineConflict", "permission_conflict": "GenuineConflict",
                   "dead_rule": "DeadRule", "impossible_duty": "ImpossibleDuty",  # MH-357
                   "definition_defect": "DefinitionUnsatisfiable or DefinitionIndeterminate"}  # MH-363, by failure
# a definition defect's theorem proves the predicate of its `defect.failure` (BihLaw/Definitions.lean)
FAILURE_PREDICATE = {"unsatisfiable": "DefinitionUnsatisfiable", "indeterminate": "DefinitionIndeterminate"}
# kinds with no proof predicate: `candidate` or `rejected` only (MH-346)
LEGACY_KINDS = {"competence", "other"}
# defect kinds (MH-346): field -> what it must be. "norm": a 1-based index into `norms`; "norms": a non-empty
# list of such indices; "text": a non-empty string; "list": a non-empty list of non-empty strings; a set: one of
# its values. VERBATIM: (field, norm field) pairs whose text must be copied from that norm's quote.
DEFECT_KINDS = {
    "gap": {"domain": "text", "domain_norm": "norm", "situation": "text", "searched": "list",
            "not_discretion": "text"},
    "dead_rule": {"rule_norm": "norm", "condition": "text", "why_unsatisfiable": "text"},
    "impossible_duty": {"duty_norm": "norm", "situation": "text", "why_impossible": "text"},
    "definition_defect": {"term": "text", "definition_norms": "norms",
                          "failure": {"unsatisfiable", "indeterminate"}, "why": "text", "reading": "text"},
    "inverted_rule": {"purpose_norm": "norm", "purpose": "text", "rule_norm": "norm", "situation": "text",
                      "why_inverted": "text"},
}
VERBATIM = {"dead_rule": [("condition", "rule_norm")], "definition_defect": [("term", "definition_norms")],
            "inverted_rule": [("purpose", "purpose_norm")]}
KINDS = set(PROOF_PREDICATE) | LEGACY_KINDS | set(DEFECT_KINDS)
REVIEW_FIELDS = ["reviewer", "date", "verdict", "note"]
REVIEW_VERDICTS = {"agrees", "disagrees", "unsure"}
SCOPES = {"intra_act", "law_vs_bylaw", "law_vs_law", "entity_vs_state", "amendment", "cross_jurisdiction"}
STATUSES = {"certified", "candidate", "rejected"}
NOT_APPLIED = re.compile(r"(?:\(\d+[a-z]*\) )?\(ne primjenjuje se\)")   # what amend.py's not_applied edit leaves of a paragraph
SEVERITIES = {"high", "medium", "low"}
JURISDICTIONS = re.compile(r"^(state|fbih|rs|brcko|canton:[0-9A-Za-zČĆŽŠĐčćžšđ -]+)$")
RANKS = {"constitution", "law", "bylaw"}
NORM_FIELDS = ["jurisdiction", "rank", "act", "gazette", "article", "url", "quote"]
REQUIRED = ["id", "title", "kind", "scope", "status", "severity", "norms", "explanation", "found_in", "found_at"]



def proof_predicate(f: dict) -> str | None:
    """The predicate a defect finding's theorem must conclude, checked by name; None for conflicts (those proved
    before MH-261 state DutyConflict) and for a definition defect whose failure is not one of the two."""
    kind = f.get("kind")
    if kind not in DEFECT_KINDS:
        return None
    if kind == "definition_defect":
        return FAILURE_PREDICATE.get(str((f.get("defect") or {}).get("failure")))
    return PROOF_PREDICATE.get(kind)


def theorem_statement(text: str, short: str) -> str | None:
    """The statement of `theorem short` in Lean source `text` (from the name to `:=`), comments removed."""
    code = re.sub(r"--.*", "", re.sub(r"/-.*?-/", "", text, flags=re.S))
    m = re.search(rf"^\s*theorem\s+{re.escape(short)}\b(.*?):=", code, re.M | re.S)
    return m.group(1) if m else None


def conclusion(statement: str) -> str:
    """What a theorem statement concludes: the text after its last `:` outside brackets (binders come first)."""
    depth, cut = 0, -1
    for i, ch in enumerate(statement):
        if ch in "([{⟨":
            depth += 1
        elif ch in ")]}⟩":
            depth -= 1
        elif ch == ":" and depth == 0:
            cut = i
    return statement[cut + 1:].strip()


def check_theorem(label: str, what: str, ref: dict, imports: set[str], problems: list[str],
                  predicate: str | None = None, negated: bool = False) -> None:
    """`ref` names a module imported by BihLaw/Findings.lean and a theorem declared in it; with `predicate`, the
    theorem concludes it (a defect kind's theorem proves its kind's predicate, not some other fact), and only a
    rejected finding's theorem may conclude its negation (`negated`)."""
    module, theorem = ref.get("module", ""), ref.get("theorem", "")
    if not module or not theorem:
        problems.append(f"{label}: {what} needs module and theorem")
        return
    if not theorem.startswith(module + "."):
        problems.append(f"{label}: {what}.theorem must be in {module}")
    if module not in imports:
        problems.append(f"{label}: {module} is not imported by BihLaw/Findings.lean")
    path = ROOT / (module.replace(".", "/") + ".lean")
    if not path.exists():
        problems.append(f"{label}: {path.relative_to(ROOT)} does not exist")
        return
    short = theorem.split(".")[-1]
    text = path.read_text(encoding="utf8")
    if not re.search(rf"^\s*theorem\s+{re.escape(short)}\b", text, re.M):
        problems.append(f"{label}: no theorem {short} in {path.relative_to(ROOT)}")
    elif predicate:
        goal = conclusion(theorem_statement(text, short) or "")
        if not re.search(rf"\b{predicate}\b", goal):
            problems.append(f"{label}: {what}.theorem {short} must prove {predicate} (docs/method/defects.md)")
        elif goal.startswith("¬") and not negated:
            problems.append(f"{label}: {what}.theorem {short} proves ¬ {predicate}: that rejects the finding")


OPEN_TERM_FIELDS = ["term", "article", "decided_by", "why"]


def check_open_terms(label: str, f: dict, problems: list[str]) -> None:
    """A theorem that takes an `OpenTerm` determination as a hypothesis is not purely formal: the finding says so."""
    terms = f.get("open_terms")
    if terms is not None:
        if not isinstance(terms, list) or not terms:
            problems.append(f"{label}: open_terms must be a non-empty list (or absent)")
            terms = []
        for i, o in enumerate(terms):
            for key in OPEN_TERM_FIELDS:
                if not isinstance(o, dict) or not o.get(key):
                    problems.append(f"{label}: open term {i + 1} is missing {key}")
    lean = f.get("lean") or {}
    modules = [lean.get("module", "")] + [(lean.get("cross_check") or {}).get("module", "")]
    for module in filter(None, modules):
        path = ROOT / (module.replace(".", "/") + ".lean")
        if not path.exists():
            continue
        code = re.sub(r"--.*", "", re.sub(r"/-.*?-/", "", path.read_text(encoding="utf8"), flags=re.S))
        if re.search(r"\bOpenTerm\b", code) and not terms:
            problems.append(f"{label}: {module} uses OpenTerm, so the finding needs open_terms (docs/method/formalizing.md)")


LINT_REQUIRED = ["id", "category", "act", "article", "quote", "target", "evidence", "certainty", "lean", "found_in"]
# fields each category needs besides LINT_REQUIRED (MH-258 references, MH-259 text checks)
LINT_CATEGORIES = {"broken_internal_ref": ["target_act", "target_article"],
                   "ref_to_deleted": ["target_act", "target_article"],
                   "broken_external_ref": ["target_act", "target_article"],
                   "impossible_date": ["date"],
                   "expired_at_publication": ["deadline", "published"],
                   "repeated_word": ["word", "paragraph", "offset"]}


def check_lint(problems: list[str]) -> int:
    path = ROOT / "findings/lint.json"
    if not path.exists():
        return 0
    entries = json.loads(path.read_text(encoding="utf8"))
    index = ROOT / "BihLaw/Lint/Generated.lean"
    imports = set(re.findall(r"^import\s+(\S+)", index.read_text(encoding="utf8"), re.M)) if index.exists() else set()
    seen: set[str] = set()
    for n, e in enumerate(entries):
        label = e.get("id", f"lint #{n}")
        for key in LINT_REQUIRED + LINT_CATEGORIES.get(e.get("category"), []):
            if e.get(key) in ("", None):
                problems.append(f"{label}: missing {key}")
        if not re.fullmatch(r"LINT-\d{5}", str(e.get("id", ""))):
            problems.append(f"{label}: id must look like LINT-00001")
        if e.get("id") in seen:
            problems.append(f"{label}: duplicate id")
        seen.add(e.get("id"))
        if e.get("category") not in LINT_CATEGORIES:
            problems.append(f"{label}: category must be one of {sorted(LINT_CATEGORIES)}")
        if e.get("certainty") not in ("certain", "probable"):
            problems.append(f"{label}: certainty must be certain or probable")
        if not (ROOT / "corpus" / str(e.get("act")) / "articles.jsonl").exists():
            problems.append(f"{label}: corpus/{e.get('act')}/articles.jsonl does not exist")
        else:
            text = " ".join(" ".join(json.loads(line)["paragraphs"]) for line in
                            (ROOT / "corpus" / e["act"] / "articles.jsonl").read_text(encoding="utf8").splitlines()
                            if line.strip() and json.loads(line)["article"] == e.get("article"))
            if not text:
                problems.append(f"{label}: no {e.get('article')} in corpus/{e['act']}")
            elif str(e.get("quote")) not in text:
                problems.append(f"{label}: quote is not verbatim in {e['act']} {e.get('article')}")
        lean = str(e.get("lean", ""))
        module, short = lean.rsplit(".", 1) if "." in lean else ("", lean)
        if module not in imports:
            problems.append(f"{label}: {module or '(no module)'} is not imported by BihLaw/Lint/Generated.lean")
            continue
        mpath = ROOT / (module.replace(".", "/") + ".lean")
        if not mpath.exists() or not re.search(rf"^theorem\s+{re.escape(short)}\b", mpath.read_text(encoding="utf8"), re.M):
            problems.append(f"{label}: no theorem {short} in {mpath.relative_to(ROOT)}")
    sys.path.insert(0, str(ROOT / "scripts" / "lint"))
    import gen_lean
    rendered = gen_lean.render()
    for p, text in rendered.items():
        if not p.exists() or p.read_text(encoding="utf8") != text:
            problems.append(f"{p.relative_to(ROOT)} is stale: run python3 scripts/lint/gen_lean.py")
    for p in sorted(gen_lean.OUT.rglob("*.lean")) if gen_lean.OUT.exists() else []:
        if p not in rendered:
            problems.append(f"{p.relative_to(ROOT)} is not generated from findings/lint.json: run python3 scripts/lint/gen_lean.py")
    return len(entries)


def check_defect(label: str, f: dict, problems: list[str]) -> None:
    """A defect kind states its claim in `defect`: the scope and evidence its kind needs (docs/method/defects.md)."""
    spec = DEFECT_KINDS[f["kind"]]
    norms = f.get("norms") or []
    defect = f.get("defect")
    if not isinstance(defect, dict):
        problems.append(f"{label}: a {f['kind']} finding needs defect with {', '.join(spec)}")
        return
    for key, want in spec.items():
        v = defect.get(key)
        indices = [v] if want == "norm" else v if want == "norms" and isinstance(v, list) and v else None
        if want in ("norm", "norms"):
            if not indices or not all(isinstance(i, int) and not isinstance(i, bool) and 1 <= i <= len(norms)
                                      for i in indices):
                problems.append(f"{label}: defect.{key} must be "
                                + ("a norm number" if want == "norm" else "a non-empty list of norm numbers")
                                + f" (1 to {len(norms)})")
        elif want == "text":
            if not isinstance(v, str) or not v.strip():
                problems.append(f"{label}: defect is missing {key}")
        elif want == "list":
            if not isinstance(v, list) or not v or not all(isinstance(x, str) and x.strip() for x in v):
                problems.append(f"{label}: defect.{key} must be a non-empty list of provisions read")
        elif v not in want:
            problems.append(f"{label}: defect.{key} must be one of {sorted(want)}")
    for key in sorted(set(defect) - set(spec)):
        problems.append(f"{label}: defect.{key} is not a field of {f['kind']}")
    for key, where in VERBATIM.get(f["kind"], []):
        text, refs = defect.get(key), defect.get(where)
        refs = refs if isinstance(refs, list) else [refs]
        quotes = [norms[i - 1].get("quote", "") for i in refs
                  if isinstance(i, int) and not isinstance(i, bool) and 1 <= i <= len(norms)]
        if isinstance(text, str) and text.strip() and quotes and not any(text in q for q in quotes):
            problems.append(f"{label}: defect.{key} is not verbatim in the quote of defect.{where}")


sys.path.insert(0, str(ROOT / "scripts" / "corpus"))
import check_norms  # noqa: E402

# A norm's `article` (MH-371): what check_norms reads ("čl. N", "st. P", "tač. T"), with points lettered past "z)"
# ("tač. mm") and a sub-point or indent ("podtač. 5", "alineja 1"), which is checked against its point.
FINDING_REF = re.compile(check_norms.ARTICLE.pattern.replace(r"(?P<t>\d+|[a-z])", r"(?P<t>\d+|[a-z]{1,4})")
                         + r"(?: (?:podtač\.|alineja) (?P<sub>\d+|[a-z]))?")
assert "(?P<t>\\d+|[a-z]{1,4})" in FINDING_REF.pattern, "check_norms.ARTICLE changed: update FINDING_REF"


class Corpus:
    """The acts in corpus/<jurisdiction>/<slug>/ by jurisdiction and meta.json title, articles read once."""

    def __init__(self, root: Path):
        self.acts: dict[tuple[str, str], list[tuple[Path, dict]]] = {}
        self._articles: dict[Path, list[dict]] = {}
        for meta in sorted(root.glob("*/*/meta.json")):
            data = json.loads(meta.read_text(encoding="utf8"))
            self.acts.setdefault((meta.parent.parent.name, data.get("title", "")), []).append((meta.parent, data))

    @staticmethod
    def folder(jurisdiction: str) -> str:
        """The folder of corpus/ a norm's jurisdiction names (MH-176: Zeničko → zenicko)."""
        name = re.sub(r"\s+", "-", str(jurisdiction).replace(":", "-").strip()).lower()
        return name.translate(str.maketrans("čćšžđ", "ccszd"))

    def act(self, norm: dict) -> tuple[Path | None, str | None]:
        """The act a norm cites: same jurisdiction ("canton:Sarajevo" is corpus/canton-sarajevo) and title; where
        two share both, also the same gazette. Else None and why."""
        where = self.folder(norm.get("jurisdiction", ""))
        found = self.acts.get((where, norm.get("act", "")), [])
        if len(found) > 1:
            found = [a for a in found if a[1].get("gazette") == norm.get("gazette")]
        if len(found) != 1:
            return None, (f"act {norm.get('act')!r} is not in corpus/{where}/ (no meta.json with that title)"
                          if not found else f"act {norm.get('act')!r} matches several acts in corpus/{where}/")
        return found[0][0], None

    def articles(self, act: Path) -> list[dict]:
        if act not in self._articles:
            self._articles[act] = [json.loads(line) for line in
                                   (act / "articles.jsonl").read_text(encoding="utf8").splitlines() if line.strip()]
        return self._articles[act]


def provision_texts(articles: list[dict], article: str) -> tuple[list[str], list[str], str | None]:
    """The texts the reference `article` names (one per entry of that name: an amending act may repeat a number, as
    check_norms accepts), the texts of the article(s) around them, and why none can be read. A point's text carries
    its paragraph's lead-in ("Sljedeća pitanja su …: … a) Vanjska politika."). An entry not numbered "čl. N"
    ("Amandman CXXIII", "Prilog 1") is cited by its name, optionally followed by a note in brackets; a row or note of
    a table annex as check_norms reads it ("Prilog 1 tač. 5.2.3", "Prilog 1 napomena 7.2")."""
    match = FINDING_REF.fullmatch(article)
    annex = check_norms.ANNEX.fullmatch(re.sub(r"\s*\(.*\)$", "", article))
    if not match and annex and annex["kind"]:   # a row or note of a table annex (MH-462)
        entries = [a for a in articles if a["article"] == annex["name"]]
        texts, whole, failure = [], ["\n".join(a["paragraphs"]) for a in entries], None
        for a in entries:
            text, _, why = check_norms.annex_provision(a["paragraphs"], annex)
            if text is None:
                failure = why
            else:
                texts.append(text)
        return texts, whole, None if texts else failure or f"{annex['name']} is not an entry of the act"
    if not match:
        name = re.sub(r"\s*\(.*\)$", "", article)
        entries = [a for a in articles if a["article"] == article
                   or a["article"] == name and not name.startswith("čl. ")]
        texts = ["\n".join(a["paragraphs"]) for a in entries]
        return texts, texts, None if entries else f"{article!r} is not a reference check_norms reads, nor an entry"
    entries = [a for a in articles if a["article"] == f"čl. {match['art']}"]
    if not entries:
        return [], [], f"čl. {match['art']} is not an article of the act"
    texts, failure = [], None
    for a in entries:
        text, why = check_norms.provision(a["paragraphs"], match)
        if text is None:
            failure = why
            continue
        if match["t"]:
            whole = check_norms.paragraph(a["paragraphs"], match["st"]) if match["st"] else "\n".join(a["paragraphs"])
            first = re.search(r"\n(?:\(?(?:\d+|[a-z]{1,4})[).]|[-–•])", whole or "")
            if first:
                text = whole[:first.start()] + "\n" + text
        texts.append(text)
    return texts, ["\n".join(a["paragraphs"]) for a in entries], None if texts else failure


def check_quotes(label: str, f: dict, corpus: Corpus, problems: list[str]) -> None:
    """Each norm's quote is verbatim in the provision it cites (docs/method/findings.md: "copied exactly from the official
    text"; whitespace may differ and " … " joins pieces in order, as check_norms reads norms.jsonl). A norm whose act
    is not in corpus/ or whose provision cannot be read is a problem, unless `quote_exceptions` lists it with a
    reason; then its quote must still be in the cited article where that can be read, and an exception the check no
    longer needs is reported, so the list shrinks as the corpus and the reader improve. In a rejected finding
    a paragraph a judgment emptied ("(ne primjenjuje se)") counts as one that cannot be read: the quote stays as the
    record of what was compared, with the judgment as the reason."""
    norms = f.get("norms") if isinstance(f.get("norms"), list) else []
    exceptions = f.get("quote_exceptions")
    excused: dict[int, str] = {}
    if exceptions is not None:
        if not isinstance(exceptions, list) or not exceptions:
            problems.append(f"{label}: quote_exceptions must be a non-empty list (or absent)")
            exceptions = []
        for e in exceptions:
            n = e.get("norm") if isinstance(e, dict) else None
            if not isinstance(n, int) or isinstance(n, bool) or not 1 <= n <= len(norms):
                problems.append(f"{label}: quote_exceptions norm must be a norm number (1 to {len(norms)})")
            elif not isinstance(e.get("reason"), str) or not e["reason"].strip():
                problems.append(f"{label}: quote exception for norm {n} needs a reason")
            else:
                excused[n] = e["reason"]
    for i, norm in enumerate(norms, 1):
        quote, article = norm.get("quote"), norm.get("article")
        if not isinstance(quote, str) or not quote.strip() or not isinstance(article, str) or not article:
            continue  # reported as missing by check_finding
        act, failure = corpus.act(norm)
        texts, around = [], []
        if act:
            texts, around, failure = provision_texts(corpus.articles(act), article)
        if f.get("status") == "rejected" and texts and all(NOT_APPLIED.fullmatch(t.strip()) for t in texts):
            around, failure = [], "a constitutional court's judgment emptied the provision"     # MH-1152
        rel = act.relative_to(act.parent.parent.parent).as_posix() if act else ""
        if failure is None:
            if not any(check_norms.quote_in(quote, t) for t in texts):
                problems.append(f"{label}: norm {i} quote is not verbatim in {rel} {article}: {quote[:70]!r}")
            elif i in excused:
                problems.append(f"{label}: norm {i} quote is verbatim in {rel} {article}: drop its quote_exceptions entry")
        elif i not in excused:
            problems.append(f"{label}: norm {i} quote cannot be checked: {failure}"
                            + (f" ({rel})" if rel else "") + "; fix the norm or add a quote_exceptions entry")
        elif around and not any(check_norms.quote_in(quote, t) for t in around):
            problems.append(f"{label}: norm {i} quote is not verbatim in {rel} {article} (whole article read)")


def check_review(label: str, f: dict, problems: list[str]) -> None:
    """Human legal review is its own axis: `certified` (two formalizations) never implies it."""
    review = f.get("legal_review")
    if review is None:
        return
    if not isinstance(review, dict):
        problems.append(f"{label}: legal_review must be an object with {', '.join(REVIEW_FIELDS)}")
        return
    for key in REVIEW_FIELDS:
        if not isinstance(review.get(key), str) or not review[key].strip():
            problems.append(f"{label}: legal_review is missing {key}")
    if review.get("verdict") not in REVIEW_VERDICTS:
        problems.append(f"{label}: legal_review.verdict must be one of {sorted(REVIEW_VERDICTS)}")
    if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", str(review.get("date", ""))):
        problems.append(f"{label}: legal_review.date must look like 2026-12-31")


def check_finding(label: str, f: dict, imports: set[str], problems: list[str]) -> None:
    """Every rule on one finding (ids are checked across findings by main)."""
    for key in REQUIRED:
        if key not in f or f[key] in ("", None, []):
            problems.append(f"{label}: missing {key}")
    if not re.fullmatch(r"BIH-\d{4}", str(f.get("id", ""))):
        problems.append(f"{label}: id must look like BIH-0001")
    for key, allowed in (("kind", KINDS), ("scope", SCOPES), ("status", STATUSES), ("severity", SEVERITIES)):
        if f.get(key) not in allowed:
            problems.append(f"{label}: {key} must be one of {sorted(allowed)}")
    kind = f.get("kind")
    norms = f.get("norms") or []
    if not isinstance(norms, list):
        problems.append(f"{label}: norms must be a list")
        norms = []
    if kind in DEFECT_KINDS:
        # a defect may sit in one provision (a dead rule) or need several (a gap: the domain and what was read)
        if not norms:
            problems.append(f"{label}: a {kind} finding needs at least one norm")
        check_defect(label, f, problems)
        if f.get("lean") and kind not in PROOF_PREDICATE:
            problems.append(f"{label}: {kind} has no Lean proof predicate yet, so no lean (docs/method/defects.md "
                            "\"Proof predicates\"); it stays a candidate")
    else:
        if len(norms) < 2:
            problems.append(f"{label}: a conflict needs at least two norms")
        if "defect" in f:
            problems.append(f"{label}: defect is only for the kinds {sorted(DEFECT_KINDS)}")
    if f.get("status") == "certified" and kind not in PROOF_PREDICATE:
        problems.append(f"{label}: kind {kind} has no Lean proof predicate and cross-check contract, so it cannot be "
                        f"certified (only {sorted(PROOF_PREDICATE)})")
    check_review(label, f, problems)
    for i, norm in enumerate(norms):
        for key in NORM_FIELDS:
            if not norm.get(key):
                problems.append(f"{label}: norm {i + 1} is missing {key}")
        if norm.get("jurisdiction") and not JURISDICTIONS.match(norm["jurisdiction"]):
            problems.append(f"{label}: norm {i + 1} jurisdiction must be state, fbih, rs, brcko or canton:<name>")
        if norm.get("rank") and norm["rank"] not in RANKS:
            problems.append(f"{label}: norm {i + 1} rank must be one of {sorted(RANKS)}")
    if f.get("status") == "rejected" and not f.get("rejected_reason"):
        problems.append(f"{label}: a rejected finding needs rejected_reason")
    lean = f.get("lean") or {}
    if f.get("status") == "certified" and not lean:
        problems.append(f"{label}: a certified finding needs lean.module and lean.theorem")
    predicate = proof_predicate(f)
    if lean:
        check_theorem(label, "lean", lean, imports, problems, predicate, f.get("status") == "rejected")
    check_open_terms(label, f, problems)
    cross = lean.get("cross_check") or {}
    if cross:
        check_theorem(label, "lean.cross_check", cross, imports, problems, predicate, f.get("status") == "rejected")
        if cross.get("module") == lean.get("module"):
            problems.append(f"{label}: lean.cross_check must be a second module, not lean.module")
        elif not str(cross.get("module", "")).endswith("CrossCheck"):
            problems.append(f"{label}: lean.cross_check.module must be BihLaw.Findings.<Id>CrossCheck")
        if not re.fullmatch(r"MH-\d+", str(cross.get("issue", ""))):
            problems.append(f"{label}: lean.cross_check.issue must name the cross-check issue (MH-123)")
    elif f.get("status") == "certified":
        problems.append(f"{label}: a certified finding needs lean.cross_check (docs/method/cross-check.md \"Cross-check\"); "
                        "leave it a candidate with lean set until a second session cross-checks it")


def main() -> int:
    problems: list[str] = []
    try:
        findings = findings_store.load(ROOT)
    except findings_store.StoreError as e:
        print(e)
        return 1
    imports = set(re.findall(r"^import\s+(\S+)", (ROOT / "BihLaw/Findings.lean").read_text(encoding="utf8"), re.M))
    seen: set[str] = set()
    corpus = Corpus(ROOT / "corpus")
    for n, f in enumerate(findings):
        label = f.get("id", f"#{n}")
        if f.get("id") in seen:
            problems.append(f"{label}: duplicate id")
        seen.add(f.get("id"))
        check_finding(label, f, imports, problems)
        check_quotes(label, f, corpus, problems)
    lint_count = check_lint(problems)
    sys.path.insert(0, str(ROOT / "scripts" / "audit"))
    import scan
    problems += scan.scan_tree(ROOT) + scan.scan_tree(ROOT, "vendor")  # vendor/: docs/lexifina.md
    for line in problems:
        print(line)
    if not problems:
        certified = [f for f in findings if f.get("status") == "certified"]
        crossed = sum(bool((f.get("lean") or {}).get("cross_check")) for f in certified)
        print(f"OK: {len(findings)} finding(s), {len(certified)} certified ({crossed} cross-checked); "
              f"{lint_count} mechanical error(s), each with a Lean theorem.")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
