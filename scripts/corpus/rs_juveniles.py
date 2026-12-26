#!/usr/bin/env python3
"""Ingests the RS law on children and juveniles in criminal proceedings, 13/10 with 61/13 and 68/20 (MH-2315).

  python3 scripts/corpus/rs_juveniles.py [--offline]

No official consolidated text exists on a free official site (the gazette's e-RP database is paid). The three acts are the
National Assembly's adopted texts (narodnaskupstinars.net), ZIPs that hold a Word file each, in Cyrillic as the gazette
prints them. The Word file numbers paragraphs and items by its list styles, which doc_text.doc_paragraphs restores. 61/13 and
68/20 are applied by amend.py from
scripts/corpus/amendments/rs-zakon-o-zastiti-i-postupanju-sa-djecom-i-maloljetnicima-u-krivicnom-postupku.json, every inserted
text looked up in the amending act. The build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import io
import re
import sys
import zipfile
from pathlib import Path
from urllib.parse import quote

sys.path.insert(0, str(Path(__file__).resolve().parent))
import doc_text  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/ci/akti/usvojeni-zakoni/"
SLUG = "zakon-o-zastiti-i-postupanju-sa-djecom-i-maloljetnicima-u-krivicnom-postupku"
LOOKALIKES = str.maketrans("AaBEeKMHOoPpCcTXxJj", "АаВЕеКМНОоРрСсТХхЈј")
TITLE_158 = "Обилазак малољетника смјештеног у установи"
TITLE_147 = "Обавезе стручног лица органа старатељства,"
FIRST = "I ОСНОВНЕ ОДРЕДБЕ"
SUBTITLES = ["2.3.1. Извршење мјере појачаног надзора родитеља, усвојиоца или стараоца",
             "2.3.2. Извршење мјере појачаног надзора у другој породици",
             "2.3.3. Извршење мјере појачаног надзора надлежног органа социјалног старања"]


def cyrillic(line: str) -> str:
    """Latin letters typed among Cyrillic ones ('примјенa', 'o' alone, the label 'a)') as the Cyrillic they stand for."""
    line = re.sub(r"[^\W\d_]+", lambda m: m[0].translate(LOOKALIKES) if re.search("[Ѐ-ӿ]", m[0]) else m[0], line)
    return re.sub(r"^a\)|(?<=[Ѐ-ӿ] )o(?= [Ѐ-ӿ])", lambda m: m[0].translate(LOOKALIKES), line)


def word_lines(raw: bytes) -> list[str]:
    with zipfile.ZipFile(io.BytesIO(raw)) as archive:
        names = [name for name in archive.namelist() if name.lower().endswith(".doc")]
        if len(names) != 1:
            raise SystemExit(f"{len(names)} Word files in the ZIP")
        word = archive.read(names[0])
    lines = (re.sub(r"\s+", " ", part).strip() for text in doc_text.doc_paragraphs(word) for part in text.split("\n"))
    return [cyrillic(line) for line in lines if line]


def replace_line(lines: list[str], old: str, new: list[str]) -> int:
    if lines.count(old) != 1:
        raise SystemExit(f"line {old!r} found {lines.count(old)} times")
    i = lines.index(old)
    lines[i:i + 1] = new
    return i


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    path = procurement.folder(act) / "raw" / "source.zip"
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(labour_bylaws.fetch(act["url"]))
    lines = word_lines(path.read_bytes())
    replace_line(lines, "I ОСНОВНЕ одредбе", [FIRST])
    replace_line(lines, TITLE_158 + " Члан 158.", [TITLE_158, "Члан 158."])
    i = replace_line(lines, TITLE_147, [])
    lines[i] = TITLE_147 + " " + lines[i]
    return lines, [
        "Lines set right for the split: the title of the first chapter, typed 'I ОСНОВНЕ одредбе', in capitals; the title of "
        "čl. 158 is typed on the line of its number, that of čl. 147 on two lines.",
        "Latin letters typed among the Cyrillic ones ('примјенa', 'oвог', the label 'a)') are written as the Cyrillic letters they "
        "stand for."]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Moves the titles '2.3.1.' to '2.3.3.', which the splitter reads into the next article's title, to its section."""
    if "part" in articles[0] or articles[12]["article"] != "čl. 13" or not articles[12]["part"].startswith("II "):
        raise SystemExit(f"the title of the first chapter: {articles[0]}")
    for k, a in enumerate(articles[:12]):
        articles[k] = {"article": a["article"], "part": FIRST, **{key: a[key] for key in a if key != "article"}}
    title, moved = "", 0
    for a in articles:
        if " / 2.3. " not in a.get("section", ""):
            continue
        for new in SUBTITLES:
            if a["heading"].startswith(new + " "):
                title = new
                a["heading"] = a["heading"][len(new) + 1:]
                moved += 1
        a["section"] += " / " + title
    if moved != len(SUBTITLES):
        raise SystemExit(f"{moved} titles '2.3.N.' moved")
    return ["The titles '2.3.1.' to '2.3.3.' stand on lines the splitter reads into the title of the article below; they are set "
            "as section titles of the articles they head."]


NOTES = [
    "Law of the National Assembly of Republika Srpska, adopted on 25 January 2010 (Broj: 01-101/10), Službeni glasnik Republike "
    "Srpske 13/10. In force on the eighth day after publication and applied from 1 January 2011 (čl. 201).",
    "Not an official consolidated text: none exists on a free official site (the gazette's e-RP database is paid). The text is "
    "13/10 with the Zakon o izmjenama i dopunama 61/13 (adopted 27 June 2013, Broj: 01-1526/13) and 68/20 (adopted 25 June 2020, "
    "Broj: 02/1-021-605/20), each in force on the eighth day after publication.",
    "The gazette's act lists 2010-2026 (online.slglasnik.org, gazette_toc.py, 2026-12-26) give the days of publication: 13/10 on "
    "22 February 2010, 61/13 on 19 July 2013, 68/20 on 13 July 2020; they show no other act amending the law. Issues whose list was "
    "not conclusive: 2010: 45, 48, 51, 130; 2012: 50, 80, 108; 2014: 39, 105; 2016: 75, 99; 2018: 55, 110; 2020: 113; 2021: 3; "
    "2022: 116; 2024: 74, 104.",
    "Sources: the National Assembly's adopted texts (.doc, narodnaskupstinars.net, read 2026-12-26), in Cyrillic. No gazette page of "
    "13/10, 61/13 or 68/20 was found to compare them with (web.archive.org did not answer on that day). The Assembly also posts "
    "both amending acts in Latin letters: the same words. Its Latin copy of 13/10 is a damaged file.",
    "Read as the amending acts mean them: 68/20 čl. 1 puts 'јавна тужилаштва (у даљем тексту: тужилаштво)' in čl. 1 'and in the "
    "whole text'; since that clause makes 'тужилаштво' the short name, the other articles keep it. 'Овлашћено службено лице', "
    "'социјалног старања', 'Кривични закон', 'обавезно психијатријско лијечење' and the title of the law on the execution of "
    "sanctions are replaced everywhere, in the case each sentence needs. čl. 184 st. 2 'кривичним законом' (small letter: any "
    "criminal law) is kept. In čl. 60 the reference of 13/10 ('т. од а) до г)') is changed to 'т. од а) до ђ)' by 68/20.",
    "68/20 čl. 47 replaces čl. 197 st. 3 and then renumbers 'the present st. 3 and 4' as st. 4 and 5 and adds st. 6: the new st. 3 is "
    "therefore inserted and the old st. 3 kept as st. 4; otherwise there would be no st. 5. 68/20 čl. 18 and čl. 45 give the text of "
    "čl. 61 with item 'а)' unlabelled in the Cyrillic copy (the Latin one has it) and čl. 186 without its number.",
    "61/13 čl. 2 to 22 and 39 rename and renumber the titles: section 1 of chapter III holds 1.1 (čl. 22, 23) and 1.2 (čl. 24 to 28), "
    "section 2 holds 2.1 to 2.3 (čl. 32 to 67); 61/13 čl. 3 puts 1.1 'after section 1', read here as before čl. 22.",
]

ACT = {
    "jurisdiction": "rs",
    "slug": SLUG,
    "title": "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    "gazette": "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20",
    "published": {"issue": "13/10", "date": "2010-02-22",
                  "source": "act list of Službeni glasnik Republike Srpske 13/2010 on online.slglasnik.org (gazette_toc.py, MH-2315)"},
    "url": ASSEMBLY + quote("Zakon_o_zastiti_i_postupanju_sa_djecom_i_maloljtnicima_u_kriv._pos..zip"),
    "reader": word_lines,
    "read": read,
    "start": FIRST,
    "end": None,
    "layout": {"title_above": True, "numbered_subtitles": True},
    "fix": fix,
    "amendments": [
        {"act": "61/13", "file": "61-13.zip",
         "url": ASSEMBLY + quote("Zakon_o_izmj_i_dop_Zakona_o_zastiti_sa_djecom_u_krivicnom_postupku.zip")},
        {"act": "68/20", "file": "68-20.zip",
         "url": ASSEMBLY + quote("Zak izmj i dop Zak zastiti djece  kriv postupku_ci.zip")},
    ],
    "also": [LIST + "zakon-o-zastiti-i-postupanju-sa-djecom-i-maloljetnicima-u-krivicnom-postupku"],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    args = parser.parse_args()
    procurement.build_act(ACT, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
