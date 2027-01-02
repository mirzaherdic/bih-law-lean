#!/usr/bin/env python3
"""Ingests four rulebooks of the FBiH Minister of Health on blood and transfusion (MH-3342).

  python3 scripts/corpus/fbih_blood_bylaws.py [--offline] [--dump] [--only quality|technical|tracking|education]

- quality: Pravilnik o osiguranju kvaliteta i sigurnosti krvi i krvnih sastojaka, Službene novine FBiH 78/11
- technical: Pravilnik o posebnim tehničkim zahtjevima za krv i krvne sastojke, 78/11, with 79/14 applied
- tracking: Pravilnik o sistemu praćenja krvi i krvnih sastojaka i ozbiljnih štetnih događaja i … reakcija, 78/11
- education: Pravilnik o edukaciji u oblasti transfuzijske medicine za medicinske sestre/tehničare …, 29/11

Gazette pages of the Ministry of Health of Kanton Sarajevo in the old Yugoslav font (word gaps of 0.12); 79/14 has an ordinary text layer.
The annexes are pictures (JPEG, stored upside down) and were transcribed by hand into `transcribed/fbih-…-prilozi.txt`: '=== Prilog N | title',
then one paragraph per line, '+ ' for an item of the line before. The law and the premises rulebook: fbih_blood_transplantation.py.
"""
import argparse
import datetime as dt
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import yu_font  # noqa: E402
from fbih_blood_bylaws_notes import NOTES  # noqa: E402
from fbih_blood_transplantation import HEADING, PART, block, logical, text_of  # noqa: E402
from fbih_pharmacy_rulebooks import dump, fix_once, squash  # noqa: E402
from fetch_act import ROOT, check_sequence, count_articles, download  # noqa: E402

KS = "https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/"
URLS = {
    "quality-78-11": KS + "broj%252078%2520od%252011%2520sigurnost%2520krvi.pdf",
    "technical-78-11": KS + "broj%252078%2520od%252011%2520zahtjevi%2520krvi.pdf",
    "technical-79-14": KS + "izmjena_pravilnika_o_krvi.pdf",
    "tracking-78-11": KS + "broj%252078%2520od%252011%2520sistem%2520pra%25C4%2587enja.pdf",
    "education-29-11": KS + "23%2520broj%252029%2520od%252011.pdf",
}
ITEM = re.compile(r"[-–•] ?\S|\d{1,2}[.)] ?[^\W\d]|\([a-f]\) ")
SECTIONS = {
    "quality": ("Prostor za davaoce krvi", "Prostor za prikupljanje krvi", "Prostor za testiranje i preradu krvi", "Prostor za čuvanje",
                "Prostor za odlaganje otpada", "Prikladnost davaoca", "Prikupljanje krvi i krvnih sastojaka", "Laboratorijsko testiranje",
                "Prerada i validacija", "Označavanje"),
    "technical": ("1. Informacije koje se pružaju potencijalnom davaocu", "2. Informacije koje se traže od potencijalnog davaoca",
                  "3. Pregled davaoca"),
    "tracking": (), "education": (),
}
# The two tables of čl. 19, whose cells the text layer runs together; build() checks that the words are the page's.
STORAGE = """Uslovi čuvanja krvnih sastojaka u tekućem stanju su:
Sastojak | Temperatura na kojoj se čuva | Maksimalno vrijeme čuvanja
Koncentrati eritrocita i puna krv (ako se upotrebljava za transfuziju kao puna krv) | +2 do +6 °C | 28 do 49 dana, ovisno o postupcima \
primijenjenim za prikupljanje, preradu i pohranu
Koncentrati trombocita | +20 do +24 °C | 5 dana; mogu se čuvati 7 dana ovisno o otkrivanju ili smanjenju kontaminacije bakterijama
Koncentrati granulocita | +20 do +24 °C | 24 sata
Uslovi čuvanja za krvne sastojke pohranjene zamrzavanjem (krioprezervacijom) su:
Krvni sastojak | Uslovi i trajanje čuvanja
Koncentrati eritrocita | Do 30 godina, ovisno o postupcima prikupljanja, prerade i pohranjivanja
Koncentrati trombocita | Do 24 mjeseci, ovisno o postupcima prikupljanja, prerade i pohranjivanja
Plazma i krioprecipitat | Do 36 mjeseci, ovisno o postupcima prikupljanja, prerade i pohranjivanja
Krioprezervirani koncentrati eritrocita i trombocita moraju se nakon otapanja prirediti (resuspendovati) u prikladnom mediju. \
Dopušteno razdoblje čuvanja nakon otapanja ovisi o upotrijebljenoj metodi."""
# Lines as pdf_text and yu_font give them, set back to the page's text; each must occur exactly once.
FIXES = {
    "quality": [("V. P R O S TO R I", "V. PROSTORI"), ("– odjel, –datum,", "– odjel,\n– datum,")],
    "technical": [("suspenziju.\nOvaj postupak", "suspenziju. Ovaj postupak"), ("članom 28.\nZakona.", "članom 28. Zakona.")],
    "tracking": [("fadžom", "faxom")],     # the font draws x as x (width 500, as in Times), not as 'dž'
    "education": [("praktičnog dijela,\nodnosno", "praktičnog dijela, odnosno")],
}
ACTS = {   # slug, title, gazette, first and last line, articles, published, annex transcription
    "quality": ("pravilnik-o-osiguranju-kvaliteta-i-sigurnosti-krvi-i-krvnih-sastojaka",
                "Pravilnik o osiguranju kvaliteta i sigurnosti krvi i krvnih sastojaka", "78/11",
                "I. OPŠTE ODREDBE", "Broj 01-37-8005-2/11", 75, ("78/11", "2011-11-16"), "osiguranju-kvaliteta-krvi-78-11"),
    "technical": ("pravilnik-o-posebnim-tehnickim-zahtjevima-za-krv-i-krvne-sastojke",
                  "Pravilnik o posebnim tehničkim zahtjevima za krv i krvne sastojke", "78/11, 79/14",
                  "I. OPŠTE ODREDBE", "Broj 01-37-8005-1/11", 23, ("78/11", "2011-11-16"), "posebnim-tehnickim-zahtjevima-za-krv-78-11"),
    "tracking": ("pravilnik-o-sistemu-pracenja-krvi-i-krvnih-sastojaka-i-ozbiljnih-stetnih-dogadjaja-i-ozbiljnih-stetnih-reakcija",
                 "Pravilnik o sistemu praćenja krvi i krvnih sastojaka i ozbiljnih štetnih događaja i ozbiljnih štetnih reakcija", "78/11",
                 "I. OPĆE ODREDBE", "Broj 01-37-8005-3/11", 18, ("78/11", "2011-11-16"), "sistemu-pracenja-krvi-78-11"),
    "education": ("pravilnik-o-edukaciji-u-oblasti-transfuzijske-medicine-za-medicinske-sestre-tehnicare-i-laboratorijske-tehnicare",
                  "Pravilnik o edukaciji u oblasti transfuzijske medicine za medicinske sestre/tehničare i laboratorijske tehničare", "29/11",
                  "I. OSNOVNE ODREDBE", "Broj 01-37-3256/11", 16, ("29/11", "2011-05-25"), "edukaciji-transfuzijska-medicina-29-11"),
}
PUBLISHED = {
    "78/11": "date on the gazette pages and in the issue list on sluzbenilist.ba, whose act list of 78/11 leaves the Ministry's rulebooks out (MH-3342)",
    "29/11": "act list of Službene novine FBiH 29/11 on sluzbenilist.ba (gazette_toc.py, MH-3342)",
}


def split(name: str, lines: list[str]) -> list[dict]:
    """The articles; a title between articles stands right before a heading and is in SECTIONS, each once."""
    articles: list[dict] = []
    part = section = ""
    used = []
    for i, line in enumerate(lines):
        if PART.fullmatch(line) and line.isupper():
            part, section = line, ""
        elif line in SECTIONS[name] and HEADING.fullmatch(lines[i + 1]):
            section = line
            used.append(line)
        elif m := HEADING.fullmatch(line):
            articles.append({"article": f"čl. {m[1]}", "part": part, **({"section": section} if section else {}), "paragraphs": []})
        elif ITEM.match(line) and articles[-1]["paragraphs"]:
            articles[-1]["paragraphs"][-1] += "\n" + line
        else:
            articles[-1]["paragraphs"].append(line)
    if tuple(used) != SECTIONS[name]:
        raise SystemExit(f"{name}: section titles found: {used}")
    return articles


def storage(articles: list[dict]) -> None:
    """Writes the tables of čl. 19 row by row, after checking them against the page's words."""
    article = next(a for a in articles if a["article"] == "čl. 19")

    def letters(text: str) -> Counter:
        return Counter(squash(text.replace("|", "").replace("/C", "°C")))
    if letters("".join(article["paragraphs"])) != letters(STORAGE):
        raise SystemExit("čl. 19: the tables are not the page's")
    first, second = STORAGE.split("\nUslovi čuvanja za")
    article["paragraphs"] = [first, "Uslovi čuvanja za" + second]


def annexes(file: str) -> list[dict]:
    out: list[dict] = []
    for line in (HERE / "transcribed" / f"fbih-pravilnik-o-{file}-prilozi.txt").read_text(encoding="utf8").splitlines():
        if line.startswith("=== "):
            name, heading = line[4:].split(" | ")
            out.append({"article": name, "heading": heading, "paragraphs": []})
        elif line.startswith("+ "):
            out[-1]["paragraphs"][-1] += "\n" + line[2:]
        else:
            out[-1]["paragraphs"].append(line.strip().removeprefix("| "))
    return out


def check_hours(plan: dict) -> None:
    """The hours of the education plan add up to the 40 and 60 of čl. 4, which checks the transcription."""
    text = "\n".join(plan["paragraphs"])
    theory, practice = text.split("\n2. Praktični")
    got = (sum(int(n) for n in re.findall(r"(?m)^–.*?(\d+) sat", theory)), sum(int(n) for n in re.findall(r"(?m)^2\.\d\..*?(\d+) sat", practice)))
    if got != (40, 60):
        raise SystemExit(f"hours of the plan: {got}")


def build(name: str, args: argparse.Namespace) -> None:
    slug, title, gazette, first, last, expected, (issue, date), file = ACTS[name]
    folder = ROOT / "corpus" / "fbih" / slug
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    sources = [n for n in URLS if n.startswith(name)]
    raw = {}
    for n in sources:
        path = folder / "raw" / f"{n}.pdf"
        if not args.offline:
            path.write_bytes(download(URLS[n])[0])
        raw[n] = path.read_bytes()
    text = fix_once(block(yu_font.decode(text_of(raw[sources[0]], 0.12)), first, last), FIXES[name])
    lines = "\n".join(logical(text.split("\n"))).replace("potrebe; i (f) dao", "potrebe; i\n(f) dao")   # čl. 11: two items on one line
    articles = split(name, lines.split("\n"))
    problems = check_sequence(articles)
    if problems or count_articles(articles) != expected:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, {problems}")
    added = annexes(file)
    if name == "education":
        check_hours(added[0])
    articles += added
    if name == "technical":
        storage(articles)
        whole = text_of(raw["technical-79-14"])
        law = whole[whole.index("Član 1.\nU Pravilniku o posebnim"):whole.index("\nBroj 01-37-6183/14")]
        edits = json.loads((HERE / "amendments" / f"fbih-{slug}.json").read_text(encoding="utf8"))
        for e in edits:
            if squash(e["text"].replace("|", "")) not in squash(law):
                raise SystemExit(f"{e['by']}: not in the amending act as given: {e['text']}")
        amend.apply(articles, edits)
        if not args.dump:
            final = [{"act": "79/14", "title": "Pravilnik o izmjeni Pravilnika o posebnim tehničkim zahtjevima za krv i krvne sastojke",
                      "number": "01-37-6183/14", "article": "čl. 2", "paragraphs": [law.split("\nČlan 2.\n")[1]],
                      "source": URLS["technical-79-14"], "issue": "MH-3342"}]
            (folder / "amending_acts.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in final), encoding="utf8")
    if args.dump:
        for a in articles:
            a.setdefault("part", "")
        dump(articles)
        return
    path = folder / "meta.json"
    old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": title, "jurisdiction": "fbih", "rank": "bylaw", "gazette": f"Službene novine Federacije BiH {gazette}",
        "source_urls": [URLS[n] for n in sources],
        "fetched_at": old["fetched_at"] if args.offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": expected, "paragraphs_by_position": True, "notes": NOTES[name],
        "published": {"issue": issue, "date": date, "source": PUBLISHED[issue]},
    }
    meta |= {k: old[k] for k in ("validity", "norms_partial") if k in old}
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"fbih/{slug}: {expected} articles, {len(articles) - expected} annexes")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDFs in raw/ instead of downloading them")
    parser.add_argument("--dump", action="store_true", help="print the articles instead of writing them")
    parser.add_argument("--only", choices=ACTS)
    args = parser.parse_args()
    for name in ACTS:
        if args.only in (None, name):
            build(name, args)
    return 0


if __name__ == "__main__":
    sys.exit(main())
