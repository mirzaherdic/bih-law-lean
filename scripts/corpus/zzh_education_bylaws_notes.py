"""Titles, places and notes of the ŽZH school, adult, higher and vocational education rulebooks (MH-3189); read by zzh_education_bylaws.py.

ACTS: slug -> title, issues (the first is the base text), pages (printed pages, one entry per issue), cut (item number, page of the
file) or transcript (name in transcribed/), last (number of the last article), missing (numbers the source skips), divisions (division
titles the recipe cannot tell by their form), joined and starts (line openings that continue the line before, or start a line of their own), inner_hyphens (see the notes of 25/25), fixes (source, text kept)."""

GAZETTE = "Narodne novine Županije Zapadnohercegovačke"
MINISTRY = "https://mozkszzh.gov.ba/wp-content/uploads/"
ISSUES = {  # date of the masthead, SHA-256 of the archive's file (None: no issue file, see SCANS)
    "14/09": ("2009-08-28", "3fa37a54ea8ccaea10953b51c74cc9f3de358955906508fa1478d71ad628fe9f"),
    "15/12": ("2012-09-14", "2c6576d49a3cf7941266b74c9eed4f5b6751c1545822181b831a86061fb954f3"),
    "2/13": ("2013-01-31", "e544b9fad448e0c9cb2b1fdd9ce4bd5c1dee049ea07e038ae6a181159d137ca9"),
    "6/13": ("2013-04-04", "52cbadc4a4b21a85a358de95b1226fa4af6a30b0e6c5f21582efe0e61d9fa87e"),
    "10/14": ("2014-05-14", "24b90d0364f15008cdb2fdca1c7e69431a4547744c89848e314c597517253afd"),
    "23/17": ("2017-12-12", "55dbf31e39feedbd76ce465d8fa2750dcaa890e13640b90a6909c41192c38123"),
    "1/18": ("2018-01-18", "c771d518a4fd381009c534792d0cda5f13530cd7b0df01adef7e47747fe07794"),
    "12/18": ("2018-06-18", "bb89f0bf599d6a2a0fdd54cd92848b3f4f6a89569a3aab84d2f576bbaa4cd0d9"),
    "4/20": ("2020-02-24", "ada0e096173c0168082a339f22259c5595cb02de5c77d9635642d91881ebb98b"),
    "23/20": ("2020-09-18", "5e2234a16ff36482e1c2bac43677a778a6835996d14b755df0f96c6b49468a0c"),
    "15/24": ("2024-07-08", "e7c056c436884e7553cf3795e79a2b5e6080dd0c9683b9d7fb854da5212bc24b"),
    "25/25": ("2025-11-28", "49d17dec27ebf7e3096152786361ccd985d7e06758a6916a6fd3ec133ed646de"),
    "12/26": ("2026-05-28", None),
    "15/26": ("2026-07-01", None),
}
WEEKLY = "pravilnik-o-tjednim-poslovima-nastavnika-strucnih-suradnika-strukovnih-ucitelja-i-suradnika-u-nastavi-u-srednjoj-skoli"
SCANS = {  # the Ministry's files of pages of the issue: path under MINISTRY, SHA-256
    "12/26": ("2026/08/Pravilnik-o-provedbi-prakticne-nastave.pdf",
              "a3348fc10039efc20029a284008e32b3b09f9230a4c37f97e12da94dbb3f0346"),
    f"12/26 {WEEKLY}": ("2026/08/Pravilnik-o-izmjenama-i-dopunama-Pravilnika-o-tjednim-poslovima-nastavnika-strucnih-suradnika"
                        "-strukovnih-ucitelja-i-suradnika.pdf", "c62ac9f48a7ee3da7b4418efa84609993f024af89ae51d5e181eb4c47aeaeb41"),
    "15/26": ("2026/09/Pravilnik-o-programu-obuke-mentora.pdf", "165547bac0bd4f0b236e97a8131265dfd4c301201cbee7cfa965dcb421ac44ab"),
}
NO_LATER = ("No later amendment found: not in the yearly indexes up to 2015, the contents of the issues 1/16 to 27/25 or the Ministry's files (read on "
            "2027-01-01). Issues of 2026 need a subscription and were not seen.")
TRACED = ("The issue needs a subscription; the Ministry posts these pages as a file whose letters are drawn outlines without a text layer. "
          "The text is a transcription read by eye from renderings (scripts/corpus/transcribed/), not a machine reading.")


def notes(*first: str, later: str = NO_LATER) -> list[str]:
    return [*first, later]


ACTS = {
    "pravilnik-o-tjednim-poslovima-ucitelja-i-strucnih-suradnika-u-osnovnoj-skoli": {
        "title": "Pravilnik o tjednim poslovima učitelja i stručnih suradnika te načinu utvrđivanja broja izvršitelja na tim poslovima u osnovnoj školi",
        "issues": ["4/20"], "pages": ["179-184 (item 130)"], "cut": ("130", 15), "last": 29, "joined": ("- tri sata",),
        "notes": notes("Broj: 07-06-02-01-4/20 of 21. 2. 2020. In force on the eighth day after publication. Repeals the rulebook of 16/07 (čl. 28)."),
    },
    "pravilnik-o-djelokrugu-rada-tajnika-i-pomocnim-poslovima-u-osnovnoj-skoli": {
        "title": "Pravilnik o djelokrugu rada tajnika te administrativno-tehničkim i pomoćnim poslovima koji se obavljaju u osnovnoj školi",
        "issues": ["4/20"], "pages": ["185-186 (item 131)"], "cut": ("131", 21), "last": 13,
        "notes": notes("Broj: 07-06-02-02-4/20 of 21. 2. 2020. In force on the eighth day after publication.",
                       "As printed: čl. 4 st. (2) e) opens a bracket that it does not close ('(u daljnjem tekstu: Ministarstvo')."),
    },
    WEEKLY: {
        "title": "Pravilnik o tjednim poslovima nastavnika, stručnih suradnika, strukovnih učitelja i suradnika u nastavi te načinu utvrđivanja "
                 "broja izvršitelja na tim poslovima u srednjoj školi",
        "issues": ["23/20", "12/26"], "pages": ["615-621 (item 393)", "771-773 (item 471)"], "cut": ("393", 55), "last": 26,
        "edits": "pravilnik-o-izmjenama-tjedni-poslovi-srednja-skola-12-26",
        "notes": notes("Base text: Broj 07-06-02-13-4/20 of 9. 9. 2020; repeals the rulebook of 16/07. Amended by 12/26 of 28. 5. 2026 (Broj: "
                       "07-06-02-22-11/26; in force on the day after publication): čl. 10 and 16 replaced, čl. 11 st. (4) and čl. 13 st. (3) added.",
                       "12/26: " + TRACED, "As printed in 12/26: the text added to čl. 11 has no closing quotation mark."),
    },
    "pravilnik-o-djelokrugu-rada-tajnika-i-pomocnim-poslovima-u-srednjoj-skoli": {
        "title": "Pravilnik o djelokrugu rada tajnika te administrativno-tehničkim i pomoćnim poslovima koji se obavljaju u srednjoj školi",
        "issues": ["23/20"], "pages": ["621-623 (item 394)"], "cut": ("394", 61), "last": 13,
        "notes": notes("Broj: 07-06-02-15-4/20. In force on the eighth day after publication."),
    },
    "pravilnik-o-registru-osnovnih-skola": {
        "title": "Pravilnik o postupku utvrđivanja uvjeta, sadržaju i načinu vođenja registra osnovnih škola",
        "issues": ["12/18"], "pages": ["879-881 (item 240)"], "cut": ("240", 35), "last": 14,
        "notes": notes("Broj: 07-06-02-03-4/18 of 14. 6. 2018. Repeals the rulebook of 10/13.", "The form of the register (p. 881) is not reproduced."),
    },
    "pravilnik-o-registru-srednjih-skola": {
        "title": "Pravilnik o postupku utvrđivanja uvjeta, sadržaju i načinu vođenja registra srednjih škola",
        "issues": ["12/18"], "pages": ["882-884 (item 241)"], "cut": ("241", 38), "last": 14,
        "notes": notes("Broj: 07-06-02-02-4/18 of 14. 6. 2018. Repeals the rulebook of 10/13.", "The form of the register (p. 884) is not reproduced."),
    },
    "pravilnik-o-obveznim-udzbenicima-i-pripadajucim-dopunskim-nastavnim-sredstvima": {
        "title": "Pravilnik o obveznim udžbenicima i pripadajućim dopunskim nastavnim sredstvima",
        "issues": ["12/18"], "pages": ["885-886 (item 242)"], "cut": ("242", 41), "last": 7,
        "notes": notes("Broj: 07-06-02-01-4/18 of 14. 6. 2018. Applies from the school year 2018/2019 and replaces the rulebook of 14/15 (čl. 6, 7)."),
    },
    "pravilnik-o-standardima-i-normativima-za-izvodjenje-programa-obrazovanja-odraslih": {
        "title": "Pravilnik o standardima i normativima, odnosno uvjetima za izvođenje programa obrazovanja odraslih",
        "issues": ["1/18"], "pages": ["37-40 (item 26)"], "cut": ("26", 37), "last": 22,
        "fixes": (("prostora,pet", "prostora, pet"), ("suvjetima za", "s uvjetima za"), ("poslove.Poslove", "poslove. Poslove"),
                  ("potrebnojrazini", "potrebnoj razini"), ("specijalizaciju,osposobljavanje", "specijalizaciju, osposobljavanje"),
                  ("regulirajutu", "reguliraju tu"), ("srednjoškolskoobrazovanje", "srednjoškolsko obrazovanje"), ("provode seza", "provode se za"),
                  ("najviše35polaznika", "najviše 35 polaznika"), ("progra maministarimenujerješenjem", "programa ministar imenuje rješenjem")),
        "notes": notes("Words that the issue sets without a space between them are separated.",
                       "Broj: 07-10-474-4/17 of 13. 11. 2017. In force on the eighth day after publication."),
    },
    "pravilnik-o-uvjetima-upisa-nacinu-izvodjenja-i-zavrsavanja-programa-obrazovanja-odraslih": {
        "title": "Pravilnik o uvjetima upisa u programe obrazovanja odraslih, načinu izvođenja programa obrazovanja odraslih i načinu završavanja "
                 "obrazovanja odraslih",
        "issues": ["23/17"], "pages": ["1186-1187 (item 547)"], "cut": ("547", 18), "last": 13,
        "fixes": (("osobe,u skladu", "osobe, u skladu"), ("i)ovog", "i) ovog"), ("dokumentaciju,u", "dokumentaciju, u")),
        "notes": notes("Words that the issue sets without a space between them are separated.", "As printed: 'Zapadnogercegovačke' in čl. 13.",
                       "Broj: 07-10-476-4/17 of 13. 11. 2017."),
    },
    "pravilnik-o-registru-ustanova-za-obrazovanje-odraslih": {
        "title": "Pravilnik o postupku utvrđivanja uvjeta, sadržaju i načinu vođenja, upisu, te brisanju iz registra institucija/ustanova za obrazovanje odraslih",
        "issues": ["23/17"], "pages": ["1188-1194 (item 548)"], "cut": ("548", 20), "last": 10,
        "starts": ("„Bosna i Hercegovina", "Federacija Bosne i Hercegovine", "Županija Zapadnohercegovačka", "Registar institucija/"),
        "fixes": (("srpnjaza", "srpnja za"), ("odraslihje", "odraslih je"), ("provodise", "provodi se"), ("zahtjevu,na", "zahtjevu, na"),
                  ("Podacio pravnom", "Podaci o pravnom"), ("podacio instituciji", "podaci o instituciji"), ("upisujenaziv", "upisuje naziv"),
                  ("“upisuje", "“ upisuje"), ("olovkomni", "olovkom ni"), ("crtom,crvenom", "crtom, crvenom"), ("olovkom,te", "olovkom, te"),
                  ("novinamaŽupanije", "novinama Županije")),
        "notes": notes("Words that the issue sets without a space between them are separated.",
                       "Broj: 07-10-475-4/17 of 13. 11. 2017.", "The forms (pp. 1190-1194) are not reproduced."),
    },
    "pravilnik-o-registru-visokoskolskih-ustanova": {
        "title": "Pravilnik o postupku utvrđivanja uvjeta, sadržaju i načinu vođenja registra visokoškolskih ustanova",
        "issues": ["15/12"], "pages": ["376-379 (item 291)"], "cut": ("291", 12), "last": 16,
        "divisions": ("I. Opća odredba", "II. Postupak utvrđivanja uvjeta", "III. Upis u Registar i brisanje iz Registra", "IV. Prijelazne i završne odredbe"),
        "notes": notes("Broj: 07-01-535-2/12 of 13. 9. 2012. Repeals the rulebook of 6/2001.", "The form of the register (p. 379) is not reproduced.",
                       "As printed: 'iz članka 5 ovog ovoga pravilnika' in čl. 4 st. (2)."),
    },
    "pravilnik-o-postupku-akreditacije-visokoskolskih-ustanova-i-studijskih-programa": {
        "title": "Pravilnik o postupku akreditacije visokoškolskih ustanova i studijskih programa",
        "issues": ["2/13"], "pages": ["32-36 (item 26)"], "cut": ("26", 8), "last": 25,
        "notes": notes("Broj: 07-01-26-2/13 of 31. 1. 2013. In force on the eighth day after publication.",
                       "As printed: čl. 22 cites čl. 21 and 22 as the grounds for ending an accreditation; the provisions that allow it are "
                       "čl. 20 st. (4) and čl. 21 st. (3). 'Zapandohercegovačka' and 'akerditaciji' are the issue's misprints."),
    },
    "pravilnik-o-naknadi-troskova-postupka-osnivanja-visokoskolskih-ustanova": {
        "title": "Pravilnik o naknadi troškova postupka osnivanja visokoškolskih ustanova",
        "issues": ["6/13"], "pages": ["202-203 (item 91)"], "cut": ("91", 38), "last": 7,
        "notes": notes("Broj: 07-01-339/13 of 26. 3. 2013. In force on the day it was adopted (čl. 7), before its publication on 4. 4. 2013.",
                       "As printed: 'visokoškolskoh', 'povjerenstavo', 'obrzovanja'."),
    },
    "pravilnik-o-sastavu-i-radu-povjerenstva-maticara": {
        "title": "Pravilnik o sastavu i radu povjerenstva matičara",
        "issues": ["10/14"], "pages": ["692-693 (item 150)"], "cut": ("150", 16), "last": 12,
        "notes": notes("Broj: 07-01-485/14 of 8. 5. 2014. Based on čl. 17 st. (3) of the canton's law on higher education (10/09)."),
    },
    "pravilnik-o-formi-i-sadrzaju-diplome-i-dodatka-diplomi": {
        "title": "Pravilnik o formi i sadržaju diplome i dodatka diplomi",
        "issues": ["14/09"], "pages": ["1160-1166 (item 411)"], "cut": ("411", 68), "last": 14, "starts": ("Naziv zvanja (puni", "Status (vrsta"),
        "notes": notes("Broj: 07-10-201/09 of 7. 8. 2009.", "Forms 1 to 4 (pp. 1163-1166), which čl. 11 makes part of the act, are not reproduced.",
                       "As printed: čl. 12 calls the act 'privremeni pravilnik'."),
    },
    "pravilnik-o-zupanijskim-strucnim-aktivima": {
        "title": "Pravilnik o djelokrugu rada, načinu formiranja i opisu poslova županijskih stručnih aktiva",
        "issues": ["15/24"], "pages": ["610-612 (item 482)"], "cut": ("482", 18), "last": 9,
        "notes": notes("Broj: 07-06-02-10-8/24 of 24. 6. 2024."),
    },
    "pravilnik-o-savjetodavnom-vijecu-za-srednje-strukovno-obrazovanje-i-obuku": {
        "title": "Pravilnik o djelokrugu rada i poslovima općinskog/gradskog savjetodavnog vijeća za srednje strukovno obrazovanje i obuku",
        "issues": ["25/25"], "pages": ["2091-2094 (item 751)"], "cut": ("751", 15), "last": 21, "missing": (4, 6), "inner_hyphens": ("tehničko-tehnološkim", "administrativno-financijskim"),
        "notes": notes("Broj: 07-06-02-26-2/25 of 20. 11. 2025.",
                       "As printed: the act has no čl. 4 and no čl. 6; the numbering goes from 3 to 5 and from 5 to 7.",
                       "The issue prints hyphens of an earlier line setting inside words ('savjeto-davnog'); they are removed.",
                       "The application form (p. 2094) is not reproduced."),
    },
    "pravilnik-o-provedbi-prakticne-nastave": {
        "title": "Pravilnik o provedbi praktične nastave",
        "issues": ["12/26"], "pages": ["749-770 (item 470)"], "transcript": "pravilnik-o-provedbi-prakticne-nastave-12-26", "last": 29,
        "notes": notes("Broj: 07-06-02-18-2/26 of 18. 5. 2026; published 28. 5. 2026.", TRACED,
                       "The model contracts and forms (pp. 756-770) are not reproduced."),
    },
    "pravilnik-o-programu-obuke-mentora": {
        "title": "Pravilnik o programu obuke mentora",
        "issues": ["15/26"], "pages": ["946-949 (item 570)"], "transcript": "pravilnik-o-programu-obuke-mentora-15-26", "last": 20,
        "notes": notes("Broj: 07-06-02-25-2/26 of 9. 6. 2026; published 1. 7. 2026.", TRACED, "The form of the certificate (p. 949) is not reproduced."),
    },
}
