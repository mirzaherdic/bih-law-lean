#!/usr/bin/env python3
"""Ingests the RS law on foreign exchange (96/03 to 107/24), an excerpt, and its implementing acts (MH-3147).

  python3 scripts/corpus/rs_foreign_exchange.py [--offline] [--only KEY]

  law       Zakon o deviznom poslovanju: the articles an official text gives in their present wording. The base text of 2003
            (96/03) is on no reachable official site, so the articles nothing has reworded since are left out (LEFT_OUT).
            From the annex of the Government's bill of 2024 ("Tekst predloženih izmjena i dopuna ugrađen u tekst Zakona"),
            corrected to the law as adopted (CORRECTIONS), and from the amending laws (FROM_AMENDMENTS). check_law() finds
            every passage the laws of 2009-2024 inserted in the result.
  cash      Уредба о физичком преносу готовине (20/26), gazette PDF with a text layer
  accounts  Уредба о условима за отварање девизног рачуна у иностранству (92/15, 66/16, 29/21, 25/22), scans transcribed in
            scripts/corpus/transcribed/, amendments applied by amend.py
  payments  Одлука о плаћању и наплати у ефективном страном новцу … (46/15), a scan, transcribed
  reports   Правилник о извјештавању о кредитним пословима са иностранством (5/26), a scan, transcribed

Sources, and what was not found: corpus/sources/rs--banking.md. --offline reads the originals already in corpus/rs/<slug>/raw/.
Python 3 standard library and the vendored pypdf wheel (pdf_text.py).
"""
import argparse
import datetime as dt
import io
import json
import re
import subprocess
import sys
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import amend  # noqa: E402
import doc_text  # noqa: E402
import pdf_text  # noqa: E402
from fetch_act import docx_lines, html_lines  # noqa: E402

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
ASSEMBLY = "https://www.narodnaskupstinars.net"
LAWS = ASSEMBLY + "/la/akti/usvojeni-zakoni/"
FILES = ASSEMBLY + "/sites/default/files/upload/dokumenti/akti/"
TAX = "https://poreskaupravars.org/wp-content/uploads/"
TAX_PAGE = "https://poreskaupravars.org/propisi-o-deviznom-poslovanju-2/"
TOC = "issue list and table of contents of Službeni glasnik Republike Srpske on online.slglasnik.org (gazette_toc.py, MH-3147)"
CYR = dict(zip("абвгд", "abvgd"))

LAW = "zakon-o-deviznom-poslovanju"
LAW_RAW = {   # file in raw/: address
    "bill-2024.zip": FILES + "zakoni_u_proceduri/pr_zak_o_izmj_i_dop_zak_o_deviznom_posl.zip",
    "107-24.zip": FILES + "usvojeni_zakoni/lat_zakon_o_izmj_i_dop_zakona_o_deviznom_poslovanju_la.zip",
    "20-18.zip": FILES + "usvojeni_zakoni/Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20deviznom%20poslovanju_la.zip",
    "20-14.zip": FILES + "usvojeni_zakoni/Zakon_o_imj_i_dop_Zakona_o_deviznom_poslovanju_0.zip",
    "92-09.html": LAWS + "zakon-o-izmjenama-i-dopunama-zakona-o-deviznom-poslovanju",
    "123-06.html": LAWS + "zakon-o-izmjenama-zakona-o-deviznom-poslovanju",
}
# Articles whose present wording one amending law gives whole. The third value: the kind of list number its web page lost.
FROM_AMENDMENTS = [
    ("92-09.html", "7a", "1)"), ("20-14.zip", "9", ""), ("92-09.html", "19a", ""), ("92-09.html", "19b", ""),
    ("92-09.html", "19v", ""), ("92-09.html", "19g", ""), ("20-18.zip", "41a", ""), ("92-09.html", "53", ""),
    ("92-09.html", "53a", ""), ("92-09.html", "57", ""), ("92-09.html", "60v", "1."), ("92-09.html", "66a", ""),
    ("92-09.html", "66b", ""),
]
DELETED = {"10": "107/24 čl. 5", "11": "107/24 čl. 5", "13": "20/14 čl. 5", "54": "107/24 čl. 25", "58": "20/18 čl. 5"}
LEFT_OUT = [[1, 1], [5, 6], [8, 8], [12, 12], [17, 17], [20, 23], [25, 32], [34, 39], [42, 43], [47, 47], [49, 49], [52, 52],
            [55, 56], [61, 66]]
# Where the annex of the bill does not print what the adopted laws say: (article, printed, adopted).
CORRECTIONS = [
    ("čl. 24", "način za otvaranje deviznih računa", "način otvaranja deviznih računa"),        # 20/14 čl. 8, 107/24 čl. 13
    ("čl. 60", "suprotno članu 19g. st. 2. i 3. ovog zakona", "suprotno članu 19g. stav 2. ovog zakona"),        # 92/09 čl. 15
]
ITEM = re.compile(r"^(\d{1,2}[.)]|[a-zа-џ]\)|[-–]) ?\S")
ARTICLE = re.compile(r"^[“„\"]?(?:Član|Члан) (\d+[a-zа-џ]?)\.\s*$")


def fetch(url: str) -> bytes:
    return subprocess.run(["curl", "-fsSL", "--retry", "3", "-A", "Mozilla/5.0 (X11; Linux x86_64) Chrome/130", url],
                          check=True, capture_output=True).stdout


def raw(slug: str, name: str, url: str, offline: bool) -> bytes:
    path = ROOT / "corpus/rs" / slug / "raw" / name
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(fetch(url))
    return path.read_bytes()


def squeeze(text: str) -> str:
    return re.sub(r"\s+", " ", text.replace("\xa0", " ")).strip()


def word_lines(data: bytes) -> list[str]:
    """The lines of the Word file in one of the Assembly's zips."""
    with zipfile.ZipFile(io.BytesIO(data)) as z:
        name = next(n for n in z.namelist() if n.lower().endswith((".doc", ".docx")))
        data = z.read(name)
    lines = docx_lines(data, word_numbering=True) if name.endswith("x") else doc_text.doc_paragraphs(data)
    return [s for line in lines for part in str(line).split("\n") if (s := squeeze(part))]


def paragraphs(lines: list[str], one: bool = False) -> list[str]:
    """Paragraphs as printed, list items joined to theirs by a line break. one: the whole article is one paragraph."""
    out: list[str] = []
    for line in lines:
        if out and (one or ITEM.match(line)):
            out[-1] += "\n" + line
        else:
            out.append(line)
    return out


def by_article(lines: list[str]) -> dict[str, list[str]]:
    """Lines of each article by its number; lines before the first are under ''. The last entry of a number wins."""
    out: dict[str, list[str]] = {"": []}
    now = ""
    for line in lines:
        m = ARTICLE.match(line)
        if m:
            now = m.group(1)
            out[now] = []
        else:
            out[now].append(line)
    return out


def number_items(lines: list[str], mark: str) -> list[str]:
    """Numbers put back before list items whose web page lost them: a line opening with a small letter is an item."""
    out, n = [], 0
    for line in lines:
        n = n + 1 if line[0].islower() else 0
        out.append(f"{n}{mark[-1]} {line}" if n else line)
    return out


def plain(text: str) -> str:
    """For comparing wording: quotation marks, dashes, list marks and spacing aside."""
    text = re.sub(r"[“”„\"’‘']", "", text).replace("–", "-").replace("−", "-")
    return re.sub(r"\s+", " ", text)


def law_articles(texts: dict[str, list[str]]) -> list[dict]:
    bill = texts["bill-2024.zip"]
    start = next(i for i, s in enumerate(bill) if "ugrađen u tekst" in s)
    annex = by_article(bill[start + 1:])
    titles = {   # titles the annex prints, kept on the article below them only: the articles between are missing
        "3": {"part": "II - OSNOVNE ODREDBE", "section": "Plaćanje, naplaćivanje i prenos u sredstvima plaćanja"},
        "14": {"section": "Plaćanje, naplaćivanje i prenos po kapitalnim poslovima"},
        "41": {"section": "Sprečavanje pranja novca"},
        "44": {"part": "VI – KONTROLA DEVIZNOG POSLOVANJA"},
    }
    printed = {t for v in titles.values() for t in v.values()}
    texts_of: dict[str, list[str]] = {}
    for number, lines in annex.items():
        if not number:
            continue
        lines = [s for s in lines if s not in printed]
        texts_of[number] = ["(brisano)"] if number in DELETED else paragraphs(lines, one=number == "2")
    for file, number, mark in FROM_AMENDMENTS:
        whole = f"Član {number}. mijenja se i glasi:"   # else a new article, under its own number in the amending law
        source = texts[file]
        at = next((i for i, s in enumerate(source) if s == whole), None)
        lines = by_article(source)[number] if at is None else source[at + 1:]
        end = next((i for i, s in enumerate(lines) if re.search(r"[“”\"]\.?$", s)), len(lines) - 1)
        lines = lines[:end + 1]
        lines[0] = lines[0].lstrip("„“\"")
        lines[-1] = re.sub(r"[“”\"]\.?$", "", lines[-1])
        texts_of[number] = paragraphs(number_items(lines, mark) if mark else lines)
    for number in DELETED:
        texts_of[number] = ["(brisano)"]
    order = {c: i for i, c in enumerate(["", "a", "b", "v", "g", "d"])}
    out = []
    for number in sorted(texts_of, key=lambda n: (int(re.match(r"\d+", n)[0]), order[re.sub(r"\d", "", n)])):
        out.append({"article": f"čl. {number}", **titles.get(number, {}), "paragraphs": texts_of[number]})
    amend.apply(out, [{"op": "replace", "by": "adopted law", "article": a, "old": old, "new": new}
                      for a, old, new in CORRECTIONS]
                + [{"op": "replace", "by": "20/14 čl. 10", "article": "čl. 57", "old": "(član 7. stav 5)", "new": "(član 7. stav 8)"}])
    return out


def check_law(articles: list[dict], texts: dict[str, list[str]]) -> list[str]:
    """Every passage in quotation marks that the laws 107/24, 20/18 and 20/14 insert, missing from the result."""
    have = plain(" ".join(p for a in articles for p in a["paragraphs"]))
    missing = []
    for file in ("107-24.zip", "20-18.zip", "20-14.zip"):
        body = " ".join(texts[file])
        for old, new in re.findall(r"(?:(riječi?|broj): „[^“”]*[“”] (?:zamjenjuj[eu]|briš[eu]) se(?: (?:riječima|brojem):)?)?"
                                   r" ?„([^“”]{4,})[“”]", body):
            for piece in re.split(r"(?= \d{1,2}[.)] )|Član \d+[a-z]?\.", plain(new)):
                if piece.strip(" ;.,") and piece.strip(" ;.,") not in have:
                    missing.append(f"{file}: {piece.strip()[:160]}")
    return missing


def transcription(name: str, act: str = "") -> list[str]:
    """Lines of a hand transcription (scripts/corpus/transcribed/), pages joined; act: only the part under '--- act ---'."""
    lines, on = [], not act
    for line in (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines():
        if line.startswith("--- "):
            on = line == f"--- {act} ---"
        elif on and line.startswith("+CONT+ "):
            lines[-1] += " " + line[7:]
        elif on and line and not line.startswith(("#", "===")):
            lines.append(line)
    return lines


def act_articles(lines: list[str], points: bool = False) -> list[dict]:
    """preambula and articles of an act, to its line 'Број: …'. points: divided into Roman numbered points, stored 'čl. I'."""
    lines = lines[:next(i for i, s in enumerate(lines) if s.startswith("Број: "))]
    first = next(i for i, s in enumerate(lines) if (s == "I" if points else ARTICLE.match(s)))
    out = [{"article": "preambula", "paragraphs": [lines[0]]}]
    for line in lines[first:]:
        m = re.match(r"^([IVX]+)$", line) if points else ARTICLE.match(line)
        if m:
            number = "".join(CYR.get(c, c) for c in m.group(1))
            out.append({"article": f"čl. {number}", "paragraphs": []})
        elif out[-1]["paragraphs"] and ITEM.match(line) and not (points and re.match(r"^\d\)", line)):
            out[-1]["paragraphs"][-1] += "\n" + line
        else:
            out[-1]["paragraphs"].append(line)
    return out


def cash_lines(data: bytes) -> list[str]:
    """The text layer of 20/26: the masthead printed beside čl. 5 is cut out, broken lines are joined."""
    lines = [squeeze(s.replace("ﬁ", "fi")) for s in pdf_text.pdf_lines(data)]
    lines = lines[next(i for i, s in enumerate(lines) if s.startswith("На основу члана 22.")):]
    a = lines.index("СЛУЖБЕНИ ГЛАСНИК")
    b = next(i for i, s in enumerate(lines) if s.startswith("3) једнократни пренос"))
    lines = lines[:a] + lines[b:]
    out: list[str] = []
    for line in lines:
        if line.startswith("- препорука или упутница") or line.startswith("дана издавања чекова поднесе"):
            out[-1] += " " + line
        else:
            out.append(line.replace("eвра", "евра"))   # one Latin letter in čl. 10
    return out


def write(slug: str, articles: list[dict], meta: dict) -> None:
    base = ROOT / "corpus/rs" / slug
    base.mkdir(parents=True, exist_ok=True)
    meta = {"title": meta.pop("title"), "jurisdiction": "rs", "rank": meta.pop("rank", "bylaw"), "gazette": meta.pop("gazette"),
            "source_urls": meta.pop("source_urls"), "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": sum(a["article"] != "preambula" for a in articles), **meta}
    if (base / "meta.json").exists():   # keep what later stages added
        old = json.loads((base / "meta.json").read_text(encoding="utf8"))
        meta.update({k: old[k] for k in ("norms_partial", "validity") if old.get(k)})
    (base / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/rs/{slug}: {meta['articles']} articles")


def published(issue: str, date: str) -> dict:
    return {"issue": issue, "date": date, "source": TOC}


SCAN = ("Text: the gazette page, on the site of the RS Tax Administration (poreskaupravars.org, 'Прописи о девизном пословању'), a "
        "scan with no text layer; transcribed by hand from pdf.js renderings (scripts/corpus/transcribed/{}), one line per "
        "paragraph or list item. Letter-spaced and hyphenated words are joined; slips of the print are kept.")


def build_law(offline: bool) -> None:
    import rs_foreign_exchange_notes as notes
    data = {name: raw(LAW, name, url, offline) for name, url in LAW_RAW.items()}
    texts = {n: word_lines(d) if n.endswith(".zip") else [squeeze(s) for s in html_lines(d) if squeeze(s)]
             for n, d in data.items()}
    articles = law_articles(texts)
    missing = [m for m in check_law(articles, texts) if not any(k in m for k in notes.SUPERSEDED)]
    if missing:
        raise SystemExit("passages of the amending laws not in the result:\n" + "\n".join(missing))
    write(LAW, articles, {
        "title": "Zakon o deviznom poslovanju", "rank": "law",
        "gazette": "Službeni glasnik Republike Srpske 96/03, 123/06, 92/09, 20/14, 20/18, 107/24",
        "source_urls": [LAWS + "zakon-o-izmjenama-i-dopunama-zakona-o-deviznom-poslovanju-2",
                        ASSEMBLY + "/la/akti/zakoni-u-proceduri/prijedlog-zakona-o-izmjenama-i-dopunama-zakona-o-deviznom-poslovanju",
                        *LAW_RAW.values()],
        "notes": notes.LAW, "published": published("96/03", "2003-11-24"), "paragraphs_by_position": True,
        "excerpt": {"chapters": [], "left_out": LEFT_OUT, "note": notes.EXCERPT}})


def build_cash(offline: bool) -> None:
    import rs_foreign_exchange_notes as notes
    slug, url = "uredba-o-fizickom-prenosu-gotovine", TAX + "2026/03/Uredba-o-fizickom-prenosu-gotovine.pdf"
    write(slug, act_articles(cash_lines(raw(slug, "20-26.pdf", url, offline))), {
        "title": "Уредба о физичком преносу готовине", "gazette": "Službeni glasnik Republike Srpske 20/26",
        "source_urls": [url, TAX_PAGE], "notes": notes.CASH, "published": published("20/26", "2026-03-10")})


def inserted(edit: dict) -> list[str]:
    """The texts an edit brings in; "check" names the part of them the decree prints (a number it gives in words)."""
    if "check" in edit:
        return edit["check"]
    if edit["op"] == "insert_article":
        return edit["article"]["paragraphs"]
    return edit.get("paragraphs") or [edit.get("new") or edit.get("text") or ""]


def build_accounts(offline: bool) -> None:
    import rs_foreign_exchange_notes as notes
    slug = "uredba-o-uslovima-za-otvaranje-deviznog-racuna-u-inostranstvu"
    urls = {"92-15": "2025/07/1-.pdf", "66-16": "2025/07/2-1.pdf", "29-21": "2025/07/3-1.pdf", "25-22": "2025/07/4.pdf"}
    for issue, path in urls.items():
        raw(slug, issue + ".pdf", TAX + path, offline)
    articles = act_articles(transcription(f"rs-{slug}-92-15.txt"))
    edits = json.loads((HERE / "amendments" / f"rs-{slug}.json").read_text(encoding="utf8"))
    for edit in edits:   # every inserted text stands in the amending decree's transcription
        act = plain(" ".join(transcription(f"rs-{slug}-izmjene.txt", edit["by"].split()[0])))
        for text in inserted(edit):
            if plain(text) not in act:
                raise SystemExit(f"{edit['by']}: not in the decree: {text[:80]}")
    log = amend.apply(articles, edits)
    write(slug, articles, {
        "title": "Уредба о условима за отварање девизног рачуна у иностранству",
        "gazette": "Službeni glasnik Republike Srpske 92/15, 66/16, 29/21, 25/22",
        "source_urls": [TAX + p for p in urls.values()] + [TAX_PAGE],
        "notes": [*notes.ACCOUNTS, SCAN.format(f"rs-{slug}-92-15.txt and …-izmjene.txt"), "Amendments applied (amend.py, edits in "
                  f"scripts/corpus/amendments/rs-{slug}.json; every inserted text was found in the amending decree): "
                  + "; ".join(log) + "."],
        "published": published("92/15", "2015-11-10")})


def build_payments(offline: bool) -> None:
    import rs_foreign_exchange_notes as notes
    slug = "odluka-o-placanju-i-naplati-u-efektivnom-stranom-novcu-i-konvertibilnim-markama-u-gotovini-u-poslovanju-sa-nerezidentima"
    text, url = "rs-odluka-o-placanju-i-naplati-u-efektivnom-stranom-novcu-46-15.txt", TAX + "2025/07/Scan23072025.pdf"
    raw(slug, "46-15.pdf", url, offline)
    write(slug, act_articles(transcription(text), points=True), {
        "title": "Одлука о плаћању и наплати у ефективном страном новцу и конвертибилним маркама у готовини у пословању са "
                 "нерезидентима", "gazette": "Službeni glasnik Republike Srpske 46/15", "source_urls": [url, TAX_PAGE],
        "notes": [*notes.PAYMENTS, SCAN.format(text)], "published": published("46/15", "2015-06-12")})


def build_reports(offline: bool) -> None:
    import rs_foreign_exchange_notes as notes
    slug = "pravilnik-o-izvjestavanju-o-kreditnim-poslovima-sa-inostranstvom"
    text, url = f"rs-{slug}-5-26.txt", TAX + "2026/01/Scan29012026.pdf"
    raw(slug, "5-26.pdf", url, offline)
    write(slug, act_articles(transcription(text)), {
        "title": "Правилник о извјештавању о кредитним пословима са иностранством",
        "gazette": "Službeni glasnik Republike Srpske 5/26", "source_urls": [url, TAX_PAGE],
        "notes": [*notes.REPORTS, SCAN.format(text)], "published": published("5/26", "2026-01-22")})


BUILD = {"law": build_law, "cash": build_cash, "accounts": build_accounts, "payments": build_payments, "reports": build_reports}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=BUILD)
    args = parser.parse_args()
    for key in [args.only] if args.only else BUILD:
        BUILD[key](args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
