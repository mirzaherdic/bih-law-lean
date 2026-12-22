#!/usr/bin/env python3
"""Ingests the FBiH Uredba o sadržaju i nosiocima jedinstvenog informacionog sistema … (MH-848).

  python3 scripts/corpus/fbih_information_system.py [--offline] [--compare]

Decree of the Government of the Federation, Službene novine Federacije BiH 33/07, with 84/10: the unified information
system (GIS) of spatial planning, which the cantonal spatial planning laws tell their bodies to follow. Source: the
Federal Ministry of Spatial Planning (fmpu.gov.ba, Legislativa › Uredbe), PDFs of the gazette pages of both acts. 33/07
prints the Serbian (Cyrillic, Times-C), the Bosnian and the Croatian text (Latin YU font, CC-TimesRoman, latin-yu);
84/10 the Bosnian, the Croatian and the Serbian. The Bosnian text is taken, decoded by yu_font.decode; LITERALS restores
the file formats the page prints in the letters x and w, which the YU fonts otherwise use for dž and nj. 84/10 is applied
by amend.py from scripts/corpus/amendments/fbih-<slug>.json, whose replaced articles are checked against the 84/10 PDF.

The annexes of 33/07 are page images. Prilog 1 (the holders of the thematic areas) is transcribed by hand in
scripts/corpus/transcribed/; Prilog 2 (the blank record forms, 48 gazette pages) is left out. --compare prints the
differences between the rebuild and the Ministry's unofficial consolidated text (a Word file), word by word; that text is
not the source. --offline reads the files in raw/. Python 3 standard library only (and the vendored pypdf).
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import doc_text  # noqa: E402
import pdf_text  # noqa: E402
from fetch_act import ROOT, USER_AGENT, check_sequence, count_articles  # noqa: E402
from yu_font import decode  # noqa: E402

TITLE = ("Uredba o sadržaju i nosiocima jedinstvenog informacionog sistema, metodologiji prikupljanja i obradi podataka, "
         "te jedinstvenim obrascima na kojima se vode evidencije")
SLUG = ("uredba-o-sadrzaju-i-nosiocima-jedinstvenog-informacionog-sistema-metodologiji-prikupljanja-i-obradi-podataka-"
        "te-jedinstvenim-obrascima-na-kojima-se-vode-evidencije")
UPLOADS = "https://fmpu.gov.ba/wp-content/uploads/"
# The server's file name has 'ž' as z and a combining caron.
BASE = UPLOADS + urllib.parse.quote(
    "2020/07/Uredba-o-sadrz\u030caju-i-nosiocima-jedinstvenog-informacionog-sistema-metodologiji-prikupljanja-i-obradi-"
    "podataka-te-jedinstvenim-obrascima-na-kojima-se-vode-evidencije-SNFBiH-br-33-07.pdf")
AMENDMENT = UPLOADS + "2023/11/Uredba-jedinstveni-informacioni-sistem-84-10.pdf"
CONSOLIDATION = UPLOADS + "precisceni/Uredba-informacioni-sistem-PT.doc"
EDITS = f"fbih-{SLUG}.json"
ANNEX = "fbih-uredba-o-sadrzaju-i-nosiocima-jedinstvenog-informacionog-sistema-33-07-prilog-1.txt"
FOLDER = ROOT / "corpus" / "fbih" / SLUG

PREAMBLE = "Na osnovu člana 31. stav 3. Zakona o prostornom planiranju i korištenju zemljišta"
END = "Ova Uredba stu pa na snagu osmog dana od dana objavljivanja"
# (as decoded, as printed): x and w that are Latin letters, and one word the text layer breaks.
LITERALS = [("*.ddžf", "*.dxf"), ("*.tfnj", "*.tfw"), ("DNJD", "DWD"), ("stu pa", "stupa")]
RUNNING = re.compile(r"^(Ponedjeljak, 21\.5\.2007\. SLUŽBENE NOVINE.*|Broj 33 – Strana \d+ SLUŽBENE NOVINE.*)$")
PARTS = ["I. OPĆE ODREDBE", "II. SADRŽAJ INFORMACIONOG SISTEMA (GIS-a)", "III. NOSIOCI INFORMACIONOG SISTEMA",
         "IV. METODOLOGIJA PRIKUPLJANJA PODATAKA", "V. OBRADA PODATAKA",
         "VI. JEDINSTVENI OBRASCI NA KOJIMA SE VODI EVIDENCIJA", "VII. PRIJELAZNE I ZAVRŠNE ODREDBE"]
ITEM = re.compile(r"^\d+\) ")


def raw_file(name: str, url: str, offline: bool) -> bytes:
    path = FOLDER / "raw" / name
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(request, timeout=90) as response:
            path.write_bytes(response.read())
    return path.read_bytes()


def base_lines(raw: bytes) -> list[str]:
    """The Bosnian text of 33/07, one paragraph, list item or title per line."""
    lines = [decode(line) for line in pdf_text.pdf_lines(raw)]
    starts = [i for i, line in enumerate(lines) if line.startswith(PREAMBLE)]
    if len(starts) != 2 or "I. OPŠTE ODREDBE" not in lines[starts[0]:starts[1]]:
        raise SystemExit("the Serbian and the Bosnian text are not where expected")
    start = starts[1]   # the first is the Serbian text
    end = next(i for i in range(start, len(lines)) if lines[i].startswith(END))
    text = "\n".join(line for line in lines[start:end + 1] if not RUNNING.match(line))
    for old, new in LITERALS:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r}: expected once, found {text.count(old)}")
        text = text.replace(old, new)
    text = text.replace("prostornog planiranja i uređenja se realizuju\nkroz", "prostornog planiranja i uređenja se realizuju kroz")
    text = text.replace("KOJIMA SE VODI\nEVIDENCIJA", "KOJIMA SE VODI EVIDENCIJA")
    for title in PARTS:   # a title run together with the article heading after it
        text = text.replace(f"{title} Član", f"{title}\nČlan")
    return [re.sub(r"\s+", " ", line).strip() for line in text.split("\n") if line.strip()]


def split(lines: list[str]) -> list[dict]:
    first = lines.index(PARTS[0])
    if " ".join(lines[1:first]) != TITLE.upper().replace("UREDBA", "UREDBU", 1):
        raise SystemExit(f"title of the decree not as expected: {lines[1:first]}")
    articles: list[dict] = [{"article": "preambula", "paragraphs": [lines[0]]}]
    part, seen = "", []
    for line in lines[first:]:
        if line in PARTS:
            part = line
            seen.append(line)
        elif m := re.fullmatch(r"Član (\d+)\.", line):
            articles.append({"article": f"čl. {m[1]}", "part": part, "paragraphs": []})
        elif ITEM.match(line) and articles[-1]["paragraphs"]:
            articles[-1]["paragraphs"][-1] += "\n" + line
        elif not re.match(r"[A-ZČĆŽŠĐ]", line):
            raise SystemExit(f"a broken paragraph: {line[:80]!r}")
        else:
            articles[-1]["paragraphs"].append(line)
    if seen != PARTS:
        raise SystemExit(f"chapters not as expected: {seen}")
    return articles


def annex() -> dict:
    lines: list[str] = []
    for line in (HERE / "transcribed" / ANNEX).read_text(encoding="utf8").splitlines():
        if not line or line.startswith(("#", "=== str. ")):
            continue
        if line.startswith("+CONT+ "):
            lines[-1] += " " + line[len("+CONT+ "):]
        else:
            lines.append(line)
    if any(line.count(" | ") != 3 for line in lines) or [x.split(".")[0] for x in lines[1:]] != [
            str(n) for n in range(1, 16)]:
        raise SystemExit("Prilog 1: rows not as expected")
    return {"article": "Prilog 1", "heading": "PRILOG BR. 1", "paragraphs": lines}


def check_edits(edits: list[dict], raw: bytes) -> None:
    """The articles 84/10 replaces as a whole must read as in its Bosnian text."""
    lines = [decode(line) for line in pdf_text.pdf_lines(raw)]
    lines = lines[:next(i for i, line in enumerate(lines) if line.startswith("Na osnovi članka 31."))]
    text = " ".join(line for line in lines if not re.match(r"Godina XVII|S A R A J|ISSN|Broj 84 –", line))
    for edit in edits:
        for new in edit.get("paragraphs", []):
            if new.rstrip(".") not in text:
                raise SystemExit(f"{edit['by']}: not in the text of 84/10: {new[:90]!r}")


NOTES: list[str] = [
    "Decree of the Government of the Federation of BiH (Vlada Federacije), Službene novine Federacije BiH 33/07, signed "
    "12. 4. 2007 (V broj 126/07) under čl. 31 st. 3 of the Zakon o prostornom planiranju i korištenju zemljišta na nivou "
    "Federacije 2/06, in force on the eighth day after publication (čl. 22). It sets the content and the holders of the "
    "unified information system (GIS) of spatial planning at every level in the Federation, how data are collected and "
    "processed, and the record forms (čl. 1). Cantonal laws tell their bodies to follow it (ZDK 17/23 čl. 52 st. (3), BPK "
    "čl. 50 st. (3), SBK čl. 95 st. (3)).",
    "Text (MH-848): the Federal Ministry of Spatial Planning's PDFs of the gazette pages of 33/07 and 84/10 (fmpu.gov.ba, "
    "Legislativa › Uredbe). 33/07 prints the Serbian text (Cyrillic), then the Bosnian and the Croatian; the Bosnian is "
    "taken. The Serbian text, compared with it word by word, differs only in language forms ('opština', 'opšteg', 'nivoa' / "
    "'razine'), numbers and misprints ('DBD'); the Croatian one was not compared. Latin YU font decoded (yu_font.decode); "
    "the letters x and w of 'dxf', 'tfw' and 'DWD', which that decoding reads as dž and nj, are put back. The signatures "
    "are left out.",
    "Annexes: 33/07 prints both as page images with no text layer. 'PRILOG BR. 1' (gazette pp. 3199–3201, the thematic areas "
    "and their holders, čl. 8 st. 3) is ingested as 'Prilog 1', transcribed by hand; the row of column numbers under its "
    "header is left out and a full stop is put after each row number. 'PRILOG BR. 2' (pp. 3202–3244, its table of "
    "contents and the blank record forms, čl. 11 st. 2 and čl. 18) is NOT ingested. 84/10 changed neither annex.",
    "Layout: the decree numbers no paragraph and cites its paragraphs by position ('stava 2. ovog člana', čl. 19 st. 3), as "
    "here; list items are printed '1)'.",
    "Not an official consolidated text: 33/07 with 84/10 applied by amend.py. The result was compared word by word with the "
    "Ministry's unofficial consolidated text (--compare). Beyond punctuation, spelling and automatic list numbers, the two "
    "differ in these places, where the gazette is followed: the preamble (the consolidation prints that of 84/10); čl. 3 "
    "tač. 1 and the holders in čl. 11 st. 1 'jedinstvenog informacionog sistema' (84/10 čl. 2; the consolidation leaves the "
    "word out); čl. 6 tač. 1 and 2 'institucijama i ustanovama i drugim …', 'ministarstvima i ustanovama i drugim …' (84/10 "
    "čl. 4 puts its words after the old ones; the consolidation turns the first 'i' into a comma); čl. 20 'Federacije "
    "Bosne i Hercegovine' (the consolidation 'Federacije BiH'). Prilog 1 agrees with it word for word.",
    "Readings of 84/10: čl. 1 deletes the words 'uz uspostavljanje … u praksi' of čl. 2 st. 2 tač. 4; the comma before them "
    "goes too. čl. 2 puts 'jedinstvenog' before 'informacionog' 'u različitim padežima' in čl. 3, the titles of chapters II "
    "and III, čl. 4, čl. 6 and čl. 11 st. 1: also before the nominative 'Informacioni sistem' that opens čl. 3 and 4, and in "
    "čl. 3 tač. 1; the places that already had the word are left. The other articles (čl. 9, 10, 15, 16, 17) keep "
    "'informacionog sistema' alone. čl. 3 and 4 delete the last items of čl. 3 and čl. 6; the item before each now ends with "
    "a full stop. čl. 8 adds 'Federacije' after 'organi' and 'grada i općine' after 'kantona' in čl. 19 st. 3; the commas "
    "the list needs are put in ('organi Federacije, kantona, grada i općine'), as the consolidation has them.",
    "Left as printed though no longer fitting: čl. 1 st. 3 cites 'član 3. stav 8.' of the Zakon (its čl. 3 has "
    "one paragraph with items; the information system is item 9); čl. 5 'u sladu', 'prikupljanja "
    "obrade' (no comma); čl. 4 tač. 4 and Prilog 1 'obilježljima'; čl. 15 '*doc', 'DWD'; čl. 7 st. 1 'službe … dužni su'; "
    "Prilog 1 'sistemimi', 'zažtita', 'podpodručja', 'idr.', 'karakteristike razvoj turizma'.",
    "Amendments: the act lists of Službene novine Federacije BiH 2007–2026 (gazette_toc.py --match INFORMACION --match "
    "'OBRASCIMA NA KOJIMA', read 2026-12-22, MH-848) list 33/07 (21. 5. 2007) and 84/10 (15. 12. 2010) and no later act "
    "amending or repealing it (issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 list no act and stay "
    "unchecked). The Ministry's page of decrees lists the same two.",
]
PUBLISHED = {"issue": "33/07", "date": "2007-05-21", "source": "the act list of Službene novine Federacije BiH 33/07 "
             "[21.5.2007.] on sluzbenilist.ba (gazette_toc.py, MH-848), as the gazette page prints it"}


def build(offline: bool) -> None:
    articles = split(base_lines(raw_file("33-07.pdf", BASE, offline)))
    problems = check_sequence(articles)
    if problems or count_articles(articles) != 22:
        raise SystemExit(f"irregular article sequence: {problems}")
    edits = json.loads((HERE / "amendments" / EDITS).read_text(encoding="utf8"))
    check_edits(edits, raw_file("84-10.pdf", AMENDMENT, offline))
    log = amend.apply(articles, edits)
    articles.append(annex())
    meta = {
        "title": TITLE,
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "gazette": "Službene novine Federacije BiH 33/07, 84/10",
        "source_urls": [BASE, AMENDMENT, "https://fmpu.gov.ba/legislativa/uredbe/", CONSOLIDATION],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES + [f"Amendments applied (edits in scripts/corpus/amendments/{EDITS}): " + "; ".join(log) + "."],
        "published": PUBLISHED,
    }
    FOLDER.mkdir(parents=True, exist_ok=True)
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{SLUG}: {meta['articles']} articles, {len(log)} edits")


def words(text: str, annex_text: bool = False) -> list[str]:
    """Words and marks without list numbers, which the consolidation's Word file numbers automatically."""
    text = re.sub(r"(?m)^\d+\) ", "", text)
    if annex_text:
        text = re.sub(r"(?m)(?<!\S)\d+\.?(?!\S)|\|", " ", text)
    return re.findall(r"\w+|[^\w\s–\-„“”\"']", text)


def compare(offline: bool) -> None:
    """Prints where the rebuild and the Ministry's unofficial consolidation differ, word by word."""
    theirs: dict[str, list[str]] = {}
    current = ""
    for line in doc_text.doc_paragraphs(raw_file("consolidation.doc", CONSOLIDATION, offline)):
        line = re.sub(r"\s+", " ", line).strip()
        if m := re.fullmatch(r"Član (\d+)\.", line):
            current = f"čl. {m[1]}"
        elif line == "PRILOG BR. 1":
            current = "Prilog 1"
        elif current and line and not re.match(r"[IV]+ +[A-ZČĆŽŠĐ]{3}", line):
            theirs.setdefault(current, []).append(line)
    for a in map(json.loads, (FOLDER / "articles.jsonl").read_text(encoding="utf8").splitlines()):
        ours, other = (words("\n".join(x), a["article"] == "Prilog 1")
                       for x in (a["paragraphs"], theirs.get(a["article"], [])))
        for op, i, j, k, m in difflib.SequenceMatcher(None, other, ours, autojunk=False).get_opcodes():
            if op != "equal":
                print(f"{a['article']}: {' '.join(other[i:j])!r} -> {' '.join(ours[k:m])!r} "
                      f"(after {' '.join(ours[max(0, k - 4):k])!r})")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="print the differences from the Ministry's unofficial "
                                                               "consolidation (after a build)")
    args = parser.parse_args()
    (compare if args.compare else build)(args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
