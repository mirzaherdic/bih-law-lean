#!/usr/bin/env python3
"""Ingests the company laws (roadmap phase 4, company sweep, stage 1; MH-79).

  python3 scripts/corpus/company.py [--offline] [--only KEY]

  brcko-enterprises  Zakon o preduzećima Brčko distrikta Bosne i Hercegovine: the official consolidated text 49/11
                     (established by the Assembly's Legislative Commission) with 11/20 applied by amend.py; PDFs from
                     the Assembly's register.
  fbih-registration  Zakon o registraciji poslovnih subjekata u Federaciji Bosne i Hercegovine: 27/05 (PDF) from the
                     Government of FBiH's register of laws with 68/05, 43/09 and 63/14 (the register's Bosnian pages)
                     and 85/21 (the FBiH Parliament's adopted text) applied by amend.py.
  brcko-registration Zakon o registraciji poslovnih subjekata u Brčko distriktu Bosne i Hercegovine 11/20, PDF from the
                     Assembly's register.

fetch_act.py's splitter is used in-process, after corrections of the extracted lines, each written to meta.json
notes ("replace" and "join", fetch_act.prepare). The Brčko Zakon o preduzećima has a fourth division level
(PODODJELJAK, under ODJELJAK), and numbered titles under some PODODJELJAK ("1. NADLEŽNOST I OVLAŠTENJA SKUPŠTINE"),
which the splitter does not know (it has three levels): each PODODJELJAK title, with the numbered title under it, is
written as one title with its ODJELJAK ("ODJELJAK 5: ORGANI DIONIČKOG DRUŠTVA / PODODJELJAK 4: SKUPŠTINA / 2. SAZIVANJE
SKUPŠTINE"), the ODJELJAK title joined first where it is wrapped over two lines (fold_subsections). Edits of amending acts are in scripts/corpus/amendments/<jurisdiction>-<slug>.json.

--offline re-splits the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amend  # noqa: E402
from fetch_act import (ROOT, check_sequence, count_articles, download, lines_of, prepare, raw_name,  # noqa: E402
                       split_articles)
from tax import BRCKO_LETTERHEAD, brcko_page, brcko_url, split_lines  # noqa: E402

BRCKO_ENTERPRISES = "Zakon o preduzec-ima Brc--ko Distrikta BiH"
BRCKO_REGISTRATION = "Zakon o registraciji poslovnih subjekata"

FBIH_REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
FBIH_PARLIAMENT = "https://parlamentfbih.gov.ba/v2/userfiles/file/"

BRCKO_CHECKED = ("The Assembly's register (folder '{folder}', checked 2026-12-15) lists no later amending act; the "
                 "Brčko gazette's act lists are not on a free official site, so that is the only check.")

ACTS = {
    "brcko-enterprises": {
        "url": brcko_url(BRCKO_ENTERPRISES, "000 49-11 Zakon o preduzec-ima Brc--ko distrikta BiH, prec--is--c-en "
                                            "tekst.pdf"),
        "page": brcko_page(BRCKO_ENTERPRISES),
        "amendment_urls": [brcko_url(BRCKO_ENTERPRISES, "010B11-20 Zakon o izmjenama i dopuni Zakona o preduzecima "
                                                        "Brcko distrikta BiH.pdf")],
        "jurisdiction": "brcko",
        "slug": "zakon-o-preduzecima-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o preduzećima Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 49/11, 11/20",
        "consolidated": False,
        "start": "DIO 1: OPĆE ODREDBE",
        "subsections": True,
        "layout": {"title_above": True},
        "join": [
            "(5) Član koji namjerava da proda svoj udio prvo će pismeno ponuditi udio",
            "(1) Članu koji je u zakašnjenju sa uplatom osnovnog uloga ili njegovog dijela",
            "Dioničari čiji je prigovor na promjenu oblika evidentiran u zapisniku",
            "(3) Kancelarija za privatizaciju Brčko distrikta Bosne i Hercegovine dostavit",
        ],
        "replace": [],
        "edits": "brcko-zakon-o-preduzecima-brcko-distrikta-bosne-i-hercegovine.json",
        "notes": [
            "Text: Službeni glasnik Brčko distrikta BiH 49/11, the consolidated text ('prečišćeni tekst') of the law "
            "11/01 with the amending acts 10/02, 14/02, 1/03, 8/03, 4/04, 19/07 and 34/07, established by the "
            "Assembly's Legislative Commission on 29 November 2011 (PDF with a text layer from the Assembly's "
            "register). The Commission's enacting lines above the title are left out. The earlier amending acts "
            "are in the same folder and were not compared with the consolidated text.",
            "Not an official consolidated text as a whole: the Zakon o izmjenama i dopuni Zakona o preduzećima Brčko "
            "distrikta BiH (11/20; in force on the eighth day after publication, applied from 1. 1. 2021) is applied "
            "by amend.py from its Assembly PDF: čl. 4 st. 1 and čl. 9 st. 5 replaced, čl. 9 st. 6 added, čl. 10, 11 "
            "and 12 deleted (kept as '(brisano)'), the title of the registration act in čl. 18 st. 1 replaced, čl. 343 "
            "st. 1 and čl. 373 st. 1 replaced. Its čl. 9 (entry into force) is not part of the law's text. 11/20 čl. 1 "
            "closes the quotation of the new čl. 4 st. 1 before the full stop ('… Bosne i Hercegovine“.'); the full stop "
            "is kept as the paragraph's own. 11/20 čl. 6 quotes the words it replaces in čl. 18 st. 1 as 'Brčko "
            "distrikta'; 49/11 prints 'Brčko dsitrikta', which is what was replaced.",
            "Kept as published in 49/11: čl. 135 st. 2 ends without a full stop; čl. 148 numbers its paragraphs (4) "
            "to (7) (the consolidation's numbering; the text has no paragraphs (1) to (3)); čl. 422 has one "
            "paragraph and no number. Paragraphs carry a second sentence on its own line in several articles "
            "(čl. 83, 95, 128, …), kept as a line of the paragraph.",
            "Division titles: DIO, GLAVA, ODJELJAK and PODODJELJAK; a PODODJELJAK is recorded with its ODJELJAK in "
            "one title ('ODJELJAK 5: ORGANI DIONIČKOG DRUŠTVA / PODODJELJAK 2: NADZORNI ODBOR'), and so is a numbered "
            "title under a PODODJELJAK ('… / PODODJELJAK 4: SKUPŠTINA / 1. NADLEŽNOST I OVLAŠTENJA SKUPŠTINE').",
            BRCKO_CHECKED.format(folder=BRCKO_ENTERPRISES),
        ],
    },
    "fbih-registration": {
        "url": FBIH_REGISTER + "2005/zakoni/16bos.pdf",
        "page": FBIH_REGISTER + "2005/zakoni%20registar%202005.htm",
        "amendment_urls": [FBIH_REGISTER + "2005/zakoni/37bos.htm", FBIH_REGISTER + "2009/zakoni/29bos.htm",
                           FBIH_REGISTER + "2014/zakoni/26.htm",
                           FBIH_PARLIAMENT + "Usvojeni%20materijali_2021/"
                           "Zak_o%20izmj_%20i%20dop_%20Zak_%20o%20reg_%20poslovnih_sub_%20bos.pdf"],
        "jurisdiction": "fbih",
        "slug": "zakon-o-registraciji-poslovnih-subjekata-u-federaciji-bosne-i-hercegovine",
        "title": "Zakon o registraciji poslovnih subjekata u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 27/05, 68/05, 43/09, 63/14, 85/21",
        "consolidated": False,
        "start": "I - OPĆE ODREDBE",
        "layout": {"title_below": True},
        "join": ["Ovim Zakonom, u skladu sa Okvirnim zakonom o registraciji"],
        "replace": [(line, "") for line in ["PREDSJEDAVAJUĆI PREDSJEDAVAJUĆI", "DOMA NARODA PREDSTAVNIČKOG DOMA",
                                            "PARLAMENTA FEDERACIJE BIH PARLAMENTA FEDERACIJE BIH",
                                            "Slavko Matić Muhamed Ibrahimović"]],
        "edits": "fbih-zakon-o-registraciji-poslovnih-subjekata-u-federaciji-bosne-i-hercegovine.json",
        "notes": [
            "Text: the Government of FBiH's register of laws (fbihvlada.gov.ba, 'Hronološki registar zakona' 2005; "
            "scripts/corpus/fbih_register.py), Bosnian text of the law as published in Službene novine Federacije BiH "
            "27/05, a PDF with a text layer (not the gazette page). The signatures after čl. 86 are left out.",
            "Not an official consolidated text: the four amending acts are applied by amend.py. 68/05, 43/09 and 63/14 "
            "are read on the same register (its Bosnian pages: 68/05 2005/zakoni/37bos.htm, 43/09 2009/zakoni/29bos.htm, "
            "63/14 2014/zakoni/26.htm); 85/21 from the FBiH Parliament's PDF of the law as adopted (Usvojeni "
            "materijali_2021; the Government's 2021 register does not list it, and its old server 80.65.161.138 does "
            "not answer), not the gazette page. 68/05 čl. 1 replaces the words in čl. 86 ('istekom roka od 60 dana …' by 'kada se za to steknu "
            "tehnički uvjeti, a najkasnije do 31. 12. 2006. godine.'; the quoted words end with a full stop, which "
            "replaces the sentence's own).",
            "43/09 states each change as words to add ('poslije riječi … dodaju riječi …') and then restates the "
            "provision ('Nakon izmjene … glasi'); the words are added as instructed. In čl. 13 tač. 8 and čl. 17–20 "
            "the instruction adds 'notarski obrađen'/'notarski obrađenog' after 'datum', and the restatement reads "
            "'datum notarski obrađenog akta', taken. The restatements also differ from the base text in words the "
            "instructions do not touch (čl. 22 'registrovanog', 'ovlašćenih'; čl. 48 st. 1 'Osnivači … osobno' for "
            "'Osnivač(i) … lično'); those are not taken. In čl. 48 st. 1 the new sentence is quoted without a full "
            "stop; one is added. 43/09 čl. 2, 7–11, 13 and 16 are not applied: 63/14 replaces the provisions they "
            "change as a whole (čl. 15; čl. 22; čl. 23–26 st. 1; čl. 28; čl. 31 st. 1).",
            "63/14 replaces čl. 15 (with its title), 22, 23 st. 1, 24 st. 1, 25 st. 1, 26 st. 1, 28 (with its title), 31 "
            "st. 1, 42 and 74 (with its title), inserts čl. 15a and 32a, deletes čl. 51 (kept as '(brisano)'), adds "
            "čl. 39 st. 7 and čl. 84 st. 2 (st. 2 becoming st. 3), and deletes the words 'notarski obrađena' and "
            "'notarski obrađen(og)' that 43/09 inserted in many provisions. Where 63/14 čl. 10 deletes 'notarski "
            "obrađen' in čl. 29 tač. 5, the text after 43/09 reads 'notarski obrađena odluka'; the whole words "
            "'notarski obrađena' are deleted. Its replacement texts are taken from the register page, whose lines "
            "break inside sentences; the breaks are not kept. Kept as on the page: čl. 74 st. 3 'dostavljana', st. 6 "
            "'po poslovnog subjekta'; čl. 15a st. 1 tač. 7 'lica koje lično odgovaraju'.",
            "85/21 (in force the day after publication, applied from 1. 9. 2021) replaces čl. 3, 7, 10, 48, 49, 50, 59, "
            "60, 74, 76, 78, 82 and 84, inserts čl. 10a and 49a, replaces čl. 4 st. 1 tač. 8, čl. 68 st. 3 and čl. 81 st. 2, "
            "adds čl. 8 st. 9–12 and čl. 22 st. 1 tač. 10 (tač. 10 becoming tač. 11), adds 'posebnim' in čl. 5 st. 1 and "
            "'internet stranici registarskog suda' in čl. 73 st. 1. Its čl. 23 (deadlines for the bylaws) and čl. 24 "
            "(entry into force) are not part of the law's text. Its new titles are printed in parentheses; they are "
            "recorded without them, as 27/05 prints its titles; where the title of a replaced article is unchanged it "
            "stays. 85/21 quotes čl. 50, 74 and 82 without a closing quotation mark (the text runs to the next article "
            "of the amending act). In čl. 73 st. 1 the words are added right after the gazette's name, as instructed "
            "('… u «Službenim novinama Federacije BiH» internet stranici registarskog suda i na oglasnoj tabli suda'); "
            "no comma is added.",
            "The act lists of Službene novine FBiH 2005–2026 (gazette_toc.py; issues 2012/072, 2018/090, 2019/059, "
            "2019/061, 2022/004–005 and 2025/071 list no act and stay unchecked) show these four amending acts and no "
            "other (checked 2026-12-15).",
        ],
    },
    "brcko-registration": {
        "url": brcko_url(BRCKO_REGISTRATION, "02B11-20 Zakon o registraciji poslovnih subjekata Brcko distrikta "
                                             "BiH.pdf"),
        "page": brcko_page(BRCKO_REGISTRATION),
        "jurisdiction": "brcko",
        "slug": "zakon-o-registraciji-poslovnih-subjekata-u-brcko-distriktu-bosne-i-hercegovine",
        "title": "Zakon o registraciji poslovnih subjekata u Brčko distriktu Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 11/20",
        "consolidated": False,
        "start": "I - OPŠTE ODREDBE",
        "layout": {},
        "join": [
            "Ovim zakonom, u skladu s Okvirnim zakonom o registraciji poslovnih subjekata",
            "Opći podaci o poslovnim subjektima, koje nadležni registarski sud unosi u Glavnu knjigu",
        ],
        "replace": [(line, "") for line in BRCKO_LETTERHEAD],
        "notes": [
            "Text: the Assembly's PDF of the law as adopted on 11 March 2020 and published in Službeni glasnik Brčko "
            "distrikta BiH 11/20 (register file '02B11-20'); in force on the eighth day after publication, applied "
            "from 1. 1. 2021 (čl. 90). The Assembly's letterhead, printed at the top of some pages, is left out. It "
            "replaces the Zakon o registraciji poslovnih subjekata Brčko distrikta BiH 15/05 (čl. 89).",
            "Kept as published: čl. 66 numbers two paragraphs '(2)' (its paragraphs are (1), (2), (2), (3), (4)); "
            "čl. 49 st. 7, čl. 52 st. 1 and čl. 61 st. 5 end without a full stop; a second sentence printed on its "
            "own line inside a paragraph (čl. 2 tač. h, čl. 45 st. 2, čl. 63 st. 2) is kept as a line of it.",
            BRCKO_CHECKED.format(folder=BRCKO_REGISTRATION),
        ],
    },
}

MARKER = re.compile(r"^(DIO|GLAVA|ODJELJAK|PODODJELJAK)\s+\d+\s*:")
CAPITALS = re.compile(r"^[A-ZČĆŽŠĐ][A-ZČĆŽŠĐ ,-]+$")
NUMBERED_CAPITALS = re.compile(r"^\d+\.\s+[A-ZČĆŽŠĐ][A-ZČĆŽŠĐ ,-]+$")


def fold_subsections(lines: list[str]) -> list[str]:
    """Writes each PODODJELJAK title, and a numbered title under it, as one title with its ODJELJAK (module doc)."""
    out: list[str] = []
    odjeljak = pododjeljak = ""
    last = ""   # "odjeljak" or "pododjeljak" when the line before was such a title
    for line in lines:
        if line.startswith("ODJELJAK") and MARKER.match(line):
            odjeljak, pododjeljak, last = line, "", "odjeljak"
            out.append(line)
        elif last == "odjeljak" and CAPITALS.match(line) and not MARKER.match(line):   # a title wrapped over two lines
            odjeljak = out[-1] = f"{out[-1]} {line}"
        elif line.startswith("PODODJELJAK") and MARKER.match(line):
            if not odjeljak:
                raise SystemExit(f"PODODJELJAK before any ODJELJAK: {line!r}")
            pododjeljak, last = line, "pododjeljak"
            out.append(f"{odjeljak} / {pododjeljak}")
        elif pododjeljak and NUMBERED_CAPITALS.match(line):
            if last == "pododjeljak":
                out[-1] = f"{out[-1]} / {line}"
            else:
                out.append(f"{odjeljak} / {pododjeljak} / {line}")
            last = ""
        else:
            if MARKER.match(line):   # DIO, GLAVA
                odjeljak = pododjeljak = ""
            last = ""
            out.append(line)
    return out


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    folder = ROOT / "corpus" / act["jurisdiction"] / act["slug"]
    if offline:
        raws = sorted((folder / "raw").glob("*"))
        if len(raws) != 1:
            raise SystemExit(f"{key}: expected one file in {folder / 'raw'}, found {len(raws)}")
        raw, content_type, name = raws[0].read_bytes(), "", raws[0].name
    else:
        raw, content_type, name = download(act["url"])
        (folder / "raw").mkdir(parents=True, exist_ok=True)
        for old in (folder / "raw").glob("*"):
            old.unlink()
        (folder / "raw" / raw_name(name, content_type, raw)).write_bytes(raw)
    lines = lines_of(raw, name, content_type)
    if act.get("start"):
        lines = lines[lines.index(act["start"]):]
    lines, notes = prepare(lines, translate=act.get("translate"), replace=act["replace"], join=act["join"])
    lines, splits = split_lines(lines, act.get("split", []))
    if splits:
        notes.append("Lines that print two paragraphs or list items as one, split: " + "; ".join(splits) + ".")
    if act.get("subsections"):
        lines = fold_subsections(lines)
    notes = act["notes"] + notes
    articles = split_articles(lines, **act["layout"])
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{key}: irregular article sequence: {problems}")
    if act.get("edits"):
        edits_path = ROOT / "scripts" / "corpus" / "amendments" / act["edits"]
        log = amend.apply(articles, json.loads(edits_path.read_text(encoding="utf8")))
        notes.append(f"Amendments applied (edits in scripts/corpus/amendments/{act['edits']}): " + "; ".join(log) + ".")
    meta = {
        "title": act["title"],
        "jurisdiction": act["jurisdiction"],
        "rank": "law",
        "gazette": act["gazette"],
        "source_urls": [act["url"], act["page"]] + act.get("amendment_urls", []),
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": act["consolidated"],
        "articles": count_articles(articles),
        "notes": notes,
    }
    if (folder / "meta.json").exists():   # keep what later stages added (MH-63, MH-259)
        old = json.loads((folder / "meta.json").read_text(encoding="utf8"))
        for k in ("norms_partial", "published"):
            if old.get(k):
                meta[k] = old[k]
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the originals from the acts' raw/ folders")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key in ACTS:
        if args.only in (None, key):
            build(key, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
