#!/usr/bin/env python3
"""Ingests the state laws on international legal assistance in criminal matters and on the Rome Statute (Tier 2; MH-2822).

  python3 scripts/corpus/state_criminal_cooperation.py [--only KEY] [--offline] [--compare]

  assistance  Zakon o međunarodnoj pravnoj pomoći u krivičnim stvarima, 53/09 (copy of the Prosecutor's Office of BiH) with
              58/13 (its act page on sluzbenilist.ba) applied.
  rome        Zakon o primjeni Rimskog statuta Međunarodnog krivičnog suda i saradnji s Međunarodnim krivičnim sudom, 84/09
              (copy of the same office).

--compare compares the article numbers, the paragraph and item labels and every other number of the two base laws with the
same office's copies of the Croatian and the Serbian edition, and the words of 58/13 with its copy; it prints the
differences and stops. The build is procurement.py's (build_act). Python 3 standard library only (and the vendored pypdf).
"""
import argparse
import difflib
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from gazette_diff import html_lines  # noqa: E402
from gazette_toc import latin  # noqa: E402

DOCS = "https://tuzilastvobih.gov.ba/files/docs/"
PAGE_58_13 = "https://www.sluzbenilist.ba/page/akt/3Lshtd1ntvI="
COPY_58_13 = DOCS + "novi_zakoni/Zakon_o_medjunarodnoj_pravnoj_pomoci_u_krivicnim_stvarima-izmjene.bos.pdf"
CHECKED = ("Act lists of Službeni glasnik BiH 2009 to 2026 (gazette_toc.py --match 'PRAVNOJ POMO' --match 'RIMSK', 2026-12-29): {}. "
           "Some issues list no act and have no readable edition, so they stay unchecked: {}.")
OPEN_2009 = ("16/13; 91/14; 15, 47, 49, 64, 66/15; 27, 50, 73/16; 31, 61, 63, 65/17; 73/18; 18, 31, 47, 49, 51, 57, 58, 67, 71/19; "
             "3, 5, 9, 11, 19, 37, 42, 50/20; 37, 55, 72/21; 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88/22; 33, 67, 69, 73, 89/23; "
             "1, 30, 45, 76/24; 19, 27, 55, 61, 80/25; 1, 5/26")


def reader(raw: bytes) -> list[str]:
    if raw[:4] == b"%PDF":
        return labour_bylaws.text_lines({}, raw)
    return html_lines(raw.decode("utf8"))


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The act's lines from its first division to its last article, with titles and a sentence broken over two lines joined."""
    lines = reader(labour_bylaws.source(act, offline))
    lines = lines[lines.index(act["first"]):]
    lines = lines[:next(i for i, line in enumerate(lines) if line.startswith(act["last"])) + 1]
    for above, below in act["broken"]:
        at = [i for i, line in enumerate(lines[:-1]) if line.endswith(above) and lines[i + 1].startswith(below)]
        if len(at) != 1:
            raise SystemExit(f"{act['slug']}: {above!r} above {below!r} found {len(at)} times")
        lines[at[0]:at[0] + 2] = [lines[at[0]] + " " + lines[at[0] + 1]]
    act["start"] = "(tekst zakona)"   # a mark of our own, cut again by procurement.prepare
    return [act["start"], *lines], []


def split_unnumbered(act: dict, articles: list[dict]) -> list[str]:
    """čl. 14 has two paragraphs without numbers; each is an entry of its own."""
    article = next(a for a in articles if a["article"] == "čl. 14")
    article["paragraphs"] = article["paragraphs"][0].split("\n")
    return []


ACTS = {
    "assistance": {
        "jurisdiction": "state",
        "slug": "zakon-o-medjunarodnoj-pravnoj-pomoci-u-krivicnim-stvarima",
        "title": "Zakon o međunarodnoj pravnoj pomoći u krivičnim stvarima",
        "gazette": "Službeni glasnik BiH 53/09, 58/13",
        "url": DOCS + "Zakon_o_medjunarodnoj_pravnoj_pomoci_53_09_bos.pdf",
        "others": [DOCS + "Zakon_o_medjunarodnoj_pravnoj_pomoci_53_09_hrv.pdf",
                   DOCS + "Zakon_o_medjunarodnoj_pravnoj_pomoci_53_09_srp.pdf"],
        "first": "POGLAVLJE I. OPĆE ODREDBE",
        "last": "Ovaj zakon stupa na snagu osmog dana",
        "broken": [("STRANACA IZ", "BOSNE I HERCEGOVINE"), ("IZRUČENJE IZ DRUGE", "DRŽAVE"),
                   ("DRŽAVE U BOSNU I", "HERCEGOVINU"), ("HERCEGOVINE U STRANU", "DRŽAVU")],
        "fix": split_unnumbered,
        "amendments": [{"act": "58/13", "file": "58-13.html", "url": PAGE_58_13}],
        "also": [COPY_58_13],
        "published": {"issue": "53/09", "date": "2009-07-07",
                      "source": "act list of Službeni glasnik BiH 53/09 on sluzbenilist.ba (gazette_toc.py, MH-2822)"},
        "notes": [
            "Law of the Parliamentary Assembly of BiH, PSBiH broj 360/09 of 15 June 2009, Službeni glasnik BiH 53/09 (7. 7. 2009), amended by 58/13 "
            "(23. 7. 2013); each in force on the eighth day after publication. It governs extradition, the transfer of prosecution and of sentenced "
            "persons, the enforcement of foreign judgments and other assistance, where a treaty does not provide otherwise. By čl. 93 st. 1 chapters "
            "XXX and XXXI of the Zakon o krivičnom postupku BiH ceased to apply.",
            "Not an official consolidated text: none was found. The text is 53/09 with 58/13 applied by hand (amend.py); 58/13 changed 38 articles, "
            "among them the grounds of refusal (čl. 9, 10), detention for extradition (čl. 37 to 41) and the decision against extradition (čl. 45), and "
            "added čl. 16a to 16c, 24a to 24c and 92a.",
            "53/09 is the Bosnian copy of the Prosecutor's Office of BiH (tuzilastvobih.gov.ba), a retyped text: the gazette lists no act page and "
            "gives no free issue for 2009. Its article numbers, labels and numbers were compared with the same office's Croatian and Serbian copies: "
            "they agree, but for numbers written as words. Typing slips are kept: čl. 4 st. 7 'Herceovine', čl. 5 st. 1 'pavosudnom', čl. 66 st. 4 'ćemu'.",
            "58/13 is the free act page of the gazette (sluzbenilist.ba); the Prosecutor's Office's copy has the same words. The page says that the act "
            "was not entered in Bosnian and shows a text that is the Bosnian copy word for word.",
            "How 58/13 was read: čl. 25 ('u odgovarajućem padežu') puts the new name of the Interpol office in the case each place needs; čl. 28 adds "
            "its words to čl. 63 st. 1 tač. d without their full stop, since the item ends with a semicolon; čl. 8 leaves a comma before 'i oduzimanje "
            "predmeta pronađenih u pretresu' in čl. 13; čl. 41 was deleted without renumbering.",
            "Kept as printed in 58/13: čl. 94 cites 'člana 3. ovog zakona' and 'članom 10. ovog zakona', which are the articles of the amending law on "
            "Eurojust and on joint teams (here čl. 4 st. 4 and 5 and čl. 24); čl. 24a st. 8 'krivična djela iz stava (1) tačka d)', which stand in st. 2; "
            "čl. 28 st. 3 ends without a full stop; čl. 85 st. 5 'organ države moliteljice'; čl. 9 st. 1 tač. d 'izvrštiti'; čl. 84 st. 3 'orginalni'.",
            CHECKED.format("58/13 only", OPEN_2009),
            "The instructions and forms the law provides for (čl. 4 st. 5, 29, 94, 95, 96) were not looked for, nor decisions of the Constitutional Court of BiH on this law.",
        ],
    },
    "rome": {
        "jurisdiction": "state",
        "slug": "zakon-o-primjeni-rimskog-statuta-medjunarodnog-krivicnog-suda-i-saradnji-s-medjunarodnim-krivicnim-sudom",
        "title": "Zakon o primjeni Rimskog statuta Međunarodnog krivičnog suda i saradnji s Međunarodnim krivičnim sudom",
        "gazette": "Službeni glasnik BiH 84/09",
        "url": DOCS + "Zakon_o_primjeni_Rimskog_statuta_Medjunarodnog_krivicnog_suda_i_saradnji_s_Medjunarodnim_krivicnim_sudom_84_09_bos.pdf",
        "others": [DOCS + "Zakon_o_primjeni_Rimskog_statuta_Medjunarodnog_kaznenog_suda_i_suradnji_s_Medjunarodnim_kaznenim_sudom_84_09_hrv.pdf",
                   DOCS + "Zakon_o_primjeni_Rimskog_statuta_Medjunarodnog_krivicnog_suda_i_saradnji_sa_Medjunarodnim_krivicnim_sudom_84_09_srp.pdf"],
        "first": "DIO PRVI - OPĆE ODREDBE",
        "last": "Ovaj Zakon stupa na snagu osmog dana",
        "broken": [("PRED MEĐUNARODNIM KRIVIČNIM", "SUDOM"), ("ODLUKA MEĐUNARODNOG", "KRIVIČNOG SUDA"),
                   ("STRANAKA I DRUGIH ORGANA", "SUDA"), ("krivična djela iz člana 5.", "Rimskog statuta, počinjena"),
                   ("nadležni organi su:", "Sud Bosne i Hercegovine")],
        "amendments": [],
        "published": {"issue": "84/09", "date": "2009-10-27",
                      "source": "act list of Službeni glasnik BiH 84/09 on sluzbenilist.ba (gazette_toc.py, MH-2822)"},
        "notes": [
            "Law of the Parliamentary Assembly of BiH, PSBiH broj 445/09 of 19 October 2009, Službeni glasnik BiH 84/09 (27. 10. 2009), in force on "
            "the eighth day after publication. As first published; no amendment was found.",
            "The Bosnian copy of the Prosecutor's Office of BiH (tuzilastvobih.gov.ba), a retyped text: the gazette lists no act page and gives no free "
            "issue for 2009. Its article numbers, labels and numbers are the same as in that office's Croatian and Serbian copies.",
            "The Rome Statute itself (Međunarodni ugovori 2/02, čl. 2 tač. b), which this law cites throughout, is not in the corpus.",
            CHECKED.format("no act amends the law", OPEN_2009),
            "Decisions of the Constitutional Court of BiH on this law were not searched.",
        ],
    },
}


def numbers(lines: list[str]) -> list[str]:
    """Article headings, item labels (without their letter: the Serbian edition letters items а, б, в) and numbers, in order."""
    text = latin("\n".join(lines)).replace("^lan ", "Član ").replace("Članak ", "Član ")   # "^lan": the YU font of the Serbian 53/09
    text = text[re.search(r"^Član 1\.?$", text, re.M).start():]
    return re.findall(r"Član \d+|item|\d+", re.sub(r"(?m)^[^\W\d]\)|^[~^`{}|\]\[\\@]\)", "item", text))


def differences(name: str, a: list[str], b: list[str]) -> None:
    print("==", name, len(a), len(b))
    for tag, i, j, k, m in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if tag != "equal":
            print(" ".join(a[max(0, i - 5):i]), "[", " ".join(a[i:j]), "|", " ".join(b[k:m]), "]", " ".join(a[j:j + 3]))


def compare() -> None:
    for key, act in ACTS.items():
        base = numbers(reader(labour_bylaws.fetch(act["url"])))
        for url in act["others"]:
            differences(f"{key}: Bosnian copy | {url.rsplit('/', 1)[1]}", base, numbers(reader(labour_bylaws.fetch(url))))
    texts = ["\n".join(reader(labour_bylaws.fetch(url))) for url in (PAGE_58_13, COPY_58_13)]
    page, copy = (re.findall(r"\w+|[^\w\s]", t[t.index("Na osnovu člana IV"):]) for t in texts)
    differences("58/13: gazette page | the Office's copy", page, copy[:len(page)])   # the copy goes on with the Croatian edition


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="print how the other copies differ, and stop")
    args = parser.parse_args()
    if args.compare:
        compare()
        return 0
    for key in [args.only] if args.only else ACTS:
        procurement.build_act({**ACTS[key], "read": read, "reader": reader}, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
