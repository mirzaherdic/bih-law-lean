#!/usr/bin/env python3
"""Ingests the social laws of Županija Posavska (MH-3046) from Narodne novine Županije Posavske.

  python3 scripts/corpus/zp_social.py [--only SLUG] [--dump]

  * Zakon o socijalnoj zaštiti, 5/04, with 7/09, 13/19 and 18/25 applied;
  * Zakon o zaštiti obitelji s djecom, 9/26, as published;
  * Zakon o dopunskim pravima branitelja u Županiji Posavskoj, 7/09, with 8/14, 13/20, 11/22 and 14/23 applied.

Edit lists: scripts/corpus/amendments/canton-posavski-<slug>.json. Source as in zp_education.py, whose functions this
recipe uses: whole issues from the Government's Proton Drive share. 5/04 and 7/09 are Word 97 files, read with
doc_text.doc_paragraphs (Word's automatic list labels written out); the others are PDFs with a text layer, of which only
the pages of the law are read, lines joined into paragraphs where a line reaches its column's right edge and wrong code
points of the fonts corrected. Section titles that look like list items are listed here (SECTIONS), so that an item before
'Članak N.' is not read as a title. Every line of the text is kept; a line of no known shape stops the run.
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
import doc_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zp_civil_service as zps  # noqa: E402
import zp_education as zp  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402
from zp_social_notes import NOTES  # noqa: E402

ISSUES = {
    "5/04": {"file": "nn-zp-2004-05.doc", "folder": "2000-2009/2004", "name": "Broj 5-04.doc", "date": "2004-07-21",
             "masthead": "Godina 9 Broj 5 Orašje, 21. srpnja 2004. godine",
             "sha256": "6a0555040475cc26f15e6600109f3615e0ba9c644e1182f10b85266ac966d8ff"},
    "7/09": {"file": "nn-zp-2009-07.doc", "folder": "2000-2009/2009", "name": "Godina 14 NN 7-09.doc", "date": "2009-09-22",
             "masthead": "Godina 14 Broj 7 Orašje, 22. rujna 2009. godine",
             "sha256": "7e71ea1c8de022cf3a0a50e0c82e188d3971be54759e7d07f45f7be5f7144936"},
    "8/14": {"file": "nn-zp-2014-08.pdf", "folder": "2010-2019/2014", "name": "Narodne Novine NN Broj 8-14.pdf",
             "sha256": "2112d4f02f3245a64111093d3596db70dfa24d2f8e5396ce195b083afe0abbcd"},
    "13/19": {"file": "nn-zp-2019-13.pdf", "folder": "2010-2019/2019", "name": "Narodne novine ŽP broj 13_.pdf",
              "sha256": "b6ca55df3daf8703d482279b0874f95f33a54128fb2cb20004fb14b785a71761"},
    "13/20": {"file": "nn-zp-2020-13.pdf", "folder": "2020", "name": "Narodne novine ŽP br. 13_ .pdf",
              "sha256": "e60ad46d3e590c82f1b79da529226d7cd46b29db4951a100035709fcaa545cc8"},
    "11/22": {"file": "nn-zp-2022-11.pdf", "folder": "2022", "name": "Narodne novine ŽP br. 11_ .pdf",
              "sha256": "b495ddb53de4165224bb4348eb4cc5d6a6fdc04f610db1ee1767855106f2dd98"},
    "14/23": {"file": "nn-zp-2023-14.pdf", "folder": "2023", "name": "Narodne novine ŽP br. 14_.pdf",
              "sha256": "6f226c89b65cca270c04a23bd2494bef93206b1b85d6cdf29d8b2d670bf87eb4"},
    "18/25": {"file": "nn-zp-2025-18.pdf", "folder": "2025", "name": "Narodne novine ŽP br. 18.pdf",
              "sha256": "38e1bf9cc699fa448c9eaa5bac8de61b85082e0ddcc52359712090a56b7a681e"},
    "9/26": {"file": "nn-zp-2026-09.pdf", "folder": "2026", "name": "Narodne novine ŽP br. 9.pdf", "date": "2026-07-15",
             "masthead": "Godina 31 Broj 9 Orašje, 15. srpnja 2026. godine",
             "sha256": "a288c342d09c57ef78082745c20dd45f63784a12f6e62fddbf8e0ae8b814f967"},
}

SOCIAL = "zakon-o-socijalnoj-zastiti"
FAMILY = "zakon-o-zastiti-obitelji-s-djecom"
VETERANS = "zakon-o-dopunskim-pravima-branitelja-u-zupaniji-posavskoj"

# "titles": the title lines of the law in each issue, in the issue's own lines; "pages": the PDF pages read
ACTS = {
    SOCIAL: {
        "title": "Zakon o socijalnoj zaštiti", "expected": 173,
        "issues": {
            "5/04": {"titles": ["ZAKON", "o socijalnoj zaštiti"]},
            "7/09": {"titles": ["ZAKON", "O IZMJENAMA I DOPUNAMA ZAKONA O SOCIJALNOJ ZAŠTITI"]},
            "13/19": {"pages": (1, 5), "titles": ["ZAKON", "o izmjenama i dopunama Zakona o socijalnoj zaštiti"]},
            "18/25": {"pages": (72, 75), "titles": ["ZAKON", "O IZMJENAMA I DOPUNAMA ZAKONA O", "SOCIJALNOJ ZAŠTITI"]},
        }},
    FAMILY: {
        "title": "Zakon o zaštiti obitelji s djecom", "expected": 53,
        "issues": {"9/26": {"pages": (4, 13), "titles": ["ZAKON", "O ZAŠTITI OBITELJI S DJECOM"]}}},
    VETERANS: {
        "title": "Zakon o dopunskim pravima branitelja u Županiji Posavskoj", "expected": 36,
        "issues": {
            "7/09": {"titles": ["ZAKON O DOPUNSKIM PRAVIMA BRANITELJA U ŽUPANIJI POSAVSKOJ"]},
            "8/14": {"pages": (1, 3), "titles": [
                "ZAKON", "o izmjenama i dopunama zakona o dopunskim pravima branitelja u Županiji Posavskoj"]},
            "13/20": {"pages": (10, 14), "titles": ["ZAKON", "O IZMJENAMA I DOPUNAMA ZAKONA O",
                                                    "DOPUNSKIM PRAVIMA BRANITELJA U", "ŽUPANIJI POSAVSKOJ"]},
            "11/22": {"pages": (16, 19), "titles": ["ZAKON", "O DOPUNAMA ZAKONA O DOPUNSKIM", "PRAVIMA BRANITELJA U ŽUPANIJI",
                                                    "POSAVSKOJ"]},
            "14/23": {"pages": (31, 34), "titles": [
                "ZAKON", "o izmjenama i dopunama zakona o dopunskim pravima branitelja u Županiji Posavskoj"]},
        }},
}

# The section titles, in the act's order; one is read as a title only right before an article heading.
SECTIONS = {
    SOCIAL: ["1. Savjetovanje", "2. Pomaganje u prevladavanju posebnih teškoća", "3. Pomoć za uzdržavanje",
             "4. Jednokratna pomoć", "5. Doplatak za pomoć i njegu", "6. Osobna invalidnina",
             "7. Osposobljavanje za samostalan život i rad", "8. Skrb izvan vlastite obitelji", "9. Druge pomoći",
             "1. Centar za socijalni rad", "2. Dom socijalne zaštite", "3. Centar za pomoć i njegu",
             "1. Unutarnji nadzor", "2. Upravni nadzor", "3. Inspekcijski nadzor"],
    FAMILY: ["Odjeljak A. Doplatak za djecu", "Odjeljak B. Porodiljna naknada zaposlenim majkama",
             "Odjeljak C. Porodiljna naknada nezaposlenim majkama",
             "Odjeljak D. Novčana potpora za opremu novorođenog djeteta"],
    VETERANS: ["a) Pravo na zdravstveno osiguranje", "b) Pravo na topličko i klimatsko liječenje (medicinska rehabilitacija)",
               "c) Pravo na naknadu troškova prijevoza za odlazak na liječenje i povratak sa liječenja;",
               "d) Pravo na ortopedska i druga pomagala i lijekove", "e) Prednost prilikom upošljavanja pod jednakim uvjetima",
               "f) Oslobađanje od plaćanja dijela naknade za dodijeljeno građevinsko zemljište i dijela naknade za pogodnost i "
               "uređenje građevinskog zemljišta",
               "g) Pravo na prilagođavanje prilaza stambenim jedinicama, te javnim ustanovama za osobe u invalidskim kolicima;",
               "h) Pravo na pomoć pri rješavanju stambenih potreba", "i) Naknada za podizanje nadgrobnog spomenika",
               "j) Pravo na pomoć za upošljavanje ili samoupošljavanje", "k) Pravo na pomoć za pokretanje braniteljskih zadruga",
               "l) Prioritet pod jednakim uvjetima pri upisu u obrazovne ustanove, stipendiranje i kreditiranje, te sufinanciranje",
               "m) Jednokratne novčane pomoći",
               "n) Osiguravanje parkirališnih mjesta ispred javnih ustanova za invalide i propisno označavanje istih;",
               "o) Pomoć u slučaju smrti", "p) Posebna prava"],
}
# 7/09 čl. 5 st. 1: the first label, 'a)', is typed, and Word's own list starts at 'a)' again after it. The law cites the
# last item as 'točka e.' (st. 3) and 8/14 čl. 5 adds 'f)' after 'e)': the labels are read a) to e).
RELABEL = {VETERANS: [("a) Da imaju utvrđen status", "b"), ("b) Da prava za čije", "c"), ("c) Da određena prava", "d"),
                      ("d) Djeca, da nisu starija", "e")]}
# 7/09 čl. 4: three items typed in one paragraph of the document, put on lines of their own
BREAKS = {VETERANS: [("(uža obitelj); b) pastorci", "(uža obitelj);", "b) pastorci"),
                     ("s razvojačenim braniteljem; c) roditelji", "s razvojačenim braniteljem;", "c) roditelji")]}

ARTICLE = re.compile(r"^Članak (\d+)\.?$")
PART = {SOCIAL: re.compile(r"^[IVX]+\.? [A-ZČĆŽŠĐ]{3}"), VETERANS: re.compile(r"^[IVX]+\. [A-ZČĆŽŠĐ]{3}"),
        FAMILY: re.compile(r"^DIO [IVX]+ ?[–-]")}
CHAPTER = re.compile(r"^POGLAVLJE [IVX]+\. ")
CAPS = re.compile(r"^[A-ZČĆŽŠĐ ]+$")
PARAGRAPH = re.compile(r"^(?:\(\d+\)|\d+\)) ")
ITEM = re.compile(r"^(?:[-–−] ?\S|\d+\. |[a-z][.)] )")


def read_issue(slug: str, number: str) -> bytes:
    issue = ISSUES[number]
    path = ROOT / "corpus" / zp.JURISDICTION / slug / "raw" / issue["file"]
    if not path.exists():
        import proton_drive
        share = proton_drive.Share(zp.SHARE)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(share.download(share.find(issue["folder"].split("/") + [issue["name"]])))
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != issue["sha256"]:
        raise SystemExit(f"{path}: not the file read in MH-3046")
    return raw


def law_lines(slug: str, number: str) -> tuple[list[str], list[str]]:
    """The lines of the law (base or amending) in its issue, from under its title to the signature block."""
    raw, law = read_issue(slug, number), ACTS[slug]["issues"][number]
    hyphens: list[str] = []
    if ISSUES[number]["file"].endswith(".doc"):
        pairs = [(label, " ".join(text.split())) for label, text in doc_text.doc_paragraphs(raw, pairs=True)]
        lines = [f"{label} {text}" if label else text for label, text in pairs if text]
    else:
        lines, hyphens, _ = zp.paragraph_lines(zps.pages_of(raw, *law["pages"]), zp.WRONG)
    titles = law["titles"]
    starts = [i for i in range(len(lines)) if lines[i:i + len(titles)] == titles]
    if len(starts) != 1:
        raise SystemExit(f"{number}: the law's title found {len(starts)} times")
    # 8/14 prints 'Bosna i Hercegovine'
    end = next(i for i in range(starts[0], len(lines)) if re.match(r"^Bosna i Hercegovin[ae]$", lines[i]))
    body = lines[starts[0] + len(titles):end]
    text = "\n".join(body)
    return body, sorted({h for h in hyphens if h in text})


def prepared(slug: str, lines: list[str]) -> list[str]:
    for start, letter in RELABEL.get(slug, []):
        i, = [i for i, line in enumerate(lines) if line.startswith(start)]
        lines[i] = letter + lines[i][1:]
    for words, before, after in BREAKS.get(slug, []):
        i, = [i for i, line in enumerate(lines) if words in line]
        k = lines[i].index(words) + len(before)
        if not lines[i][k:].lstrip().startswith(after):
            raise SystemExit(f"{words!r}: not where expected")
        lines[i:i + 1] = [lines[i][:k], lines[i][k:].lstrip()]
    return lines


def split_act(slug: str, lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    division = chapter = section = ""
    sections = list(SECTIONS[slug])
    titled = slug == FAMILY
    open_title = False
    for i, line in enumerate(lines):
        before_article = i + 1 < len(lines) and ARTICLE.match(lines[i + 1])
        if m := ARTICLE.match(line):
            part = " / ".join(filter(None, (division, chapter)))
            articles.append({"article": f"čl. {m[1]}", "part": part, **({"section": section} if section else {}),
                             **({"heading": ""} if titled else {}), "paragraphs": []})
            open_title = False
        elif PART[slug].match(line):
            division, chapter, section, open_title = line, "", "", True
        elif CHAPTER.match(line):
            chapter, section, open_title = line, "", True
        elif open_title and CAPS.match(line):
            if chapter:
                chapter += " " + line
            else:
                division += " " + line
        elif sections and line == sections[0] and before_article:
            section = sections.pop(0)
        elif titled and not articles[-1]["heading"]:
            if not re.match(r"^\(\D.*\)$", line):
                raise SystemExit(f"{articles[-1]['article']}: {line[:80]!r} is no title")
            articles[-1]["heading"] = line
        else:
            paragraphs = articles[-1]["paragraphs"]
            # čl. 69 of the social protection law numbers the items of its one sentence '(1)' to '(3)'
            listed = slug == SOCIAL and articles[-1]["article"] == "čl. 69" and paragraphs
            if not paragraphs or (PARAGRAPH.match(line) and not listed):
                paragraphs.append(line)
            elif ITEM.match(line) or listed:
                paragraphs[-1] += "\n" + line
            else:
                raise SystemExit(f"{articles[-1]['article']}: a line of no known shape: {line[:80]!r}")
    if sections:
        raise SystemExit(f"{slug}: section titles not found: {sections}")
    return articles


def quoted(slug: str, number: str) -> str:
    """The amending law's text for the check of inserted words: as printed and, after it, once more with a stop or comma
    that follows a closing quotation mark put before it, as the new text has it."""
    text = " ".join(" ".join(law_lines(slug, number)[0]).split())
    return text + "\n" + re.sub(r"([»“])([.,])", r"\2\1", text)


def build(slug: str, dump: bool) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / zp.JURISDICTION / slug
    first, *amending = act["issues"]
    lines, hyphens = law_lines(slug, first)
    articles = split_act(slug, prepared(slug, lines))
    if dump:
        for a in articles:
            print(json.dumps(a, ensure_ascii=False))
        return
    if check_sequence(articles) or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles; {check_sequence(articles)[:5]}")
    log: list[str] = []
    if amending:
        edits = json.loads((HERE / "amendments" / f"{zp.JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        # "(brisano)" is the corpus's mark for a deleted article, not a word of the amending law
        usk.check_inserted([e for e in edits if e.get("paragraphs") != ["(brisano)"]], {n: quoted(slug, n) for n in amending})
        log = amend.apply(articles, edits)
    issue = ISSUES[first]
    meta = {
        "title": act["title"],
        "jurisdiction": zp.JURISDICTION,
        "rank": "law",
        "gazette": f"{zp.GAZETTE_NAME} " + ", ".join(act["issues"]),
        "source_urls": [zp.SHARE, zp.SITE],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "published": {"issue": first, "date": issue["date"], "source": f"the issue's masthead ('{issue['masthead']}')"},
        "source_files": {n: {k: ISSUES[n][k] for k in ("folder", "name", "sha256")} for n in act["issues"]},
        "notes": NOTES[slug] + ([f"Hyphens at line ends were kept (compounds): {', '.join(hyphens)}."] if hyphens else [])
        + ([f"Edits applied: {len(log)}."] if log else []),
    }
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", action="store_true", help="print the articles before the amendments, write nothing")
    args = parser.parse_args()
    for slug in ACTS:
        if args.only in (None, slug):
            build(slug, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
