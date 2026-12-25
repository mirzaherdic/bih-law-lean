#!/usr/bin/env python3
"""Ingests the Constitution of Srednjobosanski kanton (MH-2074).

  python3 scripts/corpus/sbk_constitution.py [--offline]

One file on the Assembly's site, Bosnian edition: the text of 1996, Amendments I to LXIX, a correction and then the text with all of them built in.
The act is that last part. Articles the amendments deleted, which it leaves out, are kept as empty entries ('repealed'), with the amendment's words.
Every article that differs from the text of 1996 must be named by an amendment, by the correction, or in UNEXPLAINED, which the notes report.
--offline uses the file in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import pdf_text  # noqa: E402
from fetch_act import ARTICLE, count_articles  # noqa: E402
from usk_education import fetch  # noqa: E402

JURISDICTION, SLUG = "canton-srednjobosanski", "ustav-srednjobosanskog-kantona"
SITE = "https://skupstina.sabor.sbk-ksb.gov.ba/media/attachments/2024/07/10/"
URL = SITE + "ustav-sbk-bs1.pdf"
SHA256 = "125cffffa6ec48b6008c98e5b64be65797f8f5d08f15f5295983feb393a17b30"

HEAD = re.compile(r"Član (\d+[ab]?)\.")
ITEM = re.compile(r"[a-z]\) |- ")
DIVISION = re.compile(r"[IVX]+\. (?:[AB] [-–] )?[A-ZČĆĐŠŽ]{3}")
POWER = re.compile(r"[ABC]\. [A-ZČĆĐŠŽ]{4}")
SECTION = re.compile(r"\da?\. (?:Opće odredbe|Odlučivanje u|Mehanizam zaštite|Nadležnost Skupštine|Vlada Kantona|Imunitet|Općinsk[io] (?:vijeće|načelnik|sudovi))")

# Lines the layout step joined or broke: (as extracted, as printed)
FIXES = [
    ("Odbrambenooslobodilačkog", "Odbrambeno-oslobodilačkog"),
    ("na osnovu člana V.\n4. i 6.", "na osnovu člana V. 4. i 6."),
    ("STRUKTURI\nKANTONALNE VLASTI", "STRUKTURI KANTONALNE VLASTI"),
    ("USTAVA I\nPRIJELAZNA", "USTAVA I PRIJELAZNA"),
    ("radioteleviziju Kanton je dužan", "radioteleviziju\nKanton je dužan"),
    ("Skupštine Srednjobosanskog kantona U ovim", "Skupštine Srednjobosanskog kantona\nU ovim"),
    ("u Skupštini Kantona Ako predsjedavajući", "u Skupštini Kantona\nAko predsjedavajući"),
    ("utvrđenih ovim ustavom Sve odluke", "utvrđenih ovim ustavom\nSve odluke"),
    ("skupštine Bosne i Hercegovine Premijer Kantona odgovoran", "skupštine Bosne i Hercegovine\nPremijer Kantona odgovoran"),
]

GONE = {  # article: (amendment, gazette, the amendment's words)
    "40": ("XXXI", "Član 40. briše se."),
    **{str(n): ("XXXIII", 'podnaslov "1. Predsjednik i zamjenik predsjednika Kantona", član 42., s Amandmanom V. na Ustav Srednjobosanskog kantona, '
                          "članovi: 43., 44., 45., 46., član 47., s amandmanima VI. i VII. na Ustav, i član 48. brišu se.") for n in range(42, 49)},
    "55": ("XLII", "Član 55. briše se."),
    "61": ("XLVI", "Član 61. briše se."),
}
UNEXPLAINED = {"2", "12", "16", "18", "22", "69", "91", "94"}   # no amendment names the change; see the notes (18: also Amendment IV)

NOTES = [
    "Text: the Assembly's file 'Ustav Srednjobosanskog kantona' (Travnik, novembra 2014), Bosnian edition, linked from its page 'Ustav'. It prints the text of 28. 3. 1996 (1/97), the amendments, a correction, and "
    "from p. 48 the text used here, which its footnote calls 'Ustav Srednjobosanskog kantona, s ugrađenim amandmanima, zaključno s Amandmanom LXIX., i ispravkama štamparskih grešaka'.",
    "Who made that consolidation is not stated: the file names no body, no decision and no gazette issue for it. So it is the Assembly's own edition, not a consolidated text shown to be official. "
    "The Croatian edition (ustav-sbk-hr.pdf) says only that the OSCE Mission supported its printing.",
    "Amendments and their gazettes, from the file's footnotes: I 5/97; II and III 6/97; IV–VIII 2/98; IX 8/98; X 10/2000; XI–LXIII 8/03 (adopted 26. 6. 2003, in force on publication); LXIV 2/04; LXV–LXIX 14/04 "
    "(adopted 9. 9. 2004, in force the day after publication); the correction of čl. 41 and 90: 7/98. No gazette page was seen.",
    "Checked against the text of 1996 and the amendments in the same file (scripts/corpus/sbk_constitution.py). Differences that no amendment names: čl. 12 'Odbrambeno-oslobodilačkog rata' for 'domovinskog rata'; čl. 69 st. 2 "
    "'ovim ustavom' for 'ovim zakonom' and the list in the nominative; 'zastupnik' for 'poslanik' and, for the head of the Government, 'premijer' (čl. 56), throughout; čl. 2, 16, 18, 22, 91 and 94: wording or commas "
    "only. Čl. 34 reads the same in 1996 and here.",
    "Left standing by the amendments: čl. 57 still names the president and deputy president of the canton and the deputy prime minister, and čl. 94 and 95 the election of the president, though čl. 42 to 48 were deleted (2003).",
    "Deleted articles (40, 42–48, 55, 61), which the consolidation leaves out, are empty entries under 'repealed'. Amendment IX (čl. 6 st. 2) was itself deleted by XIV. The article number 89a is Amendment LVIII's.",
    "In force at midnight of the day it was adopted, 28. 3. 1996 (čl. 92 st. 3). The date of issue 1/97 was not read.",
    "Amendment check (2026-12-25, MH-2074): the Assembly's acts printed in 8/26, 14/26 and 15/26 (24. 12. 2026) cite the Constitution as '1/97, 5/97, 6/97, 2/98, 7/98 – ispravka teksta, 8/98, 10/2000, 8/03, 2/04 i 14/04', so "
    "none later than 14/04. The FBiH Constitutional Court's judgment U-48/17 names the constitutions of three other cantons, not this one.",
    "Kept as printed: 'registrovanih stranki' (čl. 28), 'svake od nadležnost' (čl. 20), 'prijelazom periodu' (čl. 94). Paragraphs are not numbered and are cited by position; čl. 89a prints its own numbers 1. to 6.",
]


def split(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    division = part = section = ""
    for t in lines:
        if m := HEAD.fullmatch(t):
            articles.append({"article": f"čl. {m[1]}", "part": part} | ({"section": section} if section else {}) | {"paragraphs": []})
        elif DIVISION.match(t):
            division = part = t
            section = ""
        elif POWER.match(t):
            part, section = f"{division} / {t}", ""
        elif t == "SKUPŠTINA KANTONA":
            part += f" / {t}"
        elif SECTION.match(t):
            section = t
        elif ITEM.match(t) and articles[-1]["paragraphs"]:
            articles[-1]["paragraphs"][-1] += "\n" + t
        else:
            articles[-1]["paragraphs"].append(t)
    return articles


def words(article: dict) -> str:
    text = " ".join(article["paragraphs"]).lower()
    return re.sub(r"\s+", " ", re.sub(r"poslani([kc])", r"zastupni\1", re.sub(r"\bsa\b", "s", text)))


def check(old: list[dict], new: list[dict], law: str) -> None:
    """Each article that changed since 1996 is named by an amendment, or listed in UNEXPLAINED."""
    before = {a["article"][4:]: words(a) for a in old}
    after = {a["article"][4:]: words(a) for a in new}
    if set(before) - set(after) != set(GONE) or set(after) - set(before) != {"32a", "52a", "89a", "89b", "97"}:
        raise SystemExit("the articles left out or added are not the ones known")
    for number, (_, said) in GONE.items():
        if said not in law:
            raise SystemExit(f"čl. {number}: the amendment does not say so")
    general = {"58", "60", "65"}   # XLIV: 'Sud Kantona' becomes 'Kantonalni sud' in the whole text
    for number in after:
        if before.get(number, after[number]) != after[number] and number not in UNEXPLAINED | general:
            if not re.search(rf"[Čč]lan(?:a|u)? {number}\.", law):
                raise SystemExit(f"čl. {number} differs from 1996 and no amendment names it")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    raw = fetch(URL, folder / "raw" / "ustav-sbk-bs1.pdf", args.offline)
    if (digest := hashlib.sha256(raw).hexdigest()) != SHA256:
        raise SystemExit(f"SHA-256 {digest}, expected {SHA256}")
    text = "\n".join(" ".join(t.split()) for t in pdf_text.pdf_lines(raw, ARTICLE))
    for old, new in FIXES:
        if old not in text:
            raise SystemExit(f"not in the text: {old!r}")
        text = text.replace(old, new)
    lines = text.split("\n")
    first, second = (i for i, t in enumerate(lines) if t == "I. USPOSTAVLJANJE KANTONA")
    signed = next(i for i in range(first, second) if lines[i].startswith("PREDSJEDAVAJUĆI SKUPŠTINE"))
    end = lines.index("S A D R Ž A J")
    articles = split(lines[second:end])
    check(split(lines[first:signed]), articles, "\n".join(lines[signed:second]))
    preamble = next(t for t in reversed(lines[:second]) if t.startswith("Polazeći od Ustava"))
    power = next(a["part"] for a in articles if a["article"] == "čl. 49")
    for number in sorted(GONE, key=int):
        place = next(i for i, a in enumerate(articles) if int(re.sub(r"\D", "", a["article"])) > int(number))
        near = articles[place - 1]["part"] if number in ("40", "61") else power
        articles.insert(place, {"article": f"čl. {number}", "part": near, "paragraphs": []})
    articles.insert(0, {"article": "preambula", "paragraphs": [preamble]})
    path = folder / "meta.json"
    previous = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": "Ustav Srednjobosanskog kantona", "jurisdiction": JURISDICTION, "rank": "constitution",
        "gazette": "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04",
        "source_urls": [URL, SITE + "ustav-sbk-hr.pdf"], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": True,
        "consolidation": {"status": "not_stated", "by": "Assembly of Srednjobosanski kanton (its own edition; who made the consolidation is not stated)",
                          "by_bs": "Skupština Srednjobosanskog kantona (njeno izdanje; ko je izradio prečišćeni tekst nije navedeno)",
                          "label": "Ustav Srednjobosanskog kantona, s ugrađenim amandmanima, zaključno s Amandmanom LXIX., i ispravkama štamparskih grešaka",
                          "evidence": "Who made that consolidation is not stated"},
        "paragraphs_by_position": True, "articles": count_articles(articles), "notes": NOTES,
        "repealed": {f"čl. {n}": {"by": f"Amandman {a}, 8/03 (in force 2003)", "footnote": said, "kind": "act"} for n, (a, said) in sorted(GONE.items(), key=lambda x: int(x[0]))},
    }
    meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
