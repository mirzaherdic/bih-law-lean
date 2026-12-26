#!/usr/bin/env python3
"""Ingests the archive laws of Tuzlanski kanton (15/00 with 2/02, 13/11 and 11/21 applied) and of the
Hercegovačko-neretvanski kanton (7/04) (MH-2112; the acts of MH-2107 are in archival_acts.py).

  python3 scripts/corpus/archival_acts_2.py [--offline] [--only canton-tuzlanski|canton-hercegovacko-neretvanski]

Tuzlanski kanton: the gazette's whole issues on the Assembly's site, read with tk_education.py; the edits are in
amendments/canton-tuzlanski-zakon-o-arhivskoj-djelatnosti.json, and every text an edit inserts is looked up in its amending law
(spaces, hyphens and quotation marks left out). Hercegovačko-neretvanski kanton: a scan with no text layer; its text is the hand
transcription in transcribed/. Python 3 standard library plus the vendored pypdf wheel.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import archival_acts  # noqa: E402
import labour_bylaws  # noqa: E402
import tk_education as tk  # noqa: E402
import usk_education as usk  # noqa: E402

TK_SLUG = "zakon-o-arhivskoj-djelatnosti"
tk.ISSUES.update({
    "15/00": ("2000/sl_novine_15-2000.pdf", "GODINA 7 • TUZLA, PETAK 17. NOVEMBAR/STUDENI 2000. GODINE • IZDANJE NA BOSANSKOM I "
              "HRVATSKOM JEZIKU • BROJ 15"),
    "2/02": ("2002/sl_novine_2-2002.pdf", "GODINA 9 • TUZLA, PONEDJELJAK, 18. FEBRUAR/VELJAČA 2002. GODINE • IZDANJE NA BOSANSKOM I "
             "HRVATSKOM JEZIKU • BROJ 2"),
    "13/11": ("2011/Sluzbene_TK_broj_13.pdf", "GODINA 18 • TUZLA, SRIJEDA, 12. OKTOBAR 2011. GODINE • IZDANJE NA BOSANSKOM JEZIKU • BROJ 13"),
})
tk.YU_ISSUES.update({"15/00": "latin", "2/02": "latin"})
AMENDING = {"2/02": ("ZAKON", "Bosna i Hercegovina P"), "13/11": ("ZAKON", "B o s n a"), "11/21": ("З А К О Н", "Б о с н а")}
# 15/00 divides words at a line end, once inside a line ('pod-ručju', čl. 73); the hyphens of its compounds stay
DIVIDED = ("međunar-odnom", "organi-zaciji", "regist-raturskog", "registr-aturske", "registr-aturskog", "reprog-rafiji", "zapos-lenika",
           "pod-ručju")
PARTS = {"čl. 12": "II. JAVNA ARHIVSKA I REGISTRATURNA GRAĐA"}   # the chapter title split_articles leaves in čl. 11; it ends before čl. 36
# the titles printed over groups of articles: the line before the article, as the layout gives it, and the title
SECTIONS = {
    "čl. 12": ("Obaveze stvaralaca i imalaca",) * 2, "čl. 23": ("Korištenje arhivske građe pohranjene u Arhivu",) * 2,
    "čl. 30": ("Privatna arhivska građa",) * 2, "čl. 36": None, "čl. 40": ("Osnivanje Arhiva",) * 2,
    "čl. 46": ("Upravljanje i rukovođenje Arhivom Upravni odbor", "Upravljanje i rukovođenje Arhivom / Upravni odbor"),
    "čl. 48": ("Nadzorni odbor", "Upravljanje i rukovođenje Arhivom / Nadzorni odbor"),
    "čl. 50": ("Direktor", "Upravljanje i rukovođenje Arhivom / Direktor"),
    "čl. 54": ("Stručni organ Arhiva",) * 2, "čl. 55": ("Stručno osoblje",) * 2, "čl. 59": ("Udruživanje arhivskih radnika",) * 2,
    "čl. 60": ("Stručni nadzor",) * 2, "čl. 62": ("Sredstva za rad Arhiva",) * 2,
    "čl. 64": ("Prestanak rada Arhiva i drugih arhiva",) * 2, "čl. 66": None,
}
ITEM = re.compile(r"- |\d\. ")

TK_NOTES = [
    "No consolidated text: the law as the Assembly of Tuzlanski kanton adopted it on 2. 11. 2000 (Broj: 01-011-254-12/00), item 529 of 15/00, pp. 753-761, with "
    "2/02 (item 19, Broj: 01-89/02), 13/11 (item 401, Broj: 01-02-476-5/11) and 11/21 (item 638, Broj: 01-02-399-8/21) applied by scripts/corpus/amend.py from "
    "scripts/corpus/amendments/canton-tuzlanski-zakon-o-arhivskoj-djelatnosti.json. In force: 15/00 on the eighth day after publication (čl. 77), 2/02 on "
    "the day after (čl. 2), 13/11 on the eighth day (čl. 18), 11/21 on the day of publication, 29. 6. 2021 (čl. 27).",
    "Source: the whole issues on the Assembly's site (skupstinatk.gov.ba, 'Službene novine TK'). 15/00 and 2/02 print each law in Bosnian and then in Croatian; "
    "the Bosnian text is used. Their old Latin YU font is decoded. The Federal Ministry of Culture and Sports' files (tk/2.pdf, a retyped copy of 15/00, and "
    "tk/3.pdf, issue 2/02) were not used for the text.",
    "Language and script: 13/11 is in Bosnian, 11/21 in Serbian (Cyrillic). The words of 11/21 are kept in Cyrillic, so an article it changed mixes the two scripts "
    "('градова/općina'), as in the canton's other acts here.",
    "Applying 11/21: čl. 1 adds 'град/' before 'оп{tина' (a misprint of 'општина') 'in the matching case': 'градова/općina', 'града/općine' (čl. 1, 4, 55). čl. 3 replaces "
    "'регистратурски материјал' in čl. 4 by 'регистратурна грађа' with no word on other cases: only the opening words are changed, and 'stvaraoci registraturskog "
    "materijala' stays. čl. 7 (zaposlenik, now радник) and čl. 21 (arhivistički ispit, now архивистички/архиварски испит) are applied in each case form in the provisions they "
    "name. čl. 6 and čl. 16 count by the text before the law: 'алинеја 16.' of čl. 12 is its last indent, 'став 4.' of čl. 36 is now st. 5. čl. 17 puts five indents after the "
    "twenty-fourth of čl. 37 and calls the last the twenty-fifth, which counts '- preduzima i druge tehničke …', printed inside the thirteenth, as one.",
    "Applying 13/11: čl. 5 replaces the fifth indent of čl. 12 (the list of categories); čl. 7 adds what it calls a new chapter, 'Zahvatanje registraturne građe', with no number: it is "
    "the section title of čl. 22a to 22f. It prints '22c.' without 'Član'.",
    "Not applied, rules of their own: 13/11 čl. 15 to 17 (nobody appointed director twice before may be appointed again; the director and the board are replaced at entry into force; rules "
    "aligned in 60 days) and 11/21 čl. 25 and 26 (the ministry's rule within six months; the Archive's acts aligned in 60 days).",
    "References the amending laws left behind: čl. 57 st. 2 cites 'član 58. stav 2.', the rule on the exam, which is st. 3 since 11/21; 11/21 čl. 25 calls the rule its čl. 6 "
    "adds to čl. 12 st. 2 'члан 6. став 3.'; 13/11 čl. 33b cited a 'Zakon o javnoj arhivskoj građi' until 11/21 replaced it.",
    "Kept as printed: 'registraturne građe materijala' (čl. 12), 'uz prethodnu saglasnosti' (čl. 47), 'člana 18. stav 2 ovog Zakona' (čl. 20), '2000,00 KM' (čl. 67). čl. 15 st. 3 gives an "
    "appeal against 'rješenja, iz stava 1.', though the decision is in čl. 16. čl. 50 st. 2 ends without a full stop in 11/21.",
    "Paragraphs are not numbered and are cited by position ('stav 2. ovog člana'); lists are printed with dashes or '1.'. Words divided at a line end are joined: "
    + ", ".join(DIVIDED) + ".",
    "Amendment check (2026-12-25): the Assembly's chronological registers 2000-2025, every year, searched for 'arhivsk' and 'архивск', name the law (529 of 2000) and its amending laws of 2002, 2011 "
    "and 2021 and no other; the registers of 2000 and 2002 to 2004 are machine-read scans. The text of 1/26 to 14/26 names no amending law; the Assembly's programme for 2026 (2/26) plans "
    "a new Zakon o arhivskoj djelatnosti (draft January, proposal September 2026).",
    "Form of the archive: a public institution. 'Arhiv je javna ustanova' (čl. 36 st. 2), founded by the Assembly (čl. 40), 'Javna ustanova Arhiv Tuzlanskog kantona' (čl. 74a).",
]

HNK_NOTES = [
    "Law of the Assembly of the Hercegovačko-neretvanski kanton, Broj: 02-01-XII-151/04 of 7. 10. 2004, item 468 of issue 7/04 (4. 11. 2004), pp. 15-19; in force on the day of publication (čl. 48). "
    "Other lists cite it as 6/04; the pages' running header and the Assembly's list of 2004 both say 7/04.",
    "Text: a scan of the gazette's pages on the old site of the Federal Ministry of Culture and Sports, with no text layer, transcribed by hand "
    "(scripts/corpus/transcribed/canton-hercegovacko-neretvanski-zakon-o-arhivskoj-gradji-7-04.txt). The scan has the Bosnian edition (Službene novine) only.",
    "Kept as printed: 'metologiji' (čl. 15), 'stvaraoci o imaoci' (čl. 22), 'nije urađeno ugovorom' (čl. 24), 'konzeriviranje' (čl. 32 t. 8), 'osposobljavanje imaoci' (t. 17), 'pribavi odobrenje "
    "Arhivu' (čl. 44 t. 6), 'stvaraoc i imaoc' (čl. 45). čl. 47 st. 2 tells the director to issue rules under 'člana 38. stava 2.', but čl. 38 has one paragraph, and gives the rules to the Government.",
    "Amendment check (2026-12-25): the Assembly's yearly lists of adopted acts 2004-2024 (skupstina-hnz-k.ba, 'Popis usvojenih akata') name no act amending or repealing this law. Later lists are not "
    "posted, and the gazette is not free online. They name bylaws under it, not ingested: the rulebooks on the exam and on keeping periods and the instruction on transfer (2005, items "
    "100-102), the exam programme and price list (2006, items 63, 64).",
    "Form of the archive: the law names none. čl. 11 t. 4 introduces the 'Kantonalni arhiv Hercegovačko-neretvanskog kantona', ch. III (čl. 32 to 42) lists its tasks and its 'direktor' and 'službenici', and no "
    "article founds it. The Assembly's 'Odluka o početku rada Arhiva' (7/04, item 476), amended in 8/04 (item 508), was not found.",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'); list items are printed '1.' and cited 'tačka 1.'.",
]
HNK = {
    "jurisdiction": "canton-hercegovacko-neretvanski",
    "slug": "zakon-o-arhivskoj-gradji",
    "title": "Zakon o arhivskoj građi",
    "gazette": "Službene novine Hercegovačko-neretvanskog kantona 7/04",
    "rank": "law",
    "url": "https://fmks.gov.ba/kultura/legislativa/kantoni/hnk/2.pdf",
    "published": {"issue": "7/04", "date": "2004-11-04", "source": "running header of the gazette's pages"},
    "start": "I - OPĆE ODREDBE",
    "layout": archival_acts.ITEMS,
    "notes": HNK_NOTES,
}


def read_hnk(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    labour_bylaws.source(act, offline)
    text = (HERE / "transcribed" / "canton-hercegovacko-neretvanski-zakon-o-arhivskoj-gradji-7-04.txt").read_text(encoding="utf8")
    return [line for line in text.splitlines() if line and not line.startswith("=== ")], []


HNK["read"] = read_hnk


def by_position(lines: list[str]) -> list[str]:
    """One entry per paragraph, its list items joined to it."""
    out: list[str] = []
    for line in lines:
        if ITEM.match(line) and out:
            out[-1] += "\n" + line
        else:
            out.append(line)
    return out


def tidy(articles: list[dict]) -> None:
    """Moves the titles left at the end of the article before to their own articles; drops the signature; one entry per paragraph."""
    lines = {a["article"]: "\n".join(a["paragraphs"]).split("\n") for a in articles}
    last = lines["čl. 77"]
    del last[next(i for i, line in enumerate(last) if line.startswith("Bosna i Hercegovina")):]
    section = part = None
    for i, a in enumerate(articles):
        name = a["article"]
        if name in SECTIONS:
            before = lines[articles[i - 1]["article"]]
            for title in ([SECTIONS[name][0]] if SECTIONS[name] else []) + ([PARTS[name]] if name in PARTS else []):
                if before[-1] != title:
                    raise SystemExit(f"{name}: {title!r} is not the line before it: {before[-1]!r}")
                before.pop()
            section = SECTIONS[name][1] if SECTIONS[name] else None
        part = PARTS.get(name, part if a["part"].startswith("I. ") else None)
        heads = {"article": name, "part": part or a["part"], **({"section": section} if section else {})}
        a.clear()
        a.update(heads)
    for a in articles:
        a["paragraphs"] = by_position(lines[a["article"]])
        for p in a["paragraphs"]:
            if not re.match(r"[A-ZČĆŽŠĐ]", p):
                raise SystemExit(f"{a['article']}: a paragraph starts with {p[:40]!r}")


def squeeze(text: str) -> str:
    return re.sub(r"[\s„“”\"-]", "", text)


def amending_law(raw: bytes, number: str) -> str:
    title, end = AMENDING[number]
    lines, _ = tk.issue_lines(raw, number)
    start = next(i for i, line in enumerate(lines) if line == title
                 and re.search("arhivskoj djelatnosti|архивској дјелатности", " ".join(lines[i:i + 4]).lower()))
    stop = next(i for i in range(start, len(lines)) if lines[i].startswith(end))
    return squeeze("".join(lines[start:stop]))


def build_tk(offline: bool) -> None:
    folder = tk.ROOT / "corpus" / tk.JURISDICTION / TK_SLUG
    articles, _ = tk.act_articles(tk.fetch("15/00", folder, offline),
                                  {"title": TK_SLUG, "issue": "15/00", "item": "529", "next": "529", "titles": ("ZAKON",)})
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, 78)]:
        raise SystemExit("15/00: not čl. 1 to 77")
    tidy(articles)
    for word in DIVIDED:
        if not any(word in p for a in articles for p in a["paragraphs"]):
            raise SystemExit(f"15/00: no {word!r}")
        for a in articles:
            a["paragraphs"] = [p.replace(word, word.replace("-", "")) for p in a["paragraphs"]]
    edits = json.loads((HERE / "amendments" / f"{tk.JURISDICTION}-{TK_SLUG}.json").read_text(encoding="utf8"))
    laws = {number: amending_law(tk.fetch(number, folder, offline), number) for number in AMENDING}
    for edit in edits:
        for words in [] if edit.get("inflected") else usk.inserted(edit):
            if squeeze(words) not in laws[edit["by"].split()[0]]:
                raise SystemExit(f"{edit['by']}: {words[:80]!r} not in the amending law")
    log = amend.apply(articles, edits)
    meta = {
        "title": "Zakon o arhivskoj djelatnosti",
        "jurisdiction": tk.JURISDICTION,
        "rank": "law",
        "gazette": f"{tk.GAZETTE_NAME} 15/00, 2/02, 13/11, 11/21",
        "source_urls": [tk.issue_url(number) for number in ("15/00", *AMENDING)],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": len(articles),
        "notes": TK_NOTES + ["Edits applied: " + "; ".join(log) + "."],
        "published": {"issue": "15/00", "date": "2000-11-17", "source": "masthead of the gazette's issue"},
        "paragraphs_by_position": True,
    }
    old = folder / "meta.json"
    if old.exists():   # what later stages add
        previous = json.loads(old.read_text(encoding="utf8"))
        meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/{tk.JURISDICTION}/{TK_SLUG}: {len(articles)} articles, {len(edits)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[tk.JURISDICTION, HNK["jurisdiction"]])
    args = parser.parse_args()
    if args.only in (None, tk.JURISDICTION):
        build_tk(args.offline)
    if args.only in (None, HNK["jurisdiction"]):
        archival_acts.build(HNK, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
