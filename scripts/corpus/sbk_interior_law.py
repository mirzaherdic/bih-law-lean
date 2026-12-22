#!/usr/bin/env python3
"""Ingests the interior law of Srednjobosanski kanton (roadmap phase 5; MH-773) from transcribed scans.

  python3 scripts/corpus/sbk_interior_law.py [--offline] [--diffs]

Zakon o unutarnjim poslovima Kantona Središnja Bosna (Bosnian edition: Zakon o unutrašnjim poslovima Srednjobosanskog
kantona), Službene novine 3/97, with 8/02 and 10/02 (one text), 17/02 and 2/03 (one text) and 4/05 applied
(corpus/sources/canton-srednjobosanski.md, "SBK: interior law (MH-773)"). The Ministry of Internal Affairs posts scans of
the gazette pages, both editions side by side, with an OCR text layer too poor to use as the text. The recipe

  1. checks the file (SHA-256: the transcriptions were made from this copy);
  2. reads the hand transcriptions of the Croatian columns (scripts/corpus/transcribed/canton-srednjobosanski-…txt): one
     line per printed paragraph or list item, '=== str. N' starts a page, '+CONT+ ' continues a paragraph;
  3. compares each transcribed page word by word with the page's OCR layer. Words are compared without diacritics and with
     the letters the OCR confuses read as one ('1', 'l', 'i', '!'; 'rn', 'm'; '0', 'o' …), so the check sees a missing,
     added or wrong word, not a diacritic. Every word of ours the layer does not have must be listed in
     scripts/corpus/sbk_readings/zakon-o-unutarnjim-poslovima.json (each looked up on the scan), and every listed one
     must still occur;
  4. applies the edit list scripts/corpus/amendments/canton-srednjobosanski-zakon-o-unutarnjim-poslovima.json, each inserted
     text checked against the transcriptions of the amending laws.

--offline uses the file in the act's raw/ folder; --diffs prints the differences of step 3 as the readings file holds them.
Python 3 standard library plus the vendored pypdf wheel (requirements.txt).
"""
import argparse
import datetime as dt
import difflib
import hashlib
import json
import re
import sys
import unicodedata
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
from fetch_act import USER_AGENT  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
SLUG = "zakon-o-unutarnjim-poslovima"
NAME = "zakon-o-unutrasnjim-poslovima-sbk.pdf"
URL = "https://www.mupsbk-ksb.gov.ba/wp-content/uploads/2026/11/Zakon-o-unutrasnjim-poslovima-SBK.pdf"
SHA256 = "6ac118789650753b07fff5ff451bb4ae5bfb975ab0375f16d35e310e7101e686"
OHR = ("https://www.ohr.int/odluka-kojom-se-donosi-zakon-o-izmjenama-i-dopunama-zakona-u-unutrasnjim-poslovima-"
       "srednjebosanskog-kantona/")
PREFIX = f"{JURISDICTION}-zakon-o-"
# transcription -> gazette page of the scan's page 0 (page of the scan = gazette page - offset, counted from 1)
BASE = (PREFIX + "unutarnjim-poslovima-3-97.txt", 116)
AMENDING = [(PREFIX + "izmjenama-i-dopunama-zakona-o-unutarnjim-poslovima-10-02.txt", 460),
            (PREFIX + "izmjenama-i-dopunama-zakona-o-unutarnjim-poslovima-2-03.txt", 23),
            (PREFIX + "izmjenama-zakona-o-unutarnjim-poslovima-4-05.txt", 326)]
EDITS = HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json"
READINGS = HERE / "sbk_readings" / f"{SLUG}.json"

HEADING = re.compile(r"Članak (\d+)")
PART = re.compile(r"[IVX]+\. [A-ZČĆĐŠŽ]")
ITEM = re.compile(r'(- |\d+\. |\([IVX]+\.\) |"Prisežem )')   # the oath's text belongs to the paragraph announcing it
PAGE = re.compile(r"=== str\. (\d+)")
REPEALED = {"čl. 18": "17/02 i 2/03 čl. 10", "čl. 19": "17/02 i 2/03 čl. 11", "čl. 37": "17/02 i 2/03 čl. 20",
            "čl. 38": "17/02 i 2/03 čl. 21"}


def fetch(offline: bool) -> Path:
    path = ROOT / "corpus" / JURISDICTION / SLUG / "raw" / NAME
    if not offline or not path.exists():
        request = urllib.request.Request(URL, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(request, timeout=180) as r:
            data = r.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    if hashlib.sha256(path.read_bytes()).hexdigest() != SHA256:
        raise SystemExit(f"{NAME}: the file changed (SHA-256); compare the transcriptions with the new copy")
    return path


def pages(name: str) -> dict[int, list[str]]:
    """Gazette page -> its transcribed lines."""
    out: dict[int, list[str]] = {}
    for line in (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines():
        marker = PAGE.fullmatch(line)
        if marker:
            current = out.setdefault(int(marker.group(1)), [])
        elif line.strip() and not line.startswith("#"):
            current.append(line)
    return out


def lines_of(name: str) -> list[str]:
    out: list[str] = []
    for page in pages(name).values():
        for line in page:
            if line.startswith("+CONT+ "):
                out[-1] += " " + line[len("+CONT+ "):]
            else:
                out.append(line)
    return out


def split(lines: list[str]) -> list[dict]:
    """The articles; the law numbers no paragraph: each line that is no list item starts one."""
    articles: list[dict] = []
    part = None
    for line in lines:
        heading = HEADING.fullmatch(line)
        if line.startswith("Broj: "):
            part = None
        elif heading:
            articles.append({"article": f"čl. {heading.group(1)}", "part": part, "paragraphs": []})
        elif line == "Dodatak":
            articles.append({"article": "Dodatak", "paragraphs": []})
        elif PART.match(line) and line == line.upper():
            part = line
        elif not articles:
            continue   # the act's title
        elif articles[-1]["article"] == "Dodatak":
            entry = articles[-1]
            if "heading" not in entry:
                entry["heading"] = line
                entry["paragraphs"] = entry.pop("paragraphs")
            elif entry["paragraphs"] and entry["paragraphs"][-1].isdigit():   # the number printed above its text
                entry["paragraphs"][-1] += "\n" + line
            else:
                entry["paragraphs"].append(line)
        elif ITEM.match(line):
            articles[-1]["paragraphs"][-1] += "\n" + line
        else:
            articles[-1]["paragraphs"].append(line)
    return articles


def fold(word: str) -> str:
    """A word as the OCR layer may show it: no diacritics, no punctuation, look-alike letters read as one."""
    word = "".join(c for c in unicodedata.normalize("NFD", word.lower().replace("đ", "d")) if not unicodedata.combining(c))
    word = re.sub(r"[\\|!\[\]il1j/ft]", "i", word.replace("rn", "m").replace("ii", "u"))
    for a, b in (("0", "o"), ("e", "c"), ("5", "s"), ("8", "b"), ("q", "g"), ("ni", "m")):
        word = word.replace(a, b)
    return re.sub(r"[^\w]", "", word)


def differences(path: Path) -> list[list]:
    """[transcription's gazette page, our words, the layer's words] where our words are not in the page's OCR layer.
    Words only the layer has (the other edition's column, stamps, running headers) are not listed."""
    layer = pdf_text.page_lines(path.read_bytes())
    found: list[list] = []
    for name, offset in [BASE, *AMENDING]:
        issue = "/".join(name.removesuffix(".txt").rsplit("-", 2)[-2:])
        for number, body in pages(name).items():
            ours = " ".join(body).replace("+CONT+ ", "").split()
            text = " ".join(line.text for line in layer[number - offset - 1][2])
            theirs = re.sub(r"(\w)- ", r"\1", text).split()   # words divided at a line end
            matcher = difflib.SequenceMatcher(None, [fold(w) for w in ours], [fold(w) for w in theirs], autojunk=False)
            for tag, i1, i2, j1, j2 in matcher.get_opcodes():
                if tag in ("replace", "delete") and "".join(map(fold, ours[i1:i2])) != "".join(map(fold, theirs[j1:j2])):
                    found.append([f"{issue} str. {number}", " ".join(ours[i1:i2]), " ".join(theirs[j1:j2])[:60]])
    return found


def check_layer(path: Path, show: bool) -> int:
    found = differences(path)
    if show:
        print("[\n" + ",\n".join("  " + json.dumps(d, ensure_ascii=False) for d in found) + "\n]")
        return len(found)
    listed = json.loads(READINGS.read_text(encoding="utf8"))["differences"]
    new = [d for d in found if d not in listed]
    gone = [d for d in listed if d not in found]
    if new or gone:
        raise SystemExit(f"transcriptions against the OCR layer: not listed {new[:5]}, listed but gone {gone[:5]}")
    return len(found)


def check_inserted(edits: list[dict]) -> None:
    """Every line an edit writes that is longer than a phrase is a line of an amending law's transcription."""
    source = {ln.removeprefix('"').rstrip('".') for name, _ in AMENDING for ln in lines_of(name)}
    for e in edits:
        article = e.get("article")
        written = [e.get("text")] + e.get("paragraphs", []) + (article["paragraphs"] if isinstance(article, dict) else [])
        if e["op"] == "replace" and len(e["new"]) > 60:
            written.append(e["new"])
        for piece in written:
            for line in (piece or "").split("\n"):
                if line and line.rstrip('".') not in source:
                    raise SystemExit(f"{e['by']}: inserted text not in the transcriptions: {line[:80]!r}")


NOTES = [
    "No consolidated text: the base is the law as published in 3/97 (14. 3. 1997, item 38, pp. 117–134; adopted 30. 12. 1996, "
    "Broj: 01/1-012-360-1/96; in force on the day of publication, čl. 81), the Croatian edition, with its amending laws applied "
    "by scripts/corpus/amend.py from scripts/corpus/amendments/canton-srednjobosanski-zakon-o-unutarnjim-poslovima.json. The "
    "Bosnian edition is titled 'Zakon o unutrašnjim poslovima Srednjobosanskog kantona'.",
    "The five amending issues are three laws. 8/02 (12. 6. 2002, item 139, pp. 366–370) is the law the High Representative "
    "enacted by the Decision 192/02 of 23. 5. 2002, in force on the eighth day after publication (20. 6. 2002); the Assembly "
    "adopted the same 22 articles on 16. 7. 2002 in 10/02 (16. 8. 2002, item 198, pp. 484–488, Broj: 01-02-234/02). 17/02 (23. 12. "
    "2002, item 336, pp. 826–830) is the law the High Representative enacted by the Decision 85/02, in force on 6. 12. 2002; the "
    "Assembly adopted its 32 articles on 19. 2. 2003 in 2/03 (10. 3. 2003, item 42, pp. 57–61, Broj: 01-02-47/03), whose čl. 32 confirms "
    "it. 4/05 (5. 5. 2005, item 120, p. 365, Broj: 01-02-119/05, 8 articles) entered into force on 13. 5. 2005. Each pair is applied once, "
    "in the Assembly's later wording.",
    "Where the Croatian editions of a pair differ in words: 8/02 čl. 8 (čl. 19d st. 2) 'uz konzultaciju s UN MIBH/IPTF za vrijeme', 10/02 "
    "'s Misijom Ujedinjenih naroda u Bosni i Hercegovini / IPTF-om'; 8/02 čl. 14 (čl. 19j st. 4) 'stava', 10/02 'stavka'; 17/02 čl. 3 "
    "(čl. 5) 'te osobe', 2/03 'takve osobe'; 17/02 čl. 12 (čl. 19b) (IV.) 'raspoređuje zaposlenike na odgovarajuća radna mjesta i "
    "premješta ih na odgovarajuća radna mjesta', (VIII.) 'Postrojbe za profesionalne standarde … unutarnjeg stegovnog nadzora', 2/03 as "
    "in the text here; 17/02 čl. 32 'stupa na snagu 6. prosinca 2002.'. The left margin of 8/02 p. 368 is cut off in the scan.",
    "The citation is '3/97, 8/02, 10/02, 17/02, 2/03 i 4/05': the last amending law is printed on p. 365 of Broj 4 of 5. 5. 2005, so the "
    "citations with '4/04' are wrong. Its Croatian edition dates the adoption '7. rujna 2005.', after its own publication; the "
    "Bosnian one '7. marta 2005.'.",
    "4/05 čl. 1 replaces, in the Croatian text only, the word 'Županija' by 'Kanton' in the title and the whole law. It is applied "
    "to the noun in every case, also where it is written small and means another canton ('drugih županija', čl. 1, 45, 47, 53; "
    "'među županijama', čl. 53; 'druge županije', 'jedne županije', čl. 50, 54, where the adjective follows the new gender: "
    "'drugog kantona'). The adjective 'županijski' is not named and stays (čl. 12 items 2, 4 and 15, čl. 17 st. 3, čl. 24 st. 2, čl. 63, "
    "čl. 75), except 'županijska Vlada' and 'županijski Sabor', replaced by čl. 2 and 7. The Bosnian edition says 'kantonalni'.",
    "4/05 čl. 4 deletes the words 'i sistematizaciji' in čl. 10 and the whole law: applied in čl. 15 st. 1 and 2, čl. 26 st. 3 "
    "and čl. 80 st. 1. 8/02 čl. 3 adds a 'sentence' to čl. 15 after the first; it is kept as a paragraph of its own (st. 2), because 4/05 "
    "čl. 6 calls the paragraph after it 'Stavak 3'.",
    "Three edits quote words the law did not have then; each is applied as the change it names. 17/02 and 2/03 čl. 16 replace "
    "'njegovim zamjenikom' in čl. 26 st. 7, which since 8/02 čl. 18 read 'zamjenikom ministra i policijskim komesarom': the "
    "deputy minister is replaced by 'osobom koju on imenuje' and the police commissioner stays. čl. 19 deletes from čl. 35 the words "
    "'istražni sudac može narediti produženje ovog vremenskog razdoblja'; čl. 35 printed 'Odlukom istražnog suca može se odrediti da se "
    "navedeni rok produži.', and that sentence is deleted. čl. 29 quotes 'iz članka 74. ovoga zakona', čl. 76 printed 'iz članka 74 "
    "ovog zakona'.",
    "17/02 and 2/03 čl. 16 count the paragraphs of čl. 26 with the text of the oath inside the paragraph that announces it (st. 8), so the "
    "paragraph on the Code of Ethics is st. 9; the text here follows that count. 17/02 and 2/03 čl. 31 delete 'točka 7' of čl. 79: the "
    "seventh indent (ranks and titles of authorized officials).",
    "8/02 čl. 4 adds a paragraph to čl. 17 (now st. 5) that gives all operational decisions on police activities to the police "
    "commissioner, without deleting the paragraph of 3/97 (st. 4) that gives the daily ones to heads and unit commanders; both stand.",
    "The Code of Ethics printed after the signature (čl. 26 st. 9: 'privitak A') is the entry 'Dodatak'; its ten points are numbered "
    "above their text.",
    "Printed so and kept: 'koje se odnose' (čl. 2 item 5 of 3/97, since replaced), 'lištiti slobode' (čl. 39), 'vatreno oružja' (čl. 42 "
    "st. 2), 'nadnada putnih … troškova' (čl. 62 st. 2, for 'naknada'), 'osposobljavanjem usavršavanjem' (čl. 69 item 10), 'umutarnjem' "
    "(čl. 80 st. 1), 'na složi' (čl. 19i st. 2, for 'ne složi', in 8/02 and 10/02), 'Ministarstava' (čl. 17 st. 3 item 10), 'njegovu "
    "obitelj' (čl. 35), 'boravak i kretanje stranaca, i zaštitu' (čl. 23 st. 1, the comma left by 17/02 čl. 14). List items end "
    "without punctuation in the Croatian edition.",
    "The law numbers no paragraph and cites them by position ('stavke 1 ovog članka'): each entry of 'paragraphs' is one printed "
    "paragraph with its list items ('1.', '(I.)', dashes).",
    "Source and reading: the Ministry of Internal Affairs' file is a scan of the gazette pages, one JPEG a page, both editions side by "
    "side, with an OCR text layer. The Croatian columns of 3/97, 10/02, 2/03 and 4/05 are transcribed by hand from the page images "
    "(scripts/corpus/transcribed/) and compared word by word with the OCR layer (scripts/corpus/sbk_readings/"
    "zakon-o-unutarnjim-poslovima.json lists what the layer shows otherwise); 8/02 and 17/02 were compared with 10/02 and 2/03 in the same "
    "way. ohr.int posts the Bosnian text of the Decision of 6. 12. 2002 (17/02), read beside the Croatian one.",
    "PARTLY SUPERSEDED for police officials. The Zakon o policijskim službenicima 12/06 (in the corpus) provides in čl. 137 st. (1): "
    "'Danom stupanja na snagu ovoga zakona prestaju vrijediti odredbe zakona i drugih propisa kojima se uređuju pitanja propisana ovim "
    "zakonom.' It names no act or article, so which provisions here ended is a reading; the text is left as it stands. The norms "
    "of the provisions with a direct counterpart there say so in a condition: čl. 19b st. 4, 19c st. 4 (rank), 19h st. 2 (dismissal), "
    "24 st. 2, 26 st. 4, 5 and 10, 28–31, 36, 39, 40 st. 1–3, 41–43, 57, 58, 60–63, 65, 69, 70, 75 st. 2, 77. Its čl. 60 leaves the "
    "procedure of selecting and appointing the police commissioner to the law on the police body, which is this one. Do not record a "
    "conflict between the two laws without weighing čl. 137.",
    "Amendment check (MH-197, 2026-12-20): the canton's acts to 13/26 cite no amending act after 4/05, and no new interior law was "
    "adopted; the Assembly's programme for 2025 planned a draft. The gazette's issues of 2006–2012 are not posted.",
]


def write(articles: list[dict], log: list[str], listed: int) -> None:
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    clauses = {a: line for name, _ in AMENDING for line in lines_of(name) for a in REPEALED
               if line == f"Članak {a.removeprefix('čl. ')}. briše se."}
    meta = {
        "title": "Zakon o unutarnjim poslovima Kantona Središnja Bosna",
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05",
        "source_urls": [URL, OHR],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": sum(a["article"].startswith("čl. ") for a in articles),
        "notes": NOTES + [f"Words of the transcriptions the OCR layer shows otherwise, looked up and listed: {listed}.",
                          "Edits applied: " + "; ".join(log) + "."],
        "published": {"issue": "3/97", "date": "1997-03-14",
                      "source": "the masthead of the issue ('Broj: 3 … 14. ožujka/marta 1997.')"},
        "paragraphs_by_position": True,
        "repealed": {a: {"by": by, "footnote": clauses[a]} for a, by in REPEALED.items()},
    }
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles; {len(log)} edits; {listed} readings listed")


def build(offline: bool, show: bool) -> None:
    listed = check_layer(fetch(offline), show)
    if show:
        return
    articles = split(lines_of(BASE[0]))
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, 82)] + ["Dodatak"]:
        raise SystemExit("3/97: the articles are not čl. 1 to 81 and the annex")
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    check_inserted(edits)
    write(articles, amend.apply(articles, edits), listed)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the file in the act's raw/ folder")
    parser.add_argument("--diffs", action="store_true", help="print the differences from the OCR layer")
    args = parser.parse_args()
    build(args.offline, args.diffs)
    return 0


if __name__ == "__main__":
    sys.exit(main())
