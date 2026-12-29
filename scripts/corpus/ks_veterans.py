#!/usr/bin/env python3
"""Ingests three acts of Kanton Sarajevo on veterans and social protection (MH-3054).

  python3 scripts/corpus/ks_veterans.py [--offline] [--only KEY] [--dump]

  * law          Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine: 31/22 with 8/24 and 13/25 applied. The Ministry's
                 copy of 31/22 is a scan with an OCR layer: transcribed (transcribed/), each page read on renderings.
  * decree       Uredba o realizaciji dnevne/radno-okupacione radionice …: 39/24 with 41/25 applied
  * instruction  Instrukcija o iznosima novčanih davanja po Zakonu o socijalnoj zaštiti …: 20/26, as published

8/24, 39/24 and 41/25 have a text layer whose fonts map č, Č, ž, Ž, đ to ĉ, Ĉ, ţ, Ţ, Ċ (LETTERS). The amending acts are applied by
amend.py from amendments/; every inserted text is checked to be in the amending act. --offline uses the files in each act's raw/
folder. Sources: corpus/sources/canton-sarajevo--social-protection.md.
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
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-sarajevo"
READ = "2026-12-29"
LETTERS = ("ĉĈţŢĊ", "čČžŽđ")
RUNNING = re.compile(r"^(S L U Ž B E N E N O V I N E|Četvrtak, .* Strana \d+|Broj \d+ - Strana \d+ KANTONA SARAJEVO .*)$")
MBP = "https://mbp.ks.gov.ba/sites/mbp.ks.gov.ba/files/"
MO = "https://mo.ks.gov.ba/sites/mo.ks.gov.ba/files/"
FILES = {   # issue: (address, SHA-256)
    "31/22": (MBP + "2024-03/Zakon%20o%20dopunskim%20pravima%20boraca%20-%20branitelja%20BiH%2031%2022.pdf",
              "b0ec68a7baf83b05c9e8e76894ffb215cef938fa070d3f47c54b06cff65d77bc"),
    "8/24": (MBP + "2024-03/ZAK.O%20IZMJ.I%20DOPUN.ZAKONA%20O%20DOP.PRAVIMA%20BOR_0.pdf",
             "f1ff3937a6107ee3626b23b51ec8eac8513e232988a11972c11c2f2d7c3fb7fb"),
    "13/25": (MBP + "2025-04/ZAKON%20O%20IZMJEN.I%20DOPUNAMA%20ZAK.O%20DOP.PRAV_.BOR-BRANIT.BIH%2013.pdf",
              "5fb891e50354611aa5bc772a8fd444db19f1c243944849040e0d6504473b84f3"),
    "39/24": (MO + "2024-10/Uredba%20o%20realizaciji%20dnevne%20radno%20okupacione%20radionice%20....%20%20SNKS%2039%2024.pdf",
              "75de62459506250c0470700cba1f4c05bed9b0357c9dd2e96b112f9ef3cb92a6"),
    "41/25": (MO + "2025-10/Uredba%20o%20izmjenama%20i%20dopunu%20Uredbe%20o%20realizaciji%20dnevne%20radno%20okupacione%20radionice%20i%20"
              "pru%C5%BEanja%20podr%C5%A1ke%20osobama%20sa%20invaliditetom%20SNKS%2041%2025.pdf",
              "ee66c9cd040b6f6d436770b516eb4701988ab553855438731421a32ad85ff2f5"),
    "20/26": ("https://mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/20_26.pdf",
              "01879414a83778099ca20726e5e866b56a693c568721b5b128953d2aebdc734f"),
}
TRANSLATED = ("8/24", "39/24", "41/25")
SCAN = HERE / "transcribed" / "canton-sarajevo-zakon-o-dopunskim-pravima-boraca-branitelja-31-22.txt"
SEARCH = ("the act lists of every issue of Službene novine Kantona Sarajevo 2022 to the end of 2026 (scripts/corpus/gazette_toc.py "
          "--gazette ks) searched for {}")

ACTS = {
    "law": {
        "slug": "zakon-o-dopunskim-pravima-boraca-branitelja-bosne-i-hercegovine", "rank": "law", "base": "31/22",
        "title": "Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine", "date": ("2022-08-04", "Četvrtak, 4. 8. 2022."),
        "amendments": {"8/24": ("BOSNE I HERCEGOVINE", "Broj 01-02-5972/24"), "13/25": ("BOSNE I HERCEGOVINE", "Broj 01-02-10358/25")},
        "expected": 83,
        "notes": [
            "Made by the Assembly of Kanton Sarajevo on 27. 7. 2022 (Broj 01-02-29231/22), published on 4. 8. 2022 (pp. 3–13), in force on the eighth day "
            "after publication (čl. 83). It ended the law of the same title, 18/21 – novi prečišćeni tekst (čl. 82).",
            "Amendments applied: 8/24 (29. 2. 2024; Broj 01-02-5972/24 of 26. 2. 2024) and 13/25 (3. 4. 2025; Broj 01-02-10358/25 of 29. 3. 2025), each in "
            "force on the eighth day after publication; neither has transitional provisions.",
            "Left by the amendments: čl. 26 st. (5) still says 'iz stava (3) ovog člana', the number its st. (4) had before 13/25; 13/25 čl. 10 adds st. (2) "
            "to čl. 67 'iza stava (1)', whose only paragraph had no number: '(1)' is added here. čl. 14 st. (3), the Minister's power to set criteria for "
            "treatment abroad, is deleted, with no renumbering needed.",
            "Kept as printed: 'podrazumjeva' (čl. 33), 'zahtjevao' (čl. 61), 'ostarivanja' (čl. 73), 'boračko-invaliske' and 'neizvršavaju' (čl. 80), 'radnih "
            "mijesta' (čl. 24), 'iz člana (1) ovog zakona' (čl. 36), 'tačke (b)' (čl. 56), čl. 23 st. (2) and čl. 6 tačka dd) without the expected "
            "closing sign; the lettered points of čl. 6 run a–p, r–v, z, aa–hh.",
            "Amendment check (2026-12-29, MH-3054): " + SEARCH.format("'BRANIL', 'BORAC', 'BORACA' and 'BRANITELJ'") + ": 31/22, 8/24, 13/25 and no other act "
            "amending, correcting or repealing the law.",
            "Text of 31/22: the Ministry's file is a scan with an OCR layer. The transcription (scripts/corpus/transcribed/) is that layer, compared word for word "
            "with an independent copy, the Government's proposal of the 2024 amendments (skupstina.ks.gov.ba, zakon_borci_skraceni_postupak.pdf), and read "
            "against renderings of all pages; about 40 recognition errors put right. Dashes are written '-' and square metres 'm2'.",
        ]},
    "decree": {
        "slug": "uredba-o-realizaciji-dnevne-radno-okupacione-radionice-i-pruzanja-podrske-osobama-sa-invaliditetom", "rank": "bylaw", "base": "39/24",
        "title": "Uredba o realizaciji dnevne/radno-okupacione radionice i pružanja podrške osobama sa invaliditetom",
        "date": ("2024-10-03", "Četvrtak, 3. 10. 2024. godine"),
        "end": ("INVALIDITETOM", "Broj 02-04-44436-6/24"),
        "amendments": {"41/25": ("INVALIDITETOM", "Broj 02-04-47720-8/25")}, "expected": 5,
        "relines": (("daljnjem tekstu:\nZavod)", "daljnjem tekstu: Zavod)"), ("do decembra\n2025. godine", "do decembra 2025. godine"),
                    ("Kantona Sarajevo) U cilju", "Kantona Sarajevo)\nU cilju")),
        "repealed": {"čl. 4": {"by": "41/25 čl. 3", "footnote": "Član 4. se briše."}},
        "notes": [
            "Made by the Government of Kanton Sarajevo on 26. 9. 2024 (Broj 02-04-44436-6/24) under čl. 26 and 28 st. (1) of the Zakon o Vladi Kantona Sarajevo, "
            "čl. 24 st. (5) of the UN Convention on the Rights of Persons with Disabilities and čl. 4 of the Zakon o Zavodu za specijalno obrazovanje i odgoj "
            "djece Mjedenica (Službeni list RBiH 36/94), not under the social protection law; in force the day after publication (čl. 5).",
            "Amendment applied: 41/25 (16. 10. 2025; Broj 02-04-47720-8/25 of 2. 10. 2025), in force the day after publication: čl. 1 st. (2), the services extended "
            "from 31. 12. 2025 to 31. 12. 2026 (čl. 2), čl. 4 deleted. It adds st. (2) to čl. 1 'iza stava (1)', whose only paragraph had no number: '(1)' "
            "is added here. **By its own words the decree carries the services only to 31. 12. 2026.**",
            "Kept as printed: 'radno okupacione' in the title of čl. 2, 'dnevne /radno-okupacione' (čl. 3), 'dnevno/radnim-okupacionim' (čl. 1 st. (2)). 41/25 quotes "
            "the replaced words of čl. 2 with 'dnevne/radno-okupacione', where 39/24 prints 'dnevne/radno - okupacione'.",
            "Amendment check (2026-12-29, MH-3054): " + SEARCH.format("'RADIONIC' and 'INVALIDITET'") + ": 39/24, 41/25 and no later act extending, amending or "
            "repealing the decree.",
        ]},
    "instruction": {
        "slug": "instrukcija-o-iznosima-novcanih-davanja-po-zakonu-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodice-sa-djecom",
        "rank": "bylaw", "base": "20/26",
        "title": "Instrukcija o iznosima novčanih davanja po Zakonu o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
        "date": ("2026-05-21", "Četvrtak, 21. 5. 2026."), "end": ("RATA I ZAŠTITI PORODICE SA DJECOM", "Broj 13-05/1-02-22027/26"),
        "amendments": {}, "expected": 6,
        "relines": (("neto-plaća\nisplaćena", "neto-plaća isplaćena"), ("plaće za\n2026.", "plaće za 2026."), ("u daljem tekstu:\nZakon", "u daljem tekstu: Zakon"),
                    ("godinu i\niznosi", "godinu i iznosi"), ("iznosa, žena\n- majka", "iznosa, žena - majka"),
                    ("hranjenika Osnovica", "hranjenika\nOsnovica"), ("Kantonu Sarajevo Cijena", "Kantonu Sarajevo\nCijena"),
                    ("pomoć u kući Kućna", "pomoć u kući\nKućna"), ("radnom odnosu Žena - majka", "radnom odnosu\nŽena - majka")),
        "amounts": 19,
        "notes": [
            "Made by the Minister of Labour, Social Policy, Displaced Persons and Refugees of Kanton Sarajevo on 14. 5. 2026 (Broj 13-05/1-02-22027/26) under čl. 12, "
            "13 st. (3), 129, 148 st. (4) and 170 of the social protection law and čl. 32 and 34 of the FBiH law on foster care; published on 21. 5. 2026 "
            "(pp. 26–27); in force the day after publication, applied from 1. 3. 2026 (čl. 6). It ended the instruction of 14/25, 18/25, 35/25 and 6/26 (čl. 5).",
            "The amounts are for 2026; the act is ingested because it also contains rules: the base for each allowance (čl. 1), the limit of three one-off payments a year "
            "(čl. 2 st. (3)), the additional aid to mothers (čl. 4 st. (3), (4) and (6)). A new instruction follows every year.",
            "Layout: the amounts printed in a column of their own at the right are written after the text they belong to; the titles of the paragraphs, and "
            "'5.1.' and '5.2.' in čl. 2 st. (5), stand on lines of their own.",
            "Amendment check (2026-12-29, MH-3054): " + SEARCH.format("'IZNOSIMA NOVČANIH DAVANJA' and 'SOCIJALN'") + ": 20/26 is the latest; no act amending, "
            "correcting or repealing it.",
        ]},
}


def pdf_lines(issue: str, folder: Path, offline: bool) -> tuple[list[str], list]:
    url, sha = FILES[issue]
    raw = usk.fetch(url, folder / "raw" / f"{issue.replace('/', '-')}.pdf", offline)
    if hashlib.sha256(raw).hexdigest() != sha:
        raise SystemExit(f"{issue}: the file is not the one read on {READ}")
    if issue == "31/22":
        return SCAN.read_text(encoding="utf8").splitlines(), []
    pages = pdf_text.page_lines(raw)
    if issue in TRANSLATED:
        pages = usk.translated(pages, LETTERS)
    return usk.joined_lines([(b, t, [line for line in lines if not RUNNING.match(line.text)]) for b, t, lines in pages])


def body(lines: list[str], ends: tuple[str, str]) -> list[str]:
    """The lines between the last line of the act's title and its number."""
    end = lines.index(ends[1])
    return lines[max(i for i, line in enumerate(lines[:end]) if line == ends[0]) + 1:end]


def base_articles(act: dict, folder: Path, offline: bool) -> list[dict]:
    lines, hyphens = pdf_lines(act["base"], folder, offline)
    text = "\n".join(body(lines, act["end"]) if "end" in act else lines)
    for first, second in hyphens:   # 'dnevne/radno-okupacione' keeps its hyphen; the instruction's three are word breaks
        if f"{first}-{second}" in text and act["base"] == "20/26":
            text = text.replace(f"{first}-{second}", first + second)
    for old, new in act.get("relines", ()):
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    if "amounts" in act:
        text, moved = re.subn(r"\n(?=\d+,\d\d KM\.?(\n|$))", " ", text)
        if moved != act["amounts"]:
            raise SystemExit(f"{moved} amounts on lines of their own")
    articles = split_articles(text.split("\n"))
    kept = "".join("".join([a.get("heading", ""), *a["paragraphs"]]) for a in articles)
    titles = {a.get(k) for a in articles for k in ("part", "section")} - {None}
    lost = "".join(line for line in text.split("\n") if not re.match(r"^Član \d+\.$", line) and not any(line in t for t in titles))
    if "".join(kept.split()) != "".join(lost.split()):
        raise SystemExit("words lost between the text and the articles")
    return articles


def build(key: str, offline: bool, dump: bool) -> None:
    act = ACTS[key]
    folder = ROOT / "corpus" / JURISDICTION / act["slug"]
    articles = base_articles(act, folder, offline)
    if dump:
        for a in articles:
            print(f"== {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
            print(*(f"[{i}] {p}" for i, p in enumerate(a["paragraphs"], 1)), sep="\n")
        return
    log = []
    if act["amendments"]:
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{act['slug']}.json").read_text(encoding="utf8"))
        texts = {n: " ".join(" ".join(body(pdf_lines(n, folder, offline)[0], ends)).split()) for n, ends in act["amendments"].items()}
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    if check_sequence(articles) not in ([], [f"{a} has no text" for a in act.get("repealed", ())]) or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{key}: {count_articles(articles)} articles, {check_sequence(articles)}")
    issues = [act["base"], *act["amendments"]]
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": act["rank"], "gazette": f"Službene novine Kantona Sarajevo {', '.join(issues)}",
        "published": {"issue": act["base"], "date": act["date"][0], "source": f"the date on the gazette page ('{act['date'][1]}')"},
        "source_urls": [FILES[i][0] for i in issues],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
    }
    if "repealed" in act:
        meta["repealed"] = act["repealed"]
    meta["notes"] = act["notes"] + [
        "Extracted by scripts/corpus/ks_veterans.py; enacting clause, title, running headers and signature left out.",
        *(["Edits applied: " + "; ".join(log) + "."] if log else []),
        f"Read {READ}. SHA-256: " + "; ".join(f"{i} {FILES[i][1]}" for i in issues) + "."]
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    print(f"{act['slug']}: {meta['articles']} articles, {len(log)} edits")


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
