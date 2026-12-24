#!/usr/bin/env python3
"""Ingests the state bylaws on the unique personal number, on subsequent entry in the registers and on the diplomatic,
official, refugee and stateless persons' travel documents (MH-1024).

  python3 scripts/corpus/state_identity_bylaws.py [--offline]

Thirteen acts (ACTS below), from two sources:

  - the free act pages of sluzbenilist.ba (86/13, 91/13, 95/14 with 28/18 and 36/20, 30/16, 41/16, 64/16, 65/16, 79/21).
    Every line is looked up, whitespace, dashes and quotation marks removed, in the free PDF of the whole issue; a line
    that differs fails the run (PAGE_FAULTS puts the page's own slips right);
  - IDDEEA's copies of the three rulebooks of 39/02 and the two amending acts of 2/09 (Croatian text; the gazette's
    pages of those issues are not free). Lines the PDF breaks inside a sentence are joined (BROKEN).

The amending acts are applied by amend.py from scripts/corpus/amendments/state-<slug>.json; each text an edit puts in is
looked up in the amending act. Forms are left out; the lists A and B of 95/14 are entries after the articles.
--offline re-splits the originals in raw/. Python 3 standard library only.
"""
import argparse
import contextlib
import datetime as dt
import functools
import io
import json
import re
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
from state_identity_bylaws_notes import NOTES  # noqa: E402

ROOT = HERE.parent.parent
AKT = "https://www.sluzbenilist.ba/page/akt/"
ISSUE = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={}&NivoIzdavanja_FK=1&GodinaIzdanja=20{}"
IDDEEA = ("https://www.iddeea.gov.ba/wp-content/uploads/WEB/ZAKONODAVSTVO/PODZAKONSKI%20AKTI/"
          "Jedinstveni%20mati%C4%8Dni%20broj/")
JMB_FORMS = "pravilnik-o-obrascima-nacinu-odredjivanja-izdavanja-ponistavanja-i-zamjene-jedinstvenog-maticnog-broja"
JMB_FOREIGN = "pravilnik-o-nacinu-odredjivanja-jedinstvenog-maticnog-broja-stranim-drzavljanima"
DIPLOMATIC = "pravilnik-o-izdavanju-diplomatskih-pasosa"
# slug: title, articles, sources (issue: act page id or IDDEEA file), date and source of the first publication
ACTS = {
    JMB_FORMS: {
        "title": "Pravilnik o obrascima, načinu određivanja, izdavanja, poništavanja i zamjene jedinstvenog matičnog broja, "
                 "evidencijama i načinu upisivanja jedinstvenog matičnog broja u matične knjige", "articles": 25,
        "iddeea": {"39/02": "1/pravinik_o_obrascima_nacinu_odredjivanja_izdavanja_ponistavanja_zamjene_jmb_evidencijama_nacinu_"
                            "upisivanja_u_maticne_knjige_39-02_h.pdf",
                   "2/09": "1/pravilnik_o_izmjenama_dopunama_pravilnika_o_obrascima_nacinu_odredivanja_izdavanja_zamjene_jmb_"
                           "hrv.pdf"}},
    JMB_FOREIGN: {
        "title": "Pravilnik o načinu određivanja jedinstvenog matičnog broja stranim državljanima", "articles": 8,
        "iddeea": {"39/02": "2/pravilnik_o_nacinu_odredjivanja_jmb_stranim_drzavljanima_39-02_hrv.pdf",
                   "2/09": "2/pravilnik_o_izmjeni_pravilnika_o_nacinu_odredjivanja_jmb_stranim_drzavljanima_2-09_hrv.pdf"}},
    "pravilnik-o-vrsenju-nadzora-nad-provedbom-zakona-o-jedinstvenom-maticnom-broju": {
        "title": "Pravilnik o vršenju nadzora nad provedbom Zakona o jedinstvenom matičnom broju", "articles": 7,
        "iddeea": {"39/02": "3/pravilnik%20o%20vrsenju%20nadzora%20nad%20provedbom%20zakona%20o%20jedinstvenom%20maticnom%20"
                            "broju%2039-02.pdf"}},
    "uputstvo-o-nacinu-podnosenja-zahtjeva-za-izdavanje-uvjerenja-iz-evidencije-o-jedinstvenom-maticnom-broju-elektronskim-putem": {
        "title": "Uputstvo o načinu podnošenja zahtjeva za izdavanje uvjerenja o činjenicama iz službene evidencije o "
                 "jedinstvenom matičnom broju elektronskim putem", "articles": 7,
        "akt": {"86/13": "wBtIEfECgztz5k76kjn45hsA="}, "date": "2013-11-05"},
    "uputstvo-o-rasporedu-i-nacinu-definiranja-raspona-cifara-v-grupe-jedinstvenog-maticnog-broja": {
        "title": "Uputstvo o rasporedu i načinu definiranja raspona cifara V grupe jedinstvenog matičnog broja", "articles": 5,
        "akt": {"91/13": "TWFgPF7pngztz5k76kjn45hg="}, "date": "2013-11-22"},
    "uputstvo-o-naknadnom-upisu-cinjenice-rodjenja-i-cinjenice-drzavljanstva-u-maticne-knjige": {
        "title": "Uputstvo o naknadnom upisu činjenice rođenja i činjenice državljanstva u matične knjige lica koja su "
                 "državljanstvo Bosne i Hercegovine stekla po propisima Republike Bosne i Hercegovine", "articles": 9,
        "akt": {"30/16": "0JcAJwxgDbc="}, "date": "2016-04-26"},
    DIPLOMATIC: {
        "title": "Pravilnik o izdavanju diplomatskih pasoša", "articles": 11, "date": "2014-12-09",
        "akt": {"95/14": "NQO4b25tmLc=", "28/18": "Agztz5k76kjn45h4ISGohz4nh78h77Tgztz5k76kjn45h9k=",
                "36/20": "M7JiebeihRA="}},
    "pravilnik-o-izdavanju-sluzbenih-pasosa-i-viza": {
        "title": "Pravilnik o izdavanju službenih pasoša i viza", "articles": 17,
        "akt": {"79/21": "ohz4nh78h77B4y6YSzgztz5k76kjn45hYQ="}, "date": "2021-12-28"},
    "pravilnik-o-putnoj-ispravi-za-izbjeglice": {
        "title": "Pravilnik o putnoj ispravi za izbjeglice", "articles": 17,
        "akt": {"65/16": "06wz2NCzIAU="}, "date": "2016-09-02"},
    "pravilnik-o-putnoj-ispravi-za-lice-bez-drzavljanstva": {
        "title": "Pravilnik o putnoj ispravi za lice bez državljanstva", "articles": 17,
        "akt": {"65/16": "uKTCF78Gh5o="}, "date": "2016-09-02"},
    "pravilnik-o-putnom-listu-za-stranca": {
        "title": "Pravilnik o putnom listu za stranca", "articles": 12,
        "akt": {"65/16": "Mx0TSPJXCa4="}, "date": "2016-09-02"},
    "pravilnik-o-izgledu-i-sadrzaju-zahtjeva-za-izdavanje-putne-isprave-za-lica-bez-drzavljanstva-i-putnog-lista-za-strance": {
        "title": "Pravilnik o izgledu i sadržaju zahtjeva za izdavanje putne isprave za lica bez državljanstva i putnog lista "
                 "za strance", "articles": 9,
        "akt": {"41/16": "YAUxhvNX9Ug="}, "date": "2016-06-03"},
    "pravilnik-o-izgledu-i-sadrzaju-zahtjeva-za-izdavanje-putne-isprave-za-izbjeglice": {
        "title": "Pravilnik o izgledu i sadržaju zahtjeva za izdavanje putne isprave za izbjeglice", "articles": 8,
        "akt": {"64/16": "gztz5k76kjn45hgztz5k76kjn45hYGi0ceazA="}, "date": "2016-08-30"},
}
# Faults of an act page put right from the issue's PDF: (issue, text on the page, text in the PDF).
PAGE_FAULTS = [
    ("86/13", "elektronskim putempreko portala", "elektronskim putem preko portala"),
    ("30/16", "primjene Uptustva u", "primjene Uputstva u"),
    ("30/16", "br. 27/00 i 57/09)\nČlan 9.", "br. 27/00 i 57/09).\nČlan 9."),
    ("95/14", "e) diplomatskom kuriru.", "e) diplomatskom kuriru;"),
    ("95/14", "odnosno entiteta sa liste A i B;", "odnosno entiteta sa liste A i B."),
    ("95/14", "osnovne organizacione jedinice u sjedištu Ministarstva;", "osnovne organizacione jedinice u sjedištu Ministarstva."),
    ("7/14", "B1 stepena znanja jednog od tih jezika.", "B1 stepena znanja jednog od tih jezika;"),
]
CYRILLIC = str.maketrans("аеојсрхАЕОЈСРХКМТВН", "aeojcpxAEOJCPXKMTBH")
ARTICLE = re.compile(r"(?:Član|Članak) ?(\d+)\.$")
SIGNED = re.compile(r"Broj \d")
ITEM = re.compile(r"(?:[a-zčćđšž]{1,2}\)|\d+[.)]|[-–]) ?")
# A line of the IDDEEA PDFs that ends inside a sentence: the next one goes on.
BROKEN = re.compile(r"(?:\bčlanka(?: \d+\.)?|\btoč\.|\bobrascu|\btekstu:|\brubrici:)$")


def squeeze(text: str) -> str:
    return re.sub(r"[\s\-–­\"“”„]", "", text).translate(CYRILLIC)


def body(lines: list[str]) -> tuple[list[str], list[str]]:
    """The act's lines from its first article to the signature, and the lines after the signature."""
    start = next(i for i, line in enumerate(lines) if ARTICLE.match(line))
    end = next(i for i, line in enumerate(lines) if i > start and SIGNED.match(line))
    return lines[start:end], lines[end:]


def split(lines: list[str]) -> list[dict]:
    """Articles with their titles in brackets. Paragraphs are the '(N)' of an article that numbers them (everything else
    belongs to the one above), otherwise each line that is not a list item."""
    articles: list[dict] = []
    for line in lines:
        if m := ARTICLE.match(line):
            articles.append({"article": f"čl. {m[1]}", "paragraphs": []})
        elif not articles[-1]["paragraphs"] and "heading" not in articles[-1] and re.fullmatch(r"\(\D.*\)", line):
            articles[-1] = {"article": articles[-1]["article"], "heading": line, "paragraphs": []}
        else:
            articles[-1]["paragraphs"].append(line)
    for a in articles:
        numbered = any(re.match(r"\(\d+\) ", line) for line in a["paragraphs"])
        out: list[str] = []
        for line in a["paragraphs"]:
            new = re.match(r"\(\d+\) ", line) if numbered else not re.match(rf"{ITEM.pattern}|\([a-zčćđšž]", line)
            if new or not out:
                out.append(line)
            else:
                out[-1] += "\n" + line
        a["paragraphs"] = out
    return articles


def lists(lines: list[str]) -> list[dict]:
    """The lists A and B printed after the signature of 95/14."""
    entries: list[dict] = []
    for line in lines:
        if m := re.fullmatch(r'LISTA "([AB])"', line):
            entries.append({"article": f"Lista {m[1]}", "heading": line, "paragraphs": []})
        elif line.startswith("Pretplatnici imaju"):
            break
        elif entries:
            if re.match(r"\d+\. ", line) and entries[-1]["paragraphs"]:
                entries[-1]["paragraphs"][-1] += "\n" + line
            else:
                entries[-1]["paragraphs"].append(line)
    return entries


def page_lines(raw: bytes, issue: str) -> list[str]:
    lines = [line.translate(CYRILLIC) for line in fetch_act.lines_of(raw, "akt.html", "text/html")]
    for number, old, new in PAGE_FAULTS:
        if number == issue:
            joined = "\n".join(lines)
            if old in joined:
                lines = joined.replace(old, new, 1).split("\n")
    return lines


def joined_lines(raw: bytes) -> list[str]:
    out: list[str] = []
    for line in pdf_text.pdf_lines(raw):
        if out and BROKEN.search(out[-1]):
            out[-1] += " " + line
        else:
            out.append(line)
    return out


@functools.lru_cache(maxsize=2)
def printed_text(pdf: bytes) -> str:
    with contextlib.redirect_stderr(io.StringIO()):   # pdf_text lists the footnotes it drops, of every act of the issue
        return squeeze(" ".join(pdf_text.pdf_lines(pdf)))


def compare(slug: str, issue: str, lines: list[str], pdf: bytes) -> list[str]:
    printed = printed_text(pdf)
    return [f"{slug} {issue}: not in the issue's PDF: {line!r}" for line in lines
            if squeeze(line) not in printed]


def texts_of(edit: dict) -> list[str]:
    """The texts an edit puts into the act (the words added, where a replacement keeps words around them)."""
    if "inserts" in edit:
        return edit["inserts"]
    if edit["op"] == "insert_article":
        return edit["article"]["paragraphs"]
    return [edit[k] for k in ("text", "new") if edit.get(k)]


def build(slug: str, offline: bool) -> list[str]:
    spec = ACTS[slug]
    folder = ROOT / "corpus" / "state" / slug
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    problems, urls, texts, extra = [], [], {}, []

    def raw(name: str, url: str) -> bytes:
        urls.append(url)
        if not offline:
            (folder / "raw" / name).write_bytes(fetch_act.download(url)[0])
        return (folder / "raw" / name).read_bytes()

    for issue, file in spec.get("iddeea", {}).items():
        texts[issue], _ = body(joined_lines(raw(issue.replace("/", "-") + ".pdf", IDDEEA + file)))
    for issue, akt in spec.get("akt", {}).items():
        number, year = issue.split("/")
        lines = page_lines(raw(f"akt-{number}-{year}.html", AKT + akt), issue)
        texts[issue], after = body(lines)
        entries = lists(after) if issue == "95/14" else []
        extra += entries
        checked = texts[issue] + [line for e in entries for p in e["paragraphs"] for line in p.split("\n")]
        problems += compare(slug, issue, checked, raw(f"{number}-{year}.pdf", ISSUE.format(number, year)))
    first, *later = texts
    articles = split(texts[first]) + extra
    if [a["article"] for a in articles if a["article"].startswith("čl.")] != [f"čl. {n}" for n in range(1, spec["articles"] + 1)]:
        problems.append(f"{slug}: unexpected articles {[a['article'] for a in articles]}")
    if later:
        edits = json.loads((HERE / "amendments" / f"state-{slug}.json").read_text(encoding="utf8"))
        for edit in edits:
            source = squeeze(" ".join(texts[edit["by"].split(" ")[0]]))
            problems += [f"{slug} {edit['by']}: not in the amending act: {t!r}" for t in texts_of(edit) if squeeze(t) not in source]
        amend.apply(articles, edits)
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": "bylaw", "gazette": "Službeni glasnik BiH " + ", ".join(texts),
        "source_urls": urls,
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(articles),
        "published": {"issue": first, "date": spec["date"], "source": "the gazette's act list (sluzbenilist.ba, read with "
                      "gazette_toc.py)"} if "date" in spec else
        {"issue": first, "date": "2002-12-24", "source": "the page header of IDDEEA's copy ('Broj 39, Utorak, 24.prosinca 2002.Godine')"},
        "notes": NOTES[slug],
    }
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"corpus/state/{slug}: {meta['articles']} articles")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    offline = parser.parse_args().offline
    with ProcessPoolExecutor(4) as pool:
        problems = [p for found in pool.map(build, ACTS, [offline] * len(ACTS)) for p in found]
    print("\n".join(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
