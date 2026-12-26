#!/usr/bin/env python3
"""Ingests the laws on courts and on constitutional review of Republika Srpska and Brčko District (MH-2318).

  python3 scripts/corpus/courts_rs_brcko.py [--offline] [--only SLUG]

  rs      zakon-o-sudovima-republike-srpske         37/12 with 44/15 and 100/17 applied by amend.py
  rs      zakon-o-ustavnom-sudu-republike-srpske    104/11 with the correction 92/12
  brcko   zakon-o-sudovima-brcko-distrikta-bih      official consolidated text 18/20 (19/07, 39/09, 31/11)
  brcko   zakon-o-postupku-ocjene-uskladjenosti-pravnih-akata-brcko-distrikta-bih   20/10

The RS laws are the National Assembly's adopted texts (legacy .doc in a ZIP, narodnaskupstinars.net), read by doc_text.py; no
gazette page of them was found, so nothing is compared with one. 44/15 is posted in Cyrillic only and is transliterated. The
Brčko laws are PDFs of the Assembly's register (skupstinabd.ba). All four are split by procurement.build_act. The runner's
connections are refused at random, so downloads are retried. --offline re-splits the originals already in raw/.
"""
import argparse
import io
import json
import re
import sys
import time
import urllib.error
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from doc_text import doc_text  # noqa: E402
from gazette_toc import latin  # noqa: E402
from tax import brcko_page, brcko_url  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
COURT = "https://www.ustavnisud.org/database/pdf/"
OHR = "https://www.ohr.int/ohr-dept/legal/laws-of-bih/pdf/New2021/RS_92-12.pdf"
COURTS_FOLDER = "Zakon o sudovima Brc--ko Distrikta BiH"
REVIEW_FOLDER = "Zakon o postupku ocjene uskladjenosti pravnih akata Brc--ko distrikta BiH"


def retried(fetch):
    """labour_bylaws.fetch, repeated while the connection is refused."""
    def get(url: str) -> bytes:
        for _ in range(30):
            try:
                return fetch(url)
            except urllib.error.HTTPError:
                raise
            except OSError as error:
                last = error
                time.sleep(1)
        raise SystemExit(f"cannot read {url}: {last}")
    return get


def rs_lines(raw: bytes) -> list[str]:
    """The lines of a .doc in a ZIP, in Latin; a PDF is read as one (the correction 92/12)."""
    if raw[:4] == b"%PDF":
        return labour_bylaws.text_lines({}, raw)
    with zipfile.ZipFile(io.BytesIO(raw)) as archive:
        name, = archive.namelist()
        text = doc_text(archive.read(name))
    return [line for line in (re.sub(r"\s+", " ", latin(x.replace("ђ", "đ").replace("Ђ", "Đ"))).strip() for x in text.split("\n")) if line]


def rs_read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = rs_lines(labour_bylaws.source(act, offline))
    for old, new in act.get("line_fixes", []):
        if lines.count(old) != 1:
            raise SystemExit(f"{act['slug']}: line {old!r} found {lines.count(old)} times")
        lines[lines.index(old)] = new
    return lines, []


def brcko_courts(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    i = lines.index("Pravosudna komisija).")   # čl. 12 st. 2, broken inside its parenthesis
    lines[i - 1:i + 1] = [lines[i - 1] + " " + lines[i]]
    i = next(i for i, line in enumerate(lines) if line.startswith("05. januar"))   # čl. 76
    lines[i - 1:i + 1] = [lines[i - 1] + " " + lines[i]]
    # Cyrillic look-alikes typed in Latin words ('julа', 'januarа', 'oktobrа')
    return [latin(line.replace("а", "a").replace("о", "o")) for line in lines], []


def review_read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    i = lines.index("APELACIONIM SUDOM DISTRIKTA I PRAVNO DEJSTVO NJEGOVIH ODLUKA")   # the title of part II, on two lines
    lines[i - 1:i + 1] = [lines[i - 1] + " " + lines[i]]
    return lines, []


def court_sections(act: dict, articles: list[dict]) -> list[str]:
    """čl. 48-79: the titles '6. Razmatranje i odlučivanje' / 'Javna rasprava' / '2) …' / '3) …', which the splitter reads in part."""
    by = {a["article"]: a for a in articles}
    tail = "\n6. Razmatranje i odlučivanje\nJavna rasprava"
    text = by["čl. 47"]["paragraphs"][0]
    if not text.endswith(tail):
        raise SystemExit("čl. 47 no longer ends with the titles of čl. 48")
    by["čl. 47"]["paragraphs"][0] = text[:-len(tail)]
    for n in range(48, 68):
        title = "Javna rasprava" if n < 57 else "2) Obustava postupka" if n < 59 else "3) Akti suda"
        entry = {"article": f"čl. {n}", "part": by[f"čl. {n}"]["part"], "section": "6. Razmatranje i odlučivanje / " + title}
        old = by[f"čl. {n}"]
        entry["paragraphs"] = old["paragraphs"]
        old.clear()
        old.update(entry)
    return ["Section titles of čl. 48–67: '6. Razmatranje i odlučivanje', under it 'Javna rasprava' (printed without the number 1) "
            "that '2) Obustava postupka' and '3) Akti suda' continue)."]


NO_GAZETTE = ("No official consolidated text is on a free official site (the gazette's e-RP database is paid), and no gazette page was "
              "found; the text is the National Assembly's adopted one. Its Latin and Cyrillic files agree word for word.")
RS_LAYOUT = {"numbered_subtitles": True}

ACTS = [
    {
        "jurisdiction": "rs",
        "slug": "zakon-o-sudovima-republike-srpske",
        "title": "Zakon o sudovima Republike Srpske",
        "gazette": "Službeni glasnik Republike Srpske 37/12, 44/15, 100/17",
        "published": {"issue": "37/12", "date": "2012-04-27",
                      "source": "act list of Službeni glasnik Republike Srpske 37/2012 on online.slglasnik.org (gazette_toc.py, MH-2318)"},
        "url": ASSEMBLY + "Zakon_o_sudovima_0.zip",
        "read": rs_read,
        "line_fixes": [("HI PRELAZNE I ZAVRŠNE ODREDBE", "XI PRELAZNE I ZAVRŠNE ODREDBE")],
        "start": "I OSNOVNE ODREDBE",
        "end": "Broj: 01-2004/11",
        "layout": RS_LAYOUT,
        "amendments": [
            {"act": "44/15", "file": "44-15.zip",
             "url": ASSEMBLY + "Zakon_%20o_%20izmj_%20%20i_%20dop_%20%20Zakona_%20o_%20sudovima_%20RS.zip"},
            {"act": "100/17", "file": "100-17.zip",
             "url": ASSEMBLY + "Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20sudovima_la.zip"},
        ],
        "also": [LIST + "zakon-o-sudovima-republike-srpske",
                 LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-sudovima-republike-srpske-0",
                 LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-sudovima-republike-srpske",
                 COURT + "U-6_13.pdf", COURT + "U-101_14.pdf"],
        "notes": [
            "Law of the National Assembly of Republika Srpska, adopted on 15 December 2011 (Broj: 01-2004/11), Službeni glasnik "
            "Republike Srpske 37/12. In force on the eighth day after publication (čl. 102); it repealed the Zakon o sudovima "
            "Republike Srpske 111/04 to 116/09 (čl. 101).",
            "The text is 37/12 with the Zakon o izmjenama i dopunama 44/15 (adopted 21 May 2015, Broj: 02/1-021-639/15) and 100/17 "
            "(adopted 18 October 2017, Broj: 02/1-021-1098/17), each in force on the eighth day after publication. " + NO_GAZETTE
            + " 44/15 is posted in Cyrillic only; its text was transliterated.",
            "The act lists of Službeni glasnik Republike Srpske 2011–2026 (gazette_toc.py, to 124/26, checked 2026-12-26) name no other amending act; "
            "the lists of 14 of these issues could not be read (50, 80, 108/12, 39, 105/14, 75, 99/16, 55, 110/18, 113/20, 3/21, 116/22, 74, 104/24).",
            "Constitutional Court of Republika Srpska: U-6/13 (19 February 2014, listed in 14/14) found čl. 71 st. 1, 2 and 3 "
            "unconstitutional, and U-101/14 (27 April 2016, listed in 39/16) the words 'i osiguravaju jedinstvenu primjenu zakona' of "
            "čl. 6. Neither changes the text here: 44/15 čl. 6 replaced čl. 71, and 100/17 čl. 1 deleted those words. For the time "
            "before those laws the decisions must be read with the text. Other decisions of the Court on this law were not searched "
            "for in full.",
            "As published: 'Osnovi sud' (čl. 26 st. 1 tač. j), 'Osovni sud' (tač. n), 'Republici Srspkoj' (čl. 33), 'mlobama' (čl. 31 "
            "st. 3 tač. g), 'naležan' (čl. 35), 'Hercegovoine' (čl. 36), '74705' for 74/05 (čl. 95). čl. 29 tač. d names the "
            "'Okružni sud' where a commercial court is meant. The number of part XI, typed 'HI' in the adopted text, is read as XI.",
            "Stale references the amendments leave: čl. 100 st. 5 refers to čl. 27 tač. ž and st. 8 to tač. e, but 100/17 čl. 4 made "
            "ž) into e) and e) into đ); st. 1 refers to tač. b for Lopare, which is in tač. a. 100/17 left čl. 28 tač. b "
            "as it was: it lists Zvornik and Srebrenica under Bijeljina, while tač. e puts them under Zvornik (čl. 99 and 100a "
            "say from when).",
        ],
    },
    {
        "jurisdiction": "rs",
        "slug": "zakon-o-ustavnom-sudu-republike-srpske",
        "title": "Zakon o Ustavnom sudu Republike Srpske",
        "gazette": "Službeni glasnik Republike Srpske 104/11, 92/12 (ispravka)",
        "published": {"issue": "104/11", "date": "2011-10-21",
                      "source": "act list of Službeni glasnik Republike Srpske 104/2011 on online.slglasnik.org (gazette_toc.py, MH-2318)"},
        "fix": court_sections,
        "url": ASSEMBLY + "zakon_o_ustavnom_sudu_RS_0.zip",
        "read": rs_read,
        "start": "I OSNOVNE ODREDBE",
        "end": "Broj: 01-1180/11",
        "layout": RS_LAYOUT,
        "amendments": [{"act": "92/12", "file": "92-12.pdf", "url": OHR}],
        "also": [LIST + "zakon-o-ustavnom-sudu-republike-srpske"],
        "notes": [
            "Law of the National Assembly of Republika Srpska, adopted on 15 July 2011 (Broj: 01-1180/11), Službeni glasnik Republike "
            "Srpske 104/11. In force on the eighth day after publication (čl. 79); it repealed the earlier law 29/94, 23/98, 97/04, "
            "54/05 – prečišćeni tekst (čl. 78).",
            "The correction 92/12 (Ispravka, No. 02/4.03-1559-112 of 1 October 2012, by the Secretary General of the Assembly) puts 72 "
            "in place of 73 in čl. 60 st. 1 tač. đ. It was read only in the English translation of the Office of the High "
            "Representative; the act list of 92/12 names it. " + NO_GAZETTE + "",
            "The act lists of Službeni glasnik Republike Srpske 2011–2026 (gazette_toc.py, to 124/26, checked 2026-12-26) name no other amending act; "
            "the lists of 14 of these issues could not be read (50, 80, 108/12, 39, 105/14, 75, 99/16, 55, 110/18, 113/20, 3/21, 116/22, 74, 104/24).",
            "As published: the first paragraph of čl. 13 and of čl. 14 has no number, though '(2)' follows it.",
        ],
    },
    {
        "jurisdiction": "brcko",
        "slug": "zakon-o-sudovima-brcko-distrikta-bih",
        "title": "Zakon o sudovima Brčko distrikta BiH",
        "gazette": "Službeni glasnik Brčko distrikta BiH 18/20 (prečišćeni tekst: 19/07, 39/09, 31/11)",
        "url": brcko_url(COURTS_FOLDER, "05B18-20 Zakon o sudovima BD BiH - prec--is--c-eni tekst.pdf"),
        "read": brcko_courts,
        "start": "I OPĆE ODREDBE",
        "layout": {"title_below": True},
        "consolidated": True,
        "amendments": [],
        "also": [brcko_page(COURTS_FOLDER), brcko_page(COURTS_FOLDER + "/Osnovni tekst zakona sa izmjenama")],
        "notes": [
            "Text: official consolidated text ('prečišćeni tekst') established by the Legislative Commission of the Assembly of Brčko "
            "District on 25. 2. 2020 (broj 01-02-209-07/20), from the Zakon o sudovima Brčko distrikta BiH 19/07 and its amendments "
            "39/09 (order of the Supervisor) and 31/11; published as Službeni glasnik Brčko distrikta BiH 18/20 (file '05B18-20' in the "
            "Assembly's register). The Commission's enacting statement above the title is left out.",
            "The register lists 19/07, the correction 20/07, 39/09, 31/11 and the consolidated text, nothing after 18/20 (checked "
            "2026-12-26). The gazette has no free act lists. čl. 76 gives the entry into force of the law (17. 7. 2007) and of its amendments (5. 1. 2010, "
            "22. 10. 2011).",
            "Two lines the PDF breaks inside a sentence were joined (čl. 12 st. 2, čl. 76), and Cyrillic look-alike letters in Latin "
            "words are written in Latin ('jula', 'januara', 'oktobra').",
            "As published: 'Članak 76'; čl. 5 st. 2 has a second, unnumbered paragraph; čl. 6 st. 3 says 'ovim Statutom'; 'propisan o članu "
            "43' (čl. 26 st. 1); 'ća' for 'će' (čl. 23 st. 4). The numbered lines of čl. 21 are cited as its paragraphs.",
        ],
    },
    {
        "jurisdiction": "brcko",
        "slug": "zakon-o-postupku-ocjene-uskladjenosti-pravnih-akata-brcko-distrikta-bih",
        "title": "Zakon o postupku ocjene usklađenosti pravnih akata Brčko Distrikta BiH",
        "gazette": "Službeni glasnik Brčko distrikta BiH 20/10",
        "url": brcko_url(REVIEW_FOLDER, "000 20-10 Zakon o postupku ocjene uskladjenosti pravnih akata Brc--ko distrikta BiH - Nalog "
                         "Supervizora.pdf"),
        "read": review_read,
        "start": "I. OSNOVNE ODREDBE",
        "layout": {"title_below": True},
        "amendments": [],
        "also": [brcko_page(REVIEW_FOLDER)],
        "notes": [
            "Law enacted by the Supervisor for Brčko (Annex I of the Supervisory Order of 4 June 2010), Službeni glasnik Brčko distrikta "
            "BiH 20/10. In force on the eighth day after publication (čl. 55); the day of publication was not found (the gazette has no "
            "free act lists). It carries out čl. 6 st. 4 of the Zakon o sudovima.",
            "The Assembly's register holds only this text, with no amending act (checked 2026-12-26).",
            "As published: the lettered sub-titles 'a) Učesnici u postupku' to 'e) Odluke …' are recorded in 'section'; the items of čl. 17 "
            "are printed 'a.' to 'd.'; čl. 54 st. 1 runs its two offences on without labels.",
        ],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS])
    args = parser.parse_args()
    labour_bylaws.fetch = retried(labour_bylaws.fetch)
    procurement.reader = lambda act: rs_lines
    for act in ACTS:
        if args.only in (None, act["slug"]):
            procurement.build_act(act, args.offline)
            if act.get("consolidated"):
                path = procurement.folder(act) / "meta.json"
                meta = json.loads(path.read_text(encoding="utf8"))
                meta["consolidation"] = {
                    "status": "official", "by": "Legislative Commission of the Assembly of Brčko District",
                    "by_bs": "Zakonodavna komisija Skupštine Brčko distrikta BiH",
                    "evidence": "official consolidated text ('prečišćeni tekst') established by the Legislative Commission of the "
                                "Assembly of Brčko District on 25. 2. 2020"}
                path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
