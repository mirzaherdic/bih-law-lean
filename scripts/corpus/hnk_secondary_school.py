#!/usr/bin/env python3
"""Ingests the secondary school law of Hercegovačko-neretvanski kanton (roadmap phase 5; MH-779).

  python3 scripts/corpus/hnk_secondary_school.py [--offline] [--compare]

Zakon o srednjoškolskom odgoju i obrazovanju, Službene novine HNK 8/00, 4/04, 5/04, 8/06. No gazette page of the law or of
its amending acts was found (corpus/sources/canton-hercegovacko-neretvanski.md, "HNK: secondary school law (MH-779)"), so
the text is the Ministry of Education's unofficial 'Prečišćen tekst' (Bosnian). Two other texts are read beside it:

  * the Croatian text of 8/00 as adopted (the Ministry; no gazette number or date filled in);
  * the Zavod za školstvo's 'Neslužbeni pročišćeni tekst' (Croatian, an OCR copy, Wayback Machine).

The Ministry's file numbers every line from the title over čl. 34 to the last item of čl. 67a with one Word list counter
('1.' … '244.'), which replaced the lists' own labels: the counter is taken out and the labels are written from the two other
texts, which agree on them (LISTS). DISPUTED names the provisions on which the two consolidations differ in substance;
their text is the Ministry's, no norm is extracted from them, and meta.json says so (`norms_partial`).

--compare prints, article by article, where the two consolidations differ in the number of paragraphs or in the figures they
print (the wording itself differs everywhere: one is Bosnian, the other Croatian); --offline uses the files in raw/.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-hercegovacko-neretvanski"
SLUG = "zakon-o-srednjoskolskom-odgoju-i-obrazovanju"
TITLE = "Zakon o srednjoškolskom odgoju i obrazovanju"
GAZETTE = "Službene novine Hercegovačko-neretvanskog kantona 8/00, 4/04, 5/04, 8/06"
STORAGE = "https://www.monkshnk.gov.ba/storage/propisi/"
REGISTER = "https://www.monkshnk.gov.ba/hr/propisi"
FILES = {
    "ministry": ("ministarstvo-preciscen-tekst.pdf", STORAGE + "01M48AYTK5HQTBQ4S1A0JNSNMY.pdf",
                 "46a24a9db93c95d525cea9499ac60c8dc8be66da5346c12e99e378e221acb18f"),
    "original": ("ministarstvo-8-00-hrvatski.pdf", STORAGE + "01M48B0H3GE4AP7P8JP85W769D.pdf",
                 "96c7a0bcfdb3ee3a5851649f3ca9d947e40b428c4067f87e5c762b2961eeb296"),
    "zavod": ("zavod-nesluzbeni-procisceni-tekst.pdf",
              "https://web.archive.org/web/20230604194915id_/http://zavod-skolstvo.ba/wp-content/uploads/2022/02/"
              "Zakon-o-srednjoskolskom-odgoju-i-obrazovanju.pdf",
              "ef7bdd62ecde69bb92be9cec269dbb506e3751db519e4805f9c45af0567ea539"),
    "adult": ("zakon-o-obrazovanju-odraslih-4-18.pdf", STORAGE + "01K99KS8022QBE32SA63F7HWTW.pdf",
              "90b21541a3e9e8b782b64c0dd3c73b685d589fa273e43a8e9e2f7e4f372ea06f"),
}
EXPECTED = 138

COUNTER = re.compile(r"^(\d{1,3})\.(?:\s+|$)")
# division titles: lines of the file -> the title written (chapter titles printed on several lines joined; numbers the Word
# counter lost or restarted are written as the Zavod's copy and, where it has them, the 8/00 text print them)
TITLES = [
    (["I. PROGRAMI SREDNJOŠKOLSKOG ODGOJA I OBRAZOVANJA,", "NASTAVNI PLANOVI I PROGRAMI; VRSTE SREDNJIH ŠKOLA,",
      "ORGANIZOVANJE NASTAVE"],
     "II. PROGRAMI SREDNJOŠKOLSKOG ODGOJA I OBRAZOVANJA, NASTAVNI PLANOVI I PROGRAMI; VRSTE SREDNJIH ŠKOLA, "
     "ORGANIZOVANJE NASTAVE"),
    (["1. Nastavni planovi i programi"], "2. Nastavni planovi i programi"),
    (["1. Vrste srednjih škola"], "3. Vrste srednjih škola"),
    (["1. Organizovanje nastave"], "4. Organizovanje nastave"),
    (["III: SREDNJOŠKOLSKI ODGOJ I OBRAZOVANJE", "ODRASLIH LICA ILI POLAZNIKA"],
     "III. SREDNJOŠKOLSKI ODGOJ I OBRAZOVANJE ODRASLIH LICA ILI POLAZNIKA"),
    (["IV. PRAVNI STATUS, OSNIVANJE I", "PRESTANAK RADA SREDNJE ŠKOLE", "I DOMA UČENIKA"],
     "IV. PRAVNI STATUS, OSNIVANJE I PRESTANAK RADA SREDNJE ŠKOLE I DOMA UČENIKA"),
    (["Srednja škola u privatnom vlasništvu 81."], "2. Srednja škola u privatnom vlasništvu"),
    (["Đački dom"], "3. Đački dom"),
    (["Registrovanje i evidencija"], "4. Registrovanje i evidencija"),
    (["VII. NASTAVNICI, ODGAJATELJI I", "STRUČNI SARADNICI"], "VII. NASTAVNICI, ODGAJATELJI I STRUČNI SARADNICI"),
    (["IX. POTREBE I INTERES KANTONA U", "FINANSIRANJU", "SREDNJOŠKOLSKOG", "ODGOJA I OBRAZOVANJA"],
     "IX. POTREBE I INTERES KANTONA U FINANSIRANJU SREDNJOŠKOLSKOG ODGOJA I OBRAZOVANJA"),
]
# sentences the file breaks over two lines (page ends and the counter)
REJOIN = [
    ("Vlada Kantona će osnovati organ za praćenje primjene odredaba iz prethodnog stava u skladu s članom 10.",
     "Okvirnog zakona."),
    ("Za početak rada srednje škole u privatnom vlasništvu, nije potrebno ispunjenje uslova iz", "tačke 1. stava 1. ovog člana."),
    ("Direktor se bira na osnovu javnog konkursa koji raspisuje Upravni odbor u sredstvima",
     "dnevnog javnog informisanja, a sprovodi ga konkursna komisija."),
    ("ovog zakona donijet će Ministarstvo najkasnije dvanaest", "(12) mjeseci od dana stupanja na snagu ovog zakona."),
]
# lists whose labels the counter replaced: article -> (paragraph, number of items, label form); read in the 8/00 text (čl. 37,
# 38, 42, 54, 55, 62) and in the Zavod's copy (all)
LISTS = {"čl. 37": (2, 3, "-"), "čl. 38": (1, 4, "1."), "čl. 42": (1, 5, "1."), "čl. 54": (1, 5, "1."),
         "čl. 55": (1, 3, "1."), "čl. 62": (1, 8, "1."), "čl. 67a": (2, 4, "-")}
CHAPTER_VI = ("Član 67.", "VI. UČENICI")   # the title the file lacks, before čl. 67 in both other texts
REPEALED = ["čl. 29", "čl. 30", "čl. 31", "čl. 32", "čl. 33"]
REPEAL = ("Danom stupanja na snagu ovoga Zakona prestaju važiti odredbe Poglavlja VI. Zakona o osnovnom odgoju i "
          "obrazovanju („Službene novine HNK“, broj: 5/00, 4/04, 5/04, 1/14 i 7/16) i odredbe Poglavlja III. Zakona o "
          "srednjoškolskom odgoju i obrazovanju („Službene novine HNK“, broj: 8/00, 4/04, 5/04 i 8/06).")

DISPUTED = {
    "čl. 13": "the Zavod's copy adds two paragraphs (the minister approves programmes in line with the international matura in a "
              "gymnasium that meets the conditions; its diploma is equivalent to the matura diploma); the Ministry's text and "
              "8/00 have neither. The two paragraphs printed here are in all three texts",
    "čl. 21": "the Zavod's copy has a fourth paragraph the Ministry's lacks (on request of pupils and parents, teaching in the "
              "mother tongue, graded by the number of pupils, all subjects above 20%), where the Ministry's prints its third "
              "paragraph a second time; the sixth paragraph here (no discrimination of pupils) is not in the Zavod's copy. The "
              "article is not in 8/00 in this form",
    "čl. 76": "the second sentence of the first paragraph (two examination terms, June and August) is in 8/00 and here, not in the "
              "Zavod's copy; the Zavod's copy keeps the second paragraph of 8/00 (final-year pupils, first term only) beside "
              "the one printed here",
    "čl. 83": "the third paragraph has 'svjedodžba o završnom ispitu'; the Zavod's copy (as its second paragraph) and 8/00 "
              "'svjedodžba o maturi ili svjedodžba o završnom ispitu'",
    "čl. 95": "the first paragraph has 'teoretske nastave i vježbi'; the Zavod's copy and 8/00 'teoretske i praktične nastave i "
              "vježbi'",
    "čl. 101": "the first paragraph ends 'najmanje jednom'; the Zavod's copy and 8/00 'najmanje jednom u tri (3) školske godine "
               "kako bi utvrdili svoje zdravstveno stanje'",
    "čl. 111": "the first paragraph has 'u trajanju manjem od deset (10) godina'; the Zavod's copy and 8/00 'najmanje od deset "
               "(10) godina'",
    "čl. 112": "'u trajanju manjem od deset (10) godina' and 'u roku ovog zakona'; the Zavod's copy and 8/00 'najmanje od deset "
               "(10) godina' and 'u roku od četiri (4) godine od dana stupanja na snagu ovog Zakona'",
    "čl. 118": "the 8/00 wording (schools align their work, acts and registration within six months); the Zavod's copy has another "
               "provision (align general acts and constitute the school boards, councils of parents and of pupils within six "
               "months)",
    "čl. 122": "the 8/00 wording (implementing acts under the listed articles within twelve months); the Zavod's copy has another "
               "provision (existing rulebooks aligned within six months, implementing regulations adopted within a year)",
    "čl. 124": "the second and third paragraphs (directors elected earlier stay until the new election; private schools exempt) are "
               "in 8/00 and here, not in the Zavod's copy",
    "čl. 126": "'danom objavljivanja'; the Zavod's copy and 8/00 'osmog dana od dana objavljivanja'",
}


def fetch(key: str, offline: bool) -> bytes:
    name, url, sha = FILES[key]
    path = ROOT / "corpus" / JURISDICTION / SLUG / "raw" / name
    if offline or path.exists():
        raw = path.read_bytes()
    else:
        request = urllib.request.Request(url, headers={"User-Agent": fetch_act.USER_AGENT})
        with urllib.request.urlopen(request, timeout=300) as response:
            raw = response.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(raw)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != sha:
        raise SystemExit(f"{name}: SHA-256 {digest}, expected {sha} (the source changed: read it again)")
    return raw


def replace_once(lines: list[str], old: list[str], new: list[str]) -> None:
    hits = [i for i in range(len(lines) - len(old) + 1) if lines[i:i + len(old)] == old]
    if len(hits) != 1:
        raise SystemExit(f"{old!r}: found {len(hits)} times")
    lines[hits[0]:hits[0] + len(old)] = new


def strip_counter(lines: list[str]) -> list[str]:
    """Takes the running list number '1.' … '244.' out of the lines between the title over čl. 34 and čl. 68; the numbers
    must run without a gap (81 stands at the end of the title before it)."""
    start = lines.index("1. Srednja škola")
    end = lines.index("Član 68.")
    out, expected = lines[:start] + [lines[start]], 2
    for line in lines[start + 1:end]:
        if line == "Srednja škola u privatnom vlasništvu 81." or line.endswith("vlasništvu 81."):
            line = re.sub(r"^80\. ", "", line)
            expected = 82
            out.append(line)
            continue
        m = COUNTER.match(line)
        if m and int(m.group(1)) == expected:
            expected += 1
            line = line[m.end():].strip()
            if not line:
                continue
        elif expected <= 244:
            raise SystemExit(f"counter: {expected} expected at {line[:60]!r}")
        out.append(line)
    if expected != 245:
        raise SystemExit(f"counter ends at {expected - 1}, expected 244")
    return out + lines[end:]


def label(articles: list[dict]) -> None:
    by_id = {a["article"]: a for a in articles}
    for name, (position, count, form) in LISTS.items():
        paragraphs = by_id[name]["paragraphs"]
        items = paragraphs[position:position + count]
        if len(items) != count or not paragraphs[position - 1].endswith(":"):
            raise SystemExit(f"{name}: list not found after paragraph {position}")
        labels = [f"{i}." if form == "1." else "-" for i in range(1, count + 1)]
        paragraphs[position - 1:position + count] = [
            "\n".join([paragraphs[position - 1]] + [f"{a} {b}" for a, b in zip(labels, items)])]


def ministry_articles(raw: bytes) -> list[dict]:
    lines = [line.strip() for line in pdf_text.pdf_lines(raw, protect=fetch_act.ARTICLE)]
    lines = strip_counter(lines[lines.index("I. OPĆE ODREDBE"):])
    for old, new in TITLES:
        replace_once(lines, old, [new])
    replace_once(lines, ["Član 70"], ["Član 70."])
    replace_once(lines, [CHAPTER_VI[0]], [CHAPTER_VI[1], CHAPTER_VI[0]])
    for end, begin in REJOIN:
        hits = [i for i in range(len(lines) - 1) if lines[i].endswith(end) and lines[i + 1] == begin]
        if len(hits) != 1:
            raise SystemExit(f"rejoin {end[-40:]!r}: {len(hits)} places")
        lines[hits[0]:hits[0] + 2] = [lines[hits[0]] + " " + begin]
    articles = split_articles(lines, line_paragraphs=True, list_item=re.compile(r"\d{1,2}\. |[a-g]\) "))
    label(articles)
    for a in articles:
        if a["article"] in REPEALED:
            a["paragraphs"] = []
    return articles


def loose(raw: bytes) -> dict[str, str]:
    """An article -> text map of one of the other two files, for --compare (headings as misread by OCR accepted)."""
    out: dict[str, str] = {}
    current = None
    for line in pdf_text.pdf_lines(raw, protect=fetch_act.ARTICLE):
        m = re.fullmatch(r"\W*Članak\s*(\d+)\s*\.?\s*([a-z]?)\s*\.?\s*", line.strip())
        if m:
            current = f"čl. {m.group(1)}{m.group(2)}"
            out.setdefault(current, "")
        elif current:
            out[current] += line.strip() + "\n"
    return out


def compare(articles: list[dict], offline: bool) -> None:
    others = {key: loose(fetch(key, offline)) for key in ("zavod", "original")}
    figures = re.compile(r"\d+(?:[.,]\d+)?")
    for a in articles:
        if a["article"] in REPEALED:
            continue
        text = "\n".join(a["paragraphs"])
        for key, other in others.items():
            if a["article"] not in other:
                print(f"{a['article']}: not in {key}")
                continue
            mine, theirs = figures.findall(text), figures.findall(other[a["article"]])
            if mine != theirs or text.count("\n") != other[a["article"]].strip().count("\n"):
                print(f"{a['article']} / {key}: lines {text.count(chr(10)) + 1} : "
                      f"{other[a['article']].strip().count(chr(10)) + 1}; figures {mine} : {theirs}")


NOTES = [
    "Not a gazette text. No issue of the gazette with the law (8/00) or its amending acts was found on an official site or in "
    "the Wayback Machine (searched 2026-12-20, MH-202, and 2026-12-22, MH-779); the text is the unofficial consolidation "
    "('Prečišćen tekst', Bosnian) the canton's Ministry of Education, Science, Culture and Sport posts in its register "
    f"'Propisi' ({REGISTER}: 'Službene novine HNK … Broj: 8/00, 4/04, 5/04, 8/06'). The Srednja medicinska škola Mostar posts "
    "the same text (https://medicinskamostar.com/download/dokumenti/zakon%20o%20srednjoskolskom%20obrazovanju%20hnk.pdf, "
    "SHA-256 fd73be7910cc9f4cad349fb6f120199065f45b8c646007fee14001ffb9a86be2, in the Wayback Machine since 2016; its text "
    "layer is identical).",
    "Amending acts, known by title only (the Assembly's lists of adopted acts, skupstina-hnz-k.ba): Zakon o izmjenama i "
    "dopunama 4/04 (item 384, p. 8) and 5/04 (item 425, p. 57); Zakon o dopunama of 2006, which the list places in 7/06 (item "
    "321, p. 111) and the Ministry and 4/18 čl. 60 cite as 8/06. Which of them wrote a provision was not verified; an article "
    "with a letter, and wording that is not in the 8/00 text, comes from one of them.",
    "Amendment check (2026-12-22): the Assembly's yearly lists of adopted acts 1998–2024 (28 files, all read) name the law in "
    "the 2000 list (item 87, p. 31) and the three amending acts above, nothing later; the Assembly's posts found by a search "
    "for the law's title words report no later amendment. The lists end with 2024 and the gazette has no free archive, so an act of "
    "2025 or 2026 that no post reports would not be known. Chapter III was repealed in 2018 (below).",
    "Compared with two other texts, article by article: the Croatian text of 8/00 as adopted (the Ministry, number and date "
    "left blank) and the Zavod za školstvo's Croatian 'Neslužbeni pročišćeni tekst' to 8/06 (an OCR copy, Wayback Machine). "
    "Where the two consolidations agree, the text is taken as the law; where they disagree in substance (`norms_partial`), "
    "neither was preferred and no norm rests on the point.",
    "Repealed: chapter III (čl. 29–33, adult education) by the Zakon o obrazovanju odraslih HNK (Službene novine HNK 4/18), "
    "čl. 60, from its entry into force on the eighth day after publication (its čl. 61); kept empty under 'repealed'.",
    "List labels: from the title over čl. 34 to the last item of čl. 67a the file numbers every line with one Word list counter "
    "('1.' … '244.', empty lines included). The counter is left out, and the labels it replaced are written as in the 8/00 text "
    "and the Zavod's copy: '1.' … in čl. 38, 42, 54, 55, 62, dashes in čl. 37 and 67a (čl. 67a is in the Zavod's copy only). "
    "Čl. 4a and 8a print 'a)' … here, dashes in the Zavod's copy.",
    "Division titles: chapter II is printed 'I. PROGRAMI …', its sections '1.' each, the sections of chapter IV without numbers "
    "but the first, chapter III 'III:'; written II, 1. to 4., 1. to 4. and 'III.' as in the Zavod's copy. The title 'VI. "
    "UČENICI' before čl. 67 is missing in the file and is written from the two other texts. 'Član 70' is printed without its "
    "full stop.",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'): each line of the file that is not a list "
    "item is one paragraph; four sentences the file breaks over two lines are rejoined (čl. 20, 42, 55, 122).",
    "Terms: the 2004 and 2006 provisions speak of the 'Školski odbor' and the 'Statut', the others of the 'Upravni odbor' and "
    "the 'Pravila' for the same body and act (čl. 5 allows both names of the board; the Zavod's copy has 'školski odbor' and "
    "'statut' throughout).",
    "Slips of the file, kept as printed; the sense is that of the two other texts, which agree: čl. 1 third paragraph without its "
    "verb ('obuhvaća različite vrste i oblike'); čl. 5 'domski odmor' (odbor); čl. 7 'koji se realizuju'; čl. 23 'najviše 1.120, 1 "
    "sedmično 32' ('a sedmično'); čl. 26 'u posebnim razrednim odjeljenjima u obrazovnim grupama' ('i obrazovnim'); čl. 38 'u roku "
    "od (15) dana' ('petnaest (15)'); čl. 50 without 'godišnji program rada' in its list; čl. 55 'općih poslova' ('uvjeta'); čl. "
    "61 'traje četiri godine'; čl. 78 'odličan (4)' for (5) in the first paragraph and the third ending 'najmanje' ('najmanje "
    "2,00'); čl. 79 second paragraph without 'cijeni' ('Razloge … cijeni i odluku … donosi'); čl. 102 'koja omogućava' "
    "('onemogućava'); čl. 106 third paragraph without its subject and verb ('osnivač ili škola mogu tražiti od učenika'); čl. "
    "123 'provedbenim propisima ovog zakona' ('odredbama').",
]


def build(offline: bool, show: bool) -> int:
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    articles = ministry_articles(fetch("ministry", offline))
    problems = [p for p in check_sequence(articles) if p.split(" has no text")[0] not in REPEALED]
    if problems:
        raise SystemExit(f"{SLUG}: {problems[:5]}")
    if count_articles(articles) != EXPECTED:
        raise SystemExit(f"{SLUG}: {count_articles(articles)} articles, expected {EXPECTED}")
    adult = " ".join(" ".join(pdf_text.pdf_lines(fetch("adult", offline), protect=fetch_act.ARTICLE)).split())
    if REPEAL not in adult:
        raise SystemExit("4/18 čl. 60: the repealing words were not found in the gazette page")
    if show:
        compare(articles, offline)
    meta = {
        "title": TITLE,
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": GAZETTE,
        "source_urls": [REGISTER] + [url for _, url, _ in FILES.values()],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": True,
        "consolidation": {
            "status": "unofficial",
            "by": "Ministry of Education, Science, Culture and Sport of Hercegovačko-neretvanski kanton",
            "by_bs": "Ministarstvo obrazovanja, nauke, kulture i sporta Hercegovačko-neretvanskog kantona",
            "label": "Prečišćen tekst",
            "evidence": "the unofficial consolidation",
        },
        "articles": count_articles(articles),
        "paragraphs_by_position": True,
        "norms_partial": "The two unofficial consolidations of the law disagree in substance on these provisions and the amending "
                         "acts 4/04, 5/04 and 8/06 (7/06) were not found, so no norm rests on the points named (MH-779): "
                         + "; ".join(f"{k}: {v}" for k, v in DISPUTED.items()) + ".",
        "notes": NOTES + [
            "Provisions on which the two consolidations disagree (the text here is the Ministry's): "
            + "; ".join(f"{k}: {v}" for k, v in DISPUTED.items()) + ".",
            "Files (SHA-256): " + "; ".join(f"{name} {sha}" for name, _, sha in FILES.values()) + ".",
        ],
        "repealed": {a: {"by": "Zakon o obrazovanju odraslih HNK (Službene novine HNK 4/18) čl. 60", "footnote": REPEAL,
                         "kind": "act"} for a in REPEALED},
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{SLUG}: {count_articles(articles)} articles, {len(REPEALED)} repealed, {len(DISPUTED)} disputed")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--compare", action="store_true")
    args = parser.parse_args()
    return build(args.offline, args.compare)


if __name__ == "__main__":
    sys.exit(main())
