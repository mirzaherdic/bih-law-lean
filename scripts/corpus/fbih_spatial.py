#!/usr/bin/env python3
"""Ingests the FBiH Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine (MH-501).

  python3 scripts/corpus/fbih_spatial.py [--offline]

The framework law for spatial planning in the Federation (Službene novine FBiH 2/06), which the cantonal spatial
planning laws cite (USK Zakon o prostornom uređenju i građenju čl. 32 st. 5). No official consolidated text exists:
the base text is the Government of FBiH's old register copy of 2/06 (fbih_register.py), and the amending laws are
applied by amend.py from the edit list in scripts/corpus/amendments/fbih-<slug>.json:

  72/07, 32/08, 4/10, 13/10, 45/10   the Government's old register (Bosnian pages, windows-1250 HTML);
  85/21, 72/24                       gazette pages the Federal Ministry of Spatial Planning posts (fmpu.gov.ba,
                                     Legislativa › Zakoni), text layers;
  92/21                              the same Ministry's copy of the gazette page, set in three columns whose text
                                     layer interleaves the Cyrillic, Bosnian and Croatian versions: transcribed from
                                     pypdf's layout extraction of the page (GAZETTE_92_21).

The Ministry also posts an unofficial consolidated text (September 2024, 'Zakon_prostorno_precisceni_nesluzbeno_
sept2024.doc'); it is not used as the text, only compared with the rebuild (--compare prints the differences).
--offline re-splits the originals already downloaded to corpus/fbih/<slug>/raw/. Python 3 standard library only.
"""
import argparse
import difflib
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402
from fetch_act import ROOT  # noqa: E402

SLUG = "zakon-o-prostornom-planiranju-i-koristenju-zemljista-na-nivou-federacije-bosne-i-hercegovine"
REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
FMPU = "https://fmpu.gov.ba/wp-content/uploads/"
CONSOLIDATION = FMPU + "2024/09/Zakon_prostorno_precisceni_nesluzbeno_sept2024.doc"

# 92/21, Bosnian version, as pypdf's layout extraction of the gazette page shows it (its letters printed twice by
# the page's shadowed type face, read once), checked against the Croatian and Cyrillic versions of the same page.
GAZETTE_92_21 = (
    "ZAKON O DOPUNI ZAKONA O PROSTORNOM PLANIRANJU I KORIŠTENJU ZEMLJIŠTA NA NIVOU FEDERACIJE BOSNE I HERCEGOVINE "
    "Član 1. U Zakonu o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine "
    "(\"Službene novine Federacije BiH\", br. 2/06, 72/07, 32/08, 4/10, 13/10, 45/10 i 85/21), u članu 30. u stavu 1. "
    "iza riječi \"oblasti\" dodaju se riječi: \"regionalnog i prostornog planiranja,\". "
    "U članu 30. u stavu 1. Zakona nakon riječi \"saobraćaja\" dodaju se riječi: \"hortikulture i pejzažne "
    "arhitekture,\". Član 2. Ovaj Zakon stupa na snagu narednog dana od dana objave u \"Službenim novinama Federacije "
    "BiH\"."
)

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 2/06; in force on the eighth day "
    "after publication (čl. 118). It governs planning of land use at the level of the Federation: the planning "
    "documents, their kinds, content, preparation and adoption, land use (urban planning consent, building permit, "
    "use permit, removal) for the buildings and works the Federal Ministry permits (čl. 40), supervision and fines "
    "(čl. 1). Cantons regulate spatial planning in their own laws within this framework (čl. 16, 24, 29; 4/10 čl. 44 "
    "gave the cantonal assemblies six months to align their laws, čl. 116a).",
    "Text: Službene novine FBiH of 2006–2010 have no free act text on sluzbenilist.ba. The base text is the Government "
    "of FBiH's old register of laws (fbihvlada.gov.ba/bosanski/zakoni/2006/zakoni/5bos.htm, Bosnian; "
    "scripts/corpus/fbih_register.py), its copy of the law as published, not a gazette page; its title line reads "
    "'O PROSTORNOM PLANIRANU' (sic), the register's list and every amending law 'planiranju'. The register also has "
    "a Croatian version (5hrv.htm), used only to check readings. The act prints no paragraph numbers; the amending "
    "laws and the law's own references ('stav 3. ovog člana', 72/24 'stav (1)') count paragraphs by position, as here.",
    "Not an official consolidated text: 2/06 with the amending laws applied by scripts/corpus/fbih_spatial.py "
    "(amend.py): Zakon o izmjenama i dopunama 72/07 (register 2007/zakoni/17bos.htm), 32/08 (2008/zakoni/13bos.htm), "
    "4/10 (2010/zakoni/3bos.htm; in force on the eighth day after publication), Zakon o dopuni 13/10 "
    "(2010/zakoni/20bos.htm) and 45/10 (2010/zakoni/38bos.html), all from the Government's old register; Zakon o "
    "dopunama 85/21 (gazette pages 15–16 of 22. 10. 2021), Zakon o dopuni 92/21 (17. 11. 2021) and Zakon o "
    "izmjenama i dopunama 72/24 (13. 9. 2024; in force on the eighth day after publication) from the gazette pages "
    "the Federal Ministry of Spatial Planning posts (fmpu.gov.ba, Legislativa › Zakoni). The others enter into force "
    "on the day after publication. The amending laws' own articles on entry into force, on the consolidated text "
    "(4/10 čl. 45) and on the Government's deadline for the e-permit Uredba (72/24 čl. 12: three months) are not part "
    "of the law's text.",
    "92/21 is set in three columns on its gazette page, and the page's text layer interleaves the Cyrillic, Bosnian "
    "and Croatian versions line by line; its Bosnian text was read from pypdf's layout extraction of the page "
    "(GAZETTE_92_21 in fbih_spatial.py) and checked against the Croatian version (readable in the text layer).",
    "The Ministry's unofficial consolidated text (fmpu.gov.ba, 'Zakon_prostorno_precisceni_nesluzbeno_sept2024.doc', "
    "September 2024, through 72/24) was compared with the rebuild article by article (fbih_spatial.py --compare); it "
    "is not the source. It rewords the text in places (e.g. 'regulacionih' for 'regulacijskih' and 'opštine' for "
    "'općine' in čl. 22b and 22c, which 4/10 inserted) and numbers lists the register prints without labels; where "
    "it differs from the register or the amending law the register or the amending law is followed.",
    "Amendments: the act lists of Službene novine FBiH on sluzbenilist.ba, 2006–2026 (gazette_toc.py --match "
    "'PROSTORNOM PLANIRANJU', 'KORI.TENJU ZEMLJI', 'PROSTORNI PLAN', read 2026-12-17, MH-501) list 2/06 (18. 1. 2006), "
    "72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21 and 72/24 and no other law amending it; the other hits are the "
    "Federation's spatial plan decisions (Odluka o pristupanju izradi 2/08 and 77/25, Prostorna osnova 47/11), the "
    "Ministry's decisions on the plan's council and a 2007 working group on amendments. Issues 2012/072, 2018/090, "
    "2019/059, 2019/061, 2022/004 and 2022/005 list no act and their PDFs were not conclusive (not covered). The "
    "Government's old register (2006–2018) lists the same laws to 45/10; the Ministry's page of laws lists the law "
    "with 85/21, 92/21 and 72/24. No search for decisions of the Constitutional Court of FBiH on this law was made.",
    "Constitutional Court of FBiH (MH-1152; the Court's old page in the Internet Archive's copy, read "
    "2026-12-24): U-6/06 of 30 June 2006 found the law as a whole (2/06) not in disagreement with the FBiH "
    "Constitution, and U-2/06 of the same day found that čl. 115 does not breach the right to local self-government; "
    "no provision changed.",
    "Readings of the amending laws (each edit in the edit list names the provision it carries out): 72/07 čl. 2 adds "
    "'(u daljnjem tekstu: Komisija)' 'iza riječi \"Hercegovina\"' in čl. 9 st. 3 tač. 3, whose only such word is "
    "'Hercegovini': added after it. 72/07 čl. 4 adds 'rehabilitacija' after 'sanacija' in the list of čl. 34 st. 3: "
    "'sanacija, rehabilitacija, izvođenje'. 72/07 čl. 5 adds items 6) and 7) after item 5) of čl. 40 st. 1, which "
    "keeps its full stop; 72/24 čl. 2 replaces 'the full stop at the end of item 7)' by a comma, but item 7) was quoted "
    "without one, so the comma and the words are appended. 4/10 čl. 2 prints the new indent '-zoning plan,' without a "
    "space after the dash (a space put, as in the other indents) and deletes 'Sarajevo i Mostar' with the space before "
    "it. 4/10 čl. 13 'U stavu 5.' and 4/10 čl. 18 'U tački 10)' are read as numbered before the renumbering each "
    "article states at its end (the paragraph on temporary buildings, 'istražnih radova'; the item with 'invalidnih "
    "lica'). 4/10 čl. 22 and 72/24 čl. 6–7: čl. 46b–46e are kept as '(brisano)'; with the sub-title 'b2) Lokacijska "
    "informacija za privremene građevine' deleted, čl. 46d and 46e stand under 'b1) Lokacijska informacija'. 4/10 čl. "
    "25 deletes 'ako su podaci iz njih poslužili za izradu glavnog projekta' in čl. 55 st. 1 tač. 7: deleted with the "
    "comma after it ('istražnim radovima, te tehnološki elaborat'). 4/10 čl. 31 adds 'odnosno lokacijske informacije' "
    "'iza riječi \"saglasnost\"' in čl. 62 st. 4, which reads 'urbanističke saglasnosti … ili saglasnosti vlasnika': "
    "added after the first, the urban planning consent, which the amending law pairs with the location information "
    "throughout. 4/10 čl. 35 and 72/24 čl. 11 add the chapters 'Va. UPOTREBA I ODRŽAVANJE GRAĐEVINE' (čl. 77a) and "
    "'VIa. PROVOĐENJE POSTUPKA IZDAVANJA E-DOZVOLA' (čl. 81c–81g), which carry no section title. 4/10 čl. 41 adds "
    "'člana 29. stav 4' after 'iz' in čl. 111 st. 5 as quoted, without punctuation (the Ministry's consolidation writes "
    "'člana 29. stav 4.;'). 92/21 adds 'hortikulture i pejzažne arhitekture,' 'nakon riječi \"saobraćaja\"' in čl. "
    "30 st. 1, which reads 'saobraćaja, koji': added after the comma, where the Croatian version puts it ('nakon riječi "
    "\"prometa,\"'). 72/24 čl. 10 deletes the opening words of čl. 64 st. 3, which then begins 'uz zahtjev' in small "
    "letters (kept).",
    "The amending laws quote words of the law differently from the register's text in five places; each edit is "
    "applied to the words as the register prints them: 4/10 čl. 16 '(regulacijski plan ili urbanistički projekat)' and "
    "'utvrđuje urbanističko-tehničke uslove' (čl. 40 st. 2 reads '(regulacioni plan ili urbanistički projekt)', "
    "'utvrđuje urbanističko-tehničke uvjete'); 4/10 čl. 3 'projekat' (čl. 7 tač. 7 'projekt'); 4/10 čl. 25 'uslovi' "
    "(čl. 55 st. 2 'uvjeti'); 4/10 čl. 27 'urbanističko-tehničkim uslovima' (čl. 56 st. 1 'uvjetima'); 72/24 čl. 10 "
    "'člana 55. stav (1)' (čl. 64 st. 3 'člana 55. stav 1.'). Whether the gazette's 2/06 text reads 'uslovi' where the "
    "register reads 'uvjeti' could not be checked (no free gazette page of 2/06).",
    "Inserted text is taken as quoted. Words quoted with a full stop inside the closing quotation mark where the item "
    "goes on with ';' are inserted without it (4/10 čl. 18 '…sposobnostima.' in čl. 42 tač. 11; 4/10 čl. 30 "
    "'…otpadom.' in čl. 61 st. 6 tač. 6). Paragraphs and items quoted without closing punctuation are kept so: čl. 17 "
    "st. 4, čl. 35 st. 3, čl. 41 st. 2, čl. 42 tač. 9, čl. 55 st. 1 tač. 9, čl. 56 st. 8, čl. 64 st. 3 tač. 4 and 9, "
    "čl. 64 st. 4, čl. 75 st. 3, čl. 79 st. 2 tač. 5, čl. 115 st. 3, čl. 116a; the items they follow keep the full stop "
    "that ended the list (čl. 17 st. 2 tač. 7, čl. 40 st. 1 tač. 5, čl. 64 st. 3 tač. 8, čl. 79 st. 2 tač. 4). The "
    "lists of čl. 22b, 46b, 46c and 55a (4/10) are printed without labels on the register's Bosnian and Croatian pages "
    "alike and are kept unlabelled (the Ministry's consolidation numbers them 1), 2), …). 72/24 breaks three compounds "
    "after their hyphen at a line end ('urbanističko-' / 'tehničkim', 'investiciono-' / 'tehničkoj', 'e-' / 'dozvola'); "
    "they are read with the hyphen. Its words broken with an en dash and a space ('dokume– nata') are joined.",
    "Kept as published: 'aktivnsoti' (čl. 15 st. 2), 'misljenje' (čl. 16 st. 2), 'tehologije' (čl. 35 st. 7), "
    "'urbanisticke' (čl. 38 st. 4), 'dobrenje' (čl. 77 st. 2), 'vrsi' (čl. 79 st. 3), 'nadleznosti' (čl. 84), "
    "'primjenjue' (čl. 87), 'proglasena' (čl. 93 st. 4), 'rjesenja' (čl. 95), 'izadi' (čl. 101), spaces before "
    "punctuation in the penal provisions ('ako :', 'KM .'), 'čl. 81.. st.' (čl. 111 st. 4). Two sub-titles under '3. "
    "Posebni slučajevi građenja' are both lettered 'd)' (over čl. 64 and čl. 65; the consolidation letters the second "
    "'e)'). čl. 21 st. 2 cites 'člana 21.' (its own article; the urban plan is čl. 20). čl. 49 prints the paragraph on "
    "the minimum preparation of building land as item '8.' of the list of st. 1. 2/06 printed čl. 46 st. 3 as a copy of "
    "čl. 50 st. 1, which 4/10 čl. 21 deleted.",
]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Repairs of the register's page that this act needs; returns notes on them."""
    notes = []
    for a in articles:
        for i, text in enumerate(a["paragraphs"]):
            new = re.sub(r"(?m)^(\d{1,2}\))(?=\S)", r"\1 ", text)
            if new != text:
                a["paragraphs"][i] = new
                notes.append(f"{a['article']}: a space put after the list label printed without one "
                             f"({re.search(r'(?m)^\d{1,2}\)(?=\S).{0,15}', text).group(0)!r}); the line is an item "
                             f"of the paragraph above it, not a paragraph of its own.")
        out: list[str] = []
        for text in a["paragraphs"]:   # an item read as a paragraph: it continues the list above it
            m = re.match(r"(\d{1,2})[.)] ", text)
            last = re.match(r"(\d{1,2})[.)] ", out[-1].split("\n")[-1]) if out else None
            if out and m and ((last and int(last.group(1)) + 1 == int(m.group(1)))
                              or (m.group(1) == "1" and out[-1].endswith(":"))):
                notes.append(f"{a['article']}: the line {text[:25]!r} continues the list of the paragraph above it "
                             f"and is kept in that paragraph, as an item.")
                out[-1] += "\n" + text
            else:
                out.append(text)
        a["paragraphs"] = out
    return notes


ACT = {
    "jurisdiction": "fbih",
    "slug": SLUG,
    "title": "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
    "url": REGISTER + "2006/zakoni/5bos.htm",
    "reader": "fbih_register",
    "dash_hyphens": True,
    # 72/24 breaks these compounds after their hyphen at a line end ('urbanističko-' / 'tehničkim uvjetima'); the
    # text layer reader joins them as one word. Read with the hyphen, as the law writes them elsewhere.
    "compounds": [("urbanističkotehničk", "urbanističko-tehničk"), ("investicionotehničk", "investiciono-tehničk"),
                  ("ishodovanja edozvola", "ishodovanja e-dozvola")],
    "start": "ZAKON",
    "end_line": "Predsjedavajući",
    "layout": {"line_paragraphs": True},
    "amendments": [
        {"act": "72/07", "file": "72-07.html", "url": REGISTER + "2007/zakoni/17bos.htm"},
        {"act": "32/08", "file": "32-08.html", "url": REGISTER + "2008/zakoni/13bos.htm"},
        {"act": "4/10", "file": "4-10.html", "url": REGISTER + "2010/zakoni/3bos.htm"},
        {"act": "13/10", "file": "13-10.html", "url": REGISTER + "2010/zakoni/20bos.htm"},
        {"act": "45/10", "file": "45-10.html", "url": REGISTER + "2010/zakoni/38bos.html"},
        {"act": "85/21", "file": "85-21.pdf",
         "url": FMPU + "2021/12/Zakon-o-dopunama-zakona-o-prostornom-planiranju-i-kori%C5%A1tenju-zemlji%C5%A1ta-na-"
                       "nivou-Federacije-Bosne-i-Hercegovine-85-21.pdf",
         "start": "U Zakonu o prostornom planiranju i korištenju zemljišta na nivou", "end": "Član 3."},
        {"act": "92/21", "file": "92-21.pdf",
         "url": FMPU + "2021/12/Zakon-o-dopuni-Zakona-o-prostornom-planiranju-i-kori%C5%A1tenju-zemlji%C5%A1ta-na-"
                       "nivou-Federacije-Bosne-i-Hercegovine-92-21.pdf",
         "transcription": GAZETTE_92_21},
        {"act": "72/24", "file": "72-24.pdf", "url": FMPU + "2024/09/Zakon_prostorno_izmjene_i_dopune_72-24.pdf",
         "start": "U Zakonu o prostornom planiranju i korištenju zemljišta na nivou", "end": "Član 13."},
    ],
    "also": [REGISTER + "2006/zakoni/5hrv.htm", "https://fmpu.gov.ba/legislativa/zakoni/", CONSOLIDATION],
    "published": {"issue": "2/06", "date": "2006-01-18",
                  "source": "act list of Službene novine FBiH 2/06 on sluzbenilist.ba (gazette_toc.py, MH-501)"},
    "notes": NOTES,
    "fix": fix,
}


def folder() -> Path:
    return ROOT / "corpus" / ACT["jurisdiction"] / SLUG


def compare() -> None:
    """Prints the differences between the rebuild and the Ministry's unofficial consolidation, article by article."""
    import json
    import doc_text
    import labour_bylaws
    path = folder() / "raw" / "consolidation.doc"
    if not path.exists():
        path.write_bytes(labour_bylaws.fetch(CONSOLIDATION))
    lines = [re.sub(r"\s+", " ", line).strip() for line in doc_text.doc_text(path.read_bytes()).splitlines()]
    theirs: dict[str, list[str]] = {}
    current = None
    for line in lines:
        m = re.fullmatch(r"Član (\d+[a-z]?)\.", line)
        if m:
            current = "čl. " + m.group(1)
            theirs[current] = []
        elif current and line:
            theirs[current].append(line)
    ours = [json.loads(line) for line in (folder() / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    titles = {t.strip() for a in ours for f in ("part", "section") for t in a.get(f, "").split(" / ")}
    for a in ours:
        mine = [squash(x) for x in "\n".join(a["paragraphs"]).splitlines()]
        other = [squash(x) for x in theirs.get(a["article"], []) if x.strip() not in titles
                 and not x.startswith(("b2) ", "VIa. "))]
        if mine != other:
            for d in difflib.unified_diff(other, mine, "consolidation", "rebuild", lineterm="", n=0):
                if not d.startswith(("---", "+++", "@@")):
                    print(f"{a['article']}: {d}")


def squash(text: str) -> str:
    """Quotation marks, dashes, list bullets and spacing are not compared."""
    text = re.sub(r"^[-–]\s*", "", text.strip()).replace("–", "-")
    return re.sub(r"\s+", " ", re.sub(r"[„“”\"«»]", "", text)).strip()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="print the differences from the Ministry's "
                                                               "unofficial consolidation (after a build)")
    args = parser.parse_args()
    if args.compare:
        compare()
        return 0
    procurement.build_act(ACT, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
