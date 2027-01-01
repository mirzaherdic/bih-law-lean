"""The sources and acts of hbz_education_bylaws.py (MH-3196)."""
PAGE = "https://www.vladahbz.com/ministarstvo-znanosti-prosvjete-kulture-i-sporta/propisi-ministarstva/"
# the key is the issue, with a word where one issue printed several of the acts; "pages": the PDF pages of a whole issue
FILES = {
    "3/22 standardi": {"url": "https://www.vladahbz.com/sadrzaj/slike/objave/2022/06/PRAVILNIK-O-STANDARDIMA-I-NORMATIVIMA-TE-NACINU-I-POSTUPKU-ZA-UTVRDIVANJE-UVJETA-KOJE-MORA-ISPUNJAVATI-ORGANIZATOR-OBRAZOVANJA-ODRASLIH-ZA-IZVODENJE-PROGRAMA-OBRAZOVANJA-ODRASLIH.pdf",
        "date": "2022-02-28", "sha256": "54c47257bdae3a78e052e2929f308bfe4acb9802682a5645b59d4a485b75b661",
        "dated_by": "the running header, 'Broj 3' and '28. veljače 2022.'"},
    "3/22 evidencije": {"url": "https://www.vladahbz.com/sadrzaj/slike/objave/2022/06/PRAVILNIK-O-SADRZAJU-I-NACINU-VODENJA-EVIDENCIJE-O-ORGANIZATORIMA-OBRAZOVANJA-ODRASLIH-PROGRAMIMA-POLAZNICIMA-DJELATNICIMA-TE-EVIDENCIJE-O-DRUGIM-PODACIMA-VAZNIM-ZA-PRACENE-STANJA-O-RAZVOJU-DJELATNO.pdf",
        "date": "2022-02-28", "sha256": "28d26a0523e48f1cd6c73d36277d7559c135074f5441f78284bdb73b126a0c2a",
        "dated_by": "the running header, 'Broj 3' and '28. veljače 2022.'"},
    "3/22 trajanje": {"url": "https://www.vladahbz.com/sadrzaj/slike/objave/2022/06/Pravilnik-o-trajanju-izvodenja-programa-za-obrazovanje-odraslih.pdf",
        "date": "2022-02-28", "sha256": "b6956b9ec8ba3795f5ce480e260cd5567f6036acb8e677badeb045bfb30d60bf",
        "dated_by": "the running header, 'Broj 3' and '28. veljače 2022.'"},
    "3/22 isprave": {"url": "https://www.vladahbz.com/sadrzaj/slike/objave/2022/06/PRAVILNIK-O-NAZIVU-SADRZAJU-I-OBLIKU-JAVNIH-ISPRAVA-IZ-PODRUCJA-OBRAZOVANJA-ODRASLIH.pdf",
        "date": "2022-02-28", "sha256": "adbac47926876f199ae6608a8e04836c6bff9cf6309c5c665894a59616e9acb4",
        "dated_by": "the running header, 'Broj 3' and '28. veljače 2022.'"},
    "4/22": {"url": "https://www.vladahbz.com/sadrzaj/slike/objave/2022/06/Pravilnik-o-sadrzaju-i-postupku-izdavanja-javnih-isprava-u-obrazovanju-odraslih.pdf",
        "date": "2022-04-29", "sha256": "aa8a30adea93322ca4b8cbbb3b4fb7da6095272c21e1e440141c036f110844bd",
        "dated_by": "the running header, 'Broj 4' and '29. travnja 2022.'"},
    "2/13": {"url": "https://www.vladahbz.com/sadrzaj/dokumenti/ministarstvo-znanosti-prosvjete-kulture-i-sporta/2021/Pravilnik%20o%20postupku%20akreditacije%20visoko%C5%A1kolskih%20ustanova%20i%20studijskih%20program.pdf",
        "date": "2013-03-11", "sha256": "a0fb6c04041b7124a4079e59885887d561eb92c639e785fda53f4e9d19776187",
        "dated_by": "the running header, 'Broj 2' and '11. ožujka 2013.'"},
    "1/10": {"url": "https://www.vladahbz.com/sadrzaj/dokumenti/ministarstvo-znanosti-prosvjete-kulture-i-sporta/2021/Pravilnik%20o%20formi%20i%20sadr%C5%BEaju%20diplome%20i%20dodatka%20diplome.pdf",
        "date": "2010-02-02", "sha256": "f29a70859a2f02ce6f4b62e5c6770e693a0a2237275a1b98202b99e44af5a0a1",
        "dated_by": "the running header, 'Broj 1' and '2. veljače 2010.'"},
    "5/09": {"url": "https://www.vladahbz.com/sadrzaj/dokumenti/ministarstvo-znanosti-prosvjete-kulture-i-sporta/2021/Pravilnik%20o%20visini%20naknade%20za%20tro%C5%A1kove%20postupka%20nostrifikacije%20i%20ekvivalencije%20stranih%20obrazovnih%20isprava%20.pdf",
        "date": "2009-06-29", "sha256": "c516fb6180b0ff2464b81e321b569e4aeea68239f9e1d3f462825a19aaaddccb",
        "dated_by": "the running header, 'Broj 5' and '29. lipnja 2009.'"},
    "5/10 vrtić": {"url": "https://www.vladahbz.com/sadrzaj/dokumenti/ministarstvo-znanosti-prosvjete-kulture-i-sporta/2021/Pravilnik%20o%20na%C4%8Dinu%20i%20uvjetima%20polaganja%20stru%C4%8Dnog%20ispita%20odgojitelja%20i%20stru%C4%8Dnih%20suradnika%20u%20dje%C4%8Dejem%20vrti%C4%87u.pdf",
        "date": "2010-06-18", "sha256": "56cf7fc57f19c252284abd51b96ed06a754ff18c0449de38c104ed7b55f8dad1",
        "dated_by": "the running header, 'Broj 5' and '18. lipnja 2010.'"},
    "5/10 dopunsko": {"url": "https://www.vladahbz.com/sadrzaj/dokumenti/ministarstvo-znanosti-prosvjete-kulture-i-sporta/2021/Pravilnik%20o%20polaganju%20ispita%20uposlenika%20u%20osnovnim%20i%20srednjim%20%C5%A1kolama%20za%20stjecanje%20dopunskog%20pedago%C5%A1ko%20%E2%80%93%20psiholo%C5%A1kog%20obrazovanja%20.pdf",
        "date": "2010-06-18", "sha256": "5fe742b64de47e3803ec9bc13436d5043436ee90e5b538372c5f8f0f2d307d20",
        "dated_by": "the running header, 'Broj 5' and '18. lipnja 2010.'"},
    "2/09": {"url": "https://www.vladahbz.com/sadrzaj/dokumenti/ministarstvo-znanosti-prosvjete-kulture-i-sporta/2021/Pravilnik%20o%20polaganju%20stru%C4%8Dnih%20ispita%20nastavnika%2C%20stru%C4%8Dnih%20suradnika%2C%20odgojitelja%20i%20suradnika%20u%20nastavi%20srednjih%20%C5%A1kola%20i%20domova%20u%C4%8Denika%2C%20te%20u%C4%8Ditelja%20i%20stru%C4%8Dnih%20suradnika%20u%20osnovnoj%20%C5%A1koli%20.pdf",
        "date": "2009-02-20", "sha256": "70d0a237c75299b4efb83ad0afc64b0f816cc7d44013cc9039415fd2a69e7d93",
        "dated_by": "the running header, 'Broj 2' and '20. veljače 2009.'"},
    "4/21": {"url": "https://www.vladahbz.com/sadrzaj/slike/objave/2022/05/Narodne-novine-broj-4.pdf",
        "date": "2021-05-20", "sha256": "7b27bfddffcd4941030583fe776f0c28af5efcfcf553a281dd024e951e5f3e67",
        "dated_by": "the running header, 'Broj 4' and '20. svibanj 2021.'", "pages": (40, 41)},
}
ACTS = {
    "pravilnik-o-standardima-i-normativima-za-organizatore-obrazovanja-odraslih": {
        "title": "Pravilnik o standardima i normativima, te načinu i postupku za utvrđivanje uvjeta koje mora ispunjavati organizator "
                 "obrazovanja odraslih za izvođenje programa obrazovanja odraslih",
        "base": "3/22 standardi", "title_end": "OBRAZOVANJA ODRASLIH", "expected": 35, "ligatures": True, "by_position": True},
    "pravilnik-o-evidencijama-u-obrazovanju-odraslih": {
        "title": "Pravilnik o sadržaju i načinu vođenja evidencije o organizatorima obrazovanja odraslih, programima, polaznicima, "
                 "djelatnicima te evidencije o drugim podacima važnim za praćene stanja o razvoju djelatnosti obrazovanja odraslih",
        "base": "3/22 evidencije", "title_end": "DJELATNOSTI OBRAZOVANJA ODRASLIH", "expected": 27, "ligatures": True,
        "lines": [("16", "način provjere stečenog")]},
    "pravilnik-o-trajanju-izvodjenja-programa-za-obrazovanje-odraslih": {
        "title": "Pravilnik o trajanju izvođenja programa za obrazovanje odraslih",
        "base": "3/22 trajanje", "title_end": "OBRAZOVANJE ODRASLIH", "expected": 9, "ligatures": True, "by_position": True,
        "joined": [("8", "Pravilnika prestaje važiti")]},
    "pravilnik-o-nazivu-sadrzaju-i-obliku-javnih-isprava-iz-podrucja-obrazovanja-odraslih": {
        "title": "Pravilnik o nazivu, sadržaju i obliku javnih isprava iz područja obrazovanja odraslih",
        "base": "3/22 isprave", "title_end": "ODRASLIH", "expected": 20, "ligatures": True,
        "joined": [("14", "HERCEGBOSANSKA ŽUPANIJA”")],
        "lines": [("10", "A1 (pri"), ("10", "A2 (osn"), ("10", "BI (pri"), ("10", "B2 (sam"), ("10", "Cl (nap"), ("10", "C2 (vrs")]},
    "pravilnik-o-sadrzaju-i-postupku-izdavanja-javnih-isprava-u-obrazovanju-odraslih": {
        "title": "Pravilnik o sadržaju i postupku izdavanja javnih isprava u obrazovanju odraslih",
        "base": "4/22", "title_end": "u obrazovanju odraslih", "expected": 17, "ligatures": True,
        "joined": [("3", "(1)")],
        "lines": [("8", "A1 (pri"), ("8", "A2 (osn"), ("8", "BI (pri"), ("8", "B2 (sam"), ("8", "Cl (nap"), ("8", "C2 (vrs")]},
    "pravilnik-o-postupku-akreditacije-visokoskolskih-ustanova-i-studijskih-programa": {
        "title": "Pravilnik o postupku akreditacije visokoškolskih ustanova i studijskih programa",
        "base": "2/13", "title_end": "va i studijskih programa", "expected": 25, "flush": True,
        "divisions": ["Bo-logna,", "ispošti-vao", "samoe-vaulacija", "samoevaula-cijskog", "aker-ditaciji"]},
    "pravilnik-o-formi-i-sadrzaju-diplome-i-dodatka-diplomi": {
        "title": "Pravilnik o formi i sadržaju diplome i dodatka diplomi",
        "base": "1/10", "title_end": "o formi i sadržaju diplome i dodatka diplomi", "expected": 13, "flush": True},
    "pravilnik-o-visini-naknade-za-troskove-postupka-nostrifikacije-i-ekvivalencije-stranih-obrazovnih-isprava": {
        "title": "Pravilnik o visini naknade za troškove postupka nostrifikacije i ekvivalencije stranih obrazovnih isprava",
        "base": "5/09", "title_end": "va", "expected": 6, "by_position": True,
        "amendments": {"4/21": {"title_end": "obrazovnih isprava"}}},
    "pravilnik-o-nacinu-i-uvjetima-polaganja-strucnog-ispita-odgojitelja-i-strucnih-suradnika-u-djecjem-vrticu": {
        "title": "Pravilnik o načinu i uvjetima polaganja stručnog ispita odgojitelja i stručnih suradnika u dječjem vrtiću",
        "base": "5/10 vrtić", "title_end": "ću", "expected": 27, "flush": True, "by_position": True,
        "open": [("3", "Vježbenički staž"), ("4", "Vježbenikom iz"), ("5", "Zadaća je"), ("13", "Pismena obavijest"),
                 ("21", "Iznos troškova")],
        "joined": [("23", "19. ovoga")], "split": [("7", "- planiranje,"), ("14", "- od 1. listopada")]},
    "pravilnik-o-polaganju-ispita-za-stjecanje-dopunskog-pedagosko-psiholoskog-obrazovanja": {
        "title": "Pravilnik o polaganju ispita uposlenika u osnovnim i srednjim školama za stjecanje dopunskog pedagoško-psihološkog "
                 "obrazovanja",
        "base": "5/10 dopunsko", "title_end": "ško-psihološkog obrazovanja", "expected": 7, "flush": True},
    "pravilnik-o-polaganju-strucnog-ispita-nastavnika-i-strucnih-suradnika-u-skolama": {
        "title": "Pravilnik o polaganju stručnog ispita nastavnika, stručnih suradnika, odgojitelja i suradnika u nastavi srednjih škola "
                 "i domova učenika te učitelja i stručnih suradnika u osnovnoj školi",
        "base": "2/09", "title_end": "OSNOVNOJ ŠKOLI", "expected": 38, "by_position": True,
        "joined": [("33", "29. ovoga")],
        "divisions": ["nenastav-nički"], "compounds": ["odgojno-obrazovnih", "psihološko-metodičko-didaktičku"]},
}
