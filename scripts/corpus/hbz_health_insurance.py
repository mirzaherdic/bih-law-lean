#!/usr/bin/env python3
"""Ingests the health insurance law of Kanton 10, its ministry's pharmacy rulebooks, and the rulebook on the free choice of a
doctor of Hercegovačko-neretvanska županija (MH-3103).

  python3 scripts/corpus/hbz_health_insurance.py [--offline] [--only SLUG] [--dump]

Kanton 10: gazette pages on the ministry's page, all with the gazette's own text layer (pdf_text.page_lines). A line set in
from the column's edge starts a paragraph or a list item, "(1)" a numbered paragraph; every other line continues the one before.
Paragraphs and items the gazette sets flush are named in "flush" (each read on the page); --dump lists every other flush
line that opens with a capital or a label after a stop, so that none is missed. Every letter and digit is compared with the
pages (check_words); hyphens at line ends as in hbz_employment.py. 2/19 is applied to 11/17 by amend.py.
Hercegovačko-neretvanska županija: a scan, transcribed by hand (scripts/corpus/transcribed/).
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
import hbz_employment as hbz  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zdk_health  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from hbz_health_insurance_notes import NOTES  # noqa: E402

PAGE = "https://www.vladahbz.com/ministarstvo-rada-zdravstva-socijalne-skrbi-i-prognanih/propisi-ministarstva/"
BASE = "https://www.vladahbz.com/sadrzaj/dokumenti/"
MINISTRY = BASE + "ministarstvo-rada-zdravstva-socijalne-skrbi-i-prognanih/"
FILES = {
    "12/05": {"url": MINISTRY + "ZAKON%20O%20ZDRAVSTVEN%20OSIGURANJU%20HBz.pdf", "date": "2005-12-30",
              "dated_by": "the running header, 'Broj 12' and '30. prosinca 2005.'",
              "sha256": "532149226734ecd1580599c490a821949e788e3a23f463935c5b85f095f64820"},
    "11/17": {"url": MINISTRY + "Pravilnik%20o%20ljekarnama%20%C5%BEupanijski%20N.N.%2011-17-1.pdf", "date": "2017-10-26",
              "dated_by": "the running header, 'Broj 11' and '26. listopada 2017.'",
              "sha256": "fc52d8639cd1cd5788b3abe23daef032041c394dbcfa796217200916943db669"},
    "2/19": {"url": MINISTRY + "2019/Pravilnik%20o%20izmjenama%20pravilnika%20za%20ljekarne%202-19.pdf", "date": "2019-03-04",
             "dated_by": "the running header, 'Broj 2' and '04. ožujka 2019.'",
             "sha256": "16bff484ca28a78852d126701451c7ffe981257e2793a6ae632d09674f98020a"},
    "8/17": {"url": BASE + "ministarstvo-znanosti-prosvjete-kulture-i-sporta/2017/Pravilnik_o_po%C4%8Detku_zavr%C5%A1etku_i_"
                    "rasporedu_radnog_vremena_u_ljekarnama.pdf", "date": "2017-09-04",
             "dated_by": "the running header, 'Broj 8' and '4. rujna 2017.'",
             "sha256": "af03688c0a83e13d85bb0065538fbb8397b76f6e4b16e6fd77299ac6b2ec52d8"},
    "6/14": {"url": MINISTRY + "Pravilnik%20o%20Registru%20verificiranih%20ljekarni%206-14.pdf", "date": "2014-05-19",
             "dated_by": "the running header, 'Broj 6' and '19. svibnja 2014.'",
             "sha256": "6a8988722be589dbca96f0cce9e547aeb02a92b5d5801b5bfa515d88632c9517"},
    "10/18": {"url": "https://www.zzo.ba/assets/media/pravilnik-o-izboru-lijecnika.pdf", "date": "2018-12-28",
              "dated_by": "the running header, 'Broj 10' and '28. prosinac, 2018.'",
              "sha256": "ff3387ad6e0c215afd981aae6ae63f22f8587776095aeb76b59c4d1cd78cdbe3"},
}
ACTS = {
    "zakon-o-zdravstvenom-osiguranju": {
        "title": "Zakon o zdravstvenom osiguranju", "rank": "law", "base": "12/05", "title_end": "OSIGURANJU", "expected": 105,
        "by_position": True, "divisions": ["dvostu-panjsko", "je-morala", "kaze-ta,"],
        # paragraphs and items set flush; and text between the items of a list, kept in the list's paragraph
        "flush": [
            ("5", "Obim prava iz obveznog"), ("13", "Odredba stavka 1. ovog"), ("16", "20. vrhunski"), ("25", "1. učenici i studenti"),
            ("36", "Naknada plaće pripada osiguraniku samo"), ("41", "Naknada plaće iznosi 100"), ("58", "Osigurana osoba bira"),
            ("58", "Provedbene propise o načinu"), ("69", "Rokovi zastare"), ("71", "Sredstva iz stavka 1. ovog članka vode"),
            ("77", "Pravo korištenja zdravstvene"), ("78", "Naplata doprinosa zastarijeva"), ("85", "- obavlja poslove izrade")],
        "inside": [("18", "Supružnik mlađi od 40"), ("18", "Supružnik koji je u vrijeme"), ("77", "Žalba na rješenje")]},
    "pravilnik-o-blizim-kriterijima-za-osnivanje-ljekarne-kao-zdravstvene-ustanove": {
        "title": "Pravilnik o bližim kriterijima za osnivanje ljekarne kao zdravstvene ustanove u primarnoj zdravstvenoj zaštiti u "
                 "Hercegbosanskoj županiji",
        "base": "11/17", "title_end": "zdravstvenoj zaštiti u Hercegbosanskoj županiji", "expected": 16,
        "amendments": {"2/19": {"title_end": "Hercegbosanskoj županiji"}}, "flush": [], "inside": []},
    "pravilnik-o-pocetku-zavrsetku-i-rasporedu-radnog-vremena-u-ljekarnama": {
        "title": "Pravilnik o početku, završetku i rasporedu radnog vremena u ljekarnama", "base": "8/17",
        "title_end": "LJEKARNAMA", "expected": 10, "flush": [], "inside": []},
    "pravilnik-o-sadrzaju-i-nacinu-vodjenja-registra-verificiranih-ljekarni": {
        "title": "Pravilnik o sadržaju i načinu vođenja registra verificiranih ljekarni zdravstvenih ustanova i ljekarni u privatnoj "
                 "praksi za područje Hercegbosanske županije",
        "base": "6/14", "title_end": "županije", "expected": 6, "by_position": True,
        "flush": [("2", "Obrazac za unošenje")], "inside": [],
        "form": "canton-10-registar-verificiranih-ljekarni-prilog-1-6-14.txt"},
    "pravilnik-o-nacinu-ostvarivanja-prava-na-slobodan-izbor-doktora-medicine-i-doktora-stomatologije": {
        "jurisdiction": "canton-hercegovacko-neretvanski",
        "title": "Pravilnik o načinu ostvarivanja prava na slobodan izbor doktora medicine i doktora stomatologije primarne zdravstvene "
                 "zaštite u Hercegovačko-neretvanskoj županiji - kantonu",
        "base": "10/18", "expected": 12, "page": "https://www.zzo.ba/hr/dokumenti/pravilnici",
        "transcribed": "canton-hercegovacko-neretvanski-pravilnik-o-slobodnom-izboru-doktora-10-18.txt"},
}
GAZETTES = {"canton-10": hbz.GAZETTE_NAME, "canton-hercegovacko-neretvanski": "Narodne novine Hercegovačko-neretvanske županije"}
ARTICLE = re.compile(r"^Članak (\d+)\.$")
PART = re.compile(r"^[IVX]+\.?(?: ?[-–])? (?=[A-ZČĆŽŠĐ]{2})")
SECTION = re.compile(r"^\d\. [A-ZČĆŽŠĐ]{2}")
SUBSECTION = re.compile(r"^[a-z]\) [A-ZČĆŽŠĐ]")
NUMBERED = re.compile(r"^\(\d+\)")
ITEM = re.compile(r"^(?:\d{1,2}[.)] |[a-zčćžšđ]\) |[-–•] ?(?=\S))")
HEADER = re.compile(r"NARODNE NOVINE|^HERCEGBOSANSKE ŽUPANIJE$|^Str\. \d+|^\d+\. rujna 2017\.$")
letters = lambda text: re.sub(r"[\W_]+", "", text)  # noqa: E731


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    raw = usk.fetch(FILES[number]["url"], folder / "raw" / f"NN-{number.replace('/', '-')}.pdf", offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != FILES[number]["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {FILES[number]['sha256']}")
    return raw


def act_lines(raw: bytes, title_end: str) -> tuple[list, list]:
    """The pages, and the lines (text, bold, indent) from the act's title to its signature block, left column first."""
    pages = pdf_text.page_lines(raw, skip_white=True)
    out = []
    for _, _, lines in pages:
        lines = [line for line in lines if line.text.strip() and not (line.y > 759 and HEADER.search(line.text))]
        for right in (False, True):
            column = [line for line in lines if (line.x0 >= 300) == right]
            if column:
                edge = min(line.x0 for line in column)
                out += [(hbz.squeeze(line.text), "Bold" in line.font_start, line.x0 - edge) for line in column]
    start = next(i for i, (text, bold, _) in enumerate(out) if bold and text == title_end) + 1
    end = next(i for i in range(start, len(out)) if out[i][0] == "Bosna i Hercegovina")
    return pages, out[start:end]


def parse(lines: list, act: dict) -> tuple[list[dict], list, list[str]]:
    articles, hyphens, doubtful, current, state = [], [], [], None, None
    titles = {"part": "", "section": "", "subsection": ""}
    for text, bold, indent in lines:
        article = ARTICLE.match(text) if bold else None
        if article:
            section = " / ".join(t for t in (titles["section"], titles["subsection"]) if t)
            current = {"article": f"čl. {article[1]}", "part": titles["part"], "section": section, "heading": "", "paragraphs": []}
            articles.append(current)
            state = "heading"
        elif bold and PART.match(text):
            titles, state = {"part": text, "section": "", "subsection": ""}, "part"
        elif bold and SECTION.match(text):
            titles.update(section=text, subsection="")
            state = "section"
        elif bold and SUBSECTION.match(text):
            titles["subsection"], state = text, "subsection"
        elif bold and state in titles:
            titles[state] = hbz.join(titles[state], text, hyphens)
        elif bold and state == "heading":
            current["heading"] = hbz.join(current["heading"], text, hyphens) if current["heading"] else text
        elif bold or current is None:
            raise SystemExit(f"{act['title']}: title line {text!r}")
        else:
            state, paragraphs, inset = None, current["paragraphs"], 5 < indent < 25
            flush = any(text.startswith(t) for a, t in act["flush"] if a == current["article"][4:])
            inside = any(text.startswith(t) for a, t in act["inside"] if a == current["article"][4:])
            item = ITEM.match(text) and (inset or flush or text[0] == "•")
            if not paragraphs or NUMBERED.match(text) or (inset or flush) and not item and not inside:
                paragraphs.append(text)
            elif item or inside:
                paragraphs[-1] += "\n" + text
            else:
                before = paragraphs[-1]
                if re.search(r"[.:;,]$", before) and re.match(r"[A-ZČĆŽŠĐ]|\d+[.)] |[-–•]|[a-z]\) ", text):
                    doubtful.append(f"{current['article']}: {before[-40:]!r} | {text!r}")
                head, _, last = before.rpartition("\n")
                paragraphs[-1] = (head + "\n" if head else "") + hbz.join(last, text, hyphens)
    for a in articles:
        for key in ("part", "section", "heading"):
            if not a[key]:
                del a[key]
    return articles, hyphens, doubtful


def check_words(lines: list, articles: list[dict], title: str) -> None:
    """Every letter and digit of the act's lines is in the articles, in the same order."""
    built, seen = "", {"part": "", "section": ""}
    for a in articles:
        if a.get("part", "") != seen["part"]:
            seen = {"part": a.get("part", ""), "section": ""}
            built += seen["part"]
        old, new = seen["section"].split(" / "), a.get("section", "").split(" / ")
        if old != new:
            built += "".join(new if old[0] != new[0] else new[1:])
            seen["section"] = a.get("section", "")
        built += "Članak" + a["article"][4:] + a.get("heading", "") + "".join(a["paragraphs"])
    if letters("".join(text for text, _, _ in lines)) != letters(built):
        raise SystemExit(f"{title}: text differs from the pages")


def transcribed(name: str) -> list[dict]:
    articles = []
    for line in (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines():
        article = ARTICLE.match(line)
        if line.startswith(("#", "===")):
            continue
        if article:
            articles.append({"article": f"čl. {article[1]}", "heading": "", "paragraphs": []})
        elif line.startswith("Prilog "):
            articles.append({"article": line, "heading": "", "paragraphs": []})
        elif not articles[-1]["heading"]:
            articles[-1]["heading"] = line
        elif re.match(r"^(?:[a-z]\)|\[…\]) ", line):
            articles[-1]["paragraphs"][-1] += "\n" + line
        else:
            articles[-1]["paragraphs"].append(line)
    return articles


def amending_text(number: str, spec: dict, raw: bytes) -> str:
    pages, lines = act_lines(raw, spec["title_end"])
    text, hyphens = "", []
    for line, _, _ in lines:
        text = hbz.join(text, line, hyphens) if text else line
    words = hbz.hbz.combined_words(zdk_health.inline_words(pages), hyphens)
    return zdk_health.dehyphenate([text], hyphens, words, {"title": number, **spec})[0][0]


def build(slug: str, offline: bool, dump: bool) -> None:
    act = ACTS[slug]
    jurisdiction = act.get("jurisdiction", "canton-10")
    folder = ROOT / "corpus" / jurisdiction / slug
    raw = fetch(act["base"], folder, offline)
    if "transcribed" in act:
        articles = transcribed(act["transcribed"])
        read, doubtful = f"Text from the transcription scripts/corpus/transcribed/{act['transcribed']}.", []
    else:
        pages, lines = act_lines(raw, act["title_end"])
        articles, hyphens, doubtful = parse(lines, act)
        check_words(lines, articles, act["title"])
        articles, divisions, compounds = hbz.dehyphenated(articles, hyphens, zdk_health.inline_words(pages), act)
        read = (f"Text of {act['base']} as extracted, every letter and digit compared with the pages; {len(divisions)} words divided "
                f"at line ends joined, compounds kept: {', '.join(compounds) or 'none'}.")
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, act["expected"] + 1)]:
        raise SystemExit(f"{act['title']}: articles {[a['article'] for a in articles]}")
    if "form" in act:
        articles += transcribed(act["form"])
        read += f" The form is printed as an image: transcribed by hand (scripts/corpus/transcribed/{act['form']})."
    if dump:
        for a in articles:
            print(f"\n## {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
            print("\n".join("¶ " + p for p in a["paragraphs"]))
        print("\n".join(["\nFlush lines to read:", *doubtful]))
        return
    log = []
    if act.get("amendments"):
        texts = {n: amending_text(n, spec, fetch(n, folder, offline)) for n, spec in act["amendments"].items()}
        edits = json.loads((HERE / "amendments" / f"{jurisdiction}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    numbers = [act["base"], *act.get("amendments", {})]
    base, page = FILES[act["base"]], act.get("page", PAGE)
    meta = {
        "title": act["title"], "jurisdiction": jurisdiction, "rank": act.get("rank", "bylaw"),
        "gazette": f"{GAZETTES[jurisdiction]} " + ", ".join(numbers),
        "published": {"issue": act["base"], "date": base["date"], "source": f"{page} ({base['dated_by']})"},
        "source_urls": [FILES[n]["url"] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        **({"paragraphs_by_position": True} if act.get("by_position") else {}),
        "notes": NOTES[slug] + [
            f"Source: {page}: " + "; ".join(f"{n} of {FILES[n]['date']} (SHA-256 {FILES[n]['sha256'][:12]}…)" for n in numbers)
            + f". {read} Recipe: scripts/corpus/hbz_health_insurance.py.",
            *([f"Edits applied ({len(log)}): " + "; ".join(log) + "."] if log else [])],
    }
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles; {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", action="store_true")
    args = parser.parse_args()
    for slug in ([args.only] if args.only else ACTS):
        build(slug, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
