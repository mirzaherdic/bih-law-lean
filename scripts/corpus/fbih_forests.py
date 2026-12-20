#!/usr/bin/env python3
"""Ingests the old FBiH Zakon o šumama and the Uredba o šumama that replaced it (MH-699), and the Uredba's payment
instruction (MH-705).

  python3 scripts/corpus/fbih_forests.py [--offline] [--only law|decree|instruction]

  law     Zakon o šumama, Službene novine Federacije BiH 20/02, from the Government of FBiH's old register of laws
          (fbih_register.py), with 29/03 and 37/04 (same register) applied by amend.py.
  decree  Uredba o šumama, Službene novine Federacije BiH 83/09, from the Federal Ministry of Agriculture, Water
          Management and Forestry's PDF of the gazette pages (text layer in the Latin YU font, decoded by
          yu_font.decode), with 26/10, 38/10 and 60/11 (the Ministry's PDFs) applied by amend.py; 33/10 was not
          found on a free official site (corpus/sources/fbih.md, MH-699).
  instruction  Naputak o načinu obračunavanja, rokovima i postupku plaćanja naknada za zaštitu i unaprjeđenje šuma,
          Službene novine Federacije BiH 44/10, issued by the federal minister under the Uredba's čl. 46 st. 5, from the
          Ministry's PDF (Croatian text, text layer; the form Obrazac ONŠ a JPEG page, not ingested). The act has no
          articles: points 1.-54., numbered once through chapters I.-VI. (chapter III in sections A.-I.), cited as
          'članka 4. ovog Naputka' and 'točki 13.'; each point is an entry "čl. N" (MH-705), the chapter its "part" and
          the section its "section".

The payment rulebook (fbih/pravilnik-o-nacinu-uplate-pripadnosti-i-raspodjele-javnih-prihoda-…, tač. 5.8) pays the
arrears of forest charges assessed under both acts. Neither has an official consolidated text, so "consolidated"
is false and each amendment is an edit list in scripts/corpus/amendments/fbih-<slug>.json.

The law's titles are numbered in up to three levels ("2. OČUVANJE I ZAŠTITA …", "2.2. Zaštita šuma …", "2.2.1.
Zaštita šuma od požara"), which fetch_act's title reader does not take: titles() takes them out of the lines before
the articles are split (a numbered line with no closing punctuation in the run of lines right above an article
heading, a line in capitals continuing a chapter title) and sets "part" (the chapter) and "section" (the section,
" / " the subsection) itself. Paragraphs are not numbered; each line that is not a list item is one, and the
definitions of čl. 3 ("1. Čista sječa …" to "20. …") are list items of its single paragraph.

The Ministry's server (fmpvs.gov.ba) sends no intermediate certificate, so its files are fetched without checking
the certificate chain (the host name is still the Ministry's); --offline re-splits the files in raw/.
"""
import argparse
import datetime as dt
import json
import re
import ssl
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fbih_register  # noqa: E402
from fetch_act import (ROOT, USER_AGENT, check_sequence, count_articles, download, heading_of, lines_of,  # noqa: E402
                       prepare, raw_name, split_articles)
from yu_font import decode, decode_counts  # noqa: E402

REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
COURT = "https://www.ustavnisudfbih.ba/"
FMPVS = "https://fmpvs.gov.ba/wp-content/uploads/2017/Sumarstvo-lovstvo/sumarstvo-uredbe/"
FMPVS_RULES = "https://fmpvs.gov.ba/wp-content/uploads/2017/Sumarstvo-lovstvo/Sumarstvo-pravilnici/"

TITLE = re.compile(r"^\d+\.?(\d+\.)*\s?[A-ZČĆŠŽĐ]")
CHAPTER = re.compile(r"^\d+\.?\s?[A-ZČĆŠŽĐ]")   # "2. OČUVANJE …", "4 GOSPODARENJE …" (printed without the dot)

LAW_NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 20/02, in force on the day after "
    "publication (čl. 81). It governs the preservation and protection of forests, planning and management, their "
    "financing, supervision and penalties in the Federation (čl. 1). Its charges and their distribution: the charge "
    "for clearing forests (čl. 4 st. 9: 40% Federation, 60% canton), for exclusion from a forest management area "
    "(čl. 19 st. 8, the canton), the funds for simple biological reproduction (čl. 26 st. 2-4: 15%), for extended "
    "reproduction (čl. 27, čl. 60 st. 1 tač. b and st. 3: 3%), the sale of state forests (čl. 45 st. 3: 40/60) and "
    "the charge for the generally beneficial functions of forests (čl. 60 st. 1 tač. a and st. 2: 0,1% of a legal "
    "person's revenue), the last two paid 20% Federation and 80% canton (čl. 60 st. 4). The payment rulebook's "
    "tač. 5.8.1 and 5.8.8 name it as '20/02, 29/03 i 37/04'.",
    "Text (MH-699): the law as published, 20/02, from the Government of FBiH's register of laws (" + REGISTER +
    "2002/zakoni/13%20boszakon%20o%20sumama.htm, Bosnian; scripts/corpus/fbih_register.py), with 29/03 "
    "(2003/zakoni/30bos.htm) and 37/04 (2004/zakoni/23bos.htm) from the same register applied by amend.py. These are "
    "the Government's copies of the texts as published, not gazette pages; the Croatian page of 20/02 "
    "(13%20hrv_zakon%20o%20sumama.htm) was not used. Paragraphs are not numbered: 'stav N' is the N-th paragraph "
    "as the register prints them (one per line, list items joined to their paragraph), which is how 29/03 counts "
    "them (čl. 4 st. 9 is the charge for clearing, čl. 60 st. 4 the 20/80 split).",
    "End of application (MH-699): not repealed by an act of the Parliament; the act lists of Službene novine "
    "Federacije BiH 2002-2013 (gazette_toc.py --match SUMAMA) show the law 20/02 (29. 5. 2002), 29/03 (30. 6. 2003) and "
    "37/04 (10. 7. 2004) and no repealing act. The Constitutional Court of the Federation, judgment U-26/08 of 14. 4. "
    "2009 (published in 36/09 of 27. 5. 2009; the Court's text on ustavnisudfbih.ba, /bs/open_page_nw.php?l=bs&pid=97), "
    "held that the law violated the municipalities' right to local self-government (point 1) and gave the Parliament "
    "six months from publication to align it, 'do kada se ovaj zakon može primjenjivati' (point 2). The Parliament did "
    "not (the Court's decision of 22. 2. 2011 on the same page: the judgment 'nije izvršena'), so the law ceased to "
    "apply six months after 27. 5. 2009; the Uredba o šumama 83/09 čl. 60 speaks of 'prestanka primjene Zakona o "
    "šumama' and keeps it for procedures started before. The day the six months end is read here, not printed.",

    "29/03 čl. 1 replaces 'namjenski fond Federacije' odnosno 'namjenski fond kantona' by 'budžet Federacije' "
    "odnosno 'budžet kantona' in fourteen listed paragraphs. The words stand there in other cases ('namjenskog fonda "
    "Federacije', 'namjenskih fondova kantona', 'u namjenski fond kantona') and once with their full name and "
    "abbreviation (čl. 4 st. 9: 'prihod namjenskog fonda za unapređenje šumarstva Federacije (u daljem tekstu: "
    "namjenski fond Federacije)'); each edit replaces the case form printed with the same case of 'budžet', and in "
    "čl. 4 st. 9 the whole name with its abbreviation, so that the paragraph reads 'prihod budžeta Federacije … "
    "odnosno budžeta kantona'. Paragraphs 29/03 does not list keep 'namjenski fond' as printed (čl. 17 st. 3, 19 st. 8, "
    "57 st. 1, 59 st. 1, 61 st. 1-4), and so does čl. 71 st. 1 tač. 25 ('u prihode namjenskih fondova za šumarstvo'), "
    "whose words are not those 29/03 replaces; an edit 'absent' checks that no other paragraph keeps them. 29/03 čl. 2 "
    "inserts čl. 60 st. 6 and renumbers st. 6 and 7 as 7 and 8; 37/04 čl. 1 replaces čl. 49 st. 9.",
]

DECREE_NOTES = [
    "Decree of the Government of the Federation of BiH (Vlada Federacije), adopted at its 129th session on 23. 12. "
    "2009 under čl. 19 st. 1 of the Zakon o Vladi Federacije, Službene novine Federacije BiH 83/09, in force on the "
    "day after publication (čl. 62). It governs the same matters as the Zakon o šumama 20/02, whose application had "
    "ended (čl. 60: 'Postupci koji su započeti do dana prestanka primjene Zakona o šumama … rješavaće se u skladu sa "
    "odredbama tog Zakona'), and was to apply until the Parliament adopted a Zakon o šumama, at most 90 days (čl. 61 "
    "as published), then to 30. 6. 2010 (26/10 čl. 10), then with no end date (38/10 čl. 1). Its charges: for "
    "professional work in private forests (čl. 30 st. 2, at most 10% of the stumpage price, 26/10 čl. 3), for the use "
    "of state forests (čl. 33: 7% of the revenue from wood and non-wood products, split by čl. 47 st. 1 as 1,0% "
    "Federation, 1,0% canton and 5,0% municipality), for exclusion from a forest management area (čl. 37 st. 3: 40/60), "
    "for changing the purpose of forest land (čl. 38 st. 6, 40 st. 4, 41 st. 4: 40/60), lease and easement charges "
    "(čl. 40 st. 3, 41 st. 3: Federation) and the charge for the generally beneficial functions of forests (čl. 48: "
    "0,07% of revenue, 20/80). The payment rulebook's tač. 5.8.1 names it as '83/09, 26/10, 33/10, 38/10 i 60/11'.",
    "Text (MH-699): 83/09 from the Federal Ministry of Agriculture, Water Management and Forestry's PDF of the "
    "gazette pages (" + FMPVS + "Uredba-o-sumama.pdf), whose text layer is set in the Latin YU font (yu_fonts.py: "
    "CCTimesRoman, latin-yu) and decoded by yu_font.decode; 38/10 from the same kind of PDF (Uredba-sum-38-10.pdf); "
    "26/10 and 60/11 from the Ministry's retyped copies (Uredba-o-izmjenama-i-dopunama-Uredbe.pdf, uredba-sum-60-11.pdf, "
    "headed 'Službene novine Federacije BiH, broj 26/10' and '… 60/11'), applied by amend.py. 33/10, which the payment "
    "rulebook lists between 26/10 and 38/10, was not found on a free official site (corpus/sources/fbih.md, MH-699): "
    "38/10 cites the Uredba as '83/09 i 26/10' and 60/11 as '83/09, 26/10 i 38/10', so 33/10 is not an amending "
    "decree those two count; it is not applied, and what it holds is not known.",
    "Gazette and end (MH-699): the act lists of Službene novine Federacije BiH 2008-2013 show 83/09 (30. 12. 2009), "
    "26/10 (5. 5. 2010) and 38/10 (30. 6. 2010), the Ministry's Naputak on the charges 44/10 (28. 7. 2010, read on "
    "fmpvs.gov.ba, not ingested) and, in 33/10 (7. 6. 2010), an untitled 'ISPRAVKU' among the corrections; the "
    "Constitutional Court cites the Uredba as '83/09, 26/10, 33/10 i 38/10', so 33/10 is most likely that correction, "
    "whose text is not free (not applied). The act list of 60/11 (14. 9. 2011) does not list the Uredba o izmjenama i "
    "dopunama of 5. 9. 2011; it is applied as the Ministry's copy, headed '60/11', gives it, and the payment rulebook "
    "cites 60/11 too. The Constitutional Court of the Federation, judgment U-28/10 of 23. 3. 2011 (published in 34/11 "
    "of 6. 6. 2011; the Court's text on ustavnisudfbih.ba, /hr/open_page_nw.php?l=hr&pid=190), held that the Uredba "
    "violated the municipality of Konjic's right to local self-government, the Government having had no "
    "constitutional or statutory basis to regulate forestry by decree (point 1), and allowed it to apply for six "
    "months from publication until a law regulated the matter (point 2: 'U ostavljenom periodu može se primjenjivati "
    "Uredba o šumama'); its decision of 6. 3. 2012 found the judgment not executed. So the Uredba applied until six "
    "months after 6. 6. 2011 (read here, not printed); 60/11 was adopted within that period.",
    "The PDF of 83/09 holds the Uredba alone (no running headers, masthead or other acts); chapter VI's title is "
    "printed 'VI . ŠUME I ŠUMSKO ZEMLJIŠTE …', kept so. The amending decrees quote new and replaced paragraphs without "
    "their printed number; the number they give ('dodaje se novi stav 3.', 'stav 2. mijenja se i glasi') is printed "
    "before them as '(3)', '(2)', as the Uredba numbers its paragraphs, and the renumbering clause of 26/10 čl. 2 "
    "('Dosadašnji st. 3., 4., 5., 6. i 7. postaju st. 4., 5., 6., 7. i 8.') is applied to the printed numbers; čl. 59, "
    "which prints no number, gets its new st. 2 (26/10 čl. 9) without one. 60/11 čl. 2 quotes the new čl. 31 st. 1 as "
    "'\"1) Na području …' in the Ministry's retyped copy, read as the paragraph number '(1)'. 26/10 čl. 4 ('na kraju "
    "stava briše se tačka i dodaju riječi') leaves čl. 39 st. 4 without a closing full stop, as written. 60/11 čl. 3 "
    "('Sve saglasnosti i ugovori o prenosu poslova gospodarenja državnim šumama koji su u suprotnosti sa odredbama ove "
    "uredbe stavljaju se van snage') changes no provision of the Uredba and is not an edit.",
]


def fetch(url: str) -> tuple[bytes, str, str]:
    if url.startswith("https://fmpvs.gov.ba/"):
        context = ssl.create_default_context()
        context.check_hostname = False
        context.verify_mode = ssl.CERT_NONE
        request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(request, timeout=120, context=context) as response:
            return response.read(), response.headers.get("Content-Type", ""), url.rsplit("/", 1)[-1]
    return download(url)


def titles(lines: list[str]) -> tuple[list[str], dict[int, tuple[str, str]]]:
    """Takes the numbered titles out of the law's lines; returns the lines and, for the index of each article
    heading in them, its (part, section)."""
    is_title = [False] * len(lines)
    for k, line in enumerate(lines):
        if heading_of(line):
            j = k - 1
            while j >= 0:
                if TITLE.match(lines[j]) and not re.search(r"[.;:,]$", lines[j]) and len(lines[j]) < 100:
                    is_title[j] = True
                elif lines[j].isupper() and j > 0 and TITLE.match(lines[j - 1]):
                    is_title[j] = True   # "ŠUMSKOGOSPODARSKA PODRUČJA" under "3. ŠUMARSKI PROGRAM, … I"
                else:
                    break
                j -= 1
    out: list[str] = []
    where: dict[int, tuple[str, str]] = {}
    part, levels = "", []
    for k, line in enumerate(lines):
        if is_title[k]:
            if not TITLE.match(line):
                if levels:
                    levels[-1] += " " + line
                else:
                    part += " " + line
            elif CHAPTER.match(line) and not re.match(r"^\d+\.\d", line):
                part, levels = line, []
            else:
                depth = len(re.match(r"^[\d.]+", line).group(0).strip(".").split("."))   # 2.2 → 2, 2.2.1 → 3
                levels = levels[:depth - 2] + [re.sub(r"^([\d.]+)(?=[A-ZČĆŠŽĐ])", r"\1 ", line)]
            continue
        if heading_of(line):
            where[len(out)] = (part, " / ".join(levels))
        out.append(line)
    return out, where


def build_law(offline: bool) -> None:
    slug = "zakon-o-sumama"
    folder = ROOT / "corpus" / "fbih" / slug
    url = REGISTER + "2002/zakoni/13%20boszakon%20o%20sumama.htm"
    raw = read_raw(folder, url, offline)
    lines = fbih_register.text_lines(raw)
    signatures = ["Predsjedavajući", "Doma naroda", "Parlamenta Federacije BiH", "prof. dr. Ivo Komšić, s.r.",
                  "Predstavničkog doma", "Ismet Briga, s.r."]
    lines, notes = prepare(lines, replace=[(line, "") for line in signatures])
    lines, where = titles(lines)
    heads = [lines[i] for i in sorted(where)]
    keep = tuple(line for line in lines if CHAPTER.match(line) and line.isupper())
    lines, joins = fbih_register.unwrap(lines, keep=keep)
    if [line for line in lines if heading_of(line)] != heads:
        raise SystemExit("law: unwrap changed the article headings")
    if joins:
        notes.append(f"Lines the page breaks inside a sentence joined ({len(joins)}×): " + "; ".join(joins) + ".")
    by_heading = {}
    for i in sorted(where):
        by_heading.setdefault(heading_of(heads[len(by_heading)])[1], where[i])
    articles = split_articles(lines, line_paragraphs=True,
                              list_item=re.compile(r"^(\d{1,2}\.\s+\S|Proizvodi iz al\. b\) - j\) ove tačke)"))
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"law: irregular article sequence: {problems}")
    for a in articles:
        a.pop("part", None)
        a.pop("section", None)
        part, section = by_heading[a["article"].removeprefix("čl. ")]
        rebuilt = {"article": a["article"]}
        if part:
            rebuilt["part"] = part
        if section:
            rebuilt["section"] = section
        rebuilt.update({k: v for k, v in a.items() if k != "article"})
        a.clear()
        a.update(rebuilt)
    notes.append("Titles numbered in three levels taken out before the split and set as 'part' (the chapter) and "
                 "'section' (section / subsection) of the articles under them; the chapter titles 3 and 6, printed on "
                 "two lines, joined; '4 GOSPODARENJE ŠUMAMA I ŠUMSKIM ZEMLJIŠTEM' kept without the dot as printed, "
                 "and a space added after the number of '5.1.Zaštitne šume …', '6.3.Stručni …', '7.1.Federalna uprava'.")
    write(folder, slug, "Zakon o šumama", "Službene novine Federacije BiH 20/02, 29/03, 37/04",
          [url, REGISTER + "2002/zakoni%20registar%202002.htm", REGISTER + "2003/zakoni/30bos.htm",
           REGISTER + "2004/zakoni/23bos.htm", COURT + "bs/open_page_nw.php?l=bs&pid=97"], articles, LAW_NOTES + notes,
          "fbih-zakon-o-sumama.json",
          published={"issue": "20/02", "date": "2002-05-29", "source": "the act list of Službene novine Federacije BiH "
                     "20/02 [29.5.2002.] on sluzbenilist.ba (gazette_toc.py, MH-699)"})


def build_decree(offline: bool) -> None:
    slug = "uredba-o-sumama"
    folder = ROOT / "corpus" / "fbih" / slug
    url = FMPVS + "Uredba-o-sumama.pdf"
    raw = read_raw(folder, url, offline)
    encoded = lines_of(raw, "Uredba-o-sumama.pdf", "application/pdf")
    counts = decode_counts("\n".join(encoded))
    lines = [decode(line) for line in encoded]
    notes = ["Latin YU font decoded (yu_font.decode): " + ", ".join(f"'{k}' {v}×" for k, v in counts.items() if v)
             + "; the two 'x' are Latin words of species names ('Taxus baccata', 'Chaix'), restored."]
    lines = [line.replace("Tadžus", "Taxus").replace("(Chaidž)", "(Chaix)")
             for line in lines]
    signature = ["V broj 1041/09", "23. decembra 2009. godine Sarajevo", "Premijer", "Mustafa Mujezinović, s. r."]
    lines, prepared = prepare(lines, replace=[(line, "") for line in signature],
                              join=["Na osnovu člana 19. stav 1. Zakona o Vladi Federacije"])
    notes += prepared + ["The signature (number, date, place, Prime Minister) after čl. 62 is left out."]
    articles = split_articles(lines, preamble_start="Na osnovu člana 19.")
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"decree: irregular article sequence: {problems}")
    write(folder, slug, "Uredba o šumama", "Službene novine Federacije BiH 83/09, 26/10, 33/10, 38/10, 60/11",
          [url, FMPVS + "Uredba-o-izmjenama-i-dopunama-Uredbe.pdf", FMPVS + "Uredba-sum-38-10.pdf",
           FMPVS + "uredba-sum-60-11.pdf", COURT + "hr/open_page_nw.php?l=hr&pid=190"], articles, DECREE_NOTES + notes,
          "fbih-uredba-o-sumama.json", rank="bylaw",
          published={"issue": "83/09", "date": "2009-12-30", "source": "the act list of Službene novine Federacije BiH "
                     "83/09 [30.12.2009.] on sluzbenilist.ba (gazette_toc.py, MH-699)"})


INSTRUCTION_NOTES = [
    "Instruction (Naputak; the gazette's act list names it in Bosnian, 'UPUTSTVO O NAČINU OBRAČUNAVANJA, ROKOVIMA I "
    "POSTUPKU PLAĆANJA NAKNADA ZA ZAŠTITU I UNAPREĐENJE ŠUMA') of the federal minister of agriculture, "
    "water management and forestry, issued under čl. 46 st. 5 of the Uredba o šumama ('83/09, 26/10 i 38/10'), "
    "Službene novine Federacije BiH 44/10, signed 14. 7. 2010 (broj 10-02-533-1/10, ministar Damir Ljubić), in force "
    "on the day after publication (point 54). It sets, charge by charge, the payer, the place where the obligation "
    "arises, the time limit, the base, the amount and the accounts of the Uredba's charges (chapter III, sections A-I), "
    "the payment order and the form ONŠ (IV), control (V) and the arrears unpaid at its entry into force (point 52). "
    "Point 14 pays the charge for the use of state forests '7 % od osnovice' as '1,0 % od osnovice' to the Federation "
    "budget, '1,0 % od osnovice' to the canton and '5,0 % od osnovice' to the municipalities where the revenue was "
    "earned; point 44 the generally beneficial functions charge, 0,07 % of total revenue, 20 % Federation and 80 % "
    "canton, the place of the obligation being the municipality where the revenue was earned (point 41).",
    "Text (MH-705): the Federal Ministry of Agriculture, Water Management and Forestry's PDF (" + FMPVS_RULES +
    "naputak4410.pdf), headed 'Službene novine Federacije BiH, broj 44/10', a retyped copy with a text layer (Segoe UI; "
    "PDF metadata of 25. 9. 2015), not the gazette page. Its text is Croatian ('Temeljem članka', 'proračun', 'točka', "
    "'srpnja'); no Bosnian copy was found (the Ministry's WordPress media search for 'naputak', 'uputstvo', 'naknad', "
    "'4410' and the folder Sumarstvo-pravilnici lists only this file), and the gazette's texts need a subscription. "
    "The form Obrazac ONŠ (point 53: 'Sastavni dio ovog Naputka') is page 5 of the PDF, a JPEG image between points 48 "
    "and 49, with no text layer: a table of the two charges of sections B and H with the columns 'Stopa (%)' (1%, 1%, "
    "5%; 20%, 80%), 'Osnovica (KM)' and the payments per quarter. It is not ingested (a form, no provision of its own).",
    "Layout (MH-705): the act has no articles. Its points 1.-54. are numbered once through the chapters I.-VI. and "
    "the sections A.-I. of chapter III, and the act cites them by number ('Naknade iz članka 4. ovog Naputka', point "
    "52; 'sukladno točki 13. ove Uredbe', point 15), so each point is an entry 'čl. N' with its number taken out of "
    "the text, as an article heading is; 'part' is the chapter title, 'section' the section title (the titles of "
    "D and G, printed on two lines, joined). Items 'a)' are lines of their point; a line with no number after the "
    "items or the first sentence (points 14 and 24) is a second paragraph. The masthead line, the title and the "
    "signature are left out; the enacting sentence is 'preambula'.",
    "Quirks kept as printed: point 1 and point 48 end without a full stop; point 4 tač. c names the 'šumsko privrednog "
    "područja' and point 4 tač. i cites 'članka 46. stavak 2. točka h).' without naming the Uredba; point 9 cites "
    "'članku 30. stavak 4.' (of the Uredba, unnamed); point 15 pays the charge 'sukladno točki 13. ove Uredbe', where "
    "point 13 of this Naputak is the base and point 14 the payment (the Uredba has no points); point 50 writes "
    "'Poreske uprave' beside 'Porezna uprava' (51); point 46 cites the Pravilnik o načinu uplate javnih prihoda "
    "proračuna i vanproračunskih fondova '41/09, 46/09, 56/09, 63/09, 77/09, 2/10, 10/10 i 25/10', a rulebook not in "
    "corpus/.",
    "Gazette and amendments (MH-705): the act lists of Službene novine Federacije BiH 2010-2026 (gazette_toc.py --gazette "
    "fbih --match 'NAKNADA ZA ZASTITU' --match NAPUTAK --match 'UPUTSTV.*SUM' --match 'NACINU OBRACUNAVANJA, ROKOVIMA') "
    "show 44/10 (28. 7. 2010) and no act amending or repealing it (issues 2012/072, 2018/090, 2019/059, 061 and 2022/004, "
    "005 list no act and stay unchecked). The instruction was issued under the Uredba o šumama, which applied until six "
    "months after the Constitutional Court's judgment U-28/10 (34/11 of 6. 6. 2011; corpus/fbih/uredba-o-sumama "
    "meta.json notes); no act ending the instruction itself was found, so no 'validity' end is recorded.",
]

PUBLISHED_44_10 = {"issue": "44/10", "date": "2010-07-28", "source": "the act list of Službene novine Federacije BiH "
                   "44/10 [28.7.2010.] on sluzbenilist.ba (gazette_toc.py, MH-705)"}

POINT = re.compile(r"^(\d{1,2})\.\s+(\S.*)$")
ITEM = re.compile(r"^[a-z]\)\s")
CHAPTERS = ["I", "II", "III", "IV", "V", "VI"]


def next_chapter(chapter: str) -> str | None:
    if not chapter:
        return CHAPTERS[0]
    k = CHAPTERS.index(chapter.split(".")[0]) + 1
    return CHAPTERS[k] if k < len(CHAPTERS) else None


def build_instruction(offline: bool) -> None:
    slug = "naputak-o-nacinu-obracunavanja-rokovima-i-postupku-placanja-naknada-za-zastitu-i-unaprjedjenje-suma"
    folder = ROOT / "corpus" / "fbih" / slug
    url = FMPVS_RULES + "naputak4410.pdf"
    raw = read_raw(folder, url, offline)
    lines = lines_of(raw, "naputak4410.pdf", "application/pdf")
    head = ["Službene novine Federacije BiH, broj 44/10", "NAPUTAK",
            "O NAČINU OBRAČUNAVANJA, ROKOVIMA I POSTUPKU PLAĆANJA NAKNADA ZA ZAŠTITU I", "UNAPRJEĐENJE ŠUMA"]
    tail = ["Broj 10-02-533-1/10 14. srpnja 2010. godine", "Sarajevo Ministar Mr. sci. Damir Ljubić, v. r."]
    if lines[0] != head[0] or lines[2:5] != head[1:] or lines[-2:] != tail:
        raise SystemExit("instruction: masthead, title or signature not as expected")
    preamble = lines[1]
    if not preamble.startswith("Temeljem članka 46. stavak 5. Uredbe o šumama"):
        raise SystemExit("instruction: enacting sentence not found")
    articles: list[dict] = [{"article": "preambula", "paragraphs": [preamble]}]
    chapter, section, sections = "", "", []
    for line in lines[5:-2]:
        m = POINT.match(line)
        roman = re.match(r"^([IVX]+)\.\s+([A-ZČĆŠŽĐ].*)$", line)
        letter = re.match(r"^([A-I])\.\s+([A-ZČĆŠŽĐ].*)$", line)
        expected_letter = "ABCDEFGHI"[len(sections)] if chapter.startswith("III.") and len(sections) < 9 else None
        if letter and letter.group(1) == expected_letter and line.isupper():
            section = line
            sections.append(line)
        elif roman and line.isupper() and roman.group(1) == next_chapter(chapter):
            chapter, section = line, ""
        elif m:
            entry = {"article": f"čl. {m.group(1)}", "part": chapter}
            if section:
                entry["section"] = section
            entry["paragraphs"] = [m.group(2)]
            articles.append(entry)
        elif line.isupper() and section and articles[-1].get("section") != section:
            section = section + " " + line   # "(KRČENJE ŠUME)", "ZEMLJIŠTU": the title's second line
            sections[-1] = section
        elif ITEM.match(line):
            articles[-1]["paragraphs"][-1] += "\n" + line
        else:
            articles[-1]["paragraphs"].append(line)
    numbers = [a["article"] for a in articles[1:]]
    if numbers != [f"čl. {n}" for n in range(1, 55)]:
        raise SystemExit(f"instruction: points not numbered 1-54: {numbers}")
    if [c.split(".")[0] for c in dict.fromkeys(a["part"] for a in articles[1:])] != CHAPTERS:
        raise SystemExit("instruction: chapters not I-VI")
    if len(sections) != 9:
        raise SystemExit(f"instruction: sections of chapter III not A-I: {sections}")
    write(folder, slug, "Naputak o načinu obračunavanja, rokovima i postupku plaćanja naknada za zaštitu i "
          "unaprjeđenje šuma", "Službene novine Federacije BiH 44/10",
          [url], articles, INSTRUCTION_NOTES, None, rank="bylaw",
          published=PUBLISHED_44_10)


def read_raw(folder: Path, url: str, offline: bool) -> bytes:
    if offline:
        raws = sorted((folder / "raw").glob("*"))
        if len(raws) != 1:
            raise SystemExit(f"expected one file in {folder / 'raw'}, found {len(raws)}")
        return raws[0].read_bytes()
    raw, content_type, name = fetch(url)
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    for old in (folder / "raw").glob("*"):
        old.unlink()
    (folder / "raw" / raw_name(name, content_type, raw)).write_bytes(raw)
    return raw


def write(folder: Path, slug: str, title: str, gazette: str, urls: list[str], articles: list[dict],
          notes: list[str], edits: str | None, rank: str = "law", published: dict | None = None) -> None:
    if edits:
        edits_path = HERE / "amendments" / edits
        log = amend.apply(articles, json.loads(edits_path.read_text(encoding="utf8")))
        notes = notes + [f"Amendments applied (edits in scripts/corpus/amendments/{edits}): " + "; ".join(log) + "."]
    meta = {
        "title": title,
        "jurisdiction": "fbih",
        "rank": rank,
        "gazette": gazette,
        "source_urls": urls,
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": notes,
    }
    if published:
        meta["published"] = published
    if (folder / "meta.json").exists():   # keep what later stages added
        old = json.loads((folder / "meta.json").read_text(encoding="utf8"))
        for k in ("norms_partial", "published", "validity", "consolidation", "repealed"):
            if old.get(k):
                meta[k] = old[k]
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the originals from the acts' raw/ folders")
    parser.add_argument("--only", choices=["law", "decree", "instruction"])
    args = parser.parse_args()
    if args.only in (None, "law"):
        build_law(args.offline)
    if args.only in (None, "decree"):
        build_decree(args.offline)
    if args.only in (None, "instruction"):
        build_instruction(args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
