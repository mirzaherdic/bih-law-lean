#!/usr/bin/env python3
"""Ingests the RS Zakon o uređenju prostora i građenju and the Zakon o legalizaciji bespravno izgrađenih objekata (MH-490,
a gap found by MH-483: the RS Zakon o poljoprivrednom zemljištu makes the change of purpose of agricultural land depend on
the one and cites the legalisation regulation).

  python3 scripts/corpus/rs_spatial_planning.py [--offline] [--compare]

No official consolidated text exists (the gazette's e-RP database is paid), so the act is built as the other RS laws are,
by rs_education.build: the National Assembly's adopted Latin text of 40/13 (narodnaskupstinars.net, a legacy .doc in a
ZIP) is split, its numbered section titles (lost with the .doc's list numbering) are put back from the gazette page
(SECTIONS), it is compared word by word and again with case and punctuation (strict) with the gazette page of 40/13 and
put in the gazette's wording (GAZETTE_40_13), written in Cyrillic (option "cyrillic", MH-413) and compared with the page
read in Cyrillic; then the amending laws 106/15 and 84/19, the correction 3/16 and the decisions U-82/13 (2/15) and
U-3/16 (104/18) of the Constitutional Court of RS are applied by amend.py from
scripts/corpus/amendments/rs-zakon-o-uredjenju-prostora-i-gradjenju.json (Cyrillic; every text it puts in is found letter
for letter in the Assembly's Cyrillic adopted text of its law, or in the published correction).

The page of 40/13: the Ministry for Spatial Planning, Civil Engineering and Ecology of RS posted the law as the gazette
typeset it (two columns, the gazette's hyphenation, 'с.р.' under the signature; without the running headers and page
numbers), read from the Wayback Machine (vladars.net does not answer from the runner). Its text layer marks every
hyphenation point with a space ("syllable_spaces"). The same Ministry posted the correction 3/16 and the Cyrillic adopted
texts of 106/15 and 84/19 (not gazette pages; the Assembly's own Cyrillic files are used instead).

  zakon-o-uredjenju-prostora-i-gradjenju   Zakon o uređenju prostora i građenju 40/13, 2/15 (U-82/13), 106/15,
                                           3/16 (ispravka), 104/18 (U-3/16), 84/19.
  zakon-o-legalizaciji-bespravno-izgradjenih-objekata
                                           Zakon o legalizaciji bespravno izgrađenih objekata 62/18, 93/22 (the
                                           Assembly's Latin text checked against the Ministry's Cyrillic copy of the
                                           law as adopted, "base_copy"; no gazette page of either law was found).

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's Latin text and the gazette page of 40/13.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
WAYBACK = "https://web.archive.org/web/"
MGR = "/sr-SP-Cyrl/Vlada/Ministarstva/mgr/Documents/"
# Закон о уређењу простора и грађењу_005673978.pdf (capture of 28 May 2015)
PAGE_40_13 = (WAYBACK + "20150528203918id_/http://www.vladars.net:80" + MGR + "%D0%97%D0%B0%D0%BA%D0%BE%D0%BD%20%D0%BE%20"
              "%D1%83%D1%80%D0%B5%D1%92%D0%B5%D1%9A%D1%83%20%D0%BF%D1%80%D0%BE%D1%81%D1%82%D0%BE%D1%80%D0%B0%20%D0%B8%20"
              "%D0%B3%D1%80%D0%B0%D1%92%D0%B5%D1%9A%D1%83_005673978.pdf")
# Исправка Закона о измјенама и допунама Закона о уређењу простора и грађењу_334317133.pdf (capture of 19 August 2019)
PAGE_3_16 = (WAYBACK + "20190819013636id_/http://www.vladars.net:80" + MGR + "%D0%98%D1%81%D0%BF%D1%80%D0%B0%D0%B2%D0%BA%D0%B0"
             "%20%D0%97%D0%B0%D0%BA%D0%BE%D0%BD%D0%B0%20%D0%BE%20%D0%B8%D0%B7%D0%BC%D1%98%D0%B5%D0%BD%D0%B0%D0%BC%D0%B0%20"
             "%D0%B8%20%D0%B4%D0%BE%D0%BF%D1%83%D0%BD%D0%B0%D0%BC%D0%B0%20%D0%97%D0%B0%D0%BA%D0%BE%D0%BD%D0%B0%20%D0%BE%20"
             "%D1%83%D1%80%D0%B5%D1%92%D0%B5%D1%9A%D1%83%20%D0%BF%D1%80%D0%BE%D1%81%D1%82%D0%BE%D1%80%D0%B0%20%D0%B8%20"
             "%D0%B3%D1%80%D0%B0%D1%92%D0%B5%D1%9A%D1%83_334317133.pdf")
CONSTITUTIONAL_COURT = "https://www.ustavnisud.org/database/pdf/"

# The numbered section titles of the gazette page, Latin (the .doc keeps their numbers as Word list numbering, which its
# text does not hold, and prints the titles as lines above the articles): (first article, section path). A title holds
# for the articles after it up to the next title or the end of the chapter; a sub-title ("1.1. …") follows its section
# after " / ".
SECTIONS = [
    ("čl. 10", "1. Sistem prostornog planiranja"),
    ("čl. 11", "1. Sistem prostornog planiranja / 1.1. Principi prostornog planiranja, prostorno i plansko uređenje"),
    ("čl. 15", "1. Sistem prostornog planiranja / 1.2. Urbano područje, uže urbano područje, područje posebne namjene i "
               "naselja privremenog karaktera"),
    ("čl. 20", "1. Sistem prostornog planiranja / 1.3. Površine i koridori rezervisani za budući razvoj, zaštitni "
               "infrastrukturni pojasevi i zaštitne zone"),
    ("čl. 22", "2. Organizacija sistema prostornog planiranja i nadležnost"),
    ("čl. 25", "3. Dokumenti prostornog uređenja / 3.1. Vrste dokumenata prostornog uređenja i dokumenti prostornog "
               "uređenja čije donošenje je obavezno"),
    ("čl. 27", "3. Dokumenti prostornog uređenja / 3.2. Obaveze učesnika prilikom izrade dokumenata prostornog uređenja i "
               "međusobna usaglašenost dokumenata prostornog uređenja"),
    ("čl. 29", "3. Dokumenti prostornog uređenja / 3.3. Prostorni plan Republike Srpske i Prostorni plan područja posebne "
               "namjene Republike Srpske"),
    ("čl. 31", "3. Dokumenti prostornog uređenja / 3.4. Prostorni plan jedinice lokalne samouprave, Zajednički prostorni "
               "plan za dvije ili više jedinica lokalne samouprave i Urbanistički plan"),
    ("čl. 34", "3. Dokumenti prostornog uređenja / 3.5. Sprovedbeni dokumenti prostornog uređenja"),
    ("čl. 38", "4. Priprema, izrada i donošenje dokumenata prostornog uređenja / 4.1. Nadležnost za donošenje dokumenata "
               "prostornog uređenja, finansiranje izrade i donošenje odluke o pristupanju izradi dokumenta prostornog "
               "uređenja"),
    ("čl. 41", "4. Priprema, izrada i donošenje dokumenata prostornog uređenja / 4.2. Nosilac pripreme dokumenata "
               "prostornog uređenja i savjet plana"),
    ("čl. 44", "4. Priprema, izrada i donošenje dokumenata prostornog uređenja / 4.3. Nosilac izrade dokumenata prostornog "
               "uređenja, izbor nosioca izrade i njegove obaveze"),
    ("čl. 47", "4. Priprema, izrada i donošenje dokumenata prostornog uređenja / 4.4. Nacrt i prijedlog dokumenta "
               "prostornog uređenja"),
    ("čl. 51", "4. Priprema, izrada i donošenje dokumenata prostornog uređenja / 4.5. Skraćeni postupak donošenja "
               "dokumenta prostornog uređenja, revizija, izmjene ili dopune dokumenata prostornog uređenja"),
    ("čl. 53", "5. Vođenje jedinstvenog prostorno-informacionog sistema / 5.1. Uspostavljanje i održavanje jedinstvenog "
               "prostorno-informacionog sistema i dokumenti za praćenje stanja u prostoru"),
    ("čl. 55", "5. Vođenje jedinstvenog prostorno-informacionog sistema / 5.2. Nadležnost za vođenje jedinstvenih "
               "evidencija o prostoru"),
    ("čl. 59", "6. Lokacijski uslovi"),
    ("čl. 60", "6. Lokacijski uslovi / 6.1. Osnovi za izdavanje lokacijskih uslova i nadležnost za izdavanje lokacijskih "
               "uslova"),
    ("čl. 61", "6. Lokacijski uslovi / 6.2. Zahtjev za izdavanje lokacijskih uslova i sadržaj"),
    ("čl. 63", "6. Lokacijski uslovi / 6.3. Urbanističko-tehnički uslovi"),
    ("čl. 64", "6. Lokacijski uslovi / 6.4. Rok za izdavanje lokacijskih uslova"),
    ("čl. 65", "6. Lokacijski uslovi / 6.5. Izdavanje lokacijskih uslova za privremene objekte"),
    ("čl. 67", "1. Gradsko građevinsko zemljište i odluka o uređenju prostora i gradskom građevinskom zemljištu"),
    ("čl. 71", "2. Uređenje i finansiranje gradskog građevinskog zemljišta"),
    ("čl. 73", "3. Renta i naknada za troškove uređenja gradskog građevinskog zemljišta"),
    ("čl. 74", "3. Renta i naknada za troškove uređenja gradskog građevinskog zemljišta / 3.1. Rješenje o visini naknade za "
               "uređenje gradskog građevinskog zemljišta i rente"),
    ("čl. 76", "3. Renta i naknada za troškove uređenja gradskog građevinskog zemljišta / 3.2. Naknada za troškove "
               "uređenja gradskog građevinskog zemljišta"),
    ("čl. 78", "3. Renta i naknada za troškove uređenja gradskog građevinskog zemljišta / 3.3. Opremanje neizgrađenog i "
               "neopremljenog građevinskog zemljišta"),
    ("čl. 79", "3. Renta i naknada za troškove uređenja gradskog građevinskog zemljišta / 3.4. Naknada za dogradnju i "
               "nadogradnju postojećih objekata"),
    ("čl. 80", "3. Renta i naknada za troškove uređenja gradskog građevinskog zemljišta / 3.5. Naknada za rentu"),
    ("čl. 83", "4. Ostalo građevinsko zemljište i urbano formiranje građevinskih parcela"),
    ("čl. 86", "1. Karakteristike objekata"),
    ("čl. 90", "1. Karakteristike objekata / 1.1. Energetske karakteristike zgrade"),
    ("čl. 91", "1. Karakteristike objekata / 1.2. Energetski pregled zgrade"),
    ("čl. 94", "1. Karakteristike objekata / 1.3. Energetski certifikat"),
    ("čl. 96", "1. Karakteristike objekata / 1.4. Zgrade za koje nije obavezna primjena mjera energetske efikasnosti"),
    ("čl. 97", "2. Tehnička dokumentacija"),
    ("čl. 99", "2. Tehnička dokumentacija / 2.1. Idejni i glavni projekat"),
    ("čl. 103", "2. Tehnička dokumentacija / 2.2. Izvedbeni projekat i projekat izvedenog stanja"),
    ("čl. 105", "2. Tehnička dokumentacija / 2.3. Ovjera projektne dokumentacije"),
    ("čl. 106", "2. Tehnička dokumentacija / 2.4. Dokumentacija kontrole kvaliteta i uputstva za održavanje i korišćenje "
                "opreme"),
    ("čl. 108", "3. Učesnici u građenju"),
    ("čl. 110", "3. Učesnici u građenju / 3.1. Izrada tehničke dokumentacije"),
    ("čl. 112", "3. Učesnici u građenju / 3.2. Revizija i nostrifikacija tehničke dokumentacije"),
    ("čl. 116", "3. Učesnici u građenju / 3.3. Građenje objekta"),
    ("čl. 118", "3. Učesnici u građenju / 3.4. Nadzor nad građenjem objekata"),
    ("čl. 120", "3. Učesnici u građenju / 3.5. Izdavanje i oduzimanje licence izdate fizičkim i pravnim licima"),
    ("čl. 124", "4. Građevinska dozvola"),
    ("čl. 125", "4. Građevinska dozvola / 4.1. Radovi za koje nije potrebna građevinska dozvola"),
    ("čl. 127", "4. Građevinska dozvola / 4.2. Nadležnost za izdavanje građevinske dozvole i dokumentacija koja se prilaže "
                "uz zahtjev za građevinsku dozvolu"),
    ("čl. 131", "4. Građevinska dozvola / 4.3. Rok za izdavanje građevinske dozvole, postupak izdavanja i sadržaj"),
    ("čl. 133", "4. Građevinska dozvola / 4.4. Izdavanje građevinske dozvole za pripremne radove za složene objekte"),
    ("čl. 134", "4. Građevinska dozvola / 4.5. Privremeni i montažni objekti"),
    ("čl. 135", "4. Građevinska dozvola / 4.6. Izmjena, dopuna i rok važenja građevinske dozvole"),
    ("čl. 137", "4. Građevinska dozvola / 4.7. Priprema gradilišta, iskolčavanje objekta i prijava gradilišta"),
    ("čl. 140", "5. Upotrebna dozvola za objekat / 5.1. Tehnički pregled objekta i zahtjev za izdavanje upotrebne dozvole"),
    ("čl. 142", "5. Upotrebna dozvola za objekat / 5.2. Komisija za tehnički pregled objekta i dokumentacija za tehnički "
                "pregled"),
    ("čl. 144", "5. Upotrebna dozvola za objekat / 5.3. Rok za obavljanje tehničkog pregleda i zapisnik o obavljenom "
                "tehničkom pregledu"),
    ("čl. 146", "5. Upotrebna dozvola za objekat / 5.4. Izdavanje upotrebne dozvole i probni rad objekta"),
    ("čl. 148", "6. Upotreba, održavanje i uklanjanje objekta"),
    ("čl. 151", "1. Postupak legalizacije / 1.1. Pojam legalizacije i podnošenje zahtjeva za legalizaciju"),
    ("čl. 154", "1. Postupak legalizacije / 1.2. Objekti za koje se ne može izdati naknadna građevinska dozvola"),
    ("čl. 155", "1. Postupak legalizacije / 1.3. Dokumentacija potrebna za legalizaciju završenog objekta"),
    ("čl. 157", "1. Postupak legalizacije / 1.4. Rješenje o naknadnom izdavanju građevinske dozvole nezavršenih objekata"),
    ("čl. 159", "1. Postupak legalizacije / 1.5. Naknadno izdavanje građevinske dozvole za objekte javne infrastrukture"),
    ("čl. 160", "2. Naknade u postupku legalizacije"),
    ("čl. 161", "2. Naknade u postupku legalizacije / 2.1. Umanjenje naknade za legalizaciju"),
    ("čl. 164", "2. Naknade u postupku legalizacije / 2.2. Način plaćanja naknade za legalizaciju"),
    ("čl. 166", "3. Privremeno zadržavanje bespravno izgrađenih objekata"),
]

# Division titles as the .doc types them -> as the gazette prints them (without the dash, which the Cyrillic text writes
# back, rs_education.cyrillic_part)
PARTS = {"VII INŽENjERSKA KOMORA republike srpske": "VII INŽENjERSKA KOMORA REPUBLIKE SRPSKE",
         "VIII  KAZNENE ODREDBE": "VIII KAZNENE ODREDBE",
         "IX  PRELAZNE I ZAVRŠNE ODREDBE": "IX PRELAZNE I ZAVRŠNE ODREDBE"}


def article_number(ident: str) -> tuple[int, str]:
    m = re.match(r"^čl\. (\d+)([a-z]?)$", ident)
    return int(m.group(1)), m.group(2)


def fix(act: dict, articles: list[dict]) -> list[str]:
    """The .doc prints the section titles without their numbers, as lines above the articles, which the splitter reads
    as the articles' own titles ('heading', title_above) or, where it finds a number, as sections: both are dropped and
    the sections of SECTIONS set (the act's articles have no titles of their own on the gazette page)."""
    starts = dict(SECTIONS)
    part, section = None, None
    for a in articles:
        a.pop("heading", None)
        a.pop("section", None)
        if a.get("part") in PARTS:
            a["part"] = PARTS[a["part"]]
        if a.get("part") != part:
            part, section = a.get("part"), None
        section = starts.pop(a["article"], section)
        if section:
            a["section"] = section
    if starts:
        raise SystemExit(f"{act['slug']}: sections not placed: {sorted(starts)}")
    return ["The numbered section titles ('1. Sistem prostornog planiranja', '1.1. Principi …') are taken from the gazette "
            "page: the adopted .doc keeps their numbers as Word list numbering, which its text does not hold, and prints "
            "the titles as lines above the articles (rs_spatial_planning.py, SECTIONS). A sub-title is recorded after its "
            "section, joined by ' / '. The articles have no titles of their own."]


GAZETTE_40_13 = [
    ("čl. 1", "zakonom uređuje se", "zakonom uređuju se"),
    ("čl. 31", "m) druge neophodne elemente.", "m) drugi neophodni elementi."),
    ("čl. 33", "potrebe i ciljeve razvoja", "potrebe i ciljevi razvoja"),
    ("čl. 35", "Regulacioni plan se donosi", "Regulacioni plan donosi se"),
    ("čl. 37", "Plan parcelacije se radi", "Plan parcelacije radi se"),
    ("čl. 37", "svaka parcela se planira", "svaka parcela planira se"),
    ("čl. 44", "za koju se izdaje licenca", "za koje se izdaje licenca"),
    ("čl. 53", "kojim se propisuje sadržaj i nosioci", "kojim se propisuju sadržaj i nosioci"),
    ("čl. 55", "priprema dokumentacionu osnovu", "priprema dokumentacioni osnov"),
    ("čl. 87", "njegovog staratelja", "njegovog staraoca"),
    ("čl. 101", "kao što su: osnove,", "kao što su: osnov,"),
    ("čl. 116", "opremljenost i\ng)", "opremljenost;\ng)"),
    ("čl. 126", "Za objekte iz stava 7. i 8.", "Za objekte iz st. 7. i 8."),
    ("čl. 161", "vlasniku individualno stambenog", "vlasniku individualnog stambenog"),
    ("čl. 171", "osiguranja bezbijednosti", "osiguranja bezbjednosti"),
    ("čl. 190", "rok važenja dokumenta se može produžiti", "rok važenja dokumenta može se produžiti"),
]

# Words the Cyrillic edition prints in Latin letters: the units
LATIN_WORDS = ("m²", "m³", "kW", "kV", "kg", "ECTS", "I", "II", "III", "V", "X")

# Units the page prints in the other script than the rest of the act (article, as written in Cyrillic, as printed,
# count): 'm' in Latin letters in six places (in twelve others the page prints 'м'), 'кW' and 'hа' with one Cyrillic and
# one Latin letter, and one 'м²' in Cyrillic (in the 23 others the page prints 'm²')
SCRIPT_FIXES = [
    ("čl. 2", "1,5 м ", "1,5 m ", 1), ("čl. 2", "1,8 м;", "1,8 m;", 1), ("čl. 37", "60 м ", "60 m ", 1),
    ("čl. 60", "250 kW", "250 кW", 1), ("čl. 60", " ха,", " hа,", 2), ("čl. 60", "50 ха ", "50 hа ", 1), ("čl. 60", "30 м ", "30 m ", 1),
    ("čl. 60", "50 м ", "50 m ", 1), ("čl. 148", "50 м,", "50 m,", 1), ("čl. 149", "400 m²", "400 м²", 1),
]

# The same for the strict comparison (case and the marks . , ; : ( ) /): the gazette's semicolons at the ends of list
# items, commas, 'izvještaja' and 'Statuta', and the dot leaders of čl. 80 st. 3 (as many dots as the page prints)
GAZETTE_40_13_STRICT = [
    ("čl. 2", "i učestalosti, imaju", "i učestalosti imaju"),
    ("čl. 2", "nadzide potkrovlja,\nb", "nadzide potkrovlja;\nb"),
    ("čl. 2", "tehnologije građenja,\nv", "tehnologije građenja;\nv"),
    ("čl. 2", "za građenje,\ng", "za građenje;\ng"),
    ("čl. 2", "8 m,\nd", "8 m;\nd"),
    ("čl. 2", "i osvjetljenje,\nđ", "i osvjetljenje;\nđ"),
    ("čl. 2", ") rehabilitaciju koja", ") rehabilitaciju, koja"),
    ("čl. 2", "to moguće,\ne", "to moguće;\ne"),
    ("čl. 2", "ili funkcija,\nž", "ili funkcija;\nž"),
    ("čl. 2", "energetske karakteristike a", "energetske karakteristike, a"),
    ("čl. 2", "za energijom koja", "za energijom, koja"),
    ("čl. 2", "u blizini,\nz", "u blizini;\nz"),
    ("čl. 2", "građevinska dozvola,\ni", "građevinska dozvola;\ni"),
    ("čl. 2", "nadzemne etaže,\nj", "nadzemne etaže;\nj"),
    ("čl. 2", "nadzemne etaže,\nk", "nadzemne etaže;\nk"),
    ("čl. 2", "gradi objekat,\nl", "gradi objekat;\nl"),
    ("čl. 2", "ovih poslova,\nlj", "ovih poslova;\nlj"),
    ("čl. 2", "posjeduje licencu,\nm", "posjeduje licencu;\nm"),
    ("čl. 2", "i slično,\nn", "i slično;\nn"),
    ("čl. 2", "organa uprave,\nnj", "organa uprave;\nnj"),
    ("čl. 2", "građevinskih objekata,\no", "građevinskih objekata;\no"),
    ("čl. 2", "glavnih objekata,\np", "glavnih objekata;\np"),
    ("čl. 2", "i okolnosti,\nr", "i okolnosti;\nr"),
    ("čl. 2", "tehničke dokumentacije,\ns", "tehničke dokumentacije;\ns"),
    ("čl. 2", "tehničku dokumentaciju,\nt", "tehničku dokumentaciju;\nt"),
    ("čl. 2", "prije oštećenja,\nć", "prije oštećenja;\nć"),
    ("čl. 2", "tehničke dokumentacije,\nu", "tehničke dokumentacije;\nu"),
    ("čl. 2", "istorijska dobra,\nf", "istorijska dobra;\nf"),
    ("čl. 2", "njihovu kombinaciju,\nh", "njihovu kombinaciju;\nh"),
    ("čl. 2", "sprovedbenim planom,\nc", "sprovedbenim planom;\nc"),
    ("čl. 2", "sljemena),\nč", "sljemena);\nč"),
    ("čl. 4", "direktnom uzroku,\nb", "direktnom uzroku;\nb"),
    ("čl. 4", "spasilačkih ekipa,\nv", "spasilačkih ekipa;\nv"),
    ("čl. 4", "ili susjeda,\ng", "ili susjeda;\ng"),
    ("čl. 4", "dijelovima objekta,\nd", "dijelovima objekta;\nd"),
    ("čl. 4", "životnu sredinu koja", "životnu sredinu, koja"),
    ("čl. 8", "prijedlog komisije koja", "prijedlog komisije, koja"),
    ("čl. 11", "integralnog planiranja koje", "integralnog planiranja, koje"),
    ("čl. 15", "usmjeravanja građenja, prostornim", "usmjeravanja građenja prostornim"),
    ("čl. 25", "nosioca pripreme, može", "nosioca pripreme može"),
    ("čl. 26", "javne infrastrukture,\nb", "javne infrastrukture;\nb"),
    ("čl. 27", "prostornog uređenja, nosilac", "prostornog uređenja nosilac"),
    ("čl. 27", "nosiocu pripreme koji", "nosiocu pripreme, koji"),
    ("čl. 30", "brzi razvoj, uspostavlja", "brzi razvoj uspostavlja"),
    ("čl. 37", "sve karte, propisane", "sve karte propisane"),
    ("čl. 41", "Republike Srpske, nosilac", "Republike Srpske nosilac"),
    ("čl. 44", "strateških dokumenata prostornog uređenja ministar izdaje pravnom licu koje:\na) je upisano u sudski registar,", "strateških dokumenata prostornog uređenja ministar izdaje pravnom licu koje:\na) je upisano u sudski registar;"),
    ("čl. 44", "inženjera arhitekture od", "inženjera arhitekture, od"),
    ("čl. 44", "sprovedbenih dokumenata prostornog uređenja ministar izdaje pravnom licu koje:\na) je upisano u sudski registar,", "sprovedbenih dokumenata prostornog uređenja ministar izdaje pravnom licu koje:\na) je upisano u sudski registar;"),
    ("čl. 46", "stručnoj raspravi kojoj", "stručnoj raspravi, kojoj"),
    ("čl. 47", "prostornog uređenja, obavijesti", "prostornog uređenja obavijesti"),
    ("čl. 47", "nosiocu pripreme koji", "nosiocu pripreme, koji"),
    ("čl. 48", "održavanja rasprave kojoj", "održavanja rasprave, kojoj"),
    ("čl. 49", "ovog člana, mogu", "ovog člana mogu"),
    ("čl. 49", "ovog člana odlukom", "ovog člana, odlukom"),
    ("čl. 50", "ovog zakona, nosilac", "ovog zakona nosilac"),
    ("čl. 51", ") Izuzetno za", ") Izuzetno, za"),
    ("čl. 54", "jedinstvena evidencija koja", "jedinstvena evidencija, koja"),
    ("čl. 55", "izradu dvogodišnjeg Izvještaja o", "izradu dvogodišnjeg izvještaja o"),
    ("čl. 75", "građevinska dozvola, dok", "građevinska dozvola dok"),
    ("čl. 87", "tjelesnim sposobnostima, odgovoran", "tjelesnim sposobnostima odgovoran"),
    ("čl. 94", "energetski pregled, Fondu", "energetski pregled Fondu"),
    ("čl. 96", "u godini i", "u godini, i"),
    ("čl. 102", "drugih zemalja mora", "drugih zemalja, mora"),
    ("čl. 105", "list nacrta, moraju", "list nacrta moraju"),
    ("čl. 110", "licu koje:\na) je upisano u sudski registar,", "licu koje:\na) je upisano u sudski registar;"),
    ("čl. 112", "sudski registar,\nb", "sudski registar;\nb"),
    ("čl. 116", "licu koje:\na) je upisano u sudski registar,", "licu koje:\na) je upisano u sudski registar;"),
    ("čl. 116", "objekta te vrste i namjene,\nv) ima odgovarajuću", "objekta te vrste i namjene;\nv) ima odgovarajuću"),
    ("čl. 139", "izvođenje radova tako", "izvođenje radova, tako"),
    ("čl. 142", "tehničke dokumentacije, ili", "tehničke dokumentacije ili"),
    ("čl. 156", "izgrađenog objekta izrađenog", "izgrađenog objekta, izrađenog"),
    ("čl. 159", "odgovarajuće dokumentacije, može", "odgovarajuće dokumentacije može"),
    ("čl. 171", "osnovu njega, nadležni", "osnovu njega nadležni"),
    ("čl. 171", "njeno pribavljanje koji", "njeno pribavljanje, koji"),
    ("čl. 173", "predviđene odredbama statuta,", "predviđene odredbama Statuta,"),
    ("čl. 173", "zakonom i statutom Komore", "zakonom i Statutom Komore"),
    ("čl. 195", "88),\ni", "88)\ni"),
    ("čl. 80", "samouprave " + "." * 59 + "Kr = 1,00,", "samouprave" + "" + "." * 55 + "Kr = 1,00,"),
    ("čl. 80", "samouprave " + "." * 45 + "Kr = 0,90,", "samouprave" + "" + "." * 55 + "Kr = 0,90,"),
    ("čl. 80", "samouprave " + "." * 55 + "Kr = 0,80,", "samouprave" + "" + "." * 55 + "Kr = 0,80,"),
    ("čl. 80", "samouprave " + "." * 39 + "Kr = 0,65.", "samouprave" + " " + "." * 54 + "Kr = 0,65."),
]

NOTES = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text is "
    "the Zakon o uređenju prostora i građenju adopted by the National Assembly of Republika Srpska on 25 April 2013 (Broj: "
    "01-696/13) and published in Službeni glasnik Republike Srpske 40/13 (16 May 2013 by the gazette's act list), in force "
    "on the eighth day after publication (čl. 199); on its entry into force the earlier Zakon o uređenju prostora i "
    "građenju (55/10) and the Zakon o građevinskom zemljištu (112/06), except its čl. 44, ceased to be valid (čl. 198). It is "
    "put in the gazette's wording (below) and has the amending laws, the correction and the decisions of the "
    "Constitutional Court of RS listed below applied by hand (MH-490), edit by edit as recorded in "
    "scripts/corpus/amendments/rs-zakon-o-uredjenju-prostora-i-gradjenju.json and rebuilt by "
    "scripts/corpus/rs_spatial_planning.py.",
    "Sources. The words of 40/13 are the National Assembly's adopted Latin text (narodnaskupstinars.net, law page 'Zakon o "
    "uređenju prostora i građenju', gazette 40/13, dated 25.04.2013; a legacy .doc in 'Zakon_o_uredjenju_prostora_i_gradjenju."
    "zip'; the paragraph numbers '(1)' and item letters 'a)' are typed in the text, the numbers of the section titles are "
    "not), checked word by word against the gazette page and corrected to it. The page: the Ministry for Spatial Planning, "
    "Civil Engineering and Ecology of RS posted the law as the gazette typeset it, 45 pages in two columns with the "
    "gazette's hyphenation and 'с.р.' under the signature, but without the running headers and page numbers of the issue "
    "(vladars.net, mgr/Documents/'Закон о уређењу простора и грађењу_005673978.pdf', read from the Wayback Machine, capture "
    "of 28 May 2015, as vladars.net does not answer from the runner). Its text layer marks every hyphenation point with a "
    "space (pdf_text.py syllable_spaces). The Assembly's Cyrillic file of 40/13 (the /ci/ law page, "
    "'Zakon_o_uredjenju _prostora_i_gradjenju.zip') is the same text in Cyrillic; it was not needed.",
    "Checked against the page of 40/13, word by word and again keeping case and the marks . , ; : ( ) / (rs_education "
    "'strict'). The adopted text differs in these places, each corrected to the gazette's wording (GAZETTE_40_13 and "
    "GAZETTE_40_13_STRICT in rs_spatial_planning.py): 'uređuju se' for 'uređuje se' (čl. 1) and 'propisuju' (čl. 53 st. 3), "
    "'drugi neophodni elementi' (čl. 31), 'ciljevi' (čl. 33), the word order 'donosi se', 'radi se', 'planira se', 'može se' "
    "(čl. 35, 37, 190), 'za koje se izdaje' (čl. 44), 'dokumentacioni osnov' (čl. 55), 'staraoca' for 'staratelja' (čl. 87), "
    "'osnov' for 'osnove' (čl. 101), 'opremljenost;' for 'opremljenost i' (čl. 116 st. 2), 'st. 7. i 8.' (čl. 126), "
    "'individualnog stambenog' (čl. 161), 'bezbjednosti' for the adopted text's slip 'bezbijednosti' (čl. 171); 75 "
    "commas and semicolons, among them the semicolons that close the list items of čl. 2, 4, 26, 44, 110, 112 and 116; 'izvještaja' and "
    "'Statuta' (čl. 55, 173); and the dot leaders of čl. 80 st. 3, as many dots as the page prints. Over the whole text the "
    "page prints 'm²' and 'm³' for the adopted text's 'm2' and 'm3' (26 places) and quotes with “…” for „…“ (72 pairs). "
    "'python3 scripts/corpus/rs_spatial_planning.py --compare' prints every word difference.",
    "Amendments, the correction and the decisions, in the order applied (dates of publication from the act lists of "
    "Službeni glasnik Republike Srpske on online.slglasnik.org): decision U-82/13 of the Constitutional Court of RS (2/15, "
    "19 January 2015); Zakon o izmjenama i dopunama Zakona o uređenju prostora i građenju 106/15 (23 December 2015; adopted "
    "10 December 2015, Broj: 02/1-021-1562/15); Ispravka Zakona o izmjenama i dopunama Zakona o uređenju prostora i "
    "građenju 3/16 (20 January 2016; the Secretary General of the National Assembly, 18 January 2016, Broj: 02/2-50-1/15; "
    "the act list names it under the heading of the Državna regulatorna komisija za električnu energiju); decision U-3/16 of "
    "the Constitutional Court of RS (104/18, 13 November 2018); Zakon o izmjenama i dopunama Zakona o uređenju prostora i "
    "građenju 84/19 (10 October 2019; adopted 27 September 2019, Broj: 02/1-021-924/19). Each amending law is in force on "
    "the eighth day after publication (its last article); 84/19 cites the act as '40/13, 106/15 и 3/16', without the "
    "decisions.",
    "Sources of the amendments. No gazette page of 106/15 or 84/19 was found: the edits are taken from the National "
    "Assembly's Cyrillic adopted texts (the /ci/ law pages: 106/15 'Zakon_o_uredjenju_prostora_i_gradjenju_ci.zip', DOCX; "
    "84/19 'Zak o izmj i dop Zak o uredjenju prostora i gradjenju_ci.zip', legacy .doc), in the script of the gazette, and "
    "every text they insert is found there letter for letter ('cyrillic_text'); the Assembly's Latin files of the same "
    "laws were read and agree with them word for word (rs_education.law_differences). The Ministry's PDFs of 106/15 and 84/19 (mgr/Documents/, Wayback Machine) are "
    "Cyrillic copies of the adopted texts, not gazette pages, and were not used. The correction 3/16 is read from the "
    "Ministry's PDF of it ('Исправка Закона о измјенама и допунама Закона о уређењу простора и грађењу_334317133.pdf', "
    "capture of 19 August 2019), which prints its text with 'с.р.' under the signature.",
    "Decisions of the Constitutional Court of Republika Srpska (texts read on ustavnisud.org, /database/pdf/U-82_13.pdf "
    "and U-3_16.pdf; their gazette pages were not read). U-82/13 of 22 December 2014 (2/15): 'Utvrđuje se da čl. 161, 162, "
    "163. st. 1, 2, 3. i 5. i član 164. Zakona o uređenju prostora i građenju (\"Službeni glasnik Republike Srpske\" broj "
    "40/13) nisu u saglasnosti sa Ustavom Republike Srpske.' (the reductions of the legalisation fee); U-3/16 of 31 October "
    "2018 (104/18): 'Утврђује се да члан 160а Закона о уређењу простора и грађењу („Службени гласник Републике Српске“ бр. "
    "40/13, 106/15 и 3/16) није у сагласности са Уставом Републике Српске.' (the fixed legalisation fees of 106/15; the "
    "initiative on čl. 160б and 160в was not accepted). U-3/16 itself cites U-82/13 as published in 2/15. Under čl. 120 st. "
    "5 of the Constitution of Republika Srpska such a provision 'prestaje da važi danom objavljivanja odluke Ustavnog "
    "suda'. The annulled paragraphs are removed (edits named '2/15 (Ustavni sud RS U-82/13)' and '104/18 (Ustavni sud RS "
    "U-3/16)'); 106/15 čl. 14 then deleted čl. 161–164 (čl. 163 st. 4 had stayed) and 84/19 čl. 21 deleted čl. 160а with "
    "the whole chapter, so no annulled article stands without text and meta.json has no 'repealed'.",
    "How 106/15 and 3/16 were read. čl. 2 adds its words to čl. 59 st. 1 after 'докумената просторног уређења', the end of "
    "the paragraph; čl. 3 adds a comma and its words to čl. 75 st. 2 after 'до десет година', before the full stop; čl. 4 "
    "deletes čl. 84 and 85, čl. 14 čl. 161–164 (kept as '(брисано)'); čl. 5 inserts the words into čl. 125 st. 1 t. а) "
    "(the first 'индивидуалног стамбеног' of the paragraph); čl. 9 deletes the words at the end of čl. 151 st. 2 (the "
    "sentence now ends '… и слично).'); čl. 15 deletes čl. 165 st. 1, leaving st. '(2)'; čl. 18 replaces 'став 3.' by 'став "
    "4.' in čl. 174 st. 2 (the citation of čl. 172); čl. 20 deletes čl. 194 st. 1 t. в) with its 'и' and reletters the "
    "fourth item, which 40/13 prints 'б)', as 'в)'. The new čl. 166 st. 5 t. а) cited 'чланом 161.'; the correction 3/16 "
    "replaces it by 'чланом 160а' (without a full stop, as the correction writes it). The inserted texts write 'm2' as "
    "the adopted text does (all in čl. 160а–160в, later deleted).",
    "How 84/19 was read. čl. 1 inserts čl. 5а, 5б and 5в after čl. 5 (in chapter I, which has no sections). čl. 16 quotes "
    "the words it replaces in čl. 112 st. 3 t. а) as 'основним студијима првог циклуса који траје четири године …' where the "
    "act reads 'који трају': the act's words are replaced. čl. 20 deletes the 'и' at the end of čl. 128 st. 1 t. е), adds a "
    "full stop and deletes t. ж); in st. 2 it adds its words after 'обавеза', so the sentence reads '… ових обавеза као и "
    "доказе о плаћању других накнада или такси прописаних посебним законима, инвеститор је дужан …'. **čl. 21 deletes "
    "chapter V 'Легализација'** with its sections and sub-sections and čl. 151–168 (151а and 160а–160в included): the "
    "articles are kept as '(брисано)', without the chapter and section titles (amend.py delete_title); legalisation is "
    "governed since 2018 by the Zakon o legalizaciji bespravno izgrađenih objekata (62/18). čl. 22 and 23 number the "
    "existing text of čl. 171 and 177 '(1)' and add a st. 2; čl. 24 adds its words to čl. 180 st. 1 t. в) 'послије ријечи: "
    "„овог закона“ и запете', so the item now ends '… чланом 114а. овог закона' without a comma before t. г) (applied as "
    "written). čl. 12 and 15 renumber the paragraphs of čl. 91 and 110 as they say; čl. 29 inserts the items of čl. 194 st. "
    "1 and 5 and reletters the others. The new čl. 116 st. 6 writes 'm2' as the adopted text does. The Cyrillic adopted "
    "text types a Latin look-alike letter in 'носиoци' (čl. 5б st. 4) and in 'енергетскe' and 'прегледe' (čl. 91 st. 9), "
    "read as Cyrillic.",
    "No other amendment: the act lists of Službeni glasnik Republike Srpske 2013–2026 (gazette_toc.py --gazette rs --from "
    "2013 --to 2026 --match 'UREDJENJU PROSTORA' --match 'UREDENJU PROSTORA' --match LEGALIZACIJ --match BESPRAVNO, read "
    "2026-12-17, MH-490) list the law (40/13), the amending laws 106/15 and 84/19 and the correction 3/16, and no other act "
    "amending it (the other hits: the Government's Uredba on the legalisation fee 97/13 and its amendment 23/16, the "
    "Assembly's conclusion of 35/19 on the draft of 84/19, and the Zakon o legalizaciji bespravno izgrađenih objekata 62/18 "
    "and its amending law 93/22). Issues whose page lists no act and whose PDF was not conclusive are not covered: "
    "2014/039, 105; 2016/075, 099; 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104. The National Assembly's list "
    "(combine 'uređenju prostora') shows 40/13, 106/15 and 84/19 (and two laws amending the earlier Zakon o uređenju "
    "prostora). The lists name decisions of the Constitutional Court by number only ('Одлука број: У-…'); every decision "
    "they list in 2/15 and 104/18 was read (U-46/13, 57/13, 60/13, 66/13, 67/13, 82/13; U-3/16, 47/17, 62/17, 69/17, "
    "101/17, 104/17), and only U-82/13 and U-3/16 concern this law. A decision on the law in another issue would not be "
    "found this way.",
    "Kept as published: language ijekavian, with text inserted by the amending laws in their wording. Division titles "
    "are recorded as 'part' ('I - ОСНОВНЕ ОДРЕДБЕ' … 'IX - ПРЕЛАЗНЕ И ЗАВРШНЕ ОДРЕДБЕ'); čl. 174 st. 1 has no number, as "
    "on the page. The Roman numerals of the categories of war invalids and the degrees of protection ('I или II "
    "категорије', 'III до X') and the units 'm²', 'm³', 'kW', 'kV', 'kg' and the abbreviation 'ECTS' are set in Latin "
    "letters, as the page prints them; so is 'm' in six places (čl. 2, 37, 60, 148), where the page prints 'm' and not "
    "'м', while 'кW' (čl. 60) and 'hа' (čl. 60, three times) mix a Cyrillic and a Latin letter and 'м²' (čl. 149) is "
    "Cyrillic as printed (SCRIPT_FIXES). The page types a Latin look-alike letter inside 21 Cyrillic words ('употребa', "
    "'oвог', 'кoje', …) and as the words 'je', 'a' and 'e': read as the Cyrillic letters (gazette page option "
    "'lookalikes').",
    "Script: the act is recorded in Cyrillic, the script of its gazette page, with rs_education's option 'cyrillic' "
    "(MH-413): the Latin text, put in the gazette's wording, is written in Cyrillic (nj, lj, dž as њ, љ, џ), must give the "
    "Latin text back letter for letter, and must be the page of 40/13 read in Cyrillic word for word, untransliterated, "
    "keeping case, the marks . , ; : ( ) / and the quotation marks; every division and section title is printed on the "
    "page as recorded. The edit list is Cyrillic and is applied in Latin letters to the Latin text too; the two results "
    "agree letter for letter.",
]

ACTS = [
    {
        "slug": "zakon-o-uredjenju-prostora-i-gradjenju",
        "title": "Закон о уређењу простора и грађењу",
        "strict": True,
        "cyrillic": True,
        "gazette": "Službeni glasnik Republike Srpske 40/13, 2/15 (Odluka Ustavnog suda RS), 106/15, 3/16 (ispravka), "
                   "104/18 (Odluka Ustavnog suda RS), 84/19",
        "base": {"act": "40/13", "url": ASSEMBLY + "Zakon_o_uredjenju_prostora_i_gradjenju.zip",
                 "file": "Zakon_o_uredjenju_prostora_i_gradjenju.zip"},
        "title_above": True,
        # the gazette prints the units with a superscript ('m²', 'm³'), the adopted text 'm2', 'm3'
        "text_fixes_all": [("m2", "m²", 24), ("m3", "m³", 2),
                           # the page's quotation marks, “…” (the adopted text „…“)
                           ("“", "”", 72), ("„", "“", 72)],
        "script_fixes": SCRIPT_FIXES,
        "latin_words": LATIN_WORDS,
        "gazette_pages": {
            "40/13": {"url": PAGE_40_13, "file": "SG_40-13_MGR.pdf", "syllable_spaces": True, "lookalikes": True,
                      "start": "ЗАКОН\nО УРЕЂЕЊУ ПРОСТОРА И ГРАЂЕЊУ", "end": "Број: 01-696/13"},
            "3/16": {"url": PAGE_3_16, "file": "SG_3-16_ispravka_MGR.pdf",
                     "start": "Након сравњења", "end": "Број: 02/2-50-1/15"},
        },
        "amendments": [
            # the Assembly's Cyrillic adopted texts (the script of the gazette); no gazette page of 106/15 or 84/19 was found
            {"act": "106/15", "url": ASSEMBLY + "Zakon_o_uredjenju_prostora_i_gradjenju_ci.zip",
             "file": "Zakon_o_uredjenju_prostora_i_gradjenju_ci.zip", "end": "Број: 02/1-021-1562/15", "cyrillic_text": True},
            # the correction of the Secretary General of the National Assembly, as the Ministry posted it
            {"act": "3/16", "gazette_only": True},
            {"act": "84/19", "url": ASSEMBLY + "Zak%20o%20izmj%20i%20dop%20Zak%20o%20uredjenju%20prostora%20i%20gradjenju_ci.zip",
             "file": "Zak_o_izmj_i_dop_Zak_o_uredjenju_prostora_i_gradjenju_ci.zip", "end": "Број: 02/1-021-924/19",
             "cyrillic_text": True},
        ],
        "fix": fix,
        "corrections": [dict({"op": "replace", "article": a, "old": old, "new": new}, **({"field": f[0]} if f else {}))
                        for a, old, new, *f in GAZETTE_40_13 + GAZETTE_40_13_STRICT],
        "notes": NOTES,
        "published": {"issue": "40/13", "date": "2013-05-16",
                      "source": "act list of Službeni glasnik Republike Srpske 40/2013 on online.slglasnik.org (gazette_toc.py, "
                                "MH-490)"},
        "recipe": "rs_spatial_planning.py",
        "norms_partial": "čl. 1–85 extracted (MH-502); čl. 86–199 in the next part",
        "other_urls": [LIST + "zakon-o-uredjenju-prostora-i-gradjenju",
                       LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-uredjenju-prostora-i-gradjenju",
                       LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-uredjenju-prostora-i-gradjenju-0",
                       CONSTITUTIONAL_COURT + "U-82_13.pdf", CONSTITUTIONAL_COURT + "U-3_16.pdf"],
    },
]

# Закон о легализацији бесправно изграђених објеката_046787303.pdf (capture of 6 October 2022): the Ministry's Cyrillic copy
# of the law as adopted (19 articles, 'Број: 02/1-021-669/18', without 'с.р.'), not a gazette page
COPY_62_18 = (WAYBACK + "20221006015301id_/https://www.vladars.net" + MGR + "%D0%97%D0%B0%D0%BA%D0%BE%D0%BD%20%D0%BE%20"
              "%D0%BB%D0%B5%D0%B3%D0%B0%D0%BB%D0%B8%D0%B7%D0%B0%D1%86%D0%B8%D1%98%D0%B8%20%D0%B1%D0%B5%D1%81%D0%BF%D1%80%D0%B0"
              "%D0%B2%D0%BD%D0%BE%20%D0%B8%D0%B7%D0%B3%D1%80%D0%B0%D1%92%D0%B5%D0%BD%D0%B8%D1%85%20%D0%BE%D0%B1%D1%98%D0%B5"
              "%D0%BA%D0%B0%D1%82%D0%B0_046787303.pdf")

NOTES_LEGALISATION = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text is "
    "the Zakon o legalizaciji bespravno izgrađenih objekata adopted by the National Assembly of Republika Srpska on 21 June "
    "2018 (Broj: 02/1-021-669/18) and published in Službeni glasnik Republike Srpske 62/18 (10 July 2018 by the gazette's "
    "act list), in force on the eighth day after publication (čl. 19), with the amending law 93/22 applied by hand "
    "(MH-490), edit by edit as recorded in scripts/corpus/amendments/rs-zakon-o-legalizaciji-bespravno-izgradjenih-"
    "objekata.json and rebuilt by scripts/corpus/rs_spatial_planning.py. The law governs the legalisation of buildings begun "
    "or built without a building permit before it entered into force (čl. 1); on matters it does not regulate the Zakon o "
    "uređenju prostora i građenju applies, except its chapter V 'Legalizacija' (čl. 4), and proceedings on requests filed "
    "by 31 December 2016 end under that law unless this one is more favourable (čl. 18). 84/19 čl. 21 later deleted "
    "chapter V of the Zakon o uređenju prostora i građenju (corpus/rs/zakon-o-uredjenju-prostora-i-gradjenju).",
    "Sources. The words of 62/18 are the National Assembly's adopted Latin text (narodnaskupstinars.net, law page 'Zakon o "
    "legalizaciji bespravno izgradjenih objekata', gazette 62/18, dated 16.07.2018; a legacy .doc in 'Zakon o legal "
    "bespravno izgradjenih objekata_la.zip'). No gazette page of 62/18 was found: the text is checked against the "
    "Ministry for Spatial Planning, Civil Engineering and Ecology of RS's Cyrillic copy of the law as adopted (vladars.net, "
    "mgr/Documents/'Закон о легализацији бесправно изграђених објеката_046787303.pdf', 19 articles, 'Број: "
    "02/1-021-669/18' without 'с.р.'; read from the Wayback Machine, capture of 6 October 2022), word by word and again "
    "keeping case and the marks . , ; : ( ) /: the two agree, and the copy read in Cyrillic agrees with the Latin text "
    "written in Cyrillic word for word, keeping the quotation marks. The copy types a Latin look-alike letter in "
    "'управe' (čl. 10 st. 4) and the word 'a' (čl. 7), read as Cyrillic (option 'lookalikes').",
    "Amendment: Zakon o izmjenama i dopunama Zakona o legalizaciji bespravno izgrađenih objekata 93/22 (21 September 2022 "
    "by the act list; adopted 14 September 2022, Broj: 02/1-021-976/22), in force on the eighth day after publication "
    "(its čl. 5). No gazette page was found: the edits are taken from the Assembly's Cyrillic adopted text (the /ci/ law "
    "page, 'Zakona o izmj i dop Zakona o legalizaciji bespravno izgradjenih objekata, hp_ci.zip', legacy .doc), and every "
    "text they insert is found there letter for letter; the Assembly's Latin DOCX of 93/22 agrees with it word for word. "
    "How it was read: čl. 1 inserts čl. 1а (legalisation is a general interest of Republika Srpska); čl. 2 replaces čl. 8 "
    "(buildings built by the end of 1991 deemed legally built, and individual houses under 400 m2 built by 31 December "
    "2013 that appear on the digital orthophoto plans of 2012–2013; st. 8 frees their owners from the special fee for "
    "converting agricultural land 'u skladu sa uslovima propisanim Zakonom o poljoprivrednom zemljištu'); čl. 3 replaces "
    "čl. 12 st. 2; čl. 4 replaces čl. 16 st. 1, inserts st. 2 and renumbers st. 2 and 3 as 3 and 4.",
    "No other amendment: the act lists of Službeni glasnik Republike Srpske 2013–2026 (gazette_toc.py --gazette rs --match "
    "LEGALIZACIJ --match BESPRAVNO and the others named for the Zakon o uređenju prostora i građenju, read 2026-12-17, "
    "MH-490) list the law (62/18) and 93/22, and no other act amending it; the National Assembly's list (combine "
    "'legalizacij') shows the same two. The same issues are not covered (2014/039, 105; 2016/075, 099; 2018/055, 110; "
    "2020/113; 2021/003; 2022/116; 2024/074, 104). Decisions of the Constitutional Court of RS are listed by number only "
    "and were not searched for this law; 93/22 cites the law as '62/18' alone.",
    "Kept as published: language ijekavian; the copy's and the adopted text's slips 'ratni vojini invalidi' (čl. 12 st. 1 "
    "t. 3), 'za legalizaciji' (čl. 10 st. 4), 'Zakona o uređenju prostora i građenja' (čl. 13 st. 3), 'st 1.' (čl. 13 "
    "st. 4) and 'Naknade … uplaćuje se' (čl. 11 st. 6). The act has no divisions and its articles no titles; items are "
    "numbered '1)'.",
    "Script: the act is recorded in Cyrillic, as the gazette prints the laws of the National Assembly (the gazette page of "
    "62/18 was not read; the Ministry's copy is Cyrillic), with rs_education's option 'cyrillic' (MH-413): the Latin text "
    "is written in Cyrillic (nj, lj, dž as њ, љ, џ) and must give the Latin text back letter for letter. The Roman "
    "numerals ('I ili II kategorije', 'glavu V', 'I zoni') and 'm2' stay in Latin letters, as the copy prints them. The "
    "edit list is Cyrillic and is applied in Latin letters to the Latin text too; the two results agree letter for letter.",
]

LEGALISATION = {
    "slug": "zakon-o-legalizaciji-bespravno-izgradjenih-objekata",
    "title": "Закон о легализацији бесправно изграђених објеката",
    "strict": True,
    "cyrillic": True,
    "latin_words": ("I", "II", "III", "V", "X", "m2"),
    "base_copy": "the Ministry for Spatial Planning, Civil Engineering and Ecology of RS's Cyrillic copy of the law as adopted",
    "gazette": "Službeni glasnik Republike Srpske 62/18, 93/22",
    "base": {"act": "62/18", "url": ASSEMBLY + "Zakon%20o%20legal%20bespravno%20izgradjenih%20objekata_la.zip",
             "file": "Zakon_o_legal_bespravno_izgradjenih_objekata_la.zip"},
    "gazette_pages": {
        "62/18": {"url": COPY_62_18, "file": "MGR_62-18.pdf", "lookalikes": True,
                  "start": "ЗАКОН\nО ЛЕГАЛИЗАЦИЈИ БЕСПРАВНО ИЗГРАЂЕНИХ ОБЈЕКАТА", "end": "Број: 02/1-021-669/18"},
    },
    "amendments": [
        # the Assembly's Cyrillic adopted text; no gazette page of 93/22 was found
        {"act": "93/22", "url": ASSEMBLY + "Zakona%20o%20izmj%20i%20dop%20Zakona%20o%20legalizaciji%20bespravno%20izgradjenih"
                                           "%20objekata%2C%20hp_ci.zip",
         "file": "Zakona_o_izmj_i_dop_Zakona_o_legalizaciji_bespravno_izgradjenih_objekata_hp_ci.zip",
         "end": "Број: 02/1-021-976/22", "cyrillic_text": True},
    ],
    "corrections": [],
    "notes": NOTES_LEGALISATION,
    "published": {"issue": "62/18", "date": "2018-07-10",
                  "source": "act list of Službeni glasnik Republike Srpske 62/2018 on online.slglasnik.org (gazette_toc.py, "
                            "MH-490)"},
    "recipe": "rs_spatial_planning.py",
    "other_urls": [LIST + "zakon-o-legalizaciji-bespravno-izgradjenih-objekata",
                   LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-legalizaciji-bespravno-izgradjenih-objekata",
                   ASSEMBLY + "lat%20Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20legalizaciji%20bespravno%20izgradjenih%20objekata_la.zip"],
}
ACTS.append(LEGALISATION)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the gazette page of 40/13")
    args = parser.parse_args()
    for act in ACTS:
        rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
