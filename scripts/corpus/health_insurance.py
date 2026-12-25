#!/usr/bin/env python3
"""Ingests the health insurance laws (roadmap phase 4, health insurance sweep, stage 1; MH-123).

  python3 scripts/corpus/health_insurance.py [--offline] [--only KEY]

  brcko-insurance  Zakon o zdravstvenom osiguranju Brčko distrikta Bosne i Hercegovine: the official consolidated text
                   established by the Assembly's Legislative Commission (Službeni glasnik Brčko distrikta BiH 19/20),
                   with the Zakon o izmjenama i dopunama 14/24 applied by amend.py; both PDFs from the Assembly's
                   register (skupstinabd.ba).
  brcko-care       Zakon o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine: the official consolidated text
                   (5/23), with 7/23, 31/24 and 38/26 applied by amend.py; PDFs from the Assembly's register.
  fbih-care        Zakon o zdravstvenoj zaštiti (FBiH, 46/10): the Federal Ministry of Health's PDF of the law
                   (fmoh.gov.ba), with the Zakon o dopuni Zakona o zdravstvenoj zaštiti 75/13 (gazette pages posted
                   by the same Ministry) applied by amend.py.

Not ingested here (corpus/sources/, 'Health insurance laws (MH-123)', and the follow-up issues): the FBiH Zakon o
zdravstvenom osiguranju 30/97 (gazette pages in the old YU font, five amending acts; built by fbih_health_insurance.py,
MH-340), the RS Zakon o obaveznom zdravstvenom osiguranju 93/22 (with 132/22 and 67/26; built by rs_health_insurance.py, MH-341) and the RS Zakon o
zdravstvenoj zaštiti 57/22 (with 62/25 and 59/26): each needs a consolidation by hand of its own (MH-340, MH-341, MH-342). The state has no
health insurance or health care law: health is a matter of the entities and Brčko District (checked in the act lists of
Službeni glasnik BiH 2009–2026).

The build is procurement.py's (build_act), as in banking.py: the page is cut between "start" and "end", split into
articles, and each amending act's edits (scripts/corpus/amendments/<jurisdiction>-<slug>.json) are applied, every
inserted text looked up in the amending act's page first.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tax import brcko_page, brcko_url  # noqa: E402
import fetch_act  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

BRCKO_INSURANCE = "Zakon o zdravstvenom osiguranju Brc--ko Distrikta BiH"
BRCKO_CARE = "Zakon o zdravstvenoj zas--titi Brc--ko Distrikta BiH"
FMOH = "https://fmoh.gov.ba/uploads/files/"


def move_subtitles(act: dict, articles: list[dict]) -> list[str]:
    """Section titles the splitter left at the end of the article above them, moved into "section".

    act["subtitles"] maps an article to the title lines printed after its last paragraph, in order: a numbered section
    title ("2. Davaoci usluga") and/or a lettered sub-title in lower case ("a) zdravstvena zaštita"), which the splitter
    takes for list items. The titles go to the following articles of the same part, while their section is the one the
    article had: a numbered title replaces the section, a lettered one is added after " / " until an article has a
    sub-title of its own. Done from the last article up, so that a later sub-title is in place before an earlier one
    stops at it."""
    notes = []
    index = {a["article"]: i for i, a in enumerate(articles)}
    for ident, titles in sorted(act.get("subtitles", {}).items(), key=lambda kv: -index[kv[0]]):
        i = index[ident]
        a = articles[i]
        for title in reversed(titles):
            last = a["paragraphs"][-1]
            if last == title:
                a["paragraphs"].pop()
            elif last.endswith("\n" + title):
                a["paragraphs"][-1] = last[:-len(title) - 1]
            else:
                raise SystemExit(f"{act['slug']}: {ident} does not end with {title!r}")
        old_main = (a.get("section") or "").split(" / ")[0]
        numbered = [t for t in titles if re.match(r"\d+\. ", t)]
        lettered = [t for t in titles if re.match(r"[a-zčćđšž]\) ", t)]
        if len(numbered) + len(lettered) != len(titles):
            raise SystemExit(f"{act['slug']}: {ident}: not a section title: {titles}")
        new_main = numbered[0] if numbered else old_main
        current = lettered[0] if lettered else None
        under: dict[str, list[str]] = {t: [] for t in titles}
        for b in articles[i + 1:]:
            main, _, sub = (b.get("section") or "").partition(" / ")
            if main != old_main or b.get("part") != a.get("part"):
                break
            if sub:
                current = None
            for t in numbered:
                under[t].append(b["article"])
            if current:
                under[current].append(b["article"])
            sub = sub or current
            b["section"] = new_main + (" / " + sub if sub else "")
        if not all(under.values()):
            raise SystemExit(f"{act['slug']}: {ident}: no article under {titles}")
        span = {t: arts[0] + ("–" + arts[-1][4:] if len(arts) > 1 else "") for t, arts in under.items()}
        notes.append(f"Section title(s) printed after the last paragraph of {ident}, which the splitter took for list "
                     f"items of it, moved to the section of the articles under them: "
                     + "; ".join(f"{t!r} ({span[t]})" for t in titles) + ".")
    return notes


def read_joined(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The act's lines, with the lines the PDF breaks inside a sentence or a title joined to the line above with a space:
    act["joins"] lists the first words of each such line (a title's second line, "i privatnih praksi)", or a line that
    starts with a number, "20. februara 2008.", which the splitter would take for a paragraph or list item)."""
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    lines, notes = fetch_act.prepare(lines, act.get("translate"), act.get("replace", []))
    for start in act.get("joins", []):
        hits = [k for k, line in enumerate(lines) if k and line.startswith(start)]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: join {start!r} matches {len(hits)} lines")
        lines[hits[0] - 1:hits[0] + 1] = [lines[hits[0] - 1] + " " + lines[hits[0]]]
    if act.get("joins"):
        notes.append("Lines of one sentence or title that the PDF breaks joined with a space (" + str(len(act["joins"]))
                     + "×): " + "; ".join(repr(start) for start in act["joins"]) + ".")
    for title in act.get("splits", []):   # an article title the text layer puts on the line of the first paragraph
        hits = [k for k, line in enumerate(lines) if line.startswith(title + " ")]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: split {title!r} matches {len(hits)} lines")
        lines[hits[0]:hits[0] + 1] = [title, lines[hits[0]][len(title) + 1:]]
    if act.get("splits"):
        notes.append("Article titles that the text layer puts on the line of the first paragraph taken onto a line of their "
                     "own: " + "; ".join(repr(t) for t in act["splits"]) + ".")
    return lines, notes


def join_items(act: dict, articles: list[dict]) -> list[str]:
    """With line_paragraphs, items numbered "1." are read as paragraphs: put them on the paragraph that introduces the
    list (the one ending with ':'), one per line, as corpus/README.md has list items."""
    joined = []
    for a in articles:
        out: list[str] = []
        in_list = False
        for text in a["paragraphs"]:
            if in_list and re.match(r"\d{1,2}\. ", text):
                out[-1] += "\n" + text
                if a["article"] not in joined:
                    joined.append(a["article"])
            else:
                out.append(text)
                in_list = text.endswith(":")
        a["paragraphs"] = out
    return ["Items numbered '1.', '2.' … under a paragraph ending with ':' are list items of that paragraph, not "
            "paragraphs: " + ", ".join(joined) + "."] if joined else []


def group_titles(act: dict, articles: list[dict]) -> list[str]:
    """Titles over a group of articles that the act prints on their own line above an article's own title ("Zdravstvene
    ustanove primarne zdravstvene zaštite" / "Dom zdravlja" / "Član 83."): titles_above joins the lines into one heading.
    act["group_titles"] lists (article, group title, last article or None): the group title is taken off the start of
    the heading (the heading is dropped if nothing is left) and becomes the "section" of the articles from that one to the
    next group title without a last article, or to the end of the part; a group title with a last article is a sub-title,
    added after " / " to the section of the articles up to that one."""
    notes = []
    index = {a["article"]: i for i, a in enumerate(articles)}
    groups = act.get("group_titles", [])
    for ident, title, last in sorted(groups, key=lambda g: g[2] is not None):
        i = index[ident]
        heading = articles[i].get("heading", "")
        if heading == title:
            del articles[i]["heading"]
        elif heading.startswith(title + " "):
            articles[i]["heading"] = heading[len(title) + 1:]
        else:
            raise SystemExit(f"{act['slug']}: {ident} heading {heading!r} does not start with {title!r}")
        if last is None:
            starts = {index[g[0]] for g in groups if g[2] is None}
            j = i
            while (j + 1 < len(articles) and j + 1 not in starts
                   and articles[j + 1].get("part") == articles[i].get("part")):
                j += 1
        else:
            j = index[last]
        for a in articles[i:j + 1]:
            a["section"] = a["section"] + " / " + title if last and a.get("section") else title
        notes.append(f"{title!r}: a title over {ident}–{articles[j]['article'][4:]}, printed above {ident} (and its own title); "
                     f"recorded as {'a sub-title in ' if last else ''}their section.")
    return notes


def fix(act: dict, articles: list[dict]) -> list[str]:
    return (move_subtitles(act, articles) + group_titles(act, articles)
            + (join_items(act, articles) if act.get("join_items") else []))

BRCKO_INSURANCE_NOTES = [
    "Law of the Assembly of Brčko District (in force 7 February 2002), amended by 7/02, 19/07, 2/08, 34/08 and 34/19 (čl. "
    "102 of the consolidated text gives the dates each entered into force). "
    "It governs compulsory, extended and voluntary health insurance in the District, run by the Fond zdravstvenog "
    "osiguranja Brčko distrikta (čl. 1, 4, 5); on its entry into force the entity laws on health care stopped applying in "
    "the District (čl. 101).",
    "Text: the official consolidated text ('prečišćeni tekst') established by the Legislative Commission of the Assembly "
    "on 25 February 2020 (broj 01-02-209-02/20) and published as Službeni glasnik Brčko distrikta BiH 19/20; PDF with a "
    "text layer from the Assembly's register (skupstinabd.ba, folder 'Zakon o zdravstvenom osiguranju Brčko Distrikta "
    "BiH'). The Commission's header cites the base law as 'broj 01/03', which cannot be right for a law in force since 7 "
    "February 2002 and amended by 07/02 (čl. 102); its own gazette number was not checked (the register's folder holds "
    "only 19/20 and 14/24). Kept as published.",
    "Not an official consolidated text as a whole: 19/20 with the Zakon o izmjenama i dopunama Zakona o zdravstvenom "
    "osiguranju Brčko distrikta Bosne i Hercegovine (Assembly, IV continuation of the 55th session, 14 March 2024, broj "
    "01-02-1450/24; in force on the eighth day after publication, its čl. 5), PDF of the same folder, named '08B14-24', "
    "that is Službeni glasnik Brčko distrikta BiH 14/24, applied by scripts/corpus/health_insurance.py (amend.py). The "
    "folder holds no other act.",
    "Reading of 14/24: čl. 2 adds point e) after point d) of čl. 37 st. 2, the last point (d ends with a full stop, as "
    "printed); čl. 4 adds 'i tačka e)' after 'tačka c)' in čl. 48 st. 1 ('iz člana 37, stav 2, tačka c) i tačka e) ovog "
    "zakona').",
    "Kept as published: čl. 68 numbers its paragraphs (1), (3), (4) (no (2)); the articles the amending acts deleted "
    "keep the consolidated text's note ('Član 24 brisan Zakonom o izmjenama i dopunama …', čl. 24, 43, 72; čl. 72 says "
    "'Članak'); čl. 83 st. 7 is followed by an unnumbered sentence ('Fond zdravstenog osiguranja konstantno prati …'), "
    "kept as a line of st. 7; čl. 88 prints its points 2 and 3 on the line of point 1 ('… (član 71, tačka 1), 2.ako ne "
    "informiše …'); typing slips ('zdravstenog', 'siguranja' in čl. 67 st. 3, 'osiguranjareosiguranja' in čl. 39).",
]

BRCKO_CARE_NOTES = [
    "Law of the Assembly of Brčko District, Službeni glasnik Brčko distrikta BiH 38/11, amended by 9/13, 27/14, 3/15, "
    "50/18, 34/19 and 16/20. It governs the provision of health care in the District, the health institutions and "
    "health workers; insurance rights are set by the Zakon o zdravstvenom osiguranju Brčko distrikta "
    "(brcko/zakon-o-zdravstvenom-osiguranju-brcko-distrikta-bosne-i-hercegovine).",
    "Text: the official consolidated text ('prečišćeni tekst') established by the Legislative Commission of the Assembly "
    "on 18 January 2023 (broj 01.3-02-118/23) and published as Službeni glasnik Brčko distrikta BiH 5/23; PDF with a text "
    "layer from the Assembly's register (skupstinabd.ba, folder 'Zakon o zdravstvenoj zaštiti Brčko Distrikta BiH'). The "
    "folder also holds the earlier consolidated text 52/18 and the amending acts 50/18, 34/19 and 16/20, which 5/23 "
    "includes.",
    "Not an official consolidated text as a whole: 5/23 with three amending acts of the Assembly, PDFs of the same folder, "
    "applied by scripts/corpus/health_insurance.py (amend.py): the Zakon o izmjenama Zakona o zdravstvenoj zaštiti u Brčko "
    "distriktu Bosne i Hercegovine, 7/23 (22 February 2023, broj 01-02-773/23); the Zakon o izmjenama Zakona o "
    "zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine, 31/24 (4 September 2024, broj 01-02-4873/24); the Zakon "
    "o izmjeni i dopuni Zakona o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine, 38/26 (2 December 2026, broj "
    "01-02-1589-K/26). Each is in force on the eighth day after publication. The gazette numbers are those of the "
    "register's file names ('11B7-23', '12B31-24', '13B38-26') and of the amending acts' own citations (31/24 cites "
    "'5/23 i broj 7/23', 38/26 '5/23 – prečišćeni tekst, 7/23 i 31/24').",
    "Readings of the amending acts: 7/23 čl. 3 deletes čl. 122 st. 3 and renumbers st. 4–7 as st. 3–6; the reference it "
    "leaves in the new st. 4 ('komisije iz stava 4 ovog člana', the committee of the old st. 4, now st. 3) is kept as "
    "printed. 31/24 numbers two articles 'Član 2' (čl. 80 st. 1; čl. 83 st. 3 tačka b)); the second is applied as "
    "'31/24 čl. 2 (the second article so numbered)', to the first of the two paragraphs that 5/23 numbers '(3)' in čl. 83, "
    "the one with the points; 38/26 čl. 1 then replaced čl. 83 as a whole, with its title. 31/24 čl. 1 adds point g) after "
    "point f) of čl. 72 st. 2 (f ends with a full stop, as printed). 31/24 čl. 3 prints the points of the new čl. 85 st. 4 "
    "as c), d), c), d); kept as printed. čl. 188a (31/24) and čl. 188b (38/26) are inserted as articles of the law, as "
    "the amending acts say ('Iza člana 188 dodaje se član 188a').",
    "38/26: adopted on 2 December 2026; the date of the gazette issue was not read (the register names the file "
    "'13B38-26'). Read as in force, although it may enter into force only on the eighth day after a publication in "
    "December 2026.",
    "Kept as published: 5/23 has an article čl. 85a; typing slips of the amending acts ('supa na snagu', 31/24 čl. 5, not "
    "part of the text; 'tački d), i), j), k i l)' in čl. 83 st. 3).",
]

FBIH_CARE_NOTES = [
    "Law of the Parliament of FBiH (House of Representatives 25 May 2010, House of Peoples 22 June 2010; ukaz of 30 July "
    "2010), Službene novine Federacije BiH 46/10 (2 August 2010). It governs the principles, measures, organisation and "
    "provision of health care in the Federation and the rights and duties of persons using it (čl. 1); the rights from "
    "health insurance are set by the Zakon o zdravstvenom osiguranju (čl. 3), not ingested yet (see corpus/sources/fbih.md).",
    "Text: the Federal Ministry of Health (fmoh.gov.ba, 'Zakoni i strategije' → /zakoni/3/zakon-o-zdravstvenoj-zastiti), "
    "PDF 'zakon_o_zdravstvenoj_zastiti_46-10 (1).pdf', retyped (not gazette pages), headed '(„Službene novine Federacije "
    "BiH“, broj 46/10)'.",
    "Not an official consolidated text: 46/10 with the Zakon o dopuni Zakona o zdravstvenoj zaštiti, Službene novine "
    "Federacije BiH 75/13 (House of Representatives 23 July 2013, House of Peoples 12 September 2013; ukaz of 18 September "
    "2013; in force the day after publication, its čl. 2), applied by scripts/corpus/health_insurance.py (amend.py, 1 "
    "edit), from the gazette pages the Ministry posts ('ZZZ_75_13.pdf', pages 3-4 of the issue of 27. 9. 2013; its "
    "Bosnian version, which the issue prints after the Serbian one and before the Croatian one).",
    "Paragraphs are not numbered; each paragraph of the PDF that is not a list item is one paragraph, as the law cites "
    "them by position ('stava 1. ovog člana'). Article titles are printed above the heading for some articles only "
    "(čl. 9, 13, 15–26, …), kept as 'heading'. List bullets are the Symbol font's private-use character U+F0B7 in the "
    "PDF, written '•'. The Ministry's footnote on čl. 3 ('1 Zakon objavljen 02.08.2010.godine'), which the text layer "
    "draws inside the paragraph, is left out.",
    "Amendments: the act lists of Službene novine FBiH 2010–2026 (gazette_toc.py --match 'ZDRAVSTVENOJ ZA[SŠ]TITI', read "
    "2026-12-16, MH-123) list the law (46/10) and the Zakon o dopuni 75/13 and no other act amending it (the other hits "
    "are the Government's decisions on the hospital medicines list); the Ministry's page lists the same two. Issues whose "
    "page lists no act and whose PDF was not conclusive are not covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, "
    "005.",
    "Kept as published: 'specijalizovnog' in the title of čl. 23.",
    "Constitutional Court of FBiH (MH-1480, read 2026-12-25): U-12/12 of 16. 10. 2012 (102/12; read in Službene "
    "novine Tuzlanskog kantona 14/2012) found that čl. 53 st. 5 of 46/10 breached Olovo's right to local "
    "self-government: a municipality could not found a 'lječilište'. 75/13 čl. 1 added 'lječilišta' to st. 5, so "
    "the text here is the cured one; no provision changed.",
]

ACTS = {
    "brcko-insurance": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-zdravstvenom-osiguranju-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o zdravstvenom osiguranju Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 14/24",
        "url": brcko_url(BRCKO_INSURANCE, "precisceni tekst 07B19-20 Zakon o zdravstvenom osiguranju.pdf"),
        "start": "I OSNOVNE ODREDBE",
        "fix": fix,
        "subtitles": {"čl. 20": ["a) zdravstvena zaštita"], "čl. 31": ["b) novčane naknade"],
                      "čl. 39": ["c) putni troškovi"], "čl. 83": ["2. Davaoci usluga", "a) porodični ljekar- doktor medicine"]},
        "read": read_joined,
        "joins": ["20. februara 2008."],
        "amendments": [
            {"act": "14/24", "file": "14-24.pdf",
             "url": brcko_url(BRCKO_INSURANCE, "08B14 -24 Zakon o izmjenama i dopunama Zakona o zdravstvenom osiguranju.pdf")},
        ],
        "also": [brcko_page(BRCKO_INSURANCE)],
        "notes": BRCKO_INSURANCE_NOTES,
    },
    "brcko-care": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-zdravstvenoj-zastiti-u-brcko-distriktu-bosne-i-hercegovine",
        "title": "Zakon o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 5/23 (prečišćeni tekst), 7/23, 31/24, 38/26",
        "url": brcko_url(BRCKO_CARE, "09B5-23 Zakon o zdravstvenoj zas--titi u Brc--ko distriktu BiH - prec--is--c-eni tekst.pdf"),
        "start": "DIO PRVI",
        "read": read_joined,
        "joins": ["i privatnih praksi)", "odnosno zdravstvenog saradnika)", "2014. godine, 6. marta"],
        "splits": ["(Izjava)", "(Nadležnosti komore)", "(Nadzor)"],
        "amendments": [
            {"act": "7/23", "file": "7-23.pdf",
             "url": brcko_url(BRCKO_CARE, "11B7-23 Zakon o izmjenama Zakona o zdravstvenoj zas--titi u Brc--ko distriktu BiH.pdf")},
            {"act": "31/24", "file": "31-24.pdf",
             "url": brcko_url(BRCKO_CARE, "12B31-24 Zakon o izmjenama zdravstvenoj zas--titi.pdf")},
            {"act": "38/26", "file": "38-26.pdf",
             "url": brcko_url(BRCKO_CARE, "13B38-26 Zakon o izmjeni i dopuni Zakona o zdravstvenoj zas--titi.pdf")},
        ],
        "also": [brcko_page(BRCKO_CARE)],
        "notes": BRCKO_CARE_NOTES,
    },
    "fbih-care": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-zdravstvenoj-zastiti",
        "title": "Zakon o zdravstvenoj zaštiti",
        "gazette": "Službene novine Federacije BiH 46/10, 75/13",
        "url": FMOH + "zakon_o_zdravstvenoj_zastiti_46-10%20(1).pdf",
        "start": "I. OSNOVNE ODREDBE",
        "read": read_joined,
        "translate": ("ţŢĉĈĊ\uf0b7", "žŽčČđ•"),
        "layout": {"line_paragraphs": True, "title_above": True},
        "fix": fix,
        "join_items": True,
        "group_titles": [
            ("čl. 64", "Upravljanje, rukovođenje i nadzor nad zdravstvenim ustanovama, kao i stručna tijela zdravstvene "
                       "ustanove", None),
            ("čl. 75", "Etički komitet", "čl. 78"),
            ("čl. 83", "Zdravstvene ustanove primarne zdravstvene zaštite", None),
            ("čl. 95", "Zdravstvene ustanove sekundarne zdravstvene zaštite", None),
            ("čl. 108", "Zdravstvene ustanove tercijarne zdravstvene zaštite", None),
            ("čl. 115", "Federalni zdravstveni zavodi", None),
            ("čl. 119", "Kantonalni zdravstveni zavodi", None),
        ],
        "replace": [("Načelo stalnog unapređenja kvaliteta zdravstvene zaštite Član 24.",
                     "Načelo stalnog unapređenja kvaliteta zdravstvene zaštite\nČlan 24."),
                    ("1 Zakon objavljen 02.08.2010.godine Svako lice obavezno je brinuti se o svom zdravlju.",
                     "Svako lice obavezno je brinuti se o svom zdravlju.")],
        "joins": ["184. stav 1. tačka 2. ovog zakona.", "109. ovog zakona);", "37. ovog zakona);",
                  "170. stav 2. ovog zakona);"],
        "end": "Predsjedavajući",
        "amendments": [
            {"act": "75/13", "file": "75-13.pdf", "url": FMOH + "ZZZ_75_13.pdf",
             "start": "Proglašava se Zakon o dopuni Zakona o zdravstvenoj zaštiti koji je donio Parlament Federacije BiH na sjednici Predstavničkog", "end": "Fehim"},
        ],
        "also": ["https://fmoh.gov.ba/zakoni/3/zakon-o-zdravstvenoj-zastiti"],
        "notes": FBIH_CARE_NOTES,
    },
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
