#!/usr/bin/env python3
"""Ingests the three acts Srednjobosanski kanton made in 2/26 under its law on pay and fees in the bodies of government (MH-2091).

  python3 scripts/corpus/sbk_pay_bylaws.py [--offline]

From Službene novine Srednjobosanskog kantona 2/26 (29. 1. 2026), the whole issue on the Government's site, Bosnian edition, only the acts' pages read:

  * Odluka o visini paušala i drugih naknada (item 27, the Assembly's Administrative Commission, 4 articles);
  * Uredba o naknadama koje nemaju karakter plate i dodatku na platu (item 29, 18 articles);
  * Uredba o naknadama troškova za službena putovanja (item 31, 23 articles) with its annexes: Prilog 1, the per diems abroad (a table, one line per
    state), and Prilog 2 to 4, the printed forms, whose blanks are written '___'.

--offline uses the file in each act's raw/ folder.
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

import sbk_spatial as sbk  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-srednjobosanski"
URL = "https://www.sbk-ksb.gov.ba/media/documents/novine%202-26.pdf"
SHA256 = "6076e08c060a7633820927af664a77886457519253f82acbfbae90e37e5b34e3"
RUNNING = re.compile(r"^(29\. januara 2026\. godine|SLUŽBENE NOVINE|SREDNJOBOSANSKOG KANTONA|Broj 2 – Stranica \d+)$")
CHECK = "Amendment check (2026-12-25, MH-2091): the texts of 3/26 to 15/26 hold no act amending, correcting or ending it."
EDITION = "Bosnian edition; the Croatian and Serbian ones were not compared. Preamble and signature left out."

ACTS = {
    "odluka-o-visini-pausala-i-drugih-naknada": {
        "title": "Odluka o visini paušala i drugih naknada", "pages": (160, 161), "first": "Član 1.", "signature": "Broj: 04-02-20/26", "articles": 4,
        "joins": [("iz člana 5.\nZakona o platama", "iz člana 5. Zakona o platama"), ("radnog organa, u\nneto iznosu", "radnog organa, u neto iznosu")],
        "by_position": ("čl. 1",),
        "notes": [
            "Published in 2/26 (29. 1. 2026, item 27, p. 709; adopted by the Assembly's Administrative Commission on 21. 1. 2026, Broj: 04-02-20/26). In force on the day of its adoption, 21. 1. 2026 (čl. 4), eight days before it was published.",
            "Legal basis printed above the title: čl. 40 tač. d) and e) of the Assembly's Rules of Procedure (3/04, 6/13, 16/20; not in the corpus) and čl. 8 and 17 of the pay law 12/25.",
            "Čl. 3 ends the Commission's earlier acts on the same rights without naming them.",
            "Printed as published: čl. 1 'u daljnjem tekst'; čl. 4 'slupa na snagu' for 'stupa na snagu'. Paragraphs are not numbered; čl. 1 cites them by position ('stava 1. ovoga člana').",
            CHECK, EDITION],
    },
    "uredba-o-naknadama-koje-nemaju-karakter-plate-i-dodatku-na-platu": {
        "title": "Uredba o naknadama koje nemaju karakter plate i dodatku na platu", "pages": (161, 165), "first": "I – OPĆE ODREDBE", "signature": "Broj: 01-02-397/26",
        "articles": 18,
        "joins": [("II – NAKNADE KOJE PRIPADAJU DRŽAVNIM\nSLUŽBENICIMA I NAMJEŠTENICIMA", "II – NAKNADE KOJE PRIPADAJU DRŽAVNIM SLUŽBENICIMA I NAMJEŠTENICIMA")],
        "notes": [
            "Published in 2/26 (29. 1. 2026, item 29, pp. 710-714; adopted by the Government at its 10th extraordinary session on 19. 1. 2026, Broj: 01-02-397/26). In force on the day of its adoption, 19. 1. 2026 (čl. 18), ten days before it was published.",
            "Legal basis printed above the title: čl. 39 of the pay law 12/25.",
            "Čl. 17 ends the decree of the same title (3/12, 5/12, 10/14, 2/18, 2/19, 5/22, 6/22 - correction, 9/25), not in the corpus; čl. 16 st. (2) keeps its table of the daily transport allowance (9/25) in use.",
            "Printed as published: čl. 2 st. (10) has a second, unnumbered paragraph; čl. 7 item d) 'dokazuje invalidnosti'; čl. 9 st. (1) 'u kantonalni organima'; čl. 11 has one dash item; čl. 16 st. (1) 'karekter'; "
            "čl. 16 st. (2) cites st. (7) of čl. 2 for the amount st. (6) has the Government set.",
            CHECK, EDITION],
    },
    "uredba-o-naknadama-troskova-za-sluzbena-putovanja": {
        "title": "Uredba o naknadama troškova za službena putovanja", "pages": (165, 172), "first": "POGLAVLJE I. OSNOVNE ODREDBE", "signature": "Broj: 01-02-549/2026",
        "articles": 23, "annexes": True,
        "joins": [("POGLAVLJE II. VRSTE I VISINE NAKNADA ZA\nSLUŽBENA PUTOVANJA", "POGLAVLJE II. VRSTE I VISINE NAKNADA ZA SLUŽBENA PUTOVANJA"),
                  ("POGLAVLJE III. PRIMJENA OVE UREDBE NA DRUGE\nORGANE I SLUŽBE", "POGLAVLJE III. PRIMJENA OVE UREDBE NA DRUGE ORGANE I SLUŽBE"),
                  ("putovanje\n– dnevnica)", "putovanje – dnevnica)"), ("u izvještaju o\nobavljenom", "u izvještaju o obavljenom")],
        "notes": [
            "Published in 2/26 (29. 1. 2026, item 31, pp. 714-720, whose number is printed above the title; adopted by the Government at its 111th session on 22. 1. 2026, Broj: 01-02-549/2026). In force on the eighth day after its publication, 6. 2. 2026 (čl. 23).",
            "Legal basis printed under the title: čl. 18 and 31 of the pay law 12/25.",
            "Čl. 22 ends the decree of the same title (8/18, 3/25), not in the corpus.",
            "Printed as published: čl. 5 st. (1) has a second, unnumbered paragraph (45 KM in BiH); čl. 7 st. (3) 'Za službeno putovanja'; čl. 12 st. (2) mixes cases; čl. 16 st. (4) names Prilog broj 3 for the statement of costs, which is Prilog broj 4 "
            "(Prilog 3 is the report); Prilog 2 gives 'pet dana' for the report where čl. 16 st. (1) gives 'pet radnih dana'.",
            "The annexes are printed 'Prilog broj 1' to '4' and stand here as 'Prilog 1' to 'Prilog 4'. Prilog 1: 150 rows, 'number | state | KM'. Prilog 2 to 4 are forms; their blanks are '___', the row of dots over the signatures is left out.",
            CHECK, EDITION],
    },
}

TABLE_HEAD = "Redni broj | Naziv države | Iznos dnevnice (u KM)"
# The forms, typed here: (page, 0-based; title; lines, '___' for a blank). They must equal the page's text letter for letter once blanks and spaces are out.
FORMS = {
    "Prilog 2": (169, "PUTNI NALOG ZA SLUŽBENO PUTOVANJE", [
        "Broj: ___ Datum: ___",
        "Na osnovu člana 13 Uredbe o naknadama troškova za službena putovanja („Službene novine Srednjobosanskog kantona“, broj 2/26), ___ izdaje",
        "TITLE",
        "kojim se državni službenik ___, raspoređen na poziciju ___, upućuje na službeno putovanje u ___, u svrhu ___.",
        "Službeno putovanje trajat će od ___ do ___ godine.",
        "Odobravaju se troškovi za noćenja u iznosu od ___ KM.",
        "Odobrava se upotreba ___ kao prijevoznog sredstva za službeno putovanje na relaciji ___.",
        "Odobrava se isplata akontacije u iznosu od ___ KM.",
        "Državni službenik je dužan u roku od pet dana od dana završetka službenog putovanja sastaviti izvještaj o obavljenom službenom putovanju te ga, skupa s ovim "
        "putnim nalogom i računima u vezi s izdacima tokom službenog putovanja, dostaviti izdavatelju putnog naloga.",
        "M. P. Ovlašteno lice"]),
    "Prilog 3": (170, "IZVJEŠTAJ S OBAVLJENOG SLUŽBENOG PUTOVANJA", [
        "TITLE",
        "Broj i datum putnog naloga: ___",
        "Ime i prezime: ___, pozicija: ___",
        "Datum i vrijeme polaska na službeno putovanje: ___",
        "Datum i vrijeme povratka sa službenoga putovanja: ___",
        "Datum i vrijeme početka službenog zadatka (posla) koji je državni službenik obavio, za svaku državu u koju je upućen: ___",
        "Datum i vrijeme završetka službenoga zadatka (posla) koji je državni službenik obavio, za svaku državu u koju je upućen: ___",
        "Kratki opis zadataka (posla) koji je obavljen na službenom putovanju: ___",
        "Izjava o tome je li bila osigurana ishrana na službenom putovanju (tri obroka): ___",
        "Specifikacija ostalih troškova nastalih u svrhu službenog putovanja (naziv, vrsta i iznos): ___",
        "Potpis podnosioca izvještaja"]),
    "Prilog 4": (171, "OBRAČUN TROŠKOVA SLUŽBENOG PUTOVANJA", [
        "TITLE",
        "Datum polaska: ___ Vrijeme polaska: ___",
        "Datum povratka: ___ Vrijeme povratka: ___",
        "Ukupno vrijeme provedeno na službenom putovanju: ___ dana i ___ sati.",
        "DNEVNICE | KOLIČINA | IZNOS (u KM) | UKUPNO (u KM)",
        "1. UKUPNO ZA DNEVNICE", "TROŠKOVI PRIJEVOZA", "2. UKUPNO ZA PRIJEVOZ", "IZDACI ZA NOĆENJE", "3. UKUPNI IZDACI ZA NOĆENJE",
        "OSTALI TROŠKOVI", "4. UKUPNI OSTALI TROŠKOVI", "SVEUKUPNI TROŠKOVI (1. + 2. + 3. + 4.)", "Primljena akontacija", "Za isplatu", "Za povrat",
        "Obračun podnio | Likvidirao | Kontrolisao | Saglasan"]),
}


def letters(text: str) -> str:
    return re.sub(r"[\s_|]|[….]{2,}", "", text)


def annexes(lines: list[str], pages: dict[int, list[str]]) -> list[dict]:
    """The four annexes printed after the signature: the table of Prilog 1 from the joined lines, the forms of FORMS checked against their pages."""
    start = lines.index("Prilog broj 1")
    head = next(i for i in range(start, len(lines)) if lines[i].startswith("1. "))
    if " ".join(lines[start + 2:head]) != TABLE_HEAD.replace(" | ", " "):
        raise SystemExit(f"Prilog 1: head {lines[start + 2:head]}")
    rows = [re.fullmatch(r"(\d+)\. (.+?) (\d+)", line) for line in lines[head:head + 150]]
    if not all(rows) or [int(r[1]) for r in rows] != list(range(1, 151)):
        raise SystemExit("Prilog 1: the rows are not 1 to 150")
    out = [{"article": "Prilog 1", "heading": lines[start + 1], "paragraphs": [TABLE_HEAD, *(f"{r[1]}. | {r[2]} | {r[3]}" for r in rows)]}]
    for name, (page, title, text) in FORMS.items():
        printed = letters("".join(pages[page]))
        typed = letters("".join([name.replace("Prilog", "Prilog broj"), *(title if line == "TITLE" else line for line in text)]))
        if printed != typed:
            at = next((i for i, (x, y) in enumerate(zip(printed, typed)) if x != y), min(len(printed), len(typed)))
            raise SystemExit(f"{name}: page {printed[at - 20:at + 40]!r}, typed {typed[at - 20:at + 40]!r}")
        out.append({"article": name, "heading": title, "paragraphs": [line for line in text if line != "TITLE"]})
    return out


def build(slug: str, act: dict, offline: bool) -> None:
    folder = ROOT / "corpus" / JURISDICTION / slug
    raw = usk.fetch(URL, folder / "raw" / "sn-sbk-2-26.pdf", offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != SHA256:
        raise SystemExit(f"2/26: SHA-256 {digest}, expected {SHA256}")
    pages = [(bottom, top, [line for line in lines if not RUNNING.match(line.text)]) for bottom, top, lines in sbk.some_pages(raw, *act["pages"])]
    lines, hyphens = usk.joined_lines(pages, breaks=sbk.BREAKS)
    end = next(i for i, line in enumerate(lines) if line.startswith(act["signature"]))
    start = max(i for i, line in enumerate(lines[:end]) if line == act["first"])
    body = usk.rejoin(lines[start:end], hyphens, breaks=sbk.BREAKS)[0]
    text = "\n".join(body)
    for broken, whole in act["joins"]:
        if whole in text:
            continue
        if text.count(broken) != 1:
            raise SystemExit(f"{slug}: {broken!r} found {text.count(broken)} times")
        text = text.replace(broken, whole)
    articles = usk.unmask(split_articles(usk.mask(text.split("\n"))))
    if count_articles(articles) != act["articles"] or check_sequence(articles):
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['articles']}; {check_sequence(articles)[:5]}")
    if act.get("annexes"):
        articles += annexes(lines[end:], {act["pages"][0] + k: [line.text for line in page[2]] for k, page in enumerate(pages)})
    for a in articles:
        if a["article"] in act.get("by_position", ()):   # unnumbered paragraphs the act cites by position ("stava 1. ovoga člana")
            a["paragraphs"] = a["paragraphs"][0].split("\n")
    path = folder / "meta.json"
    previous = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw",
        "gazette": "Službene novine Srednjobosanskog kantona 2/26", "source_urls": [URL],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": act["notes"],
        "published": {"issue": "2/26", "date": "2026-01-29", "source": "the issue's masthead ('Broj 2 29. januara 2026. TRAVNIK GODINA XXX.')"},
    }
    meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles, {len(articles)} entries")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        build(slug, act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
