#!/usr/bin/env python3
"""Ingests the laws on public gatherings and public events of the other seven FBiH cantons (MH-2000); the first three
are in cantonal_gatherings.py (MH-1977).

  python3 scripts/corpus/cantonal_gatherings_2.py [--offline] [--only KEY] [--dump]

  * ko, kp  Kanton 10: Zakon o mirnom okupljanju, Zakon o javnim priredbama, 5/24
  * so      Sarajevo: Zakon o javnom okupljanju, 32/09, with 11/11
  * go      Bosansko-podrinjski: Zakon o javnom okupljanju, 11/15 (Serbian, Cyrillic)
  * no      Hercegovačko-neretvanski: Zakon o javnom okupljanju, 4/00, with 13/08 (both transcribed from scans)
  * bo, bp  Srednjobosanski: Zakon o mirnom okupljanju, Zakon o javnim priredbama, 10/24 (Bosnian edition)
  * zo, zp  Zapadnohercegovački: Zakon o mirnom okupljanju, Zakon o javnim priredbama, 17/24
  * po, pp  Posavski: Zakon o mirnom okupljanju, Zakon o javnim priredbama, 13/24

The PDFs with a text layer are read by pdf_text.py (Zapadnohercegovački by zzh_gazette.py, whose labels hang in the margin);
what the layout breaks is put right by the act's "fixes": each is a piece of the text as read and as it must stand, found
exactly once; "joins" are the starts of lines that continue the line above. Amending acts are applied by amend.py from amendments/<jurisdiction>-<slug>.json and
every inserted text is checked to be in the amending act's text. The annexed forms are transcribed (FORMS).
--offline uses the files in each act's raw/ folder; --dump prints the articles instead of writing them.
Notes: cantonal_gatherings_2_notes.py; sources: corpus/sources/<canton>.md and several.md, "laws on public gatherings".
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
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import cantonal_gatherings_2_notes as notes  # noqa: E402
import fetch_act  # noqa: E402
import usk_education as usk  # noqa: E402

pdf_text = usk.pdf_text
TRANSCRIBED = HERE / "transcribed"
FORMS = TRANSCRIBED / "zakoni-o-okupljanju-i-priredbama-prilozi.txt"
HBZ, KS, BPK, HNK = "canton-10", "canton-sarajevo", "canton-bosansko-podrinjski", "canton-hercegovacko-neretvanski"
SBK, ZZH, ZP = "canton-srednjobosanski", "canton-zapadnohercegovacki", "canton-posavski"
GAZETTES = {HBZ: "Narodne novine Hercegbosanske županije", KS: "Službene novine Kantona Sarajevo",
            BPK: "Službene novine Bosansko-podrinjskog kantona Goražde", HNK: "Službene novine Hercegovačko-neretvanskog kantona",
            SBK: "Službene novine Srednjobosanskog kantona", ZZH: "Narodne novine Županije Zapadnohercegovačke",
            ZP: "Narodne novine Županije Posavske"}
COURT = "https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/"
MUP_KS = "https://mup.ks.gov.ba/sites/default/files/2023-05/"
MUP_HNK = ("https://minio-t0cs4woco0wwgocowo0s8ggo.hnzk.ba/public-dev.storage.gov.cms/organizations/"
           "org_cmnfsvlee00ec012soqo06q84/assets/")
ZZH_ARCHIVE = "https://www.skupstina-zzh.ba/NarodneNovineApp/nn.aspx"
ZP_NAME = "Narodne novine ŽP br. 13.pdf"

# file in raw/: address, SHA-256, and of a large issue the PDF pages read (0-based)
FILES = {
    "nn-hbz-5-24-mirno-okupljanje.pdf": (COURT + "133139", "b127e10859f55e2a732bfb2a79870d0889031fff8ce03a8db5c81a4eb406c36e", None),
    "nn-hbz-5-24-javne-priredbe.pdf": (COURT + "133137", "749e1fcef5d23bd635a26e482bff310767751c4ae1ea27598308b7ddd8d9eeff", None),
    "sn-ks-32-09.pdf": (MUP_KS + "Zakon%2520o%2520javnom%2520okupljanju%2520ks%252032.09.pdf",
                        "844746c438ff0a7797ea89277769e1307407badeae8439c79c80e5b9957994fc", None),
    "sn-ks-11-11.pdf": (MUP_KS + "Zakon%2520o%2520izmj.%2520zakona%2520o%2520jav.%2520okup.%2520ks%252011.11.pdf",
                        "f7e5cbae38a8a5b229fe27b0eca7c495d5822173e50637f8dc5541254115db9a", None),
    "sn-bpk-11-15.pdf": ("https://www.bpkg.gov.ba/media/images/2011/05/novine-11-151.pdf",
                         "bfb2d50d5c7bc512eb2d901e28127e85fc428d9b76a588f46c32963ae5c5797e", range(0, 13)),
    "sn-hnk-4-00.pdf": (MUP_HNK + "20260409_11_51-asset-639113322951573341.pdf",
                        "d22a4e6cb486bf221fd6cedcd9359ef8008d5f94606cee42dff30ec2c8d2a878", None),
    "sn-hnk-13-08.pdf": (MUP_HNK + "20260409_11_51-asset-639113322951570128.pdf",
                         "8929cf065f608a9ac3f5eb4ed0d4e3d76919dc5cf9b029927451efc94ced7cdb", None),
    "sn-sbk-10-24.pdf": ("https://www.sbk-ksb.gov.ba/media/documents/novine%2010.pdf",
                         "dee64928eab0eec5b456f7d1a99297aa53219f6739ff680821800efd70254d18", range(104, 114)),
    "zzh-2024-17.pdf": (ZZH_ARCHIVE, "f52c68017894482d692191342f755834ed7e02db2ab624565b80b3d3bf8b78c3", None),
    "nn-zp-2024-13.pdf": ("https://drive.proton.me/", "dc6c5b8ac992136fe82b1dd54d217285ebaedc0a0b0a53696d887272781f66d1", range(0, 11)),
}
HBZ_DATE = ("2024-07-09", "the running header of the gazette pages ('9. srpnja 2024. … Broj 5')")
SBK_DATE = ("2024-09-05", "the issue's masthead ('5. septembra 2024.')")
ZZH_DATE = ("2024-07-31", "the issue's masthead ('GODIŠTE XXIX. BROJ 17. ŠIROKI BRIJEG 31. SRPNJA 2024.')")
ZP_DATE = ("2024-10-16", "the issue's masthead ('Godina 29 Broj 13 / Orašje, 16. listopada 2024. godine')")
MIRNO, PRIREDBE, JAVNO = "Zakon o mirnom okupljanju", "Zakon o javnim priredbama", "Zakon o javnom okupljanju"

ACTS = {
    "ko": {"canton": HBZ, "title": MIRNO, "issue": "5/24", "file": "nn-hbz-5-24-mirno-okupljanje.pdf", "expected": 34,
           "start": "O MIRNOM OKUPLJANJU", "end": "Bosna i Hercegovina Federacija", "published": HBZ_DATE, "joins": ("sudionika u određenom prostoru", "sportskih, zabavnih i drugih", "mirnog okupljanja u skladu s člankom 11. stavkom", "1. ovog Zakona;", "15. stavka 1. ovog Zakona);", "2. ovog Zakona.",),
           "fixes": (("kada je: a) rješenjem", "kada je:\na) rješenjem"), ("Članak 19\n", "Članak 19.\n"),)},
    "kp": {"canton": HBZ, "title": PRIREDBE, "issue": "5/24", "file": "nn-hbz-5-24-javne-priredbe.pdf", "expected": 22,
           "start": "O JAVNIM PRIREDBAMA", "end": "Bosna i Hercegovina Federacija", "published": HBZ_DATE, "joins": ("s obzirom na očekivani broj", "svezi sa održavanjem", "6. stavak 3. ovog Zakona);", "7. stavak 2. ovog Zakona);", "2. ovog Zakona;", "12. stavak 4.ovog Zakona).",)},
    "so": {"canton": KS, "title": JAVNO, "issue": "32/09", "file": "sn-ks-32-09.pdf", "expected": 41,
           "start": "O JAVNOM OKUPLJANJU", "end": "Broj 01-02-28071/09",
           "published": ("2009-11-23", "the act list of Službene novine Kantona Sarajevo on sluzbenilist.ba ('32/09 [23.11.2009.]')"), "joins": ("33. stav (1)),",), "fixes": (("Član l.", "Član 1."),),
           "amendments": {"11/11": ("canton-sarajevo-zakon-o-javnom-okupljanju-11-11.txt", "sn-ks-11-11.pdf")}},
    "go": {"canton": BPK, "title": "Закон о јавном окупљању", "slug": "zakon-o-javnom-okupljanju", "issue": "11/15",
           "file": "sn-bpk-11-15.pdf", "expected": 36, "start": "О ЈАВНОМ ОКУПЉАЊУ", "nth": 1, "end": "Број",
           "published": ("2015-12-10", "the issue's masthead ('Година XVIII– Брoj 11 10.децембар/просинац 2015.')"),
           "joins": ("ње под условима", "и одвијати као кретање", "упљање из члана 8.", "пријаву за одржавање мирног окупљања или", "мирном окупљању уз обавезно", "ра довољан број", "и лице које се налази на мјесту", "дузимање посебних мјера осигурања.", "(11), члана 12.", "лица када су организатори", "предмете погодне за наношење тјелесних повреда и алкохолна пића (члан",),
           "fixes": (("\nГодина XVIII– Брoj 11\n10.децембар/просинац 2015.\nГ О Р А Ж Д Е\nАконтација за IV квартал 2015. год укључујући и преплату за „Службене новине БПК-а Горажде. – 40 КМ\n", "\n"), ("подручју Босанскоподрињског", "подручју Босанско-подрињског"),
                     ("(2) (2) Изузетно", "(2) Изузетно"), ("(5) (5) Посебне", "(5) Посебне"), ("\n1) Новчаном", "\n(1) Новчаном"), ("(Забрана одржавања мирног окупљања\n", "(Забрана одржавања мирног окупљања)\n"),)},
    "no": {"canton": HNK, "title": JAVNO, "issue": "4/00", "expected": 22, "after": 21,
           "transcription": "canton-hercegovacko-neretvanski-zakon-o-javnom-okupljanju-4-00.txt", "file": "sn-hnk-4-00.pdf",
           "start": "O JAVNOM OKUPLJANJU", "end": None, "by_position": True,
           "published": ("2000-07-24", "the running header of the gazette pages ('Ponedjeljak, 24. juli 2000. … Broj 4')"),
           "amendments": {"13/08": ("canton-hercegovacko-neretvanski-zakon-o-javnom-okupljanju-13-08.txt", "sn-hnk-13-08.pdf")}},
    "bo": {"canton": SBK, "title": MIRNO, "issue": "10/24", "file": "sn-sbk-10-24.pdf", "expected": 34,
           "start": "O MIRNOM OKUPLJANJU", "nth": 1, "end": "Broj: 01-02-829/24", "published": SBK_DATE, "joins": ("Kanton) pod uslovima", "mirnog okupljanja osigurala", "službenicima o svim pitanjima", "(3) člana 20. ovog Zakona.",)},
    "bp": {"canton": SBK, "title": PRIREDBE, "issue": "10/24", "file": "sn-sbk-10-24.pdf", "expected": 25,
           "start": "O JAVNIM PRIREDBAMA", "nth": 1, "end": "Broj: 01-02-831/24", "published": SBK_DATE, "joins": ("i Hercegovine.", "tome i, po mogućnosti", "(2) člana 8. ovog Zakona];",)},
    "zo": {"canton": ZZH, "title": MIRNO, "issue": "17/24", "file": "zzh-2024-17.pdf", "expected": 35,
           "start": "O MIRNOM OKUPLJANJU", "published": ZZH_DATE},
    "zp": {"canton": ZZH, "title": PRIREDBE, "issue": "17/24", "file": "zzh-2024-17.pdf", "expected": 22,
           "start": "O JAVNIM PRIREDBAMA", "published": ZZH_DATE},
    "po": {"canton": ZP, "title": MIRNO, "issue": "13/24", "file": "nn-zp-2024-13.pdf", "expected": 36,
           "start": "O MIRNOM OKUPLJANJU", "end": "Bosna i Hercegovina Federacija", "published": ZP_DATE,
           "alone": {"čl. 15": ("Ako organizator mirnog okupljanja ne dopuni",)},
           "joins": ("mjestima između mjesta", "se za svaki konkretan", "(1) ovog članka.", "Županije Posavske, posredstvom", "(3).", "osiguravanje mirnog okupljanja vrše", "(1) ovog Zakona);",)},
    "pp": {"canton": ZP, "title": PRIREDBE, "issue": "13/24", "file": "nn-zp-2024-13.pdf", "expected": 24,
           "start": "O JAVNIM PRIREDBAMA", "end": "Bosna i Hercegovina Federacija", "published": ZP_DATE, "joins": ("„REDAR“.", "(1) točka b) i d)", "12. stavak (3) ovog Zakona).",), "fixes": (("o p a s n e", "opasne"),)},
}
SLUGS = {MIRNO: "zakon-o-mirnom-okupljanju", PRIREDBE: "zakon-o-javnim-priredbama", JAVNO: "zakon-o-javnom-okupljanju"}
HEADING = re.compile(r"^(Član|Članak|Члан) ?\d+ ?\.?$")
TITLED = re.compile(r"^(\([^()]*[^\W\d]\s?\)) (?=\S)")   # "(Predmet) Ovim Zakonom …": the title apart from the text


def fetch(name: str, act: dict, offline: bool) -> bytes:
    """The file, or of a large issue the pages that print the act."""
    url, sha, pages = FILES[name]
    path = ROOT / "corpus" / act["canton"] / slug_of(act) / "raw" / name
    if not path.exists() and not offline and act["canton"] in (ZZH, ZP):
        path.parent.mkdir(parents=True, exist_ok=True)
        if act["canton"] == ZZH:
            import zzh_pay_base
            path.write_bytes(zzh_pay_base.archive("2024", "17"))
        else:
            import proton_drive
            import zp_education
            share = proton_drive.Share(zp_education.SHARE)
            path.write_bytes(share.download(share.find(["2024", ZP_NAME])))
    raw = usk.fetch(url, path, offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != sha:
        raise SystemExit(f"{name}: SHA-256 {digest}, expected {sha}")
    if pages is None:
        return raw
    reader, writer, out = pdf_text.pypdf.PdfReader(io.BytesIO(raw)), pdf_text.pypdf.PdfWriter(), io.BytesIO()
    for i in pages:
        writer.add_page(reader.pages[i])
    writer.write(out)
    return out.getvalue()


def slug_of(act: dict) -> str:
    return act.get("slug") or SLUGS[act["title"]]


def transcription(name: str) -> list[str]:
    return [line for line in (TRANSCRIBED / name).read_text(encoding="utf8").splitlines()
            if line and not line.startswith(("#", "==="))]


def cut(lines: list[str], act: dict) -> list[str]:
    """The lines from the act's title to its signature."""
    starts = [i for i, line in enumerate(lines) if line.strip() == act["start"]]
    first = starts[act.get("nth", 0)]
    end = next(i for i in range(first, len(lines)) if lines[i].startswith(act["end"])) if act["end"] else len(lines)
    return lines[first:end]


def fixed(lines: list[str], fixes: tuple, joins: tuple) -> list[str]:
    text = "\n".join(lines)
    for old, new in fixes:
        if text.count(old) != 1:
            raise SystemExit(f"fix {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    for start in joins:
        old = "\n" + start
        if text.count(old) != 1:
            raise SystemExit(f"line {start!r} found {text.count(old)} times")
        before, after = text.split(old)
        text = (before[:-1] if before.endswith("-") else before + " ") + start + after
    return text.split("\n")


def layout(lines: list[str]) -> list[str]:
    """Article numbers with their full stop, "( 1 )" as "(1)", and the article's title apart from the text after it."""
    out: list[str] = []
    for line in lines:
        if HEADING.match(line):
            line = re.sub(r"^([^\W\d]+) ?(\d+) ?\.?$", r"\1 \2.", line)
        m = out and HEADING.match(out[-1]) and TITLED.match(line)
        for piece in ([m.group(1), line[m.end():]] if m else [line]):
            out.append(re.sub(r"^\( ?(\d+) ?\) ?(?=[^\W\d]|„)", r"(\1) ", piece))
    return out


def base_articles(act: dict, offline: bool) -> list[dict]:
    raw = fetch(act["file"], act, offline)
    if act["canton"] == ZZH:
        import zzh_gazette
        import zzh_zp_weapons_order
        rows = zzh_gazette.rows(raw)
        edges, rows = zzh_gazette.column_edges(rows), zzh_gazette.cut_act(rows, act["start"])
        zzh_zp_weapons_order.prepare(rows, edges)
        articles = zzh_gazette.build(rows, edges).articles
        for a in articles:
            a["paragraphs"] = [p.replace("kontakt\n- telefon", "kontakt - telefon")
                               .replace("telefon, email ako", "telefon, e-mail ako") for p in a["paragraphs"]]
        return articles
    lines = transcription(act["transcription"]) if "transcription" in act else pdf_text.pdf_lines(raw, fetch_act.ARTICLE)
    lines = layout(fixed(cut(lines, act), act.get("fixes", ()), act.get("joins", ())))
    articles = usk.unmask(fetch_act.split_articles(usk.mask(lines), allow_irregular=True,
                                               line_paragraphs=act.get("by_position", False),
                                               list_item=re.compile(r"^\d+\. ") if act.get("by_position") else None))
    for a in articles:   # an unnumbered paragraph that the reader takes for a further line of the one before
        for start in act.get("alone", {}).get(a["article"], ()):
            i = next(i for i, p in enumerate(a["paragraphs"]) if "\n" + start in p)
            before, after = a["paragraphs"][i].split("\n" + start)
            a["paragraphs"][i:i + 1] = [before, start + after]
    return articles


def forms(canton: str, slug: str) -> list[dict]:
    """The act's annexed form as entries after its articles."""
    found = []
    for block in FORMS.read_text(encoding="utf8").split("\n=== ")[1:]:
        head, text = block.split("\n", 1)
        where, ident, heading = head.split(" | ")
        if where == f"{canton}/{slug}":
            found.append({"article": ident, "heading": heading, "paragraphs": text.strip().split("\n---\n")})
    return found


def show(articles: list[dict]) -> None:
    for a in articles:
        print(f"== {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
        for i, p in enumerate(a["paragraphs"], 1):
            print(f"[{i}] {p}")


def build(key: str, offline: bool, dump: bool) -> None:
    act = ACTS[key]
    canton, slug, amendments = act["canton"], slug_of(act), act.get("amendments", {})
    articles, log = base_articles(act, offline), []
    n = fetch_act.count_articles(articles)
    if dump:
        show(articles)
        return
    if n != act["expected"]:
        raise SystemExit(f"{key}: {n} articles, expected {act['expected']}")
    if amendments:
        texts = {}
        for number, (name, file) in amendments.items():
            fetch(file, act, offline)
            texts[number] = " ".join(" ".join(transcription(name)).split())
        edits = json.loads((HERE / "amendments" / f"{canton}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    articles += forms(canton, slug)
    problems, n = fetch_act.check_sequence(articles), fetch_act.count_articles(articles)
    if problems or n != act.get("after", act["expected"]):
        raise SystemExit(f"{key}: {n} articles; {problems[:5]}")
    issues, files = [act["issue"], *amendments], [act["file"], *(f for _, f in amendments.values())]
    date, masthead = act["published"]
    meta = {
        "title": act["title"], "jurisdiction": canton, "rank": "law", "gazette": f"{GAZETTES[canton]} {', '.join(issues)}",
        "source_urls": [notes.ZP_SHARE if canton == ZP else FILES[f][0] for f in files],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": n, "published": {"issue": act["issue"], "date": date, "source": masthead},
        "source_files": {number: {"name": f, "sha256": FILES[f][1]} for number, f in zip(issues, files)},
    }
    if act.get("by_position"):
        meta["paragraphs_by_position"] = True
    text = notes.TRANSCRIBED if "transcription" in act else notes.EXTRACTED
    hand = len(act.get("joins", ())) + len(act.get("fixes", ()))
    if hand:
        text += f" Lines and labels that the text layer broke, put right by hand ({hand}): each is in the recipe's \"joins\" and \"fixes\"."
    meta["notes"] = notes.NOTES[key] + [text] + (["Edits applied: " + "; ".join(log) + "."] if log else [])
    folder = ROOT / "corpus" / canton / slug
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{canton}/{slug}: {n} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=ACTS)
    parser.add_argument("--dump", action="store_true", help="print the articles before the amendments")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        build(key, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
