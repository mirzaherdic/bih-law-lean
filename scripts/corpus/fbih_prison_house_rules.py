#!/usr/bin/env python3
"""Ingests the house rules of the prisons in Sarajevo (2024) and Zenica (2017), internal acts under čl. 100 of the FBiH law on execution (MH-2909).

  python3 scripts/corpus/fbih_prison_house_rules.py [--offline] [--only SLUG]        --offline: use the originals in raw/

Both are PDFs with a text layer on the prisons' own sites; neither is in the gazette. pdf_text.py drops the hyphen of a compound split at a
line end ('odgoja-/tretmana') and leaves a sentence broken at a page end; 'fixes' puts both right, each with the number of times it occurs.
The bullet signs of the Zenica rules are written '- '. The Zenica rules number no paragraph and cite them by position ('stav 1. ovog člana').
Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fetch_act  # noqa: E402

SARAJEVO = "pravilnik-o-kucnom-redu-kazneno-popravnog-zavoda-poluotvorenog-tipa-sarajevo"
ZENICA = "pravilnik-o-kucnom-redu-kazneno-popravnog-zavoda-zatvorenog-tipa-zenica"
LAW = "corpus/fbih/zakon-o-izvrsenju-krivicnih-sankcija-u-federaciji-bosne-i-hercegovine"
ITEM = re.compile(r"- |\d+[.)] ?\S|[a-g]\) ")   # list items of the Zenica rules
BULLET = re.compile(r"\s*[\ue000-\uf8ff▪]\s*")
SEARCHED = ("Later changes: the prison's site was read on 2026-12-29 and offers this text only; the act lists of Službene novine Federacije BiH 2017–2026 have "
            "no act on it, as expected of an internal act (corpus/sources/fbih--prisons.md, MH-2909).")

ACTS = {
    SARAJEVO: {
        "title": "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo",
        "url": "https://kpzptsa.gov.ba/file/pravilnik/4", "file": "kpz-sarajevo-kucni-red-2024.pdf", "articles": 110,
        "sha256": "00cd3634e14f1a1d94a9a65487b50bf197c15725fe41b035573ce8f734f9bd90",
        "gazette": "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024",
        "start": "I OPŠTE ODREDBE", "end": "Broj: 01-",
        "fixes": [("stimulativnoklasifikacione", "stimulativno-klasifikacione", 1), ("kulturnoprosvjetni rad", "kulturno-prosvjetni rad", 1),
                  ("kulturnoprosvjetnog", "kulturno-prosvjetnog", 1), ("diplomatskokonzularnim", "diplomatsko-konzularnim", 1),
                  ("izdržavanja kazne\nzatvora.", "izdržavanja kazne zatvora.", 1),
                  ("\n(Disciplinski prekršaj\n", "\n(Disciplinski prekršaj)\n", 1), ("\n( Prijem", "\n(Prijem", 2), ("obuća )", "obuća)", 1)],
        "notes": [
            "Internal act of the director of the prison in Sarajevo under čl. 100 of the law on execution (" + LAW + "), 4. 10. 2024, broj 01-02-275-3/24, with "
            "the consent of the Federal Minister of Justice of the same day (broj 04-45-1930-2/24, printed under the signature). In force from the day of the "
            "consent (čl. 109), so 4. 10. 2024. It replaced the house rules 01-12-841/13 of 12. 2. 2014 (čl. 110). It binds this prison only.",
            "Text: the PDF on the prison's site, which has a text layer. Five compounds or sentences broken at a line end were joined, and the title of čl. 69 was given its closing parenthesis (fixes in the recipe).",
            "It was made after the law's latest amendment, 39/24, which its preamble names.",
            "Kept as printed: no headings VIII to XI and XIV, and two headings XV; čl. 58 has two paragraphs (5); unnumbered paragraphs after numbered ones (čl. 11, 54, "
            "105); a full stop after 'člana.' in čl. 69; čl. 50 st. 13 cites čl. 72 'stav (1) tačka u)', "
            "whose list ends at i); čl. 95 items 1) and 2) describe the same case and differ in the consequence (in the second, the Zenica rules, čl. 167 b, have 'se "
            "vrati na vrijeme'); 'spovedena', 'u avod' (čl. 95), 'sugurnost' (čl. 96), 'nevedenim' (čl. 53), 'POŠILJKI' in heading VII.",
            "It relies on a rulebook of the Minister, 15/99 (clothing, food, discipline, solitary confinement), and on the prison's rulebook on classification; no text of "
            "either was found (corpus/sources/several--criminal-bylaws.md).",
            SEARCHED,
        ]},
    ZENICA: {
        "title": "Pravilnik o kućnom redu Kazneno-popravnog zavoda zatvorenog tipa Zenica",
        "url": "https://kpzzt.gov.ba/wp-content/uploads/2024/10/Pravilnik-o-kucnom-redu-vazeci.pdf", "file": "kpz-zenica-kucni-red-2017.pdf", "articles": 211,
        "sha256": "6a9970c32d3c7bbb43405f9aadd00d79a8a974810e273d1325bcb9cb2b7b87e0",
        "gazette": "not in the gazette: website of the prison in Zenica, broj 01-02-5103/17 of 7. 12. 2017",
        "start": "I. OSNOVNE ODREDBE", "end": "Br. 01-02-", "position": True, "subtitle": (180, "3. Organizacija sportskog života"),
        "fixes": [("odgojatretmana", "odgoja-tretmana", 3), ("stimulativnoklasifikacione", "stimulativno-klasifikacione", 1),
                  ("policijestraže", "policije-straže", 1), ("policajcastražara", "policajca-stražara", 1), ("prodavnicu— kantinu", "prodavnicu—kantinu", 1),
                  ("kazne samice,\nmjere", "kazne samice, mjere", 1)],
        "notes": [
            "Internal act of the director of the prison in Zenica under čl. 100 of the law on execution (" + LAW + "), 7. 12. 2017, broj 01-02-5103/17, with the consent of "
            "the Federal Minister of Justice. In force from the day of the consent (čl. 211), which the text does not give. It replaced the "
            "house rules 01-12-2108/01-2 of 28. 6. 2001 (čl. 210). It binds this prison only.",
            "Text: the PDF on the prison's site, named 'vazeci' (in force) and put there on 22. 10. 2024; it has a text layer. Eight compounds or sentences broken at a "
            "line end were joined (fixes in the recipe); bullet signs are written '- '.",
            "The paragraphs carry no numbers and are cited by position ('stav 1. ovog člana'); each entry of 'paragraphs' is one paragraph, its list items included.",
            "**Older than the law's amendment 39/24** (29. 5. 2024), and its preamble names the law up to 42/11. Compare each rule with the law in force.",
            "The form for telephone numbers, 'sastavni dio ovog Pravilnika' (čl. 67), is not in the PDF.",
            "Kept as printed: čl. 73 st. 4 cites the parcel of 'stava 4', which is in st. 3; čl. 20 says twice that data go into the form; čl. 129 and 130 open with "
            "almost the same sentence; čl. 70 'izuzev petka i subote/nedjelja i ponedjeljak'; čl. 71 'zastupa u skladu.' breaks off; čl. 197 ends with two full stops; "
            "'pravede' (čl. 133), 'Odjseka' (čl. 66, 132), 'ekonomske polove' (čl. 138), 'Novčanaa' (čl. 145), 'u sladu' (čl. 63), 'određeuje' (čl. 36), "
            "'odgoja tretmana' beside 'odgoja-tretmana'.",
            "It relies on a rulebook of the Minister, 15/99 (clothing, discipline, solitary confinement), and on the prison's rulebook on classification; no text of either "
            "was found (corpus/sources/several--criminal-bylaws.md).",
            SEARCHED,
        ]},
}


def original(folder: Path, spec: dict, offline: bool) -> bytes:
    """The PDF, checked against the SHA-256 of the copy that was read."""
    file = folder / "raw" / spec["file"]
    if not offline:
        request = urllib.request.Request(spec["url"], headers={"User-Agent": fetch_act.USER_AGENT})
        with urllib.request.urlopen(request, timeout=60) as response:
            data = response.read()
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_bytes(data)
    data = file.read_bytes()
    if hashlib.sha256(data).hexdigest() != spec["sha256"]:
        raise SystemExit(f"{spec['url']}: the file changed; read it for amendments before building")
    return data


def act_lines(data: bytes, spec: dict) -> list[str]:
    """The act's lines from the first division title after the enacting words to the line before its number."""
    text = "\n".join(fetch_act.lines_of(data, spec["file"], "application/pdf"))
    text = text[text.index("Na osnovu člana 100."):]
    text = text[text.index("\n" + spec["start"]) + 1:text.index("\n" + spec["end"])]
    for broken, whole, count in spec["fixes"]:
        if text.count(broken) != count:
            raise SystemExit(f"{broken!r} occurs {text.count(broken)} times, not {count}")
        text = text.replace(broken, whole)
    return BULLET.sub("\n- ", text).split("\n")


def build(slug: str, offline: bool) -> None:
    spec = ACTS[slug]
    folder = fetch_act.ROOT / "corpus" / "fbih" / slug
    lines = act_lines(original(folder, spec, offline), spec)
    position = spec.get("position", False)
    articles = fetch_act.split_articles(lines, line_paragraphs=position, list_item=ITEM if position else None)
    under = spec.get("subtitle")   # a sub-title the splitter leaves in the article before it, whose list ends in a comma
    if under:
        before, after = articles[under[0] - 1], articles[under[0]]
        text, _, title = before["paragraphs"][-1].rpartition("\n")
        if title != under[1]:
            raise SystemExit(f"{slug}: {under[1]!r} is not at the end of čl. {under[0]}")
        before["paragraphs"][-1], after["section"] = text, title
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, spec["articles"] + 1)]:
        raise SystemExit(f"{slug}: articles out of order")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": spec["title"], "jurisdiction": "fbih", "rank": "bylaw", "gazette": spec["gazette"], "source_urls": [spec["url"]],
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at") else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": len(articles), "notes": spec["notes"],
    }
    if position:
        meta["paragraphs_by_position"] = True
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    (folder / "domains.json").write_text(json.dumps({"domains": ["Criminal law and procedure"], "reviewed_in": "MH-2909"}, ensure_ascii=False, indent=2) + "\n",
                                         encoding="utf8")
    print(f"corpus/fbih/{slug}: {len(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", choices=sorted(ACTS), action="append", help="build this act only")
    args = parser.parse_args()
    for slug in args.only or ACTS:
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
