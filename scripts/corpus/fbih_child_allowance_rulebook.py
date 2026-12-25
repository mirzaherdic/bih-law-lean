#!/usr/bin/env python3
"""Ingests the FBiH rulebooks on the documents needed for the child allowance (MH-1868): 71/24 with 4/25 applied, and
69/22, which 71/24 repealed.

  python3 scripts/corpus/fbih_child_allowance_rulebook.py [--offline]

The texts are the Bosnian prints in PDFs of the gazette pages. 4/25 is posted only as a scan, so its text is transcribed
(transcribed/). The build is procurement.py's (build_act). Python 3 standard library and the vendored pypdf.
"""
import argparse
import re
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_civilian_victims_bylaws as ministry  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

FILES = ministry.FILES
PAGE = "https://fmrsp.gov.ba/zakon-o-materijalnoj-podrsci-porodicama-s-djecom-u--federaciji-bih"
SLUG = "pravilnik-o-potrebnoj-dokumentaciji-za-ostvarivanje-prava-na-djeciji-dodatak"
LAW = "the Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine (52/22, MH-1537)"
OLD = ("https://web.archive.org/web/20230516074934id_/https://fmrsp.gov.ba/?wpdmpro=pravilnik-o-potrebnoj-dokumentaciji-za-ostvarivanje-"
       "prava-na-djeciji-dodatak-bos-hrv-srb&wpdmdl=7634&refresh=644160c30ef131682006211")
AMENDING = (Path(__file__).resolve().parent / "transcribed" /
            "fbih-pravilnik-o-izmjenama-dokumentacija-djeciji-dodatak-4-25.txt")
LISTS = ("Act lists of Službene novine FBiH 2022-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read 2026-12-24, MH-1868; "
         "2022/004 and 2022/005 list no act): ")


def fetch(url: str) -> bytes:
    """The ministry's server needs its intermediate certificate; the Wayback Machine is at times offline, so retried."""
    if "fmrsp.gov.ba" in url.split("/")[2]:
        return ministry.fetch(url)
    for attempt in range(4):
        try:
            request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (X11; Linux x86_64)"})
            with urllib.request.urlopen(request, timeout=120) as response:
                raw = response.read()
            if raw[:4] == b"%PDF":
                return raw
        except urllib.error.URLError as e:
            print(f"{url}: {e}", file=sys.stderr)
        time.sleep(10 * (attempt + 1))
    raise SystemExit(f"{url}: no PDF")


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The act's lines, those the page breaks inside a sentence joined, article titles on lines of their own."""
    raw = procurement.folder(act) / "raw"
    if not offline:
        raw.mkdir(parents=True, exist_ok=True)
        (raw / "source.pdf").write_bytes(fetch(act["url"]))
        for amendment in act["amendments"]:
            (raw / amendment["file"]).write_bytes(fetch(amendment["url"]))
    lines = labour_bylaws.cut(act, procurement.reader(act)((raw / "source.pdf").read_bytes()))
    lines = lines[lines.index("I. OSNOVNE ODREDBE"):]
    out: list[str] = []
    joined = []
    for line in lines:
        starts = [b for b in act["broken"] if line.startswith(b)]
        if out and starts:
            joined += starts
            out[-1] += ("" if out[-1].endswith("PBA-") else " ") + line
        elif out and re.fullmatch(r"Član \d+\.", out[-1]) and (m := re.match(r"(\([^)\d][^)]*\)) (?=\S)", line)):
            out += [m.group(1), line[m.end():]]   # the title and the text of an article of one paragraph
        elif not re.match(r"(Broj \d+ - Strana|\w+, \d+\. \d+\. \d{4}\. SLUŽBENE NOVINE)", line):
            out.append(line)
    if {b: joined.count(b) for b in set(joined)} != act["broken"]:
        raise SystemExit(f"{act['slug']}: lines joined: {joined}")
    out, _ = labour_bylaws.join_continuations(out)
    act["start"], act["end"] = out[0], None   # already cut
    return out, []


ACTS = [
    {
        "slug": SLUG,
        "title": "Pravilnik o potrebnoj dokumentaciji za ostvarivanje prava na dječiji dodatak",
        "gazette": "Službene novine Federacije BiH 71/24, 4/25",
        "url": "https://mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/71_24.pdf",
        "also": [FILES + "eee242c7-568d-40b2-a35b-6752cafb1a3e", FILES + "217f1b90-6f22-49b2-9cbf-62ebe81194a0", PAGE],
        "start": "Na osnovu člana 48.",
        "end": "Broj 05-02/3-1981/24",
        "dash_hyphens": True,
        "compounds": [("prebivalištaboravišta", "prebivališta-boravišta"), ("boračkoinvalidskoj", "boračko-invalidskoj")],
        "broken": {"PRAVA": 2, "Ministarstvo).": 1, "3) ne može": 2},
        "amendments": [{"act": "4/25", "file": "4-25.pdf", "url": FILES + "83322b3e-6b6a-4d48-86f9-9aa6aa542903",
                        "transcription": AMENDING.read_text(encoding="utf8")}],
        "published": {"issue": "71/24", "date": "2024-09-11",
                      "source": "act list of Službene novine FBiH 71/24 on sluzbenilist.ba (gazette_toc.py, MH-1868)"},
        "notes": [
            "Rulebook of the Federal Minister of Labour and Social Policy under čl. 48 of " + LAW + ", as amended by 58/24, no. 05-02/3-1981/24 "
            "of 2. 9. 2024, Službene novine Federacije BiH 71/24 (11. 9. 2024); in force on the day after publication (čl. 31), 12. 9. 2024. "
            "Čl. 30 ends the rulebook of the same subject 69/22 (corpus/fbih/pravilnik-o-potrebnoj-dokumentaciji-za-ostvarivanje-prava-na-"
            "djecji-dodatak-69-22).",
            "4/25 (22. 1. 2025, act 70; no. 05-02/3-1981/24 of 14. 1. 2025) replaced čl. 9 st. 3 and čl. 24 st. 2, put in a new čl. 15 st. 3 "
            "and replaced the former st. 3 as st. 4; in force from the day after publication (its čl. 4), 23. 1. 2025. It has no transitional rule.",
            "Text: the Bosnian print in the gazette pages (a PDF with a Unicode text layer, pp. 22-25) posted by the Ministry for Labour, Social "
            "Policy, Displaced Persons and Refugees of Kanton Sarajevo. 4/25: the Federal Ministry's file is a scan of gazette pp. 5-6 without a "
            "text layer; its Bosnian text was transcribed by hand from the page image (scripts/corpus/transcribed/) and read beside the "
            "Croatian and Serbian prints, which say the same. No official consolidated text was found.",
            LISTS + "4/25, no other amending act.",
            "Form FBIH-DD (the application, čl. 5), 'sastavni dio' of the rulebook, gazette pp. 26-28, is not in articles.jsonl; the Ministry "
            "also posts it alone (" + FILES + "217f1b90-6f22-49b2-9cbf-62ebe81194a0). It was read (MH-1868) for time limits: it has the "
            "representative's statement that changes will be reported at once ('odmah'), and none for proof of continued conditions.",
            "Kept as published: 'metodom slučajnog uzroka' for 'uzorka' (čl. 29 st. 2); 'Obavijest o mjestu prebivališta-boravišta' in čl. 8 and 9 "
            "st. 1 beside 'Obavijest o evidenciji prebivališta-boravišta' in st. 2 of both; 'člana 4. stav (1) tačka c) Zakona', though "
            "čl. 4 of the law has no numbered paragraph; 'dječiji' beside the law's 'dječji'.",
        ],
    },
    {
        "slug": "pravilnik-o-potrebnoj-dokumentaciji-za-ostvarivanje-prava-na-djecji-dodatak-69-22",
        "title": "Pravilnik o potrebnoj dokumentaciji za ostvarivanje prava na dječji dodatak (69/22)",
        "gazette": "Službene novine Federacije BiH 69/22",
        "url": OLD,
        "start": "Na osnovu člana 48.",
        "end": "Broj 05-02/3-2424/22",
        "dash_hyphens": True,
        "compounds": [("prebivalištaboravišta", "prebivališta-boravišta"), ("boračkoinvalidskoj", "boračko-invalidskoj")],
        "broken": {"PRAVA": 2, "Zakon).": 1, "8) Zakona": 1, "6) Zakona": 1},
        "amendments": [],
        "published": {"issue": "69/22", "date": "2022-08-31",
                      "source": "act list of Službene novine FBiH 69/22 on sluzbenilist.ba (gazette_toc.py, MH-1868)"},
        "notes": [
            "Repealed: by the Pravilnik of the same subject, Službene novine FBiH 71/24 (corpus/fbih/" + SLUG + ", its čl. 30), which entered into "
            "force the day after its publication on 11. 9. 2024 (71/24 čl. 31), so on 12. 9. 2024. 71/24 has no rule keeping this rulebook for "
            "requests already filed. Ingested because its čl. 24 repeated the renewal deadline of the law before 58/24 (BIH-2508).",
            "Rulebook of the Federal Minister of Labour and Social Policy under čl. 48 of " + LAW + ", no. 05-02/3-2424/22 of 23. 8. 2022, "
            "Službene novine Federacije BiH 69/22 (31. 8. 2022, act 1572); in force on the day after publication (čl. 28), 1. 9. 2022.",
            "**Refers to the law before 58/24**: 'član 4. stav (1) tačka d)' and 'tačka e)', čl. 12 st. 2, čl. 13 st. 1 tač. b and čl. 15 st. 3 are the "
            "provisions as 52/22 printed them; corpus/fbih/zakon-o-materijalnoj-podrsci-porodicama-s-djecom holds the text with 58/24 applied, "
            "so these references do not match it. From the day 58/24 began to apply (a month after its entry into force, 58/24 čl. 10) until "
            "12. 9. 2024 the renewal duty in čl. 24 no longer followed the law, whose new čl. 15 st. 3 has the authority check the conditions ex officio.",
            "Text: the Bosnian print in the gazette pages (a PDF with a Unicode text layer) the Federal Ministry of Labour and Social Policy "
            "posted, read from the Wayback Machine (snapshot of 16. 5. 2023); the Croatian and Serbian prints were not compared word for word.",
            LISTS + "no amending act; repealed by 71/24.",
            "Form FBIH-DD (čl. 5), 'sastavni dio' of the rulebook, is not in articles.jsonl.",
            "Kept as published: 'stava (5)' for 'stava (4)' in čl. 22 st. 5; 'zasniv', 'pojednim' (čl. 16); 'uzroka' for 'uzorka' (čl. 27 st. 2).",
        ],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    args = parser.parse_args()
    for act in ACTS:
        act.update(jurisdiction="fbih", rank="bylaw", read=lambda a, _: read(a, args.offline))
        procurement.build_act(act, True)   # read() has downloaded the amending act too
    return 0


if __name__ == "__main__":
    sys.exit(main())
