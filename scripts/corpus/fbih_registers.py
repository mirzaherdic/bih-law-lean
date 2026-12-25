#!/usr/bin/env python3
"""Ingests the FBiH Zakon o matičnim knjigama (Službene novine FBiH 37/12) as amended by 80/14 (MH-890).

  python3 scripts/corpus/fbih_registers.py [--offline]

No consolidated text is published. Both texts are the Government of FBiH's old register of laws (fbih_register.py), its
Bosnian copies of the acts as published, not gazette pages; amend.py applies the edits in
scripts/corpus/amendments/fbih-<slug>.json and labour_bylaws checks every inserted text against the amending act. The build
is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402

REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 37/12 (3. 5. 2012), in force on the eighth "
    "day after publication (čl. 85), as amended by 80/14 (1. 10. 2014), in force on the day after publication. On its entry into "
    "force the Zakon o matičnim knjigama, Službeni list RBiH 20/92 and 13/94, stopped applying in the Federation (čl. 84).",
    "Text: the Government of FBiH's old register of laws (fbihvlada.gov.ba/bosanski/zakoni/2012/zakoni/18.html and "
    "2014/zakoni/41.htm, Bosnian; scripts/corpus/fbih_register.py), its copies of the acts as published, not gazette pages. The "
    "Croatian pages were not used. Consolidated here: 80/14 applied by amend.py from "
    "scripts/corpus/amendments/fbih-zakon-o-maticnim-knjigama.json. No official consolidated text was found, though čl. 83c "
    "empowers two committees of the Parliament to establish one.",
    "The act lists of Službene novine FBiH 2011–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read 2026-12-22, "
    "MH-890) list the Ukaz proclaiming this law (37/12) and the one proclaiming the amendments (80/14) and no other amending law. "
    "Issues whose page lists no act and whose PDF was not conclusive are not covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, "
    "005. The bylaws of čl. 79 (from 63/12 on) are not in the corpus.",
    "Čl. 72a (added by 80/14 čl. 24: pay of registrars raised by 10 % to 20 %) no longer applies (MH-1152). The "
    "Constitutional Court of FBiH found, unit by unit, that it breached the right to local self-government. The "
    "first is U-8/16 of 25 October 2016 on the request of Maglaj, published in 96/16 of 7 December 2016; its text "
    "was read in Službene novine Općine Maglaj 7/16 of 6 December 2016, pp. 314 ff. (MH-1480), and its operative "
    "part is in amending_acts.jsonl. Also read: U-33/16 Tešanj (22 March 2017, 40/17; the Parliament's copy, "
    "MH-1480) and, on the Court's pages in the Internet Archive's copies (2026-12-24), U-1/17 Jajce, U-3/17 "
    "Banovići, U-19/17 Bosanska Krupa, U-22/17 Srebrenik, U-24/17 Vogošća, U-13/17 Velika Kladuša (2017); U-1/18 "
    "Novi Travnik, U-44/17 Doboj Jug (2018); U-5/18 Olovo, U-27/18 Zenica (40/19), U-34/18 Sanski Most, U-6/19 "
    "Tuzla, U-25/19 Kladanj (2019); U-45/19 Ključ (2020). Each operative part names one unit, but the Court says "
    "what follows (U-29/18 of 5 May 2020, 37/20; U-12/24): 'kada se utvrdi povreda prava na lokalnu samoupravu, bez "
    "obzira na to da li u odnosu na jednu ili više jedinica lokalne samouprave, pravna posljedica takve odluke je da "
    "se isti propis ne može primjenjivati na teritoriji svih jedinica lokalne samouprave' (čl. IV.C.3.12 b) of the "
    "FBiH Constitution). The article is therefore emptied here by the first judgment, U-8/16, from its publication "
    "in 96/16 on 7 December 2016. For the other municipalities that day rests on the Court's later reading; U-8/16 "
    "itself names Maglaj only. Parliament has not deleted it. Čl. 83b, on when čl. 72a starts to apply, stays as "
    "published.",
    "The paragraphs are printed without numbers and are cited by position, as the law itself does.",
    "80/14 čl. 14 numbers the old čl. 42 as four paragraphs: 'stav 3.' has the word 'stavu 1.' in its fifth row, and st. 4 is the "
    "exception for changes the registrar learns of. The register's page breaks st. 3 into three lines, joined here. After the "
    "insertion of st. 2 and 3 the old st. 2 stays as st. 4, so st. 3 and st. 4 both say how the facts are established.",
    "80/14 čl. 16 does not name the article it adds two paragraphs to ('Iza stava 2. dodaju se novi st. 3. i 4.'); it is čl. 50, "
    "whose st. 2 is on establishing identity, and the same article then adds čl. 50a after čl. 50.",
    "80/14 čl. 10 deletes the words 'ili prema drugoj zakonom predviđenoj osnovi' in čl. 20 st. 1; the law has 'ili prema drugom "
    "zakonom predviđenom osnovu', and those words are deleted. 80/14 čl. 12 replaces the words 'u kojem je smrt nastupila' in čl. "
    "27 st. 2; the paragraph has them once as place, and 'od dana kad je smrt nastupila' stays.",
    "'Dan stupanja na snagu ovog zakona' in čl. 77a, 83a and 83b, inserted by 80/14, is read as the entry into force of 80/14 (2. "
    "10. 2014): čl. 77a speaks of the registers kept until then by the place of birth.",
    "Kept as published: 'umatične' (čl. 33), 'elektonski' (čl. 33), 'ubuhvata' (čl. 37), 'izornika' (čl. 58), 'postupakm' (čl. 79), "
    "'Ovog', 'I drugi' (capitals in čl. 71 and 72), the full stop after čl. 73 item 6 and čl. 79 item 5 before the added items. "
    "JMB and 'jedinstveni matični broj' are the number of the state law (state/zakon-o-jedinstvenom-maticnom-broju).",
]


# Paragraphs the page breaks inside a sentence or an item: the article, how the broken-off line starts, the joiner.
BROKEN = [("čl. 24", "Porodičnog zakona"), ("čl. 33", "Federacije."), ("čl. 63", "Federacije za lica"), ("čl. 73", "3.);\n6)"),
          ("čl. 42", "Naknadni upis u matičnu knjigu rođenih vrši se i"), ("čl. 42", "Upis se vrši na osnovu")]
# Titles printed after the last paragraph of an article: they stand over the articles that follow.
PART = "III. VRSTE I SADRŽAJ MATIČNIH KNJIGA"
SECTIONS = [("čl. 11", "Matična knjiga rođenih", "čl. 12"), ("čl. 20", "Matična knjiga državljana", "čl. 21"),
            ("čl. 25", "Matična knjiga umrlih", "čl. 26")]


def fix(act: dict, articles: list[dict]) -> list[str]:
    by = {a["article"]: a for a in articles}
    for article, start in BROKEN:
        paragraphs = by[article]["paragraphs"]
        at = [i for i, p in enumerate(paragraphs) if i and p.startswith(start)]
        if len(at) != 1:
            raise SystemExit(f"{act['slug']}: {article}: no single line starts with {start!r}")
        paragraphs[at[0] - 1] += " " + paragraphs.pop(at[0])
    for article, title, _ in SECTIONS:
        if by[article]["paragraphs"].pop() != title:
            raise SystemExit(f"{act['slug']}: {article} does not end with {title!r}")
    if by["čl. 11"]["paragraphs"].pop() != PART:
        raise SystemExit(f"{act['slug']}: čl. 11 does not end with the title of part III")
    order = [a["article"] for a in articles]
    starts = [(order.index(first), title) for _, title, first in SECTIONS]
    starts.append((order.index("čl. 23"), "3. Matična knjiga vjenčanih"))
    for index in range(order.index("čl. 12"), order.index("čl. 32") + 1):
        entry = articles[index]
        section = max(s for s in starts if s[0] <= index)[1]
        rest = {k: entry.pop(k) for k in ("heading", "paragraphs")}
        entry.update(part=PART, section=section, **rest)
    return ["Lines the register's page breaks inside a sentence joined in čl. 24, 33, 63 and 73. In čl. 42 the three sentences on "
            "the later entry of living and dead persons are joined into st. 3: 80/14 čl. 14 finds the words 'stavu 1.' 'u petom "
            "redu' of st. 3 and calls the paragraph that follows st. 4.",
            "The titles of part III and of its sections, printed at the end of čl. 11, 20 and 25, are recorded as the part and "
            "section of čl. 12–32."]


ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-maticnim-knjigama",
    "title": "Zakon o matičnim knjigama",
    "gazette": "Službene novine Federacije BiH 37/12, 80/14, 96/16 (presuda Ustavnog suda FBiH U-8/16)",
    "url": REGISTER + "2012/zakoni/18.html",
    "published": {"issue": "37/12", "date": "2012-05-03",
                  "source": "act list of Službene novine FBiH 37/12 on sluzbenilist.ba (gazette_toc.py, MH-890)"},
    "consolidated": False,
    "reader": "fbih_register",
    "start": "I. OSNOVNE ODREDBE",
    "end_line": "Predsjedavajuća",
    "layout": {"line_paragraphs": True},
    "fix": fix,
    "amendments": [
        {"act": "80/14", "file": "80-14.html", "url": REGISTER + "2014/zakoni/41.htm"},
    ],
    "repealed": {"čl. 72a": {"by": "96/16 (Ustavni sud FBiH U-8/16)", "kind": "act", "footnote": (
        "Utvrđuje se da je članom 72.a Zakona o matičnim knjigama („Službene novine Federacije BiH“, br.: 37/12 i "
        "80/14), povrijeđeno pravo na lokalnu samoupravu Opštine Maglaj.")}},
    "also": [REGISTER + "2012/zakoni/18hrv.html", REGISTER + "2014/zakoni/41h.htm"],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the original in raw/ instead of downloading")
    args = parser.parse_args()
    procurement.build_act(ACT, args.offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
