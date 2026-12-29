#!/usr/bin/env python3
"""Ingests the RS laws on the confiscation of property derived from crime (65/18) and on the suppression of corruption,
organised and the most serious economic crime (39/16 with 91/17) (MH-2825).

  python3 scripts/corpus/rs_confiscation_corruption.py [--offline] [--only SLUG]

All three texts are gazette pages in Cyrillic with a text layer: issue 65/18 posted by the Agency that manages confiscated
property (auoirs.net), 39/16 and the pages of 91/17 posted by the Republic Public Prosecutor's Office
(rt-rs.pravosudje.ba). 91/17 is applied by amend.py from
scripts/corpus/amendments/rs-zakon-o-suzbijanju-korupcije-organizovanog-i-najtezih-oblika-privrednog-kriminala.json, every
inserted text looked up in the amending act. The build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from rs_juveniles import LOOKALIKES  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

PORTAL = "https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/"
DATE = r"\d{1,2}\.\d{1,2}\.\d{4}\."
# The running header where the text layer puts it inside a line: "… лице 4 СЛУЖБЕНИ ГЛАСНИК … - Број 91 4.10.2017."
HEADER = re.compile(rf" ?(?:\d+ |{DATE} )СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број \d+ (?:{DATE}|\d+)$")
MASTHEAD = ("СЛУЖБЕНИ ГЛАСНИК", "Жиро рачуни:")   # the issue's masthead, which the text layer puts between two columns


def cyrillic(line: str) -> str:
    """Latin letters typed among Cyrillic ones ('Mинистарства', 'износe', 'O жалби') as the Cyrillic they stand for."""
    line = re.sub(r"[^\W\d_]+", lambda m: m[0].translate(LOOKALIKES) if re.search("[Ѐ-ӿ]", m[0]) else m[0], line)
    return re.sub(r"(?<!\S)(O|je)(?= [Ѐ-ӿ])", lambda m: m[0].translate(LOOKALIKES), line)


def act_lines(raw: bytes, first: str) -> list[str]:
    """The lines of one act of a gazette issue, from the line `first` under its heading 'ЗАКОН' to its signature."""
    lines = [HEADER.sub("", line) for line in labour_bylaws.text_lines({}, raw)]
    starts = [i for i, line in enumerate(lines) if line.startswith(first) and lines[i - 1] == "ЗАКОН"]
    if len(starts) != 1:
        raise SystemExit(f"{first!r} under 'ЗАКОН' found {len(starts)} times")
    end = next(i for i in range(starts[0], len(lines)) if lines[i].startswith("Број: 02/1-021-"))
    lines = lines[starts[0]:end]
    if MASTHEAD[0] in lines:
        a = lines.index(MASTHEAD[0])
        b = next(i for i in range(a, len(lines)) if lines[i].startswith(MASTHEAD[1]))
        lines = lines[:a] + lines[b + 1:]
    out: list[str] = []
    for line in map(cyrillic, lines):
        if out and out[-1].endswith("-") and re.match("[а-яђјљњћџ]", line):   # a word divided over a column's end
            out[-1] = out[-1][:-1] + line
        elif out and out[-1].endswith("бр.") and re.match(r"\d", line):
            out[-1] += " " + line
        else:
            out.append(line)
    return labour_bylaws.join_continuations(out)[0]


def reader(first: str):
    return lambda raw: act_lines(raw, first)


CONFISCATION = {
    "jurisdiction": "rs",
    "slug": "zakon-o-oduzimanju-imovine-koja-je-proistekla-izvrsenjem-krivicnog-djela",
    "title": "Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela",
    "gazette": "Službeni glasnik Republike Srpske 65/18",
    "published": {"issue": "65/18", "date": "2018-07-16",
                  "source": "act list of Službeni glasnik Republike Srpske 65/2018 on online.slglasnik.org (gazette_toc.py, MH-2825)"},
    "url": "https://auoirs.net/wp-content/uploads/2020/03/broj-065.pdf",
    "reader": reader("О ОДУЗИМАЊУ ИМОВИНЕ КОЈА ЈЕ ПРОИСТЕКЛА"),
    "start": "О ОДУЗИМАЊУ ИМОВИНЕ",
    "end": None,
    "amendments": [],
    "consolidated": True,
    "consolidation": {
        "status": "as_published", "by": "Službeni glasnik Republike Srpske 65/18",
        "by_bs": "Službeni glasnik Republike Srpske 65/18",
        "evidence": "they show no act amending the law"},
    "also": ["https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
             "zakon-o-oduzimanju-imovine-koja-je-proistekla-izvrsenjem-krivicnog-djela"],
    "notes": [
        "Law of the National Assembly of Republika Srpska, adopted on 21 June 2018 (Broj: 02/1-021-677/18), Službeni glasnik "
        "Republike Srpske 65/18 of 16 July 2018. In force on the eighth day after publication (čl. 84). It repealed the Zakon o "
        "oduzimanju imovine stečene izvršenjem krivičnog djela 12/10 (čl. 83).",
        "The gazette's act lists 2016-2026 (online.slglasnik.org, gazette_toc.py, 2026-12-29, to issue 124/2026): they show no act "
        "amending the law. Issues whose list was not conclusive: 2016: 75, 99; 2018: 55, 110; 2020: 113; 2021: 3; 2022: 116; "
        "2024: 74, 104.",
        "Source: the whole issue 65/18 as a PDF with a text layer, posted by the Agency for the Management of Confiscated Property "
        "of Republika Srpska (auoirs.net), in Cyrillic. The National Assembly's page of the law did not answer on 2026-12-29, so its "
        "adopted text was not compared.",
        "Kept as printed: čl. 80 st. 1 tač. 2 to 4 name as the bases of the rulebooks čl. 42 st. 5, čl. 43 st. 2 and čl. 44 st. 2, "
        "while the rulebooks are provided for in čl. 49 st. 4, čl. 50 st. 2 and čl. 51 st. 2; čl. 35 extends 'čl. 30. do 35.', itself "
        "included; čl. 23 st. 2 prints 'зависно од фазе поступке'.",
        "Latin letters the page types among Cyrillic ones ('примјењујe', 'Mинистарства', 'износe', 'oбезбјеђења', 'O жалби') are "
        "written as the Cyrillic letters they stand for."],
}

CORRUPTION = {
    "jurisdiction": "rs",
    "slug": "zakon-o-suzbijanju-korupcije-organizovanog-i-najtezih-oblika-privrednog-kriminala",
    "title": "Zakon o suzbijanju korupcije, organizovanog i najtežih oblika privrednog kriminala",
    "gazette": "Službeni glasnik Republike Srpske 39/16, 91/17",
    "published": {"issue": "39/16", "date": "2016-05-18",
                  "source": "act list of Službeni glasnik Republike Srpske 39/2016 on online.slglasnik.org (gazette_toc.py, MH-2825)"},
    "url": PORTAL + "41330",
    "reader": None,   # set below: the act and its amending act stand under different headings
    "start": "О СУЗБИЈАЊУ КОРУПЦИЈЕ",
    "end": None,
    "amendments": [{"act": "91/17", "file": "91-17.pdf", "url": PORTAL + "157825"}],
    "also": ["https://rt-rs.pravosudje.ba/vstvfo/S/108/article/68378",
             "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
             "zakon-o-suzbijanju-korupcije-organizovanog-i-najtezih-oblika-privrednog-kriminala"],
    "notes": [
        "Law of the National Assembly of Republika Srpska, adopted on 11 February 2016 (Broj: 02/1-021-128/16), Službeni glasnik "
        "Republike Srpske 39/16 of 18 May 2016, in force on 1 July 2016 (čl. 35). It repealed the Zakon o suzbijanju organizovanog i "
        "najtežih oblika privrednog kriminala 37/06, 69/06, 99/07 (čl. 34).",
        "Not an official consolidated text: none was found. The text is 39/16 with the Zakon o izmjeni i dopunama 91/17 of 4 October "
        "2017 (adopted 13 September 2017, Broj: 02/1-021-981/17), in force on the eighth day after publication (its čl. 5). Its čl. 4, "
        "not part of this text: criminal cases in which its čl. 3 changed the court's subject-matter jurisdiction and which had begun "
        "before the competent court are finished under the earlier rules.",
        "The gazette's act lists 2016-2026 (online.slglasnik.org, gazette_toc.py, 2026-12-29, to issue 124/2026) show no other act "
        "amending the law. Issues whose list was not conclusive: 2016: 75, 99; 2018: 55, 110; 2020: 113; 2021: 3; 2022: 116; "
        "2024: 74, 104.",
        "Sources: the gazette pages of 39/16 and 91/17, PDFs with a text layer posted by the Republic Public Prosecutor's Office "
        "(rt-rs.pravosudje.ba, article 68378), in Cyrillic. The unofficial consolidated text in the body of that page is not used. The "
        "National Assembly's page did not answer on 2026-12-29, so its adopted texts were not compared.",
        "91/17 čl. 1 adds 'јавног' after 'јединица' in čl. 1 'and in the whole text in the appropriate case': read as every place where "
        "'јединица' stands before 'тужилаштва' (čl. 1 and the title of chapter II), not the unit 'Јединица за истраге и безбједност'. "
        "91/17 čl. 2 adds 'јавног' after 'републичког' in čl. 4 st. 1 'and in the whole text': read as every 'републички тужилац' and "
        "'Републичко тужилаштво', also in titles. 'Тужилаштво' without those words ('Посебно одјељење тужилаштва', 'Окружно "
        "тужилаштво', 'Закон о тужилаштвима') is left as 39/16 prints it; the unofficial text on the Office's page does the same in "
        "čl. 3 and 4.",
        "Latin letters the page types among Cyrillic ones are written as the Cyrillic letters they stand for."],
}


def corruption_lines(raw: bytes) -> list[str]:
    text = "\n".join(labour_bylaws.text_lines({}, raw))
    amending = "О ИЗМЈЕНИ И ДОПУНАМА ЗАКОНА О СУЗБИЈАЊУ"
    return act_lines(raw, amending if "\n" + amending in text else "О СУЗБИЈАЊУ КОРУПЦИЈЕ")


CORRUPTION["reader"] = corruption_lines
ACTS = [CONFISCATION, CORRUPTION]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[act["slug"] for act in ACTS])
    args = parser.parse_args()
    for act in ACTS:
        if args.only in (None, act["slug"]):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
