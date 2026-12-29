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


def domains(root: Path = tier1.ROOT) -> dict[str, str]:
    records = json.loads((root / "corpus/legal-domains.json").read_text(encoding="utf8"))
    return {record["name"]: record["covers"] for record in records}


def block(domain: str, acts: list[str]) -> str:
    ref = {MARKER: 1, "domain": domain, "acts": acts}
    return "\n\n### Tier 2 reference\n\n```json\n" + json.dumps(ref, ensure_ascii=False, indent=1) + "\n```\n"


def parse(body: str) -> dict | None:
    found = BLOCK.findall(body or "")
    if len(found) != 1 or body.count(MARKER) != 1:
        return None
    try:
        ref = json.loads(found[0])
    except ValueError:
        return None
    if set(ref) != {MARKER, "domain", "acts"} or ref[MARKER] != 1 or not isinstance(ref["domain"], str):
        return None
    if not isinstance(ref["acts"], list) or not all(isinstance(act, str) for act in ref["acts"]):
        return None
    return {"domain": ref["domain"], "acts": ref["acts"]}


def act_in_domain(guard: tier1.Guard, act: str, domain: str) -> bool:
    path = guard.root / "corpus" / act / "domains.json"
    return bool(ACT.fullmatch(act) and path.is_file()
                and domain in json.loads(path.read_text(encoding="utf8"))["domains"])


def problems(guard: tier1.Guard, title: str, domain: str, acts: list[str]) -> list[str]:
    if domain not in domains(guard.root):
        return [f"{domain!r}: not a registered legal domain"]
    stage = next((stage for stage in STAGES if title.casefold().startswith(stage)), None)
    if stage is None:
        return ["use a Tier 2 inventory, sources, ingest, norm extraction, candidate search, certify or cross-check title"]
    if stage in ("extract norms:", "find candidates:") and not acts:
        return ["give the corpus acts in this batch with --tier2-act"]
    out = [f"{act}: no corpus act in {domain}" for act in acts if not act_in_domain(guard, act, domain)]
    if stage not in ("certify:", "cross-check:"):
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
