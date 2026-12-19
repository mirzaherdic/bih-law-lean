#!/usr/bin/env python3
"""Ingests bylaws of the RS Zakon o koncesijama (roadmap phase 4, public procurement sweep, stage 1b, part 3; MH-308).

  python3 scripts/corpus/rs_concession_bylaws.py [--offline] [--only SLUG] [--list]

The law (59/13, 16/18, 70/20, 111/21; corpus/rs/zakon-o-koncesijama) delegates to the Komisija za koncesije Republike
Srpske an instruction on assessing the public interest (čl. 25 st. 8, čl. 59 st. 1 tač. đ), the rulebook on the
register of concession contracts (čl. 35 st. 5, čl. 59 st. 1 tač. d) and the rulebook on assigning a concession
contract and changing the concessionaire's ownership (čl. 42, čl. 59 st. 1 tač. g), and to the competent ministries
the rulebooks on the concession fee and guarantees (čl. 30n, čl. 31). Until they are adopted the bylaws in force when
the law took effect apply, so far as they do not contradict it (čl. 68 st. 4).

Sources (corpus/sources/rs.md "Concession bylaws (MH-308)"):
  - the Commission's own copies on koncesije-rs.org ('Zakoni i pravilnici'), retyped by the Commission, not gazette
    pages; the gazette numbers are those the Commission's 'Pravni okvir' page (Bosnian version) gives for each act.
    Its PDFs carry wrong /ToUnicode tables and are read through the embedded fonts' cmap tables (font_cmap.py);
  - the RS Ministry of Energy and Mining's copy of the gazette page of its fee rulebook (79/18; vladars.net, read
    from the Wayback Machine, as vladars.net does not answer from the runner).
Amending acts are applied by amend.py (edits in scripts/corpus/amendments/rs-<slug>.json); every inserted text is
checked against the amending act's text (labour_bylaws.apply_amendments). Forms and annexes are not ingested.
--offline re-splits the originals already downloaded to corpus/rs/<slug>/raw/.
"""
import argparse
import contextlib
import datetime as dt
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import doc_text  # noqa: E402
import font_cmap  # noqa: E402
import labour_bylaws as lb  # noqa: E402  (fetch, cut, continuations, amendments)
import pdf_text  # noqa: E402
from fetch_act import ROOT, check_sequence, count_articles, split_articles  # noqa: E402

KRS = "https://koncesije-rs.org/wp-content/uploads/"
KRS_PAGE = "https://koncesije-rs.org/bs/zakoni/"
WAYBACK = "https://web.archive.org/web/{}id_/{}"
MIER = "https://www.vladars.net:443/sr-SP-Cyrl/Vlada/Ministarstva/mper/PAO/Documents/"
# A running header pdf_text.py leaves at the end of a line where a gazette page breaks inside a list item.
HEADER_TAIL = re.compile(r" \d+ СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број \d+ \d{1,2}\.\d{1,2}\.\d{4}\.$")

COMMISSION = ("Text: the copy the Komisija za koncesije Republike Srpske posts on its site (koncesije-rs.org, 'Zakoni i "
              "pravilnici'), retyped by the Commission, not a gazette page; no gazette page of this act was found on a free "
              "official site (Službeni glasnik Republike Srpske needs a login; the RS Government's ministry pages on "
              "vladars.net, read from the Wayback Machine, hold none). The gazette number is the one the Commission's "
              "'Pravni okvir' page (Bosnian version, koncesije-rs.org/bs/zakoni/, read 2026-12-15) gives.")
FONT = ("The PDF was written by Word with Calibri and Cambria embedded as CID fonts whose /ToUnicode tables are wrong: "
        "they put 'п' on the glyphs of both 'о' and 'п' and 'о' on the glyph of 'њ', so a plain text extraction reads "
        "'На пснпву члана' (MH-307 left the act out for that reason). The embedded fonts' own cmap tables map those "
        "glyphs to 'о', 'п' and 'њ'; the text is read through them (scripts/corpus/font_cmap.py), no letter guessed.")
NO_LIST = ("Amendments: Službeni glasnik Republike Srpske has no free act lists (corpus/SOURCES.md); the Commission's page "
           "lists {}, so a later amendment cannot be excluded.")
LAW = ("Adopted under the Zakon o koncesijama 59/13 before its amendments 16/18, 70/20 and 111/21 (corpus/rs/"
       "zakon-o-koncesijama); where it cites or repeats a provision of the law, read it with the law as amended.")

ACTS = [
    {
        "slug": "pravilnik-o-sadrzaju-i-nacinu-vodjenja-registra-ugovora-o-koncesijama",
        "title": "Правилник о садржају и начину вођења регистра уговора о концесијама",
        "gazette": "Službeni glasnik Republike Srpske 65/14",
        "url": KRS + "2019/06/Pravilnik-o-sadr.-nac.-vodj-ug-Cir.pdf",
        "also": [KRS_PAGE, KRS + "2019/06/Prilozi-Cir.docx"],
        "reader": "cmap",
        "start": "На основу члана 35. став 5. и члана 59. став 1. тачка д)",
        "end": "Број: 01-471/14",
        "notes": [
            "Bylaw of the Komisija za koncesije Republike Srpske, with the consent of the RS Government, under Zakon o "
            "koncesijama (RS) čl. 35 st. 5 and čl. 59 st. 1 tač. d (the register of concession contracts), no. 01-471/14 "
            "of 8 July 2014; Službeni glasnik Republike Srpske 65/14; in force on the eighth day after publication "
            "(čl. 15). It repeals the Правилник о Регистру концесија 108/06 (čl. 14). " + LAW,
            COMMISSION,
            FONT,
            "Annexes not ingested: Прилог 1 (form УК, application for entry), Прилог 2 and Прилог 3 (notice of entry), "
            "'саставни дио овог правилника' (čl. 13), which the Commission posts as a separate DOCX (Prilozi-Cir.docx).",
            "Kept as printed: čl. 4 st. 4 is followed by an unnumbered sentence ('Обрасци пријаве за упис и пријаве за "
            "упис промјена доступни су на интернет страници Комисије.'), kept in st. 4 as its second line; "
            "'Минисатрства' (čl. 3 st. 3), 'Министарсво' (čl. 8 st. 6); čl. 4 st. 2 'уговора o концесији' with a "
            "Latin 'o' and closing quotation mark '”' after an opening '\"'; čl. 7 st. 3 'у року 15 дана'.",
            NO_LIST.format("only 65/14 for it"),
        ],
    },
    {
        "slug": "pravilnik-o-postupku-ustupanja-ugovora-o-koncesiji-i-promjeni-vlasnicke-strukture-koncesionara",
        "title": "Правилник о поступку уступања уговора о концесији и промјени власничке структуре концесионара",
        "gazette": "Službeni glasnik Republike Srpske 65/14, 61/17",
        "url": KRS + "2019/06/Pravilnik-o-postupku-ustupanja-ug-Cir.doc",
        "also": [KRS_PAGE],
        "reader": "doc",
        "start": "На основу члана 42. и члана 59.став 1. тачка г)",
        "end": "Предсједник Комисије",
        "layout": {"line_paragraphs": True},
        "joins": ["е) извјештај о степену реализације уговора о концесији потписан од стране Концедента,"],
        "amendments": [{"act": "61/17", "url": KRS + "2019/06/Pravilnik-za-SAJT-KOMISIJE-cir.pdf",
                        "file": "61-17.pdf", "reader": "cmap"}],
        "notes": [
            "Bylaw of the Komisija za koncesije Republike Srpske, with the consent of the RS Government, under Zakon o "
            "koncesijama (RS) čl. 42 and čl. 59 st. 1 tač. g (assignment of a concession contract and change of the "
            "concessionaire's ownership structure), no. 01-472/14 of 8 July 2014; Službeni glasnik Republike Srpske "
            "65/14; in force on the eighth day after publication (čl. 20). It repeals the Правилник о поступку преноса "
            "уговора о концесији и преносу власничких права концесионара 60/11 and 89/11 (čl. 19). " + LAW,
            COMMISSION + " The base text is the Commission's Word file (.doc; its properties name 'Pan-ex' as author, "
            "saved 25 August 2014), read by doc_text.py.",
            "Amended by the Правилник о измјенама и допунама … 61/17 (no. 01-637/17 of 20 June 2017, the Commission "
            "with the Government's consent; in force on the eighth day after publication, its čl. 5), read from the "
            "Commission's PDF (retyped). " + FONT.replace("MH-307 left the act out for that reason", "MH-307 left "
            "it out for that reason") + " Not an official consolidated text.",
            "How 61/17 was read: čl. 1 adds words at the end of čl. 3 st. 1 tač. д) and replaces tač. ђ), adds a new "
            "tač. е), renames former tač. е) as ж) and deletes former tač. ж), as written ('Досадашња тачка е) постаје "
            "тачка ж). Досадашња тачка ж) брише се.'); the words it adds to tač. д) end with ';' inside the quotation "
            "('… у име Концесионара;'), so the list item keeps one ';' after them. čl. 3 replaces čl. 7 st. 3 and in st. "
            "4 puts 'Надлежни орган' for 'Концендент'; čl. 4 deletes 'Концендента,' in čl. 13 tač. е). The base text "
            "prints both words 'Концедент…' (without the first 'н'); the 61/17 amendment's quotations of the old text "
            "spell them as the law does ('концендент'), so the gazette text of 65/14 probably did too: the base text "
            "here is the Commission's retyped copy and is not checked against the gazette. The replacements are "
            "applied to 'Концедент' and 'Концедента,' as printed in the base text. The new čl. 4 st. 1 tač. з) is quoted "
            "ending with a full stop and stays so, before tač. и) and ј). čl. 4 of 61/17 adds the word 'и' 'послије тачке "
            "з)' of čl. 13 without deleting its full stop, so the item reads '… концесионог пројекта. и' (as written, "
            "like 70/20 čl. 10 in the law).",
            "Kept as printed (retyped copy): 'брoj' with a Latin 'o' (preamble), 'Kонцесионара' with a Latin 'K' "
            "(čl. 1 st. 1), 'сатепену' (čl. 3 st. 1 tač. з), 'старне' (čl. 4 st. 1 tač. д), 'потребене' (čl. 7 st. 4), "
            "'следећим' (čl. 4 st. 1). čl. 8, 10 and 17 print unnumbered paragraphs (one entry each); čl. 16 prints an "
            "unnumbered first paragraph followed by '(2)' and '(3)', kept so. čl. 4 st. 1 cites 'члана 2. став 1.' for "
            "the creditor's request, which čl. 2 st. 2 governs; kept.",
            NO_LIST.format("65/14 and 61/17 for it"),
        ],
    },
    {
        "slug": "uputstvo-za-procjenu-postojanja-javnog-interesa-kod-samoinicijativne-ponude",
        "title": "Упутство за процјену постојања јавног интереса код самоиницијативне понуде",
        "gazette": "Službeni glasnik Republike Srpske 103/05",
        "url": KRS + "2019/06/UPzaProcjenuPSamoIn-Cir.pdf",
        "also": [KRS_PAGE],
        "reader": "pdf",
        "start": "На основу члана 14. став 5. и члана 27. став 1. Закона о концесијама",
        "end": "Број: 01-254/05",
        "drop": [("УПУТСТВО", "Члан 1.")],
        "layout": {"line_paragraphs": True},
        "numbered_items": True,
        "notes": [
            "Instruction of the Komisija za koncesije Republike Srpske under the Zakon o koncesijama 25/02 (čl. 14 st. 5, "
            "čl. 27 st. 1; that law was repealed by the Zakon o koncesijama 59/13, čl. 69), no. 01-254/05 of 31 October "
            "2005; the RS Government consented by its Odluka no. 02/1-020-1046/05 of 10 June 2005 (čl. 26); Službeni "
            "glasnik Republike Srpske 103/05; in force on the eighth day after publication (čl. 27). The law of 2013 "
            "requires a new instruction on assessing the public interest (čl. 25 st. 8, čl. 59 st. 1 tač. đ, within six "
            "months, čl. 68 st. 2 tač. a); until then the bylaws in force on 23 July 2013 apply where they do not "
            "contradict it (čl. 68 st. 4). The Commission's page lists this instruction among the bylaws it applies "
            "and names no newer one (2026-12-15). Its terms ('самоиницијативна понуда', 'Министарство', the "
            "Commission's consent by its decision authorising negotiations, čl. 21) are those of the 2002 law; the "
            "2013 law speaks of an 'иницијатива' of an interested person (čl. 25) and gives the Commission no such role.",
            COMMISSION.replace("Text: the copy", "Text: the PDF (text layer, read by pdf_text.py) that"),
            "Not ingested: the 'Образложење' (the Commission's explanatory statement to the Government, printed after "
            "the signature) and, after it, two articles headed 'Члан 9 а.' and 'Члан 9. б' (more competition in the "
            "procedure; the content of the notice of a concession on a self-initiated offer) that the copy prints "
            "without an enacting clause, date or gazette number. The Commission's page cites the instruction as 103/05 "
            "only; whether čl. 9a and 9b were adopted (and published) as an amendment is not known.",
            "Kept as printed: 'подразумјевају' (čl. 3), 'подразумјева' (čl. 5, 6, 9, 19), 'интерса' (čl. 15), "
            "'1.Увод:' without a space (čl. 24), 'генералног пројекта(архитектонско' (čl. 24) and other spaces missing "
            "after ';' in čl. 24 and 25, 'Финансијско (комерцијална) оцјена' (čl. 25), '«Службеном гласнику Републике "
            "Српске»' (čl. 27) and the preamble's '(Службени гласник Републике Српске», број:25/02)' with one "
            "guillemet. The numbered items of čl. 24 and 25 are printed as lines; where an item runs on to a line "
            "starting with a small letter, the two are joined.",
            NO_LIST.format("only 103/05 for it"),
        ],
    },
    {
        "slug": "pravilnik-o-koncesionim-naknadama-i-garancijama-u-oblasti-elektroenergetike-energenata-rudarstva-i-geologije",
        "title": "Правилник о концесионим накнадама и гаранцијама у области електроенергетике, енергената, рударства и "
                 "геологије",
        "gazette": "Službeni glasnik Republike Srpske 79/18",
        "url": WAYBACK.format("20220125014319", MIER + "Pravilnik%20o%20koncesionim%20naknadama%20i%20garancijama%20%20"
                              "broj%207918.pdf"),
        "reader": "pdf",
        "start": "На основу чл. 30н. и 31. Закона о концесијама",
        "end": "Број: 05.08/020-1821-6/18",
        "published": {"issue": "79/18", "date": "2018-08-27",
                      "source": "the page header of Službeni glasnik Republike Srpske 79/18 on its gazette page "
                                "('27.8.2018. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 79')"},
        "notes": [
            "Bylaw of the RS Minister of Industry, Energy and Mining, with the consent of the RS Government, under Zakon o "
            "koncesijama (RS) čl. 30n and 31 (59/13 and 16/18) and Zakon o republičkoj upravi čl. 82 st. 2, no. "
            "05.08/020-1821-6/18 of 10 August 2018; Službeni glasnik Republike Srpske 79/18 (27. 8. 2018), act no. 1508; "
            "in force on the eighth day after publication (čl. 15). It repeals the Правилник о висини концесионе накнаде "
            "и банкарским гаранцијама у области електроенергетике, енергената, рударства и геологије 67/14, 3/16 and "
            "50/16 (čl. 14). The law's later amendments 70/20 and 111/21 (čl. 30n: subsection 1.6) postdate it.",
            "Text: the gazette page (Službeni glasnik Republike Srpske 79/18 pp. 5–6, text layer) that the RS Ministry "
            "of Energy and Mining posted on vladars.net (read from the Wayback Machine, capture of 25 January 2022, as "
            "vladars.net does not answer from the runner); the PDF also holds the end of the act before it (a "
            "Government conclusion) and the start of the act after it, which are cut off. The page header printed "
            "where p. 6 begins, inside čl. 7 st. 3 tač. 13, is dropped.",
            "Kept as printed: čl. 7 st. 3 tač. 1 'oпекарска глина 0,30 KM/t' with a Latin 'o' and 'KM' (the other "
            "items 'КМ' in Cyrillic), čl. 10 tač. 2 'извршењe' and čl. 12 st. 2 'клаузулe' with a Latin 'e', the "
            "quotation marks “…”.",
            "Amendments: the Ministry's document folder on vladars.net (Wayback Machine captures 2022–2025, read again in "
            "MH-309) holds no act amending this one; the Komisija za koncesije RS's report for 2024 cites it as the "
            "'последњим Правилником' and its public calls cite 79/18 alone. Službeni glasnik Republike Srpske has no "
            "free act lists, so a later amendment cannot be excluded. The other ministries' fee rulebooks (101/14 for "
            "agricultural land and public water property, 102/19 for trade, tourism and hospitality, the others not "
            "found) have no free official text (MH-309; corpus/sources/rs.md).",
        ],
    },
]


def reader(kind: str):
    def read(raw: bytes) -> list[str]:
        with contextlib.redirect_stderr(io.StringIO()):
            if kind == "cmap":
                lines = font_cmap.pdf_lines(raw, lb.PROTECT)
            elif kind == "pdf":
                lines = pdf_text.pdf_lines(raw, lb.PROTECT)
            else:
                lines = doc_text.doc_text(raw).splitlines()
        lines = [HEADER_TAIL.sub("", re.sub(r"\s+", " ", line).strip()) for line in lines]
        return [line for line in lines if line]
    return read


def source(act: dict, offline: bool) -> bytes:
    path = lb.folder(act) / "raw" / ("source" + Path(act["url"].split("?")[0]).suffix.lower())
    if offline:
        return path.read_bytes()
    raw = lb.fetch(act["url"])
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def prepare(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = lb.cut(act, reader(act["reader"])(source(act, offline)))
    notes = []
    for first in act.get("joins", []):
        hits = [i for i, line in enumerate(lines[:-1]) if line.startswith(first)]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: join {first!r} matches {len(hits)} lines")
        lines[hits[0]:hits[0] + 2] = [lines[hits[0]] + " " + lines[hits[0] + 1]]
    lines, joined = lb.join_continuations(lines)
    joined += [f"'{first[:30]}' + the next line" for first in act.get("joins", [])]
    if joined:
        notes.append("Lines joined (a paragraph or list item broken over two lines in the source): "
                     + "; ".join(joined) + ".")
    return lines, notes


NUMBERED_ITEM = re.compile(r"^\d{1,2}\.\s?\S")


def merge_numbered_items(articles: list[dict]) -> list[str]:
    """Joins paragraphs that are items '1. …' to the paragraph before them; returns the articles changed."""
    changed = []
    for a in articles:
        out: list[str] = []
        for paragraph in a["paragraphs"]:
            if out and NUMBERED_ITEM.match(paragraph):
                out[-1] += "\n" + paragraph
            else:
                out.append(paragraph)
        if out != a["paragraphs"]:
            a["paragraphs"] = out
            changed.append(a["article"])
    return changed


def build(act: dict, offline: bool) -> None:
    lines, extra = prepare(act, offline)
    notes = list(act["notes"]) + extra
    articles = split_articles(lines, preamble_start=act["start"], **act.get("layout", {}))
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['slug']}: irregular article sequence: {problems}")
    if act.get("numbered_items"):
        merged = merge_numbered_items(articles)
        notes.append("Numbered items printed '1.', '2.', … (" + ", ".join(merged) + ") are list items of the paragraph "
                     "that introduces them ('… садржи, нарочито:'), kept in it one per line; line_paragraphs would "
                     "make each a paragraph.")
    if act.get("amendments"):
        def read_amendment(raw: bytes) -> list[str]:
            for amendment in act["amendments"]:
                if (lb.folder(act) / "raw" / amendment["file"]).read_bytes() == raw:
                    return reader(amendment["reader"])(raw)
            raise SystemExit(f"{act['slug']}: unknown amending act file")
        log = lb.apply_amendments(act, articles, offline, read_amendment)
        notes.append("Amendments applied by scripts/corpus/rs_concession_bylaws.py (amend.py, edits in scripts/corpus/"
                     f"amendments/rs-{act['slug']}.json; every inserted text was found in the amending act): "
                     + "; ".join(log) + ".")
    meta = {
        "title": act["title"],
        "jurisdiction": "rs",
        "rank": "bylaw",
        "gazette": act["gazette"],
        "source_urls": [act["url"]] + act.get("also", []) + [a["url"] for a in act.get("amendments", [])],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": notes,
    }
    if act.get("published"):
        meta["published"] = act["published"]
    base = lb.folder(act)
    base.mkdir(parents=True, exist_ok=True)
    with (base / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles")


for _act in ACTS:
    _act["jurisdiction"] = "rs"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="ingest one act")
    parser.add_argument("--list", action="store_true", help="print the prepared lines of each act and stop")
    args = parser.parse_args()
    for act in ACTS:
        if args.only and act["slug"] != args.only:
            continue
        if args.list:
            print("\n".join(prepare(act, args.offline)[0]))
            continue
        build(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
