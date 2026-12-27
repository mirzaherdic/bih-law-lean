#!/usr/bin/env python3
"""Ingests the RS Zakon o izvršnom postupku (59/03 with the nine amending laws to 119/26; MH-2617, part 3 of the civil procedure sweep).

  python3 scripts/corpus/rs_enforcement.py [--offline]

No official consolidated text exists on a free site. One PDF of the Republic Administration for Geodetic and Property Affairs
(rgurs.org, Internet Archive) holds the gazette pages of 59/03, 85/03, 64/05, 118/07, 29/10, 57/12, 67/13, 98/14 and 66/18; 59/03 is
Cyrillic in a YU font (yu_font.cyrillic_paragraphs, which marks the centred lines: titles and 'Члан N.'). 119/26 is the National
Assembly's adopted Latin text, written in Cyrillic. The recipe cuts 59/03 from the pages, splits it, looks up every inserted text in its
amending law and applies scripts/corpus/amendments/rs-zakon-o-izvrsnom-postupku.json with amend.py. Notes: rs_enforcement_notes.py.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import rs_education  # noqa: E402
from fetch_act import check_sequence, count_articles, lines_of  # noqa: E402
from rs_enforcement_notes import NOTES  # noqa: E402
from yu_font import cyrillic_paragraphs  # noqa: E402

rs_education.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
SLUG = "zakon-o-izvrsnom-postupku"
FOLDER = ROOT / "corpus" / "rs" / SLUG
EDITS = HERE / "amendments" / f"rs-{SLUG}.json"
PAGES = {"act": "59/03", "file": "RUGIPP_Zakon_o_izvrsnom_postupku_sa_izmjenama.pdf",
         "url": "https://web.archive.org/web/20230314105602id_/https://www.rgurs.org/uploads/laws/27_1.%20%D0%97%D0%B0%D0%BA%D0%BE%D0%BD"
                "%20%D0%BE%20%D0%B8%D0%B7%D0%B2%D1%80%D1%88%D0%BD%D0%BE%D0%BC%20%D0%BF%D0%BE%D1%81%D1%82%D1%83%D0%BF%D0%BA%D1%83%20"
                "%D1%81%D0%B0%20%D0%B8%D0%B7%D0%BC%D1%98%D0%B5%D0%BD%D0%B0%D0%BC%D0%B0%20%D0%B8%20%D0%B4%D0%BE%D0%BF%D1%83%D0%BD%D0"
                "%B0%D0%BC%D0%B0.pdf"}
ASSEMBLY = "https://www.narodnaskupstinars.net/"
FILES = ASSEMBLY + "sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
ADOPTED = {   # 57/12, 67/13 and 66/18 are compared with their gazette pages
    "57/12": {"file": "57-12.zip", "url": FILES + "Zakon_o_izmjenam_i_dopunama_zakona_o_izvrsnom_postupku_2.zip"},
    "67/13": {"file": "67-13.zip", "url": FILES + "Zakon_o_izmj_i_dop_Zakona_o_izvrsnom_postupku.zip"},
    "66/18": {"file": "66-18.zip", "url": FILES + "Zak%20izmj%20dop%20Zak%20izvrsni%20postupak_la.zip"},
    "119/26": {"file": "119-26.zip", "url": FILES + "la/lat%20Zakon%20o%20izmj%20i%20dop%20Zak%20o%20izvrsnom%20postupku.zip"},
}
OTHER_URLS = [ASSEMBLY + "la/akti/usvojeni-zakoni?combine=izvrsnom", "http://www.ustavnisud.org/database/pdf/U-65_15.pdf",
              "https://www.ustavnisud.ba/uploads/odluke/_en/U-2-17-1075758.pdf",
              "https://www.ustavnisud.ba/uploads/documents/bilten-usbih-2017-ia_1613341542.pdf",
              "https://www.ustavnisud.ba/uploads/documents/pregled-izvrsenja-u-odluka-rs-bs_1779098793.pdf"]

HEADING = re.compile(r"Члан (\d+)\.$")
CHAPTER = r"[IVX]+ ?-"
LEVELS = [("book", re.compile(r"Дио ")), ("division", re.compile(r"[АБВ]\. ")), ("chapter", re.compile(CHAPTER)),
          ("section", re.compile(r"\d\. ")), ("letter", re.compile(r"[а-в]\) "))]
# titles the text layer runs into the paragraph above them (chapters XII and XXII, section 7) or leaves uncentred
GLUED = re.compile(rf" ({CHAPTER} [А-ШЂЈЉЊЋЏ ]+)$")
TITLES = ["Извршење ради наплате потраживања у страној валути", "Извршење ради предаје одређених ствари које се налазе"]
MASTHEAD = (" ЈП Службени гласник Републике Српске, Бања Лука", "РЕПУБЛИКЕ СРПСКЕ")   # of the issue's first page, inside čl. 6
ENDS = {"85/03": "Број: 01-911/03", "64/05": "Број: 01-118/05", "118/07": "Број: 01-1970/07", "29/10": "Број: 01-382/10",
        "57/12": "Број: 01-866/12", "67/13": "Број: 01-1672/13", "98/14": "Број: 01-993/14", "66/18": "Број: 02/1-021-742/18"}
RUNNING = re.compile(r" (\d+\.\d+\.2013\. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 67 17"
                     r"|17\.7\.2018\. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 66 35)")


def base_lines(paragraphs: list[tuple[str, bool]]) -> list[tuple[str, bool]]:
    """59/03 from 'Дио први' to its last article, as (line, whether it is a title)."""
    texts = [t for t, _ in paragraphs]
    start = texts.index("Дио први")
    end = next(i for i, t in enumerate(texts) if "Број: 01-450/03" in t)
    out: list[tuple[str, bool]] = []
    masthead = False
    for text, title in paragraphs[start:end + 1]:
        if masthead:
            masthead = text != MASTHEAD[1]
            continue
        if MASTHEAD[0] in text:
            text, masthead = text[:text.index(MASTHEAD[0])], True
        text = re.sub(r"(\d) \.", r"\1.", text.split(" Број: 01-450/03")[0])
        found = None if title else GLUED.search(text)
        tail = found.group(1) if found else next((t for t in TITLES if not title and text.endswith(" " + t)), None)
        if tail:
            out += [(text[:-len(tail)].strip(), False), (tail, True)]
        else:
            out.append((text, title or bool(re.match(r"\d\. ", text))))
    return out


def split(lines: list[tuple[str, bool]]) -> list[dict]:
    articles: list[dict] = []
    now: dict[str, str] = {}
    names = [name for name, _ in LEVELS]
    heading, level = "", ""
    for text, title in lines:
        found = HEADING.match(text)
        if found:
            entry = {"article": f"čl. {found.group(1)}"}
            for field, levels in (("part", names[:3]), ("section", names[3:])):
                value = " / ".join(now[name] for name in levels if name in now)
                if value:
                    entry[field] = value
            if heading:
                entry["heading"] = heading
            articles.append({**entry, "paragraphs": []})
            heading, level = "", ""
        elif title:
            own = next((name for name, pattern in LEVELS if pattern.match(text)), "")
            if own:
                now = {name: value for name, value in now.items() if names.index(name) < names.index(own)}
                now[own], level = text, own
            elif level and text.upper() == text:   # a title over several lines, in capitals
                now[level] += " " + text
            else:
                heading, level = (heading + " " + text).strip(), ""
        else:
            paragraphs = articles[-1]["paragraphs"]
            if paragraphs and re.match(r"\d+\) ", text):
                paragraphs[-1] += "\n" + text
            else:
                paragraphs.append(text)
    return articles


def check_numbers(articles: list[dict]) -> None:
    """Paragraphs '(1)', '(2)' … and items '1)', '2)' … of 59/03 run without a gap."""
    for article in articles:
        numbers = [re.match(r"\((\d+)\) ", p) for p in article["paragraphs"]]
        if [m and int(m.group(1)) for m in numbers] != list(range(1, len(numbers) + 1)) and (len(numbers) != 1 or numbers[0]):
            raise SystemExit(f"{article['article']}: paragraph numbers {numbers}")
        for paragraph in article["paragraphs"]:
            items = [int(n) for n in re.findall(r"^(\d+)\) ", paragraph, flags=re.M)]
            if items != list(range(1, len(items) + 1)):
                raise SystemExit(f"{article['article']}: items {items}")


def amending_texts(paragraphs: list[tuple[str, bool]]) -> dict[str, str]:
    """The text of each amending law on its gazette page, without the running header inside a paragraph."""
    texts, out, start = [t for t, _ in paragraphs], {}, 0
    for act, signature in ENDS.items():
        end = next(i for i, t in enumerate(texts) if signature in t)
        out[act] = RUNNING.sub("", "\n".join(texts[start:end + 1]))
        start = end + 1
    return out


def build(offline: bool) -> int:
    source = {"slug": SLUG}
    paragraphs = cyrillic_paragraphs(rs_education.fetch(source, PAGES, offline))
    articles = split(base_lines(paragraphs))
    check_numbers(articles)
    texts = amending_texts(paragraphs)
    adopted = {act: "\n".join(lines_of(rs_education.fetch(source, item, offline), item["file"], "application/zip"))
               for act, item in ADOPTED.items()}
    sources = {**{act: [text] for act, text in texts.items()}, "119/26": [adopted["119/26"]]}
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    problems = rs_education.check_insertions(edits, sources, strict=texts, gazette_only=frozenset(sources))
    if problems:
        raise SystemExit("inserted text not found in the amending laws:\n  " + "\n  ".join(problems))
    try:
        log = amend.apply(articles, edits)
    except amend.EditError as error:
        raise SystemExit(str(error))
    sequence = check_sequence(articles)
    if sequence:
        raise SystemExit("irregular article sequence:\n  " + "\n  ".join(sequence))
    meta = {
        "title": "Закон о извршном поступку",
        "jurisdiction": "rs",
        "rank": "law",
        "gazette": "Službeni glasnik Republike Srpske 59/03, 85/03, 64/05, 118/07, 29/10, 57/12, 67/13, 98/14, 5/17 (odluka Ustavnog suda), "
                   "66/18, 119/26",
        "source_urls": [PAGES["url"]] + [item["url"] for item in ADOPTED.values()] + OTHER_URLS,
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES,
        "published": {"issue": "59/03", "date": "2003-07-18",
                      "source": "act list of Službeni glasnik Republike Srpske 59/2003 on online.slglasnik.org (gazette_toc.py, MH-2617)"},
    }
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (FOLDER / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {meta['articles']} articles ({len(log)} edits applied)")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    return build(parser.parse_args().offline)


if __name__ == "__main__":
    sys.exit(main())
