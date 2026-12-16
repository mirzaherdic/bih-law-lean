#!/usr/bin/env python3
"""Ingests the RS Zakon o zemljišnim knjigama Republike Srpske (roadmap phase 4, inheritance and property sweep, stage 1;
MH-402, the remainder of MH-391).

  python3 scripts/corpus/rs_land_register.py [--offline] [--compare]

The law applies only in part: the Zakon o premjeru i katastru Republike Srpske (corpus/rs/zakon-o-premjeru-i-katastru-
republike-srpske) keeps the land register in use and maintained until the cadastre of real property is established for a
cadastral municipality (its čl. 189, 191) and repeals this law 'osim odredaba ... koje se odnose na korišćenje i održavanje
evidencija iz člana 189.' (its čl. 198). meta.json says so.

No official consolidated text exists, and the National Assembly's list of adopted laws begins in December 2003, after the
law (67/03). The only free official copy found is one PDF that the Republic Administration for Geodetic and Property
Affairs of RS (rgurs.org, 'Propisi → Zakoni') posts as the law 'sa izmjenama i dopunama': the gazette pages of 74/02 (the
High Representative's decision imposing the law), 67/03 (the law as the National Assembly adopted it), and the amending
laws 46/04, 109/05 and 119/08, with their ukazi. The pages are the Cyrillic edition set in the YU Cyrillic font, read with
yu_font.cyrillic_paragraphs. This recipe:
  1. cuts the text of 67/03 from the pages, removes the issue's masthead and running headers, and splits it into articles
     (titles under 'Члан N.', paragraphs numbered '1.', list items numbered '1.' after a line ending ':' kept in their
     paragraph);
  2. checks every text the amending laws insert against their gazette pages, then applies the edits in
     scripts/corpus/amendments/rs-zakon-o-zemljisnim-knjigama-republike-srpske.json with amend.py;
  3. writes corpus/rs/zakon-o-zemljisnim-knjigama-republike-srpske/{meta.json,articles.jsonl} ("consolidated": false).

--offline uses the PDF already in the act's raw/ folder. --compare prints, article by article, where the words of 67/03
differ from the High Representative's text of 74/02 (the same law in an earlier wording; a check of the extraction).
"""
import argparse
import datetime as dt
import difflib
import json
import re
import ssl
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import rs_education  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles  # noqa: E402
from rs_cadastre import RUGIPP, RUGIPP_INTERMEDIATE  # noqa: E402
from yu_font import CYRILLIC_KEYS, cyrillic_paragraphs  # noqa: E402

SLUG = "zakon-o-zemljisnim-knjigama-republike-srpske"
FOLDER = ROOT / "corpus" / "rs" / SLUG
EDITS = HERE / "amendments" / f"rs-{SLUG}.json"
# "85_1. Закон о земљишним књигама Републике Српске са измјенама и допунама.pdf"
URL = (RUGIPP + "85_1.%20%D0%97%D0%B0%D0%BA%D0%BE%D0%BD%20%D0%BE%20%D0%B7%D0%B5%D0%BC%D1%99%D0%B8%D1%88%D0%BD%D0%B8%D0%BC"
       "%20%D0%BA%D1%9A%D0%B8%D0%B3%D0%B0%D0%BC%D0%B0%20%D0%A0%D0%B5%D0%BF%D1%83%D0%B1%D0%BB%D0%B8%D0%BA%D0%B5%20%D0%A1%D1%80"
       "%D0%BF%D1%81%D0%BA%D0%B5%20%D1%81%D0%B0%20%D0%B8%D0%B7%D0%BC%D1%98%D0%B5%D0%BD%D0%B0%D0%BC%D0%B0%20%D0%B8%20%D0%B4%D0"
       "%BE%D0%BF%D1%83%D0%BD%D0%B0%D0%BC%D0%B0.pdf")
FILE = "RUGIPP_Zakon_o_zemljisnim_knjigama_RS_sa_izmjenama.pdf"
LIST = "https://www.rgurs.org/sr-lat/zakon/1/zakoni"

ARTICLE = re.compile(r"^(Члан|Члна) (\d+)\.$")
PART = re.compile(r"^[IVX]+\s*-\s")
NUMBERED = re.compile(r"^(\d+)\. ")
PAREN = re.compile(r"^\((\d+)\) ")
ITEM_74 = re.compile(r"^(\d+)\) ")
# The running headers of the pages of 67/03 and 74/02, which the text layer runs into the paragraph they interrupt.
RUNNING = [re.compile(r"\s*Страна \d+ - Број 67 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ Петак, 15\. август 2003\.\s*"),
           re.compile(r"\s*Петак, 15\. август 2003\. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ Број 67 - Страна \d+\s*"),
           re.compile(r"\s*Страна \d+ - Број 74 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ Уторак, 19\. новембар 2002\.\s*"),
           re.compile(r"\s*Уторак, 19\. новембар 2002\. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ Број 74 - Страна \d+\s*")]
MASTHEAD = " ЈП Службени гласник Републике Српске, Бања Лука, Паве Радана 32А"   # issue 67/03's masthead, inside čl. 8


def fetch(offline: bool) -> bytes:
    path = FOLDER / "raw" / FILE
    if offline:
        return path.read_bytes()
    # rgurs.org sends no intermediate certificate: fetched from the address its certificate names (rs_cadastre.py).
    context = ssl.create_default_context()
    with urllib.request.urlopen(RUGIPP_INTERMEDIATE, timeout=60) as response:
        context.load_verify_locations(cadata=ssl.DER_cert_to_PEM_cert(response.read()))
    request = urllib.request.Request(URL, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180, context=context) as response:
        raw = response.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def unrun(text: str) -> str:
    for pattern in RUNNING:
        text = pattern.sub(" ", text)
    return text.strip()


def cut(paragraphs: list[tuple[str, bool]], ukaz: str | None, signature: str) -> list[str]:
    """The lines of one law: from the line 'ЗАКОН' (after the ukaz numbered `ukaz`, or the first) to `signature`."""
    texts = [t for t, _ in paragraphs]
    after = next(i for i, t in enumerate(texts) if ukaz in t) if ukaz else 0
    start = next(i for i in range(after, len(texts)) if texts[i] == "ЗАКОН")
    end = next(i for i in range(start, len(texts)) if signature in texts[i])
    lines = texts[start + 2:end] + [texts[end][:texts[end].index(signature)]]   # without 'ЗАКОН' and the title line
    return [unrun(t) for t in lines if unrun(t)]


def without_masthead(lines: list[str]) -> list[str]:
    """67/03: the masthead of the issue's first page, which the text layer prints after čl. 8, is left out."""
    i = next(i for i, t in enumerate(lines) if MASTHEAD in t)
    j = next(j for j in range(i, len(lines)) if ARTICLE.match(lines[j]))
    return lines[:i] + [lines[i][:lines[i].index(MASTHEAD)]] + lines[j:]


def split_part_title(lines: list[str]) -> list[str]:
    """67/03: the title 'XII - …' is printed on its own line but the text layer runs it into the end of čl. 80."""
    out = []
    for t in lines:
        m = re.search(r" (XII - ЕЛЕКТРОНСКО ВОЂЕЊЕ ЗЕМЉИШНЕ КЊИГЕ)$", t)
        out.extend([t[:m.start()], m.group(1)] if m else [t])
    return out


def articles_of(lines: list[str], numbering: str) -> tuple[list[dict], list[str]]:
    """Splits the law's lines into articles. numbering 'dot' (67/03: paragraphs and items '1.') or 'paren' (74/02:
    paragraphs '(1)', items '1)'). Returns the articles and the cases where a numbered line could be a paragraph or an
    item (decided by its first letter: a small letter continues the list)."""
    articles: list[dict] = []
    part, part_open = "", False
    heading_open = False
    doubts = []
    body: list[str] = []

    def close():
        if articles:
            articles[-1]["paragraphs"], more = paragraphs_of(articles[-1]["article"], body, numbering)
            doubts.extend(more)

    for t in lines:
        m = ARTICLE.match(t)
        if m:
            close()
            body = []
            a = {"article": f"čl. {m.group(2)}"}
            if part:
                a["part"] = part
            articles.append(a)
            part_open, heading_open = False, True
            continue
        if PART.match(t) and not heading_open:
            part, part_open = re.sub(r"\s+", " ", t), True
            continue
        if part_open and not re.search(r"[а-ш]", t):   # the title goes on, in capitals
            part = part[:-1] + t if part.endswith("-") else part + " " + t
            continue
        part_open = False
        if (heading_open and "heading" not in articles[-1] and not NUMBERED.match(t) and not PAREN.match(t)
                and len(t) < 120 and not t.endswith((".", ":", ","))):   # čl. 60 has no title
            articles[-1]["heading"] = t
            continue
        if heading_open and "heading" in articles[-1] and t[:1].islower():   # the title goes on
            articles[-1]["heading"] += " " + t
            continue
        heading_open = False
        body.append(t)
    close()
    for a in articles:   # keys in the order corpus/README.md gives
        a.update({"paragraphs": a.pop("paragraphs")})
    return articles, doubts


def paragraphs_of(article: str, body: list[str], numbering: str) -> tuple[list[str], list[str]]:
    para_re, item_re = (NUMBERED, NUMBERED) if numbering == "dot" else (PAREN, ITEM_74)
    numbered = bool(body) and bool(para_re.match(body[0]))
    out: list[str] = []
    doubts = []
    p = 0          # number of the last paragraph
    item = None    # number of the last list item of the current paragraph, None outside a list
    for t in body:
        mp, mi = para_re.match(t), item_re.match(t)
        last = out[-1].split("\n")[-1] if out else ""
        opens = last.endswith(":")
        if mi and (item is not None or opens):
            n = int(mi.group(1))
            expected_item = 1 if (opens and item is None) or (opens and not item_re.match(last)) else item + 1
            as_item = n == expected_item
            as_para = bool(mp) and numbered and n == p + 1
            if as_item and as_para:
                small = t[len(mi.group(0)):][:1].islower()
                doubts.append((article, small))
                as_para = not small
            if as_item and not as_para:
                out[-1] += "\n" + t
                item = n
                continue
        item = None
        if mp and numbered:
            n = int(mp.group(1))
            if n != p + 1:
                raise SystemExit(f"{article}: paragraph {n} after {p}: {t[:60]!r}")
            p = n
            out.append(t)
        elif out and (numbered or t.startswith("- ") or opens):
            out[-1] += "\n" + t   # a line inside a numbered paragraph, or an indent ('- …')
        else:
            out.append(t)
    return out, doubts


def tokens(text: str) -> list[str]:
    return re.findall(r"\w+", text.casefold())


def compare(articles: list[dict], older: list[dict]) -> None:
    by_id = {a["article"]: a for a in older}
    for a in articles:
        b = by_id.get(a["article"])
        if b is None:
            print(f"{a['article']}: not in 74/02")
            continue
        strip = lambda ps: re.sub(r"(^|\n)(\(?\d+[.)]\s)", r"\1", "\n".join(ps), flags=re.M)  # noqa: E731
        x = tokens(a.get("heading", "") + " " + strip(a["paragraphs"]))
        y = tokens(b.get("heading", "") + " " + strip(b["paragraphs"]))
        ops = [op for op in difflib.SequenceMatcher(None, x, y, autojunk=False).get_opcodes() if op[0] != "equal"]
        if ops:
            print(f"{a['article']}: " + "; ".join(f"{' '.join(x[i1:i2]) or '∅'} | {' '.join(y[j1:j2]) or '∅'}"
                                                  for _, i1, i2, j1, j2 in ops))


def amending_texts(paragraphs: list[tuple[str, bool]]) -> dict[str, str]:
    """The text of each amending law on its gazette page (ukaz to signature)."""
    texts = [t for t, _ in paragraphs]
    out = {}
    for act, ukaz, signature in (("46/04", "01-020-208/04", "Број: 01-385/04"), ("109/05", "01-020-683/05", "Број: 01-723/05"),
                                 ("119/08", "01-020-1599/08", "Број: 01-1889/08")):
        start = next(i for i, t in enumerate(texts) if ukaz in t)
        end = next(i for i in range(start, len(texts)) if signature in texts[i])
        out[act] = "\n".join(texts[start + 1:end + 1])
    return out


def raw_counts(raw: bytes) -> str:
    """How often each key the YU Cyrillic font draws as a letter outside the Serbian Latin alphabet occurs."""
    from pdf_text import PageReader, pypdf  # noqa: PLC0415
    import io  # noqa: PLC0415
    reader = pypdf.PdfReader(io.BytesIO(raw))
    interpreter = PageReader(reader)
    text = "".join(p.text for page in reader.pages for p in interpreter.page(page) if "CirTimes" in p.font)
    return ", ".join(f"'{c}' {CYRILLIC_KEYS[c]} {text.count(c)}×" for c in "qwx~{}|`^[]\\@QWX" if text.count(c))


NOTES = [
    "Applies only in part (MH-402). The Zakon o premjeru i katastru Republike Srpske (6/12 …; "
    "corpus/rs/zakon-o-premjeru-i-katastru-republike-srpske) repeals this law in its čl. 198 'osim odredaba tih zakona koje "
    "se odnose na korišćenje i održavanje evidencija iz člana 189. ovog zakona'. Its čl. 189 keeps the land register "
    "('zemljišna knjiga u skladu sa odredbama Zakona o zemljišnim knjigama Republike Srpske („Službeni glasnik Republike "
    "Srpske“, br. 67/03, 46/04, 109/05 i 119/08)') among the registers used and maintained until the cadastre of real property is established for a "
    "cadastral municipality; čl. 190 and 191 hand the land registers to the regional units of the Republic Administration "
    "for Geodetic and Property Affairs, which keep them 'primjenom odredaba Zakona o zemljišnim knjigama koje se odnose na "
    "korišćenje i održavanje evidencije u zemljišnim knjigama' (čl. 191 st. 2), and čl. 187 ends each older register where the cadastre "
    "of real property begins to apply. Which provisions of this law are 'on the use and maintenance' of the register is a "
    "reading for later stages: the whole text is kept here as last amended, none of it marked repealed. The courts named "
    "in čl. 11-14, 65, 84 and elsewhere as keepers of the register no longer keep it (cadastre law čl. 190, 191).",
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text is "
    "the Zakon o zemljišnim knjigama Republike Srpske as published in Službeni glasnik Republike Srpske 67/03 (15 August "
    "2003; adopted by the National Assembly at its seventh session on 23 July 2003, Broj: 01-661/03; the Council of Peoples "
    "confirmed on 1 August 2003 that no vital national interest was affected; ukaz 01-020-553/03 of 4 August 2003; in force "
    "on the eighth day after publication and applied six months after it entered into force, čl. 95), with three amending "
    "laws applied by hand (MH-402), as recorded edit by edit in scripts/corpus/amendments/"
    "rs-zakon-o-zemljisnim-knjigama-republike-srpske.json and rebuilt by scripts/corpus/rs_land_register.py: the Zakon o "
    "izmjenama i dopunama Zakona o zemljišnim knjigama 46/04 (21 May 2004; its own title on the page reads 'Zakon o "
    "izmjenama Zakona o zemljišnim knjigama'; adopted 28 April 2004, Broj: 01-385/04; ukaz 01-020-208/04 of 17 May 2004; 3 "
    "articles), 109/05 (8 December 2005; adopted 16 November 2005, Broj: 01-723/05; ukaz 01-020-683/05; 6 articles) and "
    "119/08 (18 December 2008; adopted 26 November 2008, Broj: 01-1889/08; ukaz 01-020-1599/08; 3 articles), each in force "
    "on the eighth day after publication.",
    "74/02 and 67/03. The law was first imposed by the High Representative's Odluka kojom se proglašava Zakon o zemljišnim "
    "knjigama Republike Srpske (Broj: 59/02 of 21 October 2002, Službeni glasnik Republike Srpske 74/02, 19 November 2002), "
    "'na privremenoj osnovi, dok ga zakonodavni organ Republike Srpske ne usvoji u propisanoj formi, bez izmjena i dopuna, "
    "odnosno uslova'. The National Assembly then adopted the law (67/03), in a wording that differs from 74/02 in places "
    "(paragraphs numbered '1.' instead of '(1)', list items '1.' instead of '1)', and words; 'rs_land_register.py "
    "--compare' lists them). The three amending laws cite the law as '67/03' (46/04 čl. 1, 109/05 čl. 1 '67/03 i 46/04', "
    "119/08 čl. 1 '67/03, 46/04 i 109/05'), and the cadastre law cites '67/03, 46/04, 109/05 i 119/08' (its čl. 189, 198), "
    "so 67/03 is the base text; 74/02 is used only to check the extraction.",
    "Amendments and decisions: {toc}",
    "Source. rgurs.org, 'Propisi → Zakoni', file '85_1. Закон о земљишним књигама Републике Српске са измјенама и "
    "допунама.pdf' (22 pages): the gazette pages of 74/02 (pp. 1-9 of the file), 67/03 (pp. 10-19), 46/04 (p. 20, issue "
    "page 33), 109/05 (p. 21, issue page 7) and 119/08 (p. 22, issue page 40), with their ukazi. rgurs.org sends its "
    "certificate without the intermediate, which the recipe fetches from the address the certificate names (as "
    "rs_cadastre.py does). The pages are the Cyrillic edition of the gazette set in the YU Cyrillic font ('CirTimes New "
    "Roman'), whose text layer carries the Cyrillic letters on ASCII keys; the font's glyph widths are those of Cyrillic "
    "letters (и 542, р 530, л 509 per mille, against 278, 333, 278 for i, r, l in the Times New Roman of the same pages), "
    "so the text is recorded in Cyrillic, as published: scripts/corpus/yu_font.py cyrillic_paragraphs decodes only the "
    "text drawn in that font ({counts}) and keeps the Roman numerals of the part titles, which the pages set in Times New "
    "Roman, in Latin letters. Paragraph breaks follow the gazette's first-line indents (yu_font.paragraphs).",
    "Base text (67/03) as extracted: the President's ukaz and the High Representative's text of 74/02 before it are left "
    "out; the text runs from the title to čl. 95, the signature (Broj: 01-661/03, Predsjednik Narodne skupštine Dr Dragan "
    "Kalinić) is left out. The masthead of the issue's first page ('ЈП Службени гласник Републике Српске, Бања Лука, Паве "
    "Радана 32А …' to 'РЕПУБЛИКЕ СРПСКЕ'), which the text layer prints after čl. 8, and the running headers ('Страна 2 - "
    "Број 67 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ Петак, 15. август 2003.' and the like), which it runs into the paragraph they "
    "interrupt (čl. 20, 29, 41, 55, 64, 73, 83, 93), are left out; the part title 'XII - ЕЛЕКТРОНСКО ВОЂЕЊЕ ЗЕМЉИШНЕ КЊИГЕ', "
    "printed above čl. 81, is run into the end of čl. 80 by the text layer and is read as a title. Every article but čl. 60 "
    "has a title, printed under 'Члан N.'. Paragraphs are numbered '1.', '2.' …; list items are numbered '1.', '2.' … too, after "
    "a line ending ':', and are kept in their paragraph, one line each, as are indents ('- …') and unnumbered lines inside "
    "a numbered paragraph ('То могу бити:' in čl. 3 st. 2). A numbered line after a list is the next paragraph when its "
    "number is the next paragraph's, the next item when its number continues the list; where both fit, a line starting "
    "with a small letter is read as an item ({doubts}; in čl. 26 st. 2, whose last item reads like a paragraph, '3. у осталом се "
    "примјењују одговарајуће одредбе овог закона.', 74/02 also prints it as item '3)'). Part titles ('I - ОПШТЕ ОДРЕДБЕ', 'III- ПРАВА КОЈА СЕ УПИСУЈУ У "
    "ЗЕМЉИШНУ КЊИГУ') are recorded as 'part' as printed, a title over two lines joined, 'ПОС-' 'ТУПАК' as one word.",
    "Kept as published (slips of the 67/03 text; where 74/02 differs, its word follows): the heading of čl. 62 printed "
    "'Члна 62.' (read as čl. 62); čl. 60 has no title; '3а права коришћења' at the start of čl. 26 st. 1, set with the digit "
    "3 for 'З' (74/02: 'За'); 'предиђена' (čl. 2 t. 1; 'предвиђена'), 'разумјевање' (čl. 13 st. 2, also in 74/02), "
    "'рефренти' (čl. 14 st. 4; 'референти'), 'бири нотарски овјерено' (čl. 41 st. 2; 'бити'), 'на животни лијек' (čl. 41 "
    "st. 5; 'вијек'), 'органичава' (čl. 46 st. 1), 'земаљишнокњижном' (čl. 60 st. 2), 'замљишне' (čl. 63 st. 1), "
    "'препоставља' and 'стари катастарски планови и апарати' (čl. 64 t. 3 and 5; 'претпоставља', 'операти'), 'органичења' "
    "(čl. 69 st. 2), 'предвишене', 'електоронско' (čl. 81 st. 3), 'помоћник регистра' (čl. 85 st. 1; 'помоћних регистара'), "
    "'упостављању', 'првним' (čl. 87 st. 1 and 3), 'замљишнокњижни' (čl. 88 st. 1); 'на непокретнини' (čl. 9 st. 4; 74/02 "
    "'некретнини'); 'из одјељка,' (čl. 26 st. 2 t. 1; 74/02 'из одјељка А,'); the title of čl. 47 'Вођење докумената' over "
    "a provision on returning documents (74/02: 'Враћање докумената'). čl. 51 'Форма уписа' prints nearly the same "
    "sentence as čl. 52 'Упис предбиљежбе' ('Упис предбиљежбе врши се тамо гдје треба да се изврши коначни упис "
    "предбиљежбеног права.'), numbered '1.'; in 74/02 čl. 51 is a different provision (entries to be clear and without "
    "abbreviations, no alteration of an entry made): kept as 67/03 prints it. Also as printed: čl. 69 st. 1 ends its "
    "last item with a comma, čl. 76 st. 2 and čl. 82 st. 3 end with a comma, čl. 64 t. 12 ends with a full stop before t. "
    "13 and 14, and čl. 41 st. 6 refers to 'ставу 4.' for the consent of the heir, which st. 5 governs.",
    "How the amending laws were read. 46/04 čl. 1 replaces 'годину дана' in čl. 84 st. 1 by 'двије године'; čl. 2 deletes "
    "the first sentence of čl. 93 ('Даном ступања на снагу овог закона, одредбе Закона о премјеру и катастру некретнина "
    "остају на снази, осим у дијелу …', quoted with a comma after 'закона' that 67/03 does not print, and without the full "
    "stop, which goes with the sentence), so čl. 93 keeps its second sentence. 109/05 čl. 1 deletes the second and third "
    "sentences of čl. 3 st. 1; čl. 2 adds paragraphs 2-4 to čl. 62 (numbered '2)', '3)', '4)' as 109/05 prints them; čl. "
    "62 had one unnumbered paragraph); čl. 3 replaces čl. 67 st. 2 (numbered '2)' as printed), adds 'тачно назначених "
    "катастарских општина' to st. 3 t. 1 'iza zapete' (after the comma that closed the item, so the item now ends without "
    "one), deletes st. 3 t. 2 and 3 and renumbers t. 4 as t. 2. Two of its clauses are not applied: 'U stavu 4. broj: "
    "\"četiri\" zamjenjuje se brojem: \"dva\".' (čl. 67 st. 4 has no 'четири', in 67/03 or in 74/02; the edit list checks "
    "this, op 'absent') and 'Dosadašnji stav 5. postaje stav 4.' (109/05 deletes no paragraph of čl. 67, so st. 4 stays "
    "and the last paragraph keeps its number 5). St. 4 still refers to 'става 3. тачка 4. ( друга реченица)', the point "
    "now numbered 2 (kept as printed; scripts/lint does not read a chain broken by a parenthesis, so it is not reported). "
    "čl. 4 adds 'писмено ће' to čl. 71 st. 1 after 'земљишне књиге' (the first occurrence; the sentence then reads "
    "'Суд који је надлежан за успостављање земљишне књиге писмено ће обавијестиће сва …', kept as written), deletes st. 3 and renumbers st. 4 as st. 3; čl. 5 "
    "deletes the words 'и које се није пријавило ради учешћа у поступку успостављања' from čl. 72 st. 1 and deletes st. "
    "2, so the article keeps one paragraph, numbered '1.'. 119/08 čl. 1 replaces čl. 30 whole, its title included "
    "('Упис етажног власништва' for 'Власништво на стану које се уписује у земљишну књигу'); its st. 6 asks the Minister of "
    "Justice for an act within 60 days of 119/08 entering into force. čl. 2 changes '60' to '30' and '90' to '60' in čl. "
    "67 st. 3 'тачка 4.': since 109/05 čl. 3 that point is numbered 2 (the former t. 4, the only point with the two "
    "numbers), so the change is made there. Renumberings are made on the printed numbers ('4.' to '2.' in čl. 67 st. 3, "
    "'4.' to '3.' in čl. 71).",
    "Language as published: ijekavian, Cyrillic. The text uses 'некретнина' throughout (the cadastre law: "
    "'nepokretnost').",
]


# The act lists of Službeni glasnik Republike Srpske, read for this act (MH-402); 2011-2026 were read in MH-391 (see the notes
# of corpus/rs/zakon-o-premjeru-i-katastru-republike-srpske).
TOC_NOTE = (
    "the act lists of Službeni glasnik Republike Srpske 2002-2011 (gazette_toc.py --gazette rs --from 2002 --to 2011 --match "
    "'ZEMLJISNIM KNJIGAMA' --match 'ZEMLJISNE KNJIGE' --match 'ZEMLJISNIH KNJIGA', read 2026-12-16, MH-402; 1,197 issues) list "
    "the High Representative's decision (74/02; the list names the Komisija za hartije od vrijednosti as its issuer), the law "
    "(67/03), 46/04 ('Закон о измјенама Закона о земљишним књигама') and 109/05, and two acts under it that do not amend it: the "
    "Pravilnik o elektronskom vođenju zemljišnih knjiga (105/03, Government) and the Odluka o osnivanju Organizacione jedinice "
    "za registraciju zemljišnih knjiga u Ministarstvu pravde (1/06). 119/08 is not listed: the page of issue 119/2008 lists no "
    "act (it is among the issues not checked: 2002/001, 021, 029; 2003/004, 025, 046, 072; 2004/079; 2006/048, 055, 080, 089, "
    "096, 114; 2007/021, 025, 033; 2008/050, 058, 082, 109, 119; 2010/045, 048, 051, 130); its gazette page is in the rgurs.org "
    "file. MH-391 read the lists of 2011-2026 with --match 'ZEMLJISNIM KNJIGAMA' and found no act on land registers there; "
    "the Zakon o premjeru i katastru RS (6/12) cites the law as '67/03, 46/04, 109/05 i 119/08'. No consolidated text is "
    "listed. Decisions of the Constitutional Court of RS are listed by number only; none is cited by the amending laws or by "
    "the cadastre law, and none was searched for on ustavnisud.org (its site has no search by act)."
)


def build(offline: bool, compare_older: bool) -> int:
    raw = fetch(offline)
    paragraphs = cyrillic_paragraphs(raw)
    lines = split_part_title(without_masthead(cut(paragraphs, "01-020-553/03", "Број: 01-661/03")))
    articles, doubts = articles_of(lines, "dot")
    if compare_older:
        older, _ = articles_of(cut(paragraphs, None, "Овај закон ступа на снагу осмог дана од дана објављивања у "
                                                     "“Службеном гласнику Републике Српске”, а примјењиваће се након "
                                                     "протека шест мјесеци од дана његовог ступања на снагу.") , "paren")
        compare(articles, older)
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    sources = amending_texts(paragraphs)
    problems = rs_education.check_insertions(edits, {act: [text] for act, text in sources.items()},
                                             strict=sources, gazette_only=frozenset(sources))
    if problems:
        raise SystemExit("inserted text not found on the gazette pages of the amending laws:\n  " + "\n  ".join(problems))
    try:
        log = amend.apply(articles, edits)
    except amend.EditError as e:
        raise SystemExit(str(e))
    sequence = check_sequence(articles)
    if sequence:
        raise SystemExit("irregular article sequence:\n  " + "\n  ".join(sequence))
    notes = list(NOTES)
    notes[3] = notes[3].format(toc=TOC_NOTE)
    notes[4] = notes[4].format(counts=raw_counts(raw))
    items = sorted({a for a, small in doubts if small}, key=lambda a: int(a.split()[1]))
    paras = sorted({a for a, small in doubts if not small}, key=lambda a: int(a.split()[1]))
    notes[5] = notes[5].format(doubts=f"{sum(s for _, s in doubts)} lines, in {', '.join(items) or 'none'}"
                                      + (f" (read as paragraphs, starting with a capital: {', '.join(paras)})" if paras else ""))
    FOLDER.mkdir(parents=True, exist_ok=True)
    meta = {
        "title": "Закон о земљишним књигама Републике Српске",
        "jurisdiction": "rs",
        "rank": "law",
        "gazette": "Službeni glasnik Republike Srpske 67/03, 46/04, 109/05, 119/08",
        "published": {"issue": "67/03", "date": "2003-08-15",
                      "source": "the masthead of Službeni glasnik Republike Srpske 67/03 on its gazette page ('Петак, "
                                "15. август 2003. године')"},
        "source_urls": [URL, LIST],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": notes,
    }
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(FOLDER / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{FOLDER.relative_to(ROOT)}: {meta['articles']} articles ({len(log)} edits applied)")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the PDF in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print the word differences from the text of 74/02")
    args = parser.parse_args()
    return build(args.offline, args.compare)


if __name__ == "__main__":
    sys.exit(main())
