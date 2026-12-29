#!/usr/bin/env python3
"""Ingests five RS laws the RS criminal code leans on (MH-2834): protection from domestic violence, cultural property, nature
protection, weapons and ammunition, and hunting.

  python3 scripts/corpus/rs_protection_weapons_hunting.py [--offline] [--compare] [SLUG ...]

All five are read from pages of the Službeni glasnik RS that official bodies (the Ministry of Interior, the Institute for the
Protection of Cultural, Historical and Natural Heritage) or, for 63/24 and 67/26, the hunters' site lovcirs.com post. No official
consolidated text exists for the two amended laws: scripts/corpus/amendments/rs-<slug>.json is applied to the first text, and every
inserted text is looked up in its amending law. Pages whose letters are drawings are read by outline_text.py (26/16) or transcribed from
renderings (transcribed/rs-<slug>-<issue>.txt). --compare prints the word differences from a second copy (nature, hunting).
Notes: rs_protection_notes.py.
"""
import argparse
import contextlib
import datetime as dt
import difflib
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import outline_text  # noqa: E402
import pdf_text  # noqa: E402
import rs_education  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402
from rs_education_witnesses import glyph_names_fixed  # noqa: E402
from rs_protection_notes import NOTES  # noqa: E402

rs_education.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
MUP = "https://web.archive.org/web/{}id_/https://mup.vladars.net/zakoni/rs_cir/{}"
LISTS = "act list of Službeni glasnik Republike Srpske {} on online.slglasnik.org (gazette_toc.py, MH-2834)"
ACTS = {
    "zakon-o-zastiti-od-nasilja-u-porodici": {
        "title": "Закон о заштити од насиља у породици", "start": "О ЗАШТИТИ ОД НАСИЉА У ПОРОДИЦИ", "end": "Број: 01-1481/12",
        # word gaps the text layer of the page has wrong
        "fixes": [("ако на - длежни", "ако надлежни", 1), ("или по - дручја", "или подручја", 1), ("вријед ности", "вриједности", 1),
                  ("локалне само управе", "локалне самоуправе", 1), ("обавијестинадлежнисудицентарзасоцијалнирад", "обавијести надлежни суд и центар за социјални рад", 1),
                  ("ПословникоморадуСавјета", "Пословником о раду Савјета", 1)],
        "gazette": "102/12, 108/13, 82/15, 84/19", "articles": 55,
        "published": {"issue": "102/12", "date": "2012-11-05", "source": "masthead of the gazette page: 'Понедјељак, 5. новембар 2012. године'"},
        "base": {"act": "102/12", "file": "102-12.pdf", "url": "n102-12"},
        "amendments": [
            {"act": "108/13", "file": "108-13.pdf", "url": "n108-13", "glyphs": True,
             "start": "О ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О", "first": "У Закону о заштити од насиља у породици", "end": "Број: 01-2418/13"},
            {"act": "82/15", "file": "82-15.pdf", "url": "n82-15", "transcribed": True},
            {"act": "84/19", "file": "84-19.pdf", "url": "n84-19", "first": "У Закону о заштити од насиља у породици", "end": "Број: 02/1-021-931/19"}],
    },
    "zakon-o-kulturnim-dobrima": {
        "title": "Закон о културним добрима", "start": "О КУЛТУРНИМ ДОБРИМА", "end": "Број: 02/1-021-407/22", "gazette": "38/22", "articles": 106,
        "published": {"issue": "38/22", "date": "2022-04-29", "source": LISTS.format("38/2022")},
        "base": {"act": "38/22", "file": "38-22.pdf", "url": "kult38-22"},
        "fixes": [("и/ или", "и/или", 1), ("ГЛАВА ХII\n", "ГЛАВА XII\n", 1), ("ГЛАВА ХI\n", "ГЛАВА XI\n", 1), ("ГЛАВА Х\n", "ГЛАВА X\n", 1)],
    },
    "zakon-o-zastiti-prirode": {
        "title": "Закон о заштити природе", "start": "О ЗАШТИТИ ПРИРОДЕ", "end": "Број: 02/1-021-577/24", "gazette": "49/24", "articles": 116,
        "published": {"issue": "49/24", "date": "2024-06-11", "source": LISTS.format("49/2024")},
        "base": {"act": "49/24", "file": "49-24.pdf", "url": "prir49-24"},
        "second": {"file": "bih234730.pdf", "url": "fao-prir"},
        "fixes": [("П р о глашавање", "Проглашавање", 1), ("здравствено- рекреативних", "здравствено-рекреативних", 1)],
    },
    "zakon-o-oruzju-i-municiji": {
        "title": "Закон о оружју и муницији", "start": "О ОРУЖЈУ И МУНИЦИЈИ", "end": "Број : 02/1-021-314/16",
        "gazette": "26/16, 18/17, 31/18, 58/19, 86/24 (odluka Ustavnog suda), 62/25, 67/26", "articles": 85,
        "published": {"issue": "26/16", "date": "2016-04-04", "source": LISTS.format("26/2016")},
        "base": {"act": "26/16", "file": "26-16.pdf", "url": "w26-16", "outline": "rs-zakon-o-oruzju-i-municiji-26-16.json"},
        "amendments": [
            {"act": "18/17", "file": "18-17.pdf", "url": "w18-17", "transcribed": True},
            {"act": "31/18", "file": "31-18.pdf", "url": "w31-18", "transcribed": True},
            {"act": "58/19", "file": "58-19.pdf", "url": "w58-19", "first": "У Закону о оружју и муницији", "end": "Број: 02/1-021-642/19"},
            {"act": "62/25", "file": "62-25.zip", "url": "wz1", "transcribed": True},
            {"act": "67/26", "file": "67-26.pdf", "url": "w67-26", "first": "У Закону о оружју и муницији", "end": "Број: 02/1-021-927/26"}],
        "court": ["http://www.ustavnisud.org/database/pdf/U-80_23.pdf"],
        # word gaps the outline reader misjudges, and a Cyrillic 'с' in 'cm' (checked on renderings)
        "fixes": [("става 6. овогчлана", "става 6. овог члана", 1), ("дау року од 15 данапријави", "да у року од 15 дана пријави", 1),
                  ("идржање муниције зато оружје", "и држање муниције за то оружје", 1), ("став 3 . т. 3)", "став 3. т. 3)", 1),
                  ("категорије ЦиД", "категорије Ц и Д", 1), ("оружја Б,ЦиД категорије", "оружја Б, Ц и Д категорије", 1), (" сm", " cm", 6), ("101 librе", "101 libre", 2)],
    },
    "zakon-o-lovstvu": {
        "title": "Закон о ловству", "start": "О ЛОВСТВУ", "end": "Број: 02/1-021-775/24", "gazette": "63/24", "articles": 90,
        "published": {"issue": "63/24", "date": "2024-07-16", "source": LISTS.format("63/2024")},
        "base": {"act": "63/24", "file": "63-24.pdf", "url": "lov63-24"},
        "second": {"file": "bih234729.pdf", "url": "fao-lov"},
        # a hyphen lost at a line end, spaces before a mark, Cyrillic letters in the Latin names
        "fixes": [("спортскорекреацион", "спортско-рекреацион", 2), ("имовини .", "имовини.", 1), ("став 9 )", "став 9)", 1), ("(СIС)", "(CIC)", 2), ("аurеus", "aureus", 1)],
    },
}
URLS = {
    "n102-12": MUP.format("20170206195457", "ZAKON%20O%20ZASTITI%20OD%20NASILJA%20U%20PORODICI%20(Sluzbeni%20glasnik%20RS,%20broj:%20102.12).pdf"),
    "n108-13": MUP.format("20221202060953", "ZAKON%20O%20IZMJENAMA%20I%20DOPUNAMA%20ZAKONA%20O%20ZASTITI%20OD%20NASILJA%20U%20PORODICI%20(Sluzbeni%20glasnik%20RS,%20broj%20108.13).pdf"),
    "n82-15": MUP.format("20160529164130", "ZAKON%20O%20IZMJENAMA%20I%20DOPUNAMA%20ZAKONA%20O%20ZASTITI%20OD%20NASILJA%20U%20PORODICI%20(Sluzbeni%20glasnik%20RS,%20broj%2082.15).pdf"),
    "n84-19": MUP.format("20210425234322", "ZAKON%20O%20IZMJENAMA%20I%20DOPUNAMA%20ZAKONA%20O%20ZASTITI%20OD%20NASILJA%20U%20PORODICI%20(Sluzbeni%20glasnik%20RS,%20broj%2084.19).pdf"),
    "w26-16": MUP.format("20210426053611", "ZAKON%20O%20ORUZJU%20I%20MUNICIJI%20(Sluzbeni%20Glasnik%20RS,%20broj%2026.16).pdf"),
    "w18-17": MUP.format("20210426053646", "ZAKON%20O%20IZMJENAMA%20ZAKONA%20O%20ORUZJU%20I%20MUNICIJI%20(Sluzbeni%20Glasnik%20RS,%20broj%2018.17).pdf"),
    "w31-18": MUP.format("20210426002740", "ZAKON%20O%20IZMJENAMA%20ZAKONA%20O%20ORUZJU%20I%20MUNICIJI%20(Sluzbeni%20Glasnik%20RS,%20broj%2031.18).pdf"),
    "w58-19": MUP.format("20190921032307", "ZAKON%20O%20IZMJENAMA%20I%20DOPUNAMA%20ZAKONA%20O%20ORUZJU%20I%20MUNICIJI%20(Sluzbeni%20Glasnik%20RS,%20broj%2058.19).pdf"),
    "wz1": "https://web.archive.org/web/20251229100640id_/https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/"
           "usvojeni_zakoni/zakon_o_izmjeni_zakona_o_oruzju_i_municiji_ci.zip",
    "w67-26": "https://lovcirs.com/wp-content/uploads/2026/08/Zakon-o-oruzju-i-municiji-izmjene-67-26.pdf",
    "kult38-22": "https://nasljedje.org/wp-content/uploads/2022/05/zakon_o_kulturnim_dobrima.pdf",
    "prir49-24": "https://nasljedje.org/wp-content/uploads/2024/06/Zakon_o_zastiti_prirode_49_24.pdf",
    "fao-prir": "https://faolex.fao.org/docs/pdf/bih234730.pdf",
    "lov63-24": "https://lovcirs.com/wp-content/uploads/2024/07/Zakon-o-lovstvu_63-24.pdf",
    "fao-lov": "https://faolex.fao.org/docs/pdf/bih234729.pdf",
}
HEADING = re.compile(r"Члан (\d+[а-я]?)\.$")
ITEM = re.compile(r"(\d+|[а-шђјљњћџ]|a)\) |\d+\. |- ")
SUBITEM = re.compile(r"\d+\. |- ")
MASTHEAD = re.compile(r"ЈУ Службени гласник Републике Српске, Бања Лука|СЛУЖБЕНИ ГЛАСНИК$|РЕПУБЛИКЕ СРПСКЕ Језик$|српског народа$|sgrs\.|www\.|"
                      r"(Понедјељак|Уторак|Сриједа|Четвртак|Петак), \d+\. \w+ \d{4}\. године$|БАЊА ЛУКА$|Број \d+ Год\. |Жиро рачуни: |"
                      r"Бања Лука 562-|\d+ СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број|\d+\.\d+\.\d{4}\. СЛУЖБЕНИ ГЛАСНИК|\d{3,4}$")
SECTION = re.compile(r"(\d+(?:\.\d+)*)\. ")
CUT_REFERENCE = re.compile(r"(\b(бр|ст|чл|т|подт)\.|\bставом|\(члан| до|\bт\. [^(]*\d\),)$")


def clean(lines: list[str]) -> list[str]:
    """The lines without the masthead, with the paragraphs a column or page end cut in two joined again."""
    out: list[str] = []
    for line in lines:
        line = rs_education.lookalikes(re.sub(r"ﬁ ?", "fi", re.sub(r"\s+", " ", line)).strip())[0]
        line = re.sub(r"^a\) ", "а) ", re.sub(r"(?<= )[oa](?= [\u0400-\u04ff])", lambda m: {"o": "о", "a": "а"}[m[0]], line)).replace(" je:", " је:")
        if not line or MASTHEAD.match(line):
            continue
        last = out[-1] if out else ""
        digit = line[0].isdigit()
        if last and not HEADING.match(last) and not HEADING.match(line):
            if last.endswith("-") and line[0].islower() and not ITEM.match(line):
                out[-1] = last[:-1] + line
                continue
            if ((line[0].islower() and not re.match(r"([а-шђјљњћџ]|a)\) ", line)) or (line.startswith("– ") and last[-1] not in ".,;:")
                    or (digit and CUT_REFERENCE.search(last)) or last.endswith("даљем тексту:")
                    or (line[0] == "“" and re.search(r"(ријеч|ријечи|ријечима|бројем|ријечју):$", last)) or last.endswith("као:")
                    and not digit):
                out[-1] = last + " " + line
                continue
        out.append(line)
    return out


def read(source: dict, slug: str, offline: bool) -> list[str]:
    raw = rs_education.fetch({"slug": slug}, {"file": source["file"], "url": URLS[source["url"]]}, offline)
    if source.get("transcribed"):
        path = HERE / "transcribed" / f"rs-{slug}-{source['act'].replace('/', '-')}.txt"
        return [x for x in path.read_text(encoding="utf8").splitlines() if x and x[0] not in "#="]
    with contextlib.redirect_stderr(io.StringIO()):
        if source.get("outline"):
            return outline_text.checked_lines(raw, HERE / "outline_glyphs" / source["outline"])
        lines = pdf_text.pdf_lines(glyph_names_fixed(raw) if source.get("glyphs") else raw)
    # glyph_names_fixed() reads the glyph of 'џ' in this font as 'ў'
    return [x.replace("ў", "џ") for x in lines] if source.get("glyphs") else lines


def between(lines: list[str], start, end: str) -> list[str]:
    first = next(i for i, x in enumerate(lines) if start(x))
    last = next(i for i, x in enumerate(lines) if i > first and end in x)
    tail = lines[last].split(end)[0].strip()
    return lines[first:last] + ([tail] if tail else [])


def amending_text(source: dict, slug: str, offline: bool) -> list[str]:
    lines = clean(read(source, slug, offline))
    return lines if source.get("transcribed") else between(lines, lambda x: x.startswith(source["first"]), source["end"])


def split(lines: list[str]) -> list[dict]:
    """The articles; the titles are the lines before a heading back to the last line that ends like a sentence."""
    heads = [i for i, x in enumerate(lines) if HEADING.match(x)]
    articles: list[dict] = []
    part, sections = "", {}
    previous_end = 0
    for k, head in enumerate(heads):
        begin = head
        while begin > previous_end and not re.search(r"[.,;:]$", lines[begin - 1]) and not HEADING.match(lines[begin - 1]):
            begin -= 1
        if articles:
            articles[-1]["lines"] = lines[heads[k - 1] + 1:begin]
        heading, after_part = "", False
        for title in lines[begin:head]:
            level = SECTION.match(title)
            if re.match(r"(ГЛАВА|ГАВА) [IVXХ]+$|[IVX]+ - ", title):
                part, sections, after_part = title, {}, True
            elif after_part and title.upper() == title and not level:
                part += (" " if " - " in part else " - ") + title
            elif level:
                depth = level.group(1).count(".")
                sections = {n: t for n, t in sections.items() if n < depth} | {depth: title}
            elif heading or title:
                heading = (heading + " " + title).strip()
        entry = {"article": "čl. " + HEADING.match(lines[head]).group(1)}
        if part:
            entry["part"] = part
        if sections:
            entry["section"] = " / ".join(sections[n] for n in sorted(sections))
        if heading:
            entry["heading"] = heading
        articles.append(entry)
        previous_end = head + 1
    articles[-1]["lines"] = lines[heads[-1] + 1:]
    for article in articles:
        article["paragraphs"] = paragraphs(article.pop("lines"))
    return articles


def paragraphs(lines: list[str]) -> list[str]:
    out: list[str] = []
    for line in lines:
        if out and ITEM.match(line):
            out[-1] += "\n" + line
        else:
            out.append(line)
    return out


def check(articles: list[dict], slug: str) -> None:
    """Paragraphs '(1)', '(2)' … and items '1)', '2)' … run without a gap; every line ends like a sentence or an item."""
    problems = []
    for article in articles:
        numbers = [re.match(r"\((\d+)\) ", p) for p in article["paragraphs"]]
        if (len(numbers) > 1 or numbers[0]) and [m and int(m.group(1)) for m in numbers] != list(range(1, len(numbers) + 1)):
            problems.append(f"{article['article']}: paragraphs {[p[:25] for p in article['paragraphs']]}")
        for paragraph in article["paragraphs"]:
            items = [int(n) for n in re.findall(r"^(\d+)\) ", paragraph, flags=re.M)]
            if items != list(range(1, len(items) + 1)):
                problems.append(f"{article['article']}: items {items}")
            expected = 1
            for line in paragraph.split("\n"):
                sub = re.match(r"(\d+)\. ", line)
                if sub and int(sub.group(1)) != expected:
                    problems.append(f"{article['article']}: item {line[:50]!r}, not {expected}.")
                expected = expected + 1 if sub else (expected if line.startswith("- ") else 1)
                if not re.search(r"([.,;:]| и| и/или)$", line):
                    problems.append(f"{article['article']}: ends {line[-50:]!r}")
    sequence = check_sequence(articles)
    if sequence:
        raise SystemExit(f"{slug}: irregular article sequence:\n  " + "\n  ".join(sequence))
    for problem in problems:
        print(f"  {slug} {problem}")


def words(text: str) -> list[str]:
    return re.findall(r"\w+|[^\w\s]", text.replace("ﬁ ", "fi").replace("ﬁ", "fi"))


def compare(articles: list[dict], second: list[str]) -> None:
    ours = words(" ".join(x for a in articles for x in [f"Члан {a['article'][4:]}."] + a["paragraphs"]))
    theirs = words(" ".join(second))
    for tag, a, b, c, d in difflib.SequenceMatcher(None, ours, theirs, autojunk=False).get_opcodes():
        if tag != "equal":
            print(f"  … {' '.join(ours[max(0, a - 4):a])} [{' '.join(ours[a:b])}] / [{' '.join(theirs[c:d])[:200]}]")


def build(slug: str, offline: bool, with_second: bool) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / "rs" / slug
    base = clean(read(act["base"], slug, offline))
    first = next(i for i, x in enumerate(base) if x in ("ЗАКОН", "3 АКоН") and base[i + 1].startswith(act["start"]))
    lines = between(base[first + 1:], lambda x: x.startswith(act["start"]), act["end"])[1:]
    text = "\n".join(lines)
    for old, new, count in act.get("fixes", []):
        if text.count(old) != count:
            raise SystemExit(f"{slug}: {old!r} found {text.count(old)} times, not {count}")
        text = text.replace(old, new)
    articles = split(text.split("\n"))
    check(articles, slug + " (first text)")
    log = []
    if act.get("amendments"):
        texts = {a["act"]: "\n".join(amending_text(a, slug, offline)) for a in act["amendments"]}
        edits = json.loads((HERE / "amendments" / f"rs-{slug}.json").read_text(encoding="utf8"))
        problems = rs_education.check_insertions(edits, {k: [t] for k, t in texts.items()} | {"86/24": [""]}, strict=texts, gazette_only=frozenset(texts))
        if problems:
            raise SystemExit("inserted text not found in the amending laws:\n  " + "\n  ".join(problems))
        try:
            log = amend.apply(articles, edits)
        except amend.EditError as error:
            raise SystemExit(f"{slug}: {error}")
        check(articles, slug)
    if act.get("second") and with_second:
        compare(articles, clean(read(act["second"], slug, offline)))
    if count_articles(articles) != act["articles"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, not {act['articles']}")
    amended = bool(act.get("amendments"))
    sources = [act["base"], *act.get("amendments", []), *([act["second"]] if act.get("second") else [])]
    meta = {
        "title": act["title"], "jurisdiction": "rs", "rank": "law", "gazette": "Službeni glasnik Republike Srpske " + act["gazette"],
        "source_urls": [URLS[s["url"]] for s in sources] + act.get("court", []),
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": not amended,
        **({} if amended else {"consolidation": {"status": "as_published", "by": "Službeni glasnik Republike Srpske " + act["gazette"],
                                                 "by_bs": "Službeni glasnik Republike Srpske " + act["gazette"],
                                                 "evidence": "one gazette issue, no amendment in the act lists to 124/26"}}),
        "articles": count_articles(articles), "published": act["published"], "notes": NOTES[slug],
    }
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    print(f"corpus/rs/{slug}: {meta['articles']} articles ({len(log)} edits applied)")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("slugs", nargs="*", metavar="SLUG")
    parser.add_argument("--offline", action="store_true", help="use the originals in each act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print the word differences from the second copy")
    args = parser.parse_args()
    for slug in args.slugs or ACTS:
        build(slug, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
