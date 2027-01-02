#!/usr/bin/env python3
"""Ingests the FBiH laws on patients' rights (40/10), on doctors (56/13) and on nursing and midwifery (43/13), the rulebook on
consent forms (95/13) (MH-3091) and the rulebook on the medical consilium (55/13; MH-3329), Službene novine FBiH.

  python3 scripts/corpus/fbih_health_workers.py [--offline] [--dump] [--only SLUG]

- 56/13 and 43/13: gazette pages of the Federal Ministry of Health; the Bosnian text, compared on every run with the Croatian and the
  Serbian one (articles, paragraphs, list items, numbers) but for the differences in KNOWN, each read in the text.
- 40/10: the Bosnian text of the whole gazette issue, whose text layer loses word spaces, with the spaces of a retyped copy; the two
  must agree letter for letter apart from list dashes (as fbih_pharmacy.py, from the same issue).
- 95/13: gazette pages of the Ministry of Health of Kanton Sarajevo; its two forms are pictures, transcribed by hand.
- 55/13: gazette pages 29-30, same ministry: the Bosnian text whole, compared with the Serbian one, which the pages hold from čl. 8.

Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import hashlib
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fbih_pharmacy  # noqa: E402
import pdf_text  # noqa: E402
import yu_font  # noqa: E402
from fbih_forests import fetch  # noqa: E402
from fbih_health_records import logical, shape, split  # noqa: E402
from fbih_health_workers_notes import CONSENT, COUNCIL, DOCTORS, NURSES, PATIENTS  # noqa: E402
from fbih_pharmacy_rulebooks import dump, fix_once  # noqa: E402
from fetch_act import ARTICLE, ROOT, check_sequence, count_articles  # noqa: E402

FMOH = "https://fmoh.gov.ba/uploads/files/"
KS = "https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/"
FORMS = HERE / "transcribed" / "fbih-pravilnik-o-obrascu-saglasnosti-95-13-prilozi.txt"
FORMS_SHA256 = "0dea4bd10f6d33b52dabcce4436a4d2315088f37f29f415bb1a5fec537555c1c"
SPECIAL = "Obaveze liječnika iz posebnih oblasti"
ACTS = {
    "zakon-o-pravima-obavezama-i-odgovornostima-pacijenata": {
        "title": "Zakon o pravima, obavezama i odgovornostima pacijenata", "issue": "40/10", "date": "2010-07-14", "articles": 83, "notes": PATIENTS,
        "files": {"40-10.pdf": fbih_pharmacy.GAZETTE_URL, "40-10-copy.pdf": KS + "Zakon%2520o%2520pravima%252C%2520obavezama%2520i%2520"
                  "odgovornostima%2520pacijenata%2520SlnFBiH%252040-10.pdf"}},
    "zakon-o-lijecnistvu": {
        "title": "Zakon o liječništvu", "issue": "56/13", "date": "2013-07-19", "articles": 69, "notes": DOCTORS,
        "files": {"56-13.pdf": FMOH + "Zakon_o_lijecnistvu_56_13.pdf"}},
    "zakon-o-sestrinstvu-i-primaljstvu": {
        "title": "Zakon o sestrinstvu i primaljstvu", "issue": "43/13", "date": "2013-06-05", "articles": 53, "notes": NURSES,
        "files": {"43-13.pdf": FMOH + "Zakon_o_sestrinstvu_i_primaljstvu_43_13.pdf"}},
    "pravilnik-o-obrascu-saglasnosti-odnosno-pristanka-pacijenta-na-predlozenu-medicinsku-mjeru": {
        "title": "Pravilnik o obrascu saglasnosti, odnosno pristanka pacijenta na predloženu medicinsku mjeru, te obrascu izjave o odbijanju "
                 "pojedine medicinske mjere", "issue": "95/13", "date": "2013-11-29", "articles": 9, "notes": CONSENT, "rank": "bylaw",
        "files": {"95-13.pdf": KS + "PRISTANAK%2520PAC%252095-13.pdf"}},
    "pravilnik-o-postupku-i-nacinu-rada-lijecnickog-konzilija": {
        "title": "Pravilnik o postupku i načinu rada liječničkog konzilija", "issue": "55/13", "date": "2013-07-17", "articles": 14,
        "notes": COUNCIL, "rank": "bylaw", "source_issue": "MH-3329",
        "files": {"55-13.pdf": KS + "lijecnicki%2520konzilij%252055-13.pdf"}},
}
# Lines as pdf_text gives them, set back to the page's (old, new); each must occur exactly once in the text of its version.
FIXES = {
    "56/13": {
        "bs": [("konsultantski rad stranacaliječnika u zdravstvenim ustanovama tercijarne", "konsultantski rad stranaca-liječnika u zdravstvenim ustanovama tercijarne"),
               ("konsultantski rad stranacaliječnika u zdravstvenim ustanovama sekundarne", "konsultantski rad stranaca-liječnika u zdravstvenim ustanovama sekundarne"),
               ("lice koje angažira strancaliječnika.", "lice koje angažira stranca-liječnika."),
               ("traži angažiranje strancaliječnika,", "traži angažiranje stranca-liječnika,"),
               ("uvjeta za rad strancaliječnika", "uvjeta za rad stranca-liječnika"),
               ("stranca-liječnika i strancaliječnika", "stranca-liječnika i stranca-liječnika"),
               ("propisima o zdravstvenoj zaštiti. Zdravstvene ustanove i zdravstveni radnici", "propisima o zdravstvenoj zaštiti.\nZdravstvene ustanove i zdravstveni radnici"),
               ("7) i\n11) ovog zakona", "7) i 11) ovog zakona"),
               (f"{SPECIAL}\nPlaniranje porodice", f"{SPECIAL} / Planiranje porodice")],
    },
    "43/13": {
        "bs": [("ginekološkoakušerskog/primaljskog", "ginekološko-akušerskog/primaljskog"),
               ("ginekološko-akušerskog/ primaljskog", "ginekološko-akušerskog/primaljskog"),
               ("dijagnostičko- terapeutskom", "dijagnostičko-terapeutskom"),
               ("inostranstvu\n- može joj biti", "inostranstvu - može joj biti")],
    },
}
VERSIONS = {"bs": ("I. OSNOVNE ODREDBE", "\nPredsjedavajući Doma"), "hr": ("I. TEMELJNE ODREDBE", "\nPredsjedatelj Doma"),
            "sr": ("I - ОСНОВНЕ ОДРЕДБЕ", "\nПредсједaвaјући Домa")}
# Differences of the other versions, read in the text: (issue, version, article) -> what they are.
KNOWN = {
    ("56/13", "hr", "čl. 58"): "st. 2 and 3 printed as one paragraph",
    ("56/13", "sr", "čl. 58"): "st. 2 and 3 printed as one paragraph",
    ("56/13", "hr", "čl. 62"): "an item runs over two lines",
    ("56/13", "sr", "čl. 11"): "a paragraph runs over two lines",
    ("43/13", "hr", "čl. 39"): "a line starts with a dash",
    ("43/13", "sr", "čl. 35"): "the sentence after 'пацијента.' in the fifth dash is on a line of its own",
    ("43/13", "sr", "čl. 48"): "'алинеја друга', 'трећа' in words",
}
OPEN_END = "ovimzakonomČlan53."   # 40/10 čl. 52 st. 2 has no full stop, so pdf_text joins the next heading to it


def sections(articles: list[dict]) -> list[dict]:
    """Moves a title printed above an article from the end of the one before to the `section` of those it stands over. A title
    below a part title belongs to the first article of that part."""
    section = part = pending = ""
    out = []
    for i, a in enumerate(articles):
        if a["part"] != part:
            part, section = a["part"], ""
        section = pending or section
        last = a["paragraphs"][-1]
        pending = last if i + 1 < len(articles) and len(a["paragraphs"]) > 1 and "\n" not in last and last[-1] not in ".;:" else ""
        out.append({"article": a["article"], "part": part, **({"section": section} if section else {}),
                    "paragraphs": a["paragraphs"][:-1] if pending else a["paragraphs"]})
    return out


def ministry(raw: bytes, issue: str) -> list[dict]:
    text = "\n".join(pdf_text.pdf_lines(raw, ARTICLE))
    read = {}
    for key, (first, last) in VERSIONS.items():
        if text.count(f"\n{first}\n") != 1:
            raise SystemExit(f"{issue} {key}: the first part title is not there once")
        start = text.index(f"\n{first}\n") + 1
        block = re.sub(r"(?m)^([IVX]+) ?[-–] ?(?=\S)", r"\1. ", text[start:text.index(last, start)])
        read[key] = sections(split(logical(fix_once(block, FIXES[issue].get(key, [])).split("\n"))))
    problems, seen = [], set()
    for key in ("hr", "sr"):
        if [a["article"] for a in read[key]] != [a["article"] for a in read["bs"]]:
            problems.append(f"{key}: other articles")
        for a, b in zip(read["bs"], read[key]):
            if shape(a) != shape(b) or ("section" in a) != ("section" in b):
                seen.add((issue, key, a["article"]))
                if (issue, key, a["article"]) not in KNOWN:
                    problems.append(f"{issue} {key} {a['article']}: {shape(a)} / {shape(b)} {a.get('section')} / {b.get('section')}")
    problems += [f"{k}: in KNOWN, but no difference" for k in KNOWN if k[0] == issue and k not in seen]
    if problems:
        raise SystemExit("\n".join(problems))
    return read["bs"]


def patients(raw: bytes, copy: bytes) -> list[dict]:
    lines = [fbih_pharmacy.squash(fbih_pharmacy.plain(x)) for x in yu_font.decode("\n".join(pdf_text.pdf_lines(raw))).split("\n")]
    # The Serbian text prints the same title of part I and nearly the same čl. 1; its part II is 'PRINCIPI'.
    starts = [i for i, x in enumerate(lines) if x == "I.OSNOVNEODREDBE" and "II.NAČELA" in lines[i:i + 40]
              and "pacijenata" in "".join(lines[i:i + 4])]
    if len(starts) != 1:
        raise SystemExit(f"40/10: {len(starts)} Bosnian versions found")
    lines = lines[starts[0]:]
    lines = lines[:next(i for i, x in enumerate(lines) if x.startswith("Predsjedavajući"))]
    lines = fix_once("\n".join(lines), [(OPEN_END, OPEN_END.replace("Član", "\nČlan"))]).split("\n")
    text = "\n".join(pdf_text.pdf_lines(copy))
    start = text.index("\nI. OSNOVNE ODREDBE\n")
    spaced = fbih_pharmacy.respace(lines, text[start:text.index("\nPredsjedavajući Doma", start)])
    # a citation broken after a comma ('čl. 13.,' / '14. i 15.') goes on in the next line
    articles = split(re.sub(r"(?<=\d\.,)\n(?=\d+\.)|(?<=člana)\n(?=\d)", " ", "\n".join(fbih_pharmacy.logical_lines(spaced))).split("\n"))
    # čl. 52 st. 2: put a full stop while the titles are read, so that it is not taken for one
    warning = next(a for a in articles if a["article"] == "čl. 52")["paragraphs"]
    if not warning[1].endswith("u skladu sa ovim zakonom"):
        raise SystemExit("40/10: čl. 52 st. 2 is another text")
    warning[1] += "."
    articles = sections(articles)
    warning = next(a for a in articles if a["article"] == "čl. 52")["paragraphs"]
    warning[1] = warning[1][:-1]
    return articles


def consent(raw: bytes) -> list[dict]:
    text = "\n".join(pdf_text.pdf_lines(raw, ARTICLE))
    start = text.index("\nI - OPĆE ODREDBE\n") + 1
    block = re.sub(r"(?m)^([IVX]+) - (?=\S)", r"\1. ", text[start:text.index("\nBroj 01-37-6560/13", start)])
    articles = split(logical(block.split("\n")))
    for a in articles:
        a["part"] = re.sub(r"^([IVX]+)\. ", r"\1 - ", a["part"])
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    pictures = hashlib.sha256()
    for page in list(reader.pages)[1:]:
        for name, item in sorted(page["/Resources"]["/XObject"].items()):
            if item.get_object()["/Subtype"] == "/Image":
                pictures.update(item.get_object()._data)
    if pictures.hexdigest() != FORMS_SHA256:
        raise SystemExit(f"95/13: the forms are other pictures than the transcribed ones: {pictures.hexdigest()}")
    for form in FORMS.read_text(encoding="utf8").split("=== ")[1:]:
        head, *rows = form.strip().split("\n")
        name, heading = head.split(" | ")
        articles.append({"article": name, "part": "", "heading": heading, "paragraphs": rows})
    for a in articles:
        if not a["part"]:
            del a["part"]
    return articles


def council(raw: bytes) -> list[dict]:
    text = "\n".join(pdf_text.pdf_lines(raw, ARTICLE))

    def version(first: str, last: str, fixes=()) -> list[dict]:
        start = text.index(first) + 1
        return split(logical(re.sub(r"(?m)^([IVX]+) - (?=\S)", r"\1. ", fix_once(text[start:text.index(last, start)], list(fixes))).split("\n")))

    # the running header of p. 30 stands inside čl. 6 st. 2; the two numbered titles would be read as list items
    articles = version("\nI - OPĆE ODREDBE\nČlan 1.", "\nBroj 01-37-3695/13", [
        (" Broj 55 - Stranica 30 SLUŽBENE NOVINE FEDERACIJE BiH Srijeda, 17. 7. 2013.\n", " "),
        ("\n1. Redovni postupak\n", "\n"), ("\n2. Hitni postupak\n", "\n")])
    serbian = version("\nЧлан 8.\n", "\nБрој 01-37-3695/13")
    for a, b in zip(articles[7:], serbian, strict=True):
        if a["article"] != b["article"] or shape(a) != shape(b):
            raise SystemExit(f"55/13 {a['article']}: {shape(a)} / {shape(b)}")
    out = []
    for a in articles:
        n = int(a["article"][4:])
        section = "1. Redovni postupak" if n in (4, 5) else "2. Hitni postupak" if n in (6, 7, 8) else ""
        out.append({"article": a["article"], "part": re.sub(r"^([IVX]+)\. ", r"\1 - ", a["part"]), **({"section": section} if section else {}),
                    "paragraphs": a["paragraphs"]})
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDFs in raw/ instead of downloading them")
    parser.add_argument("--dump", action="store_true", help="print the articles instead of writing them")
    parser.add_argument("--only", choices=ACTS)
    args = parser.parse_args()
    for slug, act in ACTS.items():
        if args.only and slug != args.only:
            continue
        folder = ROOT / "corpus" / "fbih" / slug
        (folder / "raw").mkdir(parents=True, exist_ok=True)
        raws = []
        for name, url in act["files"].items():
            path = folder / "raw" / name
            if not args.offline:
                path.write_bytes(fetch(url)[0])
            raws.append(path.read_bytes())
        law = act.get("rank", "law") == "law"
        articles = patients(*raws) if len(raws) == 2 else ministry(raws[0], act["issue"]) if law else (
            council if act["issue"] == "55/13" else consent)(raws[0])
        if args.dump:
            dump([{"part": "", **a} for a in articles])
            continue
        if check_sequence([a for a in articles if a["article"].startswith("čl.")]) or count_articles(articles) != act["articles"]:
            raise SystemExit(f"{slug}: irregular article sequence")
        path = folder / "meta.json"
        old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
        meta = {
            "title": act["title"], "jurisdiction": "fbih", "rank": act.get("rank", "law"),
            "gazette": f"Službene novine Federacije BiH {act['issue']}", "source_urls": list(act["files"].values()),
            "fetched_at": old["fetched_at"] if args.offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": count_articles(articles), **({"paragraphs_by_position": True} if law else {}),
            "notes": act["notes"],
            "published": {"issue": act["issue"], "date": act["date"],
                          "source": f"act list of Službene novine FBiH {act['issue']} on sluzbenilist.ba (gazette_toc.py, {act.get('source_issue', 'MH-3091')})"},
        }
        (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
        path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
