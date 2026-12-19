#!/usr/bin/env python3
"""Compare this corpus with Lexifina's public Bosnian law repositories (MH-659).

Reads clones of the lexifina/bosnia-*-law repositories (read only, as data; nothing is
taken from them into corpus/) and this repository's corpus/*/*/meta.json, and writes one
JSON report:

- per legal order: how many acts Lexifina holds (text folders) and indexes (gazette or
  register records without text), how many of ours it holds;
- `overlap`: each of our acts with the Lexifina folder whose title is the same after
  normalisation (case, diacritics, Cyrillic script, punctuation);
- `amending_leads`: acts in Lexifina (text or index record) whose title amends, repeals or
  corrects one of our acts ("Zakon o izmjenama ... Zakona o X") and whose gazette number
  does not appear anywhere in that act's meta.json: each is a lead for the maintenance round
  to read, never a finding;
- `missing_laws`: base laws (no amending act) in Lexifina's text folders for a legal order
  we cover and not in our corpus, with the roadmap domain their title names, if any.

Usage:
  python3 -I scripts/lexifina/compare_bih.py --lexifina DIR [--out FILE]

DIR holds the clones under their repository names. Run Python with -I: the clones are
untrusted input and are only read as text.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

# Lexifina repository -> our jurisdiction code (None: a canton we do not cover).
REPOS = {
    "bosnia-and-herzegovina-law": "state",
    "bosnia-federation-law": "fbih",
    "bosnia-republika-srpska-law": "rs",
    "bosnia-brcko-law": "brcko",
    "bosnia-tuzla-canton-law": "canton-tuzlanski",
    "bosnia-zenica-doboj-canton-law": "canton-zenicko-dobojski",
    "bosnia-bosnian-podrinje-canton-law": "canton-bosansko-podrinjski",
    "bosnia-central-bosnia-canton-law": "canton-srednjobosanski",
    "bosnia-canton-10-law": "canton-10",
}

# Top folders that hold no legislation (case law, bills, rulings, tooling).
SKIP_TOP = {
    ".git", "data", "registry", "tools", "visualisations", "vulnerabilities", "caselaw",
    "sudska-praksa", "bill", "odluke-tela", "international",
}
# Top folders that hold index records (title and gazette, no text).
INDEX_TOP = {"sluzbene-novine", "sluzbeni-glasnik", "propisi"}

CYR = dict(zip(
    "абвгдђежзијклљмнњопрстћуфхцчџшАБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШ",
    ["a", "b", "v", "g", "d", "dj", "e", "z", "z", "i", "j", "k", "l", "lj", "m", "n", "nj", "o",
     "p", "r", "s", "t", "c", "u", "f", "h", "c", "c", "dz", "s"] * 2,
))

# Roadmap domains (docs/roadmap.md, phase 4 and cantons) by words of a law's title.
DOMAINS = [
    ("administrative procedure", r"upravn\w* postup|upravnim sporovima|upravnih sporova"),
    ("labour", r"\bradu\b|\brada\b|radnim odnos|zaposlen|drzavnoj sluzbi|drzavnih sluzbenika|namjestenik"),
    ("taxes", r"porez|doprinos|akciz|taks|fiskal|carin"),
    ("company law", r"privrednim drustvima|privrednih drustava|preduzecima|registraciji poslovnih"),
    ("civil procedure", r"parnicnom postupku|parnicnog postupka|izvrsnom postupku|vanparnicn"),
    ("criminal procedure", r"krivicnom postupku|krivicnog postupka|krivicni zakon|kazneni zakon|kaznenom postupku"),
    ("misdemeanours", r"prekrsaj"),
    ("personal data", r"zastiti licnih podataka|zastiti podataka o licnosti"),
    ("public procurement", r"javnim nabavkama|javnih nabavki|koncesij"),
    ("banking and AML", r"bankama|banaka|pranja novca|finansiranja terorist|mikrokreditn|leasing"),
    ("health insurance", r"zdravstvenom osiguranju|zdravstvenog osiguranja|zdravstvenoj zastiti"),
    ("pensions", r"penzij|mirovinsk"),
    ("inheritance and property", r"nasljedjivanju|nasljedivanju|stvarnim pravima|vlasnickopravnim|eksproprijacij|gradjevinsko zemljiste|zemljisnim knjigama"),
    ("education", r"obrazovanj|visokom obrazovanju|osnovnom|srednjem|predskolsk|udzbenic"),
    ("health", r"zdravstv|lijekovima|apotekarsk"),
    ("police", r"policij|unutrasnjih poslova"),
    ("spatial planning", r"prostornom uredjenju|prostornog uredjenja|gradjenju|gradjevin"),
]

AMEND_RE = re.compile(
    r"^(?:zakon|pravilnik|odluka|uputstvo|uredba|naredba|statut|poslovnik|pravila|instrukcija)"
    r" o (?:izmjen\w*|izmjeni|dopun\w*|izmjenama i dopunama|izmjeni i dopuni|izmjeni i dopunama|izmjenama i dopuni"
    r"|prestanku vazenja|ispravci|ispravc\w*|autenticnom tumacenju)\b"
)
GENITIVE = {
    "zakon": "zakona", "pravilnik": "pravilnika", "odluka": "odluke", "uputstvo": "uputstva",
    "uredba": "uredbe", "naredba": "naredbe", "statut": "statuta", "poslovnik": "poslovnika",
    "pravila": "pravila", "instrukcija": "instrukcije", "ustav": "ustava", "kodeks": "kodeksa",
}


def norm(text: str) -> str:
    """Lower case, Latin script, no diacritics, no punctuation, single spaces."""
    text = "".join(CYR.get(ch, ch) for ch in text)
    text = text.replace("đ", "dj").replace("Đ", "dj")
    text = unicodedata.normalize("NFKD", text)
    text = "".join(ch for ch in text if not unicodedata.combining(ch)).lower()
    text = re.sub(r"\([^)]*\)", " ", text)  # "(Br. 06/22)", "(prečišćeni tekst)"
    text = re.sub(r"[^a-z0-9 ]+", " ", text)
    text = re.sub(r"\s+", " ", text).strip()
    first, _, rest = text.partition(" ")  # gazette indexes print "Odluku o ..." (accusative)
    return f"{ACCUSATIVE.get(first, first)} {rest}".strip()


ACCUSATIVE = {"odluku": "odluka", "uredbu": "uredba", "naredbu": "naredba", "instrukciju": "instrukcija"}
SUFFIX_RE = re.compile(
    r"\b(?:u |na podrucju )?(?:bosne i hercegovine|bosni i hercegovini|bih|federacije|federaciji|republike srpske"
    r"|republici srpskoj|brcko distrikta|brcko distriktu)\b")


def loose(title_norm: str) -> str:
    """The title without the legal order's name ('... u Brčko distriktu Bosne i Hercegovine')."""
    text = SUFFIX_RE.sub(" ", title_norm)
    text = re.sub(r"\b(?:dr|drugim)\b", " ", text)
    return re.sub(r"\s+", " ", text).strip()


def object_key(title_norm: str) -> str | None:
    """'zakon o upravnom postupku' -> 'zakona o upravnom postupku' (the genitive an amending title uses)."""
    first, _, rest = title_norm.partition(" ")
    gen = GENITIVE.get(first)
    return f"{gen} {rest}" if gen and rest else None


def git_head(repo: Path) -> str | None:
    try:
        out = subprocess.run(["git", "-C", str(repo), "rev-parse", "HEAD"], capture_output=True,
                             text=True, check=True)
    except (OSError, subprocess.CalledProcessError):
        return None
    return out.stdout.strip()


def gazette_from_path(rel: str) -> str | None:
    """'zakon/2010/sg012-183639' -> '12/10'; 'zakon/2014/sn001-2' -> '1/14'."""
    m = re.search(r"/(\d{4})/(?:sg|sn|dv|sl)(\d{1,3})\b", "/" + rel)
    if not m:
        return None
    return f"{int(m.group(2))}/{m.group(1)[2:]}"


INDEX_GAZ = re.compile(r"(?:\bbroj|Objavljeno|Објављено)\b[^0-9\n]*?(\d{1,3})/(\d{2,4})", re.IGNORECASE)


def read_first_lines(path: Path, n: int = 14) -> list[str]:
    try:
        with path.open(encoding="utf-8", errors="replace") as fh:
            return [next(fh, "") for _ in range(n)]
    except OSError:
        return []


def load_lexifina(base: Path) -> dict:
    result = {}
    for name, juris in REPOS.items():
        repo = base / name
        if not repo.is_dir():
            continue
        acts, index = [], []
        for dirpath, dirnames, filenames in os.walk(repo):
            rel = os.path.relpath(dirpath, repo)
            top = rel.split(os.sep)[0]
            if top in SKIP_TOP:
                dirnames[:] = []
                continue
            if "README.md" not in filenames or rel == ".":
                continue
            lines = read_first_lines(Path(dirpath) / "README.md")
            if not lines or not lines[0].startswith("# "):
                continue
            title = lines[0][2:].strip()
            url = None
            for line in lines[1:]:
                m = re.search(r"<(https?://[^>]+)>", line)
                if m:
                    url = m.group(1)
                    break
            if top in INDEX_TOP:
                gaz = None
                for line in lines:
                    m = INDEX_GAZ.search(line)
                    if m:
                        year = m.group(2)
                        gaz = f"{int(m.group(1))}/{year[-2:]}"
                        break
                index.append({"title": title, "path": rel, "gazette": gaz, "url": url})
                dirnames[:] = []
                continue
            others = [f for f in filenames if f.endswith(".md") and f != "README.md"]
            if not others:
                continue
            acts.append({"title": title, "path": rel, "kind": top, "gazette": gazette_from_path(rel),
                         "url": url, "files": len(others)})
            dirnames[:] = [d for d in dirnames if not d.startswith(".")]
        meta = {}
        cj = repo / "corpus.json"
        if cj.exists():
            c = json.loads(cj.read_text(encoding="utf-8"))
            meta = {k: c.get(k) for k in ("history", "coverage", "publisher", "record_to")}
        result[name] = {"jurisdiction": juris, "commit": git_head(repo), "meta": meta,
                        "acts": acts, "index": index}
    return result


def load_ours() -> list[dict]:
    acts = []
    for meta_path in sorted(ROOT.glob("corpus/*/*/meta.json")):
        m = json.loads(meta_path.read_text(encoding="utf-8"))
        acts.append({
            "dir": str(meta_path.parent.relative_to(ROOT)),
            "jurisdiction": m.get("jurisdiction"),
            "rank": m.get("rank"),
            "title": m.get("title", ""),
            "gazette": m.get("gazette", ""),
            "meta_text": json.dumps(m, ensure_ascii=False),
        })
    return acts


JURIS_TAIL = (r"(?: bosne i hercegovine| federacije bosne i hercegovine| republike srpske| brcko distrikta bosne i"
              r" hercegovine| brcko distrikta bih| u bosni i hercegovini| u federaciji bosne i hercegovine"
              r"| u republici srpskoj| u brcko distriktu bosne i hercegovine)?")


def year_of(gaz: str) -> int:
    yy = int(gaz.split("/")[1][-2:])
    return 1900 + yy if yy >= 90 else 2000 + yy


def first_year(gazette: str) -> int | None:
    m = re.search(r"(?<![0-9])\d{1,3}/(\d{2}(?:\d{2})?)(?![0-9])", gazette)
    return year_of("0/" + m.group(1)) if m else None


def gazette_mentioned(gaz: str, text: str) -> bool:
    """Is issue 'N/YY' named in our meta.json (as N/YY or N/YYYY)?"""
    num, yy = gaz.split("/")
    pat = rf"(?<![0-9]){num}/(?:20|19)?{yy}(?![0-9])"
    return re.search(pat, text) is not None


def domain_of(title_norm: str) -> str | None:
    for name, pat in DOMAINS:
        if re.search(pat, title_norm):
            return name
    return None


def compare(lex: dict, ours: list[dict]) -> dict:
    by_juris: dict[str, list[dict]] = {}
    for a in ours:
        by_juris.setdefault(a["jurisdiction"], []).append(a)

    summary, overlap, leads, missing = [], [], [], []
    for repo, data in lex.items():
        juris = data["jurisdiction"]
        mine = by_juris.get(juris, [])
        lex_by_title: dict[str, list[dict]] = {}
        lex_by_loose: dict[str, list[dict]] = {}
        for act in data["acts"]:
            lex_by_title.setdefault(norm(act["title"]), []).append(act)
            lex_by_loose.setdefault(loose(norm(act["title"])), []).append(act)
        index_titles = {norm(x["title"]) for x in data["index"]}
        index_titles |= {loose(t) for t in index_titles}
        matched = indexed = 0
        our_titles = set()
        our_loose = {loose(norm(a["title"])) for a in mine}
        for a in mine:
            t = norm(a["title"])
            our_titles.add(t)
            hits, how = lex_by_title.get(t, []), "title"
            if not hits:
                hits, how = lex_by_loose.get(loose(t), []), "loose"
            if not hits and (t in index_titles or loose(t) in index_titles):
                indexed += 1
            if hits:
                matched += 1
                overlap.append({"ours": a["dir"], "gazette": a["gazette"], "match": how,
                                "lexifina": [{"repo": repo, "path": h["path"], "gazette": h["gazette"],
                                              "url": h["url"]} for h in hits]})
            key = object_key(t)
            if not key:
                continue
            base_year = first_year(a["gazette"])
            seen = set()
            for rec, src in [(x, "text") for x in data["acts"]] + [(x, "index") for x in data["index"]]:
                rt = norm(rec["title"])
                m = AMEND_RE.match(rt)
                # the act amended must follow the amending words directly ("Pravilnik o izmjenama Pravilnika
                # o primjeni Zakona o X" amends the rulebook, not Zakon o X), and nothing but the legal order's
                # name may follow it ("Zakona o porezu na dobit" must not catch "... na dobit banaka")
                if not m or not re.fullmatch(rf"(?:i dopun\w* |i izmjen\w* )?{re.escape(key)}{JURIS_TAIL}",
                                             rt[m.end():].strip()):
                    continue
                gaz = rec.get("gazette")
                if gaz and gazette_mentioned(gaz, a["meta_text"]):
                    continue
                if gaz and base_year and year_of(gaz) < base_year:
                    continue  # amends an earlier act of the same title
                if (gaz or rec["path"]) in seen:
                    continue  # the same act in another language edition
                seen.add(gaz or rec["path"])
                leads.append({"ours": a["dir"], "repo": repo, "source": src, "title": rec["title"],
                              "gazette": gaz, "path": rec["path"], "url": rec.get("url")})
        base_laws = [x for x in data["acts"] if x["kind"] == "zakon" and not AMEND_RE.match(norm(x["title"]))]
        if juris in by_juris:
            for x in base_laws:
                t = norm(x["title"])
                if t in our_titles or loose(t) in our_loose:
                    continue
                missing.append({"jurisdiction": juris, "title": x["title"], "gazette": x["gazette"],
                                "path": x["path"], "domain": domain_of(t), "url": x["url"]})
        summary.append({"repo": repo, "jurisdiction": juris, "commit": data["commit"], **data["meta"],
                        "text_folders": len(data["acts"]), "index_records": len(data["index"]),
                        "base_laws": len(base_laws), "our_acts": len(mine), "ours_held": matched,
                        "ours_indexed_only": indexed})
    return {"summary": summary, "overlap": overlap, "amending_leads": leads, "missing_laws": missing}


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--lexifina", required=True, type=Path, help="folder holding the clones")
    ap.add_argument("--out", type=Path, default=ROOT / "documentation/lexifina/mh-659-compare.json")
    args = ap.parse_args(argv)
    lex = load_lexifina(args.lexifina)
    if not lex:
        print(f"no lexifina/bosnia-*-law clone under {args.lexifina}", file=sys.stderr)
        return 1
    report = compare(lex, load_ours())
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text(json.dumps(report, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    for row in report["summary"]:
        print(f"{row['repo']}: {row['text_folders']} text, {row['index_records']} index, "
              f"ours held {row['ours_held']}, indexed only {row['ours_indexed_only']}, of {row['our_acts']}")
    print(f"overlap {len(report['overlap'])}, amending leads {len(report['amending_leads'])}, "
          f"missing base laws {len(report['missing_laws'])}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
