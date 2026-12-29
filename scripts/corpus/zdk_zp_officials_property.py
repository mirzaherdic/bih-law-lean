#!/usr/bin/env python3
"""Ingests the Zenica-Doboj and Posavina laws on declaring officials' property and the Posavina decree on the register (MH-2924).

  python3 scripts/corpus/zdk_zp_officials_property.py [--offline] [--only zdk|zp|zpu] [--dump]

  zdk   Zakon o prijavljivanju i postupku provjere podataka o imovini nosilaca javnih funkcija, Službene novine ZDK 12/26
  zp    Zakon o prijavi i postupku provjere podataka o imovini nositelja javnih funkcija u ŽP, Narodne novine ŽP 10/26, with its form
  zpu   Uredba o uspostavljanju i vođenju Registra osobnih podataka o imovini …, Narodne novine ŽP 15/26

Each act is read as published from the whole issue (text layer), checked by SHA-256: the ZDK gazette's site and the Government of
ŽP's Proton Drive share (proton_drive.py). pdf_text.py joins the lines into paragraphs; where a column or page break cut one, the
line is joined to the paragraph above and listed in the notes. The text is then compared, spaces and hyphens apart, with the
lines of the pages as laid out, so that nothing is lost, and paragraphs must be numbered without a gap. The form of the ŽP
law, ruled tables, is put together cell by cell from FORM; every line the pages print must be used once, in order.
--offline uses the files in each act's raw/ folder. Notes: zdk_zp_officials_property_notes.py.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import pdf_text  # noqa: E402
from fetch_act import ARTICLE as PROTECT, check_sequence, count_articles  # noqa: E402
from zdk_zp_officials_property_notes import NOTES  # noqa: E402

SHARE = "https://drive.proton.me/urls/H1RAMJGET8#YPeRivbQPWqx"
ACTS = {
    "zdk": {
        "jurisdiction": "canton-zenicko-dobojski", "rank": "law", "expected": 29,
        "slug": "zakon-o-prijavljivanju-i-postupku-provjere-podataka-o-imovini-nosilaca-javnih-funkcija",
        "title": "Zakon o prijavljivanju i postupku provjere podataka o imovini nosilaca javnih funkcija",
        "gazette": "Službene novine Zeničko-dobojskog kantona", "issue": "12/26", "date": "2026-05-29",
        "masthead": "Godina XXXI - Broj 12 ZENICA, petak, 29.05.2026.god.",
        "url": "https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=7856", "file": "slzdk-12-2026-bs.pdf",
        "sha256": "eccc05e563486678abd6718f572f12739154233badf9cc51c62035f9f095f85f",
        "start": "JAVNIH FUNKCIJA", "end": "Broj: 01-02-10259/26",
    },
    "zp": {
        "jurisdiction": "canton-posavski", "rank": "law", "expected": 27,
        "slug": "zakon-o-prijavi-i-postupku-provjere-podataka-o-imovini-nositelja-javnih-funkcija-u-zupaniji-posavskoj",
        "title": "Zakon o prijavi i postupku provjere podataka o imovini nositelja javnih funkcija u Županiji Posavskoj",
        "gazette": "Narodne novine Županije Posavske", "issue": "10/26", "date": "2026-09-04",
        "masthead": "Godina 31 Broj 10 Orašje, 4. rujna 2026. godine",
        "share": ["2026", "Narodne novine ŽP br.10.pdf"], "file": "nn-zp-2026-10.pdf",
        "sha256": "97851ec1adb071a1c69afa5f34b61640d7bb38074c69cec1585c55572a155d0e",
        "start": "FUNKCIJA U ŽUPANIJI POSAVSKOJ", "end": "Bosna i Hercegovina",
        # a sentence of its own under item i), not a line cut by the layout
        "own_line": ("Pokloni primljeni od bliskog srodnika",),
    },
    "zpu": {
        "jurisdiction": "canton-posavski", "rank": "bylaw", "expected": 25,
        "slug": "uredba-o-uspostavljanju-i-vodjenju-registra-osobnih-podataka-o-imovini-nositelja-javnih-funkcija-u-zupaniji-posavskoj",
        "title": "Uredba o uspostavljanju i vođenju Registra osobnih podataka o imovini i postupku provjere imovine nositelja "
                 "javnih funkcija u Županiji Posavskoj",
        "gazette": "Narodne novine Županije Posavske", "issue": "15/26", "date": "2026-12-14",
        "masthead": "Godina 31 Broj 15 Orašje, 14. prosinca 2026. godine",
        "share": ["2026", "Narodne novine ŽP br. 15.pdf"], "file": "nn-zp-2026-15.pdf",
        "sha256": "20aa3b00cd90f1b8a1ad26db81b1940d3f97d70e597544f34fa11e3473c5ff65",
        "start": "Uredbu o uspostavljanju i vođenju Registra", "end": "Bosna i Hercegovina",
    },
}
ARTICLE = re.compile(r"^(?:Član|Članak) (\d+)\.$")
HEADING = re.compile(r"^(\([^\d()][^()]*\))(?: (.+))?$")
TOP = re.compile(r"^(?:DIO [A-ZČĆŽŠĐ]+ |[IVX]+\. [A-ZČĆŽŠĐ]{2})")
CHAPTER = re.compile(r"^POGLAVLJE [IVX]+")
CAPS = re.compile(r"^[A-ZČĆŽŠĐ ,]+$")
RUNNING = re.compile(r"NARODNE NOVINE Županije Posavske|SLUŽBENE NOVINE ZENIČKO|^(?:Strana|Broj) .*(?:petak|29\. ?5\. ?2026|29\. ?05)")

# The form of the ŽP law (issue pp. 624-627): one string per table row or line; ' | ' between cells, '___' a blank cell,
# ' / ' where the cell's text runs on in the next printed line (written as a space).
FORM = """SVRHA PODNOŠENJA | ___ | DATUM / PODNOŠENJA | ___
1. PODACI O NOSITELJU JAVNE FUNKCIJE
IME | ___
PREZIME | ___
JMBG | ___
2. PODACI O BLISKOM SRODNIKU
IME | ___
PREZIME | ___
SRODSTVO SA NOSITELJEM JAVNE FUNKCIJE
BRAČNI DRUG | ___
IZVANBRAČNI DRUG | ___
DIJETE | ___
MAJKA | ___
OTAC | ___
USVOJITELJ | ___
USVOJENIK | ___
3. PODACI O OSOBAMA KOJE ŽIVE U ZAJEDNIČKOM DOMAĆINSTVU SA NOSITELJEM JAVNE FUNKCIJE
IME I PREZIME | SRODSTVO SA NOSITELJEM JAVNE FUNKCIJE
1. | ___
2. | ___
3. | ___
4. | ___
5. | ___
4 . PODACI O FUNKCIJI I INSTITUCIJI IMENOVANJA/IZBORA
NAZIV JAVNE FUNKCIJE | ___
NAZIV / TIJELA/INSTITUCIJE / IMENOVANJA/IZBORA | ___
ADRESA / TIJELA/INSTITUCIJE / IMENOVANJA/IZBORA | ___
DATUM IMENOVANJA | ___
DATUM RAZRJEŠENJA | ___
DATUM PREDAJE / PRIJAVE | ___
5. PODACI O NEPOKRETNOJ IMOVINI
VRSTA NEKRETNINE | ___
POVRŠINA | ___
OPĆINA/GRAD GDJE SE / NALAZI | ___
DRŽAVA GDJE SE NALAZI | ___
NAČIN / STJECANJA/PORIJEKLO | ___
OBLIK VLASNIŠTVA | ___
SUVLASNIŠTVO (%) | ___
PRETPOSTAVLJENA / VRIJEDNOST | ___
NABAVNA VRIJEDNOST | ___
VRSTA SREDSTAVA / KOJIMA JE IMOVINA / KUPLJENA | ___
IZVOR SREDSTAVA / KOJIMA JE IMOVINA / KUPLJENA | ___
6. PODACI O POKRETNOJ IMOVINI
VRSTA | ___
GODINA PROIZVODNJE | ___
GODINA KUPNJE | ___
NABAVNA VRIJEDNOST | ___
PRETPOSTAVLJENA / VRIJEDNOST | ___
OBLIK VLASNIŠTVA | ___
7. PODACI O PRIHODIMA OD FINANCIJSKOG KAPITALA , AUTORSKIH PRAVA I OBAVEZAMA
VRIJEDNOSNI PAPIRI I / DR. | PRAVNA / OSOBA | DRŽAVA | IZNOS
DIONICE | ___ | ___ | ___
ŠTEDNJA | ___ | ___ | ___
VLASNIČKI UDIO U / PRAVNOM LICU | ___ | ___ | ___
DEPOZIT | ___ | ___ | ___
DIVIDENDA | ___ | ___ | ___
OBVEZNICE | ___ | ___ | ___
AUTORSKO PRAVO | ___ | ___ | ___
PATENT | ___ | ___ | ___
DRUGI OBLICI / INTELEKTUALNE / SVOJINE | ___ | ___ | ___
8. FINANSIJSKE OBAVEZE PREMA DRUGIM OSOBAMA
VRSTA OBVEZE | ___
NAZIV POVJERITELJA | ___
IZNOS OBVEZE | ___
SJEDIŠTE POVJERITELJA / (DRŽAVA) | ___
9. DRUGA IMENOVANJA
NAZIV PRAVNE OSOBE | ___
NAZIV FUNKCIJE | ___
PREDVIĐENA NAKNADA / ZA OBAVLJANJE / FUNKCIJE (DA/NE) | ___
IZNOS NAKNADE | ___
10. PODACI O POKLONIMA
DATUM PRIJEMA / POKLONA | ___
VRSTA POKLONA | ___
TRŽIŠNA VRIJEDNOST / POKLONA | ___
DAVATELJ POKLONA | ___
TIJELO/INSTITUCIJA / KOJEM JE POKLON / PREDAN | ___
DATUM PREDAJE / POKLONA | ___
PROTOKOLARNI POKLON | DA | ___ | VRSTA / PROTOKOLARNOG / POKLONA | ___
NE | ___
11.UKUPNI GODIŠNJI PRIHODI
IZVOR PRIHODA | ___
UKUPAN PRIHOD | ___
12. IZJAVE
Pod punom, moralnom, materijalnom i kaznenom odgovornošću izjavljujem da:
- sam u Obrascu prijave naveo istinite podatke i
- nijedan dio imovine nije izostavljen.
Suglasan sam sa zahtjevom Ureda za dostavu podataka svim nadležnim institucijama, kao i pravnim i fizičkim licima koji / raspolažu podacima relevantnim za provjere utvrđene ovim zakonom.
Vlastoručni potpis: _______________
Datum: _____/_____/_______/
Ovim potpisom potvrđujem da su svi moji navodi u Obrascu prijave točni uključujući i ovu izjavu."""
FORM_END = "Na temelju članka 50. Zakona o poljoprivrednom"


def squeeze(text: str) -> str:
    return re.sub(r"[\s\u00ad-]", "", text)


def fetch(act: dict, offline: bool) -> bytes:
    path = ROOT / "corpus" / act["jurisdiction"] / act["slug"] / "raw" / act["file"]
    if not offline and not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        if "url" in act:
            with urllib.request.urlopen(act["url"], timeout=120) as answer:
                path.write_bytes(answer.read())
        else:
            import proton_drive
            share = proton_drive.Share(SHARE)
            path.write_bytes(share.download(share.find(act["share"])))
    raw = path.read_bytes()
    digest = hashlib.sha256(raw).hexdigest()
    if digest != act["sha256"]:
        raise SystemExit(f"{path}: SHA-256 {digest}, expected {act['sha256']}")
    return raw


def body(act: dict, raw: bytes) -> tuple[list[str], list[str]]:
    """The act's paragraph lines between title and signature, and the lines of the pages as laid out, without running heads."""
    lines = pdf_text.pdf_lines(raw, PROTECT)
    first = next(i for i, line in enumerate(lines) if line.startswith(act["start"])) + 1
    last = next(i for i in range(first, len(lines)) if lines[i].startswith(act["end"]))
    laid = [line.text for _, _, page in pdf_text.page_lines(raw) for line in page if not RUNNING.search(line.text)]
    return lines[first:last], laid


def split(act: dict, lines: list[str]) -> tuple[list[dict], list[str]]:
    articles: list[dict] = []
    joined: list[str] = []
    parts = ["", ""]
    title = None                    # the level of the division title just read, which may go on
    for line in lines:
        if m := ARTICLE.match(line):
            articles.append({"article": f"čl. {m[1]}", "part": " / ".join(filter(None, parts)), "heading": "", "paragraphs": []})
            title = None
        elif TOP.match(line):
            parts, title = [line, ""], 0
        elif CHAPTER.match(line):
            parts[1], title = line, 1
        elif title is not None:
            if not CAPS.match(line):
                raise SystemExit(f"under a division title: {line[:80]!r}")
            parts[title] += " " + line
        elif not articles[-1]["heading"]:
            m = HEADING.match(line)
            if not m:
                raise SystemExit(f"{articles[-1]['article']}: {line[:80]!r} is no title")
            articles[-1]["heading"] = m[1]
            if m[2]:
                articles[-1]["paragraphs"].append(m[2])
        else:
            paragraphs = articles[-1]["paragraphs"]
            if not paragraphs or re.match(r"^\(\d+\) ", line):
                paragraphs.append(line)
            elif re.match(r"^[a-z]\) ", line) or line.startswith(act.get("own_line", ("\0",))):
                paragraphs[-1] += "\n" + line
            else:
                joined.append(f"{articles[-1]['article']} '…{paragraphs[-1][-25:]} | {line[:25]}…'")
                paragraphs[-1] += " " + line
    for a in articles:
        numbers = [int(m[1]) for p in a["paragraphs"] if (m := re.match(r"^\((\d+)\) ", p))]
        if numbers and (numbers != list(range(1, len(numbers) + 1)) or len(numbers) != len(a["paragraphs"])):
            raise SystemExit(f"{a['article']}: paragraphs {numbers} of {len(a['paragraphs'])}")
        for p in a["paragraphs"]:
            labels = "".join(re.findall(r"^([a-z])\) ", p, re.M))
            if labels != "abcdefghijklmnopqrstuvwxyz"[:len(labels)]:
                raise SystemExit(f"{a['article']}: items {labels}")
    return articles, joined


def form(laid: list[str]) -> dict:
    """The form as the entry 'Prilog', checked line by line against the pages."""
    first = laid.index("1. PODACI O NOSITELJU JAVNE FUNKCIJE")
    pages = laid[first:laid.index(FORM_END, first)]
    top = pages.index("SVRHA PODNOŠENJA")       # the first row of the form, drawn last on its page
    pages = pages[top:top + 3] + pages[:top] + pages[top + 3:]
    ours = [piece for row in FORM.splitlines() for cell in row.split(" | ") if cell != "___" for piece in cell.split(" / ")]
    if squeeze("".join(ours)) != squeeze("".join(pages)):
        raise SystemExit("the form is not what the pages print")
    return {"article": "Prilog", "paragraphs": [row.replace(" / ", " ") for row in FORM.splitlines()]}


def build(key: str, offline: bool, dump: bool) -> None:
    act = ACTS[key]
    lines, laid = body(act, fetch(act, offline))
    articles, joined = split(act, lines)
    text = squeeze("".join(lines))
    if text not in squeeze("".join(laid)):
        raise SystemExit(f"{key}: the text is not the pages' text")
    kept = squeeze("".join(v for a in articles for v in (a["heading"], *a["paragraphs"])))
    titles = squeeze("".join(dict.fromkeys(t for a in articles for t in a["part"].split(" / "))))
    heads = sum(len(squeeze(line)) for line in lines if ARTICLE.match(line))
    if len(kept) + len(titles) + heads != len(text):
        raise SystemExit(f"{key}: {len(kept)} + {len(titles)} + {heads} letters kept of {len(text)}")
    if check_sequence(articles) or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{key}: {count_articles(articles)} articles; {check_sequence(articles)[:5]}")
    if key == "zp":
        articles.append(form(laid))
    if dump:
        for a in articles:
            print(f"== {a['article']} | {a.get('part', '')} | {a.get('heading', '')}", *a["paragraphs"], sep="\n")
        print("JOINED", *joined, sep="\n  ")
        return
    source = {"name": act["file"]} if "url" in act else {"folder": act["share"][0], "name": act["share"][1]}
    meta = {
        "title": act["title"], "jurisdiction": act["jurisdiction"], "rank": act["rank"],
        "gazette": f"{act['gazette']} {act['issue']}",
        "published": {"issue": act["issue"], "date": act["date"], "source": f"the issue's masthead ('{act['masthead']}')"},
        "source_urls": [act["url"], "https://zdk.ba/preuzimanja/sluzbene-novine"] if "url" in act else [SHARE, "https://www.zupanijaposavska.ba/"],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": True,
        "consolidation": {"status": "as_published", "by": f"{act['gazette']} {act['issue']}", "by_bs": f"{act['gazette']} {act['issue']}",
                          "evidence": f"As published in {act['issue']}"},
        "articles": count_articles(articles),
        "source_files": {act["issue"]: source | {"sha256": act["sha256"]}},
        "notes": NOTES[key] + [
            "Text as extracted (scripts/corpus/zdk_zp_officials_property.py): the issue's text layer; running heads, the enacting clause, "
            "the title and the signature are left out. Lines rejoined where a column or page break cut a paragraph "
            f"({len(joined)}): " + "; ".join(joined) + "."],
    }
    folder = ROOT / "corpus" / act["jurisdiction"] / act["slug"]
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['jurisdiction']}/{act['slug']}: {count_articles(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=ACTS)
    parser.add_argument("--dump", action="store_true", help="print the articles, write nothing")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        build(key, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
