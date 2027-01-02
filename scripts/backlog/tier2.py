"""References and initial inventory issues for the Tier 2 programme (MH-2785)."""
import json
import re
from pathlib import Path
from typing import Iterator

import tier1

MARKER = "tier2_reference"
BLOCK = re.compile(r"```json\s*\n(\{[^`]*\"" + MARKER + r"\"[^`]*\})\s*\n```")
ACT = re.compile(r"[a-z0-9-]+/[a-z0-9-]+")
STAGES = ("tier 2 inventory:", "sources:", "ingest ", "ingest:", "re-ingest ", "re-ingest:", "extract norms:",
          "find candidates:", "certify:", "cross-check:")
PROOF = ("certify:", "cross-check:")
# Owner's decision, 2 January 2027 (docs/tier2.md, "Current limits"): finish the domains already inventoried, open no
# other, and take up a bylaw only when a live finding cannot be decided without it.
STARTED = ("Constitutional law and elections", "Personal data", "Misdemeanours", "Criminal law and procedure",
           "Pensions and social security", "Education", "Health care and health insurance", "Banking and anti-money laundering")

PAUSED = True     # the domains outside STARTED


def domains(root: Path = tier1.ROOT) -> dict[str, str]:
    records = json.loads((root / "corpus/legal-domains.json").read_text(encoding="utf8"))
    return {record["name"]: record["covers"] for record in records}


def block(domain: str, acts: list[str], needed_for: list[str] = ()) -> str:
    ref = {MARKER: 1, "domain": domain, "acts": acts}
    if needed_for:
        ref["needed_for"] = list(needed_for)
    return "\n\n### Tier 2 reference\n\n```json\n" + json.dumps(ref, ensure_ascii=False, indent=1) + "\n```\n"


def parse(body: str) -> dict | None:
    found = BLOCK.findall(body or "")
    if len(found) != 1 or body.count(MARKER) != 1:
        return None
    try:
        ref = json.loads(found[0])
    except ValueError:
        return None
    if set(ref) - {"needed_for"} != {MARKER, "domain", "acts"} or ref[MARKER] != 1 or not isinstance(ref["domain"], str):
        return None
    if not isinstance(ref["acts"], list) or not all(isinstance(act, str) for act in ref["acts"]):
        return None
    needed = ref.get("needed_for", [])
    if not isinstance(needed, list) or not all(isinstance(i, str) for i in needed):
        return None
    return {"domain": ref["domain"], "acts": ref["acts"], **({"needed_for": needed} if needed else {})}


def act_in_domain(guard: tier1.Guard, act: str, domain: str) -> bool:
    path = guard.root / "corpus" / act / "domains.json"
    return bool(ACT.fullmatch(act) and path.is_file()
                and domain in json.loads(path.read_text(encoding="utf8"))["domains"])


def stage_of(title: str) -> str | None:
    return next((stage for stage in STAGES if title.casefold().startswith(stage)), None)


def is_bylaw(guard: tier1.Guard, act: str) -> bool:
    path = guard.root / "corpus" / act / "meta.json"
    return path.is_file() and json.loads(path.read_text(encoding="utf8")).get("rank") in ("bylaw", "decree")


def limits(guard: tier1.Guard, title: str, domain: str, acts: list[str], needed_for: list[str] = (),
           primary_law: str | None = None, filing: bool = False) -> list[str]:
    """What the owner's current limits refuse (docs/tier2.md, "Current limits"). Proof work is never limited.
    `filing`: a new issue, which must also say why an act that is not in the corpus yet is to be ingested."""
    stage = stage_of(title)
    if stage in PROOF:
        return []
    if stage == "tier 2 inventory:":
        return ["no new inventory: the other domains are paused (docs/tier2.md, \"Current limits\")"]
    if domain not in STARTED:
        return [f"{domain}: paused; only certify and cross-check work is filed there (docs/tier2.md, \"Current limits\")"]
    out = []
    for identifier in needed_for:
        finding = guard.findings.get(identifier)
        if finding is None or finding["status"] != "candidate":
            out.append(f"{identifier}: not a live candidate, so nothing is needed for it")
    if out or needed_for:
        return out
    if stage in ("extract norms:", "find candidates:"):
        if acts and all(is_bylaw(guard, act) for act in acts):
            out.append("only bylaws: name the live finding that cannot be decided without them with --needed-for, or "
                       "file nothing and record them in the lead file")
    elif filing and not primary_law:
        out.append("give the law or treaty to ingest with --primary-law, or for a bylaw the live finding that cannot be "
                   "decided without it with --needed-for; otherwise file nothing and record it in the source notes")
    return out


def priority(guard: tier1.Guard, title: str) -> int:
    """Proof work first (P1 with a high-severity finding, else P2), everything else after it (P3)."""
    if stage_of(title) not in PROOF:
        return 3
    return 1 if any(guard.findings.get(i, {}).get("severity") == "high" for i in tier1.finding_ids(title)) else 2


def problems(guard: tier1.Guard, title: str, domain: str, acts: list[str]) -> list[str]:
    if domain not in domains(guard.root):
        return [f"{domain!r}: not a registered legal domain"]
    stage = stage_of(title)
    if stage is None:
        return ["use a Tier 2 inventory, sources, ingest, norm extraction, candidate search, certify or cross-check title"]
    if stage in ("extract norms:", "find candidates:") and not acts:
        return ["give the corpus acts in this batch with --tier2-act"]
    out = [f"{act}: no corpus act in {domain}" for act in acts if not act_in_domain(guard, act, domain)]
    if stage not in PROOF:
        return out
    named = tier1.finding_ids(title)
    if not 1 <= len(named) <= tier1.cross_check_issue.MAX:
        out.append(f"name 1 to {tier1.cross_check_issue.MAX} findings in a proof batch")
    if stage == "cross-check:" and (acts or not tier1.CROSS_CHECK_TITLE.fullmatch(title)):
        out.append('use only the finding IDs in the title, as in "Cross-check: BIH-0001, BIH-0002"')
    for identifier in named:
        finding = guard.findings.get(identifier)
        if finding is None:
            out.append(f"{identifier}: no such finding")
        elif finding["status"] != "candidate":
            out.append(f"{identifier}: already {finding['status']}")
        elif stage == "cross-check:" and not finding.get("lean"):
            out.append(f"{identifier}: has no first proof to cross-check")
        elif not any(act_in_domain(guard, act, domain) for act in guard.cited_acts(finding)):
            out.append(f"{identifier}: cites no corpus act in {domain}")
    return out


def inventories(root: Path = tier1.ROOT) -> Iterator[tuple[str, str, str]]:
    for domain, scope in domains(root).items():
        yield domain, f"Tier 2 inventory: {domain}", f"""Inventory the Tier 2 work for **{domain}**. {scope}

Follow `docs/tier2.md` and the delivery skill. Cover the state, FBiH, RS, Brčko and all ten cantons where this
domain applies. Reuse the corpus, source records and coverage ledger. Identify gaps in current primary legislation,
relevant implementing acts, coverage and unresolved findings. Record sources checked and explain absences or
unavailable texts. Use a committed inventory with a row or section per legal order and links to the batches.

Work in session-sized batches. If the inventory is larger than one session, file the remaining inventory by
legal order. Use `scripts/queue.py add --tier2-domain "{domain}"` to file the work you identify. Make downstream
work wait for its inputs, and carry findings through proof and blind cross-check where the method supports it.
Done when the inventory and the next runnable batches are recorded, or the inventory explains why none remain."""
