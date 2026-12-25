#!/usr/bin/env python3
"""Ingests the FBiH laws on veterinary medicines (15/98, 70/08) and on secondary raw materials (35/98, 109/12, 15/16) (MH-1639).

  python3 scripts/corpus/fbih_raw_materials.py [--offline] [--only KEY]

Veterinary medicines: the gazette pages posted by the Federal Ministry of Agriculture (Latin YU font), the Bosnian text
cut out as in fbih_environment.py, the running headers inside it removed. Secondary raw materials: the Government of
FBiH's old register page (Internet Archive), typed without diacritics, hyphens and paragraph breaks; they were restored
in scripts/corpus/transcribed/, and transcription() checks that its letters are the page's. The amending laws are the
register's Bosnian pages; the build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_environment as environment  # noqa: E402
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

HERE = Path(__file__).resolve().parent
RAW_MATERIALS = "zakon-o-prikupljanju-proizvodnji-i-prometu-sekundarnih-sirovina-i-otpadnih-materijala"
DATE = r"Utorak, 28\. aprila/travnja 1998\."
GAZETTE = "SLUŽBENE NOVINE FEDERACIJE BiH"
# Printed inside the text: the running headers, and on the first page the masthead below its first column.
RUNNING = re.compile(rf"(Broj 15 - Strana \d+ {GAZETTE} {DATE}|{DATE} {GAZETTE} Broj 15 - Strana \d+)\s*")
MASTHEAD = re.compile(r"Godina V - Broj 15|Utorak, 28\. aprila/travnja 1998\. godine|S A R A J E V O|Akontacija za II kvartal 1998\..*?KM 45\.-\s*")
CHECKED = ("Later amendments and a repeal were looked for by title in the act lists of Službene novine FBiH on sluzbenilist.ba, 1998 to 2026 "
           "(gazette_toc.py, 2026-12-25; issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 show no list and were not "
           "conclusive): ")
NOTES = {
    "medicines": [
        "Text from the gazette pages posted by the Federal Ministry of Agriculture, Water Management and Forestry (fmpvs.gov.ba), set in a "
        "Latin YU font and decoded (yu_font.py); of the two language versions they print, the Bosnian one. Running headers and the masthead "
        "inside the text were removed, and the hyphen of 'veterinarsko-medicinski', which the text layer loses at line ends, was put back.",
        "70/08 is read from the Government's register (Bosnian page, Internet Archive copy); the Ministry posts the Croatian gazette page, "
        "used to check it. Slips of the register page corrected after it: 'proizvodača', 'pretkIinička', 'ako,' (čl. 58) for 'ako:'.",
        "How 70/08 was read where its words are not the law's: čl. 37 'i fizičke' is 'i fizička'; čl. 38 and čl. 59 t. 6 delete 'i "
        "veterinarsko-medicinsko sredstvo', which the provisions have only in other cases, so every case form in them was deleted; čl. 58 "
        "t. 9 has 'ili veterinarsko-medicinsko sredstvo'.",
        "Left by 70/08: čl. 56 st. 1 still names 'pravno i fizičko lice'; čl. 58 t. 8 still punishes import without the consent of the "
        "Ministry, although čl. 44 now requires a state permit; čl. 26 still names the 'ovlašteni zastupnik'; čl. 30 and 60 are deleted.",
        CHECKED + "none after 70/08.",
        "15/98 is dated 28. 4. 1998 on its gazette page; the act list gives 23. 4. 1998.",
        "As printed: 'vaterinarski', 'vetarinarsko-medicinski', 'ljekovote', 'ovlašćeno' beside 'ovlašteno', 'Novačnom' (čl. 59)."],
    "raw": [
        "Text of 35/98 from the Government of FBiH's old register of laws, Bosnian page (Internet Archive copy; the register's own link for it "
        "opens another law, its Croatian page was compared). Not a gazette page; no other official copy was found.",
        "The page has no diacritics, no hyphens inside compounds ('tehnickotehnoloskim', 'kantonazupanije') and runs the paragraphs of an "
        "article together. They were restored by hand (MH-1639); the recipe checks that the letters are the page's. Paragraphs were divided "
        "where the law or 109/12 cites them (čl. 1, 2, 5, 7, 8, 10, 14); in čl. 6 and 17 by sentence. čl. 2: 109/12 čl. 2 finds the "
        "standards institute in st. 2, so the sentence on hazardous waste is kept in st. 1.",
        "109/12 and 15/16 are the register's Bosnian pages. How 109/12 was read where its words are not the law's: čl. 13 'pravne'/'i fizičke' "
        "is 'Pravna'/'i fizička'; čl. 14 st. 1 'privredni prestup' is printed 'privredni prijestup'; the hyphen before the deleted 'županije' "
        "and 'županijski' went with it. Its čl. 10 changes 'preduzeće' in st. 1 of čl. 14 only, so st. 2 keeps 'preduzeću'; čl. 16 keeps "
        "'kantonalni-županijski'. The fines of 109/12, printed '3.000.00', '1.50000', were all replaced by 15/16.",
        "Čl. 59 of the Zakon o upravljanju otpadom (33/03, in the corpus) ends the provisions of special laws on waste management. Which "
        "provisions of this law it ended is not said; 109/12 and 15/16 amended the law later, čl. 6, 7, 8 and 10 or their fines included.",
        "čl. 1 st. 3 cites čl. 40 of the Zakon o zaštiti okoliša 33/03, a law that 15/21 ended.",
        CHECKED + "none after 15/16, and no law that repeals it by title."],
}


def medicines(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    out: list[str] = []
    for line in environment.gazette_text(labour_bylaws.source(act, offline), "I - OSNOVNE ODREDBE", "Predsjedavajući"):
        line = RUNNING.sub("", line.replace("‘", "ž")).strip()   # this font draws ž on the code point of "‘"
        line = re.sub(r"\b([Vv][ae]t[ae]rinarsko)(?=medicinsk)", r"\1-", line).replace("predlo- ženom", "predloženom")
        line = MASTHEAD.sub("", line)
        if line:
            out.append(line)
    return out + ["Predsjedavajući"], []


def join_split_items(act: dict, articles: list[dict]) -> list[str]:
    """A sentence a running header or the masthead cut in two, whose second half now stands as a paragraph."""
    for a in articles:
        for i in range(len(a["paragraphs"]) - 1, 0, -1):
            if re.match(r"[a-zčćžšđ]", a["paragraphs"][i]) and not re.match(r"[a-z]\)", a["paragraphs"][i]):
                a["paragraphs"][i - 1] += " " + a["paragraphs"].pop(i)
    return []


def letters(text: str) -> str:
    """Letters and digits only, as the register's pages of 1998 write them: no diacritics, đ as dj."""
    text = text.replace("đ", "dj").replace("Đ", "Dj").translate(str.maketrans("čćšžČĆŠŽ", "ccszCCSZ"))
    return re.sub(r"\W", "", text)


def transcription(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = (HERE / "transcribed" / f"fbih-{RAW_MATERIALS}-35-98.txt").read_text(encoding="utf8").splitlines()
    page = letters("".join(fbih_register.text_lines(labour_bylaws.source(act, offline))))
    if letters("".join(lines)) != page[page.index("IOSNOVNEODREDBE"):page.index("PredsjedavajuciDoma")]:
        raise SystemExit(f"{act['slug']}: the transcription is not the register's page")
    return lines + ["Predsjedavajući"], []


def register(year_path: str, stamp: str) -> str:
    return environment.REGISTER.format(stamp, year_path)


def law(key: str, slug: str, title: str, gazette: str, url: str, published: dict, **more) -> dict:
    return {"jurisdiction": "fbih", "slug": slug, "title": title, "gazette": "Službene novine Federacije BiH " + gazette, "url": url,
            "end": "Predsjedavajući", "reader": "fbih_register", "layout": environment.LINES, "notes": NOTES[key], "published": published, **more}


VETERINARY = environment.MINISTRY + "2017/Veterinarstvo/Veterinarstvo-zakoni/vet-zakonlijek"
ACTS = {
    "medicines": law("medicines", "zakon-o-lijekovima-koji-se-upotrebljavaju-u-veterinarstvu",
                     "Zakon o lijekovima koji se upotrebljavaju u veterinarstvu", "15/98, 70/08", VETERINARY + "1598.pdf",
                     {"issue": "15/98", "date": "1998-04-28", "source": "masthead of the gazette page posted by fmpvs.gov.ba (MH-1639)"},
                     start="I - OSNOVNE ODREDBE", read=medicines, fix=join_split_items, also=[VETERINARY + "7008.pdf"],
                     amendments=[{"act": "70/08", "file": "70-08.html", "url": register("2008/zakoni/25bos.htm", "20230622142125")}],
                     repealed={"čl. 30": {"by": "70/08 čl. 7", "footnote": "Član 30. briše se."},
                               "čl. 60": {"by": "70/08 čl. 21", "footnote": "Član 60. briše se."}}),
    "raw": law("raw", RAW_MATERIALS, "Zakon o prikupljanju, proizvodnji i prometu sekundarnih sirovina i otpadnih materijala",
               "35/98, 109/12, 15/16", register("1998/zakoni/42%20b%20zakon.htm", "20151005043815").replace("//www.", "//"),
               {"issue": "35/98", "date": "1998-09-03", "source": environment.ACT_LIST.format("35/98").replace("1624", "1639")},
               start="I OSNOVNE ODREDBE", read=transcription,
               also=[register("1998/zakoni/42%20h%20zakon.htm", "20091202143518")],
               amendments=[{"act": "109/12", "file": "109-12.html", "url": register("2012/zakoni/29.html", "20171015232041")},
                           {"act": "15/16", "file": "15-16.html", "url": register("2016/zakoni/3.html", "20191025092815")}]),
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
