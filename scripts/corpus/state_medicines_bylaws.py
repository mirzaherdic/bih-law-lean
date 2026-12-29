#!/usr/bin/env python3
"""Ingests the state bylaws on medicines under the Zakon o lijekovima i medicinskim sredstvima 58/08 (MH-3089).

  python3 scripts/corpus/state_medicines_bylaws.py [--offline] [--only SLUG]

Marketing authorisation 75/11, classification 50/25, labelling 52/26, advertising 40/10, prices 3/17, import without
authorisation and import of high-risk medicines 23/11, humanitarian import 54/14 (act pages of Službeni glasnik BiH on
sluzbenilist.ba), and the Agency's costs 70/09 (the Agency's copy on almbih.gov.ba: the gazette gives no text of 70/09).

Each act page says "Ovaj akt nije unešen na bosanskom jeziku" but carries the Bosnian edition. Each was compared,
paragraph by paragraph with whitespace, hyphens and quotation marks removed, with the text layer of the free
whole-issue PDF (pdf_text.py; the 2010 and 2011 issues decoded with yu_font.decode); FIXES holds what was corrected.
fetch_act.py's splitter runs in-process; --offline re-splits the originals already in raw/.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fetch_act  # noqa: E402

ROOT = HERE.parent.parent
AKT = "https://www.sluzbenilist.ba/page/akt/"
PDF = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={n}&NivoIzdavanja_FK=1&GodinaIzdanja={y}"
ALMBIH = "https://almbih.gov.ba/wp-content/uploads/"
ANNEX = HERE / "transcribed" / "state-aneks-psihotropne-supstance-50-25-52-26.txt"
ANNEX_TITLE = "POPIS PSIHOTROPNIH SUPSTANCI KOJE NISU OZNAČENE ZNAKOM PARAGRAFA (§)"

CHECK = ("Amendment check (2026-12-29, MH-3089): the act lists of Službeni glasnik BiH 2009-2026 (gazette_toc.py --gazette "
         "bih --match LIJEK --match FARMAKO, 2026 to its 89th issue) show no {found}. Issues listing no act whose PDF was not "
         "conclusive are named in corpus/sources/state--medicines.md.")
PAGE = ("Source: the act page {url}, which says 'Ovaj akt nije unešen na bosanskom jeziku' but carries the Bosnian edition. "
        "Compared by paragraph, whitespace, hyphens and quotation marks removed, with the text layer of the free issue PDF "
        "({pdf}): {result}.")
RADIATION = ("the sign for radiopharmaceuticals ({where}) is an image in the source and is written here '☢'")
ANNEX_NOTE = ("Aneks I (35 psychotropic substances not marked with §) is an image on the act page, transcribed by eye from it "
              "(scripts/corpus/transcribed/" + ANNEX.name + "). The annexes of 50/25 and 52/26 list the same substances with the "
              "same names. {cited}")

ACTS = {
    "pravilnik-o-postupku-i-nacinu-davanja-dozvole-za-stavljanje-lijeka-u-promet": {
        "title": "Pravilnik o postupku i načinu davanja dozvole za stavljanje lijeka u promet",
        "gazette": "Službeni glasnik BiH 75/11", "akt": "7iXyEjXU2IQ=", "articles": 79,
        "issue": (75, 2011, "2011-09-20"),
        "result": "no difference, setting aside three foreign words with w or x, which the YU font decoder misreads",
        "found": "amendment or later rulebook of this title",
        "notes": [
            "Adopted by the Minister of Civil Affairs on the proposal of the Agency's Expert Council under čl. 36 st. (1), 37 "
            "st. (6), 41 st. (5) and 44 st. (6) of the Zakon o lijekovima i medicinskim sredstvima 58/08; signed 25. 8. 2011. In "
            "force the eighth day after publication (čl. 79 st. 1), 28. 9. 2011; čl. 79 st. (2) repeals the rulebook of the same "
            "title 15/10 (not ingested; only its opening and final articles read).",
            "Annexes not transcribed: Dodaci I to VII and Prilozi 1 to 3 (čl. 78), 152 page images on the act page: the "
            "documentation requirements, classification of variations, templates and application forms."],
    },
    "pravilnik-o-nacinu-i-postupku-razvrstavanja-lijekova": {
        "title": "Pravilnik o načinu i postupku razvrstavanja lijekova",
        "gazette": "Službeni glasnik BiH 50/25", "akt": "3pgKorgrqDo=", "articles": 16,
        "issue": (50, 2025, "2025-08-22"), "annex": True,
        "fixes": [("čl. 6", 1, "ili gaje potrebno", "ili ga je potrebno"),
                  ("čl. 7", 2, "dokazano daje adekvatna", "dokazano da je adekvatna"),
                  ("čl. 8", 4, "\x01", "☢"),
                  ("čl. 8", 5, "uticaj em", "uticajem"),
                  ("čl. 8", 6, "uticaj em", "uticajem")],
        "result": "no difference; " + RADIATION.format(where="čl. 8 st. (4)") + "; word spaces lost or added by the source are "
                  "corrected in čl. 6 ('ga je'), čl. 7 st. (2) ('da je') and čl. 8 st. (5) and (6) ('uticajem')",
        "found": "amendment",
        "notes": [
            "Adopted by the Agency's Expert Council on the director's proposal under čl. 28 st. (2) of the Zakon o lijekovima i "
            "medicinskim sredstvima 58/08, session of 19. 6. 2025; signed 8. 8. 2025. In force the eighth day after publication "
            "(čl. 16), 30. 8. 2025; holders of authorisations have 180 days to align (čl. 15). Čl. 14 repeals the rulebook 69/14 "
            "(amended by 38/24, which čl. 14 does not name); neither is ingested (of 69/14 only the opening and final articles were read).",
            ANNEX_NOTE.format(cited="Čl. 8 st. (2) cites it as 'prilog 1'."),
            "Čl. 8 st. (1) refers to the 'Pravilnik o sadržaju i načinu označavanja spoljašnjeg i unutrašnjeg pakovanja lijeka' "
            "(40/10, 36/13), since replaced by 52/26.",
            "Printed as in the gazette (not corrected): the headings 'Članak 15.' and 'Članak 16.'; 'namjenjenom', 'mjenjati', "
            "'kvanitativno', 'potojeće', 'sastavnog djela'; čl. 10 numbers its only paragraph '(1)'."],
    },
    "pravilnik-o-sadrzaju-i-nacinu-obiljezavanja-spoljasnjeg-i-unutrasnjeg-pakovanja-lijeka-i-sadrzaju-uputstva-za-pacijenta": {
        "title": "Pravilnik o sadržaju i načinu obilježavanja spoljašnjeg i unutrašnjeg pakovanja lijeka i sadržaju uputstva "
                 "za pacijenta",
        "gazette": "Službeni glasnik BiH 52/26", "akt": "ifgWAgfwgztz5k76kjn45hC8=", "articles": 50,
        "issue": (52, 2026, "2026-07-24"), "annex": True,
        "fixes": [("čl. 45", 2, "\x01", "☢")],
        "spaces": [("pakovanjane dozvoljava", "pakovanja ne dozvoljava"), ("oznaka daje to", "oznaka da je to")],
        "result": "no difference; " + RADIATION.format(where="čl. 45 st. (2) tač. e") + "; word spaces lost by the source are "
                  "corrected in 'pakovanja ne dozvoljava' and 'oznaka da je to' (the Croatian edition prints 'da je')",
        "found": "amendment",
        "notes": [
            "Adopted by the Minister of Civil Affairs on the proposal of the Agency's Expert Council under čl. 71 st. (7) of the "
            "Zakon o lijekovima i medicinskim sredstvima 58/08; signed 26. 6. 2026. In force the eighth day after publication "
            "(čl. 50), 1. 8. 2026; 180 days to align (čl. 47). Čl. 49 repeals the rulebook on the labelling of packaging 40/10 and "
            "its amendment 36/13; neither is ingested (only their final articles were read).",
            ANNEX_NOTE.format(cited="Čl. 45 st. (2) tač. c) and čl. 48 cite it as 'Aneks 1'."),
            "Printed as in the gazette (not corrected): čl. 45 st. (2) tač. a) describes an empty triangle ('prazan trougao') but "
            "prints the full one, '▲', as tač. b) does; 'defmisana' (for 'definisana'), 'koj se', 'raiofarmaceutici', 'sustance', "
            "'rizičnih lijekova,;', 'Podaci o o uslovima'."],
    },
    "pravilnik-o-nacinu-oglasavanja-lijekova-i-medicinskih-sredstava": {
        "title": "Pravilnik o načinu oglašavanja lijekova i medicinskih sredstava",
        "gazette": "Službeni glasnik BiH 40/10", "akt": "5iZQcCHO7G8=", "articles": 27,
        "issue": (40, 2010, "2010-05-17"),
        "fixes": [("čl. 9", 3, "najmanje \ufffd poruke", "najmanje ¼ poruke")],
        "result": "one difference, corrected from the print: čl. 9 st. (3) '¼ poruke', where the page has an unreadable character",
        "found": "amendment or later rulebook on advertising",
        "notes": [
            "Adopted by the Minister of Civil Affairs on the proposal of the Agency's Expert Council under čl. 73 st. 2 and čl. "
            "122 st. 2 of the Zakon o lijekovima i medicinskim sredstvima 58/08; signed 23. 4. 2010. In force the eighth day after "
            "publication (čl. 27), 25. 5. 2010.",
            "Printed as in the gazette (not corrected): 'lijekua', 'lijekovu', 'Besplatani', 'stredstva'."],
    },
    "pravilnik-o-nacinu-kontrole-cijena-nacinu-oblikovanja-cijena-lijekova-i-nacinu-izvjestavanja-o-cijenama-lijekova-u-bosni-i-hercegovini": {
        "title": "Pravilnik o načinu kontrole cijena, načinu oblikovanja cijena lijekova i načinu izvještavanja o cijenama "
                 "lijekova u Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 3/17", "akt": "jyAz7hDsPrs=", "articles": 23,
        "issue": (3, 2017, "2017-01-13"), "signature": "VM broj",
        "result": "no difference",
        "found": "amendment (only decisions on the body supervising its application: 5/19, 35/23, 29/24, 80/26)",
        "notes": [
            "Adopted by the Council of Ministers under čl. 84 st. (2) of the Zakon o lijekovima i medicinskim sredstvima 58/08, "
            "83rd session of 24. 11. 2016. In force the eighth day after publication (čl. 23), 21. 1. 2017. Čl. 22 repeals the "
            "rulebook on the same subject 82/11, which is not ingested (only its final articles were read).",
            "Annexes not transcribed: Obrasci 1, 2 and 3 (čl. 21 st. 3), forms for the calculation and report of wholesale prices, "
            "images on the act page.",
            "Printed as in the gazette (not corrected): 'famakoekonomske'."],
    },
    "pravilnik-o-uslovima-za-uvoz-lijekova-koji-nemaju-dozvolu-za-stavljanje-u-promet-u-bosni-i-hercegovini": {
        "title": "Pravilnik o uslovima za uvoz lijekova koji nemaju dozvolu za stavljanje u promet u Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 23/11", "akt": "Q95fzDGUdFE=", "articles": 12,
        "issue": (23, 2011, "2011-03-29"), "first_part": "UVOD",
        "result": "no difference",
        "found": "amendment or later rulebook on this import",
        "notes": [
            "Adopted by the Minister of Civil Affairs on the proposal of the Agency's Expert Council under čl. 66 st. (9) of the "
            "Zakon o lijekovima i medicinskim sredstvima 58/08; signed 21. 2. 2011. Čl. 12: 'stupa na snagu danom donošenja', i.e. "
            "21. 2. 2011, before its publication on 29. 3. 2011. Čl. 11 ends the entity rulebooks and the Brčko District rulebook "
            "on the subject, without naming them.",
            "Annex not transcribed: Prilog 1, the form for the record of imported medicines, an image on the act page."],
    },
    "odluka-o-postupku-pribavljanja-dozvole-za-uvoz-rizicnih-lijekova-koji-imaju-dozvolu-za-stavljanje-u-promet-u-bosni-i-hercegovini": {
        "title": "Odluka o postupku pribavljanja dozvole za uvoz rizičnih lijekova koji imaju dozvolu za stavljanje u promet u "
                 "Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 23/11", "akt": "V7v7YPDeQ50=", "articles": 4,
        "issue": (23, 2011, "2011-03-29"), "preamble": "Ovom odlukom definiraju se uvjeti",
        "result": "no difference",
        "found": "amendment",
        "notes": [
            "Adopted by the Minister of Civil Affairs on the proposal of the Agency's Expert Council under čl. 66 st. (9) of the "
            "Zakon o lijekovima i medicinskim sredstvima 58/08; signed 21. 2. 2011. Čl. 4: 'stupa na snagu danom donošenja', i.e. "
            "21. 2. 2011, before its publication on 29. 3. 2011. The sentence printed between the title and čl. 1, which states the "
            "subject and defines 'rizični lijekovi', is the entry 'preambula'.",
            "Annex not transcribed: Prilog 1 (Lista 1 and Lista 1A, 23 page images on the act page), a list of authorised high-risk "
            "medicines by name and maker as of 2011, which čl. 3 has the Agency keep up to date."],
    },
    "uputstvo-o-postupanju-u-procedurama-za-uvoz-lijekova-i-medicinskih-sredstava-humanitarnog-karaktera": {
        "title": "Uputstvo o postupanju u procedurama za uvoz lijekova i medicinskih sredstava humanitarnog karaktera za "
                 "područja Bosne i Hercegovine ugrožena prirodnom ili drugom nesrećom",
        "gazette": "Službeni glasnik BiH 54/14", "akt": "6DXMoszslhE=", "articles": 6,
        "issue": (54, 2014, "2014-07-14"), "signature": "VM broj",
        "result": "no difference",
        "found": "amendment",
        "notes": [
            "Adopted by the Council of Ministers under čl. 17 of the Zakon o Vijeću ministara Bosne i Hercegovine, extraordinary "
            "session of 18. 6. 2014, after the floods of May 2014; it does not name the Zakon o lijekovima i medicinskim sredstvima "
            "in its legal basis. Čl. 6: 'stupa na snagu danom donošenja', i.e. 18. 6. 2014, before its publication on 14. 7. 2014. "
            "It sets no end date."],
    },
    "pravilnik-o-vrsti-visini-i-nacinu-placanja-troskova-za-obavljanje-poslova-agencije-za-lijekove-i-medicinska-sredstva-bosne-i-hercegovine": {
        "title": "Pravilnik o vrsti, visini i načinu plaćanja troškova za obavljanje poslova Agencije za lijekove i medicinska "
                 "sredstva Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 70/09", "url": ALMBIH + "2023/09/pravilnik_placanje_70_09_bos.pdf", "articles": 24,
        "issue": (70, 2009, "2009-09-07"), "signature": "SM broj", "leaders": True,
        "found": "amendment",
        "notes": [
            "Adopted by the Council of Ministers under čl. 17 of the Zakon o Vijeću ministara Bosne i Hercegovine and čl. 45, 56 st. "
            "(4), 65 st. (2), 81 st. (5), 106 st. (5), 112 st. (3) and 120 st. (6) of the Zakon o lijekovima i medicinskim "
            "sredstvima 58/08, 94th session of 16. 7. 2009. Čl. 24: 'stupa na snagu danom donošenja', i.e. 16. 7. 2009, before its "
            "publication on 7. 9. 2009.",
            "Source: the Agency's retyped copy " + ALMBIH + "2023/09/pravilnik_placanje_70_09_bos.pdf, headed 'Godina XIII Ponedjeljak, "
            "7. rujna/septembra 2009. godine … bosanski jezik'. NOT the gazette page: sluzbenilist.ba lists the title of 70/09 without "
            "a text, and its issue PDF needs a subscription. The copy's language is mostly Croatian ('Članak', 'stavak', 'izvješća') "
            "with Bosnian forms. All 126 amounts in KM agree, in order, with the Agency's copy of the Serbian edition "
            "(" + ALMBIH + "2023/10/pravilnik_placanje70_09-sr.pdf). Quote its words for a finding only with this caveat.",
            "The dot leaders between an item and its amount are written ' … '.",
            "Printed as in the copy (not corrected): the headings 'Član 1.', 'Član 10.' among 'Članak N.'; 'NAČIN UPLATU SREDSTAVA'; "
            "'izdavnje', 'istovremno', 'IN VITRA', 'IMPLATABILNA', 'dobrom proizvođačka praksom', 'dobrom distributivnim praksom'; "
            "čl. 16 numbers its only paragraph '(1)'; '2000, 00KM', '10.000 , 00 KM'."],
    },
}


def split(slug: str, spec: dict, raw: bytes, name: str) -> list[dict]:
    kind = "application/pdf" if name.endswith(".pdf") else "text/html"
    lines = fetch_act.lines_of(raw, name, kind)
    articles = fetch_act.split_articles(lines)
    ids = [a["article"] for a in articles]
    if ids != [f"čl. {n}" for n in range(1, spec["articles"] + 1)]:
        raise SystemExit(f"{slug}: unexpected articles {ids}")
    by_id = {a["article"]: a for a in articles}
    if spec.get("signature"):
        last = articles[-1]["paragraphs"]
        head, found, _ = last[-1].partition("\n" + spec["signature"])
        if not found:
            raise SystemExit(f"{slug}: no signature {spec['signature']!r}")
        last[-1] = head
    if spec.get("first_part"):
        if spec["first_part"] not in lines or "part" in articles[0]:
            raise SystemExit(f"{slug}: no title {spec['first_part']!r}")
        articles[0] = {"article": "čl. 1", "part": spec["first_part"], "paragraphs": articles[0]["paragraphs"]}
    for art, n, old, new in spec.get("fixes", []):
        paragraphs = by_id[art]["paragraphs"]
        if old not in paragraphs[n - 1]:
            raise SystemExit(f"{slug} {art} st. {n}: {old!r} not found")
        paragraphs[n - 1] = paragraphs[n - 1].replace(old, new)
    for old, new in spec.get("spaces", []):
        hits = [(a, i) for a in articles for i, p in enumerate(a["paragraphs"]) if old in p]
        if len(hits) != 1:
            raise SystemExit(f"{slug}: {old!r} found {len(hits)} times")
        a, i = hits[0]
        a["paragraphs"][i] = a["paragraphs"][i].replace(old, new)
    if spec.get("leaders"):
        for a in articles:
            a["paragraphs"] = [re.sub(r" *(?:\.{3,} *)+", " … ", p) for p in a["paragraphs"]]
    if spec.get("preamble"):
        found = [line for line in lines if line.startswith(spec["preamble"])]
        if len(found) != 1:
            raise SystemExit(f"{slug}: preamble found {len(found)} times")
        articles.insert(0, {"article": "preambula", "paragraphs": found})
    if spec.get("annex"):
        rows = ANNEX.read_text(encoding="utf8").splitlines()
        articles.append({"article": "Aneks I", "heading": ANNEX_TITLE, "paragraphs": rows})
    text = json.dumps(articles, ensure_ascii=False)
    if "\\u0001" in text or "\ufffd" in text:
        raise SystemExit(f"{slug}: unreadable character left")
    return articles


def build(slug: str, offline: bool) -> None:
    spec = ACTS[slug]
    folder = ROOT / "corpus" / "state" / slug
    number, year, date = spec["issue"]
    url = spec.get("url") or AKT + spec["akt"]
    name = f"{number}-{year}" + (".pdf" if url.endswith(".pdf") else ".html")
    raw_file = folder / "raw" / name
    if not offline:
        raw_file.parent.mkdir(parents=True, exist_ok=True)
        raw_file.write_bytes(fetch_act.download(url)[0])
    articles = split(slug, spec, raw_file.read_bytes(), name)
    old = json.loads((folder / "meta.json").read_text(encoding="utf8")) if (folder / "meta.json").exists() else {}
    notes = list(spec["notes"])
    if "akt" in spec:
        notes.insert(1, PAGE.format(url=url, pdf=PDF.format(n=number, y=year), result=spec["result"]))
    notes.append(CHECK.format(found=spec["found"]))
    issue = f"{number}/{year % 100:02}"
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": "bylaw", "gazette": spec["gazette"], "source_urls": [url],
        "fetched_at": old.get("fetched_at") if offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(articles),
        "published": {"issue": issue, "date": date,
                      "source": f"act list of Službeni glasnik BiH {issue} on sluzbenilist.ba (gazette_toc.py, MH-3089)"},
        "notes": notes,
    }
    for key in ("norms_partial", "validity"):
        if old.get(key):
            meta[key] = old[key]
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(folder / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", choices=sorted(ACTS), help="one act")
    args = parser.parse_args()
    for slug in ([args.only] if args.only else ACTS):
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
