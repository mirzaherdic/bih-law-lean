"""The amending laws of 10/26 on the Kanton 10 internal affairs laws (scripts/corpus/hbz_internal_affairs.py, MH-1686): their
transcription, the edits, the validity dates and the meta.json notes."""
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
JURISDICTION = "canton-10"
ZUP = "zakon-o-unutarnjim-poslovima-kantona-10"
ZPS = "zakon-o-policijskim-sluzbenicima-kantona-10"
TRANSCRIPT = "canton-10-zakoni-o-izmjenama-zakona-o-policijskim-sluzbenicima-i-o-unutarnjim-poslovima-10-26.txt"
COURT_LIST = "https://vstv.pravosudje.ba/vstvfo/H/10/kategorije-vijesti/117919/117920/118542"
FILES = "https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/"
NUMBER = "10/26"
PUBLISHED = {"issue": NUMBER, "date": "2026-08-18",
             "source": f"the running header of the issue's pages ('18. kolovoza 2026.'), posted by the Cantonal Court in Livno ({COURT_LIST})"}
IN_FORCE = "2026-08-26"
FINAL_WORDS = "Ovaj Zakon stupa na snagu osmog dana od dana objave u „Narodnim novinama Hercegbosanske županije“."
QUOTES = re.compile(r"[„“”\"]")
LAWS = {
    ZUP: {"title": "Zakon o izmjeni Zakona o unutarnjim poslovima Kantona 10", "number": "01-02-28.2/26", "final": "čl. 2",
          "url": FILES + "166690",
          "base": ("čl. 89", "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u “Narodnim novinama Hercegbosanske upanije”."),
          "provisions": ["čl. 37"]},
    ZPS: {"title": "Zakon o izmjenama i dopunama Zakona o policijskim službenicima Kantona 10", "number": "01-02-27.2/26",
          "final": "čl. 14", "url": FILES + "166605",
          "base": ("čl. 136", "Ovaj Zakon stupa na snagu osmog dana od dana objave u “Narodnim novinama Hercegbosanske županije”."),
          "provisions": ["čl. 64 st. 1", "čl. 65 st. 3", "čl. 65 st. 4", "čl. 76 st. 1", "čl. 76 st. 2", "čl. 86 st. 6", "čl. 89 st. 2", "čl. 92 st. 5",
                         "čl. 96 st. 1", "čl. 98 st. 4", "čl. 107 st. 2", "čl. 107 st. 3", "čl. 116 st. 11", "čl. 119 st. 3",
                         "čl. 119 st. 10", "čl. 119a"],
          "note": "Čl. 89 st. (3) of 11/23 is deleted and st. (4) to (7) are now st. (3) to (6): the renumbering is the only change to them. "
                  "Čl. 119 has a new title. Čl. 76: the first paragraph, changed, is printed without a number and listed as st. 1; st. (2) is new."},
}


def bare(text: str) -> str:
    return re.sub(r"\s+", "", QUOTES.sub("", text))


def transcript(slug: str) -> list[str]:
    """The amending law's transcribed lines."""
    lines, current = [], None
    for line in (HERE / "transcribed" / TRANSCRIPT).read_text(encoding="utf8").splitlines():
        if line.startswith("@@ "):
            current = line[3:]
        elif current == slug and not line.startswith(("#", "===")):
            lines.append(line)
    return lines


def edits(slug: str) -> list[dict]:
    """The act's edits, after checking that every text they insert is in the transcription (quotation marks and spaces aside;
    a paragraph number the amending law states outside its quotation, aside too). 'unquoted' edits say it in other words."""
    listed = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
    source = bare("".join(transcript(slug)))
    for e in listed:
        if e.get("unquoted"):
            continue
        article = e.get("article") if isinstance(e.get("article"), dict) else {}
        for text in [e.get("text", ""), e.get("new", ""), article.get("heading", ""), *article.get("paragraphs", [])]:
            if bare(re.sub(r"^\(\d+\) ", "", text)) not in source:
                raise SystemExit(f"{e['by']}: inserted text not in the transcription: {text[:80]!r}")
    return listed


def dated(date: str, article: str, words: str) -> dict:
    return {"in_force": {"date": date, "evidence": "reckoned", "rule": "published_plus_8", "article": article, "words": words},
            "applies_from": {"date": date, "evidence": "reckoned", "rule": "from_in_force", "article": article, "words": words,
                             "note": "the act names no other day of application: applied from its entry into force"}}


def validity(slug: str) -> dict:
    law = LAWS[slug]
    group = {"provisions": law["provisions"], "by": NUMBER, "published": PUBLISHED, **dated(IN_FORCE, law["final"], FINAL_WORDS)}
    if "note" in law:
        group["note"] = law["note"]
    return {**dated("2023-12-30", *law["base"]),
            "ends": {"unrepealed": "the act lists of the free issues 1/24 to 10/25 (read 2026-12-21, MH-233) and the Cantonal Court's list "
                                   "of the canton's laws, which has laws up to 12/26 (read 2026-12-25, MH-1686), name no repealing act"},
            "provisions": [group], "issue": "MH-1686"}


def write_amending_act(slug: str, folder: Path) -> None:
    law, lines = LAWS[slug], transcript(slug)
    start = lines.index(f"Članak {law['final'][4:]}.")
    record = {"act": NUMBER, "title": law["title"], "number": law["number"], "article": law["final"], "paragraphs": lines[start + 1:],
              "source": f"scripts/corpus/transcribed/{TRANSCRIPT} ({law['url']})", "issue": "MH-1686"}
    (folder / "amending_acts.jsonl").write_text(json.dumps(record, ensure_ascii=False) + "\n", encoding="utf8")


CHECK_NOTE = (
    "Amendment check: the act lists of every free issue after 11/23 (1/24 to 10/24, 1/25 to 10/25, read on 2026-12-21) name no amending "
    f"act. The issues of 2026 need a subscription; the Cantonal Court in Livno lists the canton's laws with their amendments ({COURT_LIST}, "
    "laws up to 12/26, read on 2026-12-25) and names 10/26 alone for this law.")
SCAN_NOTE = ("The court posts 10/26 as page images without a text layer (662 x 936 pixels a page); the text was transcribed by hand "
             f"(scripts/corpus/transcribed/{TRANSCRIPT}).")
NOTES = {
    ZUP: [
        "No official consolidated text: the base is 11/23, and the Zakon o izmjeni of 10/26 (18. 8. 2026, p. 1053, Broj: 01-02-28.2/26 of "
        "7. 8. 2026; in force 26. 8. 2026) was applied by scripts/corpus/amend.py from "
        f"scripts/corpus/amendments/canton-10-{ZUP}.json. {SCAN_NOTE}",
        "10/26 čl. 1 deletes the words 'u tijeku mandata' after the comma in čl. 37 item h) (cited as 'stavak (1) točka h)'; the article "
        "numbers no paragraph). The comma stays, so the item ends 'uvjete za umirovljenje,;'.",
        CHECK_NOTE],
    ZPS: [
        "No official consolidated text: the base is 11/23, and the Zakon o izmjenama i dopunama of 10/26 (18. 8. 2026, pp. 1051-1053, Broj: "
        "01-02-27.2/26 of 7. 8. 2026; in force 26. 8. 2026) was applied by scripts/corpus/amend.py from "
        f"scripts/corpus/amendments/canton-10-{ZPS}.json. {SCAN_NOTE}",
        "How 10/26 was read. Čl. 107: it changes 'stavak (2) i (3)' and prints the new st. (3) under the number '(4)'; the text has '(3)', and "
        "st. (4) of 11/23, on the bylaw, stays. Čl. 119: it replaces st. (3), so the rule that every procedural act interrupts the limitation "
        "period is gone, while st. (4) of 11/23, whose exception the new st. (3) repeats and widens, stays beside it. Čl. 76: the words deleted "
        "are quoted with a full stop before them ('.izuzev'), read as the comma of 11/23. Čl. 89: st. (3), which barred special promotion to "
        "chief inspector and above, is deleted and st. (4) to (7) are renumbered (3) to (6); st. (1) still cites 'stavaka (3), (4) i (5) ovog "
        "članka'. Čl. 96 st. (1) now gives 'od 30%' of the net pay, not 'do 30 %' of the basic pay; st. (2) to (5) are unchanged.",
        "Slips of 10/26 kept: 'ispomoć:' (čl. 76 st. (2)), 'zahtjeva' (čl. 86 st. (6)), no full stop at the end of čl. 98 st. (4), 'dužnosti:' "
        "(čl. 107 st. (2)), 'rokova:' (title of čl. 119), 'ovog Zakoha' (čl. 119 st. (3)), 'iz ovog Zakona' (čl. 119 st. (10)).",
        "10/26 čl. 13 is its own transitional article and not part of this text: the bylaws are to be aligned with it within three months, and "
        "those in force go on applying where they are not contrary to it.",
        CHECK_NOTE],
}
