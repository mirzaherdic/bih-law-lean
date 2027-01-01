#!/usr/bin/env python3
"""Ingests the FBiH laws on payment services and on electronic money, Službene novine Federacije BiH 59/26 (MH-3142).

  python3 scripts/corpus/fbih_payment_laws.py [--offline] [--only SLUG]

The texts are the Federal Ministry of Finance's DOCX files ('Zakoni', https://www.fmf.gov.ba/Content/Read/zakoni). Each file is checked
against its SHA-256, so a changed file stops the build. Every word of the source is checked to be in the entries.
Python 3 standard library only.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_act  # noqa: E402
import legal_domains  # noqa: E402

ISSUE = "MH-3142"
PAGE = "https://www.fmf.gov.ba/Content/Read/zakoni"
OPEN = "https://www.fmf.gov.ba/Content/Open/"
READ = "gazette_toc.py --gazette fbih --from 2026 --to 2026, read 2027-01-01 up to issue 101/26"
PUBLISHED = {"issue": "59/26", "date": "2026-08-05", "source": f"act list of Službene novine FBiH 59/26 on sluzbenilist.ba (gazette_toc.py, {ISSUE}), which lists the ukaz"}
COMMON = [
    "Text: the Federal Ministry of Finance's DOCX file (fmf.gov.ba, 'Zakoni'), headed '(„Službene novine Federacije BiH“, broj: 59/26)'; a retyped text, not the gazette page. The gazette page needs a "
    "subscription and was not read.",
    f"Act lists of Službene novine FBiH on sluzbenilist.ba ({READ}): no amending act, no correction and no implementing act of this law.",
]
IN_FORCE = {"date": "2026-08-13", "evidence": "reckoned", "rule": "published_plus_8"}
ENDS = {"unrepealed": f"act lists of Službene novine FBiH ({READ}): no repealing act"}

ACTS = [
    {
        "slug": "zakon-o-platnim-uslugama", "title": "Zakon o platnim uslugama", "file": "102950?n=Zakon_o_platnim_uslugama.docx",
        "sha": "2d8b5865c00adc05a4c27f5c7db60e98ecdca995314bd6f123d2b801c8faacbb", "articles": 139, "numbering": False,
        # Spaces the file leaves out between two words.
        "replace": [("dostupnogizvora", "dostupnog izvora"), ("ozahtjevu", "o zahtjevu"), ("Agencijaizdaje", "Agencija izdaje"),
                    ("savažećim", "sa važećim"), ("obavijestitiAgenciju", "obavijestiti Agenciju")],
        "join": [],
        "notes": [
            "In force on the eighth day after publication (13. 8. 2026); applied 'nakon isteka šest mjeseci od dana njegovog stupanja na snagu' (čl. 139). On the day application starts, the Zakon o platnim "
            "transakcijama 32/00, 28/03 ends (čl. 138; its ingest: MH-3146). Until then that law governs.",
            "Division titles: 'Odjeljak C.' of Poglavlje III and its 'Pododjeljak 1)' to '8)' (čl. 80 to 110) are in `part`.",
            "Implementing acts ordered: the Ministry's on the form and content of payment orders, in three months (čl. 136 st. 1); the Agency's, in six months (čl. 136 st. 3, 4). None is in the act lists to 101/26.",
            "Kept as printed: čl. 7 tač. g podtač. 2 and 4 cite 'podtačke a)' and 'podtačke c)' of a list numbered 1) to 7); čl. 8 st. 1 names the exemption of čl. 7 tač. k also as 'tačka i)'; čl. 41 st. 8 'iz člana "
            "st. (3) i (4) ovog člana'; čl. 47 st. 1 and 48 st. 2 cite čl. 64 st. 7 (the published tariff) for informing the payer; čl. 127 st. 1 tač. eee 'člana 77. stav (2) ovog člana'; čl. 128 st. 1 cites 'člana 7. "
            "stav (1)' of an article with one unnumbered paragraph; čl. 129 st. 1 tač. c cites čl. 135 for the elements of a payment order, which čl. 136 st. 1 leaves to the Ministry.",
        ],
        "validity": {
            "in_force": {**IN_FORCE, "article": "čl. 139", "words": "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u"},
            "applies_from": {
                "unknown": "čl. 139 counts the start of application in months from the entry into force ('a počet će se primjenjivati nakon isteka šest mjeseci od dana njegovog stupanja na snagu': six months from "
                           "13 August 2026, which leads to 13 February 2027, or to the day after it if the last day itself must have expired); validity.py has no rule that counts months, so the day is not recorded as reckoned",
                "decided_by": "a month-counting rule in scripts/corpus/validity.py, or an official statement of the day"},
            "ends": ENDS, "issue": ISSUE,
        },
    },
    {
        "slug": "zakon-o-elektronskom-novcu", "title": "Zakon o elektronskom novcu", "file": "102948?n=Zakon_o_elektronskom_novcu.docx",
        "sha": "3bd577041e87afe947f1f07f462ae04b741882c25fd1054978182ee73a0aab68", "articles": 76, "numbering": True,
        "replace": [("IZDAVALACA ELEKTRONSKOG NOVCA POGLAVLJE I.", "IZDAVALACA ELEKTRONSKOG NOVCA\nPOGLAVLJE I.")],
        # Sentences the file breaks over two Word paragraphs: the end of the one, the start of the other.
        "join": [("o namjeri", "početka izdavanja"), ("u skladu sa članom", "14. ovog zakona."), ("maksimalni iznos", "poštanskog elektronskog"),
                 ("kapitala iz člana", "21. stav (1)"), ("kapitalnih zahtjeva", "izračunatih u skladu"), ("društava iz člana", "28. ovog zakona"),
                 ("a u oba", "slučaja ta sredstva"), ("do 31.05.", "tekuće godine"), ("okolnostima iz stava", "(6) ovog člana"),
                 ("stav (1) tač.", "a) i b) ovog zakona."), ("potrebni za", "postupke koje provode"), ("članom 17. stav", "(5) ovog zakona;"),
                 ("suprotno čl. 18. i", "19. ovog zakona;"), ("u skladu sa članom", "44. stav (1)"), ("članom 5. stav", "(2) ovog zakona.")],
        "notes": [
            "In force on the eighth day after publication (13. 8. 2026), and applied from then: čl. 75 names no other day. The laws it leans on (payment services, payment accounts, 59/26) have their own dates.",
            "75 numbered articles and čl. 5a (postal electronic money), which the law as first published already has.",
            "The numbers of paragraphs '(1)' and items 'a)', '1)' are Word's automatic numbering, written into the text.",
            "Implementing acts ordered: the Agency's, in six months from the entry into force (čl. 74). None is in the act lists to 101/26.",
            "Kept as printed: čl. 27 st. 2 tač. d cites čl. 58 (reporting on the execution of a decision) for 'naloge i mjere'; čl. 39 st. 5 speaks of a 'hibridna platna institucija', where the law's own term is 'hibridno "
            "društvo'; čl. 6 st. 3 tač. a 'zahtjeva' for 'zahtijeva'; čl. 27 st. 5 'dozove'; čl. 71 st. 2 'kaznit će i'.",
        ],
        "validity": {
            "in_force": {**IN_FORCE, "article": "čl. 75", "words": "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u"},
            "applies_from": {"date": "2026-08-13", "evidence": "reckoned", "rule": "from_in_force", "article": "čl. 75",
                             "words": "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u"},
            "ends": ENDS, "issue": ISSUE,
        },
    },
]


def squeeze(text: str) -> str:
    return re.sub(r"\s+", "", text)


def download(act: dict) -> bytes:
    """The server answers only a request that names the page it is linked from."""
    request = urllib.request.Request(OPEN + act["file"], headers={"User-Agent": "Mozilla/5.0", "Referer": PAGE})
    with urllib.request.urlopen(request, timeout=60) as answer:
        return answer.read()


def repair(act: dict, lines: list[str]) -> tuple[list[str], list[str]]:
    notes = []
    for old, new in act["replace"]:
        if sum(line.count(old) for line in lines) != 1:
            raise SystemExit(f"{act['slug']}: {old!r} is not there once")
        lines = [part for line in lines for part in line.replace(old, new).split("\n")]
    if act["replace"]:
        notes.append("Missing space or line break written: " + "; ".join(f"'{old}' read '{new}'".replace("\n", " / ") for old, new in act["replace"]) + ".")
    for end, start in act["join"]:
        at = [i for i in range(1, len(lines)) if lines[i - 1].endswith(end) and lines[i].startswith(start)]
        if len(at) != 1:
            raise SystemExit(f"{act['slug']}: break {end!r} / {start!r} found {len(at)} times")
        lines[at[0] - 1:at[0] + 1] = [lines[at[0] - 1] + " " + lines[at[0]]]
    if act["join"]:
        notes.append(f"Lines the file breaks inside a sentence joined ({len(act['join'])}×): " + "; ".join(f"'{a}' / '{b}'" for a, b in act["join"]) + ".")
    return lines, notes


def split(lines: list[str]) -> list[dict]:
    """fetch_act's split; an 'Odjeljak' right above a 'Pododjeljak', which it does not read as titles, goes to `part` here."""
    rest, sections, section, sub = [], {}, None, None
    for i, line in enumerate(lines):
        if line.startswith("Pododjeljak "):
            sub = line
        elif line.startswith("Odjeljak ") and lines[i + 1].startswith("Pododjeljak "):
            section = line
        else:
            if line.startswith(("DIO ", "POGLAVLJE ", "Odjeljak ")):
                section = sub = None
            if sub and (number := re.match(r"Član (\d+[a-z]?) ?\.", line)):
                sections["čl. " + number[1]] = f"{section} / {sub}"
            rest.append(line)
    articles = fetch_act.split_articles(rest)
    for article in articles:
        if article["article"] in sections:
            article["part"] = re.sub(r" / Odjeljak .*$", "", article["part"]) + " / " + sections[article["article"]]
    return articles


def build(act: dict, offline: bool) -> None:
    folder = fetch_act.ROOT / "corpus" / "fbih" / act["slug"]
    path = folder / "raw" / act["file"].split("?n=")[1]
    raw = path.read_bytes() if offline else download(act)
    if hashlib.sha256(raw).hexdigest() != act["sha"]:
        raise SystemExit(f"{act['slug']}: the file changed (SHA-256 {hashlib.sha256(raw).hexdigest()}); read it again")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    lines, repairs = repair(act, fetch_act.docx_lines(raw, word_numbering=act["numbering"]))
    lines = lines[lines.index("DIO PRVI - OPĆE ODREDBE"):]
    articles = split(lines)
    problems = fetch_act.check_sequence(articles)
    if problems or len(articles) != act["articles"]:
        raise SystemExit(f"{act['slug']}: {len(articles)} articles, {problems}")
    for article in articles:
        numbers = [int(m[1]) if (m := re.match(r"\((\d+)\) ", p)) else 0 for p in article["paragraphs"]]
        if numbers not in ([0], list(range(1, len(numbers) + 1))):
            raise SystemExit(f"{act['slug']} {article['article']}: paragraphs {numbers}")
    kept = squeeze("".join(a["part"] + a.get("heading", "") + "".join(a["paragraphs"]) for a in articles))
    lost = [line for line in lines if squeeze(re.sub(r"^Član \d+[a-z]? ?\.", "", line)) not in kept]
    if lost:
        raise SystemExit(f"{act['slug']}: lines lost: {lost}")
    meta = {
        "title": act["title"], "jurisdiction": "fbih", "rank": "law", "gazette": "Službene novine Federacije BiH 59/26",
        "source_urls": [OPEN + act["file"]], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": len(articles), "notes": COMMON + act["notes"] + repairs, "published": PUBLISHED, "validity": act["validity"],
    }
    old = folder / "meta.json"
    if old.exists() and (partial := json.loads(old.read_text(encoding="utf8")).get("norms_partial")):
        meta["norms_partial"] = partial
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    if not (folder / "domains.json").exists():
        legal_domains.write_domains(folder, ["Banking and anti-money laundering"], ISSUE)
    print(f"corpus/fbih/{act['slug']}: {len(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS])
    args = parser.parse_args()
    for act in ACTS:
        if args.only in (None, act["slug"]):
            build(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
