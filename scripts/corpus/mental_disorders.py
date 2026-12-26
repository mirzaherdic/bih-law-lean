#!/usr/bin/env python3
"""Ingests the laws on the protection of persons with mental disorders of FBiH and Brčko District (MH-2456).

  python3 scripts/corpus/mental_disorders.py [--only KEY] [--offline]

  fbih    Zakon o zaštiti osoba sa duševnim smetnjama (37/01) with 40/02, 52/11 and 14/13 applied: the Federal Ministry of
          Health's copy of 37/01, compared word for word with the Government's register (whose page has no diacritics);
          the amending acts from the register, every inserted text also looked up in the ministry's gazette pages of 52/11 and 14/13.
  brcko   Zakon o zaštiti lica s mentalnim poremećajima (12/06): the Assembly's register, no amendment there.

The build is procurement.py's (build_act). Python 3 standard library only (and the vendored pypdf).
"""
import argparse
import difflib
import json
import re
import sys
import unicodedata
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import civil_procedure  # noqa: E402
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import pdf_text  # noqa: E402
import procurement  # noqa: E402
import yu_font  # noqa: E402
from mental_disorders_notes import NOTES  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

HEADING = re.compile(r"(?:Član|Clan) (\d+)\.$")
FONT = str.maketrans({"ţ": "ž", "Ţ": "Ž", "Ď": "đ"})   # letters the ministry's copy of 37/01 maps wrongly
PLAIN = str.maketrans({"č": "c", "ć": "c", "š": "s", "ž": "z", "đ": "dj"})


def words(lines: list[str]) -> dict[str, list[str]]:
    """The words of each article in ASCII letters, as the register writes them."""
    out: dict[str, list[str]] = {}
    for line in lines:
        found = HEADING.match(line)
        if found:
            out[found.group(1)] = []
        elif out:
            out[list(out)[-1]] += re.findall(r"\w+", line.lower().translate(PLAIN))
    return out


def differences(page: list[str], register: list[str]) -> list[str]:
    a, b = words(page), words(register)
    if list(a) != list(b):
        raise SystemExit("the ministry's copy and the register have different articles")
    return [f"čl. {n}: {' '.join(a[n][i1:i2]) or '–'} / {' '.join(b[n][j1:j2]) or '–'}" for n in a
            for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a[n], b[n], autojunk=False).get_opcodes()
            if tag != "equal" and "".join(a[n][i1:i2]) != "".join(b[n][j1:j2])]


def read_fbih(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = [line.translate(FONT) for line in pdf_text.pdf_lines(labour_bylaws.source(act, offline))]
    lines = lines[lines.index("I - OSNOVNE ODREDBE"):]
    lines = lines[:next(i for i, line in enumerate(lines) if line.startswith("Predsjedavajući Doma naroda"))]
    page = "\n".join(lines)
    for old, new in act["line_fixes"]:
        if page.count(old) != 1:
            raise SystemExit(f"{old!r} is {page.count(old)} times in the page")
        page = page.replace(old, new)
    lines = page.split("\n")
    raw = procurement.folder(act) / "raw" / "register.html"
    if not offline:
        raw.write_bytes(labour_bylaws.fetch(act["register"]))
    register = fbih_register.text_lines(raw.read_bytes())
    register = register[:next(i for i, line in enumerate(register) if line.startswith("Predsjedavajuci"))]
    found = differences(lines, register)
    if len(found) != act["differences"]:
        raise SystemExit("\n".join(found))
    out: list[str] = []
    act["titles"] = {}
    part = ""
    for line in lines:   # a chapter title may go on in the next line in capitals
        if re.match(r"[IVX]+ - [A-ZČĆŽŠĐ]", line):
            part = line
        elif part and line.upper() == line and not HEADING.match(line) and out and out[-1] == "":
            part += " " + line
        else:
            if HEADING.match(line):
                act["titles"]["čl. " + HEADING.match(line).group(1)] = {"part": part}
            out.append(line)
            continue
        if not out or out[-1] != "":
            out.append("")
    act["start"] = "(tekst zakona)"
    return [act["start"]] + [line for line in out if line], [
        "Words in which the ministry's copy of 37/01 (first) and the Government's register (second) differ, after the repairs named above: "
        + "; ".join(found) + "."]


def check_gazette(act: dict, offline: bool) -> None:
    """Looks up every text an edit inserts in the gazette pages of its amending act."""
    pages = {}
    for issue, url in act["gazette_pages"].items():
        raw = procurement.folder(act) / "raw" / f"gazette-{issue.replace('/', '-')}.pdf"
        if not offline:
            raw.write_bytes(labour_bylaws.fetch(url))
        text = "\n".join(pdf_text.pdf_lines(raw.read_bytes()))
        pages[issue] = plain(yu_font.decode(text) if issue == "52/11" else text)
    edits = json.loads((labour_bylaws.HERE / "amendments" / f"{act['jurisdiction']}-{act['slug']}.json").read_text(encoding="utf8"))
    for edit in edits:
        issue = edit["by"].split()[0]
        for text in labour_bylaws.inserted(edit) if issue in pages else []:
            for line in text.split("\n"):
                if plain(line) not in pages[issue]:
                    print(f"not on the gazette page of {issue}: {line}")


def plain(text: str) -> str:
    return "".join(re.findall(r"\w", text.lower()))


def read_brcko(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The file writes ';' as the Greek question mark and its hyphens as soft hyphens, which pdf_text.py leaves out."""
    lines = [unicodedata.normalize("NFC", line) for line in pdf_text.pdf_lines(labour_bylaws.source(act, offline))]
    lines = lines[lines.index(act["start"]):]
    lines = lines[:next(i for i, line in enumerate(lines) if line.startswith(act["last"])) + 1]
    page = "\n".join(lines)
    for bare, printed in act["hyphens"]:
        page, count = re.subn(bare, printed, page)
        if not count:
            raise SystemExit(f"{bare!r} not found")
    return page.split("\n"), []


HEALTH = "https://fmoh.gov.ba/uploads/files/"
REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
FOLDER = "https://skupstinabd.ba/3-zakon/ba/Zakon%20o%20zas--titi%20lica%20s%20mentalnim%20poremec-ajem/"


PARTIAL = ("MH-2456: only the provisions on detention, involuntary placement, its extension, release, appeal and their fines have norms "
           "(mental_disorders_norms.txt), for the comparison with the law on non-contentious procedure; the rest of the act was read, not extracted.")


def amendment(issue: str, page: str) -> dict:
    return {"act": issue, "file": issue.replace("/", "-") + ".html", "url": REGISTER + page}


ACTS = {
    "fbih": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-zastiti-osoba-sa-dusevnim-smetnjama",
        "title": "Zakon o zaštiti osoba sa duševnim smetnjama",
        "gazette": "Službene novine Federacije BiH 37/01, 40/02, 52/11, 14/13",
        "url": HEALTH + "Zakon_o_zastiti_osoba_s_dusevnim_smetnjama__37-01.pdf",
        "register": REGISTER + "2001/zakoni/19%20bos.htm",
        "published": {"issue": "37/01", "date": "2001-08-15", "source": "act list of Službene novine FBiH 37/01 on sluzbenilist.ba (gazette_toc.py, MH-2456)"},
        "read": read_fbih,
        "layout": {"line_paragraphs": True, "list_item": re.compile(r"\d{1,2}\. ")},   # its paragraphs carry no number and are cited by position
        "line_fixes": [
            ("specijalističkokonzultativnu", "specijalističko-konzultativnu"),
            ("u skladu sa Zakonu o zdravstvenoj", "u skladu sa Zakonom o zdravstvenoj"),
            ("u skladu sa st.\n4. i 5. člana 8.", "u skladu sa st. 4. i 5. člana 8."),
            ("dokumentacja", "dokumentacija"),
            ("od dana prijema rješenja.\nPrvostepeni sud", "od dana prijema rješenja.\nŽalba ne zadržava izvršenje, ako sud iz opravdanih razloga "
             "drukčije ne odredi.\nPrvostepeni sud"),
            ("čl. 167. do 182.\nZakona", "čl. 167. do 182. Zakona"),
            ("uputila pozive iz", "uputila poziv iz"),
            ("u zdravstvenoj ustanovu prije", "u zdravstvenoj ustanovi prije"),
        ],
        "differences": 42,
        "reader": "fbih_register",
        "amendments": [amendment("40/02", "2002/zakoni/38_bos.htm"), amendment("52/11", "2011/zakoni/22bos.html"),
                       amendment("14/13", "2013/zakoni/8.html")],
        "gazette_pages": {"52/11": HEALTH + "Izmjene_zastita_osoba_sa_dusevnim_smetnjama_52_11.pdf",
                          "14/13": HEALTH + "Izmjene_Zakon_Dus_bolesnici_14_13.pdf"},
        "also": [REGISTER + "2001/zakoni/19%20bos.htm", REGISTER + "2001/zakoni/19%20hrv.htm",
                 HEALTH + "Zakon_o_izmjenama_Zakona_o_zastiti_osoba_s_dusevnim_smetnjama__40-02.pdf",
                 HEALTH + "Izmjene_zastita_osoba_sa_dusevnim_smetnjama_52_11.pdf", HEALTH + "Izmjene_Zakon_Dus_bolesnici_14_13.pdf"],
    },
    "brcko": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-zastiti-lica-s-mentalnim-poremecajima",
        "title": "Zakon o zaštiti lica s mentalnim poremećajima",
        "gazette": "Službeni glasnik Brčko distrikta BiH 12/06",
        "url": FOLDER + "000%2012-06%20Zakon%20o%20zas--titi%20lica%20s%20mentalnim%20poremec-ajem.pdf",
        "start": "DIO PRVI",
        "last": "Ovaj zakon (po usvajanju)",
        "read": read_brcko,
        "hyphens": [("izolacija  izdvajanje", "izolacija - izdvajanje"), ("ne brinu  staralac", "ne brinu - staralac"),
                    ("usvojenika  usvojilac", "usvojenika - usvojilac"), ("pravo  roditelj", "pravo - roditelj"),
                    ("sestra  tehničar", "sestra - tehničar"), ("2000  10.000", "2000 - 10.000"),
                    ("slučajevimane duže", "slučajevima - ne duže"), ("(?i)(mentalno|socijalno)(?=zdravstven)", r"\1-"),
                    ("Zdravstvenoinspekcijski", "Zdravstveno-inspekcijski"), ("radnoterapijskim", "radno-terapijskim")],
        "amendments": [],
        "consolidated": True,
        "consolidation": {"status": "as_published", "by": "Assembly of the Brčko District of BiH",
                          "by_bs": "Skupština Brčko distrikta BiH", "evidence": "holds this one file"},
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        act = {**ACTS[key], "notes": NOTES[key]}
        if key == "fbih":   # the splitter reads the Brčko law's titles itself
            act["fix"] = civil_procedure.set_titles
        if act.get("gazette_pages"):
            (procurement.folder(act) / "raw").mkdir(parents=True, exist_ok=True)
            check_gazette(act, args.offline)
        procurement.build_act(act, args.offline)
        path = procurement.folder(act) / "meta.json"
        meta = {**json.loads(path.read_text(encoding="utf8")), "norms_partial": PARTIAL}
        if act.get("layout"):   # build_act does not write it
            meta["paragraphs_by_position"] = True
        path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
