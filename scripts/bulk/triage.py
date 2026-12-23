#!/usr/bin/env python3
"""MH-508 (Lexifina rollout 3): triage acts for the material the deterministic tools take. Read-only; leads only.

    python3 scripts/bulk/triage.py ACT_DIR …                       # one JSON line per act, on stdout
    python3 scripts/bulk/triage.py --outstanding --technique threshold_grid --domain labour --limit 10
    python3 scripts/bulk/triage.py --summary ACT_DIR …             # a ranked table instead of JSON

It reads `corpus/<act>/articles.jsonl` (the text) and `norms.jsonl` (each provision's modality) and finds, in each
paragraph and list item, the **shapes** the tools of `docs/method/candidates.md` "Applicable analysis" take:

- threshold-shaped clauses: an amount in KM, a percentage, a count, a period (days, months, years; an age), or a
  calendar date, with an endpoint word just before it ('do', 'od', 'manje od', 'najmanje', 'preko', …); a deadline
  ('u roku od 8 dana') is an outcome value, counted apart;
- categories ('zavisno od', 'kategorij…', 'vrste'), permissions next to duties, sets of conducts ('jedan od
  postupaka', 'izuzev'), exceptions ('osim ako', 'izuzetno', 'ne primjenjuje se', 'bez obzira na');
- composition rules (members, shares of one whole) for joint compliance, and definitions;
- a sentence that gives a lower bound not below its upper bound for one kind of measure ('više od 10 … i manje
  od 5'): a dead-rule lead.

It groups the threshold-shaped units of an article by measure kind (and joins an article to another one its units
cite when both hold the same kind), and calls a group **eligible** for a schedule when it holds at least two units
with conditions of that kind, or one unit with a band ('od … do …') and another unit: then two rules of one act
can be compared on a grid. Groups an existing schedule (`scripts/discovery/schedules/`) already cites are marked
`covered_by`. Each group says whether a schedule can take it today (`tool`): since MH-525 every measure kind is
`schedule` (KM amounts, percentages as shares, and counted units: days, months, years, ages, persons, hours, and dates
as days from a stated epoch, `run.py` COUNTED_UNITS); `counted_unit` (MH-508) is no longer produced. Acts are ranked by domain impact and the number of eligible groups.

Cyrillic text is read in Latin letters before matching (MH-732, `scripts/cyrillic.py`); a list item lettered 'б)' is
reported as 'tač. b', as `run.py` cites it.

**Nothing here is a schedule or a finding.** The words matched are not parsed into conditions: an eligible group
is where a session should write a schedule from the article text (`scripts/discovery/run.py` validates it against
the corpus) or record the provisions `unsupported`; a group is never searched because it was triaged. The
heuristics miss shapes and over-match others; a triage count is not coverage.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts/ledger"))
sys.path.insert(0, str(ROOT / "scripts/screening"))
sys.path.append(str(ROOT / "scripts"))  # last: scripts/queue.py must not hide the standard module
from cyrillic import read  # noqa: E402

VERSION = 4  # bump when the heuristics change: batch steps keyed on it rerun

# Domains first in the roadmap's sweep order and with money, deadlines and rights at stake rank higher.
DOMAIN_WEIGHT = {"taxes": 5, "procurement": 5, "banking": 5, "labour": 4, "pensions": 4, "health": 4,
                 "administrative-procedure": 3, "company": 3, "property": 3, "education": 3, "internal-affairs": 3,
                 "spatial-planning": 3, "elections": 2, "other": 2, "constitutions": 1}

NUMWORDS = ("jedan|jednog|jednu|jedne|dva|dvije|dvaju|tri|četiri|pet|šest|sedam|osam|devet|deset|jedanaest|"
            "dvanaest|trinaest|četrnaest|petnaest|šesnaest|sedamnaest|osamnaest|devetnaest|dvadeset|trideset|"
            "četrdeset|pedeset|šezdeset|sedamdeset|osamdeset|devedeset|sto|stotinu")
NUM = rf"(?:\d[\d.]*(?:,\d+)?|(?:{NUMWORDS})(?:\s+(?:i\s+)?(?:{NUMWORDS}))?)"
# endpoint words just before a number; group 1 is the word
ENDPOINT = (r"(manje od|manji od|manja od|više od|veće od|veći od|veća od|ne manje od|ne više od|najmanje|najviše|"
            r"najduže|najdulje|najkraće|minimalno|maksimalno|preko|iznad|ispod|do|od|kraći od|kraće od|kraćem od|duži od|duže od|dužem od|dulje od|stariji od|starije od|mlađi od|mlađe od|"
            r"jednaka ili manja od|jednaka ili veća od|jednak ili manji od|jednak ili veći od|ne prelazi|ne smije preći|"
            r"neće preći|ne može preći|ne smije prelaziti|u iznosu većem od|u iznosu od|nakon|prije)")
LOWER = {"više od", "veće od", "veći od", "veća od", "ne manje od", "najmanje", "minimalno", "preko", "iznad", "od",
         "duži od", "duže od", "dužem od", "dulje od", "najkraće", "stariji od", "starije od", "jednaka ili veća od", "jednak ili veći od", "nakon"}
UPPER = {"manje od", "manji od", "manja od", "ne više od", "najviše", "maksimalno", "ispod", "do", "kraći od", "kraće od", "kraćem od",
         "najduže", "najdulje",
         "mlađi od", "mlađe od", "jednaka ili manja od", "jednak ili manji od", "ne prelazi", "ne smije preći",
         "neće preći", "ne može preći", "ne smije prelaziti", "u iznosu većem od", "prije"}
MONTHS = "januara|februara|marta|aprila|maja|juna|jula|augusta|avgusta|septembra|oktobra|novembra|decembra"
MEASURES = [
    ("amount", rf"{NUM}\s*(?:KM|konvertibilnih maraka|EUR|eura|evra)\b"),
    ("percent", rf"{NUM}\s*(?:%|posto\b|procen(?:ata|ta|at)\b)"),
    ("date", rf"\d{{1,2}}\.\s*(?:\d{{1,2}}\.|(?:{MONTHS}))\s*(?:19|20)\d{{2}}"),
    ("age", rf"{NUM}\s+(?:navršenih\s+)?godin[aue]?\s+(?:starosti|života)"),
    ("period", rf"{NUM}\s+(?:radnih\s+|kalendarskih\s+|punih\s+)?(?:dan[a]?|mjesec[ai]?|mesec[ai]?|godin[aue]?|sat[ai]?|"
               rf"sedmic[ae]|nedjelj[ae])\b"),
    ("count", rf"{NUM}\s+(?:član(?:a|ova)?|radnika|zaposlenih|lica|osoba|učenika|studenata|predstavnika|"
              rf"glasova|poslanika|delegata|zastupnika|sudija|mjesta|kreveta|bodova|časova|sati)\b"),
]
MEASURE_RES = [(k, re.compile(rx, re.I)) for k, rx in MEASURES]
DEADLINE = re.compile(rf"(?:u roku od|u roku|najkasnije u roku od|najkasnije|rok(?:u)? (?:za [^.;]{{0,60}})?(?:je|od|iznosi))"
                      rf"\s+(?:od\s+)?{NUM}\s+(?:radnih\s+|kalendarskih\s+)?(?:dan|mjesec|mesec|godin|sat|sedmic)", re.I)
SANCTION_CUE = re.compile(r"kazn[aeiou]|kaznom|globom|novčan[aeiou]m? kazn", re.I)
DURATION_CUE = re.compile(r"(?:rok[au]?|roku|najkasnije|period[au]?|trajanj[aeu]|traje|mandat[a]?|vrijeme|vreme|"
                          r"zastarijeva|zastareva|zastar[a-zčćšđž]*)\s+(?:od\s+|do\s+|[a-zčćšđž]+\s+){0,3}$", re.I)
ENDPOINT_BEFORE = re.compile(ENDPOINT + r"\s+(?:iznosa\s+od\s+|iznosa\s+|vrijednosti\s+od\s+|vrednosti\s+od\s+)?$", re.I)
CATEGORY = re.compile(r"zavisno od|u zavisnosti od|kategorij|prema vrsti|ovisno o|razvrsta|razred[aiu]?\b|"
                      r"\bvrst[aeiu]\b", re.I)
SET = re.compile(r"jed(?:an|nog|nim) od (?:sljedećih |slijedećih |sledećih )?(?:postupaka|načina|oblika|modela)|"
                 r"\bizuzev\b|iz čl(?:ana|\.)\s*\d+\.?\s*[-–]\s*\d+|po (?:svom )?izboru", re.I)
EXCEPTION = re.compile(r"osim ako|osim u slučaju|osim kad|izuzetno|izuzev|ne primjenjuje se|ne primenjuje se|"
                       r"ne odnosi se na|ne odnose se na|bez obzira na|ako (?:ovim|drugim|posebnim) zakonom nije", re.I)
EXCEPTION_TO = re.compile(r"izuzetno od (?:odredb[ei] )?(?:stava|st\.|člana|čl\.)\s*\(?(\d+)", re.I)
PERMISSION = re.compile(r"\bmo(?:že|gu)\b|\bima pravo\b|\bimaju pravo\b|\bdozvoljen", re.I)
COMPOSITION = re.compile(rf"(?:sastoji se od|sastoje se od|čine|ima|broji|bira se|imenuje se)\s+[^.;]{{0,40}}?{NUM}\s+"
                         r"(?:član|predstavnik|sudij|poslanik|delegat|zastupnik)|"
                         rf"(?:najmanje|najviše|po)\s+{NUM}\s*(?:%\s+)?(?:član|predstavnik|mjesta)|"
                         r"\d+(?:,\d+)?\s*%\s+(?:od\s+)?(?:ukupnog\s+)?(?:broja\s+)?(?:članova|sredstava|prihoda|"
                         r"budžeta|zaposlenih|mjesta)", re.I)
COMPUTED = re.compile(r"uvećan|umanjen|razlik[aeu]|prosje[čk]|prosek|proseč|pomnož|zbir|koeficijent|srazmjern|"
                      r"srazmern|proporcionaln|indeks", re.I)
DEFINITION = re.compile(r"u smislu ovog|znači\b|podrazumijeva|podrazumeva|pojedini pojmovi|imaju sljedeća značenja|"
                        r"imaju sledeća značenja", re.I)
REF_ARTICLE = re.compile(r"(?:člana|čl\.)\s*(\d+[a-z]?)\.?", re.I)
PARA = re.compile(r"^\((\d+)\)\s*")
ITEM = re.compile(r"^([a-zčćšđž]{1,2}|\d{1,2})\)\s+")
SENT = re.compile(r"(?<=[.;])\s+(?=[A-ZČĆŠĐŽ])")


# What a schedule can take today. MH-508 marked the counted measures `counted_unit` (run.py checked thresholds only as
# KM amounts and percentages as shares, MH-387). MH-525 added counted units to run.py's evidence check (COUNTED_UNITS:
# days, working days, weeks, months, years, hours, workers, members, persons, pupils, votes, …, and dates as days
# from a stated epoch), which covers every unit word of MEASURES below, so every kind is `schedule` now.
SCHEDULE_TOOL = {"amount": "schedule", "percent": "schedule", "period": "schedule", "age": "schedule",
                 "count": "schedule", "date": "schedule"}


def read_jsonl(p: Path) -> list[dict]:
    if not p.exists():
        return []
    return [json.loads(line) for line in p.read_text(encoding="utf8").splitlines() if line.strip()]


def units(articles: list[dict]):
    """(article, cite, text) for each paragraph lead and each list item; an unnumbered paragraph is cited by its
    article (with `st. N` by position only when the article numbers its paragraphs). The text is read in Latin letters."""
    for a in articles:
        art = a["article"]
        numbered = any(PARA.match(p) for p in a.get("paragraphs", []))
        for i, p in enumerate(map(read, a.get("paragraphs", []))):
            m = PARA.match(p)
            base = f"{art} st. {m.group(1)}" if m else (art if not numbered or i == 0 else f"{art} (unnumbered {i + 1})")
            lines = [ln.strip() for ln in p.split("\n") if ln.strip()]
            lead = []
            for ln in lines:
                im = ITEM.match(ln)
                if im and lead:
                    yield art, f"{base} tač. {im.group(1)}", ln, " ".join(lead)
                else:
                    lead.append(ln)
            if lead:
                yield art, base, " ".join(lead), ""


def number_value(s: str) -> float | None:
    s = s.strip()
    if re.match(r"^\d", s):
        t = s.replace(".", "").replace(",", ".")
        try:
            return float(t)
        except ValueError:
            return None
    return None


def thresholds(text: str) -> list[dict]:
    """Each measure-shaped number with its kind and the endpoint word before it (None: no endpoint word)."""
    out, taken = [], []
    for kind, rx in MEASURE_RES:
        for m in rx.finditer(text):
            if any(a <= m.start() < b for a, b in taken):
                continue
            taken.append((m.start(), m.end()))
            before = text[max(0, m.start() - 40):m.start()]
            em = ENDPOINT_BEFORE.search(before)
            num = re.match(NUM, m.group(0), re.I)
            wide = text[max(0, m.start() - 70):m.start()].lower()
            role = ("sanction" if SANCTION_CUE.search(wide) else
                    "duration" if DURATION_CUE.search(before.lower()) else "threshold")
            out.append({"kind": kind, "words": m.group(0), "at": m.start(), "end": m.end(),
                        "endpoint": em.group(1).lower() if em else None, "role": role,
                        "value": number_value(num.group(0)) if num else None})
    out.sort(key=lambda t: t["at"])
    # 'od' alone ('u iznosu od', 'zahtjev od 3 člana') is no endpoint unless a 'do' closes the band after it
    for i, t in enumerate(out):
        if t["endpoint"] == "od":
            nxt = out[i + 1] if i + 1 < len(out) else None
            if not (nxt and nxt["kind"] == t["kind"] and nxt["endpoint"] == "do" and nxt["at"] - t["end"] < 12):
                t["endpoint"] = None
    return out


def shaped(ts: list[dict]) -> list[dict]:
    """The threshold-shaped occurrences: an endpoint word, and neither a deadline or term ('u roku od', 'na period
    od') nor a sanction range ('kaznom od … do …'), which are outcome values, not conditions."""
    return [t for t in ts if t["endpoint"] and t["role"] == "threshold"]


def dead_leads(text: str) -> list[dict]:
    """A sentence whose lower bound of one measure kind is not below its upper bound, joined by ' i ': a lead for
    `dead_rule` (two conditions that cannot hold together), to be read, never a finding."""
    leads = []
    for s in SENT.split(text):
        ts = [t for t in shaped(thresholds(s)) if t["value"] is not None and t["kind"] != "date"]
        for i, lo in enumerate(ts):
            for hi in ts[i + 1:]:
                between = s[lo["end"]:hi["at"]]
                # one condition joined by 'i' ('više od 10 … i manje od 5'), not a list of bands (',', ';', ' - ')
                if lo["kind"] != hi["kind"] or " i " not in between or " ili " in between \
                        or re.search(r"[,;]| - |\d", between) or len(between) > 60:
                    continue
                a, b = (lo, hi) if lo["endpoint"] in LOWER and hi["endpoint"] in UPPER else \
                       (hi, lo) if hi["endpoint"] in LOWER and lo["endpoint"] in UPPER else (None, None)
                if a and a["value"] >= b["value"] and a["endpoint"] not in ("od", "nakon") and b["endpoint"] != "prije":
                    leads.append({"words": s[lo["at"]:hi["at"] + len(hi["words"])][:200],
                                  "lower": f"{a['endpoint']} {a['words']}", "upper": f"{b['endpoint']} {b['words']}"})
    return leads


def schedule_cites(root: Path = ROOT) -> dict[str, dict[str, list[str]]]:
    """act dir -> article -> ids of the discovery schedules whose rules or `outside` cite it."""
    out: dict[str, dict[str, set]] = defaultdict(lambda: defaultdict(set))
    for p in sorted((root / "scripts/discovery/schedules").glob("*.json")):
        sch = json.loads(p.read_text(encoding="utf8"))
        cites = [r["cite"] for r in sch.get("rules", [])] + [o.get("cite", "") for o in sch.get("outside", [])]
        for c in cites:
            m = re.match(r"čl\. \d+[a-z]?", c or "")
            if m:
                out[sch["act_dir"]][m.group(0)].add(sch["id"])
    return {a: {k: sorted(v) for k, v in d.items()} for a, d in out.items()}


def fingerprint(d: Path) -> str:
    h = hashlib.sha256()
    for name in ("articles.jsonl", "norms.jsonl", "coverage.jsonl"):
        p = d / name
        h.update(name.encode() + b"\0" + (p.read_bytes() if p.exists() else b"") + b"\0")
    return h.hexdigest()


def triage(act: str, root: Path = ROOT, sched: dict | None = None) -> dict:
    from ledger import domain_of  # scripts/ledger/ledger.py
    d = root / "corpus" / act
    meta = json.loads((d / "meta.json").read_text(encoding="utf8"))
    arts = read_jsonl(d / "articles.jsonl")
    norms = read_jsonl(d / "norms.jsonl")
    modality: dict[str, set] = defaultdict(set)
    for n in norms:
        modality[n["article"]].add(n["modality"])
    sched = schedule_cites(root) if sched is None else sched
    covered = sched.get(act, {})

    signals: dict[str, int] = defaultdict(int)
    per_art: dict[tuple, dict] = {}
    art_refs: dict[str, set] = defaultdict(set)
    art_flags: dict[str, set] = defaultdict(set)
    finite, joint, dead, n_units = [], [], [], 0
    exceptions_to: dict[str, set] = defaultdict(set)
    for art, cite, text, lead in units(arts):
        n_units += 1
        mods = modality.get(cite) or modality.get(re.sub(r" tač\. .*$", "", cite)) or set()
        full = f"{lead} {text}" if lead else text
        ts = thresholds(text)
        for t in ts:
            signals[t["kind"]] += 1
        dl = DEADLINE.findall(text)
        signals["deadline"] += len(dl)
        cond = shaped(ts)
        signals["sanction"] += sum(1 for t in ts if t["role"] == "sanction")
        if PERMISSION.search(text) or "permission" in mods:
            art_flags[art].add("permission")
        if mods & {"obligation", "prohibition"}:
            art_flags[art].add("duty")
        if SET.search(text):
            art_flags[art].add("set")
            signals["set"] += 1
        if EXCEPTION.search(text):
            art_flags[art].add("exception")
            signals["exception"] += 1
            for m in EXCEPTION_TO.finditer(text):
                exceptions_to[art].add(cite)
        if COMPUTED.search(text) and ts:
            art_flags[art].add("computed?")
        if DEFINITION.search(text) or "definition" in mods:
            signals["definition"] += 1
        if CATEGORY.search(text) and mods & {"obligation", "prohibition", "permission"}:
            signals["category"] += 1
            finite.append(cite)
        if COMPOSITION.search(full):
            signals["composition"] += 1
            joint.append(cite)
        for lead_ in dead_leads(text):
            dead.append({"provision": cite, **lead_})
        for r in REF_ARTICLE.findall(text):
            if f"čl. {r}" != art and "zakona o" not in text[text.find(r):text.find(r) + 60].lower():
                art_refs[art].add(f"čl. {r}")
        for kind in sorted({t["kind"] for t in cond}):
            g = per_art.setdefault((art, kind), {"article": art, "measure": kind, "provisions": [], "thresholds": 0,
                                                 "bands": 0, "modalities": set()})
            k = [t for t in cond if t["kind"] == kind]
            if cite not in g["provisions"]:
                g["provisions"].append(cite)
            g["thresholds"] += len(k)
            ends = {t["endpoint"] in LOWER for t in k} | ({True} if any(t["endpoint"] == "od" for t in k) else set())
            if len(k) >= 2 and ends == {True, False}:
                g["bands"] += 1
            g["modalities"] |= mods
    # join an article to the articles its units cite when both hold groups of the same measure kind
    groups = []
    for (art, kind), g in sorted(per_art.items(), key=lambda kv: (_artkey(kv[0][0]), kv[0][1])):
        linked = sorted(r for r in art_refs.get(art, ()) if (r, kind) in per_art)
        n = len(g["provisions"])
        eligible = n >= 2 or (g["bands"] >= 1 and linked) or bool(linked)
        reason = (f"{n} provisions with {kind} conditions" if n >= 2 else
                  f"cites {', '.join(linked)} with {kind} conditions" if linked else
                  f"one provision with {kind} conditions, nothing in the act to compare on a grid")
        flags = sorted(art_flags[art] | ({"exception elsewhere"} if any(art == a for a in exceptions_to) else set()))
        if {"permission", "duty"} <= set(flags):
            flags.append("mixed")
        cov = covered.get(art, [])
        tool = SCHEDULE_TOOL.get(kind, "unsupported")
        groups.append({"id": f"{art}/{kind}", "article": art, "measure": kind, "provisions": g["provisions"],
                       "thresholds": g["thresholds"], "bands": g["bands"], "modalities": sorted(g["modalities"]),
                       "linked": linked, "flags": flags, "eligible": eligible, "reason": reason, "covered_by": cov,
                       "tool": tool})
    eligible = [g for g in groups if g["eligible"]]
    open_ = [g for g in eligible if not g["covered_by"]]
    dom = domain_of(act)
    score = DOMAIN_WEIGHT.get(dom, 2) * (3 * len(open_) + sum(1 for g in open_ if {"set", "mixed"} & set(g["flags"]))
                                         + len(set(joint)) // 2 + 5 * len(dead))
    return {
        "act": act, "title": meta.get("title", ""), "jurisdiction": meta.get("jurisdiction", act.split("/")[0]),
        "rank": meta.get("rank", ""), "version": meta.get("gazette", ""), "domain": dom,
        "fingerprint": fingerprint(d), "norms": len(norms), "units": n_units,
        "signals": dict(sorted(signals.items())),
        "groups": groups,
        "leads": {"threshold_grid": [g["id"] for g in open_],
                  "finite_case": sorted(set(finite), key=_citekey),
                  "joint_compliance": sorted(set(joint), key=_citekey),
                  "dead_rule": dead,
                  "definition_defect": signals.get("definition", 0)},
        "counts": {"groups": len(groups), "eligible": len(eligible), "covered": len(eligible) - len(open_),
                   "awaiting_schedule": len(open_)},
        "priority": score,
    }


def _artkey(art: str) -> tuple:
    m = re.match(r"čl\. (\d+)([a-z]?)", art)
    return (int(m.group(1)), m.group(2)) if m else (10 ** 6, art)


def _citekey(c: str) -> tuple:
    return (_artkey(c), c)


def act_id(a: str, root: Path = ROOT) -> str:
    """An act directory given as a path (absolute, relative to the working directory or to the repository) or as
    `<jurisdiction>/<act>` under corpus/."""
    p = Path(a)
    for cand in (p, root / a, root / "corpus" / a):
        if (cand / "meta.json").exists():
            return cand.resolve().relative_to((root / "corpus").resolve()).as_posix()
    raise SystemExit(f"no act at {a}")


def outstanding_acts(technique: str | None, domain: str | None, jurisdiction: str | None, root: Path = ROOT) -> list[str]:
    """Acts the coverage ledger lists open (documentation/ledger/outstanding.jsonl) with extracted norms."""
    out = []
    for row in read_jsonl(root / "documentation/ledger/outstanding.jsonl"):
        if domain and row["domain"] != domain or jurisdiction and row["jurisdiction"] != jurisdiction:
            continue
        if technique and technique not in row["open"]:
            continue
        if (root / "corpus" / row["act"] / "norms.jsonl").exists():
            out.append(row["act"])
    return out


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("acts", nargs="*")
    ap.add_argument("--outstanding", action="store_true", help="take the acts from the ledger's outstanding work")
    ap.add_argument("--technique")
    ap.add_argument("--domain")
    ap.add_argument("--jurisdiction")
    ap.add_argument("--limit", type=int)
    ap.add_argument("--summary", action="store_true", help="a ranked Markdown table instead of JSON lines")
    args = ap.parse_args(argv)
    acts = [act_id(a) for a in args.acts]
    if args.outstanding:
        acts += [a for a in outstanding_acts(args.technique, args.domain, args.jurisdiction) if a not in acts]
    sched = schedule_cites()
    rows = sorted((triage(a, sched=sched) for a in acts), key=lambda r: (-r["priority"], r["act"]))
    if args.limit:
        rows = rows[:args.limit]
    if args.summary:
        print("| Act | Domain | Priority | Eligible groups | Covered | Awaiting schedule | Finite | Joint | Dead-rule leads |")
        print("|---|---|---:|---:|---:|---:|---:|---:|---:|")
        for r in rows:
            c, lead = r["counts"], r["leads"]
            print(f"| {r['act']} | {r['domain']} | {r['priority']} | {c['eligible']} | {c['covered']} | "
                  f"{c['awaiting_schedule']} | {len(lead['finite_case'])} | {len(lead['joint_compliance'])} | "
                  f"{len(lead['dead_rule'])} |")
    else:
        for r in rows:
            print(json.dumps(r, ensure_ascii=False, sort_keys=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
