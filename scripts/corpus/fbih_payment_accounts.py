#!/usr/bin/env python3
"""Ingests the FBiH law on payment accounts 59/26, the Ministry's rulebook 99/26 and the Banking Agency's decision on fee data 31/21 (MH-3419).

  python3 scripts/corpus/fbih_payment_accounts.py [--offline] [--only KEY] [--compare]

law       the Federal Ministry of Finance's DOCX file; --compare also reads the gazette pages of 59/26 (a PDF with a text layer on feb.ba) and
          prints every word in which the two Bosnian texts differ
rulebook  the gazette pages of 99/26 (PDF on feb.ba, Bosnian text)
fees      the Agency's PDF of the decision as adopted (fba.ba)

Each file is checked against its SHA-256, so a changed file stops the build, and every word of the source is checked to be in the entries.
The five decisions of 96/26, which follow the decision 31/21, have no free text (corpus/sources/fbih--banking.md).
"""
import argparse
import datetime as dt
import difflib
import hashlib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import banking_bylaws  # noqa: E402  (fetch: verifies fba.ba's certificate)
import fetch_act  # noqa: E402
import fbih_internal_payments  # noqa: E402  (download: fmf.gov.ba)
import labour_bylaws  # noqa: E402
import legal_domains  # noqa: E402

ISSUE = "MH-3419"
FEB = "https://feb.ba/wp-content/uploads/2026/"
GAZETTE_LAW = (FEB + "08/Zakon-o-racunima-za-placanje.pdf", "5cdf8dc6f8388e78f3d461b5d35f780f15e5d86baf76b070bc8ec596dc66e4d6")
READ = "gazette_toc.py --gazette fbih, read 2027-01-02 up to issue 101/26"
LOOKALIKE = str.maketrans("јаеосрхЈАЕОСРХМТКВН", "jaeocpxJAEOCPXMTKBH")
NOT_FOUND = ("the five decisions of 96/26 (9. 12. 2026), made under čl. 47, 48, 50 and 52 of the law, whose texts were not found (corpus/sources/fbih--banking.md)")


def listed(issue: str, date: str) -> dict:
    return {"issue": issue, "date": date, "source": f"act list of Službene novine FBiH {issue} on sluzbenilist.ba (gazette_toc.py, {ISSUE})"}


def eighth_day(date: str, article: str, words: str) -> dict:
    return {"date": date, "evidence": "reckoned", "rule": "published_plus_8", "article": article, "words": words}


LAW_FORCE = eighth_day("2026-08-13", "čl. 69", "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u")
FEES_FORCE = eighth_day("2021-04-29", "čl. 9", "Ova odluka stupa na snagu osmog dana od dana objavljivanja u")
UNREPEALED = {"unrepealed": f"act lists of Službene novine FBiH ({READ}): no repealing act"}

ACTS = {
    "law": {
        "slug": "zakon-o-racunima-za-placanje", "title": "Zakon o računima za plaćanje", "rank": "law", "gazette": "59/26", "articles": 70,
        "url": "https://www.fmf.gov.ba/Content/Open/102949?n=Zakon_o_računima_za_plaćanje.docx",
        "sha": "9e45f2ed6788d79a9bab714417353055ee91de971d9a0c7482a0271bc24c49b7", "also": [GAZETTE_LAW[0]],
        "start": "DIO PRVI - OPĆE ODREDBE", "published": listed("59/26", "2026-08-05"),
        "notes": [
            "Text: the Federal Ministry of Finance's DOCX file (fmf.gov.ba, 'Zakoni'), a retyped text. Compared word by word with the Bosnian text on the gazette pages of 59/26 (PDF with a text layer on feb.ba, a private site, used because it "
            "holds a copy of the gazette's pages): no word differs (--compare).",
            f"Act lists of Službene novine FBiH on sluzbenilist.ba ({READ}): no amendment and no correction.",
            "69 numbered articles and čl. 9a (the postal payment account), which the law as first published already has.",
            "In force on the eighth day after publication (13. 8. 2026); on that day it ended the Zakon o unutrašnjem platnom prometu 48/15, 79/15, 4/21 (čl. 68). Čl. 65 gives providers five months from then to align their business.",
            "Earlier bylaws apply until new ones are made, where they do not contradict the law (čl. 66 st. 3, 67 st. 4). Made since: the Ministry's Pravilnik o primjeni pojedinih odredbi Zakona o računima za plaćanje 99/26 (under čl. 6, 7, 22, 41) and "
            + NOT_FOUND + ". Not in the act lists: the Government's decrees (čl. 10 st. 5, 36 st. 8) and the FIA's acts (čl. 27, 28, 30, 35).",
            "Kept as printed: čl. 9a st. 1 ends with an unnumbered sentence and its st. 2 has sentences as items a) to c); čl. 28 st. 1 has no item d); čl. 36 st. 7 cites 'stava (5) ovog zakona'; čl. 41 st. 1 cites čl. 38 st. 5 for the orders; "
            "čl. 59 st. 1 tač. p cites čl. 42 st. 4 for the exempt funds, which čl. 41 st. 4 names; čl. 59 st. 3 tač. e and f cite čl. 47 st. 6 and 7 for duties that stand in st. 5 and 6; čl. 60 st. 1 tač. gg fines a breach of čl. 66 (the making of "
            "bylaws), where the providers' duty is in čl. 65; čl. 61 st. 1 tač. b cites čl. 29 st. 2 for a duty of st. 1; čl. 62 st. 3 tač. b 'ovlaštenu organizaciju', the term of the earlier law.",
        ],
        "validity": {"in_force": LAW_FORCE, "applies_from": {**LAW_FORCE, "rule": "from_in_force"}, "ends": UNREPEALED, "issue": ISSUE},
    },
    "rulebook": {
        "slug": "pravilnik-o-primjeni-pojedinih-odredbi-zakona-o-racunima-za-placanje", "title": "Pravilnik o primjeni pojedinih odredbi Zakona o računima za plaćanje",
        "rank": "bylaw", "gazette": "99/26", "articles": 52, "url": FEB + "12/Pravilnik-o-primjeni-pojedinih-odredbi-Zakona-o-racunima-za-placanje.pdf",
        "sha": "afcb947ad18c9a8d25504d6c08e31042316740f141e4ff30d117c555e3737bd9", "start": "Na osnovu člana 6. stav (9), člana 7.", "end": "Na temelju članka 6. stavka (9)",
        "title_lines": ["PRAVILNIK", "O PRIMJENI POJEDINIH ODREDBI ZAKONA O", "RAČUNIMA ZA PLAĆANJE"], "published": listed("99/26", "2026-12-18"),
        # Lines broken by a column or page, or a title over several lines: the start of the line that continues the one above.
        "join": ["novine Federacije BiH\", broj 59/26) federalni", "I ZATVARANJA RAČUNA ZA PLAĆANJE KOJI NISU", "TEKUĆI RAČUNI", "ZATVARANJE DRUGIH PLATNIH RAČUNA", "I ZATVARANJA TEKUĆIH RAČUNA, KAO I NJIHOVA", "JEDINSTVENA STRUKTURA",
                 "EVIDENCIJE RAČUNA POSLOVNIH SUBJEKATA", "KOJE VODI BANKA", "ZA PRINUDNU NAPLATU", "PRINUDNU NAPLATU", "markama u toj banci na glavni", "Zakona, te blokira druge", "39. Zakona i izvršava", "EVIDENCIJA NALOGA", "- 10 kako slijedi"],
        "notes": [
            "Text: the gazette pages of 99/26 (PDF with a text layer on feb.ba, a private site, used because it holds a copy of the gazette's pages; the Ministry's own list does not have it), Bosnian text.",
            "Of the Federal Minister of Finance (broj 04-02-2-9425/26, 9. 12. 2026), under čl. 6 st. 9, 7 st. 9, 22 st. 5 and 41 st. 6 of the Zakon o računima za plaćanje 59/26.",
            "In force on 26. 12. 2026, applied from 1. 1. 2027 (čl. 52). With its application the Instrukcija o strukturi računa za obavljanje platnih transakcija 52/00 ended (čl. 51); Prilog I takes over its text. The three instructions of 83/15 on "
            "accounts, records and forced collection were ended by instructions of 100/26.",
            f"Act lists of Službene novine FBiH on sluzbenilist.ba ({READ}): no amendment and no correction.",
            "The gazette sets many words of čl. 35 to 48 with Cyrillic letters that look like Latin ones; they are written in Latin letters.",
            "The Prilog I is the entry 'Prilog I': the steps of the calculation and the two worked examples are list items of their paragraphs.",
            "Kept as printed: čl. 30 'transakcijskog računa', the earlier law's term; čl. 31 st. 2 tač. b podtač. 8 has no comma at its end; čl. 34 st. 1 'evidenciju o obavljenim transakcijama na pismeni zahtjev' (a word is missing); čl. 33 st. 1 'u "
            "skladu sa Zakonom'; Prilog I, second example, step 4, '6000123458600' lacks a zero of step 1's number.",
        ],
        "validity": {
            "in_force": eighth_day("2026-12-26", "čl. 52", "Ovaj pravilnik stupa na snagu osmog dana od dana objavljivanja u"),
            "applies_from": {"date": "2027-01-01", "evidence": "text", "article": "čl. 52", "words": "a primjenjivat će se od 1.1.2027. godine"}, "ends": UNREPEALED, "issue": ISSUE},
    },
    "fees": {
        "slug": "odluka-o-sadrzaju-rokovima-i-nacinu-dostavljanja-podataka-za-uporedni-prikaz-naknada-usluga-za-poslovne-subjekte-u-unutrasnjem-platnom-prometu",
        "title": "Odluka o sadržaju, rokovima i načinu dostavljanja podataka za uporedni prikaz naknada usluga za poslovne subjekte u unutrašnjem platnom prometu i međubankarske naknade za transakcije platnim karticama",
        "rank": "bylaw", "gazette": "31/21", "articles": 9, "url": banking_bylaws.FBA + "/upload/docs/1_odluka_uporedni_prikaz_naknada_poslovni_subjekti_usvojeno_uo_15_04_21_bos_XDU.pdf",
        "sha": "4f1e9bb7ea77ee413dc9b3e3d0bb818e313d3ce99bb61dce6c7f3dd059d89967", "start": "Na osnovu čl. 4a. stav (9)", "end": "Broj: U.O.-58-04/21",
        "title_lines": ["ODLUKU", "O SADRŽAJU, ROKOVIMA I NAČINU DOSTAVLJANJA PODATAKA ZA", "UPOREDNI PRIKAZ NAKNADA USLUGA ZA POSLOVNE SUBJEKTE U", "UNUTRAŠNJEM PLATNOM PROMETU I MEĐUBANKARSKE NAKNADE ZA", "TRANSAKCIJE PLATNIM KARTICAMA"],
        "published": listed("31/21", "2021-04-21"), "join": [], "title_below": True,
        "notes": [
            "Text: the Agency's PDF of the act as adopted by its Upravni odbor on 15. 4. 2021 (fba.ba; text layer, Bosnian), not the gazette page; not compared with the gazette.",
            "Decision of the Upravni odbor of the Agencija za bankarstvo FBiH (broj U.O.-58-04/21) under čl. 4a st. 9 and 41a st. 1 of the Zakon o unutrašnjem platnom prometu 48/15, 79/15, 4/21. That law ended on 13. 8. 2026; the decision applies until the Agency's "
            "new act, where it does not contradict the Zakon o računima za plaćanje 59/26 (its čl. 67 st. 1, 4).",
            "The new act is the decision on data for the comparative overview of fees for business users and interbank card fees, 96/26 (9. 12. 2026). Its text was not found, so the day on which it takes the place of this one is not known.",
            f"Act lists of Službene novine FBiH on sluzbenilist.ba ({READ}): no amendment and no other act on its subject.",
            "The Director's two instructions of 7. 5. 2021 under čl. 8 (broj 01-1869/21 and 01-1870/21, with their forms) are acts of their own and are not ingested.",
            "Kept as printed: čl. 2 tač. b 'prijenose'; čl. 6 st. 4 'definisati će se'. Cyrillic letters inside Latin words (čl. 2 tač. c) are written in Latin letters.",
        ],
        "validity": {"in_force": FEES_FORCE, "applies_from": {**FEES_FORCE, "rule": "from_in_force"},
                     "ends": {"unknown": "the Agency's decision on the same subject in 96/26 (9. 12. 2026) takes its place; its text, and so the day it ends this one, was not found", "decided_by": "the final articles of the decision in Službene novine FBiH 96/26"},
                     "issue": ISSUE},
    },
}


def squeeze(text: str) -> str:
    return re.sub(r"\s+", "", text)


def checked(path: Path, sha: str, load) -> bytes:
    """The file in raw/, or what `load` downloads (None: --offline); its SHA-256 must be the one read."""
    raw = load() if load else path.read_bytes()
    if (found := hashlib.sha256(raw).hexdigest()) != sha:
        raise SystemExit(f"{path.name}: the file changed (SHA-256 {found}); read it again")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def pdf_lines(act: dict, raw: bytes) -> list[str]:
    """The act's lines of the PDF, in Latin letters, broken lines joined, a title printed on the line of the first sentence split off."""
    lines = labour_bylaws.text_lines({}, raw)
    first = next(i for i, line in enumerate(lines) if line.startswith(act["start"]))
    last = next(i for i in range(first, len(lines)) if lines[i].startswith(act["end"]))
    lines = [line.translate(LOOKALIKE) for line in lines[first:last]]
    if rest := set(re.findall("[Ѐ-ӿ]", "".join(lines))):
        raise SystemExit(f"{act['slug']}: Cyrillic letters left: {rest}")
    for start in act["join"]:
        hits = [i for i, line in enumerate(lines) if line.startswith(start)]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: {start!r} found {len(hits)} times")
        lines[hits[0] - 1:hits[0] + 1] = [lines[hits[0] - 1] + " " + lines[hits[0]]]
    at = lines.index(act["title_lines"][0])
    if lines[at:at + len(act["title_lines"])] != act["title_lines"]:
        raise SystemExit(f"{act['slug']}: another title: {lines[at:at + 5]}")
    del lines[at:at + len(act["title_lines"])]
    out = []
    for line in lines:
        glued = re.match(r"(\([^()\d][^()]+\)) (.+)", line)
        out += [glued[1], glued[2]] if glued and re.fullmatch(r"Član \d+\.", out[-1]) else [line]
    return out


def annex(lines: list[str]) -> dict:
    """Prilog I of the rulebook; the signature stands between the last article and it."""
    paragraphs: list[str] = []
    for line in lines[2:]:
        if re.match(r"\d\. korak:|XXX YYY|\d\) slučaj", line):
            paragraphs[-1] += "\n" + line
        else:
            paragraphs.append(line)
    return {"article": "Prilog I", "heading": lines[1], "paragraphs": paragraphs}


def compare(lines: list[str], offline: bool, folder: Path) -> None:
    """Words of the Ministry's file against the Bosnian text of the gazette pages."""
    url, sha = GAZETTE_LAW
    raw = checked(folder / "raw" / "gazette-59-26.pdf", sha, None if offline else lambda: banking_bylaws.fetch(url))
    page = labour_bylaws.text_lines({}, raw)
    first = page.index("DIO PRVI - OPĆE ODREDBE", page.index("UKAZ"))
    last = next(i for i in range(first, len(page)) if page[i].startswith("Potpredsjedavajuća"))
    a, b = (re.findall(r"\w+", "\n".join(part).translate(LOOKALIKE)) for part in (lines, page[first:last]))
    differ = [(a[i:j], b[k:m]) for tag, i, j, k, m in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes() if tag != "equal"]
    print(f"59/26: {len(a)} words in the Ministry's file, {len(b)} on the gazette pages, {len(differ)} differences", *differ, sep="\n  ")


def build(act: dict, offline: bool, comparing: bool) -> None:
    folder = fetch_act.ROOT / "corpus" / "fbih" / act["slug"]
    docx = ".docx" in act["url"]
    load = (lambda: fbih_internal_payments.download({"file": act["url"].rsplit("/", 1)[1]})) if docx else (lambda: banking_bylaws.fetch(act["url"]))
    raw = checked(folder / "raw" / ("source.docx" if docx else "source.pdf"), act["sha"], None if offline else load)
    if docx:
        lines = [line for line in (re.sub(r"\s+", " ", line).strip() for line in fetch_act.docx_lines(raw)) if line]
        lines = lines[lines.index(act["start"]):]
        if comparing:
            compare(lines, offline, folder)
    else:
        lines = pdf_lines(act, raw)
    extra, body = [], lines
    if "PRILOG I." in lines:
        cut = lines.index("PRILOG I.")
        extra = [annex(lines[cut:])]
        body = lines[:next(i for i, line in enumerate(lines) if line.startswith("Broj 04-02"))]
    layout = {} if docx else {"preamble_start": "Na osnovu"}
    articles = fetch_act.split_articles(body, title_below=bool(act.get("title_below")), **layout)
    numbered = [a for a in articles if a["article"].startswith("čl. ")]
    if (problems := fetch_act.check_sequence(numbered)) or len(numbered) != act["articles"]:
        raise SystemExit(f"{act['slug']}: {len(numbered)} articles, {problems}")
    for article in numbered:
        numbers = [int(m[1]) if (m := re.match(r"\((\d+)\) ", p)) else 0 for p in article["paragraphs"]]
        if numbers not in ([0], list(range(1, len(numbers) + 1))) or not article.get("heading"):
            raise SystemExit(f"{act['slug']} {article['article']}: paragraphs {numbers}, heading {article.get('heading')!r}")
    articles += extra
    kept = squeeze("".join(a.get("part", "") + a.get("heading", "") + "".join(a["paragraphs"]) for a in articles))
    lost = [line for line in body + (lines[cut + 1:] if extra else []) if squeeze(line) not in kept and not re.fullmatch(r"Član \d+[a-z]?\.", line)]
    if lost:
        raise SystemExit(f"{act['slug']}: lines lost: {lost}")
    meta = {
        "title": act["title"], "jurisdiction": "fbih", "rank": act["rank"], "gazette": f"Službene novine Federacije BiH {act['gazette']}", "source_urls": [act["url"], *act.get("also", [])],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), "consolidated": False, "articles": len(numbered), "notes": act["notes"],
        "published": act["published"], "validity": act["validity"],
    }
    path = folder / "meta.json"
    if path.exists() and (partial := json.loads(path.read_text(encoding="utf8")).get("norms_partial")):
        meta["norms_partial"] = partial
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    if not (folder / "domains.json").exists():
        legal_domains.write_domains(folder, ["Banking and anti-money laundering"], ISSUE)
    print(f"corpus/fbih/{act['slug']}: {len(numbered)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=list(ACTS))
    parser.add_argument("--compare", action="store_true", help="compare the law with the gazette pages")
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
