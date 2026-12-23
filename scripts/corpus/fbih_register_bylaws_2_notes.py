"""Data of fbih_register_bylaws_2.py (MH-1025): sources, repairs of the extracted text, and the notes of meta.json."""

FMUP = "https://www.fmup.gov.ba/files/"
DATED = "the act list of Službene novine FBiH (sluzbenelist.ba)"
LISTS = ("Later amendments: none found in the act lists of Službene novine FBiH read for 2012–2026 (gazette_toc.py --gazette fbih); "
         "issues whose list was not available are not covered.")


def inspection_order(lines: list[str]) -> list[str]:
    """The Word copy of 63/12 prints the end of čl. 19 and most of čl. 20 after the signature: puts them back."""
    def at(start: str, after: int = 0) -> int:
        return next(i for i in range(after, len(lines)) if lines[i].startswith(start))
    begin = at("Na osnovu člana 72. stav 4.")
    gap = at("matičare, koji je donio federalni ministar", begin)
    number = at("Broj 01-03-02-2-25/12", begin)
    date = at("19. ", number)
    rest = at("stanju u Federaciji podnosi se Vladi", date)
    end = at("Na temelju članka 72.", rest)
    return (lines[:gap] + lines[number + 1:date] + lines[rest:end] + lines[gap:number + 1] + lines[date:rest] + lines[end:])


ACTS = {
    "inspection": {
        "slug": "pravilnik-o-inspekcijskom-nadzoru-u-oblasti-maticnih-knjiga",
        "title": "PRAVILNIK O SADRŽAJU, NAČINU I POSTUPKU VRŠENJA INSPEKCIJSKOG NADZORA U OBLASTI MATIČNIH KNJIGA",
        "name": "Pravilnik o sadržaju, načinu i postupku vršenja inspekcijskog nadzora u oblasti matičnih knjiga",
        "gazette": "Službene novine Federacije BiH 63/12, 101/13, 1/21",
        "published": {"issue": "63/12", "date": "2012-07-25", "source": "the gazette page's running header ('Сриједа, 25. 7. 2012.')"},
        "articles": 24, "headings": False, "sections": [], "one_paragraph": False, "by_position": True, "order": inspection_order,
        "fixes": [("inspekcij-\nskog", "inspekcijskog", 1)],
        "files": [
            {"issue": "63/12", "name": "63-12.doc", "start": "Na osnovu člana 72. stav 4.", "title": "POSTUPKUVRŠENJA", "end": "Broj 01-03-02-2-25/12",
             "url": FMUP + "file/Pravilnik o sadrzaju, nacinu i postupku vrsenja inspekcijskog nadzora u oblasti maticnih knjiga.doc"},
            {"issue": "101/13", "name": "101-13.pdf", "start": "Na osnovu člana 72. stav 4.", "title": "IZMJENAMAIDOPUNAMAPRAVILNIKAOSADRŽAJU",
             "end": "Broj 01-03-02-1-231",
             "url": FMUP + "101 13Pravilnik o izmjenama i dopunama Pravilnika o sadržaju, načinu i postupku vršenja inspekcijskog nadzora "
                           "u oblasti matičnih knjiga.pdf"},
            {"issue": "1/21", "name": "1-21.pdf", "start": "Na osnovu člana 72. stav 6.", "title": "DOPUNAMAPRAVILNIKAOSADRŽAJU",
             "end": "Broj 01-03-02-2-93/20",
             "url": FMUP + "1 21Pravilnik o dopunama Pravilnika o sadržaju, načinu i postupku provođenja inspekcijskog nadzora u području "
                           "natičnih knjiga.pdf"},
        ],
        "notes": [
            "Issued by the Federal Minister of the Interior under čl. 72 of the Zakon o matičnim knjigama (corpus/fbih/zakon-o-maticnim-"
            "knjigama). (MH-1025)",
            "Source: the Federal Ministry of the Interior's copies of the gazette pages (fmup.gov.ba/files), Bosnian text (the gazette prints "
            "three). Published 63/12 (25. 7. 2012), 101/13 (signed 17. 12. 2013) and 1/21 (8. 1. 2021); 63/12 in force on the eighth day, the "
            "amendments on the next day after publication.",
            LISTS,
            "The Word copy of 63/12 has the end of čl. 19, the title of part V and most of čl. 20 after the signature; the ingest script puts "
            "them back in the order of the articles.",
            "The paragraphs of 63/12 are unnumbered and cited by position (st. N). 1/21 inserts paragraphs it numbers into those articles (čl. 3, 5, "
            "6, 7 and 14): their printed numbers equal their positions and are left out here; the new čl. 8a, 10a and 11a keep theirs. The second "
            "paragraph 1/21 prints within '(3)' of čl. 5 belongs to st. 3.",
            "Not ingested: the forms (101/13: the book of inspections; 1/21: Obrazac 1a and 1b, the records of čl. 14 st. 3 and 4). The final "
            "provisions of the amending acts are not applied.",
            "Printed as they are: čl. 22 st. 2 'iz stava 2. ovog člana', čl. 1 'inspekcisjkog', čl. 5 st. 2 'stavom (1) tačka 2) ovog "
            "pravilnika', čl. 6 st. 3 'Prilikom vršenja inspekcijski nadzor'.",
        ],
    },
    "base": {
        "slug": "pravilnik-o-elektronskoj-bazi-podataka-maticnog-registra",
        "title": "PRAVILNIK O ORGANIZACIJI I FUNKCIONISANJU JEDINSTVENE STRUKTURE ELEKTRONSKE BAZE PODATAKA MATIČNOG REGISTRA U OBLASTI "
                 "MATIČNIH KNJIGA",
        "name": "Pravilnik o organizaciji i funkcionisanju jedinstvene strukture elektronske baze podataka matičnog registra u oblasti "
                "matičnih knjiga",
        "gazette": "Službene novine Federacije BiH 31/22",
        "published": {"issue": "31/22", "date": "2022-04-22", "source": DATED},
        "articles": 98, "headings": True, "sections": [], "one_paragraph": True,
        "fixes": [
            ("punomoćnikatumača-", "punomoćnika-tumača-", 1), ("materijalno- finansijska", "materijalno-finansijska", 1),
            ("239 Sokolac\n142 Livno", "239 Sokolac 140 Kreševo 240 Srbac 141 Kupres 241 Foča 142 Livno", 1),
            ("JCRa", "JCR-a", 3), ("MKVa", "MKV-a", 1), ("MKUa", "MKU-a", 1),
        ] + [(f"; {item})", f";\n{item})", 1) for item in ("aa", "ab", "ac", "ad", "ae", "af", "ag", "ah", "ai", "aj", "ak", "al", "am", "an", "ao")],
        "files": [
            {"issue": "31/22", "name": "31-22.pdf", "start": "Na osnovu člana 33. stav (5)", "title": "ORGANIZACIJIIFUNKCIONISANJU", "end": "Broj 0",
             "url": FMUP + "Pravilnik o organizaciji i funkcionisanju jedinstvene strukture elektronske baze podataka matičnog registra u "
                           "oblasti matičnih knjiga.pdf"},
        ],
        "notes": [
            "Issued by the Federal Minister of the Interior under čl. 33 st. 5 and čl. 79 st. 1 tač. 3) of the Zakon o matičnim knjigama "
            "(corpus/fbih/zakon-o-maticnim-knjigama). It replaces the rulebook of 33/14 and 101/15 (čl. 97). (MH-1025)",
            "NOT THE TEXT IN FORCE SINCE THE END OF 2024: the text here is that of 31/22. The Pravilnik o dopunama of 103/24 (26. 12. 2024) adds "
            "to it; no free official text of 103/24 was found (the ministry's site does not have it), so its additions are missing. By its "
            "title it only adds provisions.",
            "Source: the Federal Ministry of the Interior's PDF of the gazette pages (fmup.gov.ba/files), Bosnian text (the gazette prints "
            "three). Published 31/22 (22. 4. 2022).",
            "Later amendments: 103/24 only, in the act lists of Službene novine FBiH read for 2022–2026 (gazette_toc.py --gazette fbih); issues "
            "whose list was not available are not covered.",
            "Hyphens the PDF loses at line ends are restored (JCR-a, MKV-a, MKU-a). The items of čl. 2 run together in the PDF text and are "
            "separated here.",
        ],
    },
    "citizenship": {
        "slug": "pravilnik-o-upisu-drzavljanstva-federacije-bih-u-maticne-knjige",
        "title": "PRAVILNIK O POSTUPKU, DOKAZNIM SREDSTVIMA I NAČINU UPISA DRŽAVLJANSTVA FEDERACIJE BOSNE I HERCEGOVINE U MATIČNU KNJIGU "
                 "ROĐENIH I MATIČNU KNJIGU DRŽAVLJANA",
        "name": "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu "
                "rođenih i matičnu knjigu državljana",
        "gazette": "Službene novine Federacije BiH 85/16, 38/22, 26/25",
        "published": {"issue": "85/16", "date": "2016-10-28", "source": DATED},
        "articles": 86, "headings": True, "one_paragraph": True,
        "sections": [
            "1. Postupak upisa državljanstva Federacije u matičnu knjigu rođenih i matičnu knjigu državljana",
            "1. Naknadni upis činjenice državljanstva u matičnu knjigu rođenih kada se državljanstvo Federacije upisuje u matičnu knjigu rođenih "
            "poslije zaključenog osnovnog upisa",
            "2. Naknadni upis činjenice državljanstva u matičnu knjigu rođenih po osnovu Uputstva o naknadnom upisu činjenice rođenja i "
            "činjenice državljanstva u matične knjige lica koja su državljanstvo Bosne i Hercegovine stekla po propisima Republike Bosne i "
            "Hercegovine",
        ],
        "fixes": [
            ("\nDokazi za prestanak državljanstva Federacije po osnovu članu 20. Zakona)", "\n(Dokazi za prestanak državljanstva Federacije po "
             "osnovu članu 20. Zakona)", 1),
            ("diplomatskokonzularn", "diplomatsko-konzularn", 2), ("diplomatskogkonzularnog", "diplomatskog-konzularnog", 1),
            ("za lica iz člana 26.\nZakona)", "za lica iz člana 26. Zakona)", 1),
            ("u momentu rođenja djeteta\n(1)", "u momentu rođenja djeteta)\n(1)", 1), ("licaizbjeglica", "lica-izbjeglica", 1), ("uvjerenjepotvrdu", "uvjerenje-potvrdu", 1), ("dokazuvjerenje", "dokaz-uvjerenje", 1),
            ("Obavještajnosigurnosnoj", "Obavještajno-sigurnosnoj", 1), ("Obavještajno- sigurnosne", "Obavještajno-sigurnosne", 1),
        ],
        "files": [
            {"issue": "85/16", "name": "85-16.pdf", "start": "Na osnovu člana 48.", "title": "PRAVILNIKOPOSTUPKU", "end": "Broj 01-03-02-2-63",
             "url": FMUP + "Pravinik o postupku, dokaznim sredstvima i načinu upisa državljanstva FBiH u matičnu knjigu rođenih i matičnu "
                           "knjigu državljana.pdf"},
            {"issue": "38/22", "name": "38-22.pdf", "start": "Na osnovu člana 48.", "title": "DOPUNIPRAVILNIKAOPOSTUPKU",
             "end": "Broj 01-03-02-1-126/21",
             "url": FMUP + "Pravilnik o izmjeni i dopuni Pravilnika o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije "
                           "BiH u matičnu knjigu rođenih i matičnu knjigu državljana.pdf"},
            {"issue": "26/25", "name": "26-25.pdf", "start": "Na osnovu člana 48.", "title": "DOPUNIPRAVILNIKAOPOSTUPKU",
             "end": "Broj 01-03-02-2-119/24",
             "url": "https://fmoh.gov.ba/uploads/files/hrv-Naredba o programu obveznih imunizacija u 2025.-Sl.n.FBiH br. 26-25.pdf"},
        ],
        "notes": [
            "Issued by the Federal Minister of the Interior under čl. 48 st. 1 of the Zakon o državljanstvu Federacije Bosne i Hercegovine "
            "(34/16). It replaces the rulebook of 108/12 (čl. 85). (MH-1025)",
            "Source: the Federal Ministry of the Interior's PDFs (fmup.gov.ba/files), Bosnian text; 26/25 is read from a gazette page the "
            "Federal Ministry of Health posts for another act on the same page. Published 85/16 (28. 10. 2016), in force on the next day; 38/22 "
            "(20. 5. 2022) and 26/25 (9. 4. 2025), each in force on the eighth day after publication.",
            LISTS,
            "26/25 gives the new text of the list of documents in čl. 54 under the number '(3)' and then renumbers st. 2–7 as st. 3–8; the list is "
            "st. (4) here. It does not adapt the article's own references ('u stavu (3)', 'iz stava (4)'), which are left as printed.",
            "Hyphens the PDF loses at line ends are restored (diplomatsko-konzularnom, lica-izbjeglica, uvjerenje-potvrdu, dokaz-uvjerenje). "
            "Printed without a bracket: the title of čl. 35 lacks the opening and that of čl. 77 the closing one; they are supplied here.",
            "Not ingested: the forms (Obrasci 1–20). The final provisions of the amending acts are not applied.",
        ],
    },
}
