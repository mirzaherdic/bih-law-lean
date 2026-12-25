#!/usr/bin/env python3
"""Ingests the law of Srednjobosanski kanton on fire protection and firefighting (15/12; MH-1726).

  python3 scripts/corpus/sbk_fire_protection.py [--offline]

Text: the copy the civil protection administration of Kanton Sarajevo posts. It is the text sent to the Assembly (blank
session number and date), not the issue: the Constitutional Court of the FBiH quotes čl. 1, 112 and 114 of the law in
force (U-54/23, Službene novine SBK 6/24) in other words, and čl. 112 st. (1) with 10 %, where the copy says 15 %. Those
three articles are set here to the Court's quotation; the others are the copy's. --offline uses the file in the act's
raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_act import ROOT, USER_AGENT, check_sequence, count_articles, lines_of, split_articles  # noqa: E402

FOLDER = ROOT / "corpus" / "canton-srednjobosanski" / "zakon-o-zastiti-od-pozara-i-vatrogastvu"
URL = ("https://kucz.ks.gov.ba/sites/kucz.ks.gov.ba/files/2025-03/"
       "zakon_o_zastiti_od_pozara_i_vatrogastvu_srednjobosanskog_kantona.pdf")
JUDGMENT = "https://www.sbk-ksb.gov.ba/media/documents/Binder_6.pdf"
NAME = "zakon-sbk-15-12-kucz-ks.pdf"
SHA256 = "693b98a70a79f32acd2e1a94fb51e1999e498542d425ef44cd3198968b0304d4"
# sentences the copy breaks into two lines: (end of the first line, start of the second)
JOINS = [("PLANIRANJE I PROVOĐENJE", "MJERA ZAŠTITE OD POŽARA"), ("u skladu sa članom 48.", "Zakona o građenju"),
         ("članom 8.", "Zakona o principima"), ("( u daljnjem tekstu:", "Ministarstvo unutrašnjih poslova"),
         ("stav (1) i", "(2) ovog zakona")]
# articles as the Constitutional Court of the FBiH quotes them from the law in force: article -> (words of the copy that must be there, text)
PUBLISHED = {
    "čl. 1": ("Ovim zakonom uređuje se organizacija i funkcioniranje", "(Predmet zakona)", [
        "Ovim Zakonom uređuju se organizovanje i funkcionisanje zaštite od požara i vatrogastva, planiranje i provođenje mjera "
        "zaštite od požara, organizovanje i funkcionisanje vatrogastva, gašenje požara (vatrogasne intervencije), stručno "
        "osposobljavanje i usavršavanje zaposlenih lica i vatrogasaca te finansiranje i druga pitanja značajna za organizovanje i "
        "funkcionisanje zaštite od požara i vatrogastva u Srednjobosanskom kantonu (u daljnjem tekstu: Kanton)."]),
    "čl. 112": ("15%", "(Pasivno dežurstvo)", [
        "(1) Za vrijeme provedeno na pasivnom dežurstvu (pripravnost za rad), starješini vatrogasne jedinice i vatrogascu ili drugom "
        "licu pripada 10% naknade za svaki sat pasivnog dežurstva.",
        "(2) Evidenciju o vremenu pasivnog dežurstva iz stava (1) ovog člana dužan je voditi starješina profesionalne vatrogasne "
        "jedinice."]),
    "čl. 114": ("30%", "(Plata i naknade)", [
        "(1) Zbog posebnih uslova rada, težine i prirode posla te odgovornosti za obavljanje poslova vatrogastva iz člana 68. ovog "
        "zakona, iznos sredstava za plate starješine profesionalne vatrogasne jedinice, zamjenika starješine profesionalne vatrogasne "
        "jedinice i vatrogasca u profesionalnoj vatrogasnoj jedinici organa uprave za civilnu zaštitu Kantona i općine, kao i za "
        "inspektore iz stava (1) člana 145. i stava (2) člana 148. ovog Zakona utvrđuje se kao za državne službenike i namještenike, "
        "uvećan za 30%, a ostali službenici i namještenici na poslovima u profesionalnoj vatrogasnoj jedinici imaju dodatak na platu "
        "do 20%.",
        "(2) Radna mjesta iz stava (1) ovog člana za koja pripada uvećanje plate za 30%, odnosno do 20% utvrđuju se pravilnikom o "
        "platama i naknadama organa uprave civilne zaštite Kantona i općine, a prema radnim mjestima koja su za profesionalnu "
        "vatrogasnu jedinicu utvrđena pravilnikom o unutrašnjem organizovanju tih organa."]),
}

NOTES = [
    "Law of the Assembly of Srednjobosanski kanton, Službene novine Srednjobosanskog kantona 15/12; in force on the eighth day after "
    "publication (čl. 165). The number is confirmed by later acts of the canton that cite the law (among them 8/19, 4/24, 6/24, 2/26, "
    "6/26, 10/26). The issue is not online (the Government posts issues from 2013), so its date, the item, the Ukaz and the "
    "Assembly's number are not known and `published` is left out.",
    "NOT THE PUBLISHED TEXT, except čl. 1, 112 and 114. The copy, posted by the civil protection administration of Kanton Sarajevo "
    "(PDF with a text layer), leaves the number and date of the session blank: it is the text before the vote. The Constitutional "
    "Court of the FBiH, which had the law in force from the Assembly, quotes čl. 1, 112 and 114 in judgment U-54/23 of 4. 4. 2024 "
    "(Službene novine SBK 6/24, 29. 5. 2024, item 771) in other words, and čl. 112 st. (1) with 10% where the copy says 15%. These "
    "three articles are printed here as the Court quotes them (Bosnian edition). Do not certify a finding on any other article "
    "before the pages of 15/12 are read.",
    "What later acts confirm of the published text: čl. 12 has paragraphs and an item b) in st. (1) (8/19 cites 'stava (1) člana 12.'; "
    "the copy's čl. 12 has one unnumbered paragraph); čl. 13 has an item a) (2/26, 6/26, 10/26); the inspectors are in čl. 145 st. (1) "
    "and čl. 148 st. (2), the tasks of the units in čl. 68 (U-54/23), as in the copy.",
    "Judgment U-54/23: čl. 112 and 114 of this law, with 15/12, violated the right to local self-government of Općina Travnik, since "
    "they impose obligations without the funds to carry them out. The same judgment dismisses the request against čl. 112 and 114 of "
    "the FBiH law 64/09 as already decided. The articles stay in the text as printed.",
    "Kept as printed in the copy, among others: 'tehnolološke' (heading of čl. 9), 'sporvođenju' (čl. 17), 'propisinih' (čl. 35), "
    "'straješine' (čl. 114), 'plačanja' (čl. 141), 'oraganizaciji' (čl. 160), 'tri mjesesci' (čl. 161); 'Članak' in čl. 28 and 36. "
    "Čl. 39 cites 'Zakon o građenju' 11/05 and čl. 145 the ZUP of 2/98 and 48/99. The deadlines of čl. 159 and 160 run from the "
    "entry into force of the FBiH law 64/09, that is from 2009.",
    "Amendment check (2026-12-25, MH-1726): the texts of the issues of 2013 to 13/26 that the Government posts (225 files) were "
    "searched for the title in Bosnian and Croatian: no amending law, correction or repeal, and acts of 2026 cite 15/12 alone. Not "
    "read: the rest of 2012 and the issues not posted; a correction in 17/12, known for another law of 15/12, was not seen.",
]


def fetch(offline: bool) -> bytes:
    path = FOLDER / "raw" / NAME
    if offline:
        raw = path.read_bytes()
    else:
        with urllib.request.urlopen(urllib.request.Request(URL, headers={"User-Agent": USER_AGENT}), timeout=60) as response:
            raw = response.read()
    if hashlib.sha256(raw).hexdigest() != SHA256:
        raise SystemExit("the file is not the one that was read")
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    lines = lines_of(fetch(args.offline), NAME, "application/pdf")
    lines = lines[next(i for i, line in enumerate(lines) if line.startswith("POGLAVLJE I.")):]
    for end, start in JOINS:
        found = [i for i in range(len(lines) - 1) if lines[i].endswith(end) and lines[i + 1].startswith(start)]
        if len(found) != 1:
            raise SystemExit(f"{end!r} / {start!r} found {len(found)} times")
        lines[found[0]:found[0] + 2] = [lines[found[0]] + " " + lines[found[0] + 1]]
    articles = split_articles(lines)
    if check_sequence(articles) or count_articles(articles) != 165:
        raise SystemExit(f"{count_articles(articles)} articles, expected 165: {check_sequence(articles)[:5]}")
    for article in articles:
        if article["article"] in PUBLISHED:
            words, heading, paragraphs = PUBLISHED[article["article"]]
            if words not in "\n".join(article["paragraphs"]):
                raise SystemExit(f"{article['article']}: {words!r} is not in the copy")
            article.update({"heading": heading, "paragraphs": paragraphs})
    path = FOLDER / "meta.json"
    previous = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": "Zakon o zaštiti od požara i vatrogastvu Srednjobosanskog kantona", "jurisdiction": "canton-srednjobosanski",
        "rank": "law", "gazette": "Službene novine Srednjobosanskog kantona 15/12", "source_urls": [URL, JUDGMENT],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": 165, "notes": NOTES,
    }
    meta.update({key: previous[key] for key in ("norms_partial", "validity", "published") if key in previous})
    (FOLDER / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
