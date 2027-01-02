#!/usr/bin/env python3
"""Ingests four FBiH bylaws on pensions and social protection (MH-3242).

  python3 scripts/corpus/fbih_pension_bylaws.py [service|funeral|institute|newborn …] [--offline]

- service: jobs with increased insurance service, 26/19 with 13/20 and 63/25 applied (Bosnian print);
- funeral: funeral costs of pensioners, 47/18 with 2/25, 21/26 and the one change of 48/22 that is known (Croatian print);
- institute: the Institute for medical assessment's part in the procedure of 26/19 (2020; a scan, transcribed/);
- newborn: aid for mothers of newborn children, 36/24 (the Government's register).
Sources and their checksums: corpus/sources/fbih--pension-bylaws.md. The build is procurement.py's (build_act). --offline reads
raw/. Python 3 standard library and the vendored pypdf.
"""
import argparse
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

PIO = "https://www.fzmiopio.ba/wp-content/uploads/"
DECISION = PIO + "2026/01/Odluka_ustavnog_suda_pogrebnmi_2024.pdf"
TRANSCRIBED = HERE / "transcribed" / "fbih-pravilnik-institut-uvecano-trajanje-2020.txt"
LAW = "the Zakon o penzijskom i invalidskom osiguranju (13/18, corpus/fbih/zakon-o-penzijskom-i-invalidskom-osiguranju)"
LISTS = ("Act lists of Službene novine FBiH to 101/26 (gazette_toc.py --gazette fbih, MH-3037, 2026-12-29; not conclusive: 2012/072, 2018/090, "
         "2019/059, 2019/061, 2022/004, 2022/005): ")
PUBLISHED = "act lists of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-3037)"
SERVICE = ("pravilnik-o-radnim-mjestima-na-kojima-se-staz-osiguranja-racuna-sa-uvecanim-trajanjem-postupku-utvrdjivanja-i-postupku-"
           "revizije-radnih-mjesta")

ACTS = {
    "service": {
        "slug": SERVICE,
        "title": "Pravilnik o radnim mjestima na kojima se staž osiguranja računa sa uvećanim trajanjem, postupku utvrđivanja i postupku "
                 "revizije radnih mjesta na kojima se staž osiguranja računa sa uvećanim trajanjem",
        "gazette": "Službene novine Federacije BiH 26/19, 13/20, 63/25",
        "url": PIO + "2026/01/pravilnik_radni_staz_uvecano_trajanje_26_19.pdf",
        "first": "Na osnovu člana 33. stav (1) Zakona o penzijskom", "last": "Broj 04-02/3-514/19", "count": 27,
        "joins": ["Zakon).", "Ministarstvo), putem", "(1) ovog člana, prestaje"],
        "published": {"issue": "26/19", "date": "2019-04-19", "source": PUBLISHED},
        "amendments": [
            {"act": "13/20", "file": "13-20.pdf", "url": PIO + "2026/01/pravilnik_radni_staz_uvecano_trajanje_13_20.pdf",
             "start": "Na osnovu člana 33. stav (1) Zakona o penzijskom", "end": "Broj 04-02/3-361/20"},
            {"act": "63/25", "file": "63-25.pdf", "url": PIO + "2026/01/pravilnik_radni_staz_uvecano_trajanje_63_25.pdf",
             "start": "Na osnovu člana 33. Zakona o penzijskom", "end": "Broj 04-02/3-1856/25"},
        ],
        "notes": [
            "Rulebook of the Federal Minister of Labour and Social Policy under čl. 33 st. 1 of " + LAW + ", no. 04-02/3-514/19 of 1. 4. 2019, "
            "Službene novine Federacije BiH 26/19 (19. 4. 2019); in force on the eighth day after publication (čl. 27), by our count 27. 4. 2019. (MH-3242)",
            "13/20 (19. 2. 2020, act 220) changed čl. 6 st. 1 and added st. 6, in force on the eighth day after publication, by our count 27. 2. 2020; "
            "63/25 (20. 8. 2025, act 1403) added čl. 20 st. 2, in force the next day, 21. 8. 2025. Neither has a transitional rule.",
            "Text: the Bosnian print in the gazette issues the Pension Institute posts (PDFs with a text layer), also for both amendments. No official "
            "consolidated text was found. The Serbian print of 26/19 was seen; the Croatian and Serbian prints were not compared word for word.",
            "13/20 čl. 1 adds its first words right after 'tehničke opremljenosti' with no comma; they stand so here.",
            "Čl. 20: the gazette prints the kinds of decision as '(1)' to '(4)' under an unnumbered sentence. They are kept as list items of that "
            "sentence, which 63/25 cites as 'stav (1)'; the paragraph it adds is the '(2)' after them.",
            "Čl. 26 repeals only 64/12. It says nothing of the Pension Institute's own rulebook on the procedure for these jobs (96/18, 98/18), whose text was not found.",
            LISTS + "13/20 and 63/25, no other amending act.",
            "Printed as they are: 'opšim i posbenim' (čl. 5 b), 'zašite' (čl. 10 c), 'obavljanju poslove' (čl. 8), 'priznavavnje' (čl. 15), 'uvećanimm' "
            "(čl. 16 st. 1), 'uvjeta za uvećanim stažom' (čl. 19 st. 3), 'instituacija' (čl. 18 st. 2), '31. aprila 1992. godine' (čl. 22 st. 1; the Serbian print has the same day).",
        ],
    },
    "funeral": {
        "slug": "pravilnik-o-naknadi-pogrebnih-troskova-u-slucaju-smrti-korisnika-penzije",
        "title": "Pravilnik o naknadi pogrebnih troškova u slučaju smrti korisnika mirovine",
        "gazette": "Službene novine Federacije BiH 47/18, 48/22, 2/25, 21/26",
        "url": PIO + "2026/01/pravilnik_pogrebni_troskovi_47_18.pdf",
        "first": "Na osnovu člana 6. Zakona o organizaciji penzijskog", "last": "Broj UOFZ-554/18", "count": 14, "joins": ["Statuta Federalnog"],
        "layout": {"line_paragraphs": True}, "by_position": True,
        "published": {"issue": "47/18", "date": "2018-06-15", "source": PUBLISHED},
        "amendments": [
            {"act": "48/22", "file": "ustavni-sud-43-24.pdf", "url": DECISION},
            {"act": "2/25", "file": "2-25.pdf", "url": PIO + "2026/01/pravilnik_pogrebni_troskovi_izmjena_02_25.pdf",
             "start": "POGREBA U SLUČAJU SMRTI KORISNIKA MIROVINE", "end": "Broj UOFZ-531/24"},
            {"act": "21/26", "file": "21-26.pdf", "url": PIO + "2026/03/pravilnik_pogrebni_sl_novine_21_26.pdf",
             "start": "U Pravilniku o naknadi pogrebnih troškova u slučaju smrti korisnika mirovine (broj", "end": "Broj UOFZ-172/26"},
        ],
        "notes": [
            "**Incomplete: 48/22 was not found.** Službene novine FBiH 48/22 (17. 6. 2022) published two amending rulebooks, UOFZ-172/22 of 24. 2. 2022 "
            "('izmjena') and UOFZ-190/22 of 4. 4. 2022 ('izmjene i dopune'). Only one change is known, from the decision of the Constitutional Court of BiH "
            "U-5/24 (Službeni glasnik BiH 43/24), point 13, which quotes čl. 2 whole and čl. 3 st. 1 in the wording with 48/22 (the Court's own unofficial "
            "consolidation): čl. 2 st. 2 now speaks of a pensioner 'koji je pravo na mirovinu ostvario u Federalnom zavodu' (47/18: 'kojem je Federalni zavod "
            "vršio isplatu mirovine') and adds payment from the single treasury account. It is applied here from that quotation. The other paragraphs of "
            "čl. 2 and čl. 3 st. 1 are quoted there as 47/18 printed them.",
            "**Not certain, because 48/22 may have changed them**: čl. 1, 4, 5, 6, 7 (st. 1, 3, 4), 8 and 10 to 14, and the form. Čl. 3, 7 st. 2 and 9 were "
            "replaced later (2/25, 21/26), so 48/22 no longer matters there. Do not certify a finding on an uncertain provision without the text of 48/22.",
            "Rulebook of the management board of the Federal Pension Institute under čl. 147 st. 3 of " + LAW + ", no. UOFZ-554/18 of 27. 2. 2018, annex of the "
            "Government's consent, Službene novine Federacije BiH 47/18 (15. 6. 2018, act 884); in force on the eighth day after publication (čl. 14), by our count 23. 6. 2018. (MH-3242)",
            "2/25 (15. 1. 2025, act 35, UOFZ-531/24) deleted čl. 2 st. 3 and replaced čl. 9; 21/26 (19. 3. 2026, act 507, UOFZ-172/26) replaced čl. 3, čl. 7 st. 2 and čl. 9 "
            "st. 1; each in force on the day of publication, without a transitional rule. Čl. 9 st. 2 of 2/25 (originals or certified copies) stays. 2/25 čl. 3: the form is to be aligned with its čl. 2.",
            "Constitutional Court of BiH, U-5/24 of 30. 5. 2024 (Službeni glasnik BiH 43/24, 21. 6. 2024; read in MH-3242) repealed čl. 2 st. 3 (the pensioner had to "
            "reside in the Federation or Brčko at death) and the same condition in čl. 147 st. 1 of the law, as contrary to čl. II/4 of the Constitution and čl. 1 of Protocol 12. "
            "2/25 has since deleted the paragraph, so the text here is without it.",
            "Text: the Croatian print of the gazette issues the Pension Institute posts (PDFs with a text layer); the issue prints the rulebook of 2018 in Croatian only, its preamble "
            "in Bosnian, so the amendments are applied in their Croatian print. 2/25 and 21/26 were read in Bosnian too, where the title is 'Pravilnik o naknadi pogrebnih troškova "
            "u slučaju smrti korisnika penzije'. Differences there: the Bosnian 21/26 writes 'matični broj korisnika' (Croatian 'osobni broj korisnika', čl. 7 st. 2).",
            "The act numbers no paragraph and cites them by position ('stavka 2. ovog članka', čl. 7).",
            "The form (čl. 7) is not in the issue's text and not in articles.jsonl.",
            LISTS + "48/22, 2/25 and 21/26, no other amending act; 37/22 and 100/24 print only the Government's consents.",
            "Printed as they are: '27.02.2018. godine godine' (preamble), 'su uzimaju' (čl. 10), the missing closing quotation mark (čl. 14 st. 2), 'broj: 38/03 i 86/15' (preamble).",
        ],
    },
    "institute": {
        "slug": "pravilnik-o-postupanju-instituta-za-medicinsko-vjestacenje-u-postupku-utvrdjivanja-i-revizije-radnih-mjesta-sa-uvecanim-stazom",
        "title": "Pravilnik o postupanju Instituta za medicinsko vještačenje zdravstvenog stanja u postupku utvrđivanja i revizije radnih mjesta na "
                 "kojima se staž osiguranja računa sa uvećanim trajanjem",
        "gazette": "not published in a gazette (U.O. 01-351/32-1/19 of 4. 3. 2020; posted by the Institute)",
        "url": "https://imvzs.ba/wp-content/uploads/2020/06/Pravilnik-o-postupanju-Instituta-u-postupku-utvr%C4%91ivanja-i-revizije-radnih-mjesta-"
               "na-kojima-se-sta%C5%BE-osiguranja-ra%C4%8Duna-sa-uve%C4%87anim-trajanjem.pdf",
        "first": "Na osnovu člana 33.", "last": "U Sarajevu dana", "count": 9, "joins": [], "transcription": TRANSCRIBED, "amendments": [],
        "notes": [
            "Rulebook of the management board of the Institute for medical assessment of health, no. U.O. 01-351/32-1/19 of 4. 3. 2020, made under čl. 6 of the rulebook 26/19 "
            "(corpus/fbih/" + SERVICE + "); in force on the day it was made (čl. 9) and published only on the Institute's premises and website. (MH-3242)",
            "Text: transcribed by hand from the four scanned pages the Institute posts (scripts/corpus/transcribed/), which have no text layer; no second "
            "copy was found to compare it with. No amendment or repeal was found on the Institute's site; since it is in no gazette, no act list can show one.",
            "The preamble and čl. 1 cite čl. 6 st. (5) of 26/19, which is on the costs; the power to make this rulebook is in st. (6), added by 13/20.",
            "Printed as they are: 'institucija predviđena propisima' (čl. 2 st. 1), 'podatke navedene Analizi' (čl. 2 st. 2), 'institucije predviđena' (čl. 3 st. 1), 'uzimaju se obzir' (čl. 5), 'dostavljanu' (čl. 6).",
        ],
    },
    "newborn": {
        "slug": "uredba-o-isplati-novcane-pomoci-porodiljama-za-novorodjeno-dijete-u-federaciji-bosne-i-hercegovine",
        "title": "Uredba o isplati novčane pomoći porodiljama za novorođeno dijete u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 36/24, 24/25",
        "url": "https://fbihvlada.gov.ba/bs/8-uredba-o-isplati-novcane-pomoci-porodiljama-za-novorodeno-dijete-u-federaciji-bosne-i-hercegovine",
        "first": "Na osnovu člana 19. stav (1)", "last": "V. broj 768/2024", "count": 12, "joins": [], "amendments": [],
        "published": {"issue": "36/24", "date": "2024-05-17", "source": PUBLISHED},
        "notes": [
            "**Incomplete: the amendment 24/25 (2. 4. 2025) was not found and is not applied.** Any article may have been changed by it from 2025 on; the text here is that of 36/24. "
            "Do not certify a finding on this decree for the time after 24/25 without its text.",
            "Decree of the Government of the Federation of BiH under čl. 19 st. 1 of the Zakon o Vladi Federacije BiH, no. 768/2024 of 14. 5. 2024, Službene novine Federacije BiH "
            "36/24 (17. 5. 2024); in force on the eighth day after publication (čl. 12), by our count 25. 5. 2024. (MH-3242)",
            "Text: the Government's register of decrees (Bosnian), not a gazette page; the gazette page was not found.",
            LISTS + "24/25, no other amending act.",
        ],
    },
}


def fetch(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 Chrome/120 Safari/537.36"})
    with urllib.request.urlopen(request, timeout=180) as response:
        return response.read()


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The act's own lines; the preamble is put aside for fix()."""
    raw = procurement.folder(act) / "raw"
    if not offline:
        raw.mkdir(parents=True, exist_ok=True)
        kind = "pdf" if act["url"].endswith(".pdf") else "html"
        (raw / f"source.{kind}").write_bytes(fetch(act["url"]))
        for amendment in act["amendments"]:
            (raw / amendment["file"]).write_bytes(fetch(amendment["url"]))
    if act.get("transcription"):
        lines = [x for x in act["transcription"].read_text(encoding="utf8").splitlines() if x and not x.startswith("===")]
    else:
        lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, True))
    starts = [i for i, x in enumerate(lines) if x.startswith(act["first"])]
    if len(starts) != 1:
        raise SystemExit(f"{act['slug']}: {len(starts)} lines start {act['first']!r}")
    lines = lines[starts[0]:]
    lines = lines[:next(i for i, x in enumerate(lines) if x.startswith(act["last"]))]
    out: list[str] = []
    for line in lines:   # lines the page breaks inside a sentence
        if any(line.startswith(b) for b in act["joins"]):
            out[-1] += " " + line
        else:
            out.append(line)
    if len(lines) - len(out) != len(act["joins"]):
        raise SystemExit(f"{act['slug']}: {len(lines) - len(out)} lines joined")
    first = next(i for i, x in enumerate(out) if re.fullmatch(r"Član(ak)? 1\.", x))
    title = next(i for i, x in enumerate(out) if x in ("PRAVILNIK", "UREDBU"))
    act["preamble"] = " ".join(out[:title])
    out = out[first:]
    act["start"], act["end"] = out[0], None   # already cut
    return out, []


def fix(act: dict, articles: list[dict]) -> list[str]:
    for a in articles:
        if a["article"] == "čl. 20" and act["slug"] == SERVICE:   # "(1)" … "(4)" are items of the sentence above them
            a["paragraphs"] = ["\n".join(a["paragraphs"])]
    articles.insert(0, {"article": "preambula", "paragraphs": [act["preamble"]]})
    return []


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("acts", nargs="*", metavar="ACT", choices=[*ACTS, []], help=", ".join(ACTS) + " (default: all)")
    parser.add_argument("--offline", action="store_true", help="read raw/ instead of downloading")
    args = parser.parse_args()
    for key in args.acts or ACTS:
        act = {**ACTS[key], "jurisdiction": "fbih", "rank": "bylaw", "fix": fix, "read": lambda a, _: read(a, args.offline)}
        procurement.folder(act).mkdir(parents=True, exist_ok=True)
        procurement.build_act(act, True)   # read() has downloaded the amending acts too
        path = procurement.folder(act) / "meta.json"
        meta = json.loads(path.read_text(encoding="utf8"))
        if meta["articles"] != act["count"]:
            raise SystemExit(f"{key}: {meta['articles']} articles")
        if act.get("by_position"):
            meta["paragraphs_by_position"] = True
            path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
