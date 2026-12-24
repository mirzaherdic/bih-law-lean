#!/usr/bin/env python3
"""Ingests the FBiH Zakon o izvršenju krivičnih sankcija (Službene novine FBiH 44/98) as amended to 39/24 (MH-1310).

  python3 scripts/corpus/fbih_criminal_sanctions.py [--offline]

No official consolidated text was found. The text of 44/98 is the copy of the Kanton Sarajevo Ministry of Internal Affairs
(Internet Archive), which prints one paragraph per line and is followed by the High Representative's amending law 12/09; its
typing slips are settled by the Government's registers and the OHR's English text (SLIPS). amend.py applies the edits in
scripts/corpus/amendments/fbih-<slug>.json. The build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

GOVERNMENT = "https://fbihvlada.gov.ba/"
REGISTER = GOVERNMENT + "bosanski/zakoni/"
PARLIAMENT = "https://parlamentfbih.gov.ba/"
MINISTRY = ("https://web.archive.org/web/20240913005857id_/https://mup.ks.gov.ba/sites/mup.ks.gov.ba/files/2023-05/"
            "ziks_44-98.pdf")
OHR = "http://www.ohr.int/"

# Typing slips of the Ministry's copy: (as typed, as the Government's registers have it, how often).
SLIPS = [
    ("Članak 134.", "Član 134.", 1),
    ("V POSEBNE ODREDBE O SLUŽBI OSIGURANJA", "5. Posebne odredbe o službi osiguranja", 1),
    ("obrazovanju kantona na čijem", "obrazovanju kantona/županije na čijem", 1),
    ("osuđeni maloljetnički izdržavaju", "osuđeni maloljetnici izdržavaju", 1),
    ("zavod za maloljetniče,", "zavod za maloljetnice,", 1),
    ("Kao teza povreda", "Kao teška povreda", 1),
    ("shodno se primjenjuje na službenike", "shodno se primjenjuju na službenike", 1),
    ("Propisu o načinu vršenja", "Propise o načinu vršenja", 1),
    ("može trajati u duže", "može trajati i duže", 1),
    ("Stražar koji je, u smislu st. 1. i 2. ovog člana, privremeno", "Stražaru koji je, u smislu st. 1. i 2. ovog člana, privremeno", 1),
    ("Stražaru koji je, u smislu st. 1. i 2. ovog člana, upućen", "Stražar koji je, u smislu st. 1. i 2. ovog člana, upućen", 1),
    ("kada ocjeni da", "kada ocijeni da", 1),
    ("sadržaju zapinika", "sadržaju zapisnika", 1),
    ("odnosno radnih zadatka koji", "odnosno radnih zadataka koji", 1),
    ("pribavljeno miljenje", "pribavljeno mišljenje", 1),
    ("koji se zalazu na", "koji se zalažu na", 1),
    # a letter without its diacritic
    ("iz cl. ", "iz čl. ", 2), ("određene cl. ", "određene čl. ", 1),
    ("se pokaze pogodnijim", "se pokaže pogodnijim", 1), ("o trosku ustanove", "o trošku ustanove", 1),
    ("koji vaze za", "koji važe za", 2), ("iz koje se otpusta takva", "iz koje se otpušta takva", 1),
    ("bude pustena na", "bude puštena na", 1), ("ili teze bolesti", "ili teže bolesti", 1),
    ("člana uze porodice", "člana uže porodice", 1), ("članova uze porodice", "članova uže porodice", 1),
    ("člana. obuhvata", "člana obuhvata", 1),
    ("maloljetničkog zatvora za maloljetnike i Odjeljenjem za", "maloljetničkog zatvora za maloljetnice i Odjeljenjem za", 1),
    ("odgojno-popravni dom za maloljetnike, koji", "odgojno-popravni dom za maloljetnice, koji", 1),
    ("maloljetničkog zatvora za maloljetnike i odgojna", "maloljetničkog zatvora za maloljetnice i odgojna", 1),
    ("odgojno-popravni dom za maloljetnike, izvršavaće", "odgojno-popravni dom za maloljetnice, izvršavaće", 1),
]
JOINS = [("MALOLJETNIČKOG\nZATVORA", "MALOLJETNIČKOG ZATVORA"), ("NAKON IZDRŽANE\nKAZNE", "NAKON IZDRŽANE KAZNE"),
         ("odjeljenja iz čl.\n232. i 233.", "odjeljenja iz čl. 232. i 233.")]
SECURITY = "5. Posebne odredbe o službi osiguranja"
LETTERED = [("a. Zatvorska policija – straža", range(134, 144)),
            ("b. Upotreba sredstava prinude i druga ovlaštenja službenih osoba", range(144, 151))]


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    ends = [i for i, line in enumerate(lines) if line.startswith("Predsjedavajući Doma naroda")]
    if len(ends) != 1:
        raise SystemExit(f"signature line found {len(ends)} times")
    text = "\n".join(lines[:ends[0]])
    for old, new, count in SLIPS + [(old, new, 1) for old, new in JOINS]:
        if text.count(old) != count:
            raise SystemExit(f"{old!r} found {text.count(old)} times, expected {count}")
        text = text.replace(old, new)
    lines = text.split("\n")
    for title, _ in LETTERED:   # set by fix() as section titles
        lines.remove(title)
    return lines, [
        f"Typing slips of the Ministry's copy corrected to the words of the Government's registers ({len(SLIPS)}): "
        + "; ".join(f"{old!r} -> {new!r}" for old, new, _ in SLIPS) + ".",
        "Two titles and one sentence (čl. 235) the PDF breaks over a line joined.",
    ]


def fix(act: dict, articles: list[dict]) -> list[str]:
    by = {a["article"]: a for a in articles}
    for title, covered in LETTERED:
        for number in covered:
            a = by[f"čl. {number}"]
            if a["section"] != SECURITY:
                raise SystemExit(f"čl. {number}: section {a['section']!r}")
            a["section"] = f"{SECURITY} / {title}"
    return ["The sub-titles 'a.' and 'b.' under section 5 of part VIII are set as part of the section title of čl. 134-143 "
            "and 144-150."]


NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 44/98 (23. 11. 1998), as corrected by 42/99 "
    "(19. 10. 1999) and amended by 12/09 (25. 2. 2009, imposed by the High Representative's decision 25/09 of 20. 2. 2009), 42/11 "
    "(13. 7. 2011) and 39/24 (29. 5. 2024). Not an official consolidated text: none was found.",
    "Text of 44/98: the copy published by the Kanton Sarajevo Ministry of Internal Affairs (mup.ks.gov.ba), read from the Internet "
    "Archive's copy of 13. 9. 2024 because the Ministry's address answers 404; not a gazette page. It was compared word by word with "
    "the Government's register of laws: the Bosnian page (čl. 1-113, 152-239; that page repeats čl. 114-132 and lacks "
    "čl. 133-151) and the Croatian page (čl. 132-151). Beyond typing slips the texts agree.",
    "čl. 28 st. 4: the Bosnian copies (the Ministry's and the register's) have 'rješava sud', the Croatian register page 'rješava predsjednik "
    "suda' and the OHR's English text the president of the court. Correction 42/99 as translated does not touch it. The Bosnian text is kept.",
    "Correction 42/99: its Bosnian text was not found on an official site. The five changes are known from the OHR's English "
    "translation of the correction (čl. 29 st. 1, 3, 4; čl. 119 st. 3; čl. 176). Their wording here follows the unofficial "
    "Croatian consolidated text on the judiciary's portal (Kantonalni sud u Livnu), in Bosnian; it is not a quotation of 42/99.",
    "12/09 is printed in full after 44/98 in the Ministry's copy; it agrees word for word with the OHR's page. Its čl. 11 announces a new "
    "'stav (1)' of čl. 92 but prints it '(2)': numbered (1) here. The title of its čl. 12 names čl. 106, its text čl. 108. The typing "
    "slips 'odobiriti' and 'provratka' (čl. 90, 89a) and the missing full stop of čl. 90 st. 4 are kept.",
    "42/11: the Government's register page, with the paragraph breaks of the Parliament's PDF of the law as adopted (the page runs two "
    "paragraphs together in the new čl. 24, 113 and 114; the act's own references, čl. 24 st. 11 to 'st. 8. i 9.' and čl. 114 st. 4 "
    "to 'stava 3.', fit the PDF). Slips of the page corrected to the PDF: 'ozapočinjanju', 'seKomisiji', 'osu|enika'. Its čl. 1 gives the words to be added "
    "to čl. 1 without a comma, which is put in here. The new paragraphs of čl. 232 are printed with their numbers '1.', '4.', '7.', "
    "left out here as the act does not number paragraphs.",
    "Section titles after 42/11: it replaces čl. 108-118 one by one and leaves the titles '2. Otpuštanje osuđenih osoba' and '3. Pružanje "
    "pomoći osobi otpuštenoj sa izdržane kazne zatvora' standing over articles that now all concern conditional release.",
    "Paragraphs are not numbered in 44/98 and are cited by position; each entry is one paragraph. Paragraphs added by 12/09 and 39/24 keep the "
    "numbers they are printed with.",
    "The act lists of Službene novine FBiH 1996-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match SANKCIJ, read "
    "2026-12-24, MH-1310) show 42/99, 42/11 and 39/24 and no law replacing this one. The list of 12/09 does not name the amending law; the "
    "OHR and the later acts do. Issues whose page lists no act and whose PDF was not conclusive are not covered: 2012/072, 2018/090, "
    "2019/059, 061, 2022/004, 005. The website of the FBiH Constitutional Court was not searched for judgments on this law.",
]

ACT = {
    "jurisdiction": "fbih",
    "slug": "zakon-o-izvrsenju-krivicnih-sankcija-u-federaciji-bosne-i-hercegovine",
    "title": "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
    "gazette": "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24",
    "url": MINISTRY,
    "published": {"issue": "44/98", "date": "1998-11-23",
                  "source": "act list of Službene novine FBiH 44/98 on sluzbenilist.ba (gazette_toc.py, MH-1310)"},
    "consolidated": False,
    "reader": "fbih_register",
    "read": read,
    "start": "I OSNOVNE ODREDBE",
    "layout": {"line_paragraphs": True},
    "fix": fix,
    "amendments": [
        {"act": "42/99", "file": "42-99-hr.pdf",
         "url": "https://portalfo2.pravosudje.ba/vstvfo-api/vijest/download/103591"},
        {"act": "12/09", "file": "12-09.pdf", "url": MINISTRY,
         "start": "O IZMJENAMA I DOPUNAMA ZAKONA", "end": "Ovaj Zakon stupa"},
        {"act": "42/11", "file": "42-11.html", "url": REGISTER + "2011/zakoni/10bos.html"},
        {"act": "39/24", "file": "39-24.html",
         "url": GOVERNMENT + "bs/zakon-o-izmjeni-i-dopuni-zakona-o-izvrsenju-krivicnih-sankcija-u-federaciji-bosne-i-hercegovine"},
    ],
    "also": [
        REGISTER + "1998/zakoni/58%20zak%20b%20izvrsenje%20kaznenih%20sankcija.htm",
        REGISTER + "1998/zakoni/58%20zak%20h%20izvrsenje%20kaznenih%20sankcija.htm",
        OHR + "odluka-kojom-se-donosi-zakon-o-izmjenama-i-dopunama-zakona-o-izvrsenju-krivicnih-sankcija-u-federaciji-bosne-i-"
        "hercegovine-2/",
        PARLIAMENT + "dom_naroda/bos/parlament/propisi/usvojeni_p/Zakon%20o%20izmjenama%20i%20dopunama%20zakona%20o%20izvrsenju"
        "%20krivicnih%20sankcija.pdf",
    ],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True   # unnumbered paragraphs cited by position, one entry each (scripts/lint/run.py)
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
