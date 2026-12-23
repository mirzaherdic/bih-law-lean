#!/usr/bin/env python3
"""Ingests the cantonal acts that apply the FBiH Zakon o državnoj službi (MH-935, MH-985).

  python3 scripts/corpus/canton_civil_service_adoption.py [--offline] [zdk|hnk|sbk ...]

  * zdk: Zakon o preuzimanju Zakona o državnoj službi u FBiH, Službene novine ZDK 3/12 (item 92), as published. The
    text is written out in the transcription and compared, spaces and hyphens aside, with the issue's text layer.
  * hnk: Uredba o primjeni Zakona o državnoj službi u FBiH u HNK, Službene novine HNK 1/12 (item 27), with the Uredba o
    dopuni 1/14 (item 4) applied by amend.py. Both gazette pages are scans with no text layer, transcribed by eye; the
    recipe refuses a file whose SHA-256 is not that of the page transcribed, and checks that every word the edit inserts
    stands in the transcription of 1/14.

  * sbk: Zakon o preuzimanju Zakona o državnoj službi u FBiH, Službene novine SBK 7/11 (item 186), as published. A scan of
    the gazette pages with no text layer on the Civil Service Agency's site, transcribed by eye (rendered by g4.py), tied to
    the file's SHA-256 (MH-985).

--offline uses the files in the acts' raw/ folders.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
from usk_education import fetch, pdf_text  # noqa: E402

FBIH = "zakona-o-drzavnoj-sluzbi-u-federaciji-bosne-i-hercegovine"
UNION = "https://www.sufbih.ba/wp-content/uploads/2024/02/"
ACTS = {
    "zdk": {
        "jurisdiction": "canton-zenicko-dobojski",
        "slug": f"zakon-o-preuzimanju-{FBIH}",
        "title": "Zakon o preuzimanju Zakona o državnoj službi u Federaciji Bosne i Hercegovine",
        "rank": "law",
        "gazette": "Službene novine Zeničko-dobojskog kantona 3/12",
        "text": "canton-zenicko-dobojski-zakon-o-preuzimanju-zakona-o-drzavnoj-sluzbi-3-12.txt",
        "text_layer": True,
        "files": [("3-12.pdf", "https://zdk.ba/component/advlisting/?view=download&format=raw&fileId=7271",
                   "af6cb1a940beacf9810b3956ea3266a2954c4d64bf2211cb1a7522736d3cf2a3")],
        "published": {"issue": "3/12", "date": "2012-03-19",
                      "source": "the issue's masthead: 'Godina XVII - Broj 3 ZENICA, ponedjeljak, 19.03.2012.'"},
        "notes": [
            "The law as the Assembly of Zeničko-dobojski kanton adopted it (18th session, 28. 2. 2012; Broj: 01-02-4692/12, "
            "29. 2. 2012) and published it in 3/12 (item 92, p. 261, Bosnian edition); in force on the day after publication "
            "(čl. 4): 20. 3. 2012. No act amending or replacing it was found (check below).",
            "What it does: it takes over the FBiH Zakon o državnoj službi as cantonal law, naming the issues 29/03, 23/04, 39/04, "
            "54/04, 67/05, 8/06 and 4/12. 4/12 took the cantons out of that law and added its čl. 74a (the law may be applied in "
            "the cantons 'u skladu sa zakonima kantona'), so in this canton the federal law binds through this law. The text of "
            "the federal law, with the same seven issues, is fbih/zakon-o-drzavnoj-sluzbi-u-federaciji-bosne-i-hercegovine.",
            "Čl. 2 st. (1) and (4) go beyond the bodies the federal law names since 4/12: the canton's administrative bodies, and "
            "the administrative bodies and professional services of its municipalities.",
            "Not said by the law: whether later amendments of the federal law are taken over. The earlier law, 9/10 (item 336, "
            "p. 731; adopted 20. 9. 2010; applied from 9. 6. 2010), left that to the Assembly (its čl. 1 st. (2)); 3/12 has no such "
            "provision and repeals 9/10 (čl. 3). The only later amending law, 99/15, was found unconstitutional as a whole "
            "(U-13/16; meta.json of the federal law).",
            "Source: the whole issue 3/12 on zdk.ba (fileId 7271, 'slzdk-03-2012-bs'), text layer; the transcription equals it "
            "letter for letter, spaces and hyphens aside; its line-end hyphens are read as compounds in 'Zeničko-dobojsk…' and as "
            "word divisions in 'držav-noj' and 'no-vine'. The Croatian edition (fileId 7272) was read beside it: the same content. "
            "Enacting clause and signature left out.",
            "Amendment check (2026-12-22, MH-935): the text of 299 issues of 2012–2026 on zdk.ba (to 29/26) and the "
            "yearly registers with a text layer (not 2013, 2014) were searched for laws on the civil service: none adopted after "
            "3/12. The Government's work programmes of 2013 to 2017 planned a 'Zakon o državnoj službi Zeničko-dobojskog "
            "kantona' (2/13, 2/14, 3/15, 3/16, 15/16, 14/17); no such law was found. Acts of the canton "
            "cite this law in 2021–2026 (9/21, 5/22, 9/24, 17/24, 13/26). The Civil Service Agency of FBiH names it as the legal "
            "basis in this canton (ekonkurs.adsfbih.gov.ba, read 2026-12-22). Not checked: scanned pages and issues after 29/26.",
        ],
    },
    "hnk": {
        "jurisdiction": "canton-hercegovacko-neretvanski",
        "slug": f"uredba-o-primjeni-{FBIH}-u-hercegovacko-neretvanskom-kantonu",
        "title": "Uredba o primjeni Zakona o državnoj službi u Federaciji Bosne i Hercegovine u Hercegovačko-neretvanskom kantonu",
        "rank": "bylaw",
        "gazette": "Službene novine Hercegovačko-neretvanskog kantona 1/12, 1/14",
        "text": "canton-hercegovacko-neretvanski-uredba-o-primjeni-zakona-o-drzavnoj-sluzbi-1-12.txt",
        "amending": "canton-hercegovacko-neretvanski-uredba-o-dopuni-uredbe-o-primjeni-zakona-o-drzavnoj-sluzbi-1-14.txt",
        "text_layer": False,
        "files": [
            ("1-12.pdf", UNION + "Uredba-o-primjeni-zakona-o-drzavnoj-sluzbi-u-Federaciji-Bosne-i-Hercegovine-u-"
             "Hercegovacko-neretvanskom-kantonu.pdf", "19bae6a4bd6b0edd529661037411e77cc883807e432d0070508fa9bf0bf42aa7"),
            ("1-14.pdf", UNION + "Uredba-o-dopuni-uredbe-o-primjeni-zakona-o-drzavnoj-sluzbi-u-Federaciji-Bosne-i-"
             "Hercegovine-u-Hercegovacko-neretvanskom-kantonu.pdf",
             "9fa9cb6649b28021c0144fcdbb7d338673c492b2a029306d004fdf2e2226f9dd")],
        "published": {"issue": "1/12", "date": "2012-02-22",
                      "source": "the gazette page's running header: 'Broj 1 - Strana 18 … 22. februar, 2012.'"},
        "notes": [
            "Decree of the Government of Hercegovačko-neretvanski kanton under čl. 16 st. 1 and čl. 17 st. 1 of the Zakon o Vladi HNK "
            "(3/07, 5/09), 9th session, 15. 2. 2012, Broj: 01-1-02-243/12; Službene novine HNK 1/12 of 22. 2. 2012 (item 27, p. 18, "
            "Bosnian edition). It says it enters into force on the day it was adopted (čl. 4), a week before its publication.",
            "It is a decree, not a law of the Assembly, while čl. 74a of the FBiH Zakon o državnoj službi (4/12) lets that law be "
            "applied in the cantons 'u skladu sa zakonima kantona'. Whether a decree meets that is a question for the comparison "
            "(MH-936); nothing here settles it.",
            "Not an official consolidated text: 1/12 with the Uredba o dopuni 1/14 (item 4, p. 2, 12. 2. 2014; Government, 39th "
            "extraordinary session, 31. 12. 2013, Broj: 01-1-02-2198/13; in force on the day it was adopted, its čl. 2) applied by "
            "amend.py: after 'osim' in čl. 1 st. 1 it adds 'člana 37. Zakona o državnoj službi … (… 29/03)'. The decree adds no comma "
            "or conjunction before the words that follow ('člana 22c.'), and none was supplied.",
            "What the exceptions of čl. 1 st. 1 are in the federal law's text in the corpus: čl. 37 (trainees, pripravnici; 29/03), "
            "čl. 22c (advisers, inserted by 8/06 čl. 2) and 4/12 čl. 9, which deleted čl. 38 to 46 (pay and allowances). The "
            "decree cites čl. 22c as an article of the amending law 8/06. Leaving out 4/12 čl. 9 can be read as keeping čl. 38 to 46 for "
            "the canton; st. 2 speaks of 'postojeći propisi' on pay. A reading, not stated by the decree.",
            "Paragraphs of čl. 1 are printed '1.' and '2.' and cited as 'stav 1.' (čl. 2). Čl. 3 repeals the Uredba o produženju primjene "
            "Zakona o državnoj službi u Federaciji BiH (6/11), not found.",
            "Source: scans of the two gazette pages (one 2457 x 3484 JPEG each, no text layer) posted by the union of civil "
            "servants (Samostalni sindikat državnih službenika i namještenika …, sufbih.ba, 'Zakoni i podzakonski akti'), not an "
            "official site; the pages carry the gazette's header, item numbers and page numbers. Transcribed by eye (scripts/corpus/"
            "transcribed/). No official site with these issues was found. Enacting clause and signature left out.",
            "Amendment check (2026-12-22, MH-935): the canton's gazette has no free archive. The Assembly's yearly lists 2012–2024 "
            "name no law on civil servants or employees, and none of its 68 posts of 2025–2026 names one; the lists do not cover "
            "decrees of the Government. Competitions of the canton's bodies and the Civil Service Agency's page of legal bases "
            "(ekonkurs.adsfbih.gov.ba, read 2026-12-22) cite the decree as '1/12 i 1/14'. Not checked: the gazette issues themselves.",
        ],
    },
    "sbk": {
        "jurisdiction": "canton-srednjobosanski",
        "slug": f"zakon-o-preuzimanju-{FBIH}",
        "title": "Zakon o preuzimanju Zakona o državnoj službi u Federaciji Bosne i Hercegovine",
        "rank": "law",
        "gazette": "Službene novine Srednjobosanskog kantona 7/11",
        "text": "canton-srednjobosanski-zakon-o-preuzimanju-zakona-o-drzavnoj-sluzbi-7-11.txt",
        "text_layer": False,
        "files": [("7-11.pdf", "https://www.adsfbih.gov.ba/Content/DownloadAttachment?id=451e4833-a9c5-4619-85e8-e87aaaffb90e",
                   "2fc7ed26a5b6af2e23372549e63425d65c63bb0c0bc4b26486eb288dffdb5267")],
        "published": {"issue": "7/11", "date": "2011-07-01",
                      "source": "the issue's masthead: 'Broj 7 … 1. srpnja/jula 2011. TRAVNIK … Godište XV.'"},
        "notes": [
            "The law as the Assembly of Srednjobosanski kanton adopted it (4th session, 1. 7. 2011; Broj: 01-02-314/11) and published it "
            "the same day in 7/11 (item 186, p. 746, Bosnian edition; proclaimed by the Ukaz, item 185, Broj: 01-02-313/11); in force on "
            "the day after publication (čl. 3): 2. 7. 2011.",
            "What it does: it takes over the FBiH Zakon o državnoj službi as cantonal law, naming the issues 29/03, 23/04, 39/04, 54/04, "
            "67/05, 8/06 and 77/06. 77/06 is no amending law: it published the judgment U-16/06 of the Constitutional Court of FBiH on "
            "the exception for divided municipalities in čl. 2 st. 2 (notes of the federal law).",
            "4/12 is not named and is younger than this law, which does not say whether later amendments of the federal law are taken over. "
            "On its words the law taken over is the text before 4/12: with čl. 38 to 46 (pay; 45/10 čl. 69 had ended the application of the "
            "federal provisions on pay), čl. 31 st. 2, čl. 52 st. 2 and 3 and the words on the cantons, cities and municipalities, "
            "without čl. 66a and 74a and with the older čl. 25 st. 1. The text in fbih/zakon-o-drzavnoj-sluzbi-u-federaciji-bosne-i-hercegovine has 4/12 "
            "applied; its earlier wording is in the edits named '4/12 čl. …' in scripts/corpus/amendments/. A reading, not settled by any "
            "text found: some acts of the canton cite the federal law with 4/12 (2/14), most without it.",
            "Čl. 2: the law applies in the cantonal and the municipal civil service bodies until a cantonal law on the civil service is "
            "adopted. None was found: a draft was published in 2022 and the bill stands in the Government's work programmes to 4/26 (MH-935).",
            "Source: a scan (Epson Scan 2, 13. 3. 2019, of a fax of 6. 7. 2011) of the issue's first page and p. 746, posted by the Civil "
            "Service Agency of FBiH (adsfbih.gov.ba, 'Propisi', filter 'Srednjobosanski kanton'); one CCITT image per page, no text layer. "
            "Rendered by g4.py and transcribed by eye. The Croatian edition printed beside it was read too: the same content, the same "
            "issue numbers. Ukaz and signature left out.",
            "Amendment check: the text of 225 issue files of 2013 to 13/26 was searched on 2026-12-22 (MH-935): no act amending or replacing "
            "this law. Acts of 9/19 and 2/26 and the Agency's page of 2026-12-23 cite it as 7/11 alone. Not checked: the issues "
            "8/11 to the end of 2012, which the Government's site does not have, and scanned pages.",
        ],
    },
}


def squeeze(text: str) -> str:
    return re.sub(r"[\s\-\u00ad]+", "", text)


def read(name: str) -> tuple[list[str], str]:
    """The transcription's lines without page markers and the text of its articles' lines joined."""
    lines = [x for x in (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines()
             if x and not x.startswith("===")]
    return lines, " ".join(lines)


def split(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    for line in lines:
        m = re.fullmatch(r"Član (\d+)\.", line)
        if m:
            articles.append({"article": f"čl. {m[1]}", "paragraphs": []})
        elif articles and line.startswith("(") and line.endswith(")") and not articles[-1]["paragraphs"]:
            articles[-1] = {"article": articles[-1]["article"], "heading": line, "paragraphs": []}
        elif articles:
            articles[-1]["paragraphs"].append(line)
    return articles


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    folder = ROOT / "corpus" / act["jurisdiction"] / act["slug"]
    raws = []
    for name, url, sha in act["files"]:
        raw = fetch(url, folder / "raw" / name, offline)
        if hashlib.sha256(raw).hexdigest() != sha:
            raise SystemExit(f"{key}: {name} is not the file read (SHA-256)")
        raws.append(folder / "raw" / name)
    lines, joined = read(act["text"])
    if act["text_layer"]:
        import io
        reader = pdf_text.pypdf.PdfReader(io.BytesIO(raws[0].read_bytes()))
        page = pdf_text.PageReader(reader, None, False).page
        layer = squeeze("".join(line.text for p in reader.pages[:1] for line in pdf_text.to_lines(page(p))))
        # The page has two columns: each article is looked for on its own (čl. 2 ends the first column).
        for part in re.split(r"(?=Član \d+\. )", joined):
            if squeeze(part) not in layer:
                raise SystemExit(f"{key}: not in the text layer: {part[:80]!r}")
    articles = split(lines)
    notes = list(act["notes"])
    if "amending" in act:
        edits = json.loads((HERE / "amendments" / f"{act['jurisdiction']}-{act['slug']}.json").read_text(encoding="utf8"))
        _, source = read(act["amending"])
        for edit in edits:
            words = edit["new"].removeprefix("kantonu, osim ").removesuffix(" člana 22c.")
            if f"„{words}“" not in source:
                raise SystemExit(f"{key}: {words!r} not in {act['amending']}")
        log = amend.apply(articles, edits)
        notes.append("Amendments applied (scripts/corpus/amendments/): " + "; ".join(log) + ".")
    meta = {
        "title": act["title"], "jurisdiction": act["jurisdiction"], "rank": act["rank"], "gazette": act["gazette"],
        "source_urls": [url for _, url, _ in act["files"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "published": act["published"], "consolidated": False, "articles": len(articles), "notes": notes,
    }
    (folder / "articles.jsonl").write_text(
        "".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['jurisdiction']}/{act['slug']}: {len(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("acts", nargs="*", metavar="zdk|hnk|sbk")
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    for key in args.acts or ACTS:
        build(key, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
