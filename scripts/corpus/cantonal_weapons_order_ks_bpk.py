"""Kanton Sarajevo and Bosansko-podrinjski kanton Goražde in cantonal_weapons_order.py (MH-1647): the acts' sources and
the reading of their texts, with the functions of ks_internal_affairs.py and bpk_education.py.

  * sw  Sarajevo: Zakon o nabavljanju, držanju i nošenju oružja i municije, 18/26
  * so  Sarajevo: Zakon o prekršajima protiv javnog reda i mira, 18/07, with 7/08 and 34/20
  * gw  Goražde: Zakon o nabavljanju, držanju i nošenju oružja i municije, 10/17, with 13/19, 11/21 and 16/23
  * go  Goražde: Zakon o prekršajima protiv javnog reda i mira u Bosansko-podrinjskom kantonu Goražde, 11/14
"""
import hashlib
import io
import re

import bpk_education as edu
import ks_internal_affairs as ks
import pdf_text
import zdk_education as zdk

KS, BPK = ks.JURISDICTION, edu.JURISDICTION
MUP_KS = "https://mup.ks.gov.ba/sites/default/files/2023-05/"
BPKG = "https://www.bpkg.gov.ba/media/images/"

# (canton, issue): address, SHA-256 of the file read, and for Goražde the pages that print the act
ISSUES = {
    (KS, "18/26"): ("https://web.archive.org/web/20261028142047id_/https://mup.ks.gov.ba/sites/mup.ks.gov.ba/files/"
                    "2026-09/Zakon%20o%20nabavljanju%2C%20dr%C5%BEanju%20i%20no%C5%A1enju%20oru%C5%BEja%20i%20"
                    "municije.pdf", "46fd16fcb5f9a517a4e628f86e2ee52526984c351ec29de6eaf1a8455c97884a"),
    (KS, "18/07"): (MUP_KS + "Zakon%2520jrm.pdf", "2b12c258ad8c88371f076c95e47cb31876c794d828c07f5fc41d9becd2f613a8"),
    (KS, "7/08"): (MUP_KS + "Zakon%2520o%2520prekrs.%2520ks.%25207.08.pdf",
                   "e88926cf03dea9838a302ea83443d65f03362e8a96213957650687c85be85ef2"),
    (KS, "34/20"): (MUP_KS + "jrim_izmjene_0.pdf", "bad262b535b9abe95158d7a109c98831821335ff7ecc85b638bb963b225a8c0f"),
    (BPK, "10/17"): (BPKG + "2017/10/novine-10-17.pdf",
                     "fad39d0b40827d3033b1d41276c8ea0361d4a95e8349c75fa2c73b97653902e1", (17, 61)),
    (BPK, "13/19"): (BPKG + "2011/07/novine-13-19.pdf",
                     "49539373fb5f34e2d92f5b859790cf981eab70e0843a42ba4b7c5680e9b3343e", (56, 57)),
    (BPK, "11/21"): (BPKG + "2011/07/novine-11-21.pdf",
                     "c42365ae575740d7d42f0feb170a06344aa2364513dc95218c1d2da4f5423534", (5, 6)),
    (BPK, "16/23"): (BPKG + "2024/01/Broj-16.pdf",
                     "25c2b694d10434e00e4f3e3a7a0be16e7757992a9c89421efc1d5515c43e17f3", (58, 59)),
    (BPK, "11/14"): (BPKG + "2014/08/novine-11-14.pdf",
                     "2810b8025306343731d236ad567a432e684f019ef4c15bc100128d79ffc602e1", (1, 10)),
}
# date of the issue, and what gives it
PUBLISHED = {
    "sw": ("2026-05-07", "the issue's masthead ('Godina XXXI - Broj 18 Četvrtak, 7. 5. 2026. godine')"),
    "so": ("2007-05-24", "the act list of Službene novine Kantona Sarajevo on sluzbenilist.ba ('18/07 [24.5.2007.]')"),
    "gw": ("2017-10-18", "the issue's masthead ('Година XX– Брoj 10 18.октобар/листопад 2017.')"),
    "go": ("2014-08-01", "the issue's masthead ('Година XVII– Брoj 11 01.Август/коловоз 2014.')"),
}
for _number, _date in (("10/17", "18. октобар/листопад 2017."), ("13/19", "05. novembar/studeni 2019."),
                       ("11/21", "19. новембар/студени 2021."), ("16/23", "29. decembar/prosinac 2023."),
                       ("11/14", "01.август/коловоз 2014.")):   # edu.issue_lines reads the date line from here
    edu.ISSUES.setdefault(_number, (ISSUES[BPK, _number][0], "", f"Broj {_number}, {_date}", ISSUES[BPK, _number][1]))

WEAPONS = "zakon-o-nabavljanju-drzanju-i-nosenju-oruzja-i-municije"
ORDER = "zakon-o-prekrsajima-protiv-javnog-reda-i-mira"
ACTS = {
    "sw": {"expected": 92, "canton": KS, "slug": WEAPONS, "issue": "18/26", "amendments": [],
           "title": "Zakon o nabavljanju, držanju i nošenju oružja i municije",
           "start": "O NABAVLJANJU, DRŽANJU I NOŠENJU ORUŽJA I", "signature": "Broj 01-02-24417/26",
           "compounds": ("kazneno-popravnih", "kriminalističko-obavještajnih"),
           # a citation broken at a line end before '(5)' or a letter, which the layout step reads as a new line
           "rejoin": (("čl. 11", "tač. b) i c) i", "(6) tač. b)"), ("čl. 12", "(4) i", "(5)."), ("čl. 18", "tač. a) i", "b) ovog zakona"),
                      ("čl. 29", "e) i f),", "(5) tačka a)"), ("čl. 51", "e) i f),", "(5) tačka a)"),
                      ("čl. 62", "e) i f) i", "(5) tač. a)"), ("čl. 67", "c), d),", "e) i f) ovog zakona"),
                      ("čl. 91", "13/18", "- Ispravka"))},
    "so": {"expected": 17, "canton": KS, "slug": ORDER, "issue": "18/07",
           "amendments": [("7/08", "ZAKON"), ("34/20", "ZAKON")],
           "title": "Zakon o prekršajima protiv javnog reda i mira",
           "start": "O PREKRŠAJIMA PROTIV JAVNOG REDA I MIRA",
           "signature": "Broj 01-02-15638/07 Predsjedavajući Skupštine Kantona Sarajevo", "rejoin": (),
           # words the file's text layer spaces apart
           "spaces": (("čl. 5", '"Ovlašteni or gan"', '"Ovlašteni organ"'),
                      ("čl. 5", "policijski or gan", "policijski organ"), ("čl. 8", "ra dio", "radio"),
                      ("čl. 12", "da tum", "datum"), ("čl. 16", "stu pa", "stupa"))},
    "gw": {"expected": 91, "canton": BPK, "slug": WEAPONS, "issue": "10/17", "key": "ОРУЖЈА",
           "amendments": [("13/19", "ORUŽJA"), ("11/21", "ОРУЖЈА"), ("16/23", "ORUŽJA")],
           "title": "Закон о набављању, држању и ношењу оружја и муниције",
           "rejoin": (("посједовања оружја", "(СЛ Л 179"),),
           "divided": ("брзи-на", "под-тачки", "посе-бном", "тежи-не"),
           "lines": (("čl. 50", "д), е),", "ф) и г) и став"), ("čl. 74", "до 3.", "000,00 КМ"),
                     ("čl. 76", "дд), ее),", "фф) и овог члана"), ("čl. 76", "дд), ее),", "фф) и изрећи ће се"),
                     ("čl. 73", "издати одобрење", "- категорија А"))},
    "go": {"expected": 15, "canton": BPK, "slug": ORDER, "issue": "11/14", "key": "ЈАВНОГ РЕДА", "amendments": [],
           "title": "Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде",
           "divided": ("мјес-не", "објека-та", "рад-ом"),
           "fixes": (("уређује јав-ни ред", "уређује јавни ред"),)},   # a line break the source kept inside a line
}
FONTS = {"18/07": ("ñÑ", "đĐ")}   # the ministry's copy draws đ as 'ñ'


def check(canton: str, number: str, raw: bytes) -> bytes:
    digest = hashlib.sha256(raw).hexdigest()
    if digest != ISSUES[canton, number][1]:
        raise SystemExit(f"{canton} {number}: SHA-256 {digest} differs from the file read in MH-1647")
    return raw


def some_pages(number: str, raw: bytes) -> bytes:
    """The pages that print the act, as a file of their own (whole issues of Goražde take minutes to read)."""
    first, last = ISSUES[BPK, number][2]
    reader, writer, out = pdf_text.pypdf.PdfReader(io.BytesIO(raw)), pdf_text.pypdf.PdfWriter(), io.BytesIO()
    for i in range(first - 1, last):
        writer.add_page(reader.pages[i])
    writer.write(out)
    return out.getvalue()


def rejoin(articles: list[dict], places: tuple) -> list[str]:
    done = []
    for article, end, start in places:
        a = next(a for a in articles if a["article"] == article)
        found = [k for k, p in enumerate(a["paragraphs"]) if f"{end}\n{start}" in p]
        if len(found) != 1:
            raise SystemExit(f"{article}: line break {end!r} / {start!r} found in {len(found)} paragraphs")
        gap = "" if end[-2:-1].isdigit() and start[:1].isdigit() else " "   # 'до 3.' / '000,00 КМ' is one number
        a["paragraphs"][found[0]] = a["paragraphs"][found[0]].replace(f"{end}\n{start}", f"{end}{gap}{start}")
        done.append(f"{article}: {end!r} / {start!r}")
    return done


def base_articles(act: dict, raw: bytes) -> tuple[list[dict], dict]:
    check(act["canton"], act["issue"], raw)
    if act["canton"] == KS:
        articles, report = ks.act_articles(raw, act, FONTS.get(act["issue"]))
        return articles, {"joined": report["joined"], "hyphens": report["hyphens"]}
    articles, report = edu.act_articles(act["issue"], some_pages(act["issue"], raw), act)
    joined = report["joined"] + rejoin(articles, act.get("lines", ()))
    return articles, {"joined": joined, "hyphens": {"compounds kept": report["kept"]}}


def amending_text(act: dict, number: str, key: str, raw: bytes) -> str:
    """The amending act from its title to its signature, whitespace collapsed."""
    check(act["canton"], number, raw)
    if act["canton"] == BPK:
        return edu.amending_text(some_pages(number, raw), key, 0, number)
    lines, hyphens = ks.lines_of(raw, FONTS.get(number))
    start = lines.index(key)
    end = next(i for i in range(start, len(lines)) if re.match(r"^Broj 01-02-", lines[i]))
    lines, _ = zdk.resolve_hyphens(lines[start:end], hyphens, act | {"compounds": (), "divided": ()})
    return " ".join(" ".join(lines).split())
