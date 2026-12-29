#!/usr/bin/env python3
"""Ingests four RS laws on elections, referendum, immunity and party financing (MH-2870).

  python3 scripts/corpus/rs_elections.py [--offline] [--compare FILE] [SLUG ...]

The election law has no official consolidated text: 34/02 to 109/12 are transcribed from a scan of the gazette pages that the Central
Election Commission of BiH posts (transcribed/rs-izborni-zakon-republike-srpske-<issue>.txt), 45/18 and 18/20 are the National
Assembly's adopted texts, and amendments/rs-izborni-zakon-republike-srpske.json is applied. The other three are the National
Assembly's adopted texts; in the referendum and the immunity law the provisions the Constitutional Court of BiH struck are taken out
by the same kind of edit list. --compare prints the word differences of the election law from a text file (a municipality's
consolidation). Notes: rs_elections_notes.py.
"""
import argparse
import datetime as dt
import difflib
import io
import json
import re
import sys
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import doc_text  # noqa: E402
import rs_education  # noqa: E402
from fetch_act import check_sequence, count_articles, docx_lines  # noqa: E402
from rs_elections_notes import NOTES, REPEALED  # noqa: E402

rs_education.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
ELECTION = "izborni-zakon-republike-srpske"
SCAN = "https://www.izbori.ba/Documents/documents/ZAKONI/IzborniZakonRS-18032013-1-A.pdf"
ADOPTED = "https://web.archive.org/web/{}id_/https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/zakoni/cir/usvojeni_zakoni/{}"
REGISTER = "https://www.ustavnisud.ba/uploads/documents/opci-akti-institucija-rs-bs_1793622859.pdf"
# the adopted text of the law on local self-government 101/04, whose čl. 168 repealed čl. 54 to 62
LOCAL_GOVERNMENT = ADOPTED.format("20251130063625", "old/Zakon_o_lokalnoj_samoupravi.zip")
LISTS = "act list of Službeni glasnik Republike Srpske {} on online.slglasnik.org (gazette_toc.py, MH-2870)"


def scan(act: str) -> dict:
    return {"act": act, "file": "34-02-do-109-12.pdf", "url": SCAN, "transcribed": True}


ACTS = {
    ELECTION: {
        "title": "Изборни закон Републике Српске", "gazette": "34/02, 35/03, 24/04, 19/05, 24/12, 109/12, 45/18, 18/20", "articles": 81,
        "published": {"issue": "34/02", "date": "2002-06-18", "source": "masthead of the gazette page: 'Уторак, 18. јун 2002. године'"},
        "base": scan("34/02"),
        "amendments": [scan("35/03"), scan("24/04"), scan("19/05"), scan("24/12"), scan("109/12"),
                       {"act": "45/18", "file": "45-18.zip", "url": ADOPTED.format("20251130092128", "Zakon%20o%20izmjeni%20Izbornog%20zakona%20Republike%20Srpske.zip")},
                       {"act": "18/20", "file": "18-20.zip", "url": ADOPTED.format("20251130034021", "Zakon%20o%20izmjeni%20Izbornog%20zakona%20RS.zip")}],
        "court": [LOCAL_GOVERNMENT, "https://www.ustavnisud.ba/uploads/odluke/_bs/U-12-24-1442809.pdf"],
    },
    "zakon-o-referendumu-i-gradjanskoj-inicijativi": {
        "title": "Закон о референдуму и грађанској иницијативи", "gazette": "61/24", "articles": 78,
        "published": {"issue": "61/24", "date": "2024-07-09", "source": LISTS.format("61/2024")},
        "base": {"act": "61/24", "file": "61-24.zip", "url": ADOPTED.format("20251124170013", "zak_o_referendumu_i_gradj_inicijativi_rs.zip")},
        "court": [REGISTER],
    },
    "zakon-o-imunitetu-republike-srpske": {
        "title": "Закон о имунитету Републике Српске", "gazette": "39/24", "articles": 9,
        "published": {"issue": "39/24", "date": "2024-04-30", "source": LISTS.format("39/2024")},
        "base": {"act": "39/24", "file": "39-24.zip", "url": ADOPTED.format("20240610035529", "zakon_o_imunitetu_rs.zip")},
        "court": ["https://www.ustavnisud.ba/uploads/odluke/_bs/U-14-24-1447449.pdf"],
    },
    "zakon-o-finansiranju-politickih-stranaka-iz-budzeta-republike-grada-i-opstine": {
        "title": "Закон о финансирању политичких странака из буџета Републике, града и општине", "gazette": "65/08", "articles": 14,
        "published": {"issue": "65/08", "date": "2008-07-15", "source": LISTS.format("65/2008")},
        "base": {"act": "65/08", "file": "65-08.zip",
                 "url": ADOPTED.format("20251124142057", "old/Zakon_o_fin._pol._stranaka_iz_budzeta_Republike_grada_i_opstine.zip")},
        "court": [REGISTER],
    },
}
HEADING = re.compile(r"Члан (\d+[а-я]?)\.$")
PART = re.compile(r"(Глава )?[IVX]+( |$)")
ITEM = re.compile(r"(\d+|[а-шђјљњћџ])\) |\d+[а-я]?\. |- |Ова изборна јединица бира ")   # the last: a sentence inside a point of čl. 39


def read(source: dict, slug: str, offline: bool) -> list[str]:
    raw = rs_education.fetch({"slug": slug}, source, offline)
    if source.get("transcribed"):
        path = HERE / "transcribed" / f"rs-{slug}-{source['act'].replace('/', '-')}.txt"
        return [x for x in path.read_text(encoding="utf8").splitlines() if x and x[0] not in "#="]
    archive = zipfile.ZipFile(io.BytesIO(raw))
    name, = [n for n in archive.namelist() if n.lower().endswith((".doc", ".docx"))]
    data = archive.read(name)
    lines = docx_lines(data, word_numbering=True) if name.endswith("x") else doc_text.doc_text(data).splitlines()
    lines = [rs_education.lookalikes(re.sub(r"\s+", " ", x).strip())[0] for x in lines]
    # quotation marks as in the transcriptions; a Latin 'a' as the letter of an item
    lines = [re.sub(r"[„“”]|''", '"', re.sub(r"^a\) ", "а) ", x)) for x in lines if x]
    first = next(i for i, x in enumerate(lines) if HEADING.match(x))
    while first and PART.match(lines[first - 1]):
        first -= 1
    last = next(i for i, x in enumerate(lines) if x.startswith("Број:"))
    return lines[first:last]


def split(lines: list[str]) -> list[dict]:
    """The articles. Lines between an article's last sentence and the next heading are chapter lines ('Глава I' and its title, or
    'I ОСНОВНЕ ОДРЕДБЕ') or, in the election law, a subtitle, which stands over the articles after it."""
    articles: list[dict] = []
    part, section, pending = "", "", []
    for line in lines:
        head = HEADING.match(line)
        if head:
            for title in pending:
                if PART.match(title):
                    part, section = title, ""
                elif title.isupper():
                    part += " - " + title
                else:
                    section = title
            pending = []
            articles.append({"article": rs_education.as_latin("čl. " + head[1]),   # ids are in Latin letters: 53a, not 53а
                              **({"part": part} if part else {}), **({"section": section} if section else {}),
                             "paragraphs": []})
        elif PART.match(line) or pending or (not re.search(r"([.,;:]| и| или)$", line)):
            pending.append(line)
        else:
            text = articles[-1]["paragraphs"]
            if text and ITEM.match(line):
                text[-1] += "\n" + line
            else:
                text.append(line)
    if pending:
        raise SystemExit(f"title without an article: {pending}")
    return articles


def check(articles: list[dict], slug: str, label: str = "") -> None:
    """Paragraphs '(1)', '(2)' … and the items of each paragraph run without a gap."""
    for article in articles:
        numbers = [re.match(r"\((\d+)\) ", p) for p in article["paragraphs"]]
        if any(numbers) and [m and int(m[1]) for m in numbers] != list(range(1, len(numbers) + 1)):
            print(f"  {slug}{label} {article['article']}: paragraphs {[p[:25] for p in article['paragraphs']]}")
        for paragraph in article["paragraphs"]:
            items = [int(n) for n in re.findall(r"^(\d+)[.)] ", paragraph, flags=re.M)]
            if items != list(range(1, len(items) + 1)):
                print(f"  {slug}{label} {article['article']}: items {items}")
    sequence = [x for x in check_sequence(articles) if x.removesuffix(" has no text") not in REPEALED.get(slug, {})]
    if sequence:
        raise SystemExit(f"{slug}: irregular article sequence:\n  " + "\n  ".join(sequence))


def compare(articles: list[dict], path: str) -> None:
    def words(text: str) -> list[str]:
        return re.findall(r"\w+", text)
    theirs: dict[str, list[str]] = {}
    ident = ""
    for line in Path(path).read_text(encoding="utf8").splitlines():
        head = re.match(r"„?Члан (\d+[а-я]?)\.?$", line.strip())
        ident = rs_education.as_latin(head[1]) if head else ident
        theirs.setdefault(ident, []).extend([] if head else words(line))
    for article in articles:
        a, b = words(" ".join(article["paragraphs"])), theirs.get(article["article"][4:], [])
        for tag, i, j, p, q in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
            if tag != "equal":
                print(f"  {article['article']} … {' '.join(a[max(0, i - 3):i])} [{' '.join(a[i:j])[:150]}] / [{' '.join(b[p:q])[:150]}]")


def build(slug: str, offline: bool, other: str | None) -> None:
    act = ACTS[slug]
    articles = split(read(act["base"], slug, offline))
    check(articles, slug, " (first text)")
    texts = {a["act"]: "\n".join(read(a, slug, offline)) for a in act.get("amendments", [])}
    edits_file = HERE / "amendments" / f"rs-{slug}.json"
    edits = json.loads(edits_file.read_text(encoding="utf8")) if edits_file.exists() else []
    problems = rs_education.check_insertions(edits, {k: [t] for k, t in texts.items()}, strict=texts, gazette_only=frozenset(texts))
    if problems:
        raise SystemExit("inserted text not found in the amending laws:\n  " + "\n  ".join(problems))
    try:
        log = amend.apply(articles, edits)
    except amend.EditError as error:
        raise SystemExit(f"{slug}: {error}")
    check(articles, slug)
    if other and slug == ELECTION:
        compare(articles, other)
    if count_articles(articles) != act["articles"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, not {act['articles']}")
    gazette = "Službeni glasnik Republike Srpske " + act["gazette"]
    urls = [s["url"] for s in [act["base"], *act.get("amendments", [])]] + act["court"]
    meta = {
        "title": act["title"], "jurisdiction": "rs", "rank": "law", "gazette": gazette, "source_urls": list(dict.fromkeys(urls)),
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": not edits,
        **({} if edits else {"consolidation": {"status": "as_published", "by": gazette, "by_bs": gazette,
                                               "evidence": "one gazette issue, no amendment in the act lists to 124/26"}}),
        "articles": count_articles(articles), "published": act["published"],
        **({"paragraphs_by_position": True} if slug == ELECTION else {}),
        **({"repealed": REPEALED[slug]} if slug in REPEALED else {}), "notes": NOTES[slug],
    }
    folder = ROOT / "corpus" / "rs" / slug
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    print(f"corpus/rs/{slug}: {meta['articles']} articles ({len(log)} edits applied)")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("slugs", nargs="*", metavar="SLUG")
    parser.add_argument("--offline", action="store_true", help="use the originals in each act's raw/ folder")
    parser.add_argument("--compare", metavar="FILE", help="print the word differences of the election law from this text")
    args = parser.parse_args()
    for slug in args.slugs or ACTS:
        build(slug, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
