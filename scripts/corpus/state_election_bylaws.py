#!/usr/bin/env python3
"""Ingests the Central Election Commission's by-laws on voting, counting and complaints of 2026 (Tier 2; MH-2864).

  python3 scripts/corpus/state_election_bylaws.py [--only KEY] [--offline] [--compare]

  conduct     Pravilnik o provođenju Općih izbora 2026. godine, clean text 60/26 with the correction 66/26 applied.
  complaints  Uputstvo o procedurama za rješavanje po prigovorima i žalbama, 32/26.
  ballot      Odluka o izgledu, sadržaju … glasačkog listića, 56/26.
  counting    Pravilnik o organizaciji rada i utvrđivanju rezultata glasanja u Glavnom centru za brojanje, 74/26.

The texts are the free act pages of sluzbenilist.ba. --compare looks up every line in the free PDF of the whole issue
(whitespace, dashes and quotation marks removed), prints the lines it does not find and stops; it also lists the articles
in which the clean text 60/26 differs from 32/26 and the ones 60/26's amending act names. The build is procurement.py's
(build_act). Python 3 standard library only (and the vendored pypdf for --compare).
"""
import argparse
import contextlib
import io
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import pdf_text  # noqa: E402
import procurement  # noqa: E402
from fetch_act import html_lines  # noqa: E402

AKT = "https://www.sluzbenilist.ba/page/akt/"
ISSUE = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={}&NivoIzdavanja_FK=1&GodinaIzdanja=2026"
ORIGINAL, AMENDING, CORRECTION = AKT + "RkLnSCH8wPk=", AKT + "6egztz5k76kjn45hfmyK0xKM=", AKT + "Gi4Mxtxy0ZQ="
CYRILLIC = str.maketrans("аеојсрхАЕОЈСРХКМТВН", "aeojcpxAEOJCPXKMTBH")
WORD = re.compile(r"\w+")
SIGNED = re.compile(r"Broj 05-1-")
PUBLISHED = {"32/26": "2026-05-07", "56/26": "2026-08-07", "60/26": "2026-08-19", "74/26": "2026-10-06"}
LISTS = ("Act lists of Službeni glasnik BiH 2026 to 89/26 (gazette_toc.py --match IZBOR --match GLASA --match PRIGOVOR, 2026-12-29): "
         "{}. The pages of 1/26 and 5/26, both earlier than this act, list no act.")
PAGE = ("Source: the act page of sluzbenilist.ba (free HTML), Bosnian text, compared line by line with the free PDF of the issue "
        "(state_election_bylaws.py --compare). ")
LETTERS = "Cyrillic letters that stand in Latin words are written in Latin."
COMMISSION = "Centralna izborna komisija Bosne i Hercegovine"


def latin_word(match: "re.Match") -> str:
    """A word whose Cyrillic letters all look like Latin ones is Latin ('јe', 'kandidаta'); 'Помоћне' stays Cyrillic."""
    word = match[0].translate(CYRILLIC)
    return match[0] if re.search(r"[\u0400-\u04ff]", word) else word


def reader(raw: bytes) -> list[str]:
    lines = [WORD.sub(latin_word, line.replace("\u037e", ";")) for line in html_lines(raw)]   # U+037E: the Greek question mark
    return [re.sub(r"^[\uf02d\u02d7]\s*", "- ", line) for line in lines]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The act's lines from its first division (or article) to the signature, with the page's own faults put right."""
    lines = reader(labour_bylaws.source(act, offline))
    lines = lines[lines.index(act["first"]):]
    lines = lines[:next(i for i, line in enumerate(lines) if SIGNED.match(line))]
    text = "\n".join(lines)
    for old, new in act.get("faults", []):
        if text.count(old) != 1:
            raise SystemExit(f"{act['slug']}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    act["start"] = "(tekst akta)"   # a mark of our own, cut again by procurement.prepare
    return [act["start"], *text.split("\n")], []


def untitled(act: dict, articles: list[dict]) -> list[str]:
    """čl. 26 of the counting rules prints its title without the outer parentheses."""
    article = next(a for a in articles if a["article"] == "čl. 26")
    title = "Brojanje glasova (sistem većinskog glasa)"
    if article.get("heading") or article["paragraphs"][0] != title:
        raise SystemExit(f"čl. 26: {article}")
    paragraphs = article.pop("paragraphs")[1:]
    article.update(heading=title, paragraphs=paragraphs)
    return []


def zarbo_pages(act: dict, articles: list[dict]) -> list[str]:
    """čl. 74 st. 2 numbers its fourteen items (1) to (14) like paragraphs; they are items of st. 2."""
    article = next(a for a in articles if a["article"] == "čl. 74")
    first, lead, *rest = article["paragraphs"]
    items, after = rest[:14], rest[14:]
    if not lead.endswith("i to:") or any(not item.startswith(f"({n}) Z") for n, item in enumerate(items, 1)) or len(after) != 1:
        raise SystemExit(f"čl. 74: {article}")
    article["paragraphs"] = [first, "\n".join([lead, *items]), *after]
    return []


ACTS = {
    "conduct": {
        "slug": "pravilnik-o-provodjenju-opcih-izbora-2026-godine-u-bosni-i-hercegovini",
        "title": "Pravilnik o provođenju Općih izbora 2026. godine u Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 32/26, 60/26, 66/26",
        "url": AKT + "3Mi8PG6rGZs=",
        "issue": "60",
        "first": "DIO PRVI – UVODNE NAPOMENE",
        "faults": [("\n(Supervizori izbornih rezultata)", "\nČlan 119.\n(Supervizori izbornih rezultata)"),
                   ("\na. Provjerom utjecaja", "\n(1) Provjerom utjecaja")],
        "fix": zarbo_pages,
        "numbering_gaps": ["čl. 96 follows čl. 93", *(f"čl. {n} follows čl. {n - 1}" for n in range(97, 147))],
        "layout": {"allow_irregular": True},   # numbering_gaps checks the sequence
        "consolidated": True,
        "consolidation": {
            "status": "official", "by": "Central Election Commission of BiH", "by_bs": COMMISSION,
            "label": "Prečišćeni tekst",
            "evidence": "The Central Election Commission, which made the rulebook, established this clean text at its 44th session"},
        "amendments": [{"act": "66/26", "file": "66-26.html", "url": CORRECTION}],
        "also": [ORIGINAL, AMENDING, ISSUE.format(60)],
        "published": "32/26",
        "notes": [
            "Rulebook of the Central Election Commission of BiH under čl. 2.9 st. 1 tač. 2 and 7 of the Izborni zakon BiH (corpus/state/"
            "izborni-zakon-bosne-i-hercegovine) on the general elections of 4 October 2026: voting and counting with biometric identification and "
            "scanners (dio drugi, čl. 3 to 64) and without them (dio treći, čl. 65 to 127), early, repeat and postponed elections (dio četvrti, "
            "čl. 128 to 139). By čl. 142 the Commission says in a separate act which part applies; the decision published in 74/26 (6. 10. 2026) "
            "found the technical conditions met for all regular polling places.",
            "The text is the 'Prečišćeni tekst' of 60/26 (19. 8. 2026). The Central Election Commission, which made the rulebook, established this "
            "clean text at its 44th session, on 23. 7. 2026. It covers the original 32/26 (7. 5. 2026) and the amendments 60/26. The two were read "
            "too: the clean text differs from 32/26 only in articles the amending act names, but for spacing, two spellings of 'BiH' (čl. 14, 72), a semicolon (čl. 53), "
            "the letters of the last two items of čl. 68 st. 1 (e and f, in 32/26 again a and b) and the closing articles.",
            "The clean text keeps no clause on entry into force: čl. 146 only orders publication. 32/26 čl. 145 has it: 'Ovaj Pravilnik stupa na "
            "snagu danom donošenja', which is 7. 5. 2026. By čl. 144 it replaces the rulebook 31/24, 43/24.",
            PAGE + "The page leaves out the line 'Član 119.' above '(Supervizori izbornih rezultata)', which the PDF of 60/26 and the page of 32/26 "
            "print; it is put back. Čl. 60 st. 1 is numbered 'a.' on the page and in the PDF of 60/26; '(1)' is taken from the amending act in the same issue, "
            "which words the article so. " + LETTERS + " Dashes and semicolons the page writes with look-alike characters are written '-' and ';'.",
            "Čl. 94 and 95 were deleted by 60/26 without renumbering; the clean text drops their numbers, so čl. 1 to 146 are 144 articles.",
            "66/26 replaces 'biračka mjesta koja' by 'izborne komisije koje' in čl. 120 st. 2, where the words stand four times (items on 50 to 250 polling "
            "places); all four are replaced, as the first item already says 'izborne komisije koje'.",
            "Čl. 74 st. 2 numbers its fourteen items (1) to (14); they are kept in st. 2. Its next paragraph is numbered (4); there is no st. 3.",
            "Kept as printed: čl. 5 and čl. 6 have no st. 3; čl. 140 lists 24 forms, which are not ingested; čl. 145 cites '31/26' for the "
            "original, published in 32/26, and leaves the number and date of the amending act incomplete; typing slips ('Centraln izborne', "
            "'povrda', 'interent-stranici', 'refernti').",
            "Ties: the rulebook does not say who is elected when two candidates have the same number of votes. Čl. 2 tač. 32 defines the majority system as one in "
            "which the candidate with most votes gets the mandate; čl. 60 to 64 and 125 to 127 (results, recounts, confirmation) do not mention equal "
            "votes or lots (BIH-0533, BIH-2298).",
            LISTS.format("the amendments and the clean text in 60/26, the correction in 66/26 (8. 9. 2026), no other act on this rulebook"),
        ],
    },
    "complaints": {
        "slug": "uputstvo-o-procedurama-za-rjesavanje-po-prigovorima-i-zalbama-podnesenim-centralnoj-izbornoj-komisiji-bih-i-izbornim-"
                "komisijama-osnovnih-izbornih-jedinica",
        "title": "Uputstvo o procedurama za rješavanje po prigovorima i žalbama podnesenim Centralnoj izbornoj komisiji BiH i izbornim komisijama "
                 "osnovnih izbornih jedinica",
        "gazette": "Službeni glasnik BiH 32/26",
        "url": AKT + "vS81FD90djA=",
        "issue": "32",
        "first": "POGLAVLJE I. UVODNE NAPOMENE",
        "amendments": [],
        "also": [ISSUE.format(32)],
        "published": "32/26",
        "notes": [
            "Instruction of the Central Election Commission of BiH under čl. 2.9 st. 1 tač. 2 and čl. 6.3 st. 3 of the Izborni zakon BiH (corpus/state/"
            "izborni-zakon-bosne-i-hercegovine), 6. 5. 2026 (Broj 05-1-02-2-715-1/26), Službeni glasnik BiH 32/26 (7. 5. 2026). In force on the day "
            "it was made (čl. 19). It is not limited to one election and replaces 27/22, 31/24 (čl. 18).",
            PAGE + LETTERS,
            "Kept as printed: čl. 12 st. 3 says 'ovog zakona' and means the election law.",
            "The two forms (PPIK, DP) that čl. 17 makes part of the instruction are not ingested.",
            LISTS.format("no act amends or repeals this instruction"),
        ],
    },
    "ballot": {
        "slug": "odluka-o-izgledu-sadrzaju-svojstvima-i-karakteristikama-glasackog-listica-za-sve-nivoe-neposrednih-izbora-u-bosni-i-hercegovini-"
                "na-opcim-izborima-2026-godine",
        "title": "Odluka o izgledu, sadržaju, svojstvima i karakteristikama glasačkog listića za sve nivoe neposrednih izbora u Bosni i Hercegovini na "
                 "Općim izborima 2026. godine",
        "gazette": "Službeni glasnik BiH 56/26",
        "url": AKT + "coDGs9dYxXw=",
        "issue": "56",
        "first": "Član 1.",
        "faults": [("Gramatura\n170\ngsm;\nNeprozirnost\n98–99\n%;\nGlatkoća\n(Sheffield)\n~160\nBendtsen;\nBoja\n/ osnova\nvisoko\nbijela (CIE ~143);\n"
                    "Debljina\n204\nµm (170 gsm);\nPovršina\nglatka,\nnepremazana.",
                    "Gramatura | 170 gsm;\nNeprozirnost | 98–99 %;\nGlatkoća (Sheffield) | ~160 Bendtsen;\nBoja / osnova | visoko bijela (CIE ~143);\n"
                    "Debljina | 204 µm (170 gsm);\nPovršina | glatka, nepremazana.")],
        "amendments": [],
        "also": [ISSUE.format(56), AKT + "CFNYG74b7h4="],
        "published": "56/26",
        "notes": [
            "Decision of the Central Election Commission of BiH under čl. 2.9 st. 1 tač. 7 and 8 and čl. 5.14 of the Izborni zakon BiH (corpus/state/"
            "izborni-zakon-bosne-i-hercegovine), 23. 7. 2026 (Broj 05-1-02-2-1213-2/26), Službeni glasnik BiH 56/26 (7. 8. 2026). In force on the day "
            "it was made (čl. 9). It replaces the Commission's decision 05-1-02-2-1213-1/26 of 7. 5. 2026 (čl. 8), which was not looked for.",
            PAGE + "The table in čl. 5 st. 2 is one line per row, its cells joined by ' | '.",
            "Kept as printed: čl. 3 st. 5 tač. a and c cite 'člana 2. stav (3) tačke a) do f)', though the colours stand in st. 2 and čl. 2 has no st. 3; "
            "čl. 4 letters its items a), f), g), h); the preamble cites the election law's amendment 18/13 as '87/13'.",
            "The samples of the ballots (čl. 7) are pictures and are not ingested. 70/26 (22. 9. 2026) corrects the language of the first page of two "
            "candidate lists (K05, K15) in part C of the ballot; it changes no article.",
            LISTS.format("the correction in 70/26, no other act on this decision"),
        ],
    },
    "counting": {
        "slug": "pravilnik-o-organizaciji-rada-i-utvrdjivanju-rezultata-glasanja-u-glavnom-centru-za-brojanje-za-opce-izbore-2026-godine",
        "title": "Pravilnik o organizaciji rada i utvrđivanju rezultata glasanja u Glavnom centru za brojanje za Opće izbore 2026. godine",
        "gazette": "Službeni glasnik BiH 74/26",
        "url": AKT + "1Vgztz5k76kjn45hEnB6L07g=",
        "issue": "74",
        "first": "POGLAVLJE I. UVODNE NAPOMENE",
        "numbering_gaps": ["čl. 39 follows čl. 37"],
        "layout": {"allow_irregular": True},   # numbering_gaps checks the sequence
        "fix": untitled,
        "amendments": [],
        "also": [ISSUE.format(74)],
        "published": "74/26",
        "notes": [
            "Rulebook of the Central Election Commission of BiH under čl. 2.9 st. 1 tač. 2 and čl. 5.22, 5.24 and 5.29 of the Izborni zakon BiH (corpus/state/"
            "izborni-zakon-bosne-i-hercegovine), 1. 10. 2026 (Broj 05-1-02-2-2384-1/26), Službeni glasnik BiH 74/26 (6. 10. 2026): the counting of ballots "
            "in the main counting centre and the determination of results.",
            "By čl. 39 it is in force on the day after publication, 7. 10. 2026, three days after the general elections of 4. 10. 2026 whose ballots it "
            "governs.",
            PAGE + LETTERS,
            "Kept as printed: there is no čl. 38 (the Croatian text of the issue goes from 37 to 39 too); čl. 26 prints its title without outer "
            "parentheses; čl. 26 st. 1 tač. b letters its sub-items a) and b); čl. 31 has two paragraphs (3).",
            "The forms and the organisation chart (čl. 4 st. 4, čl. 37) are not ingested.",
            "Ties: no article deals with equal numbers of votes (BIH-0533, BIH-2298).",
            LISTS.format("no act amends or repeals this rulebook"),
        ],
    },
}


def squeeze(text: str) -> str:
    return re.sub(r"[\s|\-–­\"“”„ʻʼ'\uf02d˗]", "", text).translate(CYRILLIC)


def by_article(lines: list[str]) -> dict[str, str]:
    out: dict[str, str] = {}
    name = ""
    for line in lines:
        if m := re.match(r"Član (\d+)\.$", line):
            name = m[1]
        elif SIGNED.match(line):
            break
        elif re.match(r"(DIO|POGLAVLJE|Odjeljak) ", line):
            name = ""
        elif name:
            out[name] = out.get(name, "") + squeeze(line)
    return out


def compare(keys: list[str]) -> None:
    for key in keys:
        act = ACTS[key]
        with contextlib.redirect_stderr(io.StringIO()):
            printed = squeeze(" ".join(pdf_text.pdf_lines(labour_bylaws.fetch(ISSUE.format(act["issue"])))))
        lines = read(act, False)[0][1:]
        missing = [line for line in lines if squeeze(line) not in printed]
        print(f"== {key}: {len(lines)} lines, {len(missing)} not found in the PDF of {act['issue']}/26", *missing, sep="\n")
    if "conduct" in keys:
        old, new = by_article(reader(labour_bylaws.fetch(ORIGINAL))), by_article(read(ACTS["conduct"], False)[0])
        amending = [line for line in reader(labour_bylaws.fetch(AMENDING)) if re.match(r"U članu \d|Član \d+\. (se )?mijenja|Članovi \d", line)]
        named = {n for line in amending for n in re.findall(r"\d+", re.split(r"stav|se |tač|iza|riječi", line)[0])}
        named.add("2")   # its čl. 1 opens 'U Pravilniku … u članu 2. brišu se'
        changed = {n for n in old.keys() | new.keys() if old.get(n) != new.get(n)}
        print("changed and not named by 60/26:", sorted(changed - named, key=int))
        print("named by 60/26 and not changed:", sorted(named - changed, key=int))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="look the lines up in the issues' PDFs, and stop")
    args = parser.parse_args()
    keys = [args.only] if args.only else list(ACTS)
    for act in ACTS.values():
        issue = act["published"]
        act.update(jurisdiction="state", rank="bylaw", read=read, reader=reader, published={
            "issue": issue, "date": PUBLISHED[issue],
            "source": f"act list of Službeni glasnik BiH {issue} on sluzbenilist.ba (gazette_toc.py, MH-2864)"})
    if args.compare:
        compare(keys)
        return 0
    for key in keys:
        procurement.build_act(ACTS[key], args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
