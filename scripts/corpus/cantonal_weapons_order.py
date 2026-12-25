#!/usr/bin/env python3
"""Ingests the cantonal laws on weapons and on public order of five cantons (MH-1625, MH-1647).

  python3 scripts/corpus/cantonal_weapons_order.py [--offline] [--only KEY] [--dump]

  * uw  Unsko-sanski: Zakon o oružju i municiji, 15/21, with 16/22
  * uo  Unsko-sanski: Zakon o javnom redu i miru, 15/10 (no amendment)
  * zw  Zeničko-dobojski: Zakon o nabavljanju, držanju i nošenju oružja i municije – prečišćeni tekst, 9/13, with
        1/14 and 13/18
  * zo  Zeničko-dobojski: Zakon o javnom redu i miru – prečišćeni tekst, 12/16, with 6/17 and 10/21
  * tw  Tuzlanski: Zakon o oružju i municiji, 3/25, with 10/26
  * to  Tuzlanski: Zakon o javnom redu i miru, 9/01, with the correction 11/01 and 11/07, 14/11, 5/21
  * sw, so, gw, go  Kanton Sarajevo and Bosansko-podrinjski: cantonal_weapons_order_ks_bpk.py

Each canton's issues are read with the functions of its earlier recipe (usk_education, zdk_internal_affairs,
tk_internal_affairs); the amending laws are applied by amend.py from amendments/<jurisdiction>-<slug>.json and every
inserted text is checked to be in the amending act's text. --offline uses the files in each act's raw/ folder;
--dump prints the amending texts as read. The notes of the acts: cantonal_weapons_order_notes.py; sources:
corpus/sources/<canton>.md, "weapons and public order laws (MH-1625)".
"""
import argparse
import datetime as dt
import json
import re
import sys
import urllib.parse
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import cantonal_weapons_order_notes as notes  # noqa: E402
import fetch_act  # noqa: E402
import usk_education as usk  # noqa: E402

# usk_education.broken decides which line continues the one before; the Tuzla and Zenica recipes replace it with their
# own rules when imported, so each canton's is kept here and set before its acts are read
BROKEN = {"canton-unsko-sanski": usk.broken}
import tk_education  # noqa: E402

BROKEN["canton-tuzlanski"] = tk_education.broken
usk.broken = BROKEN["canton-unsko-sanski"]
import zdk_education  # noqa: E402

BROKEN["canton-zenicko-dobojski"] = BROKEN["canton-sarajevo"] = zdk_education.broken
BROKEN["canton-bosansko-podrinjski"] = tk_education.broken   # reads Cyrillic lines, as bpk_education.py does
import cantonal_weapons_order_ks_bpk as east  # noqa: E402
import tk_internal_affairs as tki  # noqa: E402
import zdk_internal_affairs as zdi  # noqa: E402

tk, zed = tki.tk, zdi.zed
split_articles, count_articles = fetch_act.split_articles, fetch_act.count_articles

USK, ZDK, TK = "canton-unsko-sanski", "canton-zenicko-dobojski", "canton-tuzlanski"
GAZETTES = {USK: "Službeni glasnik Unsko-sanskog kantona", ZDK: zed.GAZETTE_NAME, TK: tk.GAZETTE_NAME,
            east.KS: east.ks.GAZETTE_NAME, east.BPK: east.edu.GAZETTE_NAME}
MUP = tki.MUP + "Zakoni-i-propisi-Uprava-policije/"
ORDER = MUP + "Zakon-javni-red-mir-TK/Zakon o javnom redu i miru "

# (canton, issue): the PDF of the issue (an address, or the fileId of the ZDK gazette's listing)
ISSUES = {
    (USK, "15/10"): usk.GAZETTE + "do.php?form=download&id=153",
    (USK, "15/21"): usk.GAZETTE + "do.php?form=download&id=542",
    (USK, "16/22"): usk.GAZETTE + "do.php?form=download&id=580",
    (ZDK, "9/13"): 7325, (ZDK, "1/14"): 7341, (ZDK, "12/16"): 7405, (ZDK, "6/17"): 7429, (ZDK, "13/18"): 7475,
    (ZDK, "10/21"): 7607,
    (TK, "9/01"): ORDER + "TK 9 01.pdf",
    (TK, "11/01"): "https://web.archive.org/web/20240808021555id_/https://skupstinatk.gov.ba/Dokumenti/sl_novine/2001/"
                   "sl_novine_11-2001.pdf",
    (TK, "11/07"): ORDER + "TK 11 07.pdf",
    (TK, "14/11"): ORDER + "TKa 14 11.pdf",
    (TK, "5/21"): ORDER + "5 21.pdf",
    (TK, "3/25"): MUP + "Zakon o oruzju i municiji TK.pdf",
    (TK, "10/26"): MUP + "Zakon-oruzje-mun/Zakon o izmjenama i dopunama Zakona o oruzju i municiji TK Sluzbene novine "
                   "10 26.pdf",
}
# date of the issue and the words of its masthead that give it
PUBLISHED = {
    "uw": ("2021-06-07", "Ponedjeljak, 7. juni 2021. Godina XXV - Broj 15"),
    "uo": ("2010-09-30", "Godina XIV - Broj 15 30. septembra 2010."),
    "zw": ("2013-08-15", "Godina XVIII - Broj 9 ZENICA, četvrtak, 15.08.2013."),
    "zo": ("2016-12-05", "Godina XXI - Broj 12 ZENICA, ponedjeljak, 05.12.2016.god."),
    "tw": ("2025-02-17", "GODINA 32 • TUZLA, PONEDJELJAK, 17. VELJAČE 2025. GODINE • IZDANJE NA HRVATSKOM JEZIKU • "
                         "BROJ 3"),
    "to": ("2001-08-06", "GODINA 8 • TUZLA, PONEDJELJAK 6. AVGUST/KOLOVOZ 2001. GODINE • IZDANJE NA BOSANSKOM I "
                         "HRVATSKOM JEZIKU • BROJ 9"),
}
YU = {"9/01", "11/01", "11/07"}   # the Latin YU faces of these TK issues (yu_fonts.py)
GLYPHS = {"5/21"}   # the PDF names no characters: read by glyph id (tk_education.glyph_pages)
TK_YU_FONTS = ("SSTimesNewRomanPS", "SSTimes-Roman")

ACTS = {
    "uw": {"expected": 93, "canton": USK, "slug": "zakon-o-oruzju-i-municiji-unsko-sanskog-kantona",
           "title": "Zakon o oružju i municiji Unsko-sanskog kantona", "issue": "15/21", "item": "463.",
           "start": "ZAKON O ORUŽJU I MUNICIJI",
           "amendments": [("16/22", "742.")]},
    "uo": {"expected": 20, "canton": USK, "slug": "zakon-o-javnom-redu-i-miru", "title": "Zakon o javnom redu i miru",
           "issue": "15/10", "item": "399.", "start": "ZAKON", "amendments": []},
    "zw": {"expected": 76, "consolidated_base": True, "canton": ZDK, "slug": "zakon-o-nabavljanju-drzanju-i-nosenju-oruzja-i-municije",
           "title": "Zakon o nabavljanju, držanju i nošenju oružja i municije", "issue": "9/13", "item": "266.",
           "start": "Z A K O N", "amendments": [("1/14", "4."), ("13/18", "345.")],
           "compounds": ("Zeničko-dobojskog", "sportsko-rekreativnom"),
           "divided": ("discipli-nskim", "posjedo-vanje", "snaj-perima", "prekomje-rno", "sadrža-nih", "zapo-slenike",
                       "pore-mećaji")},
    "zo": {"expected": 17, "consolidated_base": True, "canton": ZDK, "slug": "zakon-o-javnom-redu-i-miru", "title": "Zakon o javnom redu i miru",
           "issue": "12/16", "item": "534.", "start": "Z A K O N", "by_position": True,
           "amendments": [("6/17", "156."), ("10/21", "252.")],
           "compounds": ("Zeničko-dobojskog",), "divided": ("biosko-pske", "djela-tnost")},
    "tw": {"expected": 91, "repealed": {"čl. 27": {"by": "10/26 čl. 8", "footnote": "Члан 27. брише се."}}, "canton": TK, "slug": "zakon-o-oruzju-i-municiji", "title": "Zakon o oružju i municiji",
           "issue": "3/25", "item": "169", "start": "Z A K O N", "amendments": [("10/26", "693")],
           "compounds": ("sportsko-rekreativnom", "obavještajno-sigurnosne", "kriminalističko-obavještajni")},
    "to": {"expected": 18, "canton": TK, "slug": "zakon-o-javnom-redu-i-miru", "title": "Zakon o javnom redu i miru",
           "issue": "9/01", "item": "282", "start": "ZAKON", "by_position": True,
           "amendments": [("11/01", "ISPRAVKA"), ("11/07", "352"), ("14/11", "491"), ("5/21", "298")],
           "divided": ("istak-nute", "učestv-ovanjem", "podra-zumijevaju")},
}

ISSUES |= {key: source[0] for key, source in east.ISSUES.items()}
ACTS |= east.ACTS


def url(canton: str, number: str) -> str:
    if (canton, number) in east.ISSUES:
        return ISSUES[canton, number]   # already an encoded address
    source = ISSUES[canton, number]
    return zed.LISTING.split("/preuzimanja")[0] + f"/component/advlisting/?view=download&format=raw&fileId={source}" \
        if isinstance(source, int) else urllib.parse.quote(source, safe=":/?=&%")


def raw_file(act: dict, number: str, offline: bool) -> bytes:
    n, y = number.split("/")
    folder = ROOT / "corpus" / act["canton"] / act["slug"] / "raw"
    return usk.fetch(url(act["canton"], number), folder / f"{act['canton'][7:]}_{n}-20{y}.pdf", offline)


def yu_pages(raw: bytes) -> list:
    """tk_education.yu_pages for the faces of 9/01, 11/01 and 11/07, which draw ž as '‘' or '`'."""
    saved = tk.LATIN_YU_FONTS
    tk.LATIN_YU_FONTS = TK_YU_FONTS
    try:
        return tk.yu_pages(raw, "latin")
    finally:
        tk.LATIN_YU_FONTS = saved


USK_WRONG = ("ĉĈţŢĎĊ", "čČžŽđđ")   # 15/21 and 16/22 draw č, Č, ž, Ž, đ in some fonts so
HEADER = re.compile(r"^(SLUŽBENE NOVINE TUZLANSKOG KANTONA|СЛУЖБЕНЕ НОВИНЕ ТУЗЛАНСКОГ КАНТОНА|"
                    r"(Broj|Број) \d+ - (Strana|Страна) \d+|(Ponedjeljak|Utorak|Srijeda|Četvrtak|Petak), \d+\. .*g\.$)")


USK_HEADER = re.compile(r"^(30\. septembra 2010\.|BIHAĆ|Izdanje na bosanskom jeziku)$")


def lines_of(act: dict, number: str, raw: bytes):
    if act["canton"] == USK:
        lines, hyphens = usk.joined_lines(raw, USK_WRONG if number != "15/10" else None)
        return [line for line in lines if not (usk.MASTHEAD.match(line) or USK_HEADER.match(line))], hyphens
    if act["canton"] == ZDK:
        return usk.joined_lines(zed.page_lines(raw, None, zdi.WRONG))
    pages = yu_pages(raw) if number in YU else tk.glyph_pages(raw) if number in GLYPHS else raw
    lines, hyphens = usk.joined_lines(pages)
    return [line for line in lines if not HEADER.match(line)], hyphens


SIGNATURE = re.compile(r"(?i)^(Broj|Број)\s?:|^Broj \d\d-|^B ?o ?s ?n ?a i H ?e ?r ?c ?e ?g ?o ?v ?i ?n ?a\b|^Босна и Херцеговина")


# A line that ends in the middle of a citation or a date, before a line that begins like an item or a paragraph:
# "iz članka / 10. stavak (2)", "stav (2) tačka a), b) i / f)", "od 21. maja / 2008. godine"
DANGLING = re.compile(r"\b([Čč]lan(a|u|ak|ka|ku|aka)?|sta(v|va|vu|vak|vka|vku|vci|vaka)|tač(ka|ke|ki)|toč(ka|ke|ki)|"
                      r"podtač(ka|ke)|podtoč(ka|ke)|od|do|maja|kriminalističko|malon)$")
OPEN_LIST = re.compile(r"\s[a-zčćžšđ]\),?( i)?$")


def rejoin_citations(lines: list[str]) -> list[str]:
    """Joins the lines that DANGLING leaves open to the next."""
    out: list[str] = []
    for line in lines:
        if out and (DANGLING.search(out[-1]) and re.match(r"\(?[\da-zčćžšđ]{1,4}[.)]|- ?[a-zčćžšđ]", line)
                    or re.search(r"\(\d\) i$", out[-1]) and re.match(r"\(\d\)", line)
                    or OPEN_LIST.search(out[-1]) and re.match(r"[a-zčćžšđ]\) ", line)):
            out[-1] += " " + line
        else:
            out.append(line)
    return out


def base_articles(act: dict, raw: bytes) -> tuple[list[dict], dict]:
    usk.broken = BROKEN[act["canton"]]
    if act["canton"] in (east.KS, east.BPK):
        return east.base_articles(act, raw)
    lines, hyphens = lines_of(act, act["issue"], raw)
    first = lines.index(act["item"])
    start = next(i for i in range(first, len(lines)) if lines[i].strip() == act["start"])
    end = next(i for i in range(start + 1, len(lines)) if SIGNATURE.match(lines[i]))
    lines, _, joined = usk.rejoin(lines[start:end], hyphens, tuple(act.get("continues", ())),
                                  tuple(act.get("breaks", ())))
    lines = rejoin_citations(lines)
    decided = {}
    if act["canton"] != USK or act.get("divided"):
        lines, decided = zed.resolve_hyphens(lines, hyphens, act)
    articles = usk.unmask(split_articles(usk.mask(lines), allow_irregular=True,
                                         line_paragraphs=act.get("by_position", False)))
    return articles, {"joined": joined, "hyphens": decided}


# running headers of the gazette read inside an amending text
RUNNING = (("14/11", " Petak, 11. novembar 2011. god. SLU@BENE NOVINE TUZLANSKOG KANTONA Broj 14 - Strana 1425 "),)
KEYS = {"w": "ORUŽJ", "o": "JAVNOM"}   # the title's word that tells the amending law from the issue's other acts


def amending_text(act: dict, key: str, number: str, item: str, raw: bytes) -> str:
    """The amending act from its item number to its signature, whitespace collapsed; line-end hyphens resolved like the
    act's own (compounds kept)."""
    usk.broken = BROKEN[act["canton"]]
    if act["canton"] in (east.KS, east.BPK):
        return east.amending_text(act, number, item, raw)
    lines, hyphens = lines_of(act, number, raw)
    upper = [tk.latin(line).upper() for line in lines]
    first = next(i for i, line in enumerate(lines) if line == item and
                 any(KEYS[key[1]] in u and not u.startswith("Č") for u in upper[i + 1:i + 9]))
    end = next(i for i in range(first + 1, len(lines)) if SIGNATURE.match(lines[i]))
    text = " ".join(" ".join(lines[first:end]).split())
    for issue, header in RUNNING:
        if issue == number:
            if text.count(header) != 1:
                raise SystemExit(f"{number}: running header {header!r} not found once")
            text = text.replace(header, " ")
    return text


def build(key: str, offline: bool, dump: bool) -> None:
    act = ACTS[key]
    canton, slug, base = act["canton"], act["slug"], act["issue"]
    articles, report = base_articles(act, raw_file(act, base, offline))
    texts = {number: amending_text(act, key, number, item, raw_file(act, number, offline))
             for number, item in act["amendments"]}
    if dump:
        print("\n\n".join(f"=== {number}\n{text}" for number, text in texts.items()))
        return
    log = []
    if act["amendments"]:
        edits = json.loads((HERE / "amendments" / f"{canton}-{slug}.json").read_text(encoding="utf8"))
        (east.edu if canton in (east.KS, east.BPK) else usk).check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{key}: {count_articles(articles)} articles, expected {act['expected']}")
    if key in east.PUBLISHED:
        date, source = east.PUBLISHED[key]
    else:
        date, masthead = PUBLISHED[key]
        source = f"the issue's masthead ('{masthead}')"
    consolidated = " – prečišćeni tekst" if act.get("consolidated_base") else ""
    hyphens = "; ".join(f"{name}: {', '.join(words)}" for name, words in report["hyphens"].items() if words)
    meta = {
        "title": act["title"], "jurisdiction": canton, "rank": "law",
        "gazette": f"{GAZETTES[canton]} " + ", ".join([base + consolidated] + [n for n, _ in act["amendments"]]),
        "source_urls": [url(canton, n) for n in [base] + [n for n, _ in act["amendments"]]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "published": {"issue": base, "date": date, "source": source},
    }
    if act.get("by_position"):
        meta["paragraphs_by_position"] = True
    if act.get("repealed"):
        meta["repealed"] = act["repealed"]
    meta["notes"] = notes.NOTES[key] + [
        "Text as extracted (scripts/corpus/cantonal_weapons_order.py, with the readers of the canton's earlier "
        "recipes): the issue's text layer, running headers and page numbers dropped; the enacting clause above the "
        "title and the signature after the last article are left out. Lines rejoined where the layout broke a "
        f"paragraph at a column or page end ({len(report['joined'])}): " + "; ".join(report["joined"]) + "."
        + (f" Line-end hyphens, {hyphens}." if hyphens else ""),
    ] + (["Edits applied: " + "; ".join(log) + "."] if log else [])
    folder = ROOT / "corpus" / canton / slug
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    (folder / "articles.jsonl").write_text(
        "".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{canton}/{slug}: {count_articles(articles)} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=ACTS)
    parser.add_argument("--dump", action="store_true")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        build(key, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
