#!/usr/bin/env python3
"""Ingests six FBiH bylaws on public health (MH-3094).

  python3 scripts/corpus/fbih_public_health_bylaws.py [--offline] [--only KEY] [--dump]

  immunisation  Pravilnik o načinu provedbe obvezne imunizacije …, 23/25, with 53/25 applied (Croatian text)
  programme     Naredba o programu obaveznih imunizacija stanovništva … u 2026. godini, 5/26
  reporting     Pravilnik o načinu prijavljivanja zaraznih bolesti, 101/12
  supervision   Pravilnik o načinu obavljanja zdravstvenih pregleda osoba pod zdravstvenim nadzorom, 20/08, with 39/14
  hospital      Pravilnik o uslovima i načinu sprovođenja mjera za sprečavanje i suzbijanje bolničkih infekcija, 84/10
  extent        Pravilnik o obimu i vrsti javnozdravstvene djelatnosti …, 69/12, with 39/14 and 22/16

Sources: the Federal Ministry of Health, the Ministry of Health of Kanton Sarajevo and the institute for public health of
West Herzegovina (SOURCES below). Every run compares the text taken with the other language versions of the same file as far
as they go (compare: the same numbers in the same order in each article or section), and the edit lists with the text of the
amending acts. The two annexes of 5/26 are page images, transcribed here from the Bosnian ones. Python 3 standard library
and the vendored pypdf.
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
import pdf_text  # noqa: E402
from fbih_forests import fetch  # noqa: E402
from fbih_pharmacy_rulebooks import fix_once  # noqa: E402
from fetch_act import ARTICLE as HEADINGS, ROOT, check_sequence, count_articles  # noqa: E402

FMOH = "https://fmoh.gov.ba/uploads/files/"
FMOH_PAGE = "https://fmoh.gov.ba/zakoni/9/zakon-o-zastiti-stanovnistva-od-zaraznih-bolesti"
KS = "https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/"
UIP = "https://uip-zzh.com/Datoteke/Legislativa/"
SOURCES = {
    "23-25.pdf": FMOH + "hrv-Pravilnik%20o%20na%C4%8Dinu%20provedbe%20obvezne%20imunizacije_Sl.n.FBiH%20br.%2023-25.pdf",
    "53-25.pdf": FMOH + "Izmjena-Pravilnika-imunizacija.pdf",
    "5-26.pdf": FMOH + "Naredba-imunizacija.pdf",
    "101-12.pdf": KS + "Zarazne%2520bolesti%2520101-2012.pdf",
    "20-08.pdf": KS + "Pravilnik%2520o%2520nacinu%2520obavlj.%2520zdr.%2520pregleda%2520pod%2520zdr.%2520nadzorom%2520_Sl."
                      "%2520n.%2520FBiH%2520br.%252020-08_.pdf",
    "39-14-supervision.pdf": KS + "osobe_pod_zdr_nadzorom.pdf",
    "84-10.pdf": KS + "Pravilnik%2520za%2520Bolnicke%2520infekcije%2520SLFBiH%252084-10.pdf",
    "69-12.pdf": KS + "19%2520broj%252069%2520od%252012%2520-%2520javnozdravstvena.pdf",
    "69-12-hr.pdf": UIP + "5_20251119_1322_pravilnik-o-opsegu-vrsti-javnozdravstvene-djelatnosti-koja-ne-moze-69-12.pdf",
    "39-14-extent.pdf": KS + "ne_privatna.pdf",
    "22-16.pdf": UIP + "5_20251119_1323_pravilnik-o-opsegu-vrsti-javnozdravstvene-djelatnosti-koja-ne-moze-22-16.pdf",
}
SLUGS = {
    "immunisation": "pravilnik-o-nacinu-provedbe-obvezne-imunizacije-imunoprofilakse-i-kemoprofilakse-protiv-zaraznih-bolesti-te-o-"
                    "osobama-koje-se-podvrgavaju-toj-obvezi",
    "programme": "naredba-o-programu-obaveznih-imunizacija-stanovnistva-protiv-zaraznih-bolesti-u-2026-godini",
    "reporting": "pravilnik-o-nacinu-prijavljivanja-zaraznih-bolesti",
    "supervision": "pravilnik-o-nacinu-obavljanja-zdravstvenih-pregleda-osoba-pod-zdravstvenim-nadzorom",
    "hospital": "pravilnik-o-uslovima-i-nacinu-sprovodjenja-mjera-za-sprecavanje-i-suzbijanje-bolnickih-infekcija",
    "extent": "pravilnik-o-obimu-i-vrsti-javnozdravstvene-djelatnosti-koja-ne-moze-biti-predmetom-privatne-djelatnosti",
}
ARTICLE = re.compile(r"(?:Član|Članak|Члан) (\d+[a-z]?)\.")
PART = re.compile(r"[IVX]+(?:\.| ?[-–—]) ?\S.*")
SECTION = re.compile(r"[A-J]\. \S.*")
ITEM = re.compile(r"(?:\d{1,2}[.)] ?(?=[^\W\d_])|[a-zčćđšž]\) ?|[-–•] ?)\S")
NUMBERED = re.compile(r"\(\d+\) ")
DATE = r"[А-Яа-яЂ-Џђ-џA-Za-zčćžšđČĆŽŠĐ]+, \d+\. ?\d+\. ?\d{4}\."
PAGE = r"(?:Broj|Број) \d+ - (?:Страна|Stranica|Strana) \d+"
PAPER = r"(?:СЛУЖБЕНЕ НОВИНЕ ФЕДЕРАЦИЈЕ БиХ|SLUŽBENE NOVINE FEDERACIJE BiH)"
RUNNING = re.compile(f" ?(?:{DATE} {PAPER} {PAGE}|{PAGE} {PAPER} {DATE})")      # the page's running header
ARGS = argparse.Namespace()
ISSUE = "MH-3094"                                                                        # fbih_health_services.py sets its own
LISTS = ("Amendments: the act lists of Službene novine FBiH 2003–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match IMUNIZ "
         "--match ZARAZN --match 'BOLNI.K' --match 'JAVNO.?ZDRAV' --match NADZOROM; read 2026-12-29, MH-3094) show {}. Not "
         "conclusive: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005. The lists give titles only, so a repeal inside another act "
         "would not show.")


def read(name: str) -> bytes:
    path = (ARGS.raw or ROOT / "corpus" / "fbih" / ARGS.slug / "raw") / name
    if not ARGS.offline:
        raw, _, _ = fetch(SOURCES[name])
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(raw)
    return path.read_bytes()


def text_of(name: str, fixes: list[tuple[str, str]] = ()) -> str:
    return fix_once("\n".join(pdf_text.pdf_lines(read(name), HEADINGS)), list(fixes))


def block(text: str, start: str, end: str) -> list[str]:
    """The lines from the line `start` to the line that begins with `end`; both must be there."""
    i = text.index(f"\n{start}\n") + 1
    return text[i:text.index(f"\n{end}", i)].split("\n")


def heading_of(line: str) -> tuple[str, str]:
    """'(Predmet) Ovim …' as the article's title and the rest; the brackets of the title may nest."""
    depth = 0
    for i, c in enumerate(line):
        depth += (c == "(") - (c == ")")
        if not depth:
            return line[:i + 1], line[i + 1:].strip()
    raise SystemExit(f"open bracket: {line[:80]}")


def split(lines: list[str], titled: bool = False, positional: bool = False, inner: tuple[str, ...] = (),
          sections: dict[str, str] | None = None) -> list[dict]:
    """Articles of a bylaw. In one with numbered paragraphs a line with no number continues the paragraph; with `positional`
    each line is a paragraph, but for list items and the lines that start as `inner` says (a second paragraph in an item).
    `sections`: section titles of another form than SECTION, by the line that prints them."""
    articles: list[dict] = []
    titles = {"part": "", "section": ""}
    open_title = None
    starts = [i for i, line in enumerate(lines) if ARTICLE.fullmatch(line)]
    for i, line in enumerate(lines):
        following = next((s for s in starts if s > i), None)
        if m := ARTICLE.fullmatch(line):
            articles.append({"article": f"čl. {m[1]}", **{k: v for k, v in titles.items() if v}, "paragraphs": []})
            open_title = None
            continue
        if line in (sections or {}):
            titles["section"] = sections[line]
            open_title = "section"
            continue
        # A title stands directly above an article, in up to three lines, or above another title.
        if following is not None and following - i <= 5:
            between = lines[i:following]
            if PART.fullmatch(line) and line.isupper():
                titles.update(part=line, section="")
                open_title = "part"
                continue
            if SECTION.fullmatch(line) and not any(NUMBERED.match(x) for x in between) and line[-1] not in ".;,":
                titles["section"] = line
                open_title = "section"
                continue
            if open_title == "part" and line.isupper():
                titles["part"] += " " + line
                continue
        if open_title:
            raise SystemExit(f"text after a title: {line[:80]}")
        paragraphs = articles[-1]["paragraphs"]
        if titled and not paragraphs and "heading" not in articles[-1] and line.startswith("("):
            articles[-1]["heading"], line = heading_of(line)
            if not line:
                continue
        if not paragraphs or NUMBERED.match(line):
            paragraphs.append(line)
        elif ITEM.match(line) or line.startswith(inner or "\0"):
            paragraphs[-1] += "\n" + line
        elif positional:
            paragraphs.append(line)
        else:
            paragraphs[-1] += " " + line
    return articles


def numbers(paragraphs: list[str]) -> list[str]:
    return re.findall(r"\d+", " ".join(paragraphs))


def compare(name: str, ours: list[dict], other: list[dict], known: dict[str, str] | None = None) -> None:
    """Each article of the other language version has our paragraphs, list items and numbers, but for `known`."""
    known, seen = dict(known or {}), set()
    mine = {a["article"]: a for a in ours}
    for b in other:
        a = mine[b["article"]]
        same = ([p.count("\n") for p in a["paragraphs"]] == [p.count("\n") for p in b["paragraphs"]]
                and numbers(a["paragraphs"]) == numbers(b["paragraphs"]))
        if not same and b["article"] not in known:
            pairs = [(p, q) for p, q in zip(a["paragraphs"], b["paragraphs"])
                     if numbers([p]) != numbers([q]) or p.count("\n") != q.count("\n")]
            raise SystemExit(f"{name}: {b['article']} differs: {len(a['paragraphs'])} and {len(b['paragraphs'])} paragraphs; "
                             + "\n".join(pairs[0] if pairs else ("", "")))
        if not same:
            seen.add(b["article"])
    if seen != set(known):
        raise SystemExit(f"{name}: no longer different: {set(known) - seen}")
    print(f"{name}: {len(other)} articles compared, {len(seen)} known differences")


def squash(text: str) -> str:
    return re.sub(r"\s+", "", text)


def apply(articles: list[dict], texts: dict[str, str]) -> None:
    edits = json.loads((HERE / "amendments" / f"fbih-{ARGS.slug}.json").read_text(encoding="utf8"))
    for e in edits:                                    # what an edit inserts is in the amending act
        new = e["article"]["paragraphs"] if e["op"] == "insert_article" else [e["new"]] if e.get("new") else []
        source = squash(texts[e["by"].split()[0]])
        for p in new:
            if squash(p) not in source:
                raise SystemExit(f"{e['by']}: inserted text not in the source: {p[:80]}")
    print(f"{len(amend.apply(articles, edits))} edits applied")


def dump(articles: list[dict]) -> None:
    for a in articles:
        print("==", " | ".join(a.get(k, "") for k in ("article", "part", "section", "heading")))
        for i, p in enumerate(a["paragraphs"], 1):
            print(f"[{i}] {p}")


def write(title: str, gazette: str, names: list[str], articles: list[dict], notes: list[str], date: str,
          pages: list[str] = (), rank: str = "bylaw", **more) -> None:
    if ARGS.dump:
        dump(articles)
        return
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"irregular article sequence: {problems}")
    folder = ROOT / "corpus" / "fbih" / ARGS.slug
    folder.mkdir(parents=True, exist_ok=True)
    path = folder / "meta.json"
    old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    issue = gazette.split(",")[0].split()[-1]
    meta = {
        "title": title, "jurisdiction": "fbih", "rank": rank, "gazette": gazette,
        "source_urls": [SOURCES[n] for n in names] + list(pages),
        "fetched_at": old["fetched_at"] if ARGS.offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), **more, "notes": notes,
        "published": {"issue": issue, "date": date,
                      "source": f"act list of Službene novine FBiH {issue} on sluzbenilist.ba (gazette_toc.py, {ISSUE})"},
    }
    for key in ("validity", "norms_partial"):
        if key in old:
            meta[key] = old[key]
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles, {len(articles)} entries")


# --- 23/25, 53/25 -----------------------------------------------------------------------------------------------------------

def immunisation() -> None:
    text = text_of("23-25.pdf", [("(DTP- IPV-Hib)", "(DTP-IPV-Hib)"), ("(DTaP- IPV-Hib ili", "(DTaP-IPV-Hib ili"),
                                 ("osobama iz članka\n36. ovog", "osobama iz članka 36. ovog")])
    articles = split(block(text, "I. TEMELJNE ODREDBE", "Broj 03-02-6913-2/24"), titled=True)
    serbian = split((text[text.index("\nI. ОСНОВНЕ ОДРЕДБЕ\n") + 1:]).split("\n"), titled=True)
    compare("23/25 Serbian (the file ends in čl. 5)", articles, serbian[:4])
    amending = text_of("53-25.pdf")
    apply(articles, {"53/25": amending})
    write("Pravilnik o načinu provedbe obvezne imunizacije, imunoprofilakse i kemoprofilakse protiv zaraznih bolesti te o "
          "osobama koje se podvrgavaju toj obvezi", "Službene novine Federacije BiH 23/25, 53/25", ["23-25.pdf", "53-25.pdf"], articles, [
              "Rulebook of the Federal Minister of Health under čl. 45 st. 1 of the Zakon o zaštiti stanovništva od zaraznih bolesti "
              "(29/05), no. 03-02-6913-2/24 of 17. 3. 2025, Službene novine Federacije BiH 23/25 of 28. 3. 2025, in force on the "
              "eighth day after publication (čl. 64), 5. 4. 2025. Čl. 63 repeals the rulebook 22/19 with 12/21, 47/21 and 69/21.",
              "Text: gazette pages with a Unicode text layer posted by the Federal Ministry of Health, the Croatian version "
              "('članak', 'stavak', 'cjepivo'), the only one the file has whole; the Serbian one ends in čl. 5, and the script checks "
              "that čl. 1 to 4 of the two have the same paragraphs, items and numbers. The Bosnian version was not found. Its title, in the "
              "act list: 'Pravilnik o načinu provedbe obavezne imunizacije, imunoprofilakse i hemoprofilakse protiv zaraznih bolesti te "
              "o osobama koje se podvrgavaju toj obavezi'.",
              "53/25 (16. 7. 2025, in force 24. 7. 2025, its čl. 3), Croatian version of the Ministry's gazette pages, applied by "
              "amend.py: čl. 1 inserts the section 'G. Imunizacija protiv pneumokokne bolesti' with čl. 34a and renames the "
              "sections G to J as H to K; čl. 2 inserts čl. 58a. No official consolidated text was found.",
              LISTS.format("no other amendment of 23/25 after 53/25"),
              "Čl. 63 does not name an amendment 12/22 of the repealed rulebook, which the Ministry's list of regulations of 17. 2. 2023 "
              "gives; the act lists show none in 12/22.",
              "Not ingested: the forms 1 to 15 (čl. 62), page images in the file. They are blank forms and plan or report tables.",
              "Kept as published: 'obavIja' with a capital I (čl. 39), 'na daju' (čl. 9 st. 2), 'kontinutetu' (čl. 58a), 'influence', "
              "two articles with the same title (čl. 32 and 33), DTP-IPV-Hib in both items d) and e) of čl. 5 (e adds hepatitis B; the "
              "order 5/26 has DTP-IPV-Hib-HepB). Line-end hyphens in 'DTP-IPV-Hib' and 'DTaP-IPV-Hib' closed up.",
          ], "2025-03-28", [FMOH_PAGE])


# --- 5/26 -------------------------------------------------------------------------------------------------------------------

CHAPTER = re.compile(r"(I|II|III|IV)\. ([^\W\d_ ]{4,}.*)")
LETTER = re.compile(r"([A-MА-Ш])(?:\.| -) (\S.*)")
SUBTITLE = re.compile(r"[a-cа-ц]\) ")
ORDER_ITEM = re.compile(r"(?:\d\. |- )\S")


def order(lines: list[tuple[bool, str]]) -> list[dict]:
    """Chapters 'I.' … and, in I, sections 'A.' … of the order; lines come with whether they are indented (a new paragraph)."""
    entries: list[dict] = []
    chapter = heading = None
    kind = ""                                       # what the last line belongs to: title, subtitle, item, text
    letters = iter("ABCDEFGHIJKLM")
    previous = ""
    for indented, line in lines:
        upper = re.sub(r"(TIP|ТИП) [bб]$", r"\1", line).isupper()
        if not indented and upper and (m := CHAPTER.fullmatch(line)) and m[1] == ["I", "II", "III", "IV"][len({e["article"].split(".")[1]
                                                                                           for e in entries})]:
            chapter = m[1]
            entries.append({"article": f"čl. {chapter}", "heading": m[2], "paragraphs": []})
            kind = "title"
        elif not indented and upper and chapter == "I" and (m := LETTER.fullmatch(line)):
            entries.append({"article": f"čl. I.{next(letters)}", "part": f"I. {entries[0]['heading']}", "heading": m[2], "paragraphs": []})
            kind = "title"
        elif kind == "title" and upper and not indented:
            entries[-1]["heading"] += " " + line
        else:
            paragraphs = entries[-1]["paragraphs"]
            if SUBTITLE.match(line):
                paragraphs.append(line)
                kind = "subtitle"
            elif ORDER_ITEM.match(line) and kind != "wrap":
                paragraphs[-1] += "\n" + line
                kind = "item"
            elif kind == "subtitle":
                paragraphs[-1] += "\n" + line if indented else " " + line
                kind = "text" if indented else "subtitle"
            elif not paragraphs or kind == "title" or (
                    indented and (kind == "text" or previous[-1] in ".:" and line[0].isupper())):
                paragraphs.append(line)
                kind = "text"
            elif re.search(r"[^\W\d_]-$", previous) and not re.search(r"(?:DTaP|DTP|IPV|dimaveće)-$", previous):
                paragraphs[-1] = paragraphs[-1][:-1] + line
            else:
                paragraphs[-1] += ("" if previous.endswith("-") else " ") + line
        previous = line
    return entries


def order_lines(raw: bytes) -> list[tuple[bool, str]]:
    out = []
    for bottom, top, lines in pdf_text.page_lines(raw):
        if not lines:
            continue
        middle = (min(x.x0 for x in lines) + max(x.x1 for x in lines)) / 2
        for right in (False, True):
            column = [x for x in lines if (x.x0 >= middle - 5) == right and x.text.strip()]
            starts = Counter(round(x.x0) for x in column)
            left = min((x for x, n in starts.items() if n >= 3), default=0)
            out += [(x.x0 - left > 8, x.text.strip()) for x in column if not RUNNING.fullmatch(x.text.strip())
                    and not re.search(r"(?:Страна|Strana|Stranica) \d+", x.text)]
    return out


CALENDAR = """Dob | Vrsta vakcina | Napomena
Po rođenju | Hep B prva doza + BCG | Hep B odmah po rođenju, najbolje u roku od 12-24 sata
1 mjesec | Hep B druga doza | 
2 mjeseca | DTaP-IPV-Hib prva doza + PCV prva doza | 
4 mjeseca | DTaP-IPV-Hib druga doza + PCV druga doza | 
6 mjeseci | DTaP-IPV-Hib treća doza + Hep B treća doza | 
12 mjeseci | MRP prva doza | 
2. godina | PCV; DTaP-IPV-Hib | PCV revakcinacija, najbolje između 12. i 15. mjeseca; Prva revakcinacija vakcinom koja sadrži DTaP komponentu
5 – 7 godina | DTaP-IPV | Druga revakcinacija
6. godina | MRP druga doza | 
Do završnog razreda osnovne škole | Hep B (po shemi 0,1, 6 mjesec) | Samo za djecu koja su propustila vakcinaciju protiv hepatitisa B
Završni razred osnovne škole | dT | Svi učenici u završnom razredu osnovne škole bez obzira na dob
Završni razred srednje škole (trogodišnje i četverogodišnje SŠ) | dT | Vakcinišu se samo mladi koji su propustili revakcinaciju dT vakcinom u završnom razredu osnovne škole""".split("\n") + [
    "Tumač skraćenica:\n- BCG - Bacille Calmette-Guérin-vakcina protiv tuberkuloze\n- Hep B - vakcina protiv hepatitisa B\n"
    "- DTaP-IPV - kombinirana vakcina protiv difterije, tetanusa, pertusisa (acelularno), poliomijelitisa (inaktivno)\n"
    "- DTaP-IPV-Hib - kombinirana vakcina protiv difterije, tetanusa, pertusisa (acelularno), poliomijelitisa (inaktivno) i "
    "hemofilusa influence tip b\n- PCV – konjugirana vakcina protiv pneumokoka\n- MRP - vakcina protiv morbila, rubeole i "
    "parotitisa\n- dT (pro adultis) - vakcina protiv difterije i tetanusa za djecu stariju od 7 godina"]
TETANUS = [
    "Potreba za aktivnom i pasivnom imunizacijom, ovisi o stanju rane i pacijentovog prijašnjeg imunizacijskog statusa (Tabela 1.).",
    "Ako je poznato da odrasla ozlijeđena osoba nije nikada ranije primila tri doze vakcine ili se ne zna da li je ikada ranije "
    "primila vakcinu protiv tetanusa, potrebno je primjeniti postekspozicijsku vakcinaciju po shemi 0-1-6 do 12 mjeseci.",
    "Za pacijente mlađe od sedam godina preporučuje se vakcina koje sadrži tetanus komponentu - DT, DTaP vakcina "
    "(difterija/tetanus za djecu ili difterija/tetanus/pertusis), a za pacijente dobi od sedam i više godina preporučuje se dT "
    "vakcina (difterija/tetanus vakcina za odrasle).",
    "Osobe s većom kontaminiranom ranom, trebaju primiti i odgovarajuću dozu humanog antitetanusnog imunoglobulina - 250 i.j. "
    "humanog antitetanusnog imunoglobulina (HTIG) intramuskularno na drugo mjesto (suprotna ruka od one gdje je primljena vakcina "
    "ili u gluteus) ili 500 i.j. kod dubokih, kontaminiranih, tetanogenih rana.",
    "Osobu koja je primila tri ili više doza vakcine protiv tetanusa, ako je proteklo više od deset godina od zadnje doze vakcine "
    "protiv tetanusa, potrebno je nakon ozljeđivanja revakcinisati jednom dozom vakcine protiv tetanusa.",
    "Osobu koja je primila tri ili više doza vakcine protiv tetanusa, kod većih kontaminiranih rana ako je proteklo pet do deset "
    "godina od zadnje doze vakcine protiv tetanusa, potrebno je revakcinisati jednom dozom vakcine protiv tetanusa.",
    "Tabela 1. Postekspozicijska profilaksa tetanusa",
    "Podaci o ranijem vakcinisanju protiv tetanusa (vakcine koja sadrže tetanus komponentu) | Čista, manja rana: Tetanus | Čista, "
    "manja rana: HTIG | Sve druge rane*: Tetanus | Sve druge rane*: HTIG",
    "Manje od 3 doze ili je nepoznato | DA | NE | DA | DA",
    "3 ili više doza | NE** | NE | NE*** | NE****",
    "*Kao što su rane kontaminirane blatom, fecesom, zemljom, pljuvačkom, ubodne rane, razderotine, prostrijelne rane, nagnječenja, "
    "opekotine i smrzotine i sl.",
    "**DA, ako je prošlo više od deset godina od zadnje doze vakcine koja sadrži tetanus toksoid",
    "***DA, ako je prošlo više od pet godina od zadnje doze vakcine koja sadrži tetanus toksoid",
    "****DA, u slučaju visokog rizika, teška kontaminacija sa materijalom koji najvjerojatnije sadrži spore tetanusa i/ili opsežne "
    "devitalizacije tkiva.",
]


def programme() -> None:
    lines = order_lines(read("5-26.pdf"))
    opening = {"I. ОСНОВНЕ ОДРЕДБЕ": "sr", "I. OSNOVNE ODREDBE": "bs", "I. TEMELJNE ODREDBE": "hr"}
    versions, start = {}, None
    for i, (_, line) in enumerate(lines):
        if line in opening:
            start = (opening[line], i)
        elif start and re.match(r"(?:Broj|Број) 03-02-0034-1/26", line):
            versions[start[0]] = order(lines[start[1]:i])
            start = None
    if set(versions) != {"sr", "bs", "hr"}:
        raise SystemExit(f"language versions: {list(versions)}")
    entries = versions["bs"]
    for key in ("sr", "hr"):
        known = KNOWN_ORDER.get(key, {})
        compare(f"5/26 {key}", entries, versions[key], known)
    for entry in entries:
        entry["paragraphs"] = [p.replace("od +20C do +80C", "od +2°C do +8°C").replace("kortikosteroidimaveće", "kortikosteroidima-veće")
                               for p in entry["paragraphs"]]
    entries.append({"article": "Prilog 1", "heading": "KALENDAR IMUNIZACIJE ZA 2026. GODINU", "paragraphs": [p.rstrip() for p in CALENDAR]})
    entries.append({"article": "Prilog 2", "heading": "SMJERNICE ZA POSTEKSPOZICIJSKU VAKCINACIJU PROTIV TETANUSA", "paragraphs": TETANUS})
    write("Naredba o programu obaveznih imunizacija stanovništva protiv zaraznih bolesti u 2026. godini",
          "Službene novine Federacije BiH 5/26", ["5-26.pdf"], entries, [
              "Order of the Federal Minister of Health on the proposal of the Institute of Public Health of FBiH, under čl. 44 of the Zakon o "
              "zaštiti stanovništva od zaraznih bolesti (29/05), no. 03-02-0034-1/26 of 20. 1. 2026, Službene novine Federacije BiH 5/26 "
              "of 23. 1. 2026 (act 107), in force on the day after publication (chapter IV), 24. 1. 2026. It is the programme for "
              "2026; one is issued each year (2025: 26/25).",
              "Text: gazette pages with a Unicode text layer posted by the Federal Ministry of Health, the Bosnian version (pp. 23–28 of "
              "the issue's text). The script checks on every run that the Serbian and the Croatian version have the same paragraphs, list "
              "items and numbers in each section, but for the differences listed in it (KNOWN_ORDER).",
              "The order has no articles: chapter I is 'čl. I' (its opening text) and 'čl. I.A' to 'čl. I.M' (its lettered sections; "
              "section I is 'čl. I.I'), chapters II to IV are 'čl. II' to 'čl. IV'. Paragraphs are not numbered; each entry is one "
              "paragraph as the indents show it, a sub-title 'a) Vakcinacija' standing on the first line of the paragraph below it.",
              "Prilog 1 (calendar) and Prilog 2 (tetanus after exposure) are page images, transcribed from the Bosnian ones: one paragraph per "
              "table row, cells joined by ' | ', '; ' between two lines of one cell; the two-row header of Tabela 1 is one row.",
              "The versions differ in section A. The Croatian one has a paragraph that the Bosnian and the Serbian do not: 'Djeca koja se prvi put "
              "cijepe nakon navršenih dvanaest mjeseci, docjepljuju se jednom dozom kombiniranog DTaP-IPV cjepiva do navršene sedme godine "
              "života, s razmakom od najmanje godinu dana nakon cjepljenja.' The next one speaks of 'Docjepljivanje' (revaccination) up to "
              "the age of thirteen, where the Bosnian, paragraph 13, has 'Vakcinacija'.",
              LISTS.format("no amendment of this order"),
              "Corrected: '+20C do +80C' (section M), a raised zero for the degree sign, to '+2°C do +8°C', as the same section prints it "
              "further on. Kept as printed: 'kombirane', 'vakcinom koje sadrži', 'odnosno revakcinisana'.",
          ], "2026-01-23", [FMOH_PAGE], paragraphs_by_position=True)


KNOWN_ORDER: dict[str, dict[str, str]] = {"hr": {
    "čl. I.A": "one more paragraph, before 'Docjepljivanje … do trinaeste godine života'",
    "čl. I.M": "paragraph 14 is two, 'Odgovorna osoba dužna je:' standing alone",
}}


# --- 101/12 ----------------------------------------------------------------------------------------------------------------

def reporting() -> None:
    text = text_of("101-12.pdf", [
        ("higijenskoepidemiološkoj", "higijensko-epidemiološkoj"),
        ("(Obrazac br.\n8.).", "(Obrazac br. 8.)."),
        ("tuberkuloze i rezistencije na\nMycobacterium", "tuberkuloze i rezistencije na Mycobacterium"),
        ("(u daljnjem tekstu:\nZakon)", "(u daljnjem tekstu: Zakon)"),
    ])
    lines = block(text, "I – OPĆE ODREDBE", "Broj 01-37-7242/12")
    head = lines.index("R/b MKB BOLEST / STANJE")
    tail = next(i for i, x in enumerate(lines) if x.startswith("2) Laboratorijski"))
    rows = (HERE / "fbih_public_health_diseases.txt").read_text(encoding="utf8").rstrip("\n").split("\n")
    if squash("".join(rows)).replace("|", "") != squash("".join(lines[head + 1:tail])) or len(rows) != 84:
        raise SystemExit("the table of diseases is not the page's")
    articles = split(lines[:head] + ["- @table"] + lines[tail:])
    table = "\n".join(["R/b | MKB | BOLEST / STANJE |"] + [r.rstrip() for r in rows])
    articles[1]["paragraphs"][0] = fix_once(articles[1]["paragraphs"][0], [("- @table", table)])
    cyrillic = text[:text.index("\nБрој 01-37-7242/12")]
    serbian = split(cyrillic[cyrillic.index("\nЧлан 15.\n") + 1:].split("\n"))
    compare("101/12 Serbian (the file begins in čl. 14)", articles, serbian)
    write("Pravilnik o načinu prijavljivanja zaraznih bolesti",
          "Službene novine Federacije BiH 101/12", ["101-12.pdf"], articles, [
              "Rulebook of the Federal Minister of Health under čl. 19 of the Zakon o zaštiti stanovništva od zaraznih bolesti (29/05), no. "
              "01-37-7242/12 of 14. 11. 2012, Službene novine Federacije BiH 101/12 of 28. 11. 2012, in force on the eighth day after "
              "publication (čl. 24), 6. 12. 2012. Čl. 23 repeals the rulebooks 11/92 (SFRJ) and 46/89 (SR BiH).",
              "Text: gazette pages with a Unicode text layer posted by the Ministry of Health of Kanton Sarajevo (mz.ks.gov.ba), the "
              "Bosnian version, whole. The file also has the Serbian text from čl. 14 st. 1 on; the script checks that čl. 15 to 24 have the "
              "same paragraphs and numbers.",
              "Čl. 2 item 1: the table of 84 diseases is one line per row, cells joined by ' | ' (number, MKB code, disease, Latin name), "
              "from scripts/corpus/fbih_public_health_diseases.txt, checked letter for letter against the text layer. A cell is empty where the "
              "page has none (codes of no. 3, 5, 6, 13, 23, 32–34, 38, 79, 80; Latin name of no. 38).",
              LISTS.format("no amendment of this rulebook"),
              "Not ingested: the forms 1 to 10, page images in the file.",
              "Kept as printed: 'CRVENKA KONGENTALNA', 'RUBELOA', 'MIKROSPORIDIJZA', 'E. COLLI', the bracket never closed after 'broj 84/10' "
              "(čl. 12 st. 1 item 1), items cited 'tač. 1. - 5.' though printed '1)'. Hyphen put back in 'higijensko-epidemiološkoj' (čl. 13), "
              "lost at a line end.",
          ], "2012-11-28", ["https://mz.ks.gov.ba/propisi/propisi-ministarstva"])


# --- 20/08, 39/14 -----------------------------------------------------------------------------------------------------------

def supervision() -> None:
    text = text_of("20-08.pdf", [("PLU]NE KUGE", "PLUĆNE KUGE"), ("protuepidemijsko- epidemiološko", "protuepidemijsko-epidemiološko")])
    articles = split(block(text, "Član 1.", "Broj 01-37-2968/08"), positional=True)
    amending = text_of("39-14-supervision.pdf")
    for words in ("član 10., briše se.", "članak 10., briše se.", "члан 10., брише се."):
        if amending.count(words) != 1:
            raise SystemExit(f"39/14: {words}")
    apply(articles, {"39/14": amending})
    write("Pravilnik o načinu obavljanja zdravstvenih pregleda osoba pod zdravstvenim nadzorom",
          "Službene novine Federacije BiH 20/08, 39/14", ["20-08.pdf", "39-14-supervision.pdf"], articles, [
              "Rulebook of the Federal Minister of Health under čl. 39 of the Zakon o zaštiti stanovništva od zaraznih bolesti (29/05), no. "
              "01-37-2968/08 of 8. 4. 2008, Službene novine Federacije BiH 20/08 of 17. 4. 2008, in force on the eighth day after "
              "publication (čl. 13), 25. 4. 2008.",
              "Text of 20/08: a retyped copy with a text layer posted by the Ministry of Health of Kanton Sarajevo (mz.ks.gov.ba), not the gazette page, "
              "in one language version; it could not be compared with another text.",
              "39/14 (21. 5. 2014, in force 29. 5. 2014, its čl. 2) deletes čl. 10: health examinations before and during employment are done "
              "by health institutions with an organised hygiene and epidemiology service. Read on the gazette page posted by the same "
              "ministry, in all three versions; applied by amend.py. The article keeps its number with '(brisano)'.",
              LISTS.format("no other amendment of this rulebook"),
              "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'). In čl. 2 the items '1.' and '2.' have bullets, "
              "which the text cites as 'alineja'.",
              "Not ingested: the form of the sanitary card (Prilog 1, 'Sanitarna legitimacija', čl. 11), an image in the file.",
              "Corrected: 'PLU]NE' to 'PLUĆNE' (čl. 9), the code of 'Ć' in the old gazette font. Kept as printed: 'obavljnja' (čl. 12), 'Merburg', "
              "'medecine' (čl. 9).",
          ], "2008-04-17", ["https://mz.ks.gov.ba/propisi/propisi-ministarstva"], paragraphs_by_position=True)


# --- 84/10 -----------------------------------------------------------------------------------------------------------------

def hospital() -> None:
    text = text_of("84-10.pdf", [("sestara- tehničara", "sestara-tehničara")])
    articles = split(block(text, "I. OSNOVNE ODREDBE", "Broj 01-37-7216/10"), positional=True,
                     inner=("Bolnička infekcija utvrđuje se", "Odjeli visokog", "Odjeli srednjeg", "Odjeli niskog"))
    write("Pravilnik o uslovima i načinu sprovođenja mjera za sprečavanje i suzbijanje bolničkih infekcija",
          "Službene novine Federacije BiH 84/10", ["84-10.pdf"], articles, [
              "Rulebook of the Federal Minister of Health under čl. 52 of the Zakon o zaštiti stanovništva od zaraznih bolesti (29/05), no. "
              "01-37-7216/10 of 8. 12. 2010, Službene novine Federacije BiH 84/10 of 15. 12. 2010, in force on the eighth day after "
              "publication (čl. 17), 23. 12. 2010.",
              "Text: a retyped copy with a text layer posted by the Ministry of Health of Kanton Sarajevo (mz.ks.gov.ba), not the gazette page, in one "
              "language version; it could not be compared with another text.",
              LISTS.format("no amendment of this rulebook"),
              "Paragraphs are not numbered and are cited by position. In čl. 2 the second paragraph of item 1 and the three categories of item 5 "
              "('alineje' in the text) are lines of their item.",
              "Not ingested: the forms 1 to 4 (čl. 15), images in the file.",
              "Kept as printed: 'tač. 3. do 7. tač. 11. do17. i tač. 20. i 21.' (čl. 14), 'hiruruške' (čl. 2), 'kontinuiranu edukacije' "
              "(čl. 8), 'timu koji istu prosljeđuju' (čl. 12 st. 1).",
          ], "2010-12-15", ["https://mz.ks.gov.ba/propisi/propisi-ministarstva"], paragraphs_by_position=True)


# --- 69/12, 39/14, 22/16 ----------------------------------------------------------------------------------------------------

def extent() -> None:

    def clean(name: str) -> str:
        text = RUNNING.sub("", text_of(name))
        text = re.sub(r"\(u daljem tekstu:\nFederacija\)", "(u daljem tekstu: Federacija)", text)
        return re.sub(r"kantona i Federacije,\n(kao i)", r"kantona i Federacije, \1", text)
    articles = split(block(clean("69-12.pdf"), "I. OSNOVNE ODREDBE", "Broj 01-37-4816/12"), positional=True)
    croatian = split(block(clean("69-12-hr.pdf"), "I. TEMELJNE ODREDBE", "Broj 01-37-4816/12"), positional=True)
    compare("69/12 Croatian", articles, croatian)
    apply(articles, {"39/14": text_of("39-14-extent.pdf"), "22/16": text_of("22-16.pdf")})
    write("Pravilnik o obimu i vrsti javnozdravstvene djelatnosti koja ne može biti predmetom privatne djelatnosti",
          "Službene novine Federacije BiH 69/12, 39/14, 22/16", ["69-12.pdf", "69-12-hr.pdf", "39-14-extent.pdf", "22-16.pdf"], articles, [
              "Rulebook of the Federal Minister of Health under čl. 51 st. 2 with čl. 236 st. 1 alineja 9 of the Zakon o zdravstvenoj zaštiti "
              "(46/10), no. 01-37-4816/12 of 13. 8. 2012, Službene novine Federacije BiH 69/12 of 17. 8. 2012, in force on the eighth day "
              "after publication (čl. 13), 25. 8. 2012.",
              "Text: gazette pages with a Unicode text layer, the Bosnian version from the Ministry of Health of Kanton Sarajevo (mz.ks.gov.ba). The script "
              "checks on every run that the Croatian version (file of the institute for public health of West Herzegovina, uip-zzh.com) has "
              "the same paragraphs, list items and numbers in every article.",
              "Amendments applied by amend.py: 39/14 čl. 1 (21. 5. 2014, in force 29. 5. 2014) replaces alineja 5 of čl. 7 st. 1, the "
              "supervision of carriers, employed and other persons; 22/16 čl. 1 (23. 3. 2016, in force 31. 3. 2016) deletes it and "
              "renumbers alineje 6 to 15 as 5 to 14. So from 31. 3. 2016 this supervision is no longer reserved to public institutions.",
              LISTS.format("no other amendment of this rulebook"),
              "The list of the institute for public health of West Herzegovina gives the first gazette number as 6/12; the page is of 69/12.",
              "Paragraphs are not numbered and are cited by position; list items ('–') are cited as 'alineja'. Kept as printed: 'zašititi' (čl. 4).",
          ], "2012-08-17", ["https://uip-zzh.com/zakoni-detaljno?id=5"], paragraphs_by_position=True)


ACTS = {f.__name__: f for f in (immunisation, programme, reporting, supervision, hospital, extent)}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDFs in --raw instead of downloading them")
    parser.add_argument("--raw", type=Path, help="folder of the PDFs (default: raw/ in the act's folder)")
    parser.add_argument("--only", choices=ACTS)
    parser.add_argument("--dump", action="store_true", help="print the articles instead of writing them")
    parser.parse_args(namespace=ARGS)
    for key, build in ACTS.items():
        if ARGS.only in (None, key):
            ARGS.slug = SLUGS[key]
            build()
    return 0


if __name__ == "__main__":
    sys.exit(main())
