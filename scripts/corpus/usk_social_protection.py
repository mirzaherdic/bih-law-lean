#!/usr/bin/env python3
"""Ingests the Una-Sana law on social protection and the law on supplementary rights of veterans (MH-3045).

  python3 scripts/corpus/usk_social_protection.py [--offline] [--only KEY] [--dump]

  * ss  Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom: the consolidated text
        9/26 with 13/26 applied
  * vb  Zakon o dopunskim pravima branilaca i članova njihovih porodica: 31/20 with 9/23, 27/23, 15/25 and 13/26 applied

The issues are read by cantonal_weapons_order.py (same gazette and layout). The amending acts are applied by amend.py from
amendments/<jurisdiction>-<slug>.json; every inserted text is checked to be in the amending act.
--offline uses the files in each act's raw/ folder; --dump prints the articles before the amendments and the amending texts.
Notes: usk_social_protection_notes.py; sources: corpus/sources/canton-unsko-sanski.md, MH-3045.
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

import amend  # noqa: E402
import cantonal_weapons_order as cwo  # noqa: E402
import fetch_act  # noqa: E402
import usk_social_protection_notes as notes  # noqa: E402

USK, usk = cwo.USK, cwo.usk
# issue: (archive id, SHA-256, day, words of the masthead)
ISSUES = {
    "31/20": (526, "0b549602d2217038f84db24e5b71af8b880adad44da8273bd1c76ea6d3960288", "2020-12-23", "Srijeda, 23. decembar 2020. … Godina XXIV - Broj 31"),
    "9/23": (617, "6f220f651241a1d3eb18d3b230b4443c59281b26c7cdccca99518c738f53899f", "2023-05-17", "Srijeda, 17. maja 2023. … Godina XXVII – Broj 9"),
    "27/23": (635, "d1f51a1d4c899cd35fb380f05a388259531ca0eb1c56ed508bf6acea4fc441a3", "2023-12-08", "Petak, 8. decembra 2023. … Godina XXVII – Broj 27"),
    "15/25": (694, "58b15732556702678d89e488c662129985b1990809ee8e0157077822cd8bf76e", "2025-06-12", "Četvrtak, 12. juna 2025. … Godina XXIX – Broj 15"),
    "9/26": (719, "165ecbdb4b2ce3da4def72764fbac3e693fafaf753ea3e1fe4eeabfc10af21a2", "2026-04-15", "Srijeda, 15. aprila 2026. … Godina XXX – Broj 9"),
    "13/26": (723, "d98f092832f9ee958514c32cfa52e8fd87bc0c6bef5aec9335fee2a6788b0d46", "2026-05-22", "Petak, 22. maja 2026. … Godina XXX – Broj 13"),
}
SOCIAL = "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom („Službeni glasnik Unsko-sanskog kantona“, broj 5/00)"
# titles that the splitter would read as lines of the article above them: "2.1. …" and "1) …" under the numbered section, "a) …" under those
SUBTITLES = (
    "2.1. Uvjeti i postupak sticanja prava na novčanu naknadu i drugu materijalnu pomoć", "a) Stalna novčana pomoć",
    "b) Novčana naknada za pomoć i njegu drugom osobom", "c) Druge materijalne pomoći",
    "2.2. Uvjeti za sticanje prava za osposobljavanje za život i rad", "2.3. Smještaj u ustanove socijalne zaštite",
    "2.4. Usluge socijalnog i drugog stručnog rada", "2.5. Kućna njega i pomoć u kući",
    "2.6. Drugi oblici socijalne zaštite koje propisuje općina i Kanton",
    "1) Centar za socijalni rad", "2) Ustanove za djecu", "a) Ustanova za djecu bez roditeljskog staranja",
    "b) Ustanova za odgojno zanemarenu i zapuštenu djecu", "c) Ustanova za djecu ometenu u fizičkom ili psihičkom razvoju",
    "3) Ustanove za odrasle i stare osobe", "4) Ustanove za socijalno zdravstveno zbrinjavanje invalidnih i drugih osoba",
    "5) Ustanove za dnevni boravak korisnika socijalne zaštite",
    "a) Novčana pomoć za vrijeme trudnoće i porođaja žene majke koja je u radnom odnosu",
    "b) Jednokratna pomoć za opremu novorođenog djeteta",
    "c) Pomoć u prehrani djeteta do 6 mjeseci i dodatna ishrana za majke dojilje",
    "d) Posebni psihosocijalni tretman trudnica i bračnih drugova koji žele djecu",
    "e) Smještaj djece uz osiguranu ishranu u ustanovama predškolskog odgoja",
    "f) Osiguranje jednog obroka u vrijeme nastave u školama osnovnog obrazovanja", "g) Postupak za ostvarivanje prava",
)
ACTS = {
    "ss": {"canton": USK, "issue": "9/26", "item": "395.", "start": "Z A K O N", "end": "396.", "by_position": True,
           "slug": "zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodice-sa-djecom",
           "title": "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
           "amendments": [("13/26", "589.")], "expected": 145, "subtitles": SUBTITLES,
           "list_item": re.compile(r"^(\d\. \d+% od|Zakon o (izmjen|socijalnoj).*„Službeni glasnik USK“)"),
           "relines": (("do 31. 12.\n2000. godine osnovati", "do 31. 12. 2000. godine osnovati"),
                       ("ovim Zakonom od 1.\n1. 2001. godine.", "ovim Zakonom od 1. 1. 2001. godine.")),
           # titles of the closing articles that stand on lines of their own: (first article, last article, field, title)
           "closing": (("čl. 130", "čl. 138", "part", "IX PRELAZNE I ZAVRŠNE ODREDBE"), ("čl. 130", "čl. 136", "section", SOCIAL)),
           # the independent articles of 7/01, numbered 41 to 43 again, after čl. 138
           "independent": ("Samostalni članovi Zakona o izmjenama i dopunama Zakona o socijalnoj zaštiti, zaštiti civilnih žrtava rata i "
                           "zaštiti porodice sa djecom („Službeni glasnik Unsko-sanskog kantona“, broj 7/01)")},
    "vb": {"canton": USK, "issue": "31/20", "item": "1099.", "start": "ZAKON O DOPUNSKIM PRAVIMA", "end": "Broj:",
           "slug": "zakon-o-dopunskim-pravima-branilaca-i-clanova-njihovih-porodica",
           "title": "Zakon o dopunskim pravima branilaca i članova njihovih porodica",
           "amendments": [("9/23", "385."), ("27/23", "1454."), ("15/25", "765."), ("13/26", "588.")], "expected": 66,
           "relines": (("iz člana 36.\nZakona o pravima", "iz člana 36. Zakona o pravima"), ("do 23. 12.\n1995. godine, više", "do 23. 12. 1995. godine, više"),
                       ("člana 36.\nFederalnog zakona,", "člana 36. Federalnog zakona,"), ("prije 18. 09.\n1991. godine, u svrhu", "prije 18. 09. 1991. godine, u svrhu"),
                       ("do navršavanja\n57. godina", "do navršavanja 57. godina"), ("1991-1995\nUSK", "1991-1995 USK"),
                       ("skloništa, k)Ostalih", "skloništa,\nk) Ostalih"), ("\n3) Pravo iz stava (1)", "\n(3) Pravo iz stava (1)"),
                       ("stav (2) ovog Zakona.\n.\n", "stav (2) ovog Zakona.\n"))},
}
MASTHEAD_DATE = " Petak, 22. maja 2026. "
cwo.KEYS |= {"s": "SOCIJALNOJ", "b": "BRANILACA"}   # the word of the title that tells the amending act from the others
cwo.ISSUES |= {(USK, issue): usk.GAZETTE + f"do.php?form=download&id={source[0]}" for issue, source in ISSUES.items()}


def fetch(act: dict, issue: str, offline: bool) -> bytes:
    raw = cwo.raw_file(act, issue, offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != ISSUES[issue][1]:
        raise SystemExit(f"{issue}: SHA-256 {digest}, expected {ISSUES[issue][1]}")
    return raw


def base_articles(act: dict, raw: bytes) -> tuple[list[dict], list[str]]:
    """cwo.base_articles with the end given by the act (the consolidated text has no signature after its last article)."""
    usk.broken = cwo.BROKEN[USK]
    lines, hyphens = cwo.lines_of(act, act["issue"], raw)
    first = lines.index(act["item"])
    start = next(i for i in range(first, len(lines)) if lines[i].strip() == act["start"])
    end = next(i for i in range(start + 1, len(lines)) if lines[i].startswith(act["end"]))
    lines, _, joined = usk.rejoin(lines[start:end], hyphens, tuple(act.get("continues", ())), tuple(act.get("breaks", ())))
    lines = cwo.rejoin_citations(lines)
    for printed, read in act.get("relines", ()):
        text = "\n".join(lines)
        if text.count(printed) != 1:
            raise SystemExit(f"reline {printed!r} found {text.count(printed)} times")
        lines = text.replace(printed, read).split("\n")
    lines, subtitles = take_subtitles(lines, act.get("subtitles", ()))
    articles = usk.unmask(fetch_act.split_articles(usk.mask(lines), allow_irregular=True,
                                                   line_paragraphs=act.get("by_position", False), list_item=act.get("list_item")))
    put_subtitles(articles, subtitles)
    closing(articles, act)
    return articles, joined


def take_subtitles(lines: list[str], titles: tuple[str, ...]) -> tuple[list[str], dict[str, list[str]]]:
    """The lines without the sub-titles, and the sub-titles by the article they stand above."""
    out, above, waiting = [], {}, []
    left = list(titles)
    for line in lines:
        if left and line == left[0]:
            waiting.append(left.pop(0))
            continue
        number = re.match(r"^Član (\d+)\.$", line)
        if waiting and not number:
            raise SystemExit(f"text between the title {waiting[-1]!r} and the next article: {line!r}")
        if waiting:
            above[f"čl. {number[1]}"], waiting = waiting, []
        out.append(line)
    if left:
        raise SystemExit(f"title not found: {left[0]!r}")
    return out, above


def put_subtitles(articles: list[dict], above: dict[str, list[str]]) -> None:
    """Adds the sub-titles to "section" ("2. … / 2.1. … / a) …"), each in force until the next of its level or a new section."""
    base, numbered, lettered = None, "", ""
    for a in articles:
        if (a.get("part"), a.get("section")) != base:
            base, numbered, lettered = (a.get("part"), a.get("section")), "", ""
        for title in above.get(a["article"], ()):
            if title[0].isdigit():
                numbered, lettered = title, ""
            else:
                lettered = title
        if numbered or lettered:
            a["section"] = " / ".join(filter(None, [base[1], numbered, lettered]))


def closing(articles: list[dict], act: dict) -> None:
    """The titles of the social protection law's closing articles, and the articles of 7/01 printed after them."""
    if "closing" not in act:
        return
    index = {a["article"]: i for i, a in reversed(list(enumerate(articles)))}
    last = articles[index["čl. 129"]]["paragraphs"]
    if last[-2:] != [act["closing"][0][3], act["closing"][1][3]]:
        raise SystemExit(f"closing titles not found: {last[-2:]}")
    del last[-2:]
    end = articles[index["čl. 138"]]["paragraphs"]
    if end.pop() != act["independent"]:
        raise SystemExit("title of the articles of 7/01 not found")
    bar = articles[-1]["paragraphs"].pop()   # the rule printed under the act
    if set(bar) != {"▐"}:
        raise SystemExit(f"text after the last article: {bar!r}")
    for first, through, field, title in act["closing"]:
        for a in articles[index[first]:index[through] + 1]:
            a.pop("section", None) if field == "part" else None
            a[field] = title
    for a in articles[index["čl. 138"] + 1:]:
        a["part"], a["section"] = act["closing"][0][3], act["independent"]
    for i, a in enumerate(articles):
        articles[i] = {k: a[k] for k in ("article", "part", "section", "heading", "paragraphs") if k in a}


def build(key: str, offline: bool, dump: bool) -> None:
    act = ACTS[key]
    base, issues = act["issue"], [act["issue"]] + [n for n, _ in act["amendments"]]
    articles, joined = base_articles(act, fetch(act, base, offline))
    texts = {n: cwo.amending_text(act, key, n, item, fetch(act, n, offline)) for n, item in act["amendments"]}
    if key == "vb":   # the masthead's date, drawn inside the new čl. 17 st. (4)
        if texts["13/26"].count(MASTHEAD_DATE) != 1:
            raise SystemExit("13/26: the masthead's date not found once")
        texts["13/26"] = texts["13/26"].replace(MASTHEAD_DATE, " ")
    if dump:
        for a in articles:
            print(f"== {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
            for i, p in enumerate(a["paragraphs"], 1):
                print(f"[{i}] {p}")
        print("JOINED", *joined, sep="\n  ")
        for n, text in texts.items():
            print(f"\n=== {n}\n{text}")
        return
    edits = json.loads((HERE / "amendments" / f"{USK}-{act['slug']}.json").read_text(encoding="utf8"))
    usk.check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    count = fetch_act.count_articles(articles)
    allowed = ({"čl. 129 has no text"} | {f"čl. {n} follows čl. {n - 1 if n > 41 else 138}" for n in (41, 42, 43)}) if key == "ss" else set()
    problems = [p for p in fetch_act.check_sequence(articles) if p not in allowed]
    if problems or count != act["expected"]:
        raise SystemExit(f"{key}: {count} articles; {problems[:5]}")
    folder = ROOT / "corpus" / USK / act["slug"]
    meta = {
        "title": act["title"], "jurisdiction": USK, "rank": "law",
        "gazette": f"{cwo.GAZETTES[USK]} " + ", ".join([base + (" – prečišćeni tekst" if key == "ss" else "")] + issues[1:]),
        "source_urls": [cwo.url(USK, n) for n in issues],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count,
        "published": notes.PUBLISHED.get(key) or {"issue": base, "date": ISSUES[base][2],
                                                  "source": f"the issue's masthead ('{ISSUES[base][3]}')"},
        "source_files": {n: {"name": f"unsko-sanski_{n.replace('/', '-20')}.pdf", "sha256": ISSUES[n][1]} for n in issues},
    }
    if act.get("by_position"):
        meta["paragraphs_by_position"] = True
    if key in notes.REPEALED:
        meta["repealed"] = notes.REPEALED[key]
    meta["notes"] = notes.NOTES[key] + [
        "Text as extracted (scripts/corpus/usk_social_protection.py): the issue's text layer, running headers and page numbers dropped; "
        "the enacting clause, the title and the signature are left out. Lines rejoined where the layout broke a paragraph "
        f"({len(joined)}): " + "; ".join(joined) + ".",
        "Edits applied: " + "; ".join(log) + "."]
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{USK}/{act['slug']}: {count} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=ACTS)
    parser.add_argument("--dump", action="store_true", help="print the articles before the amendments")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        build(key, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
