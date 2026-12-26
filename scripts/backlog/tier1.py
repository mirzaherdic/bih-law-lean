"""The Tier 1 guard (MH-2298): is an issue tied to the frozen core? No network; documentation/tier1-queue.md.

A runnable issue carries a core reference, a JSON block in its body that `scripts/queue.py add` writes and
`scripts/queue.py check` reads again before a session starts:

  acts          approved core acts (`core_acts` of tier1.json, or an act registered under a core gap)
  gaps          approved core gaps; only for an issue that ingests
  findings      findings that cite a core act; the only reference a cross-check may have
  dependencies  acts outside the core: what is needed, for which core act and provision, and the decision it changes

Problems name ids, acts and statuses only, never a finding's explanation or proof: a cross-check session may read them.
"""
import hashlib
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "scripts"))    # last: scripts/queue.py must not hide the standard module
import cross_check_issue  # noqa: E402
import findings_store  # noqa: E402

REGISTRY = Path(__file__).resolve().parent / "tier1.json"
# The owner's decision (MH-2298): FROZEN of tier1.json. Only the owner changes it, and this line with it; a core gap
# audit (`gap_audits`) adds entries to `core_gaps` instead.
SEED_SHA256 = "e63e3622e1ddb6de40f7672f4f2727310190023a724e0716c9f1a8e6dd351aa1"
MARKER = "tier1_reference"
FROZEN = ("core_acts", "migration_issues", "owner_issues", "gap_audits", "final_audit")
FIELDS = ("acts", "gaps", "findings", "dependencies")
DEPENDENCY_FIELDS = {"needs", "core_act", "provision", "decision", "finding"}
MIN_DECISION = 40

CROSS_CHECK_TITLE = re.compile(r"Cross-check: BIH-\d{4}(, BIH-\d{4})*")
KINDS = {
    "cross_check": r"\bcross[- ]?check",
    "certify": r"\b(certify|prove|formali[sz]e)\b",
    "ingest": r"\b(re-?)?ingest|^sources?\b|\b(fetch|acquire|download|recover)\b|\bfind\b.*\b(gazette|ispravka|decree)\b",
    "extract": r"\bextract",
    "search": r"\bfind candidates\b|\bsearch\b|\bscreen\b",
}
EXPANSION = re.compile(r"^(plan|maintenance)\b|\bnext backlog\b|\bretrospective sweep\b", re.I)
BLOCK = re.compile(r"```[a-z]*\s*\n(\{[^`]*\"" + MARKER + r"\"[^`]*\})\s*\n```")


def seed_hash(registry: dict) -> str:
    seed = [registry[key] for key in FROZEN]
    return hashlib.sha256(json.dumps(seed, sort_keys=True).encode()).hexdigest()


def kinds(title: str) -> set[str]:
    return {k for k, pattern in KINDS.items() if re.search(pattern, title, re.I)}


def finding_ids(title: str) -> list[str]:
    """The findings a title names, with its short forms: "BIH-2662 to 2666", "BIH-2654, 2655"."""
    out: list[int] = []
    for run in re.finditer(r"BIH-(\d{4})((?:\s*(?:,\s*and|,|and|to|–|-)\s*(?:BIH-)?\d{4}\b)*)", title):
        out.append(int(run[1]))
        for joint, number in re.findall(r"(,\s*and|,|and|to|–|-)\s*(?:BIH-)?(\d{4})\b", run[2]):
            n = int(number)
            out += range(out[-1] + 1, n + 1) if joint in ("to", "–", "-") and n - out[-1] < 100 else [n]
    return [f"BIH-{n:04}" for n in dict.fromkeys(out)]


def block(reference: dict) -> str:
    return "\n\n### Tier 1 core reference\n\n```json\n" + json.dumps({MARKER: 1, **reference}, ensure_ascii=False, indent=1) + "\n```\n"


def parse(body: str) -> dict | None:
    """The reference in an issue body; None without exactly one well-formed block."""
    found = BLOCK.findall(body or "")
    if len(found) != 1 or body.count(MARKER) != 1:
        return None
    try:
        ref = json.loads(found[0])
    except ValueError:
        return None
    if ref.pop(MARKER) != 1 or set(ref) != set(FIELDS) or not all(isinstance(ref[f], list) for f in FIELDS):
        return None
    if not all(isinstance(x, str) for f in FIELDS[:3] for x in ref[f]):
        return None
    return ref


class Guard:
    def __init__(self, root: Path = ROOT, registry: dict | None = None, findings: dict | None = None):
        self.root = root
        self.registry = registry or json.loads(REGISTRY.read_text(encoding="utf8"))
        self._findings = findings
        self._dirs: dict | None = None
        self.gaps = self.registry["core_gaps"]
        self.core = set(self.registry["core_acts"]) | {a for g in self.gaps.values() for a in g["acts"]}

    @property
    def findings(self) -> dict:
        if self._findings is None:
            self._findings = {f["id"]: f for f in findings_store.load(self.root)}
        return self._findings

    def registry_problems(self) -> list[str]:
        out = []
        if seed_hash(self.registry) != SEED_SHA256:
            out.append(f"tier1.json: {', '.join(FROZEN)}: differ from what the owner froze")
        for name, gap in self.gaps.items():
            if gap["approved_by"] not in self.registry["gap_audits"]:
                out.append(f"core gap {name}: approved_by is not a core gap audit")
            if len(gap["acts"]) > gap["max_acts"]:
                out.append(f"core gap {name}: more than {gap['max_acts']} acts")
            for act in gap["acts"]:
                folder = self.root / "corpus" / act
                if act.split("/")[0] not in gap["jurisdictions"]:
                    out.append(f"core gap {name}: {act} is of another legal order")
                elif not (folder / "domains.json").is_file():
                    out.append(f"core gap {name}: {act} is not in corpus/")
                elif json.loads((folder / "domains.json").read_text(encoding="utf8"))["domains"][0] != gap["domain"]:
                    out.append(f"core gap {name}: the main domain of {act} is not {gap['domain']}")
        return out + [f"core act {a} is not in corpus/" for a in sorted(self.core)
                      if not (self.root / "corpus" / a / "articles.jsonl").is_file()]

    def cited_acts(self, finding: dict) -> set[str]:
        """Corpus folders ("fbih/zakon-o-radu") of the acts a finding cites."""
        if self._dirs is None:
            self._dirs = cross_check_issue.corpus_dirs()
        found = (cross_check_issue.folder(n["jurisdiction"], n["act"], self._dirs, n["gazette"]) for n in finding["norms"])
        return {m[1] for f in found if (m := re.fullmatch(r"`corpus/(.+)/articles\.jsonl`", f))}

    def finding_problems(self, i: str, work: set[str]) -> list[str]:
        f = self.findings.get(i)
        if f is None:
            return [f"{i}: no such finding"]
        if not self.cited_acts(f) & self.core:
            return [f"{i}: cites no approved core act"]
        if f["status"] not in ("candidate", "certified"):
            return [f"{i}: not a live finding (status {f['status']})"]
        if work & {"certify", "cross_check"} and f["status"] != "candidate":
            return [f"{i}: already {f['status']}"]
        if "cross_check" in work and not f.get("lean"):
            return [f"{i}: has no first proof to cross-check"]
        return []

    def dependency_problems(self, d) -> list[str]:
        if not isinstance(d, dict) or not all(isinstance(v, str) and v.strip() for v in d.values()):
            return ["dependency: must be an object of non-empty strings"]
        missing = DEPENDENCY_FIELDS - {"finding"} - set(d)
        if missing or set(d) - DEPENDENCY_FIELDS:
            return [f"dependency: needs exactly {', '.join(sorted(DEPENDENCY_FIELDS - {'finding'}))} and optionally finding"]
        out = []
        if d["core_act"] not in self.core:
            out.append(f"dependency: {d['core_act']} is not an approved core act")
        elif not self.has_provision(d["core_act"], d["provision"]):
            out.append(f"dependency: {d['core_act']} has no provision {d['provision']}")
        if len(d["decision"].strip()) < MIN_DECISION:
            out.append("dependency: say which decision on the core provision changes and how; a cross-reference alone "
                       "does not qualify")
        if "finding" in d:
            problems = self.finding_problems(d["finding"], set())
            if not problems and d["core_act"] not in self.cited_acts(self.findings[d["finding"]]):
                problems = [f"dependency: {d['finding']} does not cite {d['core_act']}"]
            out += problems
        return out

    def has_provision(self, act: str, provision: str) -> bool:
        name = " ".join(provision.split()[:2]) if provision.startswith("čl.") else provision
        with open(self.root / "corpus" / act / "articles.jsonl", encoding="utf8") as lines:
            return any(json.loads(line)["article"] == name for line in lines if line.strip())

    def outside_acts(self, title: str) -> list[str]:
        """Titles of corpus acts outside the core that the issue title names (and that no core act shares or contains)."""
        inside, outside = set(), set()
        for meta in (self.root / "corpus").glob("*/*/meta.json"):
            act = meta.parent.relative_to(self.root / "corpus").as_posix()
            (inside if act in self.core else outside).add(json.loads(meta.read_text(encoding="utf8"))["title"].casefold())
        text = title.casefold()
        return sorted(t for t in outside if t in text and not any(t in core for core in inside))

    def problems(self, title: str, ref: dict) -> list[str]:
        """Why the issue may not run; empty when its reference holds."""
        out = self.registry_problems()
        work = kinds(title)
        if EXPANSION.search(title):
            return out + ["planning, maintenance rounds and sweeps are not filed: the plan ends at v1.0"]
        named = finding_ids(title)
        if "cross_check" in work:
            if not CROSS_CHECK_TITLE.fullmatch(title):
                out.append('a cross-check is titled exactly "Cross-check: BIH-0001, BIH-0002"')
            if ref["acts"] or ref["gaps"] or ref["dependencies"] or set(ref["findings"]) != set(named):
                out.append("a cross-check refers to the findings in its title and to nothing else")
            if len(named) > cross_check_issue.MAX:
                out.append(f"at most {cross_check_issue.MAX} findings per cross-check")
        elif not any(ref[f] for f in FIELDS):
            out.append("no core reference")
        if "certify" in work and not ref["findings"]:
            out.append("a certify issue names its findings (BIH-…)")
        for i in named:
            if i not in ref["findings"]:
                out.append(f"{i}: named in the title but not in the reference")
        for i in ref["findings"]:
            out += self.finding_problems(i, work)
        out += [f"{a}: not an approved core act" for a in ref["acts"] if a not in self.core]
        for g in ref["gaps"]:
            if g not in self.gaps:
                out.append(f"{g}: not an approved core gap ({', '.join(self.gaps)})")
            elif len(self.gaps[g]["acts"]) >= self.gaps[g]["max_acts"]:
                out.append(f"core gap {g} is full ({self.gaps[g]['max_acts']} acts)")
        if ref["gaps"] and "ingest" not in work:
            out.append("a core gap is a reference only for an ingest; afterwards name the act registered under it")
        if "ingest" in work and not (ref["gaps"] or ref["dependencies"]) \
                and not (ref["acts"] and re.search(r"\bre-?ingest", title, re.I)):
            out.append("an ingest needs a core gap or a dependency (a core act only for \"Re-ingest …\")")
        for d in ref["dependencies"]:
            out += self.dependency_problems(d)
        if not ref["dependencies"] and not ref["findings"]:
            out += [f"the title names an act outside the core ({t}): cite the dependency" for t in self.outside_acts(title)]
        return out

    def over_limit(self, title: str, ref: dict, filed: list[tuple[str, dict]]) -> list[str]:
        """Limits on repeated discovery: `filed` are the guarded issues of any state (title, reference)."""
        out = []

        def keys(r: dict) -> set[str]:
            return set(r["acts"]) | set(r["gaps"]) | set(r["findings"]) | {d["core_act"] for d in r["dependencies"]}
        for kind, limit in self.registry["limits"]["per_reference"].items():
            if kind not in kinds(title):
                continue
            for key in sorted(keys(ref)):
                n = sum(kind in kinds(t) and key in keys(r) for t, r in filed)
                if n >= limit:
                    out.append(f"{key}: {n} {kind} issues were filed already (limit {limit})")
        return out
