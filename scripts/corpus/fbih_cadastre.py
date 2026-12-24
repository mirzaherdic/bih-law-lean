#!/usr/bin/env python3
"""Ingests the law on the survey and cadastre of real property in force in the Federation of BiH (MH-1464, MH-1471).

  python3 scripts/corpus/fbih_cadastre.py [--offline]

Zakon o premjeru i katastru nekretnina, "Službeni list SRBiH" 22/84 (11 July 1984), taken over from the Socialist
Republic, with its amendments 12/87, 26/90 and 36/90 and the Federation's Zakon o dopunama 61/22 applied by amend.py
(scripts/corpus/amendments/fbih-<slug>.json).

Sources: the issues of "Službeni list SRBiH", scanned by the digital library of the Slovenian Institute of Contemporary
History (sistory.si), the reprint of the law as adopted (from which it was first transcribed) and the gazette page of
61/22 on the site of the Federal Administration for Geodetic and Property-Legal Affairs (fgu.com.ba). The scans were
read and transcribed by hand (scripts/corpus/transcribed/; the three amending laws in Cyrillic, as printed). This script
checks that the downloaded files are the ones that were read (SHA-256), splits the transcription into articles and
applies the edits, each inserted text checked word for word against the amending law it names (Cyrillic read in Latin).
What is not in the text: meta.json, notes.

--offline uses the files already in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))

import amend  # noqa: E402
import cyrillic  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import count_articles, split_articles  # noqa: E402
from jbig2 import pypdf  # noqa: E402

JURISDICTION = "fbih"
SLUG = "zakon-o-premjeru-i-katastru-nekretnina"
TITLE = "Zakon o premjeru i katastru nekretnina"
SITE = "https://www.fgu.com.ba/fgu-wp/wp-content/uploads/2026/11/"
SISTORY = "https://www.sistory.si/media/legacy/publikacije/55001-56000/"
EXPECTED = 215

FILES = {
    "22/84": {"file": "Zakon-o-premjeru-i-katastru-nekretnina-SRBiH.pdf",
              "sha256": "8cc1dec875b2c6c9469dbf77a1bb930aab69aea84bcc407f2eeae0ba1ec3fe82"},
    "gazette 22/84": {"site": SISTORY + "55302/", "file": "SL_SR_BIH_1984-07-11_022.pdf",
              "sha256": "49ef4115ae5e382cfd35c146c83c4a9a1ecb2a2657a916e12f3e0dadd1777ac1"},
    "12/87": {"site": SISTORY + "55439/", "file": "SL_SR_BIH_1987-05-20_012.pdf",
              "sha256": "58b43da4abbb9cf66076e44a4b01054766e53ffaba21c9225c7955f63de16706"},
    "26/90": {"site": SISTORY + "55593/", "file": "SV_SR_BIH_1990-09-25_026.pdf",
              "sha256": "80fa05bb88d019c4225851a25eec2997115e7d90442a0af7b82f59696685963b"},
    "36/90": {"site": SISTORY + "55603/", "file": "SV_SR_BIH_1990-11-22_036.pdf",
              "sha256": "986639c17d15a75b94ce1593d1f8b66dbe272e4a27c40456f26bd428a443d20c"},
    "61/22": {"file": "Zakon-o-dopunama-zakona-o-premjeru-i-katastru-nekretnina.pdf",
              "sha256": "1c9058887983085a2867dd3ed9115aab88f4ae379a48a30242911e5d7c0a3124"},
}

# The lettered titles of chapter IV, section 2 ("a. Uknjižba", "b. Predbilježba", "c. Zabilježba"), printed between the
# articles, and the articles each covers; the third has two titles of its own below it.
LETTERED = {"a. Uknjižba": (117, 119), "b. Predbilježba": (120, 129), "c. Zabilježba": (130, 136)}
LOOKALIKES = str.maketrans("аојес", "aojes")   # Cyrillic letters typed inside Latin words of 61/22 ("Sаdržај")

NOTES = [
    "Which law applies. The land registers law (Zakon o zemljišnim knjigama Federacije BiH, čl. 93) leaves this "
    "law in force except its provisions on recording and registering ownership and other rights in real property, "
    "'do predaje katastra nekretnina sudovima, a najkasnije do isteka roka iz člana 84. stav (1)' (two years). "
    "Whether that time limit ends the whole law or only the exception is a question of reading that is left open "
    "here; the Federation's Parliament amended it in 2022 (61/22), citing it as \"Službeni list SRBiH\" 22/84, "
    "12/87, 26/90 and 36/90 and \"Službeni list RBiH\" 4/93 and 13/94, and the Federal Administration for Geodetic "
    "and Property-Legal Affairs lists it among the laws in force. This file does not mark which provisions čl. 93 "
    "displaced (chapter IV and parts of others govern the registration of rights): read it beside that article.",
    "Where it applies: only where a real property cadastre has been established (čl. 198 st. 2, čl. 199, čl. 211)."
    " Elsewhere the Zakon o premjeru i katastru zemljišta (\"Službeni list SRBiH\" 14/78, 12/87, 26/90, \"Službeni "
    "list RBiH\" 4/93, 13/94, Službene novine FBiH 61/22) governs the land cadastre (corpus/fbih/zakon-o-premjeru-i-katastru-zemljista, MH-1470).",
    "NOT a complete text of the law in force. The decree with the force of law 4/93 and the law 13/94 (\"Službeni "
    "list RBiH\") were searched for in MH-1471 (places: corpus/sources/fbih--property-and-planning.md), not found,"
    " and are not applied: at least the fines of čl. 194–197 differ in an advocate's compilation that lists 4/93 "
    "(e.g. 14.000 to 25.000 dinars in čl. 194), so do not cite those amounts from here. Compared word by word in "
    "MH-1464, that compilation differed from the text in nothing else of substance.",
    "Base text: the gazette itself, \"Službeni list SRBiH\" 22/84 of 11 July 1984, act 175, pp. 649–667 (scan of "
    "the digital library sistory.si). First transcribed from the reprint on fgu.com.ba (MH-1464), then compared "
    "with the OCR layer of the gazette scan, and with its page images where the OCR did not settle a difference "
    "(MH-1471). The reprint has typing errors, some of substance: in čl. 163 st. 2 it prints 'bude podnesen' "
    "where the gazette has 'nije podnijet'; about 47 places were corrected. Differences in punctuation, and "
    "differences in which the OCR gave no word, were not each checked.",
    "Amendments: each edit names its law and article. 12/87 of 20 May 1987, act 122, p. 368 (fines, čl. 194–197);"
    " 26/90 of 25 September 1990, act 705, p. 764 (the same fines again); 36/90 of 22 November 1990, act 825, pp."
    " 992–994 (all the rest). The three laws are printed in Cyrillic; their transcriptions were compared with the"
    " scans' OCR layer and the page images (p. 992 with the OCR layer only). They replace the text of the law "
    "printed in a commentary of 1991, which stood in for them before MH-1471.",
    "26/90 čl. 1 changes the fine of čl. 194 st. 2 from '20.000' to '1.000' dinars, but 12/87 had already made "
    "that figure 50.000. Applied to the upper limit, the only figure it can mean; the commentary of 1991 prints "
    "the same result (500 to 1.000).",
    "36/90 čl. 31 changes the name of the Republic's Administration to 'Republička uprava za geodetske i "
    "imovinsko-pravne poslove' only in the provisions it lists. čl. 62 st. 3 and čl. 65 st. 1 are not in the list"
    " and keep the old name. 36/90 čl. 14 deletes items 3–6, 8 and 9 of čl. 87 without renumbering, so item 7 "
    "keeps its number.",
    "Where the commentary of 1991 differed from 22/84 without a visible amendment, the gazettes settle it: no law"
    " of 1987 or 1990 changes 'Republičkog sekretarijata za narodnu odbranu' (čl. 29 st. 2), 'br. 38/78, 13/82 i "
    "40/82' (čl. 207 st. 1) or 'broj 14/78' (čl. 211 al. 1), so the words of 22/84 stay; čl. 118 st. 1 cites 'br."
    " 38/78 i 4/89' (36/90 čl. 17), without the '29/90' the book adds.",
    "Printed as in the gazette (not corrected). 22/84: 'trigometrijske' (čl. 40), 'izmještenja' (čl. 43), "
    "'Katarskoknjižni' (čl. 88), 'korištenja' beside 'korišćenja' (čl. 97 item 4), 'kastarskog' (čl. 175), "
    "'kastarskom' (čl. 179). 36/90: 'upostavljanje' (čl. 32), 'kastastra' (čl. 198), no comma after 'preduzeća' "
    "and 'preduzeće' in čl. 191.",
    "The act numbers no paragraph and cites them by position (paragraphs_by_position); 61/22 numbers the "
    "paragraphs it adds ('(3)', '(4)' in čl. 47, '(2)' in čl. 172), kept. In čl. 77 the sentence 'Smatra se da ne "
    "odgovara stvarnom stanju …' is printed as a paragraph inside item 1 and is joined to it. Quotation marks and "
    "dashes as printed; list dashes are written '-'. In 61/22 čl. 1 a few letters of 'Sadržaj', 'održavanje' and "
    "'distribucija' are typed in Cyrillic; written here in Latin.",
    "Names in the text are those of 1984–1990: 'Republička uprava za geodetske i imovinsko-pravne poslove', "
    "'opštinska uprava za geodetske poslove i katastar nekretnina', 'Vlada SR BiH'. The addition of 2022 names the"
    " 'Federalna uprava za geodetske i imovinsko-pravne poslove' (čl. 47 st. 4). No act was read here that says "
    "which body took over which task.",
]

AMENDMENT_CHECK = (
    "Amendment check (2026-12-24, MH-1464): the act lists of Službene novine FBiH 1994–2026 (gazette_toc.py "
    "--gazette fbih --from 1994 --to 2026 --match KATAST --match PREMJER --match GEODETSK) list the two amending "
    "laws of 61/22 (this law and the law on the survey and cadastre of land) and no law replacing them. A new "
    "Zakon o izmjeri i katastru nekretnina is only a draft (Government of FBiH, 14 January 2026; the "
    "Administration's site).")


def url(key: str, files: dict = FILES) -> str:
    return files[key].get("site", SITE) + files[key]["file"]


def lines_of(name: str, slug: str = SLUG) -> list[str]:
    """A transcription's lines without comments and page markers, paragraphs broken at a page end joined."""
    lines: list[str] = []
    path = HERE / "transcribed" / f"{JURISDICTION}-{slug}-{name}.txt"
    for line in path.read_text(encoding="utf8").splitlines():
        if line.startswith("#") or line.startswith("=== str. ") or line == "[...]" or not line.strip():
            continue
        if line.startswith("+CONT+ "):
            lines[-1] += " " + line.removeprefix("+CONT+ ")
        else:
            lines.append(line)
    return lines


def act_articles() -> list[dict]:
    """The articles of 22/84 as adopted."""
    lines = [re.sub(r"^— ", "- ", line) for line in lines_of("22-84") if line not in LETTERED]
    articles = split_articles(lines, line_paragraphs=True)
    for article in articles:
        number = int(article["article"].removeprefix("čl. "))
        for title, (first, last) in LETTERED.items():
            if first <= number <= last:
                head, _, below = article["section"].partition(" / ")
                article["section"] = " / ".join(x for x in (head, title, below) if x)
    item = next(a for a in articles if a["article"] == "čl. 77")["paragraphs"]
    if not item[1].startswith("Smatra se da ne odgovara"):
        raise SystemExit("čl. 77: the second paragraph of item 1 is not where it was")
    item[0:2] = ["\n".join(item[0:2])]
    return articles


def texts(slug: str = SLUG, acts: tuple = ("12/87", "26/90", "36/90")) -> dict[str, str]:
    """The amending laws of 1987 and 1990 in Latin letters, one line each (a quoted text ends at its closing mark)."""
    return {act: cyrillic.read(" ".join(" ".join(lines_of(act.replace("/", "-"), slug)).split()))
            for act in acts}


def consolidated(gazette: str) -> tuple[list[dict], list[str]]:
    articles = act_articles()
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    usk.check_inserted(edits, {**texts(), "61/22": gazette})
    return articles, amend.apply(articles, edits)


def gazette_text(path: Path) -> str:
    """The text of the gazette page of 61/22: lines joined, look-alike Cyrillic letters inside Latin words in Latin."""
    text = " ".join(" ".join(page.extract_text() for page in pypdf.PdfReader(str(path)).pages).split())
    return re.sub(r"\w+", lambda m: m[0].translate(LOOKALIKES) if re.search("[a-zA-Z]", m[0]) else m[0], text)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the act's raw/ folder")
    args = parser.parse_args()
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    for key, source in FILES.items():
        raw = usk.fetch(url(key), folder / "raw" / source["file"], args.offline)
        if hashlib.sha256(raw).hexdigest() != source["sha256"]:
            raise SystemExit(f"{key}: not the file that was transcribed; compare the transcription with it again")
    articles, log = consolidated(gazette_text(folder / "raw" / FILES["61/22"]["file"]))
    if count_articles(articles) != EXPECTED:
        raise SystemExit(f"{count_articles(articles)} articles, expected {EXPECTED}")
    meta = {
        "title": TITLE,
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": "Službeni list SRBiH 22/84, 12/87, 26/90, 36/90; Službeni list RBiH 4/93, 13/94 (not applied); "
                   "Službene novine Federacije BiH 61/22",
        "source_urls": [url(key) for key in FILES] + [
            "https://www.fgu.com.ba/zakoni-i-pravilnici/",
            "https://fbihvlada.gov.ba/bs/37-zakon-o-dopunama-zakona-o-premjeru-i-katastru-nekretnina"],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "paragraphs_by_position": True,
        "published": {"issue": "22/84", "date": "1984-07-11",
                      "source": "the running header ('Strana 650 — Broj 22 SLUŽBENI LIST SRBiH Srijeda, 11. jula 1984.')"},
        "notes": NOTES + [
            "61/22: Službene novine Federacije BiH 61/22 of 3 August 2022, item 1431, p. 26 (Ukaz Broj "
            "01-02-1-359-01/22 of 29 July 2022), in force on the eighth day after publication (its čl. 3). The gazette "
            "page was read (text layer) and agrees with the Government register's copy.",
            AMENDMENT_CHECK,
            "Edits applied: " + "; ".join(log) + ".",
        ],
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for article in articles:
            f.write(json.dumps(article, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles; {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
