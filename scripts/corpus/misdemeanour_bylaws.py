#!/usr/bin/env python3
"""Ingests the bylaws on the misdemeanour record, the request to open proceedings and ne bis in idem (MH-2840).

  python3 scripts/corpus/misdemeanour_bylaws.py [--offline]        --offline: use the originals in raw/

State: 43/18 and 66/21 from the act pages of sluzbenilist.ba, each line found in the free PDF of the issue; 5/10 from the Bosnian
text in the PDF of its issue (Latin YU font), as its act page has the Croatian edition only. FBiH: 105/14 from the gazette page
posted by the Ministry of the Interior of Kanton Sarajevo. Forms 1 to 8 of 43/18 are images on its act page, transcribed in
scripts/corpus/transcribed/. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import state_travel_document_rules as rules  # noqa: E402
import yu_font  # noqa: E402

FORMS = "state-pravilnik-o-sadrzaju-i-nacinu-vodjenja-prekrsajne-evidencije-43-18-obrasci.txt"
KS = "https://mup.ks.gov.ba/sites/default/files/2023-05/pravilnik_o_obrasc_zahtj_za_pokr_prek_postupka_105_14.pdf"
REQUEST = "pravilnik-o-obrascu-zahtjeva-za-pokretanje-prekrsajnog-postupka"
NO_AMENDMENT = ("Amendments: the act lists of {} (patterns PREKRŠAJ, NOVČANIH KAZN, NE BIS IN IDEM; pages fetched between 24 and 29. 12. "
                "2026) show no act that amends or repeals it. Issues whose list is empty: {}.")
BIH = "2010 to 2026 are in corpus/sources/state--criminal-law.md, 'Misdemeanour bylaws (MH-2840)'"
ACTS = {
    "state/pravilnik-o-sadrzaju-i-nacinu-vodjenja-prekrsajne-evidencije": {
        "title": "Pravilnik o sadržaju i načinu vođenja prekršajne evidencije", "issue": "43/18", "akt": "L5Hz07OxZQ0=",
        "date": "2018-06-26", "shown": "26.6.2018.", "articles": 14, "forms": 8,
        "notes": [
            "Bylaw of the Minister of Justice of BiH under čl. 37 of the Zakon o prekršajima (corpus/state/zakon-o-prekrsajima), signed 12. 6. "
            "2018, Broj 06-02-2-2250/18; in force on the eighth day after publication (čl. 14). čl. 13 repeals the rulebook of the same title "
            "25/09, not in corpus/.",
            "Text: the act page of sluzbenilist.ba (it says 'Ovaj akt nije unešen na bosanskom jeziku', but prints the Bosnian text), every line "
            "found in the free PDF of the issue, dashes, quotation marks and spaces apart.",
            "Forms 1 to 8 (čl. 8 st. 3) are images on the act page, transcribed by hand as the entries 'Obrazac broj 1' to 'Obrazac broj 8'.",
            "Kept as printed: the preamble cites čl. 37 st. (5) of the law, whose st. (6) in corpus/ gives the power; čl. 9 st. (2) cites čl. 37 "
            "st. (2) and (3), where st. (3) and (4) of the text in corpus/ speak of entering and deleting; čl. 11 st. (2) cites 'člana 2 stav (2) "
            "tačka b)', but the points are in st. (1); čl. 3 st. (4) has a second, unnumbered paragraph.",
            "čl. 3 and 11 refer to the Zakon o zaštiti ličnih podataka 49/06, since replaced by 12/25.",
            NO_AMENDMENT.format("Službeni glasnik BiH 2018–2026", BIH)]},
    f"state/{REQUEST}": {
        "title": "Pravilnik o obrascu zahtjeva za pokretanje prekršajnog postupka", "issue": "5/10", "akt": "8W9Eeuw5avw=",
        "date": "2010-01-25", "shown": "25.1.2010.", "articles": 6,
        "notes": [
            "Bylaw of the Minister of Justice of BiH under čl. 35 st. (1) of the Zakon o prekršajima (corpus/state/zakon-o-prekrsajima), signed "
            "4. 1. 2010, Broj 05-02-2-08/10. čl. 6: it enters into force on the day of adoption, three weeks before its publication.",
            "Text: the Bosnian text in the free PDF of the issue (Latin YU font, yu_font.decode); the act page has the Croatian edition only, "
            "with the same articles, paragraphs and points. In čl. 6 the PDF's text layer has no spaces in the first line; they are put in.",
            "The form itself (one page, an image) is not ingested: it has blanks for the data of čl. 3 and no rule of its own.",
            NO_AMENDMENT.format("Službeni glasnik BiH 2010–2026", BIH)]},
    "state/uputstvo-za-postupanje-u-krivicnim-i-prekrsajnim-predmetima-u-situacijama-kada-postoji-mogucnost-povrede-nacela-ne-bis-in-idem": {
        "title": "Uputstvo za postupanje u krivičnim i prekršajnim predmetima u situacijama kada postoji mogućnost povrede načela ne bis in idem",
        "issue": "66/21", "akt": "zYW7ra5SWds=", "date": "2021-10-29", "shown": "29.10.2021.", "articles": 13,
        "notes": [
            "Instruction of the Director of the Indirect Taxation Authority under čl. 15 of the Zakon o Upravi za indirektno oporezivanje 89/05 "
            "and čl. 61 st. (2) of the Zakon o upravi, signed 13. 10. 2021, Broj 01-02-2-1175-11/21; in force on the eighth day after publication "
            "(čl. 13). čl. 12 repeals the instruction of the same title 64/16, not in corpus/. It is not made under the misdemeanour law, but "
            "says when the Authority may open misdemeanour proceedings.",
            "Text: the act page of sluzbenilist.ba, every line found in the free PDF of the issue, dashes, quotation marks and spaces apart.",
            "Kept as printed: 'sudska oduka' (čl. 3), 'je sastavni je dio' (čl. 6 st. 3).",
            "The form of the notice (čl. 6 st. 3; one page, an image) is not ingested: it has blanks for the data of čl. 6 st. (1) and no rule of "
            "its own.",
            NO_AMENDMENT.format("Službeni glasnik BiH 2021–2026", BIH)]},
    f"fbih/{REQUEST}": {
        "title": "Pravilnik o obrascu zahtjeva za pokretanje prekršajnog postupka", "issue": "105/14", "pdf": KS,
        "date": "2014-12-26", "shown": "26.12.2014.", "articles": 6,
        "notes": [
            "Bylaw of the Federal Ministry of Justice under čl. 62 st. (1) of the Zakon o prekršajima 63/14 (corpus/fbih/zakon-o-prekrsajima), "
            "signed 12. 11. 2014, Broj 02-49-7948/14; in force on the eighth day after publication (čl. 6). It does not repeal the rulebook of the "
            "same title 15/14, made under the earlier law 31/06.",
            "Text: page 59 of Službene novine Federacije BiH 105/14, Bosnian text, posted by the Ministry of the Interior of Kanton Sarajevo "
            "(mup.ks.gov.ba/propisi_svi), text layer.",
            "Kept as printed: 'indentifikacioni' (čl. 3 d), 'obrazca' (čl. 5).",
            "The form itself (page 60, an image) is not ingested: it has blanks for the data of čl. 3 and no rule of its own.",
            NO_AMENDMENT.format("Službene novine Federacije BiH 2014–2026", "2018: 90; 2019: 59, 61; 2022: 4, 5")]},
}


def between(lines: list[str], first: str) -> list[str]:
    """The first act that opens with the words `first`, to the line before its number."""
    start = next(i for i, line in enumerate(lines) if line.startswith(first))
    end = next(i for i, line in enumerate(lines) if i > start and rules.END.match(line))
    return lines[start:end]


def act_lines(folder: Path, spec: dict, offline: bool) -> tuple[list[str], list[str]]:
    if "pdf" in spec:
        lines = pdf_text.pdf_lines(rules.raw(folder, "105-14.pdf", spec["pdf"], offline))
        return between(lines, "Na osnovu člana 62."), [spec["pdf"]]
    urls = [rules.AKT + spec["akt"], rules.issue_url(spec["issue"])]
    if spec["issue"] != "5/10":
        return rules.gazette_page(folder, spec["akt"], spec["issue"], offline), urls
    data = rules.raw(folder, "5-10.pdf", urls[1], offline)
    lines = between([yu_font.decode(line) for line in pdf_text.pdf_lines(data)], "Na osnovu člana 35. stav (1) Zakona o prekršajima")
    run, spaced = "OvajPravilnikstupanasnagudanomdonošenja,aobjavitće se", "Ovaj Pravilnik stupa na snagu danom donošenja, a objavit će se"
    if sum(line.count(run) for line in lines) != 1:
        raise SystemExit("5/10 čl. 6: the line without spaces is not there")
    return [line.replace(run, spaced) for line in lines], urls


def forms() -> list[dict]:
    """The printed forms as entries after the articles: one paragraph per line of the transcription (its head says how)."""
    out: list[dict] = []
    for line in (HERE / "transcribed" / FORMS).read_text(encoding="utf8").splitlines():
        if line.startswith("=== "):
            entry, _, heading = line[4:].partition(": ")
            out.append({"article": entry, "heading": heading, "paragraphs": []})
        elif not line.startswith("#"):
            out[-1]["paragraphs"].append(line)
    return out


def build(act: str, spec: dict, offline: bool) -> None:
    folder = fetch_act.ROOT / "corpus" / act
    lines, urls = act_lines(folder, spec, offline)
    articles = rules.split(lines)
    entries = articles + (forms() if spec.get("forms") else [])
    if len(articles) != spec["articles"] or len(entries) != len(articles) + spec.get("forms", 0):
        raise SystemExit(f"{act}: {len(articles)} articles, {len(entries)} entries")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    state = act.startswith("state/")
    meta = {
        "title": spec["title"], "jurisdiction": act.split("/")[0], "rank": "bylaw",
        "gazette": ("Službeni glasnik BiH " if state else "Službene novine Federacije BiH ") + spec["issue"],
        "source_urls": urls,
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(entries),
        "published": {"issue": spec["issue"], "date": spec["date"],
                      "source": f"the act list of the issue on sluzbenilist.ba ('broj {spec['issue']} [{spec['shown']}]')"},
        "notes": spec["notes"],
    }
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for entry in entries:
            out.write(json.dumps(entry, ensure_ascii=False) + "\n")
    print(f"corpus/{act}: {len(articles)} articles, {spec.get('forms', 0)} forms")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    offline = parser.parse_args().offline
    for act, spec in ACTS.items():
        build(act, spec, offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
