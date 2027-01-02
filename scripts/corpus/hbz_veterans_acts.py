"""The sources and acts of hbz_veterans.py (MH-3303): files, titles, expected articles and amending acts."""
BASE = "https://www.vladahbz.com/sadrzaj"
ARCHIVE = "https://www.vladahbz.com/narodne-novine/"
PAGE = "https://www.vladahbz.com/uprava-za-pitanja-branitelja/dokumenti/"
# the key is the issue, or the number of a bylaw read from the Uprava's scan; "pages": the PDF pages of a whole issue
FILES = {
    "11/06": {"url": BASE + "/dokumenti/narodne-novine/2006/NN_11_2006.pdf", "date": "2006-10-16", "pages": (6, 16),
        "sha256": "9390c04f080e459f64c5bc4ed6c0f9d6a8a4c89768f6073dfa25e2cb77dccedc",
        "dated_by": "the running header, 'Broj 11' and '16. listopada 2006.'"},
    "5/21": {"url": BASE + "/slike/objave/2022/05/Narodne-novine-broj-5.pdf", "date": "2021-07-26", "pages": (6, 8),
        "sha256": "ed4b8bc70543e91ea037b9edf0a2994d262d2ebb1dfceaaed6504e3307da467b",
        "dated_by": "the issue's title page, 'BROJ 5 LIVNO, 26. srpanj 2021. godine'; the running headers misprint 'Broj 4'"},
    "6/23": {"url": BASE + "/slike/objave/2023/07/narodne-novine-6.pdf", "date": "2023-07-25", "pages": (28, 29),
        "sha256": "1b3056746aa935a46c5a009f69628c563e688e6cbcaf0fb129c9e5a820b814b9",
        "dated_by": "the running header, 'Broj 6' and '25. srpnja 2023.'"},
    "9/24": {"url": BASE + "/slike/objave/2024/10/narodne-novine-9_compressed.pdf", "date": "2024-10-24", "pages": (4, 4),
        "sha256": "73100c0429cf310c50374086164521bb3bda6db76395e36f10d428d018ba0dd1",
        "dated_by": "the running header, 'Broj 9' and '24. listopada 2024.'"},
    "10-01-37-100.6/24": {"url": BASE + "/slike/objave/2025/07/Pravilnik-o-stambenom-zbrinjavanju.pdf", "date": "2024-11-18",
        "sha256": "2fc190d411ca17896b4db678483bbb317e4118a7294d10ab00efb5d19c22f365"},
    "10-01-02-7.6/26": {"url": BASE + "/slike/objave/2026/04/Pravilnik-stambeno.pdf", "date": "2026-04-02",
        "sha256": "7bd0b686a6aedf1bcb29479a877ab7457c4d888ba2066cfd277b7317fac6be17"},
    "10-01-02-6.6/26": {"url": BASE + "/slike/objave/2026/04/Pravilnik-sahrane-sa-obrascem.pdf", "date": "2026-04-02",
        "sha256": "a910507e4eabca7aa0007eb1c117b9e168919925f1637564b18b8cae66d21aa8"},
    "10-01-02-3.5/26": {"url": BASE + "/slike/objave/2026/02/Pravilnik-jednokratne.pdf", "date": "2026-02-03",
        "sha256": "5674e82153b0d8970574692323e73084a2a1a6d61805af55965c5b530772443e"},
}
UNKNOWN = "Narodne novine Hercegbosanske županije 2026 (issue number not found; broj {} of {})"

ACTS = {
    "zakon-o-dopunskim-pravima-branitelja": {
        "title": "Zakon o dopunskim pravima branitelja", "rank": "law", "base": "11/06", "title_end": "o dopunskim pravima branitelja",
        "expected": 62, "by_position": True,
        "divisions": ("financij-skome", "natkoljenič-nom", "natko-ljeničnom"), "repairs": (("top ličko", "topličko"), ("80%- tnim", "80%-tnim")),
        "sections": (
            "1. Pravo na zdravstvenu zaštitu", "2. Pravo na topličko i klimatsko liječenje",
            "3. Pravo na naknadu putnih troškova radi lije-", "4. Pravo na osnovi promijenjene radne sposob-",
            "5. Pravo na prednost pri zapošljavanju", "6. Pravo na besplatne obavezne udžbenike za",
            "7. Pravo na prednost pri upisu u obrazovne", "8. Pravo na stipendiranje",
            "9. Pravo na prednost pri smještaju u učeničke i", "10. Pravo na prilagođavanje ulaza u stan za",
            "11. Pravo na prednost pri zakupu ili otkupu", "12. Pravo na stambeno zbrinjavanje i pomoć u",
            "13. Pravo na potporu u slučaju smrti", "14. Pravo na podizanje nadgrobnog spomenika",
            "15. Pravo na novčanu potporu", "16. Pravo na novčanu naknadu za vrijeme ne-",
            "17. Pravo na prednost pri korištenju programa")},
    "uredba-o-novcanoj-egzistencijalnoj-naknadi-razvojacenim-braniteljima-domovinskog-rata": {
        "title": "Uredba o novčanoj egzistencijalnoj naknadi razvojačenim braniteljima Domovinskog rata", "base": "5/21",
        "title_end": ("o novčanoj egzistencijalnoj naknadi", "razvojačenim braniteljima Domovinskog rata"), "expected": 12,
        "repairs": (("prvo stupanj skom", "prvostupanjskom"),),
        "amendments": {"6/23": {"title_end": ("jalnoj naknadi razvojačenim braniteljima", "Domovinskog rata")},
                       "9/24": {"title_end": ("egzistencijalnoj naknadi razvojačenim", "braniteljima Domovinskog rata")}}},
    "pravilnik-o-stambenom-zbrinjavanju-branitelja-i-stradalnika-domovinskog-rata-i-clanova-njihovih-obitelji": {
        "title": "Pravilnik o stambenom zbrinjavanju branitelja i stradalnika Domovinskog rata i članova njihovih obitelji",
        "base": "10-01-37-100.6/24", "transcribed": "canton-10-pravilnik-o-stambenom-zbrinjavanju-10-24.txt", "expected": 71,
        "gazette": "Narodne novine Hercegbosanske županije 10/24 (consent of the Government; see notes), 2026 (amending rulebook broj "
                   "10-01-02-7.6/26 of 2. 4. 2026; issue number not found)",
        "amendments": {"10-01-02-7.6/26": {"transcribed": "canton-10-pravilnik-o-stambenom-zbrinjavanju-izmjene-2026.txt"}}},
    "pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-za-pomoc-u-slucaju-smrti-ratnog-vojnog-invalida-i-dobitnika-ratnog-odlicja": {
        "title": "Pravilnik o kriterijima i postupku ostvarivanja prava za pomoć u slučaju smrti ratnog vojnog invalida i dobitnika "
                 "ratnog odličja",
        "base": "10-01-02-6.6/26", "transcribed": "canton-10-pravilnik-o-pomoci-u-slucaju-smrti-2026.txt", "expected": 12,
        "gazette": UNKNOWN.format("10-01-02-6.6/26", "2. 4. 2026")},
    "pravilnik-o-kriterijima-i-postupku-ostvarivanja-prava-na-jednokratnu-novcanu-pomoc-pri-lijecenju-i-za-tesku-materijalnu-situaciju": {
        "title": "Pravilnik o kriterijima i postupku ostvarivanja prava na jednokratnu novčanu pomoć pri liječenju i jednokratnu novčanu "
                 "pomoć za tešku materijalnu situaciju",
        "base": "10-01-02-3.5/26", "transcribed": "canton-10-pravilnik-o-jednokratnoj-novcanoj-pomoci-2026.txt", "expected": 25,
        "gazette": UNKNOWN.format("10-01-02-3.5/26", "3. 2. 2026")},
}
