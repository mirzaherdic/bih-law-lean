#!/usr/bin/env python3
"""Ingests the social protection law and the law on supplementary rights of veterans of Srednjobosanski kanton (MH-3050).

  python3 scripts/corpus/sbk_social_protection.py [--offline]

  zakon-o-socijalnoj-zastiti-…          10/05 (consolidated text, the copy posted by the public Centre for Social Work in Travnik)
                                        with 3/18, 9/22, 4/23, 9/25, 1/26 and 4/26 applied; 2/06 was not found
  zakon-o-dopunskim-pravima-branilaca   7/16, the consolidated text of the Assembly's Legislative Commission, with 6/26 applied

The Centre's page runs some paragraphs together. They are divided only at the places listed in BREAKS, each with its evidence.
Edits: scripts/corpus/amendments/canton-srednjobosanski-<slug>.json; every inserted text is looked up in the amending law's
pages of the gazette. Records: corpus/sources/canton-srednjobosanski--social-protection.md.
Python 3 standard library only (and the vendored pypdf).
"""
import argparse
import datetime as dt
import difflib
import hashlib
import html
import io
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
from sbk_social_protection_notes import META, SOCIAL, VETERANS  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
GAZETTE = "https://www.sbk-ksb.gov.ba/media/documents/"
CENTRE = "https://www.csrtravnik.ba/zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodice-s-djecom-sbk-ksb/"
# slug -> issue -> (URL, SHA-256 of the file, 0-based pages that print the Bosnian text)
ISSUES = {
    SOCIAL: {
        "3/18": (GAZETTE + "sluzbene/2018/SN%20SBK%20br.%203-2018.pdf",
                 "19aac8c8eadc1b525885e672db7512fa75343f531aee5f8011cf70cdd98e79b3", [0]),
        "9/22": (GAZETTE + "sluzbene/2022/Slubene%20novine%20SBK%20br.%2009-2022.pdf",
                 "4290efa7f8ea56108ccbfdfe03b953bcb30d347ee625d3b96eca44aeb6573e65", [252, 253]),
        "4/23": (GAZETTE + "sluzbene/2023/Slubene%20novine%20SBK%20br.%2004-2023.pdf",
                 "74831c74b16e236af25d3b2612b6b15d4f7a8745042e77a475dfd757b190a59c", [0]),
        "9/25": (GAZETTE + "novine%209-25.pdf",
                 "2600643c5d4728997a7d21aa861d38ea25e2c4afb37cc43f862f704e500a9efb", [150]),
        "1/26": (GAZETTE + "novine%201-26.pdf",
                 "96f09129d747146b2254bdc52f94563d89c3209cd730e588a77b798dc7ff43f2", [514, 515]),
        "4/26": (GAZETTE + "NOVINEE%204-26.pdf",
                 "b02b475aadd0ace4110dfbef6a3a2e2ecbaeae22702c12cef2f81dcd00d6eb23", [280]),
    },
    VETERANS: {
        "7/16": (GAZETTE + "sluzbene/2016/SN%20SBK%20broj%207.pdf",
                 "88532bb8205edabfdcb86611df68eae22e4923ff3cd358b27b26f083632bc1ac", range(184, 193)),
        "6/26": (GAZETTE + "NOVINE%206-26.pdf",
                 "66ed7338e03cd4b15ade6ba615fa2167ade54e459579e42ae5b85ffb329921d1", [0, 1]),
    },
}
CENTRE_TEXT = "9fd23cabe6a5fa3da88130f35302db478a437e330b0b5def07b57ffa6a51493a"   # SHA-256 of the law's text on the Centre's page (the page around it changes)

# article -> [(start of the new paragraph, evidence)]. "own": the sentence cites 'stav N. ovoga člana' or 'prethodni stav', so it
# is another paragraph; "cited": another provision cites the paragraph by a number only this division gives; an issue: an
# amending law counts so; "list": the sentence stands on the line of the last list item.
BREAKS = {
    6: [("Članovi porodice civilnih", "cited"), ("Članom porodice iz stava 2.", "own")],
    24: [("Stopa doprinosa", "own"), ("Nakon utvrđivanja", "own")],
    26: [("Pravo na stalnu novčanu pomoć", "list")],
    29: [("Visinu naknade", "own"), ("Komisije iz stava 1.", "own"), ("U sastavu komisija", "own")],
    31: [("Prihodom od poljoprivredne", "own")],
    35: [("Pomoć u robi dodjeljuje", "1/26")],
    43: [("Ugovorom iz stava 1.", "own")],
    48: [("Ustanova je dužna primiti", "cited"), ("Izuzetno od odredbe stava 2.", "own")],
    50: [("Ugovorom iz prethodnoga stava", "own")],
    51: [("Ugovor o smještaju u ustanovu mogu", "9/22")],
    55: [("Ugovorom iz prethodnoga stava", "own")],
    56: [("Usluge iz prethodnoga stava", "own")],
    57: [("Usluge iz prethodnoga stava", "own")],
    58: [("Rad ustanova socijalne", "cited"), ("Javnost se može", "cited"), ("Ustanova je pravno lice", "cited")],
    83: [("Ustanove iz člana 58.", "cited")],
    84: [("Upravni odbor ustanove kojoj", "cited"), ("Članove upravnog odbora ustanove iz stava 3.", "own")],
    88: [("Centar za socijalni rad organizuje", "own")],
    118: [("Stopa doprinosa", "own")],
    186: [("Za prekršaj iz stava 1.", "own")],
}
# list items the page runs on with the item or sentence before them: article -> starts
ITEMS = {1: ["– osnove socijalne", "– osnovna prava", "– osnove zaštite", "– finansiranje i"], 60: ["– vodi evidenciju"],
         93: ["– da su utvrđeni finansiranje"], 161: ["– iz drugih izvora"]}


def fetch(slug: str, name: str, url: str, offline: bool) -> bytes:
    path = ROOT / "corpus" / JURISDICTION / slug / "raw" / name
    if not path.exists():
        if offline:
            raise SystemExit(f"{path} is missing")
        path.parent.mkdir(parents=True, exist_ok=True)
        with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": USER_AGENT}), timeout=120) as r:
            path.write_bytes(r.read())
    return path.read_bytes()


def issue_pages(slug: str, issue: str, offline: bool) -> list[str]:
    url, digest, numbers = ISSUES[slug][issue]
    data = fetch(slug, issue.replace("/", "-") + ".pdf", url, offline)
    if hashlib.sha256(data).hexdigest() != digest:
        raise SystemExit(f"{issue}: not the file that was read")
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(data))
    return [reader.pages[n].extract_text() for n in numbers]


# --- the social protection law ---------------------------------------------------------------------------------------------

def centre_lines(offline: bool) -> list[str]:
    page = fetch(SOCIAL, "travnik.html", CENTRE, offline).decode("utf8")
    page = html.unescape(re.sub(r"<[^>]+>", "", re.sub(r"<br ?/?>|</p>", "\n", page)))
    text = page[page.index("I OSNOVNE ODREDBE"):]
    end = "(“Službene novine Srednjobosanskog kantona”, broj 7/05)."
    text = text[:text.index(end) + len(end)]
    lines = [" ".join(line.split()) for line in text.split("\n") if line.strip()]
    if hashlib.sha256("\n".join(lines).encode()).hexdigest() != CENTRE_TEXT:
        raise SystemExit("the Centre's text is not the one that was read: " + hashlib.sha256("\n".join(lines).encode()).hexdigest())
    return lines


PART = re.compile(r"[IVX]+\.? [A-ZČĆŽŠĐ ,]+")
SECTION = re.compile(r"[IVX]+\. ?\d+\. ?(?:\d+\.)? ?[A-ZČĆŽŠĐ].*")
LETTERED = re.compile(r"[abc]\) Ustanova za .*")
ITEM = re.compile(r"– |\d+\. |[abc]\) |[IVX]+\.? ?grupa|\d+,00 KM ")


def social(offline: bool) -> list[dict]:
    articles: list[dict] = []
    part, sections, lettered = "", [], ""
    for line in centre_lines(offline):
        heading = re.fullmatch(r"Član (\d+)\.", line)
        number = len(articles)
        if heading:
            if int(heading.group(1)) != number + 1:
                raise SystemExit(f"after čl. {number}: {line}")
            if number + 1 == 46:
                sections = sections[:1]   # the page lost the title 'II. 3. 4.' that stood here
            entry = {"article": f"čl. {number + 1}", "part": part}
            if sections:
                entry["section"] = " / ".join(sections + ([lettered] if lettered else []))
            articles.append(entry | {"paragraphs": []})
        elif PART.fullmatch(line):
            part, sections, lettered = line, [], ""
        elif SECTION.fullmatch(line):
            # 'II. 3.' opens a group, 'II. 3.1.' stands in it
            deeper = len(re.findall(r"\d+", line.split(maxsplit=1)[0] + re.match(r"[IVX]+\.[ \d.]*", line).group())) > 1
            sections, lettered = (sections[:1] if deeper else []) + [line], ""
        elif LETTERED.fullmatch(line) and number != 58:
            lettered = line
        else:
            body = articles[-1]["paragraphs"]
            if number == 46 and line.endswith(" Član"):
                line = line[:-5]          # the start of the lost line
            line = re.sub(r"^([IVX]+ grupa) ?(?=\d)", r"\1 ", line)
            last = body[-1].split("\n")[-1] if body else ""
            open_sentence = body and not re.search(r"[.:;]$", last) and (last.endswith(",") or not ITEM.match(last))
            if ITEM.match(line) and body and not open_sentence:
                body[-1] += "\n" + line
            elif body and (line[0].islower() or line[0] in "(“" or open_sentence):
                body[-1] += " " + line
            else:
                body.append(line)
    if len(articles) != 193:
        raise SystemExit(f"{len(articles)} articles")
    for number, starts in ITEMS.items():
        for start in starts:
            divide(articles[number - 1], start, "\n")
    for number, breaks in BREAKS.items():
        for start, _ in breaks:
            divide(articles[number - 1], start, None)
    return articles


def divide(article: dict, start: str, mark: str | None) -> None:
    """Begins a new line (mark) or a new paragraph (None) at the only place where the article prints ' ' + start."""
    where = [i for i, p in enumerate(article["paragraphs"]) for _ in re.findall(r"[ \n]" + re.escape(start), p)]
    if len(where) != 1:
        raise SystemExit(f"{article['article']}: {start!r} found {len(where)} times")
    i = where[0]
    before, after = re.split(r"[ \n](?=" + re.escape(start) + ")", article["paragraphs"][i])
    article["paragraphs"][i:i + 1] = [before + mark + after] if mark else [before, after]


# --- the veterans law ------------------------------------------------------------------------------------------------------

# The table of čl. 6, printed in two columns whose cells break over lines, row by row as on the page.
DECORATIONS = """Značka Zlatni ljiljan | Red hrvatskoga trolista
Orden slobode | Red bana Jelačića
Orden heroja oslobodilačkog rata | Red Nikole Šubića Zrinskog
Orden oslobođenja | Red kneza Domagoja, s ogrlicom
Orden zlatnog grba s mačevima | Red hrvatskoga pletera
Orden zlatnog ljiljana sa zlatnim vijencem | Velered kraljice Jelene, s lentom i Danicom
Orden zlatnog ljiljana sa srebrenim vijencem | Velered kralja Petra Krešimira IV, s lentom i Danicom
Medalja za hrabrost | Red hrvatskoga križa
Medalja pobjede | Red Zrinskog i Frankopana, sa srebrenim vijencem
Medalja otpora | Spomenica Domovinskog rata
Medalja za vojne zasluge | Spomenica Domovinske zahvalnosti
Policijska medalja za hrabrost | Medalja Oluja
Zlatna policijska značka – zvijezda | Medalja Ljeto
Srebrena policijska zvijezda | Medalja Maestral
Srebreni štit |"""
MASTHEAD = re.compile(r"SLUŽBENE NOVINE|SREDNJOBOSANSKOG KANTONA|Broj 7 – Stranica +\d+|27\. juna 2016\. godine|7 Godina XX\. .*")


def veterans(offline: bool) -> list[dict]:
    text = "\n".join(issue_pages(VETERANS, "7/16", offline))
    text = text[text.index("I. OSNOVNE ODREDBE"):text.index("I I I I I I I", text.index("Član 62."))]
    lines = [" ".join(line.split()) for line in text.split("\n")]
    articles: list[dict] = []
    part = section = ""
    title: list[str] = []     # a title being read: it ends at the next 'Član N.'
    for i, line in enumerate(lines):
        if not line or MASTHEAD.fullmatch(line):
            continue
        heading = re.fullmatch(r"Član (\d+)\.", line)
        if heading:
            if int(heading.group(1)) != len(articles) + 1:
                raise SystemExit(f"after čl. {len(articles)}: {line}")
            for name in re.split(r" (?=\d+\. Pravo)", " ".join(title)) if title else []:
                if re.match(r"[IVX]+\. ", name):
                    part, section = name, ""
                else:
                    section = name
            title = []
            entry = {"article": f"čl. {len(articles) + 1}", "part": part}
            articles.append(entry | ({"section": section} if section else {}) | {"paragraphs": []})
        elif title or re.match(r"[IVX]+\. [A-ZČĆŽŠĐ]{3}|\d+\. ?Pravo ", line):
            title.append(line)
        else:
            body = articles[-1]["paragraphs"]
            numbered = re.match(r"\((\d+)\) ", line)
            last = re.match(r"\((\d+)\) ", body[-1]) if body else None
            if not body or numbered and int(numbered.group(1)) == (int(last.group(1)) + 1 if last else 0):
                body.append(line)
            elif re.match(r"[a-z]\) ", line):
                body[-1] += "\n" + line
            else:
                body[-1] += ("" if re.search(r"\w-$", body[-1]) else " ") + line   # 'branilačko-' / 'invalidske'
    if len(articles) != 62:
        raise SystemExit(f"{len(articles)} articles")
    lead, table = articles[5]["paragraphs"][0].split(": ", 1)
    if sorted(re.findall(r"\w", table)) != sorted(re.findall(r"\w", DECORATIONS)):
        raise SystemExit("čl. 6: the table is not the one that was read")
    articles[5]["paragraphs"] = [lead + ":\n" + DECORATIONS.removesuffix(" |")]
    return articles


# --- both ------------------------------------------------------------------------------------------------------------------

def squeeze(text: str) -> str:
    return re.sub(r"[\W_]", "", text)


def check_insertions(slug: str, edits: list[dict], offline: bool) -> None:
    """Every text an edit writes is in the pages of the amending law it names."""
    printed = {issue: squeeze(re.sub(r"Broj 9 +─ stranica 3386 SLUŽBENE NOVINE SREDNJOBOSANSKOG KANTONA 10\. oktobra 2022\. godine", "",
                                     " ".join(issue_pages(slug, issue, offline)))) for issue in {e["by"].split()[0] for e in edits}}
    for edit in edits:
        if edit["op"] == "replace":
            old, new = (re.findall(r"\w+|\W", edit[k]) for k in ("old", "new"))
            pieces = ["".join(new[c:d]) for op, _, _, c, d in
                      difflib.SequenceMatcher(None, old, new, autojunk=False).get_opcodes() if op in ("insert", "replace")]
        else:
            article = edit.get("article")
            own = article if isinstance(article, dict) else edit
            pieces = [edit.get("text", ""), own.get("heading", "")] + own.get("paragraphs", [])
        for line in "\n".join(pieces).split("\n"):
            if line != "(brisano)" and squeeze(line) not in printed[edit["by"].split()[0]]:
                raise SystemExit(f"{edit['by']}: not in the issue: {line[:90]!r}")


def write(slug: str, articles: list[dict], log: list[str]) -> None:
    base = ROOT / "corpus" / JURISDICTION / slug
    old = json.loads((base / "meta.json").read_text(encoding="utf8")) if (base / "meta.json").exists() else {}
    urls = ([CENTRE] if slug == SOCIAL else []) + [url for url, _, _ in ISSUES[slug].values()]
    meta = {"title": META[slug]["title"], "jurisdiction": JURISDICTION, "rank": "law", "gazette": META[slug]["gazette"],
            "source_urls": urls, "fetched_at": old.get("fetched_at") or dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": len(articles),
            "notes": META[slug]["notes"] + ["Edits applied: " + "; ".join(log) + "."]}
    meta |= {key: old[key] for key in ("norms_partial", "validity") if key in old}
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (base / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{JURISDICTION}/{slug}: {len(articles)} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/ only")
    args = parser.parse_args()
    for slug, build in ((SOCIAL, social), (VETERANS, veterans)):
        articles = build(args.offline)
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        check_insertions(slug, edits, args.offline)
        log = amend.apply(articles, edits)
        write(slug, articles, log)
    return 0


if __name__ == "__main__":
    sys.exit(main())
