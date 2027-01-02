#!/usr/bin/env python3
"""Ingests the Central Bank's decisions on payment systems, settlement finality, instant payments and cash (MH-3134).

  python3 scripts/corpus/state_payment_systems.py [--offline] [--only SLUG]        --offline: split the originals in raw/

Eight decisions of the Governing Board (Upravno vijeće) of the Centralna banka BiH, from their act pages in Službeni glasnik BiH on
sluzbenilist.ba. Each page says "Ovaj akt nije unešen na bosanskom jeziku" but carries the Bosnian edition. Every line of every page,
the amending acts' too, was looked for in the text layer of the free issue PDF (pdf_text.py; spaces, hyphens and quotation marks
apart); "fixes" holds what was corrected from the print. Amending acts are applied by amend.py
(scripts/corpus/amendments/state-<slug>.json); each inserted text must occur in the amending act's page. Annexes are images in the
source, transcribed by eye in scripts/corpus/transcribed/. Python 3 standard library only.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402

ROOT = HERE.parent.parent
AKT = "https://www.sluzbenilist.ba/page/akt/"
PDF = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={n}&NivoIzdavanja_FK=1&GodinaIzdanja={y}"
REGISTER = "https://www.cbbh.ba/RegistryRegulations?lang=bs"
CHECK = ("Amendment check (2027-01-01, MH-3134): all acts of the Central Bank in the act lists of Službeni glasnik BiH 2001-2026 "
         "(gazette_toc.py --gazette bih --match . --body 'CENTRALNA BANKA', 2026 to its 90th issue) show {found}; the Bank's public "
         "register of regulations (" + REGISTER + ") lists the decision with the same gazette numbers. Issues listing no act whose PDF "
         "was not conclusive are named in corpus/sources/state--banking.md.")
PAGE = ("Source: the act page{s} {urls}, which say{v} 'Ovaj akt nije unešen na bosanskom jeziku' but carr{c} the Bosnian edition. Every "
        "line was looked for in the text layer of the free issue PDF ({pdfs}), spaces, hyphens and quotation marks apart: {result}.")

ACTS = {
    "odluka-o-nadgledanju-funkcionisanja-platnih-sistema": {
        "title": "Odluka o nadgledanju funkcionisanja platnih sistema",
        "issues": [("76/22", "2022-11-18", "K3gztz5k76kjn45hq9gdohz4nh78h77MeI=")], "articles": 22,
        "result": "no difference in the articles",
        "found": "no amendment",
        "notes": [
            "Decision UV-122-01-1-1909-9/22 of 27. 10. 2022 under čl. 2 st. 3 tač. c, čl. 7 tač. b, čl. 58 and 70 of the Zakon o Centralnoj "
            "banci. In force the eighth day after publication, 26. 11. 2022, and applied from 1. 1. 2023 (čl. 22 st. 1).",
            "Čl. 6 st. 2 and čl. 21 announce a decision on the methodology of oversight. It and the decision on the data that operators "
            "report (14. 8. 2024) are published only on the Bank's site (cbbh.ba/Content/Read/1240), not in Službeni glasnik BiH; "
            "they are acts of their own (state_payment_oversight.py, MH-3411).",
            "Kept as printed: 'operator' beside 'operater' (čl. 9, 17); čl. 7 st. 3 takes over principles 1 to 5, 7 to 9, 12, 13, 15 to 19 and "
            "21 to 23 of the 'Principi za infrastrukturu finansijskog tržišta', not all of them."],
    },
    "odluka-o-konacnosti-poravnanja-u-platnim-sistemima": {
        "title": "Odluka o konačnosti poravnanja u platnim sistemima",
        "issues": [("39/25", "2025-07-04", "v7AaVl3DXzQ=")], "articles": 50,
        "result": "no difference",
        "found": "no amendment",
        "notes": [
            "Decision UV-122-02-1-1177-3/25, adopted at the session of 4. 6. 2025 and signed 26. 6. 2025, under čl. VII of the Constitution of "
            "BiH and čl. 2 st. 3 tač. c, čl. 7 st. 1 tač. b and čl. 70 of the Zakon o Centralnoj banci. In force the eighth day after "
            "publication, 12. 7. 2025 (čl. 50 st. 1).",
            "Čl. 49 st. 1 counts six months 'od dana početka primjene ove odluke' for the Bank's other rules to be aligned, but čl. 50 names "
            "no day of application apart from the entry into force. Until they are aligned this decision prevails over them (čl. 49 st. 2).",
            "Kept as printed: 'a imaju imaju rodno značenje' (čl. 2 st. 2), 'pravilima rada rada' (čl. 6 st. 2), 'ovog članka' (čl. 13 "
            "st. 8), 'Mjerodovno', 'insloventnosti' (title of čl. 34), 'Centralna baka' (čl. 45 st. 3), 'neposrednog naloga' where the "
            "inspection is meant (čl. 40 st. 1), 'off side nadzor' (čl. 39 st. 2), 'kvalifikovanog djela' (čl. 10) for the "
            "'kvalifikovano učešće' of čl. 9."],
    },
    "odluka-o-uspostavljanju-instant-platnog-sistema-bosne-i-hercegovine": {
        "title": "Odluka o uspostavljanju Instant platnog sistema Bosne i Hercegovine",
        "issues": [("50/26", "2026-07-17", "XkQRzvPgztz5k76kjn45hvpw=")], "articles": 5,
        "result": "no difference",
        "found": "no amendment",
        "notes": [
            "Decision UV-122-02-1-1024-4/26 of 10. 7. 2026 under čl. 2 st. 3 tač. c and čl. 7 st. 1 tač. b of the Zakon o Centralnoj banci and "
            "čl. 7 of the decision on settlement finality 39/25. In force the day after publication, 18. 7. 2026 (čl. 5 st. 1).",
            "Kept as printed: čl. 1 numbers its only paragraph '(1)'; it calls the system 'sistemski bitan', where čl. 6 of the decision on "
            "oversight 76/22 says 'sistemski značajan'."],
    },
    "odluka-o-pravilima-rada-sistema-instant-placanja-centralne-banke-bosne-i-hercegovine": {
        "title": "Odluka o pravilima rada sistema instant plaćanja Centralne banke Bosne i Hercegovine",
        "issues": [("50/26", "2026-07-17", "ohz4nh78h77o8FKfOhmrI=")], "articles": 41,
        "annexes": "state-pravila-rada-ips-50-26.txt", "headings": {"čl. 4": "Učesnici IPS BiH"},
        "result": "no difference",
        "found": "no amendment",
        "notes": [
            "Decision UV-122-02-1-1024-6/26 of 10. 7. 2026 under čl. 2 st. 3 tač. c and čl. 7 st. 1 tač. b of the Zakon o Centralnoj banci and "
            "čl. 7 of the decision on settlement finality 39/25. In force the day after publication, 18. 7. 2026 (čl. 41). Banks with "
            "at least a million transactions from 1. 1. to 30. 6. 2026 must take part from 1. 1. 2027 (čl. 7 st. 1).",
            "Prilog 1 to 3 are images on the act page, transcribed by eye (scripts/corpus/transcribed/state-pravila-rada-ips-50-26.txt): two "
            "forms and the parameters of čl. 9 st. 4. Prilog 2 draws a grid of boxes before each application and right; the rights of "
            "the TIPS application stand in one paragraph here.",
            "Printed so, and not corrected: Prilog 3 gives 5 seconds as 'Maksimalno vrijeme izvršenja za instant plaćanja', čl. 12 'maksimalnom "
            "vremenu za okončanje transakcije od 10 sekundi' (the 'hard timeout' of Prilog 3).",
            "Kept as printed: čl. 25 has no paragraph (2); the title of čl. 4 stands without brackets; 'ovih pravila rada' for this decision; "
            "'IPS CBBiH' (čl. 8 st. 1); 'pozdanost' (čl. 2 st. 2), 'nesuklađenost' (čl. 35). Prilog 1 calls the decision 'Odluka o "
            "operativnim pravilima za IPS BiH'."],
    },
    "odluka-o-utvrdjivanju-operativnih-pravila-za-bruto-poravnanje-u-realnom-vremenu": {
        "title": "Odluka o utvrđivanju operativnih pravila za bruto poravnanje u realnom vremenu",
        "issues": [("31/16", "2016-04-29", "LAOaz1RVm94="), ("37/19", "2019-05-28", "pTx47mAnngg="), ("9/26", "2026-02-06", "2fbtqINF1Yw=")],
        "articles": 24, "signature": "UV-122-01-1-22/16",
        "result": "one difference, corrected from the print: 'obezbijedi' for 'obezbjedi' (čl. 6a tač. a)",
        "found": "37/19 and 9/26 as its only amendments",
        "notes": [
            "Decision UV-122-01-1-22/16 of 31. 3. 2016 under čl. 2 st. 3 tač. c and čl. 7 st. 1 tač. b of the Zakon o Centralnoj banci; in force 15 "
            "days after publication, 14. 5. 2016 (čl. 24). Amended by 37/19 (22. 5. 2019; in force 29. 5. 2019, applied from 1. 6. 2019) and "
            "9/26 (20. 12. 2025; in force the eighth day after publication, 14. 2. 2026).",
            "37/19 čl. 2 deletes čl. 3 st. (3) without renumbering: the article goes from (2) to (4).",
            "Čl. 12 st. 3 and 4 (9/26) leave the change to SWIFT MX messages to the Governor. The Bank's notice to all banks "
            "(cbbh.ba/content/DownloadAttachment/?id=2c887427-0e51-4f92-a0f5-9d1685bd2b02, read from its scanned text layer) sets it at 2. 11. "
            "2026, so st. 3 (MT messages) has applied only until then.",
            "Čl. 18 st. 5 no longer gives the participant 15 minutes to find the money: 37/19 čl. 5 has the Bank move it from the reserve "
            "account.",
            "Kept as printed: 'BPVR-a' (čl. 6 st. 3), 'prenos sredstva' (čl. 18 st. 5), 'otvora račun' (čl. 6b st. 2); the last sentence of čl. 18 "
            "has no number and is kept in st. 7; čl. 9 ends without a full stop."],
    },
    "odluka-o-operativnim-pravilima-za-zirokliring-sistem": {
        "title": "Odluka o operativnim pravilima za žirokliring sistem",
        "issues": [("37/19", "2019-05-28", "WAVX2l4FhlE="), ("9/26", "2026-02-06", "vGNeNttPMYw=")], "articles": 25,
        "annexes": "state-obrasci-zirokliring-37-19.txt",
        "fixes": [("čl. 7", 4, "može izmjeniti", "može izmijeniti")], "headings": {"čl. 8": "(Odgovornost za štetu nastalu u radu žirokliringa)"},
        "result": "two differences, corrected from the print: 'izmijeniti' for 'izmjeniti' (čl. 7 st. 4) and 'Odgovornost' for 'Ogovornost' "
                  "(title of čl. 8)",
        "found": "9/26 as its only amendment",
        "notes": [
            "Decision UV-122-01-1-1405-4/19 of 22. 5. 2019 under čl. 2 st. 3 tač. c and čl. 7 st. 1 tač. b of the Zakon o Centralnoj banci; in force "
            "the day after publication, 29. 5. 2019, and applied from 1. 6. 2019 (čl. 25). Čl. 24 ends the rules of the same subject 31/16 "
            "with 9/17 (not ingested). Amended by 9/26 (20. 12. 2025; in force 14. 2. 2026).",
            "9/26 čl. 1 adds to čl. 4 'stav (4) koji glasi', but the text it gives is numbered '(5)'. It is kept so: čl. 4 goes from (3) to (5).",
            "The four forms that are part of the decision (čl. 9 st. 1 tač. e and h, čl. 17 st. 3, čl. 23 st. 2) are images on the act page, "
            "transcribed by eye (scripts/corpus/transcribed/state-obrasci-zirokliring-37-19.txt). They carry no number: Obrazac 1 to 4 "
            "is our numbering, in their order.",
            "The Governor's decisions under čl. 4 st. 3 (daily schedule, 10. 6. 2019) and čl. 5 st. 3 (computers, reserve site) are on the Bank's "
            "site only (cbbh.ba/Content/Read/1241); operational, not ingested.",
            "Kept as printed: 'orginalni' (čl. 3 st. 4), 'računim' (čl. 12 st. 2), 'banake' (čl. 20 st. 2); čl. 12 st. 2 lists tač. c) after "
            "the dashes of tač. b), as a sentence of its own."],
    },
    "odluka-o-kupovini-i-prodaji-efektivnog-stranog-novca-za-devizna-sredstva-komercijalnim-bankama": {
        "title": "Odluka o kupovini i prodaji efektivnog stranog novca za devizna sredstva komercijalnim bankama",
        "issues": [("64/18", "2018-09-18", "inDSKsDbA64="), ("22/21", "2021-04-13", "vvJnzikQwDg=")], "articles": 7,
        "fixes": [("čl. 2", 1, "deviznih sredstva.", "deviznih sredstava."), ("čl. 5", 1, "deviznih sredstva ", "deviznih sredstava ")],
        "result": "one difference, corrected from the print: 'deviznih sredstava' for 'deviznih sredstva' (čl. 2 st. 1, čl. 5 st. 1; the PDF's "
                  "text layer has a Cyrillic letter there, which the page lost)",
        "found": "22/21 as its only amendment",
        "notes": [
            "Decision UV-122-01-1-73/18 of 29. 8. 2018 under čl. 2 st. 4 tač. b, čl. 7 st. 1 tač. b and čl. 70 of the Zakon o Centralnoj banci; in "
            "force the eighth day after publication, 26. 9. 2018, and applied from 1. 10. 2018 (čl. 7). Amended by 22/21 (29. 3. 2021; in "
            "force 21. 4. 2021, applied from 1. 5. 2021).",
            "MH-118 left this decision out as operational. It is ingested because it sets duties and time limits for banks.",
            "Čl. 4 st. 6 (22/21) no longer requires the bank to give the reason for an earlier execution."],
    },
    "odluka-o-kupovini-i-prodaji-konvertibilnih-maraka-komercijalnim-bankama": {
        "title": "Odluka o kupovini i prodaji konvertibilnih maraka komercijalnim bankama",
        "issues": [("64/18", "2018-09-18", "y9Wp1KWfEys="), ("22/21", "2021-04-13", "Jb0ohz4nh78h7751Ta1rk=")], "articles": 7,
        "fixes": [("čl. 5", 1, "deviznih sredstva ", "deviznih sredstava ")],
        "result": "one difference, corrected from the print: 'deviznih sredstava' for 'deviznih sredstva' (čl. 5 st. 1)",
        "found": "22/21 as its only amendment",
        "notes": [
            "Decision UV-122-01-1-74/18 of 29. 8. 2018 under čl. 7 st. 1 tač. b, čl. 33 and 70 of the Zakon o Centralnoj banci; in force the "
            "eighth day after publication, 26. 9. 2018, and applied from 1. 10. 2018 (čl. 7). Amended by 22/21 (29. 3. 2021; in force "
            "21. 4. 2021, applied from 1. 5. 2021), which renumbers čl. 4 st. 8 to 11 as 9 to 12 and čl. 5 st. 7 as 8.",
            "MH-118 left this decision out as operational. It is ingested because it sets duties and time limits for banks.",
            "Kept as printed: 'nalogu/instrukciji za uplati' (čl. 5 st. 4)."],
    },
}


def squeeze(text: str) -> str:
    return re.sub(r"[\s\"“”„'’]", "", text)


def annexes(name: str) -> list[dict]:
    entries = []
    for line in (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines():
        if line.startswith("=== "):
            article, heading = line[4:].split(" | ")
            entries.append({"article": article, "heading": heading, "paragraphs": []})
        else:
            entries[-1]["paragraphs"].append(line)
    return entries


def inserted(edit: dict) -> list[str]:
    if edit["op"] == "insert_article":
        return [edit["article"]["heading"], *edit["article"]["paragraphs"]]
    return edit.get("paragraphs") or ([edit["text"]] if "text" in edit else [])


def build(slug: str, offline: bool) -> None:
    spec = ACTS[slug]
    folder = ROOT / "corpus" / "state" / slug
    pages, urls = [], []
    for issue, _, akt in spec["issues"]:
        file = folder / "raw" / (issue.replace("/", "-") + ".html")
        urls.append(AKT + akt)
        if not offline:
            file.parent.mkdir(parents=True, exist_ok=True)
            file.write_bytes(fetch_act.download(urls[-1])[0])
        pages.append(fetch_act.lines_of(file.read_bytes(), file.name, "text/html"))
    articles = fetch_act.split_articles(pages[0])
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, spec["articles"] + 1)]:
        raise SystemExit(f"{slug}: unexpected articles")
    by_id = {a["article"]: a for a in articles}
    if spec.get("signature"):
        head, found, _ = articles[-1]["paragraphs"][-1].partition("\n" + spec["signature"])
        if not found:
            raise SystemExit(f"{slug}: no signature")
        articles[-1]["paragraphs"][-1] = head
    for ident, heading in spec.get("headings", {}).items():
        if by_id[ident]["paragraphs"][0] == heading:  # a title printed without brackets
            del by_id[ident]["paragraphs"][0]
        elif "heading" not in by_id[ident]:
            raise SystemExit(f"{slug} {ident}: title not found")
        by_id[ident]["heading"] = heading
    for ident, n, old, new in spec.get("fixes", []):
        if by_id[ident]["paragraphs"][n - 1].count(old) != 1:
            raise SystemExit(f"{slug} {ident} st. {n}: {old!r} not found")
        by_id[ident]["paragraphs"][n - 1] = by_id[ident]["paragraphs"][n - 1].replace(old, new)
    notes = [spec["notes"][0], PAGE.format(
        s="s" * (len(urls) > 1), v="" if len(urls) > 1 else "s", c="y" if len(urls) > 1 else "ies", urls=", ".join(urls),
        pdfs=", ".join(PDF.format(n=i.split("/")[0], y="20" + i.split("/")[1]) for i, *_ in spec["issues"]), result=spec["result"])]
    if len(pages) > 1:
        edits_file = HERE / "amendments" / f"state-{slug}.json"
        edits = json.loads(edits_file.read_text(encoding="utf8"))
        for edit in edits:
            number = [i for i, *_ in spec["issues"]].index(edit["by"].split()[0])
            page = squeeze(" ".join(pages[number])).replace("obezbjeditehničke", "obezbijeditehničke")
            for text in inserted(edit):
                if squeeze(text) not in page:
                    raise SystemExit(f"{slug}: text of {edit['by']} not in its page: {text[:60]}")
        amend.apply(articles, edits)
        notes.append(f"Not an official consolidated text: the amending acts are applied by amend.py ({len(edits)} edits in "
                     f"scripts/corpus/amendments/{edits_file.name}); every inserted text was found in the amending act's page.")
    notes += spec["notes"][1:] + [CHECK.format(found=spec["found"])]
    if spec.get("annexes"):
        articles += annexes(spec["annexes"])
    text = json.dumps(articles, ensure_ascii=False)
    if "\ufffd" in text or "\\u00" in text or "s. r." in text:
        raise SystemExit(f"{slug}: unreadable character or signature left")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    issue, date, _ = spec["issues"][0]
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": "bylaw",
        "gazette": "Službeni glasnik BiH " + ", ".join(i for i, *_ in spec["issues"]), "source_urls": urls,
        "fetched_at": old["fetched_at"] if offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(articles),
        "published": {"issue": issue, "date": date,
                      "source": f"act list of Službeni glasnik BiH {issue} on sluzbenilist.ba (gazette_toc.py, MH-3134)"},
        "notes": notes,
    }
    for key in ("norms_partial", "validity"):
        if old.get(key):
            meta[key] = old[key]
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(folder / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"state/{slug}: {meta['articles']} articles, {len(articles)} entries")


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
