#!/usr/bin/env python3
"""Ingests the laws on strike, safety at work and labour disputes of Republika Srpska and Brčko District (MH-2325).

  python3 scripts/corpus/labour_rs_brcko.py [--offline] [--only rs-strike|rs-safety|rs-disputes|brcko-strike|brcko-safety]

RS: the text is the gazette's own page (posted by the Ministry of Labour, read via the Wayback Machine), written in the Latin
script of the National Assembly's adopted text and compared with that text word by word on every build: a difference not in
the act's "differs" stops it. Amendments: scripts/corpus/amendments/rs-<slug>.json, applied by amend.py. Brčko: the PDFs of
the Assembly's register of laws. The build is procurement.py's (build_act). --offline reads the originals in raw/.
"""
import argparse
import io
import re
import sys
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_act  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
import rs_education  # noqa: E402
import yu_font  # noqa: E402
from rs_zoup import latin  # noqa: E402
from tax import brcko_page, brcko_url  # noqa: E402

MINISTRY = "https://web.archive.org/web/{}id_/https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mpb/PAO/Documents/{}"
ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
STRIKE = "Zakon o s--trajku"
SAFETY = "Zakon o sigurnosti i zas--titi zdravlja radnika na radu"


def original(act: dict, url: str, name: str, offline: bool) -> bytes:
    path = procurement.folder(act) / "raw" / name
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(labour_bylaws.fetch(url))
    return path.read_bytes()


def rs_lines(raw: bytes) -> list[str]:
    """A gazette page in Latin letters (old YU font or plain Cyrillic), or an adopted text (DOCX or .doc in a ZIP)."""
    if raw[:4] != b"%PDF":
        return [x.strip() for x in fetch_act.lines_of(raw, "adopted.zip", "", word_numbering=True) if x.strip()]
    if b"CirTimes" in raw or "ЧЛАН" not in "".join(labour_bylaws.text_lines({}, raw)).upper():
        lines = yu_font.gazette_lines(raw)
    else:
        lines = [latin(x) for x in labour_bylaws.text_lines({}, raw)]
    lines = [re.sub(r"(?<=[A-ZČĆŽŠĐ][NL])j(?=[A-ZČĆŽŠĐ])", "J", x) for x in lines]
    # 1/08: a chapter title set on the line of the last sentence before it, and "3)" for "(3)" in čl. 43
    lines = [y for x in lines for y in re.sub(r"(?<=spor\.) (?=VIII - EVIDENCIJA)", "\n", x).split("\n")]
    lines = [re.sub(r"^3\)(?= Ako se u postupku)", "(3)", x) for x in lines]
    # the signature the page prints on the same line as the last sentence, and a running header at a page's end
    return [re.sub(r" (Broj: 0\d.*|\d\d\.\d\d\.\d{4}\. SLUŽBENI GLASNIK .*)$", "", x).strip() for x in lines]


def rs_read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = rs_lines(original(act, act["url"], "gazette.pdf", offline))
    start = next(i for i, x in enumerate(lines) if x == "ZAKON" and lines[i + 1].startswith(act["second_line"]))
    lines = lines[start:next(i for i in range(start, len(lines)) if lines[i].startswith("Ovaj zakon stupa na snagu")) + 1]
    if act.get("masthead"):   # the issue's masthead, printed inside čl. 4 at the foot of the first page
        a, b = (next(i for i, x in enumerate(lines) if x.startswith(w)) for w in act["masthead"])
        del lines[a:b + 1]
    adopted = rs_lines(original(act, act["also"][0], "adopted.zip", offline))
    adopted = adopted[:next(i for i, x in enumerate(adopted) if x.startswith("Broj:"))]
    layout = {"numbered_subtitles": True}
    articles = fetch_act.split_articles(adopted, **layout)
    found = rs_education.differences(articles, act["title"], "\n".join(lines))
    if found != act["differs"]:
        raise SystemExit(f"{act['slug']}: the adopted text differs from the gazette otherwise than recorded: {found}")
    marks = len(rs_education.differences(articles, act["title"], "\n".join(lines), strict=True))
    return lines, [f"Compared word by word with the National Assembly's adopted text on every build: {len(found)} differences in "
                   f"words ({'; '.join(found)}) and {marks - len(found)} more in case or punctuation. The gazette's "
                   "wording is kept in each."]


def brcko_read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The PDF's lines: a list item printed on the line of the one before it on a line of its own, čl. 25's title parted from
    its text, the letterhead inside čl. 2 left out, a line broken inside čl. 77 joined."""
    lines = []
    for line in labour_bylaws.text_lines(act, labour_bylaws.source(act, offline)):
        lines += re.sub(r" ([mw])\)(?=\S)", r"\n\1) ", line).split("\n")
    lines = lines[next(i for i, x in enumerate(lines) if x.startswith("Na osnovu člana")) + 1:]
    if act["slug"] == "zakon-o-strajku":
        return lines, []
    a, b = lines.index("BOSNA I HERCEGOVINA БОСНА И ХЕРЦЕГОВИНА"), next(
        i for i, x in enumerate(lines) if x.startswith("Mladena Maglova 2"))
    del lines[a:b + 1]
    i = next(i for i, x in enumerate(lines) if x.startswith("(Upućivanje radnika kod drugog poslodavca) "))
    lines[i:i + 1] = [lines[i][:42], lines[i][43:]]
    i = lines.index("34/88);")
    lines[i - 1:i + 1] = [lines[i - 1] + " " + lines[i]]
    i = next(i for i, x in enumerate(lines) if x.startswith("(Novčane kazne zdravstvenoj ustanovi)"))
    lines[i + 1:i + 3] = [re.sub(r"^(\d)\)", r"(\1)", x) for x in lines[i + 1:i + 3]]   # čl. 70: "1)" for "(1)"
    return lines, ["The PDF prints items m) and w) of its lists without a space on the line of the item before them; each is put "
                   "on a line of its own. The Assembly's letterhead, printed inside čl. 2, is left out. čl. 70 prints its paragraph numbers as '1)' and '2)': written '(1)' and '(2)'."]


def rs_published(issue: str, date: str) -> dict:
    return {"issue": issue, "date": date, "source": f"act list of Službeni glasnik Republike Srpske {issue} on "
            "online.slglasnik.org (gazette_toc.py, MH-2325)"}


UNCHECKED = ("Issues whose act list was not conclusive: {}. The decisions of the Constitutional Court of Republika Srpska are "
             "in the same lists, but not by the law they concern; its site did not answer (2026-12-26), so whether it "
             "reviewed this law was not checked.")
LATER = "2010: 45, 48, 51, 130; 2012: 50, 80, 108; 2014: 39, 105; "
LAST = "2016: 75, 99; 2018: 55, 110; 2020: 113; 2021: 3; 2022: 116; 2024: 74, 104"
BRCKO_LISTS = ("The District's gazette has no free act lists, so the days of publication were not found, and amendments were "
               "looked for in the Assembly's register of laws alone (skupstinabd.ba, read 2026-12-26): its folder of this "
               "law holds {}.")

ACTS = {
    "rs-strike": {
        "jurisdiction": "rs", "slug": "zakon-o-strajku", "title": "Zakon o štrajku", "second_line": "O ŠTRAJKU",
        "gazette": "Službeni glasnik Republike Srpske 111/08, 23/20",
        "url": MINISTRY.format("20220308195844", "Zakon-o-strajku.pdf"),
        "also": [ASSEMBLY + "Zakon_o_strajku_0.zip", LIST + "zakon-o-strajku",
                 LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-strajku"],
        "published": rs_published("111/08", "2008-11-28"),
        "amendments": [{"act": "23/20", "file": "adopted-23-20.zip",
                        "url": ASSEMBLY + "Zak%20o%20izmj%20i%20dop%20Zakona%20o%20strajku_1_la.zip"}],
        "differs": [
            "čl. 2: okončanja | gazette: završetka",
            "čl. 4: donosi | gazette: donose",
            "čl. 8: ovlaštenja | gazette: ovlašćenja",
            "čl. 8: uređuje | gazette: uređuju",
            "čl. 9: okončanju | gazette: završetku",
            "čl. 9: obezbijede korištenje | gazette: obezbijedi korišćenje",
            "čl. 14: ∅ | gazette: iznesu",
            "čl. 14: iznesu | gazette: ∅",
            "čl. 16: dogovere | gazette: dogovore",
            "čl. 18: ugrožava | gazette: ugrožavaju",
            "čl. 18: okončanju | gazette: završetku",
            "čl. 19: sadržati | gazette: sadržavati",
            "čl. 23: okončanja | gazette: završetka",
            "čl. 23: za prekršaj | gazette: ∅",
            "čl. 24: okončanju | gazette: završetku",
        ],
        "notes": [
            "Law of the National Assembly of RS, broj 01-1744/08 of 5. 11. 2008, Službeni glasnik Republike Srpske 111/08 (28. 11. "
            "2008), in force on the eighth day after publication (čl. 27). It repealed the Zakon o štrajku 10/98 (čl. 26).",
            "Not an official consolidated text: none was found. The text is 111/08 with the Zakon o izmjenama i dopunama 23/20 "
            "(13. 3. 2020; broj 02/1-021-239/20 of 3. 3. 2020; in force on the eighth day after publication) applied by hand. "
            "111/08 is read on the gazette's pages (Cyrillic, old YU font, here in Latin letters as the Assembly adopted it), posted by the Ministry of "
            "Labour (vladars.net, Wayback Machine). No gazette page of 23/20 was found: its text is the Assembly's adopted one.",
            "The act lists of the gazette 2007–2026 (gazette_toc.py --gazette rs --match STRAJK, 2026-12-26, MH-2325) show no "
            "other act amending or repealing 111/08. " + UNCHECKED.format("2008: 119; " + LATER + LAST),
            "How 23/20 was read: čl. 2 deletes 'većinskog' after 'reprezentativnog' 'u cijelom tekstu Zakona u odgovarajućem "
            "padežu'; every case form was deleted. čl. 5 and 6 delete čl. 8 and 14 without renumbering ('(brisano)'). čl. 8 deletes "
            "'i član 14. st. 1. i 2.' in čl. 23 st. 1 tač. a and čl. 24 st. 1 tač. b. It changes 'grana ili djelatnost' to 'područje, "
            "oblast ili grana' only where it says so: čl. 3 and 11 keep the old words.",
            "Kept as published: čl. 23 st. 1 tač. đ cites čl. 2 st. 3, which does not exist (the rule is in st. 2); čl. 24 st. 1 "
            "tač. d fines the announcement in activities of general interest 'na način propisan članom 12', which stands in čl. "
            "13; čl. 19 st. 2 sends the decision to 'subjektima utvrđenim u čl. 5. i 12.', which name none.",
        ],
    },
    "rs-safety": {
        "jurisdiction": "rs", "slug": "zakon-o-zastiti-na-radu", "title": "Zakon o zaštiti na radu", "second_line": "O ZAŠTITI",
        "gazette": "Službeni glasnik Republike Srpske 1/08, 13/10",
        "url": MINISTRY.format("20220125011847", "Zakon%20o%20zastiti%20na%20radu.pdf"),
        "also": [ASSEMBLY + "Zakon_o_zastiti_na_radu_0.zip", LIST + "zakon-o-zastiti-na-radu",
                 LIST + "zakon-o-izmjenama-i-dopuni-zakona-o-zastiti-na-radu"],
        "published": rs_published("1/08", "2008-01-04"),
        "amendments": [{"act": "13/10", "file": "gazette-13-10.pdf", "url": MINISTRY.format(
            "20220707042603", "Zakon%20o%20zastiti%20na%20radu%20-%20izmjene%20i%20dopune.pdf")}],
        "differs": [
            "čl. 1: uređuje | gazette: uređuju",
            "čl. 2: kojima | gazette: kojim",
            "čl. 2: da ugrozi | gazette: ugroziti",
            "čl. 3: drukčije | gazette: drugačije",
            "čl. 3: kojima | gazette: kojim",
            "čl. 3: osnovama | gazette: osnovima",
            "čl. 4: ∅ | gazette: 1",
            "čl. 4: zaštita | gazette: zaštitu",
            "čl. 6: ovoga | gazette: ovog",
            "čl. 8: proizlaze | gazette: proizilaze",
            "čl. 8: kojima | gazette: kojim",
            "čl. 8: koje | gazette: koji",
            "čl. 8: mogle | gazette: mogli",
            "čl. 8: otklonjene | gazette: otklonjeni",
            "čl. 11: kojima | gazette: kojim",
            "čl. 18: svoga | gazette: svog",
            "čl. 18: ∅ | gazette: utvrđuje",
            "čl. 18: utvrđuje | gazette: ∅",
            "čl. 19: kad | gazette: kada",
            "čl. 20: osnova | gazette: osnov",
            "čl. 28: mestu | gazette: mjestu",
            "čl. 28: utvrđenim | gazette: utvrđenom",
            "čl. 32: prjedloge | gazette: prijedloge",
            "čl. 35: sredstava | gazette: sredstva",
            "čl. 40: ∅ | gazette: dužni",
            "čl. 40: dužni | gazette: ∅",
            "čl. 45: organizivan | gazette: organizovan",
            "čl. 45: utvrđuje | gazette: utvrđuju",
            "čl. 57: tč | gazette: t",
            "čl. 58: propisanim | gazette: propisanih",
            "čl. 61: podesenim | gazette: podnesenim",
            "čl. 67: koji | gazette: koja",
            "čl. 67: radniku | gazette: radnika",
            "čl. 68: svoga | gazette: svog",
            "čl. 69: primjeni | gazette: primijeni",
            "čl. 77: okončaće | gazette: završiće",
        ],
        "notes": [
            "Law of the National Assembly of RS, broj 01-1611/07 of 9. 10. 2007, Službeni glasnik Republike Srpske 1/08 (4. 1. 2008), "
            "in force on the eighth day after publication (then čl. 80, now čl. 75). It repealed the Zakon o zaštiti na radu "
            "26/93, 14/94, 21/96 and 10/98 (čl. 74).",
            "Not an official consolidated text: none was found. The text is 1/08 with the Zakon o izmjenama i dopuni 13/10 (22. 2. "
            "2010; broj 01-99/10 of 25. 1. 2010; in force on the eighth day after publication) applied by hand. Both are read on "
            "the gazette's pages (Cyrillic, old YU font, here in Latin letters as the Assembly adopted them), posted by the Ministry of Labour (vladars.net, "
            "Wayback Machine). The Assembly's page of 13/10 prints the same law without the letters of its lists.",
            "The act lists of the gazette 2007–2026 (gazette_toc.py --gazette rs --match 'ZASTITI NA RADU' and 'ZDRAVLJU NA RADU', "
            "2026-12-26, MH-2325) show no other act amending or repealing 1/08. "
            + UNCHECKED.format("2008: 50, 58, 82, 109, 119; " + LATER + LAST),
            "ARTICLES ARE RENUMBERED. 13/10 deletes čl. 50, 56, 57, 75 and 77 and says each time 'a ostali čl. pomjeraju se'. It "
            "names every article by its number in 1/08 (its čl. 8 replaces 'Član 51', the withdrawal of licences, after its čl. 7 "
            "deleted čl. 50), so all changes were made first and the articles renumbered at the end: 51–55 are now 50–54, 58–74 are "
            "55–71, 76 is 72, 78–80 are 73–75. The consolidation posted by the Savez sindikata RS numbers them the same way.",
            "13/10 DOES NOT CHANGE THE REFERENCES inside the text, which are kept as printed and still use the numbers of 1/08: čl. 51 "
            "(to čl. 51: now 50), čl. 52 st. 1 tač. ž (to čl. 54: now 53), čl. 60 (to čl. 54: now 53), čl. 64 to 67 (to čl. 53, 54, "
            "55, 62, 66: now 52, 53, 54, 59, 63), čl. 71 (to čl. 50 st. 4, deleted, 53 and 55: now 52 and 54), čl. 72 (to čl. 74: "
            "now 71). Likewise references to paragraphs it moved: čl. 71 st. 1 to čl. 18 st. 6 (now st. 5).",
            "Paragraphs renumbered by 13/10: čl. 5 st. 2, 3 are st. 3, 4; čl. 18 keeps st. 1 to 3, and its st. 5 and 6, replaced, are st. 4 "
            "and 5 (13/10 prints them '(5)' and '(6)', but deletes st. 4 and moves the others); čl. 37 st. 6 is st. 5; čl. 42 st. "
            "4, 5 are st. 3, 4; čl. 71 (then 74) st. 4 is st. 2. čl. 14 keeps the number '(1)' of its one paragraph.",
            "Two repairs of the page: 'VIII - EVIDENCIJA, SARADNJA I IZVJEŠTAVANJE' is printed on the line of the last sentence of čl. 51 "
            "and is put on its own; čl. 43 prints '3)' for '(3)'. The slips 'zašita' (čl. 2, 3) and 'organizivan' (čl. 45) are kept.",
        ],
    },
    "rs-disputes": {
        "jurisdiction": "rs", "slug": "zakon-o-mirnom-rjesavanju-radnih-sporova", "second_line": "O MIRNOM",
        "title": "Zakon o mirnom rješavanju radnih sporova",
        "gazette": "Službeni glasnik Republike Srpske 91/16",
        "url": MINISTRY.format("20220308195855", "Zakon-Mirno-rjesavanje-sporova.pdf"),
        "also": [ASSEMBLY + "Zakon%20o%20mirnom%20rjesavanju%20sporova_la.zip", LIST + "zakon-o-mirnom-rjesavanju-radnih-sporova-0"],
        "published": rs_published("91/16", "2016-10-28"), "amendments": [],
        "masthead": ("SLUŽBENI GLASNIK", "Žiro računi:"),
        "differs": [
            "čl. 18: aribitar | gazette: arbitar",
            "čl. 24: aribitar | gazette: arbitar",
            "čl. 28: agenicje | gazette: agencije",
            "čl. 32: inetresa | gazette: interesa",
            "čl. 34: ∅ | gazette: 1",
            "čl. 34: ∅ | gazette: 2",
            "čl. 35: ravnopravu | gazette: ravnopravnu",
            "čl. 41: osuđivan | gazette: osuđivano",
            "čl. 52: vi | gazette: glava v",
        ],
        "notes": [
            "Law of the National Assembly of RS, broj 02/1-021-1170/16 of 13. 10. 2016, Službeni glasnik Republike Srpske 91/16 (28. 10. "
            "2016), in force on the eighth day after publication (čl. 55). It repealed the law of the same title 71/09, 100/11 (čl. 54).",
            "Text: the gazette's pages (Cyrillic, text layer, here in Latin letters as the Assembly adopted it), posted by the Ministry of Labour "
            "(vladars.net, Wayback Machine). The issue's masthead, printed inside čl. 4, is left out.",
            "The act lists of the gazette 2016–2026 (gazette_toc.py --gazette rs --match 'RADNIH SPOROVA', 2026-12-26, MH-2325) "
            "show no act amending or repealing 91/16; 104/25 holds only the Government's decision on the fees of arbitrators and "
            "conciliators. " + UNCHECKED.format("2016: 99; 2018: 55, 110; 2020: 113; 2021: 3; 2022: 116; 2024: 74, 104"),
            "Kept as published: 'uređenja' (čl. 13); 'Službeni glasniku' (čl. 54); čl. 40 cites 'evidencije iz člana 38', which is "
            "in čl. 39.",
        ],
    },
    "brcko-strike": {
        "jurisdiction": "brcko", "slug": "zakon-o-strajku", "title": "Zakon o štrajku",
        "gazette": "Službeni glasnik Brčko distrikta BiH 3/06",
        "url": brcko_url(STRIKE, "000 03-06 Zakon o s--trajku.pdf"), "also": [brcko_page(STRIKE)],
        "read": brcko_read, "start": "ZAKON", "end": "Б о с н а", "layout": {"title_below": True}, "amendments": [],
        "notes": [
            "Law of the Assembly of Brčko District BiH, broj 0-02-022-361/05 of 14. 12. 2005, Službeni glasnik Brčko distrikta BiH 3/06, "
            "in force on the eighth day after publication (čl. 16). It ended the application of the strike laws of RS (10/98) and of "
            "the Federation (14/00) in the District (čl. 15).",
            BRCKO_LISTS.format("only 3/06") + " Text: the register's Bosnian PDF.",
            "Kept as published: two articles titled 'Odluka o stupanju u štrajk' (čl. 3 and 4); čl. 14 st. 1 tač. b cites čl. 9, "
            "which gives the worker no right but forbids hiring replacements.",
        ],
    },
    "brcko-safety": {
        "jurisdiction": "brcko", "slug": "zakon-o-sigurnosti-i-zastiti-zdravlja-radnika-na-radu",
        "title": "Zakon o sigurnosti i zaštiti zdravlja radnika na radu",
        "gazette": "Službeni glasnik Brčko distrikta BiH 20/13, 7/21",
        "url": brcko_url(SAFETY, f"000 20-13 {SAFETY}.pdf"), "also": [brcko_page(SAFETY)],
        "read": brcko_read, "start": "DIO PRVI", "end": "Broj: 01-02-150/13", "layout": {"title_below": True},
        "amendments": [{"act": "7/21", "file": "7-21.pdf", "url": brcko_url(
            SAFETY, "001B07-21 Zakon o izmjenama i dopunama Zakona o sigurnosti i zas--titi zdravlja radnika na radu.pdf")}],
        "notes": [
            "Law of the Assembly of Brčko District BiH, broj 01-02-150/13 of 24. 7. 2013, Službeni glasnik Brčko distrikta BiH 20/13, in "
            "force on the eighth day after publication (čl. 79). It repealed the Zakon o zaštiti na radu 31/05, 35/05 (čl. 78).",
            "Not an official consolidated text: the register holds none. The text is 20/13 with the Zakon o izmjenama i dopunama "
            "7/21 (broj 01-02-2293/21 of 19. 5. 2021, in force on the eighth day after publication), both the register's Bosnian PDFs. "
            + BRCKO_LISTS.format("only 20/13 and 7/21"),
            "7/21 does not change the references to the articles it replaced: čl. 73 st. 1 tač. d and f still cite čl. 51 st. 2 and čl. 53 "
            "st. 3 for rulebooks now in čl. 51 st. 7 and čl. 52 st. 8.",
            "Kept as published: gazette numbers '40/6(1)', '29/7(1)' and '18/9(1)' in čl. "
            "77; 'iz člana 33 stavova 2 i 3 ovog člana' (čl. 36); 'odgojne-obrazovno' (čl. 4 st. 2 tač. a); 'predviđene članom 6 "
            "stavom 1' (čl. 64 st. 2: čl. 6 has no paragraphs and no such measures); 'član 11 stav 4' for the rulebook of čl. 11 st. 5 "
            "(čl. 73 st. 1 tač. b, čl. 75 st. 2).",
        ],
    },
}
for _act in ACTS.values():
    if _act["jurisdiction"] == "rs":
        _act.update(read=rs_read, reader=rs_lines, start="ZAKON", layout={"numbered_subtitles": True})


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
