#!/usr/bin/env python3
"""Ingests the health care law of Tuzlanski kanton (roadmap phase 5; MH-168) from Službene novine Tuzlanskog kantona.

  python3 scripts/corpus/tk_health.py [--offline]

  * Zakon o zdravstvenoj zaštiti Tuzlanskog kantona, 12/25 (item 689, Serbian edition, in Cyrillic; 223 articles),
    with the Zakon o izmjenama i dopuni Zakona o zdravstvenoj zaštiti Tuzlanskog kantona, 2/26 (item 135, Croatian
    edition), applied by amend.py (scripts/corpus/amendments/canton-tuzlanski-<slug>.json).

The canton's issues are read as tk_education.py reads them (MH-166): the issue's text layer joined into paragraphs
with every hyphen at a line end kept, the act cut from its title ('З А К О Н') to the next item number, lines broken
at a column or page end rejoined, the articles split, and every text an edit inserts checked word for word against
the amending act in its issue. This recipe only adds the issues and the act to tk_education's tables and its notes.

--offline uses the issues already in the act's raw/ folder.
"""
import argparse
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import tk_education as tk  # noqa: E402

SLUG = "zakon-o-zdravstvenoj-zastiti-tuzlanskog-kantona"

tk.ISSUES.update({
    "12/25": ("2025/Sluzbene_novine_TK_BR_12-2025.pdf",
              "ГОДИНА 32 • ТУЗЛА, СРИЈЕДА, 13. АВГУСТ 2025. ГОДИНЕ • ИЗДАЊЕ НА СРПСКОМ ЈЕЗИКУ • БРОЈ 12"),
    "2/26": ("2026/Sluzbene_novine_TK_BR_2-2026.pdf",
             "GODINA 33 • TUZLA, ČETVRTAK, 12. VELJAČE 2026. GODINE • IZDANJE NA HRVATSKOM JEZIKU • BROJ 2"),
})
tk.DATES.update({"12/25": "2025-08-13", "2/26": "2026-02-12"})

ACT = {
    "title": "Закон о здравственој заштити Тузланског кантона",
    "issue": "12/25", "item": "689", "next": "690", "expected": 223,
    "consolidated_base": False,
    # the signature block after čl. 223 ('БОСНА И ХЕРЦЕГОВИНА' … 'Жарко Вујовић, с.р.') is not part of the text
    "end": "БОСНА И ХЕРЦЕГОВИНА",
    # a penal provision's reference broken before an article number, which the layout reads as an item '175.'
    # (čl. 211 st. (1) item 23), čl. 213 item 2), čl. 215 item 12))
    "rejoin": (("(чланови од 172. до", "175. овог закона);"), ("(чланови од", "172. до 176. овог закона)."),
               ("(чланови од 172. до", "176. овог закона).")),
    "amendments": [("2/26", "ZDRAVSTVENOJ")],
    "check": "health",
}

SOURCE_NOTE = (
    "Source: the whole issues of Službene novine Tuzlanskog kantona on the Assembly's site (skupstinatk.gov.ba, "
    "'Službene novine TK', files under /Dokumenti/sl_novine/<year>/; also linked from vladatk.gov.ba). 12/25 is the "
    "Serbian edition (Cyrillic); the amending law 2/26 is in the Croatian edition (Latin), and the words it inserts "
    "keep its wording.")

CHECK = (
    "Amendment check (2026-12-20): the Assembly's chronological registers of Službene novine TK (Hronološki registar, "
    "listing every act of each issue; on the site for 1994–2025) were searched for every law on health care and health "
    "institutions ('zdravstv', 'bolnic', 'apotek', 'ljekarn', 'lijek', 'pacijent', 'zarazn', 'medicin', 'klini', and "
    "their Cyrillic forms); the text of the issues 12/25–18/25 and of every issue of 2026 on the site (1/26 to 14/26; "
    "15/26 and later return 404 on 2026-12-20) was searched for the law's title in Latin and Cyrillic. The register of "
    "2025 lists the law as item 689 of 12/25 ('Zakon o zdravstvenoj zaštiti Tuzlanskog kantona 12/1433'); 2/26 (item "
    "135) is the only act that amends it; bylaws of 2026 cite it as '12/25' (1/26, 3/26, 8/26). The law names no earlier "
    "cantonal law it repeals. Not checked: issues after 14/26.")

NOTES = [
    "The amending law 2/26 (Croatian edition, Latin) was applied by two edits: čl. 1 replaces čl. 80 st. (4) with its "
    "Croatian text and deletes st. (5); čl. 2 inserts 'članak 140. stavak (2),' into čl. 220 'in the fourth line after "
    "the words „i stavak (2),”': the gazette page of 12/25 prints čl. 220 with 'члана 131. став (1) и став (2), члана' "
    "as its fourth line (its second line holds the other 'и став (2),', after 'члана 119. став (1)'), so the words go "
    "after 'члана 131. став (1) и став (2),', between the references to čl. 131 and čl. 142, in the nominative as 2/26 "
    "prints them. čl. 3 of 2/26 (entry into force on the eighth day after publication) is not part of the text.",
    "Recipe: scripts/corpus/tk_health.py, which reads the issues with tk_education.py's reader (the note on the text "
    "below names that module) and adds three corrections of the layout: the first division title 'I ОСНОВНЕ ОДРЕДБЕ', "
    "printed right under the act's title, given to čl. 1–5; the three section titles of division VIII printed between "
    "articles in sentence case ('Здравствене установе примарне здравствене заштите' above čl. 77, '… секундарне …' "
    "above čl. 89, '… терцијарне …' above čl. 102) moved from the end of the article before into `section`; and three "
    "penal items whose reference the layout broke before an article number ('(чланови од 172. до' / '175. овог "
    "закона);', čl. 211, 213, 215) rejoined.",
    "Kept as printed: čl. 201 numbers its paragraphs (1), (2), (2) and čl. 207 (1)–(6), (6), (7); čl. 62 prints an "
    "unnumbered sentence after st. (4) ('Уколико начелник/градоначелник не достави сагласност …'), kept as a line of "
    "st. (4); čl. 136, 196 and 211–223 have no title; 'Облик здравствних установа' (čl. 76 title), 'прузимање' (čl. "
    "201 title), Latin look-alike letters inside Cyrillic words ('лицa', 'свакo', "
    "'одраслa', 'oвисности', 'кажњенo', 'медицинскe-биохемијскe', …), and the lists that skip a letter (čl. 158 "
    "st. (1): а)–е), г)–и); čl. 161 st. (1): а)–д), ф)–х)).",
]


# Section titles of division VIII, printed between articles in sentence case with no number ('Здравствене установе
# примарне здравствене заштите' above čl. 77, '… секундарне …' above čl. 89, '… терцијарне …' above čl. 102), which
# fetch_act.split_articles leaves as the last line of the article before: each becomes the `section` of the articles
# under it, to the next section title or the end of the division.
SECTIONS = ("Здравствене установе примарне здравствене заштите", "Здравствене установе секундарне здравствене заштите",
            "Здравствене установе терцијарне здравствене заштите")


def sections(articles: list[dict]) -> list[str]:
    found, current, part = [], None, None
    for a in articles:
        if a.get("part") != part:
            current, part = None, a.get("part")
        if current:
            a["section"] = current
            a.update({k: a.pop(k) for k in ("heading", "paragraphs") if k in a})
        lines = a["paragraphs"][-1].split("\n")
        if lines[-1] in SECTIONS:
            current = lines[-1]
            a["paragraphs"][-1] = "\n".join(lines[:-1])
            found.append(f"{current!r} after {a['article']}")
    if len(found) != len(SECTIONS):
        raise SystemExit(f"{SLUG}: section titles found: {found}")
    return found


# The first division title, 'I ОСНОВНЕ ОДРЕДБЕ' (a Roman numeral and Cyrillic capitals, no full stop), comes right
# under the act's title, where fetch_act.split_articles keeps only a title that names its kind or number in Latin
# letters ('I. OPĆE ODREDBE'); it reads the later ones ('II ДРУШТВЕНА БРИГА …') between articles. The recipe gives it
# to the articles before 'II …' (čl. 1–5), after checking that the issue prints it there.
FIRST_PART = "I ОСНОВНЕ ОДРЕДБЕ"
_act_articles = tk.act_articles


def act_articles(raw: bytes, act: dict):
    articles, report = _act_articles(raw, act)
    lines, _ = tk.issue_lines(raw, act["issue"])
    start = lines.index(act["item"])
    if lines[start:start + 8].count(FIRST_PART) != 1 or lines[lines.index(FIRST_PART) + 1] != "Члан 1.":
        raise SystemExit(f"{SLUG}: no title {FIRST_PART!r} above Члан 1.")
    leading = [a for a in articles[:next(i for i, a in enumerate(articles) if a.get("part"))]]
    if [a["article"] for a in leading] != [f"čl. {n}" for n in range(1, 6)]:
        raise SystemExit(f"{SLUG}: articles without a division title: {[a['article'] for a in leading]}")
    for a in leading:
        a["part"] = FIRST_PART
        a.update({k: a.pop(k) for k in ("heading", "paragraphs")})   # key order as split_articles writes it
    report["sections"] = sections(articles)
    return articles, report


tk.act_articles = act_articles


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    tk.ACTS[SLUG] = ACT
    tk.SOURCE_NOTES[SLUG] = SOURCE_NOTE
    tk.CHECKS["health"] = CHECK
    tk.NOTES[SLUG] = NOTES
    return tk.build(SLUG, args.offline)


if __name__ == "__main__":
    sys.exit(main())
