#!/usr/bin/env python3
"""Ingests the social protection law and the law on the supplementary rights of veterans of Bosansko-podrinjski kanton
Goražde (MH-3049) from Službene novine Bosansko-podrinjskog kantona Goražde: 8/22 (Cyrillic) with 2/24, 6/25 and 7/26, and
2/24 with the correction 3/24 and the amending law 4/24. The issues are read with the functions of bpk_education.py; amend.py
applies amendments/canton-bosansko-podrinjski-<slug>.json, each inserted text checked against the amending act's gazette text.

  python3 scripts/corpus/bpk_social.py [--offline] [--dump] [--only SLUG]
"""
import argparse
import datetime as dt
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import bpk_education as edu  # noqa: E402
import pdf_text  # noqa: E402
from bpk_social_notes import NOTES  # noqa: E402
from fetch_act import count_articles  # noqa: E402

SITE = "https://bpkg.gov.ba/media/images/"
edu.ISSUES["8/22"] = ("https://www.bpkg.gov.ba/media/images/2022/10/novine-08-22.pdf", "2022-09-16",
                      "Година XXV– Брoj 8, 16. септембар/рујан 2022.",
                      "e6a670ee0c59223e58ca54b06c6c3b6f887a1c8314c4d2fa7bd2e46708b0cac6")
edu.ISSUES["2/24"] = (SITE + "2024/03/Broj-2.pdf", "2024-03-11", "Godina XXVII–Broj 2, 11. mart/ožujak 2024.",
                      "6fe58f2bab188d05ec6b5e4136304762b8d388c957fa44f2b46a18d35564ef68")
edu.ISSUES["3/24"] = (SITE + "2011/07/Broj-3.pdf", "2024-04-02", "Godina XXVII–Broj 3, 2. april/travanj 2024.",
                      "0650ae9e514be46a6a620e92414b632386bc638c4418c0bebb99d752258cf92c")
edu.ISSUES["7/26"] = (SITE + "2026/06/novine-7-26.pdf", "2026-06-04", "Godina XXIX–Broj 7, 4. jun/lipanj 2026.",
                      "a66666cc5a2e6128edd65b8466a8ade07c1cab8cf5e51f09322514e17f6e48a6")

SOCIAL = "zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodica-sa-djecom"
VETERANS = "zakon-o-dopunskim-pravima-branilaca-i-clanova-njihovih-porodica-u-bosansko-podrinjskom-kantonu-gorazde"
ACTS = {
    SOCIAL: {
        "title": "Закон о социјалној заштити, заштити цивилних жртава рата и заштити породица са дјецом",
        "issue": "8/22", "pages": range(0, 42), "key": "СОЦИЈАЛНОЈ", "expected": 137,
        "divided": ("зву-чна", "могућности-ма", "обавља-ти", "цјело-дневни"),
        # lines the layout step breaks before a dash, a number or a letter in brackets, joined as printed
        "rejoin": (("дјед и баба", "– нена (по оцу и мајци)"), ("члана 56.", "Федералног"),
                   ("тачке а), б), ц) и", "д) овог члана"), ("најдуже до навршене", "18. године"),
                   ("порођаја жене", "– мајке која није у радном односу)")),
        "amendments": {"2/24": (range(106, 111), "SOCIJALNOJ"), "6/25": (range(20, 23), "SOCIJALNOJ"),
                       "7/26": (range(5, 8), "SOCIJALNOJ")},
    },
    VETERANS: {
        "title": "Zakon o dopunskim pravima branilaca i članova njihovih porodica u Bosansko-podrinjskom kantonu Goražde",
        "issue": "2/24", "pages": range(45, 71), "key": "DOPUNSKIM", "expected": 79,
        "divided": ("postoje-će", "prestan-ku", "samo-zapošljavanja", "odobrava-nje", "vrše-nje"),
        "compounds": ("arhitektonsko-urbanističkih",),
        "rejoin": (("od 18. 9. 1991. do 23. 12.", "1996. godine, odnosno"), ("od 18. 9. 1991. do 22.", "4. 1996. godine minimalno"),
                   ("u periodu od 18.", "9. 1991. do 9. 4. 1992."), ("od 18. 9. 1991. do 9.", "4. 1992. godine, i uz to"),
                   ("neprekidno do 23.", "12. 1995. godine"), ("najkasnije do navršene", "25. godine života"),
                   ("od 24. 12. 1996. godine do 1.", "1. 2006. godine"), ("od 18. 9. 1991. godine do 23. 12.", "1996. godine, boravio"),
                   ("stekao do 6. 4.", "1992. godine"), ("36.", "Federalnog"), ("dužine do 200", "m) i kanalizacionu"),
                   ("iz tačaka a) i", "c) stava (1)"), ("na dan 23. 12.", "1995. godine")),
        # hyphens and spaces of the gazette's line breaks left inside a printed line: only a hyphen or a space changes
        "fixes": (("rješe-nja", "rješenja"), ("Fede-racije", "Federacije"), ("obrazo-vnim", "obrazovnim"),
                  ("12- 18", "12-18"), ("18- 30", "18-30"), ("Bosansko– podrinjskog", "Bosansko–podrinjskog"),
                  ("invalida/de mobiliziranog", "invalida/demobiliziranog"),
                  ("braniocu/ mirnodopskom", "braniocu/mirnodopskom")),
        "amendments": {"3/24": (range(315, 317), None), "4/24": (range(3, 6), "ДОПУНСКИМ")},
    },
}
LETTERS = {"љ": "lj", "њ": "nj", "џ": "dž", "Љ": "Lj", "Њ": "Nj", "Џ": "Dž",
           **dict(zip("абвгдђежзијклмнопрстћуфхцчш", "abvgdđežzijklmnoprstćufhcčš")),
           **dict(zip("АБВГДЂЕЖЗИЈКЛМНОПРСТЋУФХЦЧШ", "ABVGDĐEŽZIJKLMNOPRSTĆUFHCČŠ"))}


def latin(text: str) -> str:
    """4/24 is printed in Cyrillic, the law it amends in Latin: transliterated letter by letter (bpk_spatial.py)."""
    return "".join(LETTERS.get(c, c) for c in text)


def correction_text(raw: bytes, number: str) -> str:
    """The correction of čl. 44 (3/24): it has no 'ZAKON' title, so its new text is read from 'Treba da
    stoji' to 'Ova ispravka'."""
    lines, _, _ = edu.issue_lines(raw, number)
    text = " ".join(" ".join(line for line in lines if not edu.MASTHEAD.match(line)).split())
    if "I S P R A V K A" not in text or len(re.findall(r"[Tt]reba da stoji", text)) != 1:
        raise SystemExit(f"{number}: the correction is not where MH-3049 read it")
    return re.split(r"[Tt]reba da stoji", text)[1].split("Ova ispravka")[0]


def divisions(articles: list[dict], levels: bool) -> None:
    """The social protection law prints four levels (ДИО / ПОГЛАВЉЕ / ОДЈЕЉАК / a title in capitals in ОДЈЕЉАК А), of
    which the splitter keeps two; words the gazette divides in a title are joined. The gazette's lines above each
    first article were read in MH-3049."""
    chapter = section = ""
    for a in articles:
        parts = a["part"].split(" / ")
        number = int(re.match(r"čl\. (\d+)", a["article"])[1])
        if levels and 29 <= number <= 64:
            chapter = chapter or next(p for p in parts if p.startswith("ПОГЛАВЉЕ II "))
            section = next((p for p in parts if p.startswith("ОДЈЕЉАК")), section if number <= 46 else "")
            title = [p for p in parts[1:] if not p.startswith(("ПОГЛАВЉЕ", "ОДЈЕЉАК"))] if number <= 46 else []
            parts = [parts[0], chapter, *([section] if section else []), *title]
        a["part"] = " / ".join(parts)
    for a in articles:
        a["part"] = re.sub(r"(?<=\w)- (?=\w)", "", a["part"])


def some_pages(raw: bytes, pages: range) -> bytes:
    """The issue's pages that print the law, as a file of their own: a whole issue takes minutes to read."""
    reader, writer, out = pdf_text.pypdf.PdfReader(io.BytesIO(raw)), pdf_text.pypdf.PdfWriter(), io.BytesIO()
    for i in pages:
        writer.add_page(reader.pages[i])
    writer.write(out)
    return out.getvalue()


def build(slug: str, folder: Path, offline: bool, dump: bool) -> int:
    act = ACTS[slug]
    issue = edu.ISSUES[act["issue"]]
    articles, report = edu.act_articles(act["issue"], some_pages(edu.fetch(act["issue"], folder, offline), act["pages"]), act)
    divisions(articles, slug == SOCIAL)
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    if dump:
        for a in articles:
            print("@@", a["article"], "|", a.get("part"), "|", a.get("section"), "|", a.get("heading"))
            for p in a["paragraphs"]:
                print("   ¶", p)
        print(json.dumps(report, ensure_ascii=False, indent=1))
        return 0
    texts = {}
    for number, (pages, key) in act["amendments"].items():
        raw = some_pages(edu.fetch(number, folder, offline), pages)
        texts[number] = latin(edu.amending_text(raw, key, 0, number)) if key else correction_text(raw, number)
    edits = json.loads((HERE / "amendments" / f"{edu.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
    edu.check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    meta = {
        "title": act["title"],
        "jurisdiction": edu.JURISDICTION,
        "rank": "law",
        "gazette": f"{edu.GAZETTE_NAME} " + ", ".join([act["issue"], *act["amendments"]]),
        "source_urls": [issue[0], *(edu.ISSUES[n][0] for n in act["amendments"])],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES[slug] + [
            f"Lines rejoined where the layout step broke a paragraph at a column or page end ({len(report['joined'])}): "
            + "; ".join(report["joined"]) + ".",
            "Hyphens at line ends: a hyphen was dropped where the issue prints the joined word; kept as a compound's "
            f"({len(report['kept'])}): " + ", ".join(report["kept"]) + f". Divided words joined: {len(report['divided'])}.",
            "Edits applied: " + "; ".join(log) + ".",
        ],
        "published": {"issue": act["issue"], "date": issue[1], "source": f"the issue's masthead ('{issue[2]}')"},
    }
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles; {len(report['joined'])} lines joined, "
          f"{len(report['divided'])} words joined; {len(log)} edits")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files already in raw/")
    parser.add_argument("--dump", action="store_true", help="print the base text and the reading report, write nothing")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for slug in [args.only] if args.only else ACTS:
        act = ACTS[slug]
        folder = ROOT / "corpus" / edu.JURISDICTION / slug
        (folder / "raw").mkdir(parents=True, exist_ok=True)
        failed = build(slug, folder, args.offline, args.dump)
        if failed:
            return failed
    return 0


if __name__ == "__main__":
    sys.exit(main())
