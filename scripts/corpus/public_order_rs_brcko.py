#!/usr/bin/env python3
"""Ingests the laws on public order of Republika Srpska and of the Brčko District (MH-2839).

  python3 scripts/corpus/public_order_rs_brcko.py [--offline] [--only {rs,brcko}]

  brcko  Zakon o javnom redu i miru Brčko distrikta BiH (32/09): the Assembly's PDF; the correction 14/10 (čl. 23) is applied from
         amendments/brcko-zakon-o-javnom-redu-i-miru-brcko-distrikta-bih.json (amend.py)

  rs     Закон о јавном реду и миру (11/15), amended by 58/19: the Ministry of the Interior's copy of the gazette pages, read through the
         Internet Archive. 11/15 is a scan traced to outlines, without a text layer: transcribed/rs-zakon-o-javnom-redu-i-miru-11-15.txt,
         compared on every run with the National Assembly's adopted text (ADOPTED_DIFFERS lists each word in which they differ).
         58/19 has a text layer: every inserted text of the edit list is looked up in it.

Every repair must be found exactly as often as stated, else the build stops. --offline reads the originals in raw/.
"""
import argparse
import datetime as dt
import difflib
import io
import json
import re
import sys
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import doc_text  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
from assembly_defamation import between, swap  # noqa: E402
from rs_education import as_latin  # noqa: E402
from tax import brcko_page, brcko_url  # noqa: E402

CORPUS = HERE.parents[1] / "corpus"
FOLDER = "Zakon o javnom redu i miru"
FONT = str.maketrans("ĉĈţŢċĊ", "čČžŽđđ")   # the letters the PDF's font maps wrongly


def brcko(raws: list[bytes]) -> list[str]:
    lines = between(pdf_text.pdf_lines(raws[0]), "O JAVNOM REDU I MIRU BRČKO DISTRIKTA BiH", "Broj: 01-02")
    text = "\n".join(lines).translate(FONT)
    text = swap(text, ("iz člana 37\nstava 1", "iz člana 37 stava 1", 1), ("ne preduzme mjere\nosiguranja", "ne preduzme mjere osiguranja", 1),
                ("bit će\nkažnjen", "bit će kažnjen", 1), ("(Omalovažavanje novca BiH) Ko", "(Omalovažavanje novca BiH)\nKo", 1))
    return text.split("\n")


def rs(raws: list[bytes]) -> list[str]:
    text = (HERE / "transcribed" / "rs-zakon-o-javnom-redu-i-miru-11-15.txt").read_text(encoding="utf8")
    lines = [line for line in text.splitlines() if line and not line.startswith(("#", "==="))]
    with zipfile.ZipFile(io.BytesIO(raws[2])) as archive:
        adopted = "\n".join(doc_text.doc_paragraphs(archive.read(archive.namelist()[0])))
    adopted = adopted[adopted.index("GLAVA I\n"):adopted.rindex("Broj:")]
    ours, theirs = (re.findall(r"\w+", as_latin(t).lower()) for t in ("\n".join(lines), adopted))
    found = [(" ".join(ours[i:j]), " ".join(theirs[k:m])) for op, i, j, k, m in difflib.SequenceMatcher(None, ours, theirs, False).get_opcodes() if op != "equal"]
    if found != ADOPTED_DIFFERS:
        raise SystemExit(f"11/15: the transcription and the adopted text differ in {found}")
    return lines


def rs_amendment(raws: list[bytes], edits: list[dict]) -> None:
    """Every text the edits write must stand in the gazette page of 58/19."""
    page = re.sub(r"\s", "", "\n".join(pdf_text.pdf_lines(raws[1])))
    for edit in edits:
        inserted = edit["article"] if isinstance(edit["article"], dict) else {}
        for text in [edit.get("new", ""), edit.get("text", ""), inserted.get("heading", ""), *edit.get("paragraphs", []), *inserted.get("paragraphs", [])]:
            if text not in OWN_WORDS and re.sub(r"\s", "", text) not in page:
                raise SystemExit(f"58/19: not on the gazette page: {text!r}")


# the gazette's words, the adopted text's words (each read on the gazette page)
ADOPTED_DIFFERS = [("izneseno", "iznešeno"), ("političkom vjerskom", "političkoj vjerskoj"), ("nacionalnmj osnovu", "nacionalnoj osnovi"), ("smatraju", "smatra"),
                   ("zgradi", "zgradu"), ("ogradi", "ogradu")]
OWN_WORDS = ("(1) Ко омета", "(5) Не сматрају")   # a number put in front of words of 11/15 that stay
ARCHIVE = "https://web.archive.org/web/"
MUP = "https://mup.vladars.rs/zakoni/rs_cir/"

ACTS = {
    "rs": {
        "dir": "rs/zakon-o-javnom-redu-i-miru", "title": "Закон о јавном реду и миру", "read": rs, "check": rs_amendment, "titles": True,
        "gazette": "Službeni glasnik Republike Srpske 11/15, 58/19",
        "urls": [ARCHIVE + "20240901164519id_/" + MUP + "ZAKON%20O%20JAVNOM%20REDU%20I%20MIRU(Sluzbeni%20glasnik%20RS%20broj%2011.15).pdf",
                 ARCHIVE + "20240714103835id_/" + MUP + "ZAKON%20O%20IZMJENAMA%20I%20DOPUNAMA%20ZAKONA%20O%20JAVNOM%20REDU%20I%20MIRU%20(Sluzbeni%20Glasnik%20RS,%20broj%2058.19).pdf",
                 ARCHIVE + "20251129124028id_/https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/materijali_za_sjednice/lat/Zakon_o_javnom_redu_i_miru.zip"],
        "also": ["https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/zakon-o-javnom-redu-i-miru"],
        "published": {"issue": "11/15", "date": "2015-02-17", "source": "the masthead of the gazette page; the free act list of online.slglasnik.org gives the same date (gazette_toc.py --gazette rs, MH-2839)"},
        "notes": [
            "Law of the National Assembly of Republika Srpska of 5 February 2015 (Број: 02/1-021-121/15), Službeni glasnik Republike Srpske 11/15 of 17 February 2015; in force on the eighth day after publication (čl. 36). "
            "It ended the law of the same title 20/07 (čl. 35).",
            "Not an official consolidated text: the law amending it, 58/19 of 9 July 2019 (Број: 02/1-021-641/19, 27 June 2019; in force on the eighth day after publication, its čl. 9), is applied here "
            "(scripts/corpus/amendments/rs-zakon-o-javnom-redu-i-miru.json): čl. 5, 15, 18, 24, 25, 30, 30a, 32.",
            "Text of 11/15: the Ministry of the Interior's copy of the gazette pages (Cyrillic), read through the Internet Archive because mup.vladars.rs does not answer. It is a scan traced to vector outlines, with no text layer: rendered with "
            "scripts/corpus/render_outlines.py and transcribed (scripts/corpus/transcribed/rs-zakon-o-javnom-redu-i-miru-11-15.txt). The transcription was compared word by word with the National Assembly's adopted text (.doc, the same number): all figures agree, and the "
            "words differ only in čl. 7 ('изнесено', adopted 'iznešeno'), 8 (below), 15 st. 4 ('сматрају', 'smatra') and 29 st. 1 ('на згради или огради', 'na zgradu ili ogradu'); the gazette also leaves out commas before 'казниће се'. Each was read again on the page; the gazette's words are kept.",
            "Text of 58/19: the same Ministry's copy of the gazette page, with a text layer; every inserted text is looked up in it when the act is built.",
            "Reading of 58/19: its čl. 1 changes 'осам' to '15', so čl. 5 st. 1 reads 'најкасније 15 дана прије'. Its čl. 8 cites the words of čl. 32 st. 1 in the nominative ('власник … или лице'), while the law prints the dative ('власнику … или лицу'); the replacement ('угоститељу као предузетнику') is "
            "in the dative and is put in their place.",
            "Kept as printed: 'националнмј основу' (čl. 8, a misprint; adopted text 'nacionalnoj osnovi'); 'од 200 до 800 КМ' (čl. 18); 'казном затвора од 60 дана' (čl. 31, where the other articles say 'до'); čl. 32 st. 1 lists čl. 14, which st. 2 leaves out.",
            "Not this law: the National Assembly's files 'old/zakon_o_javnom_redu_i_miru.zip' (2007) hold the earlier law, with other articles.",
            "Amendments: the act lists of Službeni glasnik Republike Srpske 2015-2026 (gazette_toc.py --gazette rs, 29 December 2026, to issue 124 of 2026) name 11/15 and 58/19 only; issues that list no act and are not conclusive: 2016: 75, 99; 2018: 55, 110; 2020: 113; 2021: 3; "
            "2022: 116; 2024: 74, 104. The National Assembly's own search could not be used (the site refused connections). Constitutional Court of Republika Srpska: a news item of 29 December 2016 says it did not find provisions of this law unconstitutional; the decision itself was not found or read.",
        ],
    },
    "brcko": {
        "dir": "brcko/zakon-o-javnom-redu-i-miru-brcko-distrikta-bih", "title": "Zakon o javnom redu i miru Brčko distrikta BiH", "read": brcko,
        "gazette": "Službeni glasnik Brčko distrikta BiH 32/09, 14/10 (ispravka)",
        "urls": [brcko_url(FOLDER, "000 32-09 Zakon o javnom redu i miru.pdf"), brcko_url(FOLDER, "000 14-10 Ispravka zakona o javnom redu i miru.pdf")],
        "also": [brcko_page(FOLDER)], "paragraphs_1": ("čl. 14", "čl. 34"),
        "notes": [
            "Law of the Assembly of Brčko District of 14 October 2009 (Broj: 01-02-129/09), Službeni glasnik Brčko distrikta BiH 32/09; in force on the eighth day after publication (čl. 42). "
            "It ended the law of the same title 2/02, 19/07 (čl. 41).",
            "The correction 14/10 (Broj: 02-02-350/10, 29 March 2010) restores words left out in čl. 23: ', alarmnih uređaja'. It is applied here "
            "(scripts/corpus/amendments/brcko-zakon-o-javnom-redu-i-miru-brcko-distrikta-bih.json) and was compared with the whole text of čl. 23 that it prints.",
            "Text: the Assembly's PDF (Bosnian), whose font gives č, ž, đ as 'ĉ', 'ţ', 'Ċ' (repaired). The numbers were compared with the Croatian edition: no difference in the law's text "
            "(it cites čl. 11, 15 and others as 'stavka (1)' and writes the hours of čl. 34 as '23.00', '05.00'). Letterhead, enacting clause and signature are left out.",
            "Repairs: the lines of čl. 19 st. 1 are joined; the title of čl. 28, printed on the line of its text, is put above it.",
            "Kept as printed: paragraphs numbered '1)', '2)' in čl. 14 and 34 (which čl. 34 st. 3 cites as 'stavova 1 i 2') and '(1)' elsewhere; 'pisanjem isticanjem' without a comma (čl. 9); 'od eventualnih zloupotrebe' (čl. 38 st. 3); 'najkasnije osam dana od "
            "dana kada je planirano prikupljanje' (čl. 38 st. 2); opening and closing quotation marks that do not match (čl. 3).",
            "The Assembly's register (this act's folder, read 29 December 2026 in Bosnian, Croatian and Serbian) holds the law and the correction and no amending act; the act lists of the Brčko gazette are not on a free "
            "official site, so that is the only check. The date of publication was not read.",
        ],
    },
}


def build(act: dict, offline: bool) -> None:
    folder = CORPUS / act["dir"]
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    raws = []
    for url in act["urls"]:
        file = folder / "raw" / re.sub(r"[^\w.-]+", "_", url.rsplit("/", 1)[1].replace("%20", "_"))
        if not offline:
            file.write_bytes(fetch_act.download(url)[0])
        raws.append(file.read_bytes())
    lines, heads = act["read"](raws), {}
    if act.get("titles"):   # the title stands on the line above 'Члан N.'
        kept: list[str] = []
        for line in lines:
            number = re.fullmatch(r"Члан (\d+)\.", line)
            if number:
                heads[f"čl. {number[1]}"] = kept.pop()
            kept.append(line)
        lines = kept
    articles = fetch_act.split_articles(lines)
    problems = fetch_act.check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['dir']}: {problems}")
    for article in articles:   # čl. 14 and 34 of the Brčko law number their paragraphs '1)', '2)' and cite them as paragraphs
        if article["article"] in act.get("paragraphs_1", ()):
            article["paragraphs"] = article["paragraphs"][0].split("\n")
    for i, article in enumerate(articles):
        if heads:
            articles[i] = {**{k: v for k, v in article.items() if k != "paragraphs"}, "heading": heads[article["article"]], "paragraphs": article["paragraphs"]}
    edits = json.loads((HERE / "amendments" / (act["dir"].replace("/", "-", 1) + ".json")).read_text(encoding="utf8"))
    if act.get("check"):
        act["check"](raws, edits)
    for line in amend.apply(articles, edits):
        print(line)
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    meta = {"title": act["title"], "jurisdiction": act["dir"].split("/")[0], "rank": "law", "gazette": act["gazette"],
            "source_urls": act["urls"] + act["also"], "fetched_at": old.get("fetched_at", now) if offline else now,
            "consolidated": False, "articles": fetch_act.count_articles(articles)}
    if act.get("published"):
        meta["published"] = act["published"]
    meta["notes"] = act["notes"]
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    print(f"corpus/{act['dir']}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            build(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
