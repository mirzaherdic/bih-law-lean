#!/usr/bin/env python3
"""Ingests the Brčko laws on social protection, child protection and parent carers (MH-3043).

  python3 scripts/corpus/brcko_social_protection.py [--offline] [--only social|child|carers] [--compare]

  social   official consolidated text 20/20 with 27/25 applied by amend.py
  child    official consolidated text 7/26, applied from 1 May 2026
  carers   37/25 as adopted, with its annexed form

All are PDFs of the Assembly's register of laws (skupstinabd.ba), split by procurement.build_act. The Bosnian file of 20/20 prints
'ČLAN 19' over thirteen articles that are not čl. 19; they are numbered by their place (NINETEEN) and as in the Serbian edition.

--offline re-splits the originals already in raw/. --compare checks what stands on them: the numbers of the articles of 20/20
against the Serbian edition, and that every text the acts 29/20 to 43/25 gave the child protection law is in 7/26 or was replaced later.
"""
import argparse
import json
import re
import sys
import time
import urllib.error
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tax import brcko_page, brcko_url  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
SOCIAL = "Zakon o socijalnoj zas--titi"
CHILD = "Zakon o djec--ijoj zas--titi"
CARERS = "Zakon o roditeljima njegovateljima u Brc--ko distriktu Bosne i Hercegovine"
SERBIAN = brcko_url(SOCIAL, "08S20-20 Zakon o socijalnoj zas--titi Brc--ko Distrikta - prec--is--c-eni tekst.pdf").replace(
    "/3-zakon/ba/", "/3-zakon/sr/")
NINETEEN = [26, 37, 43, 48, 56, 61, 71, 78, 81, 85, 92, 96]   # printed 'ČLAN 19', in their order after the real čl. 19
ITEM = re.compile(r"^(?:\d{1,2}[.)]\s|[a-zčćžšđ]\)\s?|[-–]\s?)")
CHILD_ACTS = [
    ("29/20", "12B29-20 Zakon o dopuni Zakona o djec--ijoj zas--titi.pdf"),
    ("41/20", "13B41-20 Zakon o izmjeni Zakona o djec--ijoj zas--titi.pdf"),
    ("13/21", "14B13-21 Zakon o izmjeni i dopunama Zakona o djec--ijoj zas--titi.pdf"),
    ("17/23", "15B17-23  Zakon o izmjenama i dopunama Zakona o djec--ijoj zas--titi Brc--ko distrikta BiH.pdf"),
    ("8/25", "16B08-25  Zakon o izmjeni Zakona o djec--ijoj zas--titi.pdf"),
    ("43/25", "17B43-25 Zakon o izmjenama i dopunama Zakona o djec--ijoj zas--titi Brc--ko distrikta BiH.pdf"),
]


def retried(fetch):
    """labour_bylaws.fetch, repeated a few times while the register answers 503."""
    def get(url: str) -> bytes:
        for wait in (3, 6, 12, 0):
            try:
                return fetch(url)
            except (urllib.error.URLError, OSError) as error:
                last = error
                time.sleep(wait)
        raise SystemExit(f"cannot read {url}: {last}")
    return get


def once(lines: list[str], old: str, new: str) -> None:
    hits = [i for i, x in enumerate(lines) if old in x]
    if len(hits) != 1:
        raise SystemExit(f"{old!r} is on {len(hits)} lines")
    lines[hits[0]:hits[0] + 1] = lines[hits[0]].replace(old, new).split("\n")


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The PDF's lines: repairs of the page (act["repairs"]), then the lines it breaks inside a sentence joined."""
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    if act["slug"].startswith("zakon-o-socijalnoj"):
        hits = [i for i, x in enumerate(lines) if x == "ČLAN 19"]
        if len(hits) != len(NINETEEN) + 1:
            raise SystemExit(f"'ČLAN 19' is printed {len(hits)} times")
        for i, number in zip(hits[1:], NINETEEN):
            lines[i] = f"ČLAN {number}"
    for old, new in act.get("repairs", []):
        once(lines, old, new)
    for start in act["continued"]:   # starts of lines the PDF breaks off from the sentence above them
        hits = [i for i, x in enumerate(lines) if x.startswith(start)]
        if len(hits) != 1:
            raise SystemExit(f"{start!r} starts {len(hits)} lines")
        lines[hits[0] - 1:hits[0] + 1] = [lines[hits[0] - 1] + " " + lines[hits[0]]]
    lines, joined = labour_bylaws.join_continuations(lines)
    return lines, ["Lines the PDF breaks inside a sentence joined: " + "; ".join(
        [repr(x) for x in act["continued"]] + joined) + "."]


def chapter_four(act: dict, articles: list[dict]) -> list[str]:
    """20/20: the numbered titles in capitals inside chapter IV (čl. 29-65), which the splitter reads as divisions of their own."""
    four = "IV. USLOVI ZA STICANJE PRAVA NA POJEDINA PRAVA SOCIJALNE ZAŠTITE"
    for a in articles:
        number = int(re.match(r"čl\. (\d+)", a["article"]).group(1))
        if 29 <= number <= 65:
            title = a.pop("part").removeprefix(four).strip()
            if not re.match(r"[1-5]\. ", title):
                raise SystemExit(f"{a['article']}: {title!r} is no title of chapter IV")
            section = " / ".join([title] + ([a.pop("section")] if a.get("section") else []))
            rest = {k: a.pop(k) for k in list(a) if k != "article"}
            a.update({"part": four, "section": section} | rest)
    return []


def penal(act: dict, articles: list[dict]) -> list[str]:
    """7/26: 'V/a. KAZNENE ODREDBE', which the splitter leaves under čl. 36, is the division of čl. 36a; '( brisano )' as elsewhere."""
    by = {a["article"]: a for a in articles}
    if by["čl. 36"]["paragraphs"].pop() != "V/a. KAZNENE ODREDBE":
        raise SystemExit("čl. 36 no longer ends with the title of čl. 36a")
    by["čl. 36a"]["part"] = "V/a. KAZNENE ODREDBE"
    for n in (20, 21, 22):
        if by[f"čl. {n}"]["paragraphs"] != ["( brisano )"]:
            raise SystemExit(f"čl. {n} is not '( brisano )'")
        by[f"čl. {n}"]["paragraphs"] = ["(brisano)"]
    return []


def annex(act: dict, articles: list[dict]) -> list[str]:
    """The form annexed to the law on parent carers, one paragraph per printed line."""
    lines = labour_bylaws.text_lines(act, (procurement.folder(act) / "raw" / "source.pdf").read_bytes())
    lines = lines[lines.index("ANEKS") + 1:]
    lines, _ = labour_bylaws.join_continuations(lines)
    lines = [re.sub(r"_{3,}", "___", x) for x in lines]
    articles.append({"article": "Aneks", "heading": "Zahtjev za priznavanje statusa roditelja njegovatelja ili njegovatelja",
                     "paragraphs": lines})
    return ["The form printed after the signature under 'ANEKS' (čl. 10 st. 1 tač. a) is the entry 'Aneks', one paragraph per "
            "printed line; its heading is the form's own subject line, and '___' stands for a blank to fill in."]


NO_LISTS = "The District's gazette has no free act lists, and its pages were not read, so the day of publication was not found."
ACTS = {
    "social": {
        "jurisdiction": "brcko", "slug": "zakon-o-socijalnoj-zastiti-brcko-distrikta",
        "title": "Zakon o socijalnoj zaštiti Brčko distrikta",
        "gazette": "Službeni glasnik Brčko distrikta BiH 20/20 (prečišćeni tekst: 1/03, 4/04, 19/07, 2/08, 21/18, 32/19), 27/25",
        "url": brcko_url(SOCIAL, "07B20-20 Zakon o socijalnoj zas--titi Brc--ko Distrikta - prec--is--c-eni tekst.pdf"),
        "read": read, "fix": chapter_four, "start": "I. OSNOVNE ODREDBE", "end_line": ".",
        "layout": {"line_paragraphs": True, "list_item": ITEM},
        "by_position": True,
        "repairs": [
            ("ĆLAN 108b", "ČLAN 108b"),
            ("savjetodavnoterapijske", "savjetodavno-terapijske"),   # hyphens of compounds at a line end, which pdf_text.py drops
            ("roditelj sku", "roditeljsku"), ("stanj a", "stanja"),
            ("-koji se nalazi na izdržavanju", "- koji se nalazi na izdržavanju"),
            ("zatvorske kazne duže od 30 dana, -smještenom u ustanovu", "zatvorske kazne duže od 30 dana,\n- smještenom u ustanovu"),
            ("socijalne zaštite duže od 30 dana, -smještenom", "socijalne zaštite duže od 30 dana,\n- smještenom"),
            ("ustanova ako: - korisniku", "ustanova ako:\n- korisniku"),
            ("donijeti pravilnike o: a)općim", "donijeti pravilnike o:\na) općim"),
        ],
        "continued": ["26. godine života.", "Pododjeljenje za socijalnu zaštitu) dužno", "(24) mjeseca", "2004. godine, 17. 7.",
                      "POTREBAMA I ODRASLIH", "DRUGU PORODICU", "USTANOVA SOCIJALNE ZAŠTITE", "KAO PROFESIONALNE"],
        "amendments": [{"act": "27/25", "file": "27-25.pdf", "url": brcko_url(
            SOCIAL, "08B27-25 Zakon o izmjenama i dopuni Zakona o socijalnoj zas--titi.pdf")}],
        "also": [SERBIAN, brcko_page(SOCIAL)],
        "notes": [
            "Text: official consolidated text ('prečišćeni tekst') established by the Legislative Commission of the Assembly of Brčko "
            "District on 25. 2. 2020 (broj 01-02-209-5/20), from the law 1/03 and its amendments 4/04, 19/07, 2/08, 21/18 and 32/19, "
            "published as Službeni glasnik Brčko distrikta BiH 20/20, with the Zakon o izmjenama i dopuni 27/25 (broj 01-02-1522/25 of "
            "23. 7. 2025; in force on the eighth day after publication) applied by hand. No consolidated text with 27/25 was found. "
            "The Commission's enacting statement above the title is left out; it calls the law 'Zakon o socijalnoj zaštiti Brčko "
            "distrikta Bosne i Hercegovine', the law's own title ends with 'Brčko distrikta'.",
            "The Assembly's register lists the consolidated text and 27/25, nothing later (checked 2026-12-29). " + NO_LISTS + " čl. 114 "
            "gives the entry into force of the law (29. 1. 2003) and of its amendments up to 14. 12. 2019.",
            "ARTICLE NUMBERS: the Bosnian file prints 'ČLAN 19' over thirteen articles. The first is čl. 19; the others are numbered here "
            "by their place: čl. 26, 37, 43, 48, 56, 61, 71, 78, 81, 85, 92 and 96. The Serbian edition of 20/20 in the same register "
            "prints exactly these numbers (brcko_social_protection.py --compare; its own slip is 'ЧЛАН 2' for čl. 5), and 27/25 cites čl. 78 and 81.",
            "How 27/25 was read: čl. 1 replaces 'Skupština' in čl. 68 and 72 by 'Distrikt odlukom Vlade,', a comma included; in čl. 72, "
            "where a comma follows already, one is kept. čl. 2 deletes čl. 77 without renumbering ('(brisano)'). čl. 6 names 'Skupština "
            "Brčko distrikta BiH' where čl. 105 prints 'Brčko Distrikta'. čl. 7 and 8 set time limits 'od dana stupanja na snagu ovog "
            "zakona' in čl. 111 st. 2 and čl. 111a, which can only be 27/25's own; čl. 111 st. 1 and 3 keep those of the earlier acts.",
            "The act numbers no paragraph and cites them by position (paragraphs_by_position). List items printed on one line in čl. 40, "
            "106 and 111 are put on lines of their own, with a space after their label; the end of čl. 40 st. 1 ('ne pripada stalna "
            "osnovna novčana pomoć') belongs to all three items. Broken words joined: 'roditelj sku', 'stanj a'. 'ĆLAN 108b' is read as ČLAN.",
            "As published: slips of a scanned text ('elana' for člana, čl. 49 and 102; 'Breko', čl. 102; 'strnu' for stiču, čl. 103; "
            "'vise', 'sto', 'definise'); inside chapter IV the titles run 1, 2, 1, 2, 4a, 4b, 5; čl. 18 cites 'člana 31 tačke 2 i 3', whose "
            "items are lettered, and čl. 34 st. 4 cites 'člana 33 tački c) i d)', whose items are dashes.",
        ],
    },
    "child": {
        "jurisdiction": "brcko", "slug": "zakon-o-djecijoj-zastiti-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o dječijoj zaštiti Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 7/26 (prečišćeni tekst: 1/03, 4/04, 21/05, 19/07, 2/08, 3/15, 21/18, 4/19, "
                   "29/20, 41/20, 13/21, 17/23, 8/25, 43/25)",
        "url": brcko_url(CHILD, "18B7-26 Zakon o djec--ijoj zas--titi - prec--is--c-eni tekst.pdf"),
        "read": read, "fix": penal, "start": "I. OPŠTE ODREDBE", "consolidated": True,
        "layout": {"line_paragraphs": True, "list_item": ITEM},
        "repairs": [("socijalnoobrazovne", "socijalno-obrazovne")],
        "continued": ["2026.godine priznaje", "(6) mjeseci od dana", "2008. godine, 6. 3.", "11. 2020. godine"],
        "amendments": [],
        "also": [brcko_page(CHILD)] + [brcko_url(CHILD, name) for _, name in CHILD_ACTS],
        "consolidation": {
            "status": "official", "by": "Legislative Commission of the Assembly of Brčko District",
            "by_bs": "Zakonodavna komisija Skupštine Brčko distrikta BiH",
            "evidence": "official consolidated text ('prečišćeni tekst') established by the Legislative Commission of the Assembly "
                        "of Brčko District on 10. 2. 2026"},
        "notes": [
            "Text: official consolidated text ('prečišćeni tekst') established by the Legislative Commission of the Assembly of Brčko "
            "District on 10. 2. 2026 (broj 01.3-02-244/26), from the law 1/03 and its amendments 4/04, 21/05, 19/07, 2/08, 3/15, 21/18, 4/19, "
            "29/20, 41/20, 13/21, 17/23, 8/25 and 43/25; published as Službeni glasnik Brčko distrikta BiH 7/26. The Commission's "
            "enacting statement above the title is left out.",
            "The Assembly's register lists the earlier consolidated text 18/20, the six later amending acts and 7/26, nothing after it "
            "(checked 2026-12-29). " + NO_LISTS,
            "VERSIONS: 43/25 entered into force on 7. 1. 2026 and is applied from 1 May 2026 (its čl. 16, and čl. 42 of this text). It "
            "rewrote čl. 2, 13, 14, 17, 18, 19 and 40, changed čl. 12, 15, 16, 32, 34 and 39, added čl. 38a and 38b and deleted čl. 20 to 22. "
            "Until 30 April 2026 the text of 18/20 with 29/20, 41/20, 13/21, 17/23 and 8/25 governed (two years' residence for the newborn grant, a "
            "child allowance with an income limit); it is in the register and is not ingested. 'Ovog zakona' in the "
            "final provisions means the law of 2003 in some places and 43/25 in others (čl. 38a, 39 st. 2).",
            "Checked against the amending acts 29/20 to 43/25 (brcko_social_protection.py --compare): every text 43/25 and 8/25 put in is "
            "here word for word; of the older ones only what a later act replaced is missing, and two wordings of 13/21 in čl. 15 that "
            "the Commission changed ('Dječji dodatak' to 'Dječiji dodatak', 'prvi puta' to 'prvi put').",
            "'( brisano )' in čl. 20 to 22 is written '(brisano)'. 'V/a. KAZNENE ODREDBE' stands over čl. 36a. Some articles number only their "
            "added paragraphs (čl. 32, 34, 39: the first is printed without '(1)'), others number none.",
            "As published: 'od rođenja', '(7)godina' and '2026.godine' without a space (čl. 14, 17); 'opših' (čl. 40); čl. 41 excepts "
            "'propisa i opštih akata iz člana 36', though the acts kept in force are those of čl. 40.",
        ],
    },
    "carers": {
        "jurisdiction": "brcko", "slug": "zakon-o-roditeljima-njegovateljima-u-brcko-distriktu-bosne-i-hercegovine",
        "title": "Zakon o roditeljima njegovateljima u Brčko distriktu Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 37/25",
        "url": brcko_url(CARERS, "01B37-25 Zakon o roditeljima njegovateljima u Brc--ko distriktu Bosne i Hercegovine.pdf"),
        "read": read, "fix": annex, "start": "DIO PRVI", "end": "Broj: 01-02-1923/25",
        "layout": {"line_paragraphs": True, "list_item": ITEM},
        "continued": ["Zakon) propisuju se", "Odjeljenje) o svim promjenama", "(ANEKS);"],
        "amendments": [], "also": [brcko_page(CARERS)],
        "notes": [
            "Law of the Assembly of Brčko District BiH, broj 01-02-1923/25 of 15. 10. 2025, Službeni glasnik Brčko distrikta BiH 37/25, in "
            "force on the eighth day after publication (čl. 22). Text: the Bosnian PDF of the Assembly's register, the only act in "
            "the law's folder: no amending law (checked 2026-12-29). " + NO_LISTS,
            "As published: a closing quotation mark after čl. 7 st. 2; 'ovog član' (čl. 5 st. 3); 'lica sa najmanje 90% … invaliditeta ili "
            "tjelesnim oštećenjem' (čl. 2 st. 1); čl. 18 st. 1 cites 'člana 13 stava 1', an article of one unnumbered paragraph.",
        ],
    },
}


def flat(text: str) -> str:
    return re.sub(r"[\W_]+", "", text).lower()


def kept(act: dict, name: str, url: str) -> bytes:
    """A file of the comparison: from raw/ where an earlier run left it, else downloaded there."""
    path = procurement.folder(act) / "raw" / name
    if not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(labour_bylaws.fetch(url))
    return path.read_bytes()


def compare() -> None:
    raw = procurement.folder(ACTS["social"]) / "raw"
    kept(ACTS["social"], "20-20-sr.pdf", SERBIAN)
    numbers = {}
    for name, word in (("source.pdf", "[ČĆ]LAN"), ("20-20-sr.pdf", "ЧЛАН")):
        lines = labour_bylaws.text_lines({}, (raw / name).read_bytes())
        numbers[name] = [m.group(1) for m in (re.match(word + r" (\d+)", x) for x in lines) if m]
    ours, theirs = numbers.values()
    print(f"20/20: {len(ours)} and {len(theirs)} article headings; different:",
          [(i, a, b) for i, (a, b) in enumerate(zip(ours, theirs)) if a != b])
    folder = procurement.folder(ACTS["child"])
    text = flat((folder / "articles.jsonl").read_text(encoding="utf8").replace("\\n", " "))
    for act, name in CHILD_ACTS:
        lines, _ = labour_bylaws.join_continuations(labour_bylaws.text_lines(
            {}, kept(ACTS["child"], act.replace("/", "-") + ".pdf", brcko_url(CHILD, name))))
        start = next(i for i, x in enumerate(lines) if x == "Član 1")
        for x in lines[start:]:
            if x.startswith("Broj:"):
                break
            bare = flat(re.sub(r"^\W*\(\d\)", "", x))
            if len(bare) > 25 and bare not in text:
                print(f"{act}: not in 7/26: {x[:150]}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=ACTS)
    parser.add_argument("--compare", action="store_true", help="the checks described above")
    args = parser.parse_args()
    labour_bylaws.fetch = retried(labour_bylaws.fetch)
    if args.compare:
        compare()
        return 0
    for key, act in ACTS.items():
        if args.only in (None, key):
            procurement.build_act(act, args.offline)
            if act.get("by_position"):
                path = procurement.folder(act) / "meta.json"
                meta = json.loads(path.read_text(encoding="utf8"))
                meta["paragraphs_by_position"] = True
                path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
