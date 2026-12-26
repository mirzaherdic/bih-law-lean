"""Notes of the FBiH law on the federal ministries (fbih_ministries.py, MH-2184): meta.json `notes` and `repealed`."""

OHR = ("https://www.ohr.int/odluka-kojom-se-proglasava-zakon-o-ministarstvima-federacije-i-drugim-tijelima-federalne-"
       "uprave-2/")
JUDGMENT = "http://web.archive.org/web/2020id_/http://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=86"
FUZIP = ("https://fuzip.gov.ba/wp-content/uploads/2022/10/Zakon_o_federalnim_ministarstvima_i_drugim_tijelima_federalne_uprave_"
         "sl_novine_fbih_broj_58_2002_19_2003_38_2005_2_2006_8_2006_61_2006_80_2010_odluka_us_48_2011.pdf")

REPEALED = {"čl. 5": {"by": "2/06 čl. 2", "footnote": "Član 5. briše se."}}

NOTES = [
    "58/02 and 19/03 are one law. The High Representative enacted it by a decision of 21. 10. 2002 (58/02, 19. 11. 2002), 'na privremenoj osnovi dok ga ne "
    "usvoji Parlament Federacije Bosne i Hercegovine u istom obliku, bez izmjena i dopuna i bez dodatnih uvjeta'; the Parliament adopted it, and it was "
    "published again as a law of the Parliament in 19/03 (13. 5. 2003). The later amending laws cite both numbers (38/05 only 19/03). The text of 58/02 on "
    "ohr.int (" + OHR + ", in Croatian, marked a working translation) was compared word by word with the Croatian page of 19/03: the same 34 articles, with "
    "differences of spelling and of the order of the double names only.",
    "Text: the Government of FBiH's old register of laws, the Bosnian page of 19/03 and of each amending law, its copies of the laws as published, not gazette "
    "pages. The Croatian pages were compared with them: no difference of substance.",
    "Dates (gazette act lists; 'narednog dana' or 'osmog dana' after publication): 58/02 in force 20. 11. 2002; 19/03, 14. 5. 2003; 38/05 (4. 7. 2005), "
    "12. 7. 2005; 2/06 (18. 1. 2006), 19. 1. 2006, applied from 1. 1. 2006 (its čl. 5), so before its own publication; 8/06 (24. 2. 2006), 25. 2. 2006; 61/06 "
    "(16. 10. 2006), 24. 10. 2006; 48/11 (1. 8. 2011), 2. 8. 2011.",
    "80/10 (6. 12. 2010) is the judgment U-29/09 of the Constitutional Court of FBiH of 28. 9. 2010 (" + JUDGMENT + "): čl. 15 and 16, as they then stood, are not "
    "in conformity with čl. III.4 b) and c) of the FBiH Constitution (education and culture belong to the cantons); the Parliament got six months from "
    "publication to bring them into line, 'do kada se ovaj zakon može primjenjivati'. 48/11 replaced both articles, after those six months had "
    "passed (6. 6. 2011). The judgment is on the old wording, so nothing of the present text was removed. Whether the new wording ('koordiniranje') meets the "
    "judgment has not been decided in any judgment read.",
    "Readings of the amendments. 38/05 čl. 5: 'iza riječi \"avijaciju\" tačka se briše' in čl. 10 st. 2, where the full stop stands after the Croatian name "
    "'civilno zrakoplovstvo': the addition stands there. 38/05 čl. 9: the first addition stands after 'za posebne potrebe;', since it ends with a semicolon itself. 61/06 čl. 6: "
    "'tačka-zarez i riječi … se brišu' in čl. 9 st. 1, where a comma stands before those words: the comma is deleted. 2/06 čl. 3 and 4 delete words between two "
    "semicolons: one of them is deleted with the words; 2/06 čl. 3 quotes 'svoga plana', the law has 'svog plana'. 61/06 čl. 1 quotes 'u daljnjem tekstu', the law has 'u daljem tekstu'. "
    "61/06 čl. 14 deletes 'vazduhoplovno-meteorološke' and 'vazduhoplovne meteorologije' from čl. 26 with the comma after them. The points added to čl. 4 (16) and "
    "24 (6 to 9) stand after a point that ends with a full stop, which no amendment changes.",
    "38/05 čl. 12 replaced the fifth indent of čl. 30 st. 2, the Federal Ministry of Culture and Sport, by the Ministry of Development, Entrepreneurship and Crafts: since then the law "
    "does not list the Ministry of Culture and Sport among those with a seat in Mostar.",
    "Compared with the unofficial consolidation of the Federal Administration for Inspection Affairs (" + FUZIP + ", SHA-256 "
    "f8b9feff895aa5fc7450805b8b1f0dcb7daeff3d3265cf39ed321d417314854b; the Federal Ministry of Transport posts one with the same file name): the same text, except: it reads 'osim prehrambene industrije i kvalitetom tečnih "
    "energenata' in čl. 9 st. 1 (words 61/06 čl. 6 deleted), leaves out 'Federalna direkcija za civilno zrakoplovstvo' in čl. 10 st. 2, and swaps the two names of "
    "the ministry in čl. 4 point 8.",
    "Kept as printed: 'koji se odnosi na' (čl. 13 st. 1), 'politke' (čl. 11, 13), 'avijaciju- Federalna' (čl. 10 st. 2), 'meterologiju' (čl. 9 st. 4), 'istaživanja' (čl. 25), 'oslobodilačih' (čl. 13 st. 1).",
    "Not an official consolidated text (61/06 čl. 20, now čl. 33a, authorises the legislative commissions of the two houses to establish one; none found). Amendment check: the act lists of "
    "Službene novine FBiH 2002-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read 2026-12-26) name no other act on this law. Issues 2012/072, 2018/090, 2019/059, 061, "
    "2022/004, 005 were not conclusive. A Government bill of June 2014 (parlamentfbih.gov.ba) to add a Federal Institute of Forensic Medicine (čl. 24, 29e) is not in the "
    "lists as a law; it cites '52/09' among the gazettes of this law, but the act list of 52/09 has no act on it. A change made by a law of another title would not show: whether each body named here still "
    "exists was not checked.",
    "Paragraphs are not numbered and are cited by position ('iz stava 1. ovog člana'); points are printed '1.'. The lines of the list in čl. 30 st. 2 carry no dash in the "
    "register's page, though the amendments call them 'alineja'; those that 38/05 wrote have one.",
]
