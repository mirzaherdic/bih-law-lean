#!/usr/bin/env python3
"""Ingests ten FBiH acts of the health care domain (MH-3093): the law on medicines 109/12; the law on quality, safety and accreditation
in health care 59/05 with 52/11 and 6/17; the tobacco law 38/22 and its two rulebooks 41/24; the law on the financial consolidation of
public health institutions 34/22 with the correction 77/22, and its rulebooks 52/22 (two) and 101/22 (two).

  python3 scripts/corpus/fbih_medicines_tobacco_consolidation.py [--offline] [--only KEY] [--dump]

The texts are the gazette pages (59/05: a retyped copy) that the Federal Ministry of Health posts. Every run compares each with a second
text: the Government's registers word for word (109/12, 38/22, 34/22), or the gazette's other language versions by articles, paragraphs,
list items and numbers. 52/22 has one version each; the quarterly reports 101/22 is a scan, transcribed. The notes are in
fbih_medicines_tobacco_consolidation_notes.py. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fbih_register  # noqa: E402
import pdf_text  # noqa: E402
import yu_font  # noqa: E402
from fbih_carers_military_pension_funds import differences  # noqa: E402
from fbih_forests import fetch  # noqa: E402
from fbih_medicines_tobacco_consolidation_notes import NOTES  # noqa: E402
from fbih_pharmacy_rulebooks import dump, fix_once  # noqa: E402
from fetch_act import ARTICLE, ROOT, check_sequence, count_articles  # noqa: E402

M = "https://fmoh.gov.ba/uploads/files/"
G = "https://fbihvlada.gov.ba/"
FONT = str.maketrans("ĉĈţŢĊċ\uf0b7", "čČžŽđđ-")   # the wrong code points of the Ministry's retyped copies (fbih_infectious.py)
HEADING = re.compile(r"(?:Član|Članak|Чл[aа]н) (\d+)\.?")
PART = re.compile(r"(?:POGLAVLJE |ПОГЛАВЉЕ )?[IVX]+(?:\.| ?-) ?.*")
PARAGRAPH = re.compile(r"\(\d+\.?\) ")
ITEM = re.compile(r"(?:[a-zčćđšžа-џ]{1,2}\)|\d{1,2}[.)]|-) ?(?=\S)")
OPEN = re.compile(r"(?:tekstu|тексту):$|\b(?:[Čč]l|st|al|tač|br)\.$|\b(?:[Čč]lan(?:a|u|om|ka|ku|kom|ak)?|[Чч]лан(?:а|у|ом)?|stav(?:a|u|om)?|broj) ?$")   # a citation goes on


def logical(lines: list[str], act: dict) -> list[str]:
    """Joins a title or a sentence that goes on in the next line."""
    out: list[str] = []
    for line in lines:
        before = out[-1] if out else ""
        if out and (re.match(r"\(\d+\) [a-z]", line) or OPEN.search(before)
                    or re.search(r"\b(?:član|члан)\w* \d+\.$", before) and not (PARAGRAPH.match(line) or ITEM.match(line) or HEADING.fullmatch(line) or PART.fullmatch(line))):   # '… po odredbama st. / (1) do (5) ovog člana'
            out[-1] += " " + line
            continue
        starts = HEADING.fullmatch(line) or PARAGRAPH.match(line) or ITEM.match(line) or line.startswith(act.get("keep", ("\0",)))
        title = before.isupper() and line.isupper() and not HEADING.fullmatch(line) and not PART.fullmatch(line)
        if before and not HEADING.fullmatch(before) and (title or not starts and not line[0].isupper() and line[0] not in "(\""):
            out[-1] += " " + line
        else:
            out.append(line)
    return out


def heading(line: str) -> tuple[str, str]:
    """'(Predmet) Ovim zakonom …' as the title and the text after it."""
    depth = 0
    for i, c in enumerate(line):
        depth += (c == "(") - (c == ")")
        if not depth:
            return line[:i + 1], line[i + 1:].strip()
    raise SystemExit(f"open title: {line[:60]!r}")


def split(lines: list[str], act: dict) -> list[dict]:
    articles: list[dict] = []
    part = section = ""
    fresh = False
    for line in lines:
        if PART.fullmatch(line) and line.isupper():
            part, section = line, ""
        elif line in act.get("sections", ()) or re.match(r"(?:Odjeljak|DIO) [A-E]\.? ", line):
            section = line
        elif m := HEADING.fullmatch(line):
            articles.append({"article": f"čl. {m[1]}", **({"part": part} if part else {}), **({"section": section} if section else {}), "paragraphs": []})
            fresh = True
        else:
            a = articles[-1]
            if fresh and line.startswith("(") and not PARAGRAPH.match(line):
                title, line = heading(line)
                a["paragraphs"], a["heading"] = a.pop("paragraphs"), title
                a["paragraphs"] = a.pop("paragraphs")
            fresh = False
            if not line:
                continue
            own = act.get("own_paragraphs", {}).get(a["article"])
            new = re.match(own, line) if own else PARAGRAPH.match(line) or not act["numbered"] and not ITEM.match(line)
            if a["paragraphs"] and not new:
                a["paragraphs"][-1] += "\n" + line
            else:
                a["paragraphs"].append(line)
    return articles


def cut(text: str, first: str, last: str) -> str:
    start = ("\n" + text).index("\n" + first)
    return text[start:text.index("\n" + last, start)]


def shape(article: dict) -> tuple[list[int], list[str]]:
    return [p.count("\n") for p in article["paragraphs"]], re.findall(r"\d+", "\n".join(article["paragraphs"]))


def squeeze(text: str) -> str:
    return re.sub(r"\W+", "", text).lower()


def compare(act: dict, articles: list[dict], text: str, page: str) -> None:
    """The second text the act names: a register page word for word, or the other language versions by shape."""
    if act.get("second"):
        other = cut(page, *act["second_cut"])
        found = differences(cut(text, *act["cut"]), other)
        if found != act.get("differs", []):
            raise SystemExit(f"{act['slug']}: the second text differs: {found}")
    seen = {}
    for name, (first, last) in act.get("versions", {}).items():
        other = split(logical([x for x in cut(act["pages"], first, last).split("\n") if x not in act.get("running", ())],
                              {**act, "keep": ("\0",)}), act)
        if [a["article"] for a in other] != [a["article"] for a in articles]:
            raise SystemExit(f"{act['slug']} {name}: other articles")
        for a, b in zip(articles, other):
            if shape(a) != shape(b):
                seen[f"{name} {a['article']}"] = (shape(a), shape(b))
    if set(seen) != set(act.get("known", ())):
        raise SystemExit(f"{act['slug']}: versions differ: {json.dumps(seen, ensure_ascii=False, indent=1)}")


def apply_edits(act: dict, articles: list[dict], texts: dict[str, str]) -> list[dict]:
    edits = json.loads((HERE / "amendments" / f"fbih-{act['slug']}.json").read_text(encoding="utf8"))
    for edit in edits:
        for value in [edit.get("new", ""), *edit.get("paragraphs", [])]:
            if value != "(brisano)" and squeeze(value) not in texts[edit["by"].split()[0]]:
                raise SystemExit(f"{edit['by']}: not in the amending act: {value[:60]!r}")
    amend.apply(articles, edits)
    return articles


SCAN = "fbih-pravilnik-o-kvartalnim-izvjestajima-konsolidacija-101-22.txt"
# Read (MH-3093): in these articles the other version's text layer only breaks a line where the page does not, before a capital letter.
BREAKS = {"medicines": ("sr čl. 2", "sr čl. 3"), "commission": ("sr čl. 7",),
          "smoking-rooms": ("hr čl. 2", "hr čl. 13", "sr čl. 3")}
CONSOLIDATION = "u Federaciji Bosne i Hercegovine"
ACTS = {
    "medicines": {
        "slug": "zakon-o-lijekovima", "title": "Zakon o lijekovima", "rank": "law", "issues": "109/12", "date": "2012-12-19", "count": 20,
        "url": M + "Zakon_o_lijekovima_109_12.pdf", "numbered": False,
        "second": G + "bosanski/zakoni/2012/zakoni/34bos.html", "second_cut": ("OSNOVNE ODREDBE", "Predsjedavajući"),
        "cut": ("I. OSNOVNE ODREDBE", "Predsjedavajući Doma"), "sections": ("1. Liste lijekova",),
        "differs": [("I .", ""), ("1 .", "")],
        "fixes": [("\nAgencija) je", " Agencija) je"), ("\nMinistarstvo).\n", " Ministarstvo).\n")],
        "versions": {"hr": ("I - TEMELJNE ODREDBE", "Predsjedatelj Doma"), "sr": ("I - ОСНОВНЕ ОДРЕДБЕ", "Предсједавајући Дома")},
        "known": BREAKS["medicines"],
    },
    "accreditation": {
        "slug": "zakon-o-sistemu-poboljsanja-kvaliteta-sigurnosti-i-o-akreditaciji-u-zdravstvu",
        "title": "Zakon o sistemu poboljšanja kvaliteta, sigurnosti i o akreditaciji u zdravstvu", "rank": "law",
        "issues": "59/05, 52/11, 6/17", "date": "2005-10-12", "count": 56,
        "url": M + "Zakon_o_sistemu_poboljsanja_kvalitete__sigurnosti_i_o_akreditaciji_u_zdravstvu__59-05.pdf", "numbered": False,
        "also": ["https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/broj-59_akaz.pdf"],
        "cut": ("I. OPĆE ODREDBE", "Predsjedavajući Doma"),
        "sections": ("1. Zdravstvene ustanove", "2. Zdravstveni radnici i zdravstveni saradnici", "3. Korisnici zdravstvenih usluga", "4. Zavodi za javno zdravstvo",
                     "5. Zavodi zdravstvenog osiguranja", "6. Komore i udruženja zdravstvenih radnika", "7. Ministarstva zdravstva", "Organizacija i rad Agencije",
                     "Savjetodavno vijeće", "Upravni odbor", "Nadležni ocjenjivači vanjske provjere kvaliteta", "Direktor Agencije", "Statut Agencije",
                     "Finansiranje Agencije", "1. Dodjela akreditacije", "2. Ukidanje akreditacije", "3. Obnova akreditacije"),
        # The gazette page (p. 5004, 5006) against the retyped copy: a lost hyphen, and one paragraph split in two in čl. 33.
        "fixes": [("farmaceutskoinspekcijskog", "farmaceutsko-inspekcijskog"), ("\nNakon toga Agencija", " Nakon toga Agencija")],
        "amendments": [("52/11", M + "Izmjene_AKAZ_52_11.pdf", yu_font.decode), ("6/17", M + "AKAZ_izmjena_6_17.pdf", str)],
    },
    "tobacco": {
        "slug": "zakon-o-kontroli-i-ogranicenoj-upotrebi-duhana-duhanskih-i-ostalih-proizvoda-za-pusenje",
        "title": "Zakon o kontroli i ograničenoj upotrebi duhana, duhanskih i ostalih proizvoda za pušenje", "rank": "law",
        "issues": "38/22", "date": "2022-05-20", "count": 45,
        "url": M + "Zakon%20o%20kontroli%20i%20ogranicenoj%20upotrebi%20duhana%20-%20Sl.%20novine%2038_22.pdf", "numbered": True,
        "after": "O KONTROLI I OGRANIČENOJ UPOTREBI DUHANA,\n", "last_copy": True, "keep": ("i stavljen je na tržište nakon",),
        "second": G + "bs/24-zakon-o-kontroli-i-ogranicenoj-upotrebi-duhana-duhanskih-i-ostalih-proizvoda-za-pusenje",
        "second_cut": ("POGLAVLJE I. -", "Predsjedavaju"), "cut": ("POGLAVLJE I. -", "Predsjedavaju"),
        "fixes": [("audiovizuelnim materijalima", "audio-vizuelnim materijalima"), ("ugljenmonoksida obavlja", "ugljen-monoksida obavlja"),
                  ("ugljenmonoksida u cigaretam", "ugljen-monoksida u cigaretam"), ("vaspitnoobrazovnih", "vaspitno-obrazovnih")],
    },
    "smoking-rooms": {
        "slug": "pravilnik-o-uslovima-za-posebne-prostore-za-pusenje", "rank": "bylaw",
        "title": "Pravilnik o uslovima za posebne prostore za pušenje u smislu izuzetaka od zabrane pušenja", "issues": "41/24", "date": "2024-06-05", "count": 24,
        "url": M + "Pravilnik%20o%20uvjetima%20za%20prostore%20za%20pusenje%20-%20Sl.%20nov.%2041_24.pdf", "numbered": True,
        "cut": ("POGLAVLJE I. OSNOVNE ODREDBE", "Broj 01-02-2959/24"), "annexes": True,
        "versions": {"hr": ("POGLAVLJE I.\nTEMELJNE", "Broj 01-02-2959/24"), "sr": ("ПОГЛАВЉЕ I", "Број 01-02-2959/24")},
        "known": BREAKS["smoking-rooms"],
    },
    "signs": {
        "slug": "pravilnik-o-obliku-i-sadrzaju-oznaka-o-zabrani-prodaje-i-zabrani-pusenja", "rank": "bylaw",
        "title": "Pravilnik o obliku i sadržaju oznaka o zabrani prodaje i zabrani pušenja", "issues": "41/24", "date": "2024-06-05", "count": 4,
        "url": M + "Pravilnik%20o%20oznakama%20zabrane%20prodaje%20i%20zabrane%20pusenja%20-%20Sl.%20nov.%2041_24.pdf", "numbered": True,
        "after": "O OBLIKU I SADRŽAJU OZNAKA O ZABRANI\nPRODAJE I ZABRANI PUŠENJA\n", "cut": ("Član 1.", "Broj 01-02-2960/24"),
        "fixes": [("objavl\u0458ivanja", "objavljivanja")],
        "versions": {"hr": ("Članak 1.\n(Predmet pravilnika)", "Broj 01-02-2960/24"), "sr": ("Члан 1.\n(Предмет правилника)", "Број 01-02-2960/24")},
    },
    "consolidation": {
        "slug": "zakon-o-finansijskoj-konsolidaciji-i-restrukturiranju-javnih-zdravstvenih-ustanova",
        "title": "Zakon o finansijskoj konsolidaciji i restrukturiranju javnih zdravstvenih ustanova " + CONSOLIDATION, "rank": "law",
        "issues": "34/22, 77/22", "date": "2022-05-06", "count": 33,
        "url": M + "Zakon%20o%20finansijskoj%20konsolidaciji.pdf", "numbered": True,
        "second": G + "bs/23-zakon-o-finansijskoj-konsolidaciji-i-restrukturiranju-javnih-zdravstvenih-ustanova-u-federaciji-bosne-i-hercegovine",
        "second_cut": ("I - OPĆE ODREDBE", "Predsjedavajući"), "cut": ("I - OPĆE ODREDBE", "Predsjedavajući Doma"),
        "own_paragraphs": {"čl. 15": r"\d\)"}, "fixes": [("univerzitetskokliničkih", "univerzitetsko-kliničkih"),
                  *((f"{end} Član {n}.\n", f"{end}\nČlan {n}.\n") for end, n in (("poreznog duga", 9), ("plata zaposlenika", 16), ("komunalne usluge", 17), ("dobavljačima roba", 18)))],
        "amendments": [("77/22", "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2022/Ispravka_Zakona-fin-konsolidacija-zdr-ustanova-77-22.pdf", str)],
    },
    "application": {
        "slug": "pravilnik-o-sadrzaju-dokumentacije-uz-zahtjev-za-finansijsku-konsolidaciju-zdravstvenih-ustanova", "rank": "bylaw",
        "title": "Pravilnik o sadržaju dokumentacije koja se dostavlja uz zahtjev za pokretanje postupka financijske konsolidacije i/ili restruktuiranja za javne "
                 "zdravstvene ustanove " + CONSOLIDATION, "issues": "52/22", "date": "2022-07-01", "count": 7,
        "url": M + "Pravilnik%20o%20sadrzaju_finansijska%20konsolidacija.pdf", "numbered": True, "cut": ("I. OPĆE ODREDBE", "Broj 06-02-3926/22"),
    },
    "programme": {
        "slug": "pravilnik-o-metodologiji-izrade-i-sadrzaju-programa-finansijske-konsolidacije-zdravstvenih-ustanova", "rank": "bylaw",
        "title": "Pravilnik o metodologiji izrade i sadržaj programa finansijske konsolidacije i/ili restrukturiranja za javne zdravstvene ustanove " + CONSOLIDATION,
        "issues": "52/22", "date": "2022-07-01", "count": 16, "url": M + "Pravilnik%20o%20metodologiji_konsolidacija.pdf", "numbered": True,
        "cut": ("I. OPĆE ODREDBE", "Broj 06-02-3927/22"), "running": ("Petak, 1. 7. 2022. SLUŽBENE NOVINE FEDERACIJE BiH Broj 52 - Strana 27",),
        "fixes": [("restruktu-riranja", "restrukturiranja")],
    },
    "commission": {
        "slug": "pravilnik-o-kriterijima-za-izbor-clanova-komisije-za-nadzor-nad-finansijskom-konsolidacijom", "rank": "bylaw",
        "title": "Pravilnik o kriterijima za izbor članova Komisije za praćenje i nadzor nad implementacijom programa finansijske konsolidacije i/ili restruktuiranja, "
                 "kao i namjenskog utroška sredstava, bliže nadležnosti, te način izbora i imenovanja", "issues": "101/22", "date": "2022-12-21", "count": 10,
        "url": M + "Pravilnik%20o%20clanovima%20Povjerenstva%20-%20101_22.pdf", "numbered": True,
        "after": "O KRITERIJIMA ZA IZBOR ČLANOVA KOMISIJE ZA\n", "cut": ("I. OPĆE ODREDBE", "Broj 06-02-6617-3/22"),
        "fixes": [("ispred\nFMZ.", "ispred FMZ."), ("saglasnosti\nFMZ.", "saglasnosti FMZ.")],
        "versions": {"hr": ("I. OPĆE ODREDBE", "Broj 06-02-6617-3/22"), "sr": ("I. ОПШТЕ ОДРЕДБЕ", "Број 06-02-6617-3/22")},
        "known": BREAKS["commission"],
    },
    "reports": {
        "slug": "pravilnik-o-sadrzaju-i-formi-kvartalnih-izvjestaja-o-finansijskoj-konsolidaciji-zdravstvenih-ustanova", "rank": "bylaw",
        "title": "Pravilnik o sadržaju i formi kvartalnih izvješća o realizaciji programa financijske konsolidacije i/ili restrukturiranja",
        "issues": "101/22", "date": "2022-12-21", "count": 16, "numbered": True, "transcription": SCAN, "cut": ("I. OPĆA ODREDBA", "=== kraj"),
        "url": M + "Pravilnik%20o%20sadrzaju%20i%20formi%20kvartalnih%20izvjesca%20o%20realizaciji%20programa%20financijske%20konsolidacije%20i-ili%20restrukturiranja.pdf",
    },
}


def annexes(text: str) -> list[dict]:
    """Prilog 1 and 2 of the rulebook on smoking rooms: how the signs look."""
    out = []
    for number, end in (("1", "PRILOG 2."), ("2", "Na temelju članka 7.")):
        lines = cut(text, f"PRILOG {number}.\nGrafi", end).split("\n")[1:]
        if number == "2":
            title, rest = lines[0].split(" Vlasnik", 1)
            lines = [title, "Vlasnik" + rest, *lines[1:]]
        out.append({"article": f"Prilog {number}", "heading": lines[0], "paragraphs": ["\n".join(lines[1:])]})
    return out


def file(path: Path, url: str, offline: bool) -> bytes:
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(fetch(url)[0])
    return path.read_bytes()


def pages(raw: bytes) -> str:
    return "\n".join(pdf_text.pdf_lines(raw, ARTICLE))


def build(act: dict, offline: bool, show: bool) -> None:
    folder = ROOT / "corpus" / "fbih" / act["slug"]
    raw = file(folder / "raw" / "act.pdf", act["url"], offline)
    if act.get("transcription"):
        text = re.sub(r"=== str\. \d+\n", "", (HERE / "transcribed" / act["transcription"]).read_text(encoding="utf8")) + "=== kraj\n"
    else:
        text = pages(raw).translate(FONT)
    act = {**act, "pages": text}
    if act.get("after"):
        text = text[(text.rindex if act.get("last_copy") else text.index)(act["after"]):]
    body = fix_once(cut(text, *act["cut"]), act.get("fixes", []))
    lines = [x for x in body.split("\n") if x and x not in act.get("running", ())]
    articles = split(logical(lines, act), act)
    page = ""
    if act.get("second"):
        page = "\n".join(fbih_register.text_lines(file(folder / "raw" / "second.html", act["second"], offline)))
    compare(act, articles, body + "\n" + act["cut"][1], page)
    if act.get("amendments"):
        texts = {n: squeeze(decode(pages(file(folder / "raw" / f"{n.replace('/', '-')}.pdf", url, offline)))) for n, url, decode in act["amendments"]}
        articles = apply_edits(act, articles, texts)
    if act.get("annexes"):
        articles += annexes(text)
    if check_sequence(articles) or count_articles(articles) != act["count"]:
        raise SystemExit(f"{act['slug']}: irregular article sequence {check_sequence(articles)} {count_articles(articles)}")
    if show:
        dump([{"part": "", **a, "section": f"{a.get('section', '')} | {a.get('heading', '')}"} for a in articles])
    path = folder / "meta.json"
    old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    issue = act["issues"].split(",")[0]
    meta = {
        "title": act["title"], "jurisdiction": "fbih", "rank": act["rank"], "gazette": f"Službene novine Federacije BiH {act['issues']}",
        "source_urls": [act["url"], *([act["second"]] if act.get("second") else []), *(u for _, u, _ in act.get("amendments", [])), *act.get("also", [])],
        "fetched_at": old["fetched_at"] if offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), **({} if act["numbered"] else {"paragraphs_by_position": True}),
        "notes": NOTES[act["key"]],
        "published": {"issue": issue, "date": act["date"], "source": f"act list of Službene novine FBiH {issue} on sluzbenilist.ba (gazette_toc.py, MH-3093)"},
    }
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles", file=sys.stderr)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read raw/ instead of downloading")
    parser.add_argument("--dump", action="store_true", help="also print the articles")
    parser.add_argument("--only", choices=list(ACTS))
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            build({**act, "key": key}, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
