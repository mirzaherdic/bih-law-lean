#!/usr/bin/env python3
"""Builds the BiH–SR Yugoslavia social security agreement and its administrative agreement (MH-438, for BIH-0184).

  python3 scripts/corpus/bih_srj_social_security.py [--offline]

The RS Zakon o obaveznom zdravstvenom osiguranju and its rulebook on care abroad (106/23) yield to "međunarodni
ugovor o socijalnom osiguranju koji je Bosna i Hercegovina zaključila ili preuzela". With Serbia that is:

  1. Sporazum između Bosne i Hercegovine i Savezne Republike Jugoslavije o socijalnom osiguranju (Beograd,
     29. 10. 2002): the Presidency's ratification decision with the agreement's text, Službeni glasnik BiH –
     Međunarodni ugovori 16/03 (19. 12. 2003, pp. 453-460, PDF pages 9-16), from the gazette's free PDF on
     sluzbenilist.ba. One edition only, in Latin letters, set in the old Latin YU font 'CC-TimesRoman' (its single-
     letter code points decoded as yu_font.SIMPLE; nj and lj are spelt with two letters, so 'w', 'q', 'x' stay);
     pieces drawn in 'Times-C', the gazette's Cyrillic face on the same code points (the running heads and part of
     čl. 38 st. 1), are decoded to Cyrillic (yu_font.decode_cyrillic). Word gaps from 0.08 em. The act page of the
     same issue (`/page/akt/aohz4nh78h77OpCF38sho=`) is compared word by word (compare()).
  2. Administrativni sporazum za sprovođenje Sporazuma … (Sarajevo, 20. 4. 2004), published by the Ministry of
     Civil Affairs in Međunarodni ugovori 13/10 (16. 12. 2010), with the Administrativni sporazum o izmjeni … between
     BiH and the Republic of Serbia (Beograd, 10. 6. 2010, same issue) applied by amend.py
     (scripts/corpus/amendments/state-<slug>.json). Text: the free act pages of 13/10 on sluzbenilist.ba, Bosnian
     edition (the issue's PDF needs a subscription).

Each act gets corpus/state/<slug>/{meta.json,articles.jsonl}: the agreement has "odluka" (the ratification decision:
enacting sentence, title and its čl. 1-3; the agreement's text in its čl. 2 being the following entries),
"preambula" and "čl. 1" … "čl. 45"; the administrative agreement "preambula" and "čl. 1" … "čl. 24". Closing
formulas ("U potvrdu ovoga …", "Sačinjeno u …") and signatures are left out. meta.json notes and norms_partial written
by hand are kept on a re-run. --offline uses the originals already in each act's raw/ folder.
"""
import argparse
import datetime as dt
import html
import io
import json
import re
import sys
import urllib.request
from difflib import SequenceMatcher
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import yu_font  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT  # noqa: E402

YU = str.maketrans({c: t for c, t in yu_font.SIMPLE.items() if c not in "wqx"})
CYRILLIC_FACE = "Times-C"
SITE = "https://www.sluzbenilist.ba"

TREATY = {
    "slug": "sporazum-izmedju-bosne-i-hercegovine-i-savezne-republike-jugoslavije-o-socijalnom-osiguranju",
    "title": "Sporazum između Bosne i Hercegovine i Savezne Republike Jugoslavije o socijalnom osiguranju",
    "gazette": "Službeni glasnik BiH – Međunarodni ugovori 16/03 (Odluka Predsjedništva BiH o ratifikaciji, broj "
               "01-1849-18/03 od 8. 10. 2003; saglasnost Parlamentarne skupštine BiH: Odluka broj 85/03 od 30. 9. 2003)",
    "pdf": f"{SITE}/page/PdfDownload?BrojIzdanja=16&NivoIzdavanja_FK=7&GodinaIzdanja=2003",
    "pdf_file": "sg-bih-mu-16-03.pdf",
    "page": f"{SITE}/page/akt/aohz4nh78h77OpCF38sho=",
    "page_file": "akt-16-03.html",
    "published": {"issue": "Međunarodni ugovori 16/03", "date": "2003-12-19",
                  "source": "sluzbenilist.ba act list of Službeni glasnik BiH – Međunarodni ugovori 16/03 (19.12.2003.) "
                            "and the issue's running heads ('Petak, 19. 12. 2003.')"},
}
ADMIN = {
    "slug": "administrativni-sporazum-za-sprovodjenje-sporazuma-izmedju-bosne-i-hercegovine-i-savezne-republike-"
            "jugoslavije-o-socijalnom-osiguranju",
    "title": "Administrativni sporazum za sprovođenje Sporazuma između Bosne i Hercegovine i Savezne Republike "
             "Jugoslavije o socijalnom osiguranju",
    "gazette": "Službeni glasnik BiH – Međunarodni ugovori 13/10 (Ministarstvo civilnih poslova BiH; potpisan u "
               "Sarajevu 20. 4. 2004), with the Administrativni sporazum o izmjeni … between BiH and the Republic of "
               "Serbia (Beograd, 10. 6. 2010), same issue",
    "page": f"{SITE}/page/akt/SCwBSj75XYQ=",
    "page_file": "akt-13-10-administrativni-sporazum.html",
    "amending": [
        (f"{SITE}/page/akt/9bNiL81gztz5k76kjn45hT10=", "akt-13-10-izmjena-srbija.html"),
        (f"{SITE}/page/akt/GUySYFohz4nh78h77n7TQ=", "akt-13-10-izmjena-crna-gora.html"),
    ],
    "published": {"issue": "Međunarodni ugovori 13/10", "date": "2010-12-16",
                  "source": "sluzbenilist.ba act list of Službeni glasnik BiH – Međunarodni ugovori 13/10 (16.12.2010.)"},
}

# Words the PDF's text layer splits inside (glyphs set apart by kerning in the justified columns), and a hyphen
# left with spaces at a line end; each pair is (as read, as printed), with the number of occurrences expected.
KERNING = [("or gan", "organ", 4), ("Pe riod", "Period", 6), ("pe riod", "period", 12), ("stu - pa", "stupa", 1),
           ("stu pa", "stupa", 2), ("va luta", "valuta", 1)]
# A line that starts a new list item (or a new line of a list) inside a paragraph; other lines continue the line before.
ITEM = re.compile(r'^(\(\d+\) |\d+\. |\d+\."|[a-z]\) |[-–] |[uU] Bosni i Hercegovini:|[uU] Saveznoj Republici '
                  r'Jugoslaviji|u odnosu na )')
PARAGRAPH = re.compile(r"^\(\d+\) ")
HYPHEN = re.compile(r"(?<=[a-zčćšđž])- (?=[a-zčćšđž])")


def fetch(url: str, path: Path, offline: bool, pdf: bool = False) -> bytes:
    if not offline:
        request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(request, timeout=120) as response:
            data = response.read()
        if pdf and not data.startswith(b"%PDF"):
            raise SystemExit(f"{url}: not a PDF (login page?)")
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    return path.read_bytes()


def folder(act: dict) -> Path:
    return ROOT / "corpus" / "state" / act["slug"]


# --- the agreement, from the gazette PDF -------------------------------------------------------------------------

def gazette_paragraphs(raw: bytes) -> list[tuple[str, bool]]:
    """(text, centred) of PDF pages 9-16, each glyph decoded by its font, running heads dropped."""
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader)
    pages = []
    for n, page in enumerate(reader.pages):
        if not 8 <= n < 16:
            continue
        pieces = interpreter.page(page)
        for piece in pieces:
            piece.text = (yu_font.decode_cyrillic(piece.text) if CYRILLIC_FACE in piece.font
                          else piece.text.translate(YU))
        lines = [ln for ln in pdf_text.to_lines(pieces, 0.08)
                 if not re.search(r"SLUŽBENI GLASNIK BiH|СЛУЖБЕНИ ГЛАСНИК|Међународни уговори|Me.unarodni ugovori",
                                  ln.text)]
        pages.append(lines)
    return yu_font.paragraphs(pages, ARTICLE)


def unkern(text: str, counts: dict) -> str:
    for wrong, right, _ in KERNING:
        counts[wrong] = counts.get(wrong, 0) + text.count(wrong)
        text = text.replace(wrong, right)
    return text


def treaty(raw: bytes) -> tuple[list[dict], list[str]]:
    paras = gazette_paragraphs(raw)
    texts = [t for t, _ in paras]
    start = next(i for i, t in enumerate(texts) if t.startswith("Na osnovu člana V tačka 3. d)")
                 and "8. oktobra 2003" in t and "Ratifikuje se Sporazum između Bosne i Hercegovine i Savezne"
                 in texts[i + 5])
    stop = next(i for i in range(start + 1, len(texts)) if texts[i].startswith(("Na osnovu člana V", "На основу члана V")))
    counts: dict = {}
    paras = [(unkern(t, counts), c) for t, c in paras[start:stop]]
    assert counts == {w: n for w, _, n in KERNING}, counts
    # Part titles that follow an article's last line close to the margin were joined to it: split them off.
    split = []
    for t, c in paras:
        head, sep, tail = t.partition(" DIO ")
        split += [(head, c), ("DIO " + tail, False)] if sep and re.match(r"[IVX]+ - ", tail) else [(t, c)]
    paras = split
    # Line-end hyphens of the centred (hanging-indent) lines that yu_font.paragraphs joined with a space.
    hyphens = sum(len(re.findall(HYPHEN, t)) for t, _ in paras)
    assert hyphens == 3, hyphens                  # ugovo- rnica, predsta- vništva (čl. 4), činje- ničnog (čl. 16)
    paras = [(re.sub(HYPHEN, "", t), c) for t, c in paras]
    texts = [t for t, _ in paras]
    # The decision: enacting sentence, "ODLUKU", title (2 lines), Član 1., its text, Član 2., "Tekst Sporazuma glasi:".
    assert texts[1] == "ODLUKU" and texts[4] == "Član 1." and texts[6] == "Član 2.", texts[:8]
    assert texts[7] == "Tekst Sporazuma glasi:", texts[7]
    closing = texts.index("U potvrdu ovoga opunomoćenici su potpisali ovaj sporazum.")
    end3 = next(i for i in range(closing, len(texts)) if texts[i] == "Član 3.")
    assert texts[end3 + 1].startswith("Ova odluka bit će objavljena"), texts[end3 + 1]
    odluka = {"article": "odluka",
              "heading": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-1849-18/03, 8. oktobra 2003. godine)",
              "paragraphs": [texts[0], " ".join(texts[1:4]), "Član 1.\n" + texts[5], "Član 2.\n" + texts[7],
                             "Član 3.\n" + texts[end3 + 1]]}
    signature = texts[end3 + 2:end3 + 7]
    # The agreement's title (4 lines) and preamble (centred and indented lines up to "DIO I").
    body = paras[8:closing]
    title = " ".join(t for t, _ in body[:4])
    assert title == "SPORAZUM IZMEĐU BOSNE I HERCEGOVINE I SAVEZNE REPUBLIKE JUGOSLAVIJE O SOCIJALNOM OSIGURANJU", title
    dio1 = next(i for i, (t, _) in enumerate(body) if t.startswith("DIO I "))
    preamble = " ".join(t for t, _ in body[4:dio1])
    entries = [odluka, {"article": "preambula", "paragraphs": [preamble]}]
    part = section = None
    current = None
    i = dio1
    while i < len(body):
        text, centred = body[i]
        if text.startswith("DIO "):
            part, section = text, None
            while body[i + 1][0].isupper() and not ARTICLE.match(body[i + 1][0]) \
                    and not body[i + 1][0].startswith("Poglavlje"):
                i += 1
                part += " " + body[i][0]
        elif re.fullmatch(r"Poglavlje \d+\.", text):
            i += 1
            section = f"{text} {body[i][0]}"
        elif ARTICLE.match(text):
            number = re.match(r"Član (\d+)\.", text).group(1)
            current = {"article": f"čl. {number}"}
            if part:
                current["part"] = part
            if section:
                current["section"] = section
            if body[i + 1][1] and not ARTICLE.match(body[i + 1][0]):     # a centred title under "Član N."
                i += 1
                current["heading"] = body[i][0]
            current["paragraphs"] = []
            entries.append(current)
        else:
            paragraphs = current["paragraphs"]
            if not paragraphs or PARAGRAPH.match(text):
                paragraphs.append(text)
            elif not centred and ITEM.match(text) and not (text[0] in "-–" and paragraphs[-1][-1] not in ";:,."):
                # (a dash after a line that ends without punctuation is the dash inside a name: "… - Sarajevo")
                paragraphs[-1] += "\n" + text
            else:                                   # a hanging-indent or wrapped line continues the line before
                head, _, last = paragraphs[-1].rpartition("\n")
                joined = pdf_text.join(last, text)
                paragraphs[-1] = f"{head}\n{joined}" if head else joined
        i += 1
    numbers = [int(e["article"][4:]) for e in entries[2:]]
    assert numbers == list(range(1, 46)), numbers
    notes = [f"Left out: the closing formula ('U potvrdu ovoga opunomoćenici su potpisali ovaj sporazum.', "
             f"'{texts[closing + 1][:60]}…', and the signatures of Svetozar Mihajlović and Maksim Korać) and the "
             f"decision's signature ({' / '.join(signature)})."]
    return entries, notes


def act_page_words(page: bytes) -> list[str]:
    """The words of an act page's text, as compare() reads them."""
    lines = page_lines(page)
    start = next(i for i, ln in enumerate(lines) if ln == "SPORAZUM")
    end = next(i for i, ln in enumerate(lines) if ln.startswith("U potvrdu ovoga"))
    return words("\n".join(lines[start:end]))


def words(text: str) -> list[str]:
    text = re.sub(r"(\w)- (\w)", r"\1\2", text)          # line-end hyphens the act page keeps with a space
    return text.split()


def compare(entries: list[dict], page: bytes) -> list[str]:
    """Word differences between the agreement as built from the PDF and the act page of the same issue."""
    built = ["SPORAZUM IZMEĐU BOSNE I HERCEGOVINE I SAVEZNE REPUBLIKE JUGOSLAVIJE O SOCIJALNOM OSIGURANJU"]
    part = section = None
    for e in entries[1:]:
        if e.get("part") != part and e.get("part"):
            built.append(e["part"])
        if e.get("section") != section and e.get("section"):
            built.append(e["section"])
        part, section = e.get("part"), e.get("section")
        if e["article"].startswith("čl. "):
            built.append(f"Član {e['article'][4:]}.")
        built += [e["heading"]] if "heading" in e else []
        built += e["paragraphs"]
    a, b = words("\n".join(built)), act_page_words(page)
    out = []
    for op, i1, i2, j1, j2 in SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if op != "equal":
            out.append(f"{op}: {' '.join(a[i1:i2])!r} -> {' '.join(b[j1:j2])!r}")
    return out


# --- the administrative agreement, from the act pages --------------------------------------------------------------

def page_lines(page: bytes) -> list[str]:
    text = page.decode("utf8")
    text = re.sub(r"(?s)<(script|style).*?</\1>", "", text)
    text = re.sub(r"(?i)<br\s*/?>|</p>|</div>|</h\d>|</tr>", "\n", text)
    text = html.unescape(re.sub(r"<[^>]+>", "", text))
    lines = [" ".join(line.split()) for line in text.splitlines()]
    lines = [line for line in lines if line]
    start = next(i for i, line in enumerate(lines) if re.fullmatch(r"Međunarodni ugovori, broj \d+/\d+", line))
    end = next(i for i, line in enumerate(lines) if line.startswith("Pretplatnici imaju dodatne pogodnosti"))
    return lines[start + 1:end]


def admin(page: bytes) -> tuple[list[dict], list[str]]:
    lines = page_lines(page)
    assert lines[0] == "Ovaj akt nije unešen na bosanskom jeziku.", lines[0]
    assert lines[1] == "ADMINISTRATIVNI SPORAZUM" and lines[2].startswith("ZA SPROVOĐENJE SPORAZUMA"), lines[1:3]
    closing = next(i for i, line in enumerate(lines) if line.startswith("Sačinjeno u Sarajevu"))
    entries = [{"article": "preambula", "paragraphs": [lines[3]]}]
    part = section = None
    current = None
    fixed = []
    i = 4
    while i < closing:
        line = lines[i]
        if line.startswith("DIO "):
            part, section = line, None
        elif line.startswith("Poglavlje "):
            section = line
        elif ARTICLE.match(line):
            current = {"article": f"čl. {re.match(r'Član (\d+)\.', line).group(1)}"}
            current.update({k: v for k, v in (("part", part), ("section", section)) if v})
            i += 1
            current["heading"] = lines[i]
            current["paragraphs"] = []
            entries.append(current)
        else:
            if line.startswith("(l) "):          # the letter l printed for the digit 1
                fixed.append(current["article"])
                line = "(1) " + line[4:]
            if not current["paragraphs"] or PARAGRAPH.match(line):
                current["paragraphs"].append(line)
            else:
                current["paragraphs"][-1] += "\n" + line
        i += 1
    numbers = [int(e["article"][4:]) for e in entries[1:]]
    assert numbers == list(range(1, 25)), numbers
    assert fixed == ["čl. 21", "čl. 23"], fixed
    notes = [f"Left out: the closing formula ('{lines[closing][:70]}…') and the signatures "
             f"({' / '.join(lines[closing + 1:])}).",
             "The act page prints the letter 'l' for the digit in '(1)' at the start of čl. 21 st. 1 and čl. 23 st. 1; "
             "read as '(1)' (the issue's PDF, which would show the printed character, needs a subscription)."]
    return entries, notes


def amending_lines(page: bytes) -> list[str]:
    lines = page_lines(page)
    assert lines[1] == "ADMINISTRATIVNI SPORAZUM" and lines[2].startswith("O IZMJENI ADMINISTRATIVNOG SPORAZUMA"), lines
    return lines


# --- output -------------------------------------------------------------------------------------------------------

def write(act: dict, entries: list[dict], notes: list[str], urls: list[str], consolidated: bool) -> None:
    out = folder(act)
    out.mkdir(parents=True, exist_ok=True)
    with (out / "articles.jsonl").open("w", encoding="utf8") as f:
        for e in entries:
            f.write(json.dumps(e, ensure_ascii=False) + "\n")
    meta_path = out / "meta.json"
    old = json.loads(meta_path.read_text(encoding="utf8")) if meta_path.exists() else {}
    meta = {
        "title": act["title"],
        "jurisdiction": "state",
        "rank": "law",
        "gazette": act["gazette"],
        "source_urls": urls,
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": consolidated,
        "published": act["published"],
        "articles": sum(1 for e in entries if e["article"].startswith("čl. ")),
        "notes": old.get("notes", []) or notes,
    }
    if "norms_partial" in old:
        meta["norms_partial"] = old["norms_partial"]
    meta_path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{out.relative_to(ROOT)}: {len(entries)} entries, {meta['articles']} articles; generated notes: {notes}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    args = parser.parse_args()

    raw = folder(TREATY) / "raw"
    pdf = fetch(TREATY["pdf"], raw / TREATY["pdf_file"], args.offline, pdf=True)
    page = fetch(TREATY["page"], raw / TREATY["page_file"], args.offline)
    entries, notes = treaty(pdf)
    differences = compare(entries, page)
    print(f"agreement: {len(differences)} word differences from the act page (its titles are in Cyrillic):")
    for d in differences:
        print("  " + d)
    write(TREATY, entries, notes, [TREATY["pdf"], TREATY["page"]], False)

    raw = folder(ADMIN) / "raw"
    page = fetch(ADMIN["page"], raw / ADMIN["page_file"], args.offline)
    entries, notes = admin(page)
    for url, name in ADMIN["amending"]:
        amending_lines(fetch(url, raw / name, args.offline))
    edits_path = HERE / "amendments" / f"state-{ADMIN['slug']}.json"
    applied = amend.apply(entries, json.loads(edits_path.read_text(encoding="utf8")))
    print(f"administrative agreement: {len(applied)} edits applied")
    write(ADMIN, entries, notes, [ADMIN["page"]] + [u for u, _ in ADMIN["amending"]], False)
    return 0


if __name__ == "__main__":
    sys.exit(main())
