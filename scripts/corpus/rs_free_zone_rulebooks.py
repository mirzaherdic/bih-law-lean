#!/usr/bin/env python3
"""Ingests the two RS rulebooks on free zones, 54/21 and 87/21, and writes their norms (MH-2257).

  python3 scripts/corpus/rs_free_zone_rulebooks.py [--offline]        --offline: read the originals in raw/

Rulebooks of the Minister of Economy and Entrepreneurship under the RS law on free zones (15/21) čl. 14 st. 2 and 28 st. 4: the
gazette pages with a text layer, posted by the Ministry (vladars.net, read in the Wayback Machine). FIXES lists every correction of
the extraction; the form of 87/21 (its ПРИЛОГ) is written a table row per line, its words checked against the page's text layer. The
norms (rs_free_zone_rulebooks_norms.py) are written by hand after reading each article.
Python 3 standard library plus the vendored pypdf wheel.
"""
import argparse
import datetime as dt
import json
import re
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_norms  # noqa: E402
import labour_bylaws  # noqa: E402
from rs_free_zone_rulebooks_norms import NORMS  # noqa: E402

CORPUS = Path(__file__).resolve().parents[2] / "corpus"
ISSUE = "MH-2257"
SITE = "https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mpp/pravniokvir/"
COMPANY = "привредног друштва за управљање слободном зоном"
FORM = [
    "ПОДАЦИ О ОСНИВАЧУ И ПРИВРЕДНОМ ДРУШТВУ ЗА УПРАВЉАЊЕ СЛОБОДНОМ ЗОНОМ",
    "1. Назив оснивача слободне зоне и удио у оснивачком капиталу",
    f"2. Назив {COMPANY}",
    f"3. Сједиште {COMPANY}",
    f"4. ЈИБ {COMPANY}",
    f"5. Контакт подаци одговорног лица {COMPANY}",
    "6. Број запослених радника у привредном друштву за управљање слободном зоном на дан 31. децембар претходне године",
    "ПОДАЦИ О СЛОБОДНОЈ ЗОНИ (површина се изражава у одговарајућој мјерној јединици)",
    "1. Назив слободне зоне",
    "2. Подручје слободне зоне",
    "3. Број и датум одлуке о одређивању дијелова царинског подручја БиХ као слободне зоне и рјешења којим се утврђује да су "
    "испуњени услови за почетак рада слободне зоне",
    "4. Површина слободне зоне (ha)",
    "5. Површина канцеларијског простора (m²)",
    "6. Површина производног простора (m²)",
    "7. Површина осталих простора којима располаже слободна зона (m²)",
    "ПОДАЦИ О РЕЗУЛТАТИМА ПОСЛОВАЊА У СЛОБОДНОЈ ЗОНИ ЗА ___ ГОДИНУ",
    "Назив корисника слободне зоне | ЈИБ корисника слободне зоне | Вриједност увезене робе из иностранства у слободну зону (КМ) | "
    "Вриједност увезене робе из БиХ у слободну зону (КМ) | Вриједност произведене робе у слободној зони (КМ) | Вриједност произведене "
    "робе извезене у иностранство (КМ) | Вриједност произведене робе пласиране на домаће тржиште (КМ) | Број запослених радника у "
    "слободној зони на дан 31. децембар претходне године | Шифра претежне дјелатности корисника слободне зоне | Износ улога страног "
    "капитала (КМ)",
    "Укупно",
    "ПОДАЦИ О ПОСЛОВАЊУ ПРИВРЕДНОГ ДРУШТВА ЗА УПРАВЉАЊЕ СЛОБОДНОМ ЗОНОМ У ___ ГОДИНИ",
    "1. Износ укупних прихода (КМ)",
    "2. Износ укупних расхода (КМ)",
    "3. Износ добитка (КМ)",
    "4. Износ губитка (КМ)",
    "5. Врста услуга које је привредно друштво за управљање слободном зоном пружало корисницима",
    "Изјављујем под пуном моралном, материјалном и кривичном одговорношћу да су дати подаци тачни.",
    f"Потпис и печат одговорног лица {COMPANY} ___",
    "Потпис и печат¹ оснивача слободне зоне ___",
    "¹ У случају да је оснивач слободне зоне физичко лице или више физичких лица, образац Извјештаја о пословању слободне зоне не "
    "садржи печат оснивача.",
]
EMPTY_ROWS = [f"{n}." for n in range(1, 11)]   # the numbered, empty rows of the table of users
UNCHECKED = "Issues whose list was not conclusive: 2021: 3; 2022: 116; 2024: 74, 104."

ACTS = [
    {
        "slug": "pravilnik-o-kriterijumima-za-ocjenu-ekonomske-opravdanosti-osnivanja-slobodne-zone",
        "title": "Правилник о критеријумима за оцјену економске оправданости оснивања слободне зоне",
        "issue": "54/21", "date": "2021-06-15",
        "url": "https://web.archive.org/web/20240413010834id_/" + SITE + "Documents/%D0%9F%D1%80%D0%B0%D0%B2%D0%B8%D0%BB%D0%BD%D0%B8%D0%BA%20%D0%BE%20%D0%BA%D1%80%D0%B8%D1%82%D0%B5%D1%80%D0%B8%D1%98%D1%83%D0%BC%D0%B8%D0%BC%D0%B0%20%D0%B7%D0%B0%20%D0%BE%D1%86%D1%98%D0%B5%D0%BD%D1%83%20%D0%B5%D0%BA%D0%BE%D0%BD%D0%BE%D0%BC%D1%81%D0%BA%D0%B5%20%D0%BE%D0%BF%D1%80%D0%B0%D0%B2%D0%B4%D0%B0%D0%BD%D0%BE%D1%81%D1%82%D0%B8%20%D0%BE%D1%81%D0%BD%D0%B8%D0%B2%D0%B0%D1%9A%D0%B0%20%D1%81%D0%BB%D0%BE%D0%B1%D0%BE%D0%B4%D0%BD%D0%B5%20%D0%B7%D0%BE%D0%BD%D0%B5.pdf",
        "span": ("На основу члана 14. став 2. Закона о слободним зонама", "Број: 18.06-052-4012/21"),
        "articles": 10,
        "fixes": [("врши oцјену", "врши оцјену"), ("економски je оправдан", "економски је оправдан")],
        "notes": [
            "Rulebook of the Minister of Economy and Entrepreneurship, broj 18.06-052-4012/21 of 3. 6. 2021, Službeni glasnik Republike Srpske 54/21 (15. 6. 2021), act 1054, p. 23, under the Zakon o slobodnim zonama "
            "Republike Srpske (15/21) čl. 14 st. 2. In force on the eighth day after publication (čl. 10).",
        ],
        "fixed": "Latin letters typed inside Cyrillic text read as Cyrillic: 'оцјену' (čl. 2), 'је' in 'економски је оправдан' (čl. 3 and 4).",
    },
    {
        "slug": "pravilnik-o-sadrzaju-izvjestaja-o-poslovanju-slobodne-zone",
        "title": "Правилник о садржају Извјештаја о пословању слободне зоне",
        "issue": "87/21", "date": "2021-10-01",
        "url": "https://web.archive.org/web/20240413001856id_/" + SITE + "PublishingImages/Pages/default/%D0%9F%D1%80%D0%B0%D0%B2%D0%B8%D0%BB%D0%BD%D0%B8%D0%BA%20%D0%BE%20%D1%81%D0%B0%D0%B4%D1%80%D0%B6%D0%B0%D1%98%D1%83%20%D0%B8%D0%B7%D0%B2%D1%98%D0%B5%D1%88%D1%82%D0%B0%D1%98%D0%B0%20%D0%BE%20%D0%BF%D0%BE%D1%81%D0%BB%D0%BE%D0%B2%D0%B0%D1%9A%D1%83%20%D1%81%D0%BB%D0%BE%D0%B1%D0%BE%D0%B4%D0%BD%D0%B5%20%D0%B7%D0%BE%D0%BD%D0%B5.pdf",
        "span": ("На основу члана 28. став 4. Закона о слободним зонама", "Број: 18.06-052-6539/21"),
        "articles": 5,
        "fixes": [("доно си", "доноси"), ("(у даљем тексту:\nИзвјештај)", "(у даљем тексту: Извјештај)")],
        "form": ("о пословању слободне зоне", FORM),
        "notes": [
            "Rulebook of the Minister of Economy and Entrepreneurship, broj 18.06-052-6539/21 of 21. 9. 2021, Službeni glasnik Republike Srpske 87/21 (1. 10. 2021), act 1575, pp. 30 and 31, under the Zakon o slobodnim "
            "zonama Republike Srpske (15/21) čl. 28 st. 4. In force on the eighth day after publication (čl. 5). The gazette's act list prints it under the Government; its preamble and signature are the Minister's.",
            "The form (ПРИЛОГ, p. 31) is the entry 'Prilog': one paragraph per title and numbered row, the column titles of the table of users joined by ' | ', '___' for a blank to fill in; the empty cells and the ten numbered empty rows of the table of "
            "users are left out. Its words are checked against the page's text layer on every build; the layout was read on the page's image.",
        ],
        "fixed": "Extraction only: the letter-spaced 'доноси' of the preamble closed up, a line break in čl. 2 joined.",
    },
]


def split(act: dict, raw: bytes) -> list[dict]:
    lines = labour_bylaws.text_lines(act, raw)
    first = next(i for i, x in enumerate(lines) if x.startswith(act["span"][0]))
    end = next(i for i in range(first, len(lines)) if lines[i].startswith(act["span"][1]))
    text = "\n".join(lines[first:end])
    for old, new in act["fixes"]:
        if old not in text:
            raise SystemExit(f"{act['slug']}: not found: {old!r}")
        text = text.replace(old, new)
    if re.search("[A-Za-z]", text):
        raise SystemExit(f"{act['slug']}: Latin letters left: {re.findall(r'.*[A-Za-z].*', text)}")
    head, *bodies = re.split(r"\n(?=Члан \d+\.\n)", text)
    entries = [{"article": "preambula", "paragraphs": [head.split("\n")[0]]}]
    for n, body in enumerate(bodies, 1):
        title, *rest = body.split("\n")
        if title != f"Члан {n}.":
            raise SystemExit(f"{act['slug']}: {title} where čl. {n} is expected")
        paragraphs: list[str] = []
        for line in rest:
            if re.match(r"\d+\) ", line):
                paragraphs[-1] += "\n" + line
            elif paragraphs and not re.match(r"\(\d+\) ", line):
                raise SystemExit(f"{act['slug']} čl. {n}: broken line {line!r}")
            else:
                paragraphs.append(line)
        entries.append({"article": f"čl. {n}", "paragraphs": paragraphs})
    if len(bodies) != act["articles"]:
        raise SystemExit(f"{act['slug']}: {len(bodies)} articles")
    if act.get("form"):
        heading, form = act["form"]
        page = lines[lines.index("ПРИЛОГ") + 1:]
        page = page[page.index(heading) + 1:]
        have = Counter(" ".join(page).split())
        want = Counter(w for p in form for w in p.split() if w not in ("|", "___")) + Counter(EMPTY_ROWS)
        if have != want:
            raise SystemExit(f"{act['slug']}: the form differs from the page: page {have - want}, written {want - have}")
        entries.append({"article": "Prilog", "heading": "Извјештај " + heading, "paragraphs": form})
    return entries


def norms(act: dict, entries: list[dict]) -> tuple[list[dict], list[dict]]:
    text, out, records, seen = {e["article"]: e["paragraphs"] for e in entries}, [], [], Counter()
    for norm in NORMS[act["issue"]]:
        name = norm["article"]
        m = re.fullmatch(r"(?:čl\. (\d+)(?: st\. (\d+))?(?: tač\. (\d+))?|Prilog)", name)
        base = "prilog" if name == "Prilog" else f"cl-{m[1]}" + (f"-{m[2]}" if m[2] else "") + (f"-t{m[3]}" if m[3] else "")
        paragraphs = text["Prilog" if name == "Prilog" else f"čl. {m[1]}"]
        unit = paragraphs[int(m[2]) - 1] if m[2] else "\n".join(paragraphs)
        if m[3]:
            unit = check_norms.list_item_match(unit, m[3])[1].strip()
        seen[base] += 1
        ident = f"rs/{act['slug']}#{base}" + (f".{seen[base]}" if seen[base] > 1 else "")
        row = {"id": ident, "conditions": [], "values": {}, "refs": [], "quote": re.sub(r"^\(\d+\) ", "", unit)} | norm
        covers = row.pop("covers", None)
        out.append({k: row[k] for k in ("id", "article", "modality", "addressee", "action", "conditions", "values", "refs", "quote")})
        if covers:
            records.append({"provision": name, "status": "covered", "norms": [ident], "note": f"Read in {ISSUE}: {covers}", "issue": ISSUE})
    return out, records


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the originals in raw/ instead of downloading")
    args = parser.parse_args()
    problems = []
    for act in ACTS:
        folder = CORPUS / "rs" / act["slug"]
        original = folder / "raw" / "gazette.pdf"
        if not args.offline:
            original.parent.mkdir(parents=True, exist_ok=True)
            original.write_bytes(labour_bylaws.fetch(act["url"]))
        entries = split(act, original.read_bytes())
        meta = {
            "title": act["title"], "jurisdiction": "rs", "rank": "bylaw", "gazette": f"Službeni glasnik Republike Srpske {act['issue']}",
            "source_urls": [act["url"]], "fetched_at": dt.datetime.fromtimestamp(original.stat().st_mtime, dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": act["articles"],
            "notes": act["notes"] + [
                "Text: the gazette's pages (Cyrillic, text layer), posted by the Ministry (vladars.net, Wayback Machine, snapshot of 13. 4. 2024).", act["fixed"],
                "The act lists of Službeni glasnik Republike Srpske 2021–2026 on online.slglasnik.org (gazette_toc.py --gazette rs, 'slobodn… zon' and 'ekonomske opravdanosti' in the title, 2026-12-26, "
                f"{ISSUE}) show no act amending or replacing it. {UNCHECKED}"],
            "published": {"issue": act["issue"], "date": act["date"],
                          "source": f"act list of Službeni glasnik Republike Srpske {act['issue']} on online.slglasnik.org (gazette_toc.py, {ISSUE})"},
        }
        rows, records = norms(act, entries)
        (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        for file, content in (("articles.jsonl", entries), ("norms.jsonl", rows), ("coverage.jsonl", records)):
            (folder / file).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in content), encoding="utf8")
        problems += check_norms.check(folder, folder / "norms.jsonl")
        print(f"{act['slug']}: {act['articles']} articles, {len(rows)} norms, {len(records)} coverage records")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
