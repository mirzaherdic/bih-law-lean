#!/usr/bin/env python3
"""Builds the RS education laws (roadmap phase 4, education sweep, stage 1): the National Assembly's adopted text of
each law, checked word by word against its gazette page, with its amending laws applied by amend.py.

  python3 scripts/corpus/rs_education.py [--offline] [--only SLUG] [--compare]

No official consolidated text of these laws exists (the gazette's own e-RP database is paid), so for each act this
recipe:
  1. splits the Assembly's adopted text (DOCX in a ZIP, narodnaskupstinars.net) with fetch_act.py
     (--word-numbering: the paragraph and item numbers are Word list numbering; --title-above: article titles stand
     above "Član N.");
  2. compares it word by word with the gazette page of the original act (Cyrillic, transliterated; whitespace,
     hyphens, case and punctuation ignored) and applies CORRECTIONS where the gazette's wording differs; any other
     difference stops the run;
  3. checks every text an amending law inserts against both the Assembly's adopted text of the amending law and its
     gazette page, then applies the edits in scripts/corpus/amendments/rs-<slug>.json with amend.py;
  4. writes corpus/rs/<slug>/{meta.json,articles.jsonl} ("consolidated": false).

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the gazette page, including the extraction artefacts the check ignores.

MH-240: Zakon o visokom obrazovanju (67/20, 107/24). MH-241 and MH-242 (primary and secondary education) can add
entries to ACTS.
"""
import argparse
import difflib
import json
import re
import subprocess
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles, lines_of  # noqa: E402
from rs_zoup import latin  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"

ACTS = [
    {
        "slug": "zakon-o-visokom-obrazovanju",
        "title": "Zakon o visokom obrazovanju",
        "gazette": "Službeni glasnik Republike Srpske 67/20, 107/24",
        "base": {"act": "67/20", "url": ASSEMBLY + "Zakon%20o%20visokom%20obrazovanju%20...lat__la.zip",
                 "file": "Zakon_o_visokom_obrazovanju_lat_la.zip"},
        # The gazette pages: the act's text runs from `start` to `end`; `drop` removes the issue's masthead, which
        # the PDF draws inside čl. 4.
        "gazette_pages": {
            "67/20": {"url": "https://www.pravni.ues.rs.ba/Download/1._Zakon_o_vis_obrazovanju_67_20.pdf",
                      "file": "1_Zakon_o_vis_obrazovanju_67_20.pdf",
                      "start": "ЗАКОН\nО ВИСОКОМ ОБРАЗОВАЊУ", "end": "Број: 02/1-021-600/20",
                      "drop": [("СЛУЖБЕНИ ГЛАСНИК\n", "\nЖиро рачуни:")]},
            "107/24": {"url": "https://unibl.org/uploads/files/strane/zakoni_i_interni_propisi/Sl.glasnik.107.24.pdf",
                       "file": "Sl.glasnik.107.24.pdf",
                       "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О ВИСОКОМ", "end": "Број: 02/1-021-1409/24"},
        },
        "amendments": [
            {"act": "107/24", "url": ASSEMBLY + "lat_zakon_o_izmj_i_dop_zak_o_visokom_obrazovanju_hp_la.zip",
             "file": "lat_zakon_o_izmj_i_dop_zak_o_visokom_obrazovanju_hp_la.zip", "end": "Broj: 02/1-021-1409/24"},
        ],
        # Where the Assembly's adopted text of 67/20 words a provision differently from the gazette page, the gazette
        # is followed (amend.py edits, applied before the amendments).
        "corrections": [
            {"op": "replace", "article": "čl. 6", "paragraph": 2, "old": "1) slobody istraživanja",
             "new": "1) slobodu istraživanja"},
            {"op": "replace", "article": "*", "word": True, "old": "ESTS", "new": "ECTS", "count": 29},
            {"op": "replace", "article": "čl. 15", "paragraph": 5, "old": "Vodičem za korištenje",
             "new": "Vodičem za korišćenje"},
            {"op": "replace", "article": "čl. 70", "paragraph": 2, "old": "Vodičem za korištenje",
             "new": "Vodičem za korišćenje"},
            {"op": "replace", "article": "čl. 32", "paragraph": 2, "old": "(2) U cilju komercijalizacije",
             "new": "(2) S ciljem komercijalizacije"},
            {"op": "replace", "article": "čl. 130", "paragraph": 1, "old": "donesenih u cilju izvršenja",
             "new": "donesenih s ciljem izvršenja"},
            {"op": "replace", "article": "čl. 34", "paragraph": 6, "old": "iskorištavanja djeteta",
             "new": "iskorišćavanja djeteta"},
            {"op": "replace", "article": "čl. 66", "paragraph": 1, "old": "iskorištavanja djeteta",
             "new": "iskorišćavanja djeteta"},
            {"op": "replace", "article": "čl. 86", "old": "od čl. 81. do čl. 85.", "new": "od člana 81. do člana 85."},
            {"op": "replace", "article": "čl. 130", "paragraph": 2, "old": "propisima ovlašten,",
             "new": "propisima ovlašćen,"},
        ],
        "notes": [
            "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid), so "
            "the text is the original act (Službeni glasnik Republike Srpske 67/20, 10 July 2020, in force on the eighth "
            "day after publication) with the Zakon o izmjenama i dopunama Zakona o visokom obrazovanju (107/24, 12 "
            "December 2024, in force on the eighth day after publication, 30 articles) applied by hand (MH-240), as "
            "recorded edit by edit in scripts/corpus/amendments/rs-zakon-o-visokom-obrazovanju.json and rebuilt by "
            "scripts/corpus/rs_education.py.",
            "No other amendment: the National Assembly's list of adopted laws (full-text filter 'visokom obrazovanju', "
            "checked 2026-12-13) shows 107/24 as the only amending law after 67/20 (the earlier entries amend the "
            "previous Zakon o visokom obrazovanju, 73/10 … 40/20, which 67/20 čl. 151 repealed); 107/24 čl. 1 cites the "
            "act as 'broj 67/20' alone, and a commercial consolidation (paragraf.ba, used only to look for amendments) "
            "lists '67/2020 i 107/2024'. No decision of the Constitutional Court of Republika Srpska or of BiH on this act "
            "was found (the RS court's search form did not answer automated requests; the BiH court's decision U-21/23, "
            "Službeni glasnik BiH 9/24, concerns the RS Zakon o obezbjeđenju kvaliteta u visokom obrazovanju, not this act).",
            "Sources. The text is the Assembly's adopted Latin text of each law (narodnaskupstinars.net, law pages "
            "'Zakon o visokom obrazovanju', gazette 67/20, and 'Zakon o izmjenama i dopunama Zakona o visokom "
            "obrazovanju', gazette 107/24). Its paragraph numbers '(1)', item numbers '1)' and sub-item numbers '1.' are "
            "Word list numbering in the DOCX, written into the text by fetch_act.py --word-numbering; they run without a "
            "gap in every article and match the provisions 107/24 cites (e.g. čl. 81 st. 1 t. 1 podt. 2). Both laws were "
            "checked word by word against their gazette pages (Cyrillic edition, text layer): 67/20 as posted by the "
            "Faculty of Law of the University of East Sarajevo (pravni.ues.rs.ba), 107/24 as posted by the University of "
            "Banja Luka (unibl.org); both are copies of the gazette issue's pages, the gazette's own site needs a login.",
            "Checked against the 67/20 gazette page: after transliteration, ignoring whitespace, hyphens, case and "
            "punctuation, the texts differ only in the words corrected here to the gazette's wording: 'slobody' → "
            "'slobodu' (čl. 6 st. 2 t. 1), 'korištenje' → 'korišćenje' (čl. 15 st. 5, 70 st. 2), 'U cilju' / 'u cilju' → "
            "'S ciljem' / 's ciljem' (čl. 32 st. 2, 130 st. 1), 'iskorištavanja' → 'iskorišćavanja' (čl. 34 st. 6, 66 "
            "st. 1), 'od čl. 81. do čl. 85.' → 'od člana 81. do člana 85.' (čl. 86), 'ovlašten' → 'ovlašćen' (čl. 130 st. "
            "2 t. 13) and 'ESTS' → 'ECTS' (29 times, čl. 15, 16, 22–25, 75, 81, 83–85). The gazette prints the abbreviation "
            "'ECTS' (defined in čl. 15 st. 1) in Latin letters in 14 places and in the other 29 with Cyrillic letters that "
            "look the same ('ЕСТS', 'EСТS', 'ЕCТS', 'ECТS': Cyrillic Е, С, Т mixed with Latin letters); the Assembly's "
            "Latin text transliterated those to 'ESTS'; read as 'ECTS'. Punctuation "
            "was not compared. Hyphenated compounds ('naučno-nastavna', 'umjetničko-nastavna') keep the Assembly's "
            "hyphen: the gazette breaks these words at its line ends, where a hyphen cannot be told from a line-end "
            "hyphen. 'python3 scripts/corpus/rs_education.py --compare' prints every word difference.",
            "Checked against the 107/24 gazette page: every paragraph, item and word that 107/24 inserts appears in both "
            "the Assembly's adopted text and the gazette page (in čl. 18, the new čl. 75, the gazette prints 'ECTS' twice "
            "with Cyrillic look-alike letters, read as 'ECTS'). The adopted text and the gazette page differ only in 'dodaje se zapeta' / "
            "'додају се запета' in the amending sentence of čl. 25.",
            "How 107/24 was read: čl. 7, 20 and 23 put the number '(1)' before the single paragraph of čl. 41, 81 and 100 "
            "and then add paragraphs. Where 107/24 renumbers paragraphs ('Dosadašnji st. 3, 4, 5. i 6. postaju st. 4, 5, "
            "6. i 7.'; čl. 40, 62, 64, 69, 74 and 103 of the act) the numbers '(N)' are changed. čl. 18 replaces the "
            "whole of čl. 75; its title 'Uslovi za upis naredne godine studija' stays. čl. 20 changes 'naučnim časopisima "
            "i zbornicima' in podtačka 2 of t. 1), 2) and 3) of čl. 81 st. 1 and deletes 'u nastavi' in podtačka 1 of "
            "t. 2) and 3); each edit finds its podtačka by the words around the change. čl. 11 (čl. 61 st. 2) and čl. 25 "
            "(čl. 104 st. 4) make two additions each; they are recorded as two edits.",
            "Cross-references to renumbered paragraphs are changed only where 107/24 says so (čl. 62 st. 6, 103 st. 6, 123 "
            "st. 1, 5 and 6). Two are left pointing at a paragraph that now says something else, kept as published: čl. 131 "
            "st. 1 t. 8) fines a failure to submit the estimate of funds 'u skladu sa članom 69. stav 5.', but that "
            "estimate is now čl. 69 st. 4 (st. 5 is the report on enrolled students), and čl. 135 cites 'standarda za "
            "akreditaciju … iz člana 40. stav 3.', but 107/24 deleted that paragraph and čl. 40 st. 3 is now 'Javne "
            "isprave mogu izdavati samo akreditovane visokoškolske ustanove.'",
            "Language as published: ijekavian throughout. Kept as published: the article titles stand above 'Član N.' "
            "and are recorded as 'heading'; seven are printed over two lines and are joined by a space (čl. 33, 41, 81, 82, "
            "83, 85, 125). Articles whose paragraphs the source does not number (čl. 1, 3, 4, 12, 22, 23, 43, 44, 82, 83, 85, 86, "
            "88, 89, 93, 117, 133, 135–137, 141–143, 146–148, 151, 152) have one paragraph each.",
        ],
    },
]


def folder(act: dict) -> Path:
    return ROOT / "corpus" / "rs" / act["slug"]


def fetch(act: dict, source: dict, offline: bool) -> bytes:
    path = folder(act) / "raw" / source["file"]
    if offline:
        return path.read_bytes()
    request = urllib.request.Request(source["url"], headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180) as response:
        raw = response.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def gazette_text(act: dict, key: str, offline: bool) -> str:
    """The act's text on its gazette page, Cyrillic, without the issue's masthead."""
    from pdf_text import pdf_lines  # noqa: PLC0415
    page = act["gazette_pages"][key]
    text = "\n".join(pdf_lines(fetch(act, page, offline)))
    text = text[text.index(page["start"]):text.index(page["end"])]
    for start, end in page.get("drop", []):
        i = text.index(start)
        j = text.index("\n", text.index(end, i) + len(end))
        text = text[:i] + text[j:]
    return text


def as_latin(text: str) -> str:
    """Latin script; 'ECTS' typed with Cyrillic look-alike letters (the gazette mixes 'Е', 'С', 'Т' with Latin
    letters: 'ЕСТS', 'EСТS', …) is read as 'ECTS'."""
    return latin(re.sub(r"(?<!\w)[ЕE][СC][ТT][СSЅ](?!\w)", "ECTS", text))


def words(text: str) -> list[str]:
    return re.findall(r"\w+", as_latin(text).casefold())


def squeeze(text: str) -> str:
    """Latin, lower case, without whitespace, hyphens, dashes, quotation marks and the PDF's 'fi' ligature."""
    return re.sub(r"[\s\-–—­„“”\"']", "", as_latin(text).replace("ﬁ", "fi")).casefold()


def act_words(articles: list[dict], title: str) -> tuple[list[str], list[str]]:
    """The act's words in reading order (title, division titles, article titles, headings, text) and, for each
    word, the article it belongs to."""
    out, where, parts = words(title), [""] * len(words(title)), set()
    for a in articles:
        text = ""
        if a.get("part") and a["part"] not in parts:
            parts.add(a["part"])
            text = a["part"] + " "
        number = a["article"].removeprefix("čl. ")
        text += f"{a.get('heading', '')} Član {number}. " + " ".join(a["paragraphs"])
        w = words(text)
        out += w
        where += [a["article"]] * len(w)
    return out, where


def differences(articles: list[dict], title: str, gazette: str, everything: bool = False) -> list[str]:
    """Word differences between the articles and the gazette page; unless everything, those that vanish without
    whitespace and hyphens (words the PDF splits or joins at line ends) are left out."""
    ours, where = act_words(articles, title)
    theirs = words(gazette)
    out = []
    for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, ours, theirs, autojunk=False).get_opcodes():
        if op == "equal":
            continue
        a, b = " ".join(ours[i1:i2]), " ".join(theirs[j1:j2])
        if not everything and squeeze(a) == squeeze(b):
            continue
        out.append(f"{where[min(i1, len(where) - 1)]}: {a or '∅'} | gazette: {b or '∅'}")
    return out


def added_text(edit: dict) -> list[str]:
    """The words an edit puts into the act, to be found in the amending law."""
    if edit["op"] in ("insert_paragraph", "replace_paragraph"):
        return [edit["text"]]
    if edit["op"] == "insert_article":
        new = edit["article"]
        return [t for t in [new.get("heading", "")] if t] + new["paragraphs"]
    if edit["op"] == "replace":
        old, new = edit["old"], edit["new"]
        i = 0
        while i < min(len(old), len(new)) and old[i] == new[i]:
            i += 1
        j = 0
        while j < min(len(old), len(new)) - i and old[-1 - j] == new[-1 - j]:
            j += 1
        # a punctuation mark the amending law states in words ("dodaje se zapeta i riječi: …") is not looked up
        return [new[i:len(new) - j].strip(" .,;")]
    return []


def check_insertions(edits: list[dict], sources: dict[str, list[str]]) -> list[str]:
    """Every inserted paragraph and every word added by a replacement must appear in each text of its amending law
    (sources: act -> [adopted text, gazette text]). Paragraph numbers '(N) ' and additions shorter than four
    letters (a renumbering, a deleted word) are not looked up."""
    problems = []
    squeezed = {act: [squeeze(t) for t in texts] for act, texts in sources.items()}
    for edit in edits:
        act = edit["by"].split()[0]
        for text in added_text(edit):
            bare = re.sub(r"^\(\d+\)\s*", "", text)
            if len(re.sub(r"\W", "", bare)) < 4:
                continue
            for name, source in zip(("adopted text", "gazette page"), squeezed[act]):
                if squeeze(bare) not in source:
                    problems.append(f"{edit['by']}: not in the {name} of {act}: {text[:70]!r}")
    return problems


def build(act: dict, offline: bool, compare: bool) -> None:
    base = folder(act)
    fetch(act, act["base"], offline)
    cmd = [sys.executable, str(HERE / "fetch_act.py"), act["base"]["url"], "--jurisdiction", "rs", "--slug",
           act["slug"], "--title", act["title"], "--gazette", act["gazette"], "--force", "--file",
           str(base / "raw" / act["base"]["file"]), "--word-numbering", "--title-above"]
    for note in act["notes"]:
        cmd += ["--note", note]
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL)
    articles = [json.loads(line) for line in (base / "articles.jsonl").read_text(encoding="utf8").splitlines()]

    gazette = gazette_text(act, act["base"]["act"], offline)
    if compare:
        print("\n".join(differences(articles, act["title"], gazette, everything=True)))
    corrections = [dict(e, by=f"{act['base']['act']} gazette") for e in act["corrections"]]
    amend.apply(articles, corrections)
    left = differences(articles, act["title"], gazette)
    if left:
        raise SystemExit(f"{act['slug']}: the adopted text differs from the gazette page:\n  " + "\n  ".join(left))

    edits = json.loads((HERE / "amendments" / f"rs-{act['slug']}.json").read_text(encoding="utf8"))
    sources = {}
    for amendment in act["amendments"]:
        adopted = "\n".join(lines_of(fetch(act, amendment, offline), amendment["file"], "", word_numbering=True))
        adopted = adopted[:adopted.index(amendment["end"])]
        sources[amendment["act"]] = [adopted, gazette_text(act, amendment["act"], offline)]
    problems = check_insertions(edits, sources)
    if problems:
        raise SystemExit(f"{act['slug']}: inserted text not found:\n  " + "\n  ".join(problems))
    try:
        log = amend.apply(articles, edits)
    except amend.EditError as e:
        raise SystemExit(f"{act['slug']}: {e}")
    sequence = check_sequence(articles)
    if sequence:
        raise SystemExit(f"{act['slug']}: irregular article sequence after the amendments: {sequence}")

    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["source_urls"] = ([act["base"]["url"]] + [a["url"] for a in act["amendments"]]
                           + [p["url"] for p in act["gazette_pages"].values()])
    meta["articles"] = count_articles(articles)
    meta["notes"] = meta.get("notes", []) + [
        f"{len(corrections)} corrections to the gazette's wording and {len(log)} edits of the amending laws applied by "
        "scripts/corpus/rs_education.py (amend.py); every inserted text was found in the amending law's adopted text "
        "and gazette page."]
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(base / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles after {len(corrections)} corrections and "
          f"{len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="build one act")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the gazette page")
    args = parser.parse_args()
    for act in ACTS:
        if not args.only or act["slug"] == args.only:
            build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
