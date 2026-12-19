#!/usr/bin/env python3
"""Ingests the state Pravilnik o medicinskim sredstvima (Službeni glasnik BiH 4/10, 21/22; MH-636; čl. 29–33 and 75–84
repealed by 71/12, MH-668).

  python3 scripts/corpus/state_medical_devices.py [--offline]

Source: the act pages of Službeni glasnik BiH on sluzbenilist.ba (free, no login): 4/10 (/page/akt/G6iS6vOUz88=) and
the amending Pravilnik o izmjenama i dopunama 21/22 (/page/akt/SsZTAWNu42U=). Both pages say "Ovaj akt nije unešen na
bosanskom jeziku", but their text is, character for character (whitespace aside), the Bosnian edition printed in the
whole-issue PDFs (/page/PdfDownload?BrojIzdanja=4&NivoIzdavanja_FK=1&GodinaIzdanja=2010, pp. 296-312, Latin YU font
decoded with yu_font.py; 21/22, pp. 27-28): that edition itself uses words such as 'suglasnost', 'uporaba'. The
comparison found only the differences corrected below.

fetch_act.py's splitter is used in-process on the 4/10 page (--allow-irregular: čl. 45 is not printed in the Bosnian
edition, see NOTES), then these corrections, each read on the printed page:
  - čl. 17 st. (2) tač. b): the eight items 'kinetičke energije …' to 'aktivnih medicinskih sredstava …' are printed
    with a dash ('– '), which the page leaves out;
  - čl. 18 st. (1) tač. b) 1): the page has 'intervencin', the gazette prints 'intervención' (kept as printed);
  - čl. 23: the bold title '(PRAVILO 15 - Posebna medicinska sredstva za dezinfekciju, čišćenje i ispiranje', printed
    without its closing parenthesis, becomes the heading (the splitter read it as a paragraph);
  - čl. 37: st. (4) 'U skladu s postojećim propisima, …', which the gazette starts on a new line, is split from st. (3);
then the edits in scripts/corpus/amendments/state-pravilnik-o-medicinskim-sredstvima.json by amend.py: first the repeal
of čl. 29–33 and 75–84 by the Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava 71/12, čl. 18 (in
force 19. 9. 2012; amend.py 'repeal', MH-668: the articles keep their titles and lose their text, and meta.json
'repealed' records each with the words of 71/12 čl. 18, checked against that act in corpus/), then those of 21/22.

--offline re-splits the originals already in raw/.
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
SLUG = "pravilnik-o-medicinskim-sredstvima"
FOLDER = ROOT / "corpus" / "state" / SLUG
EDITS = HERE / "amendments" / f"state-{SLUG}.json"
TITLE = "Pravilnik o medicinskim sredstvima"
GAZETTE = "Službeni glasnik BiH 4/10, 21/22"
URL = "https://www.sluzbenilist.ba/page/akt/G6iS6vOUz88="
URL_AMENDMENT = "https://www.sluzbenilist.ba/page/akt/SsZTAWNu42U="
RAW = "pravilnik-4-10.html"
RAW_AMENDMENT = "pravilnik-izmjene-21-22.html"
# Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava 71/12, čl. 18, as in corpus/ (MH-653, MH-668).
REPEALING = ROOT / "corpus" / "state" / "pravilnik-o-proizvodnji-i-prometu-na-veliko-medicinskih-sredstava"
REPEAL_WORDS = ("Ovaj Pravilnik stupa na snagu osmog dana od dana objavljivanja u \" Službenom glasniku BiH\" i istim se "
                "stavljaju van snage odredbe od člana 29. do 33. i od člana 75. do 84. Pravilnika o medicinskim "
                "sredstvima (\"Službeni glasnik BiH\", broj 4/10).")
REPEALED = [f"čl. {n}" for n in [*range(29, 34), *range(75, 85)]]
REPEAL_BY = ("71/12 čl. 18 (Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava, Službeni glasnik BiH "
             "71/12 of 11. 9. 2012, in force on the eighth day after publication: 19. 9. 2012)")

DASH_ITEMS = ["kinetičke energije", "toplinske energije", "kao i povezi", "električne energije (visokofrekventni",
              "koherentne svjetlosti", "ultrazvuka (litotriptori)", "jonizirajućeg zračenja (radioaktivni",
              "aktivnih medicinskih sredstava"]
# (article, paragraph 1-based, old, new)
FIXES = [("čl. 18", 1, "terapeutsku intervencin radiologiju", "terapeutsku intervención radiologiju")]

NOTES = [
    "Original text: Službeni glasnik BiH 4/10 (Utorak, 19. 1. 2010; the Bosnian edition pp. 296-312, the Croatian pp. "
    "330-346), adopted by the Minister of Civil Affairs on the proposal of the Expert Council of the Agency for Medicinal "
    "Products and Medical Devices under čl. 99 st. (7), 100 st. (4), 106 st. (5), 112 st. (3) and 113 st. (4) of the "
    "Zakon o lijekovima i medicinskim sredstvima Bosne i Hercegovine (58/08); signed 10. 12. 2009 (Broj "
    "08-02-2-1172-1-JD/09); 'stupa na snagu osmog dana od dana objave …, a primjenjivat će se do usvajanja propisa o "
    "preuzimanju odgovarajućih direktiva Evropske unije' (čl. 92). Amended by the Pravilnik o izmjenama i dopunama "
    "Pravilnika o medicinskim sredstvima, 21/22 (Utorak, 12. 4. 2022, pp. 27-28; signed by the Minister of Civil "
    "Affairs 1. 4. 2022, Broj 08-02-2-1340/22; in force on the eighth day after publication, its čl. 6), applied here "
    "by amend.py: čl. 1 adds čl. 5 st. (4) (classes A-D of in vitro devices, rules 1-7), čl. 2 replaces čl. 8, čl. 3 "
    "replaces čl. 69 st. (1) tač. c); its čl. 4 replaces the forms of Prilog 1 and 3 (not in this corpus, see below) "
    "and its čl. 5 states that it takes over Annex VIII of Regulation (EU) 2017/746 (not a change to the text). No "
    "official consolidated text.",
    "Source: the act pages of sluzbenilist.ba, 4/10 " + URL + " and 21/22 " + URL_AMENDMENT + ". Each page says 'Ovaj akt "
    "nije unešen na bosanskom jeziku' (also in the Croatian and Serbian views), but its text was compared, whitespace "
    "removed, with the Bosnian edition of the whole-issue PDFs, which are free for these issues "
    "(/page/PdfDownload?BrojIzdanja=4&NivoIzdavanja_FK=1&GodinaIzdanja=2010, Latin YU font decoded with yu_font.py; "
    "BrojIzdanja=21 … GodinaIzdanja=2022): identical except for the hyphens at line ends of the print, the division "
    "titles (kept in 'part'), the two corrections below, and the headings of čl. 8 and čl. 60, which the Bosnian "
    "edition prints 'Članak 8.' and 'Članak 60.' (as it prints 'Članak 91.'), the page 'Član'. The Bosnian edition "
    "itself uses Croatian words ('suglasnost', 'uporaba', 'sukladnost'); they are kept. (MH-636)",
    "Corrected from the printed Bosnian edition: čl. 17 st. (2) tač. b), the eight items from 'kinetičke energije "
    "(plućni ventilatori);' to 'aktivnih medicinskih sredstava …' are printed with a leading dash '– ', which the page "
    "leaves out; čl. 18 st. (1) tač. b) 1) reads 'terapeutsku intervención radiologiju' as printed (the page: "
    "'intervencin'); čl. 23, the bold title '(PRAVILO 15 - Posebna medicinska sredstva za dezinfekciju, čišćenje i "
    "ispiranje', printed without its closing parenthesis, is the article's heading, as the other rules' titles; čl. 37 "
    "st. (4) 'U skladu s postojećim propisima, …', which the gazette starts on a line of its own, is a paragraph of "
    "its own (the page joins it to st. (3)).",
    "čl. 45 is not printed in the Bosnian edition (p. 303-304: 'Član 44.' is followed by 'Član 46.') nor in the Croatian "
    "one (p. 337: 'Članak 44.', then 'Članak 46.'), and the page has none: the gap is kept as printed (articles 1-44, "
    "46-92). The Serbian edition (sluzbenilist.ba Serbian view of the same page) prints it, under the title "
    "'(Хемијска, физичка и биолошка својства медицинских средстава)': 'Медицинска средства у погледу хемијских, "
    "физичких и биолошких својстава морају бити: a) ефикасна и безбједна за корисника и терапеута; b) компатибилна са "
    "биолошким ткивима, станицама и тјелесним текућинама са којима долазе у контакт; c) нетоксична или прихватљиво "
    "токсична у односу на циљ и сврху употребе; д) незапаљива и примјењива према намјени; e) формулисана, произведена "
    "и пакована тако да их је могуће безбједно употребљавати у односу на материјале и гасове са којима долазе у "
    "контакт током употребе; f) усклађена са прописима о лијековима, ако садрже лијек у свом саставу; g) "
    "формулисана, израђена и пакована тако да се ризик смањи на најмању могућу мјеру, ако би лијек испаравао "
    "(одлазио) из медицинског средства; h) формулисана и израђена тако да ризик по корисника и околину, који би могао "
    "наступити при ненамјерном уласку материје у медицинско средство, нестане или се смањи на најмању могућу мјеру.' "
    "It is the 'posebni zahtjevi … u odnosu na kemijska, fizička i biološka svojstva' that čl. 44 tač. a) lists. Not "
    "added to the Bosnian text; a finding that needs it cites the Serbian edition.",
    "Annexes: čl. 91 'Sastavni dio ovog Pravilnika su i doprinosi od 1. do 5.' ('doprinosi' as printed, for 'prilozi'). "
    "The annexes are forms printed as scanned images after the Bosnian edition (pp. 313-329, no text layer; p. 313 is "
    "'Prilog 1', 'ZAHTJEV ZA UPIS MEDICINSKOG SREDSTVA KLASE I U REGISTAR MEDICINSKIH SREDSTAVA'); they are not "
    "transcribed here. 21/22 čl. 4 replaced the forms of Prilog 1 and 3 with new ones (not read).",
    "Repealed articles (MH-668): the Pravilnik o proizvodnji i prometu na veliko medicinskih sredstava, Službeni glasnik "
    "BiH 71/12 (11. 9. 2012; corrected by 64/13, which does not touch čl. 18; corpus/state/pravilnik-o-proizvodnji-i-"
    "prometu-na-veliko-medicinskih-sredstava), čl. 18: 'Ovaj Pravilnik stupa na snagu osmog dana od dana objavljivanja "
    "u \" Službenom glasniku BiH\" i istim se stavljaju van snage odredbe od člana 29. do 33. i od člana 75. do 84. "
    "Pravilnika o medicinskim sredstvima (\"Službeni glasnik BiH\", broj 4/10).' So čl. 29–33 (Dio peti, production) "
    "and čl. 75–84 (Dio deseti, wholesale trade, import and export) ceased to have effect on 19. 9. 2012; 71/12 "
    "regulates the same matters (its Dio prvi and Dio drugi). They are kept with their titles and no text (amend.py "
    "'repeal', edits '71/12 čl. 18', applied before 21/22, which does not touch them), and meta.json 'repealed' records "
    "each with the words of 71/12 čl. 18 in 'footnote' (the repealing article's words, not a footnote of the source; "
    "\"kind\": \"act\"); state_medical_devices.py checks them against 71/12 čl. 18 in corpus/. Their text as "
    "printed in 4/10 is in the git history of articles.jsonl (before MH-668). The rest of 4/10 (classification, "
    "essential requirements, the register of devices, clinical trials, advertising, vigilance) is not repealed by 71/12.",
    "Printed as in the gazette (not corrected): 'a) a) medicinska sredstva koja sadrže krvne pripravke' (čl. 3 st. (7)), "
    "'Medicinska srestva' (čl. 44), 'USLOVI ZA ZA UPIS' (the title of Dio deveti), 'Europske umje' and 'U slučaju daje' "
    "in the text 21/22 wrote (čl. 69 st. (1) tač. c), čl. 8 st. (2)), the list of čl. 72 lettered a), c), d), e), f) (no "
    "b)), the items 'a)' printed on the line of the lead-in in čl. 79 st. (1) and čl. 85 st. (2), and the other slips "
    "of the print.",
]


def correct(articles: list[dict]) -> None:
    by_id = {a["article"]: a for a in articles}
    para = by_id["čl. 17"]["paragraphs"][1]
    for start in DASH_ITEMS:
        if para.count("\n" + start) != 1:
            raise SystemExit(f"čl. 17 st. 2: expected one line starting {start!r}")
        para = para.replace("\n" + start, "\n– " + start)
    by_id["čl. 17"]["paragraphs"][1] = para
    a23 = by_id["čl. 23"]
    if not a23["paragraphs"][0].startswith("(PRAVILO 15 - ") or "heading" in a23:
        raise SystemExit("čl. 23: title not found as first paragraph")
    a23["heading"] = a23["paragraphs"].pop(0)
    a37 = by_id["čl. 37"]
    third = a37["paragraphs"][2]
    cut = " (4) U skladu s postojećim propisima"
    if len(a37["paragraphs"]) != 3 or third.count(cut) != 1:
        raise SystemExit("čl. 37: expected st. (4) inside st. (3)")
    i = third.index(cut)
    a37["paragraphs"][2:] = [third[:i], third[i + 1:]]
    for art, n, old, new in FIXES:
        text = by_id[art]["paragraphs"][n - 1]
        if text.count(old) != 1:
            raise SystemExit(f"{art} st. {n}: expected {old!r} once")
        by_id[art]["paragraphs"][n - 1] = text.replace(old, new)


def check_repeal(articles: list[dict]) -> None:
    """The articles emptied are those 71/12 čl. 18 repeals, and its words are in that act as in corpus/."""
    empty = [a["article"] for a in articles if not a["paragraphs"]]
    if empty != REPEALED:
        raise SystemExit(f"articles without text {empty}, expected {REPEALED}")
    for line in (REPEALING / "articles.jsonl").read_text(encoding="utf8").splitlines():
        a = json.loads(line)
        if a["article"] == "čl. 18":
            if " ".join(REPEAL_WORDS.split()) not in " ".join(" ".join(a["paragraphs"]).split()):
                raise SystemExit("71/12 čl. 18 in corpus/ does not hold the words recorded")
            return
    raise SystemExit("71/12 čl. 18 not found in corpus/")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    args = parser.parse_args()
    raw_dir = FOLDER / "raw"
    if args.offline:
        raw = (raw_dir / RAW).read_bytes()
    else:
        raw, _, _ = fetch_act.download(URL)
        amendment, _, _ = fetch_act.download(URL_AMENDMENT)
        raw_dir.mkdir(parents=True, exist_ok=True)
        (raw_dir / RAW).write_bytes(raw)
        (raw_dir / RAW_AMENDMENT).write_bytes(amendment)
    lines = fetch_act.lines_of(raw, RAW, "text/html")
    articles = fetch_act.split_articles(lines, allow_irregular=True)
    ids = [a["article"] for a in articles]
    expected = [f"čl. {n}" for n in range(1, 93) if n != 45]
    if ids != expected:
        raise SystemExit(f"unexpected articles: {ids}")
    correct(articles)
    log = amend.apply(articles, json.loads(EDITS.read_text(encoding="utf8")))
    check_repeal(articles)

    old = json.loads((FOLDER / "meta.json").read_text(encoding="utf8")) if (FOLDER / "meta.json").exists() else {}
    meta = {
        "title": TITLE,
        "jurisdiction": "state",
        "rank": "bylaw",
        "gazette": GAZETTE,
        "source_urls": [URL, URL_AMENDMENT],
        "fetched_at": old.get("fetched_at") if args.offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": fetch_act.count_articles(articles),
        "published": {"issue": "4/10", "date": "2010-01-19",
                      "source": "the masthead of the issue's PDF ('Utorak, 19.1.2010.', Službeni glasnik BiH broj 4)"},
        "notes": NOTES + [AMENDMENT_CHECK, "Edits applied: " + "; ".join(log) + "."],
        "repealed": {a: {"by": REPEAL_BY, "footnote": REPEAL_WORDS, "kind": "act"} for a in REPEALED},
    }
    for key in ("norms_partial", "validity"):
        if old.get(key):
            meta[key] = old[key]
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(FOLDER / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{FOLDER.relative_to(ROOT)}: {meta['articles']} articles")
    return 0


AMENDMENT_CHECK = (
    "Amendment check (2026-12-19, MH-636): the act lists of Službeni glasnik BiH 2010-2026 (gazette_toc.py --gazette bih "
    "--match 'PRAVILNIKA O MEDICINSKIM|PRAVILNIK O MEDICINSKIM|MEDICINSKIM SREDSTVIMA'; 1,603 issues read, 2026 to its "
    "88th issue; issues listing no act whose PDF was not conclusive: 2013/016, 2014/091, 2015/015 047 049 064 066, "
    "2016/027 050 073, 2017/031 061 063 065, 2018/073, 2019/018 031 047 049 051 057 058 067 071, 2020/003 005 009 011 "
    "019 037 042 050, 2021/037 055 072, 2022/002 007 009 020 032 034 036 048 052 058 061 063 088, 2023/033 067 069 "
    "073 089, 2024/001 030 045 076, 2025/019 027 055 061 080, 2026/001 005) list the rulebook (4/10), the Pravilnik o "
    "izmjenama i dopunama (21/22) and, in 7/17, two lists of BiH standards 'uz Pravilnik o medicinskim sredstvima' "
    "published by the Ministry of Foreign Trade and Economic Relations (presumption of conformity with Directives "
    "93/42/EEC and 98/79/EC; not amendments, not ingested). No replacing rulebook was found. Other Agency rulebooks on "
    "the same matters were not checked for derogations, e.g. the Pravilnik o proizvodnji i prometu na veliko "
    "medicinskih sredstava (71/12, correction 64/13), the Pravilnik o dobroj distributivnoj praksi (GDP) medicinskih "
    "sredstava (75/18) and the Pravilnik o praćenju neželjenih pojava vezanih za medicinska sredstva (58/12). MH-653 "
    "ingested and read those three: 71/12 čl. 18 repeals čl. 29–33 and 75–84 of this rulebook (applied here, MH-668); "
    "58/12 and 75/18 repeal or amend none of its articles.")

if __name__ == "__main__":
    sys.exit(main())
