"""The sources and acts of hbz_social_protection.py (MH-3053): files, titles, expected articles and amending acts."""
PAGE = "https://www.vladahbz.com/ministarstvo-rada-zdravstva-socijalne-skrbi-i-prognanih/propisi-ministarstva/"
BASE = "https://www.vladahbz.com/sadrzaj"
# the key is the issue, with a word where one issue printed two of the acts
FILES = {
    "5/98": {"url": BASE + "/dokumenti/ministarstvo-rada-zdravstva-socijalne-skrbi-i-prognanih/2021/Zakon%20o%20socijalnoj%20skrbi%20HB%C5%BD%205-98.pdf",
        "date": "1998-03-28", "sha256": "5502a25f91329742e4a3babbfac1614bca2727eda9e3c365614e434ece3e1597",
        "dated_by": "the issue's running header, 'Broj 5 28. ožujka 1998.'"},
    "6/23": {"url": BASE + "/slike/objave/2024/10/Izmjene-Zakona-o-soc.skrbi-NN-6-23.pdf",
        "date": "2023-07-25", "sha256": "3c2b435919ae080dc6921accb6b2b7444031e5358025df4c1ce6ef6f034ba8f9",
        "dated_by": "the running header, 'Broj 6' and '25. srpnja 2023.'"},
    "6/23 rodilja": {"url": BASE + "/slike/objave/2024/04/Odluka-o-pravu-na-novcanu-pomoc-neuposlenoj-rodilji.pdf",
        "date": "2023-07-25", "sha256": "c6083e5fddf1a776932f02f13edae0adc5c019016c0617c4e03f7b3628ef61b6",
        "dated_by": "the running header, 'Broj 6' and '25. srpnja 2023.'"},
    "1/13": {"url": BASE + "/dokumenti/ministarstvo-rada-zdravstva-socijalne-skrbi-i-prognanih/Zakon%20o%20posredovanju%20pri%20%20uposljavanju%20i%20socijalnoj%20sigurnosti%20neuposlenih%20osoba%20NN%20HB%201-13.pdf",
        "date": "2013-01-14", "sha256": "3bb97b7173aa50d0e536ea6b37d1cbb23add1c0664d91f0b44bfc6ce27d46e8c",
        "dated_by": "the running header, 'Broj 1' and '14. siječnja 2013.'"},
    "1/13 naknada": {"url": BASE + "/slike/objave/2026/11/1-13-1.pdf",
        "date": "2013-01-14", "sha256": "346c834e71536cfce942c2c440e2aa880f376b1d5a1fc2c7db1a740b01e2f5e1",
        "dated_by": "the running header, 'Broj 1' and '14. siječnja 2013.'"},
    "6/15": {"url": BASE + "/slike/objave/2026/11/6-15.pdf",
        "date": "2015-10-13", "sha256": "16801b1c116e00adc65374a8b19ff604323c21c92a40778c98fbe80da3436a0b",
        "dated_by": "the running header, 'Broj 6' and '13. listopada 2015.'"},
    "10/26 naknada": {"url": BASE + "/slike/objave/2026/11/10-26.pdf",
        "date": "2026-08-18", "sha256": "66f6b7a229636681f713a650cf8198ec780f452d8ef2cbb541eba913d3f72308",
        "dated_by": "the running header, 'Broj 10' and '18. kolovoza 2026.'"},
    "10/26": {"url": BASE + "/slike/objave/2026/10/Odluka_o_djecjem_doplatku_.pdf",
        "date": "2026-08-18", "sha256": "920ee32ee18dab14c3f2c1f0a8dac3ccf372b94d767ffdc705e6eaaae03b037e",
        "dated_by": "the running header, 'Broj 10' and '18. kolovoza 2026.'"},
    "3/18": {"url": BASE + "/slike/objave/2024/10/Odluka-o-visini-doplatka-za-djecu-NN-3-18.pdf",
        "date": "2018-03-28", "sha256": "ab71dd113802cc968b1ede8b9274d9e5c85b52b44990a8c4ae7da1e41529c53e",
        "dated_by": "the running header, 'Broj 3' and '28. ožujka 2018.'"},
    "4/24": {"url": BASE + "/slike/objave/2024/10/Odluka-o-izmjeni-Odluke-o-visini-doplatka-za-djecu-NN-4-24.pdf",
        "date": "2024-05-03", "sha256": "ff925ea8517277a6294a73adb5d5dffc8d74d32e41c357e63b6d185b01525791",
        "dated_by": "the running header, 'Broj 4' and '3. svibnja 2024.'"},
    "8/25 osnovica": {"url": BASE + "/slike/objave/2025/10/narodne-novine-8-compressed.pdf", "archive": True,
        "date": "2025-09-26", "sha256": "51fd5b87e4a1763c8627d1a6f48446afef0f2f4b6c05847040a3b740fc12bdf0", "pages": (17,),
        "dated_by": "the running header, 'Broj 8' and '26. rujna 2025.'"},
    "3/21": {"url": BASE + "/slike/objave/2024/10/Naputak-za-primjenu-Zakona-NN-3-21.pdf",
        "date": "2021-04-22", "sha256": "0afd1ef1de29c82878ce62e221b7b63d7835760850df70671c4abac1bd9ef58c",
        "dated_by": "the running header, 'Broj 3' and '22. travanj 2021.'"},
    "8/21": {"url": BASE + "/slike/objave/2024/10/Naputak-o-izmjeni-Naputka-o-primjeni-Zakona-NN-8-21.pdf",
        "date": "2021-12-06", "sha256": "373c3a1e9c75ed8e8584252effcda4d87636caef98b8727b79af88275eda5c6b",
        "dated_by": "the running header, 'Broj 8' and '6. prosinac 2021.'"},
    "10/25": {"url": BASE + "/slike/objave/2026/01/Naputak.pdf",
        "date": "2025-11-26", "sha256": "fa0d400fc7aaf605f40eaa800cb9f16c08005fa9ef2e25c4496333152aa318d4",
        "dated_by": "the running header, 'Broj 10' and '26. studenoga 2025.'"},
    "2/26": {"url": BASE + "/slike/objave/2026/01/Ispravka-Naputka.pdf",
        "date": "2026-01-22", "sha256": "05310e9cdeda7d146fd57e6d6bef11e10c8a70bf9f053ec5fd23e00273c31f99",
        "dated_by": "the running header, 'Broj 2' and '22. siječnja 2026.'"},
    "5/26": {"url": BASE + "/slike/objave/2026/10/UREDBA-o-novcanoj-potpori-u-prvoj-godini-zivota-djeteta.pdf",
        "date": "2026-04-09", "sha256": "32e0ed1737839dcc6c93959a123a6056b0665263b9d3b22603c8469aae652349",
        "dated_by": "the running header, 'Broj 5' and '9. travnja 2026.'"},
}


def numbers(last: int) -> list[str]:
    return [str(n) for n in range(1, last + 1)]


def deleted(by: str, footnote: str, *names: int) -> dict:
    return {f"čl. {n}": {"by": by, "footnote": footnote} for n in names}


ROMAN = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX"]
ACTS = {
    "zakon-o-socijalnoj-skrbi": {
        "title": "Zakon o socijalnoj skrbi", "rank": "law", "base": "5/98", "expected": numbers(243), "by_position": True,
        "transcribed": "canton-10-zakon-o-socijalnoj-skrbi-5-98.txt",
        "amendments": {"6/23": {"title_end": "SOCIJALNOJ SKRBI", "divisions": ("prop-isanimZakonom",), "compounds": ("u-iznosu",)}},
        "repealed": {
            **deleted("6/23 čl. 7", "Članak 22. briše se.", 22), **deleted("6/23 čl. 8", "Članak 23. briše se.", 23),
            **deleted("6/23 čl. 12", "Članak 33. briše se.", 33),
            **deleted("6/23 čl. 14", "U poglavlju III Prava u sustavu socijalne skrbi briše se točka 4. Pomoć za podmirenje troškova "
                      "stanovanja i članci 40., 41.,42.,43.,44. i 45.", *range(40, 46)),
            **deleted("6/23 čl. 19", "Članci 64.,65., 66. i 67. brišu se.", *range(64, 68)),
            **deleted("6/23 čl. 28", "Članak 101. briše se.", 101),
            **deleted("6/23 čl. 34", "Članci 134., 135.,136.,137., 138.,139.,140. i 141. brišu se.", *range(134, 142)),
            **deleted("6/23 čl. 46", "Članak 234. briše se.", 234)}},
    "zakon-o-posredovanju-pri-uposljavanju-i-socijalnoj-sigurnosti-neuposlenih-osoba-hercegbosanske-zupanije": {
        "title": "Zakon o posredovanju pri upošljavanju i socijalnoj sigurnosti neuposlenih osoba Hercegbosanske županije", "rank": "law",
        "base": "1/13", "title_end": "županije", "expected": numbers(55), "by_position": True, "flush": True},
    "naputak-za-primjenu-zakona-o-socijalnoj-skrbi": {
        "title": "Naputak za primjenu Zakona o socijalnoj skrbi", "base": "3/21", "title_end": "SOCIJALNOJ SKRBI", "expected": numbers(6),
        "amendments": {"8/21": {"title_end": "SKRBI"}}},
    "naputak-o-utvrdjivanju-prava-na-obvezno-zdravstveno-osiguranje-osoba-koje-nisu-osigurane-po-drugoj-osnovi": {
        "title": "Naputak o utvrđivanju prava na obvezno zdravstveno osiguranje osoba koje nisu osigurane po drugoj osnovi u "
                 "Hercegbosanskoj županiji",
        "base": "10/25", "title_end": "Hercegbosanskoj županiji", "expected": numbers(18),
        "amendments": {"2/26": {"title_end": "ISPRAVKU"}}},
    "odluka-o-pravu-na-naknadu-umjesto-place-zeni-majci": {
        "title": "Odluka o pravu na naknadu umjesto plaće ženi-majci, za vrijeme odsutnosti s posla radi trudnoće, porođaja i njege djeteta",
        "base": "1/13 naknada", "title_end": "porođaja i njege djeteta", "expected": ROMAN, "by_position": True, "flush": True,
        "compounds": ("ženama-majkama",),
        "amendments": {"6/15": {"title_end": "posla radi trudnoće, porođaja i njege djeteta"},
                       "10/26 naknada": {"title_end": "porođaja i njege djeteta"}}},
    "odluka-o-pravu-na-novcanu-pomoc-neuposlenoj-rodilji": {
        "title": "Odluka o pravu na novčanu pomoć neuposlenoj rodilji", "base": "6/23 rodilja",
        "title_end": "o pravu na novčanu pomoć neuposlenoj rodilji", "expected": numbers(12),
        "lines": (("2", "„Neuposlena rodilja“"), ("2", "„Jednokratna pomoć“"))},
    "odluka-o-djecjem-doplatku": {
        "title": "Odluka o dječjem doplatku", "base": "10/26", "title_end": "o dječjem doplatku", "expected": numbers(15),
        "lines": (("12", "Popratni akt,"), ("12", "Broj osoba koje"), ("12", "Iznos potrebnih financijskih"))},
    "odluka-o-visini-iznosa-doplatka-za-djecu": {
        "title": "Odluka o visini iznosa doplatka za djecu", "base": "3/18", "title_end": "o visini iznosa doplatka za djecu",
        "expected": numbers(3), "by_position": True,
        "amendments": {"4/24": {"title_end": "doplatka za djecu"}}},
    "odluka-o-visini-osnovice-pomoci-za-uzdrzavanje": {
        "title": "Odluka o visini osnovice pomoći za uzdržavanje", "base": "8/25 osnovica", "title_end": "o visini osnovice pomoći za uzdržavanje",
        "expected": ROMAN[:4], "by_position": True},
    "uredba-o-novcanoj-potpori-roditeljima-u-prvoj-godini-zivota-djeteta": {
        "title": "Uredba o novčanoj potpori roditeljima u prvoj godini života djeteta", "base": "5/26", "title_end": "DJETETA",
        "expected": numbers(12)},
}
