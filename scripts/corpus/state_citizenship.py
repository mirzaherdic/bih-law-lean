#!/usr/bin/env python3
"""Ingests the state law on citizenship of BiH and the state rulebooks issued under it (MH-1405, MH-1415, MH-1428).

  python3 scripts/corpus/state_citizenship.py [--offline] [--only SLUG]

- Zakon o državljanstvu Bosne i Hercegovine: the official consolidated text ('Službeni prečišćeni tekst') of 22/16;
- Pravilnik o izdavanju garancije u postupku sticanja državljanstva Bosne i Hercegovine: 7/14, with the form of the guarantee
  (state_citizenship_annex.py, MH-2175);
- Pravilnik o preciziranju dokaza o ispunjavanju uvjeta za sticanje državljanstva … (evidence): 7/14 (MH-1415);
- Pravilnik o vođenju evidencija o sticanju i prestanku državljanstva … (records): 7/14 (MH-1415);
- Pravilnik o postupku prijema u državljanstvo … lica koja se smatraju od naročite koristi … (special benefit): 67/09 (MH-1415);
- Uputstvo o vođenju centralne evidencije lica koja su stekla državljanstvo BiH putem naturalizacije: 27/00 (MH-1428).

The last two are read from copies of the Ministry of Internal Affairs of Kanton Sarajevo (sluzbenilist.ba has no free text of
2000 or 2009). The PDF of 67/09 runs paragraphs and list items together, and `unjoin` puts the line breaks back before their labels. The others
are free act pages of sluzbenilist.ba. As in state_identity_bylaws.py, whose helpers are used, every line is looked
up (whitespace, dashes and quotation marks removed) in the free PDF of the whole issue, and a line that differs fails
the run. The titles the law prints over groups of articles are kept as "section", its chapters as "part". --offline
re-splits the originals in raw/. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import state_identity_bylaws as pages  # noqa: E402
from state_citizenship_annex import ANNEXES  # noqa: E402
from state_citizenship_notes import NOTES  # noqa: E402

LAW = "zakon-o-drzavljanstvu-bosne-i-hercegovine"
GUARANTEE = "pravilnik-o-izdavanju-garancije-u-postupku-sticanja-drzavljanstva-bosne-i-hercegovine"
EVIDENCE = "pravilnik-o-preciziranju-dokaza-o-ispunjavanju-uvjeta-za-sticanje-drzavljanstva-bosne-i-hercegovine"
RECORDS = "pravilnik-o-vodjenju-evidencija-o-sticanju-i-prestanku-drzavljanstva-bosne-i-hercegovine"
BENEFIT = "pravilnik-o-postupku-prijema-u-drzavljanstvo-bosne-i-hercegovine-lica-od-narocite-koristi"
CENTRAL = "uputstvo-o-vodjenju-centralne-evidencije-lica-koja-su-stekla-drzavljanstvo-bih-putem-naturalizacije"
TOC = "the gazette's act list (sluzbenilist.ba, read with gazette_toc.py, MH-1405)"
TOC_1415 = TOC.replace("MH-1405", "MH-1415")
ACTS = {
    LAW: {
        "title": "Zakon o državljanstvu Bosne i Hercegovine", "rank": "law", "articles": 50, "issue": "22/16",
        "akt": "OqRXmg3Johz4nh78h77M8=",
        "gazette": "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, "
                   "76/09, 87/13)",
        "consolidation": {
            "status": "official", "by": "Parliamentary Assembly of Bosnia and Herzegovina",
            "by_bs": "Parlamentarna skupština Bosne i Hercegovine", "label": "Službeni prečišćeni tekst",
            "evidence": "official consolidated text ('Službeni prečišćeni tekst') established by the Parliamentary Assembly of BiH"},
        "published": {"issue": "4/97", "date": "1997-12-23", "source": TOC},
        "sections": ["Opći principi", "Sticanje državljanstva BiH porijeklom",
                     "Sticanje državljanstva BiH rođenjem na teritoriji Bosne i Hercegovine", "Usvojena djeca",
                     "Sticanje državljanstva BiH naturalizacijom", "Sticanje državljanstva BiH olakšanom naturalizacijom",
                     "Odricanje", "Otpust", "Oduzimanje", "Datum prestanka"]},
    GUARANTEE: {
        "title": "Pravilnik o izdavanju garancije u postupku sticanja državljanstva Bosne i Hercegovine", "rank": "bylaw",
        "articles": 7, "issue": "7/14", "akt": "OWxnIBCX1CU=", "gazette": "Službeni glasnik BiH 7/14",
        "published": {"issue": "7/14", "date": "2014-01-28", "source": TOC}, "sections": []},
    EVIDENCE: {
        "title": "Pravilnik o preciziranju dokaza o ispunjavanju uvjeta za sticanje državljanstva Bosne i Hercegovine "
                 "naturalizacijom i olakšanom naturalizacijom", "rank": "bylaw",
        "articles": 8, "issue": "7/14", "akt": "KZPVK4yUqBE=", "gazette": "Službeni glasnik BiH 7/14",
        "published": {"issue": "7/14", "date": "2014-01-28", "source": TOC_1415}, "sections": []},
    RECORDS: {
        "title": "Pravilnik o vođenju evidencija o sticanju i prestanku državljanstva Bosne i Hercegovine", "rank": "bylaw",
        "articles": 11, "issue": "7/14", "akt": "6EqXm2zVpMA=", "gazette": "Službeni glasnik BiH 7/14",
        "published": {"issue": "7/14", "date": "2014-01-28", "source": TOC_1415}, "sections": []},
    BENEFIT: {
        "title": "Pravilnik o postupku prijema u državljanstvo Bosne i Hercegovine lica koja se smatraju od naročite koristi za "
                 "Bosnu i Hercegovinu", "rank": "bylaw",
        "articles": 8, "issue": "67/09", "gazette": "Službeni glasnik BiH 67/09",
        "pdf": "https://mup.ks.gov.ba/sites/default/files/2023-05/"
               "pravilnik_o_post.prij_._u_drz._bih_lica_koja_se_smatraju_od_narochite_koristi_za_bih.pdf",
        "published": {"issue": "67/09", "date": "2009-08-25", "source": TOC_1415}, "sections": []},
    CENTRAL: {
        "title": "Uputstvo o vođenju centralne evidencije lica koja su stekla državljanstvo BiH putem naturalizacije", "rank": "bylaw",
        "articles": 8, "issue": "27/00", "gazette": "Službeni glasnik BiH 27/00",
        "pdf": "https://mup.ks.gov.ba/sites/default/files/2023-05/"
               "uputstvo_o_vodjenju_centr._ev._lica_koja_su_stekla_drz._bih_naturalizacijom.pdf",
        "published": {"issue": "27/00", "date": "2000-10-27", "source": TOC.replace("MH-1405", "MH-1428")}, "sections": [],
        "by_position": True, "unwrap": ["aprila\n1992. godine"]},
}


def copy_lines(raw: bytes, act: dict) -> list[str]:
    """The lines of an official body's PDF copy. "unwrap" lists line ends inside a sentence that the PDF reader takes for a
    list label ('aprila / 1992. godine'); a copy that has it prints its list items on lines of their own."""
    if "unwrap" not in act:
        return unjoin(raw)
    text = "\n".join(pdf_text.pdf_lines(raw))
    for words in act["unwrap"]:
        if text.count(words) != 1:
            raise SystemExit(f"line end not found once: {words!r}")
        text = text.replace(words, words.replace("\n", " "))
    return text.split("\n")


def unjoin(raw: bytes) -> list[str]:
    """The lines of a PDF that prints '…Hercegovinu.(2) Od …', '…lica:a) u oblasti …' with no break before the label."""
    text = "\n".join(pdf_text.pdf_lines(raw))
    return re.sub(r"(?<=[^\s(])(?=(?:\(\d\)|\d\)|[a-f]\)) ?[A-ZČĆŠŽĐa-zčćšžđ])", "\n", text).split("\n")


def split(lines: list[str], sections: list[str]) -> list[dict]:
    """state_identity_bylaws.split, with the chapter ("POGLAVLJE I." and its title) and the section title above each article."""
    kept, over, part, section, i = [], {}, "", "", 0
    while i < len(lines):
        if re.fullmatch(r"Poglavlje [IVX]+\.", lines[i]):   # 67/09: chapters without a title
            part, section = lines[i], ""
        elif lines[i].startswith("POGLAVLJE "):
            part, section = f"{lines[i]} - {lines[i + 1]}", ""
            i += 1
        elif lines[i] in sections:
            section = lines[i]
        else:
            if m := pages.ARTICLE.match(lines[i]):
                over[f"čl. {m[1]}"] = {k: v for k, v in (("part", part), ("section", section)) if v}
            kept.append(lines[i])
        i += 1
    return [{"article": a["article"], **over[a["article"]], **{k: v for k, v in a.items() if k != "article"}}
            for a in pages.split(kept)]


def build(slug: str, offline: bool) -> list[str]:
    act = ACTS[slug]
    folder = pages.ROOT / "corpus" / "state" / slug
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    number, year = act["issue"].split("/")
    copy = "pdf" in act   # an official body's copy of the act instead of the gazette's own page
    urls = {"copy.pdf": act["pdf"]} if copy else {
        "akt.html": pages.AKT + act["akt"], "issue.pdf": pages.ISSUE.format(number, year)}
    for name, url in urls.items():
        if not offline:
            (folder / "raw" / name).write_bytes(fetch_act.download(url)[0])
    lines = (copy_lines((folder / "raw" / "copy.pdf").read_bytes(), act) if copy
             else pages.page_lines((folder / "raw" / "akt.html").read_bytes(), act["issue"]))
    start = next(i for i, line in enumerate(lines) if line.upper().startswith("POGLAVLJE ") or pages.ARTICLE.match(line))
    end = next(i for i, line in enumerate(lines) if i > start and (pages.SIGNED.match(line) or line.startswith("VM broj ")))
    lines = lines[start:end]
    problems = [] if copy else pages.compare(slug, act["issue"], lines, (folder / "raw" / "issue.pdf").read_bytes())
    problems += [f"{slug}: section title not found: {s!r}" for s in act["sections"] if s not in lines]
    articles = split(lines, act["sections"])
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, act["articles"] + 1)]:
        problems.append(f"{slug}: unexpected articles {[a['article'] for a in articles]}")
    articles += ANNEXES.get(slug, [])
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    meta = {"title": act["title"], "jurisdiction": "state", "rank": act["rank"], "gazette": act["gazette"],
            "source_urls": list(urls.values()), "fetched_at": old.get("fetched_at", now) if offline else now,
            "consolidated": "consolidation" in act}
    if "consolidation" in act:
        meta["consolidation"] = act["consolidation"]
    meta |= {"articles": fetch_act.count_articles(articles), "published": act["published"], "notes": NOTES[slug]}
    if act.get("by_position"):
        meta["paragraphs_by_position"] = True
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"corpus/state/{slug}: {meta['articles']} articles, {len(problems)} problems")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", action="append", choices=sorted(ACTS), help="build only this act (repeatable)")
    args = parser.parse_args()
    problems = [p for slug in args.only or ACTS for p in build(slug, args.offline)]
    print("\n".join(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
