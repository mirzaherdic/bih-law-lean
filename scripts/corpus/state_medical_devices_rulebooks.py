#!/usr/bin/env python3
"""Ingests three state rulebooks on medical devices of the Agency for Medicinal Products and Medical Devices (MH-653).

  python3 scripts/corpus/state_medical_devices_rulebooks.py [--offline] [--only SLUG]

  - Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (materiovigilansa, vigilansa medicinskih
    sredstava), Službeni glasnik BiH 58/12 (act page /page/akt/s1DybcHMdvw=);
  - Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava, 71/12 (/page/akt/ZsE9t4VT7us=), with its
    Ispravka 64/13 (/page/akt/cKwKJEAyn3Y=) applied by amend.py (scripts/corpus/amendments/state-<slug>.json);
  - Pravilnik o dobroj distributivnoj praksi (GDP) medicinskih sredstava, 75/18 (/page/akt/VgKdE3QOlbk=).

Source: the act pages of Službeni glasnik BiH on sluzbenilist.ba (free, no login). Each says "Ovaj akt nije unešen na
bosanskom jeziku", but its text was compared, whitespace removed, with the Bosnian edition of the free whole-issue PDF
(/page/PdfDownload?BrojIzdanja=58&NivoIzdavanja_FK=1&GodinaIzdanja=2012; 71 … 2012; 64 … 2013; 75 … 2018; text layer,
read with pdf_text.py). They agree except for the division titles, hyphens at the print's line ends, and the words
corrected below from the print (FIXES, PARTS).

fetch_act.py's splitter runs in-process on each page; --offline re-splits the originals already in raw/.
"""
import argparse
import datetime as dt
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402

ROOT = HERE.parent.parent
AKT = "https://www.sluzbenilist.ba/page/akt/"
PDF = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={n}&NivoIzdavanja_FK=1&GodinaIzdanja={y}"

AMENDMENT_CHECK = (
    "Amendment check (2026-12-19, MH-653): the act lists of Službeni glasnik BiH 2012-2026 (gazette_toc.py --gazette bih "
    "--match 'NEZELJENIH POJAVA' --match 'MEDICINSKIH SREDSTAVA' --match 'MEDICINSKIM SREDSTVIMA' --match "
    "'DISTRIBUTIVNOJ PRAKSI'; {toc}) list, for this rulebook, {found}. No amending or replacing rulebook was found.")

ACTS = {
    "pravilnik-o-pracenju-nezeljenih-pojava-vezanih-za-medicinska-sredstva": {
        "title": "Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (materiovigilansa, vigilansa "
                 "medicinskih sredstava)",
        "gazette": "Službeni glasnik BiH 58/12",
        "urls": [AKT + "s1DybcHMdvw="],
        "raws": ["pravilnik-58-12.html"],
        "articles": 37,
        "published": {"issue": "58/12", "date": "2012-07-30",
                      "source": "the masthead of the issue's PDF ('Ponedjeljak, 30. srpnja/jula 2012. godine', "
                                "Službeni glasnik BiH broj 58)"},
        "parts": {"I OPĆE ODREDBE": "I. OPĆE ODREDBE",
                  "II ULOGA PROIZVOĐAČA U SISTEMU MATERIOVIGILANCE": "II. ULOGA PROIZVOĐAČA U SISTEMU MATERIOVIGILANSE",
                  "III ULOGA AGENCIJE U SISTEMU VIGILANSE": "III. ULOGA AGENCIJE U SISTEMU VIGILANSE",
                  "IV ULOGA TIJELA ZA OCJENU USKLAĐENOSTI": "IV. ULOGA TIJELA ZA OCJENU USKLAĐENOSTI",
                  "V ULOGA KORISNIKA/PACIJENATA": "V. ULOGA KORISNIKA/PACIJENATA",
                  "VI ULOGA OSTALIH SUDIONIKA U PROMETU": "VI. ULOGA OSTALIH SUDIONIKA U PROMETU",
                  "VII PRIJELAZNE I ZAVRŠNE ODREDBE": "VII. PRIJELAZNE I ZAVRŠNE ODREDBE"},
        # (article, paragraph 1-based, page text, printed text)
        "fixes": [("čl. 7", 6, "pod kojim podrazumjevamo:", "pod kojim podrazumijevamo:"),
                  ("čl. 20", 4, "nalazi u Priloga 3. ovog", "nalazi u Prilogu 3. ovog"),
                  ("čl. 22", 1, "Djelatnosti Agenciju u postupku", "Djelatnosti Agencije u postupku"),
                  ("čl. 24", 4, "kad je to izvedivo.", "kad je to izvodivo."),
                  ("čl. 34", 1, "uključivanje oba pola.", "uključivanje oba spola.")],
        "toc_found": "only the rulebook itself (58/12)",
        "notes": [
            "Original text: Službeni glasnik BiH 58/12 (Ponedjeljak, 30. 7. 2012; printed in Croatian, Serbian and "
            "Bosnian, in that order), adopted by the Expert Council of the Agency for Medicinal Products and Medical "
            "Devices of BiH on the proposal of its director, 'Na osnovu člana 121. Zakona o lijekovima i medicinskim "
            "sredstvima (\"Službeni glasnik BiH\", broj 58/08)'; signed 6. 7. 2012 (Broj 10-07.2-4957/12, the "
            "chair of the Expert Council); 'stupa na snagu osmog dana od dana objave' (čl. 37), i.e. on 7. 8. 2012. "
            "No amending act; no official consolidated text. (MH-653)",
            "Source: the act page " + AKT + "s1DybcHMdvw=, which says 'Ovaj akt nije unešen na bosanskom jeziku' but "
            "carries the Bosnian edition. Compared, whitespace removed, with the Bosnian edition of the whole-issue "
            "PDF (" + PDF.format(n=58, y=2012) + ", text layer): identical except for hyphens at the print's line ends "
            "('e-maila', čl. 5 st. (2)), the division titles, which the print numbers 'I.' to 'VII.' and spells "
            "'MATERIOVIGILANSE' in the title of II (the page: 'I', 'MATERIOVIGILANCE'; taken from the print), and "
            "five words corrected from the print: čl. 7 st. (6) tač. b) 'podrazumijevamo' (page 'podrazumjevamo'), "
            "čl. 20 st. (4) 'u Prilogu 3.' (page 'u Priloga 3.'), čl. 22 st. (1) 'Djelatnosti Agencije' (page "
            "'Agenciju'), čl. 24 st. (4) 'izvodivo' (page 'izvedivo'), čl. 34 'oba spola' (page 'oba pola').",
            "Annexes: čl. 36 'Sastavni dio ovog Pravilnika su i Prilozi od 1 do 5.' (the forms for reports by "
            "manufacturers, safety corrective actions, the safety notice, users/patients and traders, named in "
            "čl. 14, 20, 32 and 33). They are printed after the text as forms and are not transcribed here.",
            "Printed as in the gazette (not corrected): the title of part II is 'SISTEMU MATERIOVIGILANSE' while "
            "čl. 3 st. (2) says 'materiovigilanse, odnosno vigilanse'; čl. 5 st. (2) 'iz prethodne tačke' (for the "
            "preceding paragraph); čl. 7 st. (6) 'posrednu povredu'; čl. 20 st. (4) 'o radnjama iz ove tačke'; "
            "čl. 31 st. (2) 'Komisija' and the '\"C\" znaka'; čl. 33 st. (1) 'izvijestiti Agenciji na obrazcu'; "
            "the mixed Bosnian and Croatian words of the print ('izvješćivanja', 'obveze', 'sudionika').",
        ],
    },
    "pravilnik-o-proizvodnji-i-prometu-na-veliko-medicinskih-sredstava": {
        "title": "Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava",
        "gazette": "Službeni glasnik BiH 71/12, ispravka 64/13",
        "urls": [AKT + "ZsE9t4VT7us=", AKT + "cKwKJEAyn3Y="],
        "raws": ["pravilnik-71-12.html", "ispravka-64-13.html"],
        "articles": 18,
        "published": {"issue": "71/12", "date": "2012-09-11",
                      "source": "the masthead of the issue's PDF ('Utorak, 11. septembra/rujna 2012. godine', "
                                "Službeni glasnik BiH broj 71)"},
        "parts": {"DIO DRUGI – PROMET MEDICINSKIH SREDSTAVA": "DIO DRUGI - PROMET MEDICINSKIH SREDSTAVA"},
        "fixes": [("čl. 8", 4, "rad su: @@*", "rad su:"),
                  ("čl. 8", 4, "a) @@* prostorija", "a) prostorija"),
                  ("čl. 14", 1, "u Registar medicinsih sredstava", "u Registar medicinskih sredstava")],
        "toc_found": "the rulebook (71/12) and its Ispravka (64/13)",
        "notes": [
            "Original text: Službeni glasnik BiH 71/12 (Utorak, 11. 9. 2012; printed in Serbian, Bosnian and "
            "Croatian), adopted by the Minister of Civil Affairs on the proposal of the Expert Council of the Agency "
            "for Medicinal Products and Medical Devices of BiH under čl. 61 st. (2) of the Zakon o upravi (32/02, "
            "102/09) and čl. 106 st. (5) and čl. 112 st. (3) of the Zakon o lijekovima i medicinskim sredstvima "
            "(58/08); signed 13. 8. 2012 (Broj 08-02-2-147-3-JD/12). Čl. 18: 'stupa na snagu osmog dana od dana "
            "objavljivanja … i istim se stavljaju van snage odredbe od člana 29. do 33. i od člana 75. do 84. "
            "Pravilnika o medicinskim sredstvima (\"Službeni glasnik BiH\", broj 4/10)', i.e. in force on 19. 9. 2012. "
            "That repeal is applied to corpus/state/pravilnik-o-medicinskim-sredstvima (MH-668, which also restated "
            "BIH-0579 on čl. 13–14 of this rulebook). Corrected by the Ispravka Pravilnika o proizvodnji i prometu na veliko "
            "medicinskih sredstava, 64/13 (Ponedjeljak, 19. 8. 2013; the Minister of Civil Affairs, 23. 7. 2013, Broj "
            "08-31-2-798-JD/13, under čl. 55 of the Jedinstvena pravila za izradu pravnih propisa u institucijama BiH; "
            "'stupa na snagu danom objave'), applied here by amend.py: čl. 3 st. (5) 'Registar proizvođača' and "
            "'odgovorna osoba u proizvodnji'; čl. 7 st. (1) the words 'odnosno druge struke u zavisnosti od prirode, "
            "namjene, upotrebe i klase medicinskih sredstava' moved from tač. d) to tač. e). No official consolidated "
            "text. (MH-653)",
            "Source: the act pages " + AKT + "ZsE9t4VT7us= (71/12) and " + AKT + "cKwKJEAyn3Y= (64/13), which say "
            "'Ovaj akt nije unešen na bosanskom jeziku' but carry the Bosnian edition. Compared, whitespace removed, "
            "with the Bosnian editions of the whole-issue PDFs (" + PDF.format(n=71, y=2012) + "; "
            + PDF.format(n=64, y=2013) + "; text layer): identical except for hyphens at the print's line ends, the "
            "dash of 'DIO DRUGI - PROMET …' (taken from the print), the two marks '@@*' the page has in čl. 8 st. (4) "
            "(not printed; removed) and čl. 14 st. (1) 'u Registar medicinskih sredstava' (page 'medicinsih'; "
            "corrected from the print).",
            "Annexes: the forms 'Prilog 1.' (čl. 4 st. (1), registration of manufacturers) and 'Prilog 2.' (čl. 10 "
            "st. (1), registration of wholesalers) are not printed in the Bosnian edition's text of the act and are "
            "not in this corpus.",
            "Printed as in the gazette (not corrected): čl. 2 st. (1) 'Proizvođač medinskih sredstava', 'Brčko "
            "Distrika' (st. (2)); čl. 3 st. (4) 'dokumetaciju'; čl. 7 st. (1) tač. a) 'medicnskih'; čl. 8 st. (7) "
            "'po postupku iz prethodnog stava' and 'Registar veletrgovaca medicinskih sredstava na veliko'; čl. 10 "
            "st. (9) 'obavijesi'; čl. 13 st. (7) 'člana 15. stav (1) tačka c)' (čl. 15 has no paragraphs); the "
            "heading of čl. 8 '(Prostor i oprema)' over the rule on who may trade; the register named both "
            "'Registar veletrgovaca medicinskih sredstava' and 'Registar veletrgovaca medicinskim sredstvima'.",
        ],
    },
    "pravilnik-o-dobroj-distributivnoj-praksi-gdp-medicinskih-sredstava": {
        "title": "Pravilnik o dobroj distributivnoj praksi (GDP) medicinskih sredstava",
        "gazette": "Službeni glasnik BiH 75/18",
        "urls": [AKT + "VgKdE3QOlbk="],
        "raws": ["pravilnik-75-18.html"],
        "articles": 38,
        "published": {"issue": "75/18", "date": "2018-10-26",
                      "source": "the masthead of the issue's PDF ('Petak, 26. oktobra/listopada 2018. godine', "
                                "Službeni glasnik BiH broj 75)"},
        "parts": {"POGLAVLJE III– PROSTOR I OPREMA": "POGLAVLJE III - PROSTOR I OPREMA",
                  "POGLAVLJE IV – OSOBLJE": "POGLAVLJE IV - OSOBLJE",
                  "POGLAVLJE V – DOKUMENTACIJA": "POGLAVLJE V - DOKUMENTACIJA",
                  "POGLAVLJE VI – POSTUPANJE": "POGLAVLJE VI - POSTUPANJE",
                  "POGLAVLJE VII – REKLAMACIJE, POVRATI, MEDICINSKA SREDSTVA ZA KOJA POSTOJI SUMNJA DA SU "
                  "KRIVOTVORENI, TE POVUČENA MEDICINSKA SREDSTVA":
                      "POGLAVLJE VII - REKLAMACIJE, POVRATI, MEDICINSKA SREDSTVA ZA KOJA POSTOJI SUMNJA DA SU "
                      "KRIVOTVORENI, TE POVUČENA MEDICINSKA SREDSTVA"},
        "fixes": [("čl. 12", 0, "medicinska sredstva koja zahtjevaju posebne uslove čuvanja)",
                   "medicinska sredstva koja zahtijevaju posebne uslove čuvanja)")],
        "toc_found": "only the rulebook itself (75/18)",
        "notes": [
            "Original text: Službeni glasnik BiH 75/18 (Petak, 26. 10. 2018; printed in Serbian, Bosnian and "
            "Croatian), adopted by the Expert Council of the Agency for Medicinal Products and Medical Devices of BiH "
            "at its 3rd session of 19. 9. 2018 on the proposal of the director, 'Na osnovu člana 16. stav (1) tačka "
            "e) i f) Zakona o lijekovima i medicinskim sredstvima (\"Službeni glasnik BiH\", broj 58/08)' (Broj "
            "10-02.3-4756/18); 'stupa na snagu i primjenjivaće se osmog dana od dana objave' (čl. 38), i.e. from "
            "3. 11. 2018. It repeals nothing expressly. No amending act; no official consolidated text. (MH-653)",
            "Source: the act page " + AKT + "VgKdE3QOlbk=, which says 'Ovaj akt nije unešen na bosanskom jeziku' but "
            "carries the Bosnian edition. Compared, whitespace removed, with the Bosnian edition of the whole-issue "
            "PDF (" + PDF.format(n=75, y=2018) + ", text layer): identical except for hyphens at the print's line ends "
            "('termo-higrometre', 'termo-pakovanje'), the dashes of the chapter titles III to VII (taken from the "
            "print), and the heading of čl. 12, which the print gives as '… koja zahtijevaju posebne uslove čuvanja)' "
            "(page 'zahtjevaju'; corrected).",
            "Printed as in the gazette (not corrected): čl. 3 st. (2) 'odgovaraće odobrenje'; čl. 6 st. (1) "
            "'odgovoronost'; čl. 15 st. (4) 'implatabilnih'; čl. 22 st. (5) 'ovlaštem predstavnikom'; čl. 27 st. (12) "
            "tač. a) and c) 'zahtjevaju' (tač. b) 'zahtijevaju'); čl. 33 st. (3) 'nepohodne'; čl. 22 st. (11) 'iz "
            "prethodne tačke' (for the preceding paragraph); 'medicinskih proizvoda' beside 'medicinskih sredstava'.",
        ],
    },
}


def correct(slug: str, articles: list[dict]) -> None:
    spec = ACTS[slug]
    by_id = {a["article"]: a for a in articles}
    for a in articles:
        if "part" in a:
            a["part"] = spec["parts"].get(a["part"], a["part"])
    for art, n, old, new in spec["fixes"]:
        a = by_id[art]
        if n == 0:
            if a.get("heading", "").count(old) != 1:
                raise SystemExit(f"{slug} {art} heading: expected {old!r} once")
            a["heading"] = a["heading"].replace(old, new)
            continue
        text = a["paragraphs"][n - 1]
        if text.count(old) != 1:
            raise SystemExit(f"{slug} {art} st. {n}: expected {old!r} once")
        a["paragraphs"][n - 1] = text.replace(old, new)


def build(slug: str, offline: bool, toc: str) -> None:
    spec = ACTS[slug]
    folder = ROOT / "corpus" / "state" / slug
    raw_dir = folder / "raw"
    if not offline:
        raw_dir.mkdir(parents=True, exist_ok=True)
        for url, name in zip(spec["urls"], spec["raws"]):
            raw, _, _ = fetch_act.download(url)
            (raw_dir / name).write_bytes(raw)
    raw = (raw_dir / spec["raws"][0]).read_bytes()
    articles = fetch_act.split_articles(fetch_act.lines_of(raw, spec["raws"][0], "text/html"))
    ids = [a["article"] for a in articles]
    if ids != [f"čl. {n}" for n in range(1, spec["articles"] + 1)]:
        raise SystemExit(f"{slug}: unexpected articles {ids}")
    correct(slug, articles)
    log = []
    edits = HERE / "amendments" / f"state-{slug}.json"
    if edits.exists():
        log = amend.apply(articles, json.loads(edits.read_text(encoding="utf8")))
    old = json.loads((folder / "meta.json").read_text(encoding="utf8")) if (folder / "meta.json").exists() else {}
    notes = spec["notes"] + [AMENDMENT_CHECK.format(toc=toc, found=spec["toc_found"])]
    if log:
        notes.append("Edits applied: " + "; ".join(log) + ".")
    meta = {
        "title": spec["title"],
        "jurisdiction": "state",
        "rank": "bylaw",
        "gazette": spec["gazette"],
        "source_urls": spec["urls"],
        "fetched_at": old.get("fetched_at") if offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": fetch_act.count_articles(articles),
        "published": spec["published"],
        "notes": notes,
    }
    for key in ("norms_partial", "validity"):
        if old.get(key):
            meta[key] = old[key]
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(folder / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")


TOC = ("1,389 issues read, 2026 to its 88th issue; issues listing no act whose PDF was not conclusive: 2013/016, "
       "2014/091, 2015/015 047 049 064 066, 2016/027 050 073, 2017/031 061 063 065, 2018/073, 2019/018 031 047 049 051 057 "
       "058 067 071, 2020/003 005 009 011 019 037 042 050, 2021/037 055 072, 2022/002 007 009 020 032 034 036 048 052 058 "
       "061 063 088, 2023/033 067 069 073 089, 2024/001 030 045 076, 2025/019 027 055 061 080, 2026/001 005; the other "
       "matches are the Agency's lists of registered devices, the GDP rulebook for medicinal products 75/13, the Council of "
       "Ministers' Uputstvo on humanitarian imports 54/14, the lists of standards 7/17 and the rulebook 4/10's amendment "
       "21/22")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", choices=sorted(ACTS), help="one act")
    args = parser.parse_args()
    for slug in ([args.only] if args.only else ACTS):
        build(slug, args.offline, TOC)
    return 0


if __name__ == "__main__":
    sys.exit(main())
