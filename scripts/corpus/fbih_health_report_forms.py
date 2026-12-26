#!/usr/bin/env python3
"""Ingests the FBiH rulebook on individual report forms and other auxiliary forms in health care, 61/18 with 72/22 (MH-2176).

  python3 scripts/corpus/fbih_health_report_forms.py [--offline] [--dump]

Source: gazette pages posted by the Institute of Public Health of FBiH. 61/18 has a text layer with the Bosnian, Croatian and
Serbian texts; the Bosnian one is taken and compared with the other two on every run. The forms are page images, transcribed by
hand (transcribed/…-obrasci.txt); Prilog 2 of 61/18 has a text layer, with which its transcription is compared. 72/22 was read on
the page, as its text layer lacks č, ć, š, ž, đ and the Cyrillic: the edits are compared with what the layer has. Standard library.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import pdf_text  # noqa: E402
from fbih_pharmacy_rulebooks import dump  # noqa: E402
from fetch_act import ARTICLE, ROOT, count_articles, download  # noqa: E402

BASE = "https://www.zzjzfbih.ba/wp-content/uploads/"
URLS = {"61-18.pdf": BASE + "2018/10/FMZ-Pravilnici-medicinska-dokumentacija-sl-N-61-18-ilovepdf-compressed.pdf",
        "72-22.pdf": BASE + "2022/11/2-Pravilnik-o-izmj.idop_.Pravilnika-o-obliku-sadrzaju-i-nacinu-vodjenja-individualnih-izvj.obrazaca_Sl.n.FBiH-br.-72-12.pdf"}
TITLE = "Pravilnik o obliku, sadržaju i načinu vođenja individualnih izvještajnih obrazaca i drugih pomoćnih obrazaca za vođenje evidencija"
SLUG = "pravilnik-o-obliku-sadrzaju-i-nacinu-vodjenja-individualnih-izvjestajnih-obrazaca-i-drugih-pomocnih-obrazaca-za-vodjenje-evidencija"
FORMS = HERE / "transcribed" / "fbih-pravilnik-o-obliku-individualnih-izvjestajnih-obrazaca-61-18-72-22-obrasci.txt"
EDITS = HERE / "amendments" / f"fbih-{SLUG}.json"
VERSIONS = {"bs": ("I. OPŠTA ODREDBA", "Član", "\nBroj 01-37-3575-2/18"), "hr": ("I. OPĆA ODREDBA", "Članak", "\nBroj 01-37-3575-2/18"),
            "sr": ("I. ОПШТА ОДРЕДБА", "Члан", "\nБрој 01-37-3575-2/18")}
ITEM = re.compile(r"(?:[a-z]|\d{1,2})\) \S")
LISTS = ("Amendments: 72/22 (9. 9. 2022) only, in the act lists of Službene novine FBiH 2018–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih "
         "--match EVIDENCIJ --match 'MEDICINSK\\w* DOKUMENTACIJ' --match 'IZVJE.TAJNIH OBRAZACA'; read 2026-12-26, MH-2176; issues whose page lists no act "
         "and whose PDF was not conclusive are not covered: 2018/090, 2019/059, 061, 2022/004, 005).")
NOTES = [
    "Rulebook of the Federal Minister of Health under čl. 55 st. 1 of the Zakon o evidencijama u oblasti zdravstva (37/12; "
    "corpus/fbih/zakon-o-evidencijama-u-oblasti-zdravstva), Službene novine Federacije BiH 61/18 of 3. 8. 2018 (act 1174), in force on the eighth day "
    "after publication (čl. 12), 11. 8. 2018, applied from 1. 1. 2019. Amended by 72/22 of 9. 9. 2022 (act 1604), in force 17. 9. 2022: its čl. 2 (čl. 4 "
    "st. 1 tač. i to k, st. 6 and three forms of Prilog 2) applies from that day, its čl. 1 and 3 (form 17-I-PDM, čl. 8a) from 1. 1. 2023 (72/22 čl. 4).",
    "Text: gazette pages posted by the Institute of Public Health of the Federation of BiH (scripts/corpus/fbih_health_report_forms.py). The Bosnian text "
    "of 61/18 is taken; the script checks on every run that the Croatian and the Serbian text have the same articles, paragraphs, list items and numbers. "
    "The copy of the Kanton Sarajevo ministry of internal affairs (three pages, Wayback Machine) has the same Bosnian text. The text layer of 72/22 "
    "lacks the letters with diacritics; its Bosnian text was read on the page. The enacting clause and the signature are left out.",
    LISTS,
    "Amendments applied by amend.py (scripts/corpus/amendments/fbih-<slug>.json). 72/22 čl. 2 st. 1 adds the items i), j), k) after h) and leaves the full "
    "stop of h); its items i) and j) have no comma. The gazette prints no consolidated text.",
    "Forms: 'Obrazac 10' is the birth report form of Prilog 1 ('Prijava porođaja'), printed with the mark 'Obr.br. 10-I-PP', transcribed from the page images "
    "(61/18 pp. 75 and 76). 'Prilog 2' holds the auxiliary forms of 61/18 (p. 92) and, after 'Ljekarsko uvjerenje', the three certificates 72/22 added "
    "(pp. 73 to 75). Boxes and drawn lines are written [ ] and ___.",
    "Not ingested: the other forms of Prilog 1 (61/18 pp. 70 to 74 and 77 to 91: 1-I-BSL, 1-I-BSL-ONKO, 1-I-BSL-PSIH, 11-I-PT with the report of complications, "
    "12-I-NP, 13-I-PB, 15-I-PPS, 16-I-PMN, 18-I-PBI, 19-I-PKM, 20-I-PHP, 21-I-PLO) "
    "and form 17-I-PDM as replaced by 72/22 čl. 1.",
    "Kept as printed: 'Prijava povrede u promet' (čl. 2 st. 2 tač. o), 'Izuzetak je stav (8) člana 2. ovog pravilnika individualni izvještaj' (čl. 3), "
    "'ovisnika o psihoaktivnim supstancama' (čl. 6); in Prilog 2 'nosioc', 'tarapeutski', 'koii unućuie', 'davna ili privatna praksa)', 'liekarsko', 'Addres', "
    "'unitil' and, in the certificate of recovery, the row on the country where the vaccine was given.",
]


def split(text: str, word: str) -> list[dict]:
    heading = re.compile(rf"{word} (\d+)\.")
    articles: list[dict] = []
    part, closed = "", True
    for line in text.split("\n"):
        if re.match(r"[IVX]+\. ", line) and line.isupper():
            part, closed = line, False
        elif not closed and line.isupper():
            part += " " + line
        elif m := heading.fullmatch(line):
            articles.append({"article": f"čl. {m[1]}", "part": part, "heading": "", "paragraphs": []})
            closed = True
        else:
            a = articles[-1]
            if not a["heading"]:   # '(Predmet)', the text of the article sometimes on the same line
                a["heading"], line = re.fullmatch(r"(\([^)]*\)) ?(.*)", line).groups()
                if not line:
                    continue
            if a["paragraphs"] and ITEM.match(line) and a["paragraphs"][-1][-1] in ":,;":
                a["paragraphs"][-1] += "\n" + line
            elif a["paragraphs"] and not line.startswith(f"({len(a['paragraphs']) + 1}) "):   # a line the layout step broke off ('iz stava' / '(1) tačka a)')
                a["paragraphs"][-1] += " " + line
            else:
                a["paragraphs"].append(line)
    return articles


def shape(article: dict) -> tuple[list[int], list[str]]:
    return [p.count("\n") for p in article["paragraphs"]], re.findall(r"\d+", "\n".join(article["paragraphs"]))


def read(text: str) -> list[dict]:
    start, found = text.index("\nDRUGIH POMOĆNIH OBRAZACA ZA VOĐENJE\nEVIDENCIJA\nI. OPŠTA ODREDBA\n"), {}
    for key, (first, word, last) in VERSIONS.items():
        begin = text.index(f"\n{first}\n", start) + 1
        end = text.index(last, begin)
        found[key], start = split(text[begin:end], word), end
    if [a["article"] for a in found["bs"]] != [f"čl. {n}" for n in range(1, 13)]:
        raise SystemExit("irregular article sequence")
    for key in ("hr", "sr"):
        for a, b in zip(found["bs"], found[key], strict=True):
            if a["article"] != b["article"] or shape(a) != shape(b):
                raise SystemExit(f"{key} {a['article']}: {shape(a)} / {shape(b)}")
    return found["bs"]


def forms() -> list[dict]:
    out: list[dict] = []
    for line in FORMS.read_text(encoding="utf8").splitlines():
        if line.startswith("== "):
            name, heading = line[3:].split(" | ")
            out.append({"article": name, "heading": heading, "paragraphs": []})
        elif line and not line.startswith(("#", "===")):
            out[-1]["paragraphs"].append(line)
    return out


def squeeze(text: str) -> str:
    return re.sub(r"\s+", "", text)


def check_prilog(text: str, prilog: dict) -> None:
    """The transcription of Prilog 2 of 61/18 against the text layer."""
    begin = text.index("\nUPUTNICA SPECIJALISTI, NALAZ I MIŠLJENJE\n")
    printed = squeeze(text[begin:text.index("\n1175\n", begin)])
    if not squeeze("".join(prilog["paragraphs"])).startswith(printed + "POTVRDA"):
        raise SystemExit("Prilog 2: not the text of the page")


def check_edits(text: str, edits: list[dict]) -> None:
    """The text layer of 72/22 drops the letters with diacritics: compare the rest."""
    def plain(s: str) -> str:
        return re.sub(r"[^0-9A-Za-z()]", "", re.sub(r"[čćžšđČĆŽŠĐ]", "", s))
    layer = plain(text)
    for e in edits:
        words = e.get("text") or e.get("new") or " ".join(e["article"]["paragraphs"])
        if plain(words.replace("h) zdravstvena knjižica.\n", "")) not in layer:
            raise SystemExit(f"{e['by']}: not in the text layer")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDFs in raw/ instead of downloading them")
    parser.add_argument("--dump", action="store_true", help="print the articles instead of writing them")
    args = parser.parse_args()
    folder = ROOT / "corpus" / "fbih" / SLUG
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    text = {}
    for name, url in URLS.items():
        path = folder / "raw" / name
        if not args.offline:
            path.write_bytes(download(url)[0])
        text[name] = "\n".join(pdf_text.pdf_lines(path.read_bytes(), ARTICLE))
    articles, edits, annexes = read(text["61-18.pdf"]), json.loads(EDITS.read_text(encoding="utf8")), forms()
    check_edits(text["72-22.pdf"], edits)
    check_prilog(text["61-18.pdf"], annexes[1])
    amend.apply(articles, edits)
    articles += annexes
    if args.dump:
        dump([{"part": "", **a} for a in articles])
        return 0
    path = folder / "meta.json"
    old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": TITLE, "jurisdiction": "fbih", "rank": "bylaw", "gazette": "Službene novine Federacije BiH 61/18, 72/22",
        "source_urls": list(URLS.values()),
        "fetched_at": old["fetched_at"] if args.offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": NOTES,
        "published": {"issue": "61/18", "date": "2018-08-03", "source": "act list of Službene novine FBiH 61/18 on sluzbenilist.ba (gazette_toc.py, MH-2176)"},
    }
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
