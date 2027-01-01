#!/usr/bin/env python3
"""Ingests three FBiH laws on financial services outside banks (MH-3149).

  python3 scripts/corpus/fbih_financial_services.py [--only users|microcredit|leasing] [--offline]

  users        Zakon o zaštiti korisnika finansijskih usluga 31/14 (the Banking Agency's PDF), with 59/26 applied
               (scripts/corpus/amendments/fbih-zakon-o-zastiti-korisnika-finansijskih-usluga.json).
  microcredit  Zakon o mikrokreditnim organizacijama 59/06, 59/26: the Ministry of Finance's unofficial consolidation (Word).
  leasing      Zakon o lizingu 85/08, 39/09, 65/13, 104/16, 36/26: the Ministry of Finance's unofficial consolidation (Word).

The build is procurement.py's (build_act); the notes are in fbih_financial_services_notes.py. Python 3 standard library and the
vendored pypdf wheel (pdf_text.py).
"""
import argparse
import json
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import banking_bylaws  # noqa: E402
import fbih_financial_services_notes as text  # noqa: E402
import fetch_act  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

MINISTRY = "https://fmf.gov.ba/Content/Open/"
REGISTER = "https://fbihvlada.gov.ba"
AGENCY = "https://www.fba.ba"


def fetch(url: str) -> bytes:
    """The Ministry's site gives a file only to a request that names its page of laws as the referrer."""
    if not url.startswith(MINISTRY):
        return banking_bylaws.fetch(url)
    request = urllib.request.Request(urllib.parse.quote(url, safe=":/?=&%"), headers={
        "User-Agent": banking_bylaws.USER_AGENT, "Referer": "https://fmf.gov.ba/Content/Read/zakoni"})
    with urllib.request.urlopen(request, timeout=180) as response:
        return response.read()


labour_bylaws.fetch = fetch


def read_lines(raw: bytes) -> list[str]:
    return fetch_act.docx_lines(raw) if raw[:2] == b"PK" else labour_bylaws.text_lines({}, raw)


def fix_users(act: dict, articles: list[dict]) -> list[str]:
    """The printed slips the text layer makes."""
    a = next(a for a in articles if a["article"] == "čl. 41")
    if "osiguravaispunjenje" not in a["paragraphs"][0]:
        raise SystemExit("čl. 41: the joined words are not there")
    a["paragraphs"][0] = a["paragraphs"][0].replace("osiguravaispunjenje", "osigurava ispunjenje")
    a = next(a for a in articles if a["article"] == "čl. 16")
    titles = ("Sadržaj ugovora o bankarskim uslugama, uslugama mikrokreditiranja i lizingu", "Obaveza procjene kreditne sposobnosti")
    if a["heading"] != " ".join(titles):
        raise SystemExit(f"čl. 16: heading {a['heading']!r}")
    a["heading"] = " / ".join(titles)
    return ["čl. 16: two titles stand above it, the first that of the group of articles on contracts; both kept in 'heading', divided by ' / '.",
            "čl. 41 st. 1: 'osiguravaispunjenje' in the PDF written as two words, as in the Ministry's copy."]


PART = re.compile(r"[IVX]+ [A-ZČĆŽŠĐ ]{6,}$")
SECTION = re.compile(r"(\d)\.(\d\.)? [A-ZČĆŽŠĐ][^.;,]+$")


def read_microcredit(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """Takes the titles between the articles out of the lines (three levels: "VI …", "1. …", "1.1. …") and keeps them for
    fix_microcredit: the splitter knows no third level. A title is followed by an article heading or by another title."""
    lines = read_lines(labour_bylaws.source(act, offline))
    heading = re.compile(r"Član \d+[a-z]?\.$")
    out: list[str] = []
    part, section, sub = "", "", ""
    act["titles"] = {}
    for i, line in enumerate(lines):
        rest = next((x for x in lines[i + 1:] if not PART.match(x) and not SECTION.match(x)), "")
        if PART.match(line) and heading.match(rest):
            part, section, sub = line, "", ""
        elif SECTION.match(line) and heading.match(rest):
            if SECTION.match(line).group(2):
                sub = line
            else:
                section, sub = line, ""
        else:
            if heading.match(line):
                act["titles"]["čl. " + line[5:-1]] = (part, " / ".join(t for t in (section, sub) if t))
            out.append(line)
    return ["I OPĆE ODREDBE"] + out[next(i for i, x in enumerate(out) if heading.match(x)):], []


def fix_microcredit(act: dict, articles: list[dict]) -> list[str]:
    """The Ministry's file writes every 'član' with a capital, also inside a sentence; 59/06 has a small letter there."""
    count = 0
    for k, a in enumerate(articles):
        part, section = act["titles"][a["article"]]
        if a["article"] in ("čl. 48", "čl. 49"):   # offences and their procedure, under no title of their own
            section = ""
        rest = {key: value for key, value in a.items() if key not in ("article", "part", "section")}
        a = articles[k] = {"article": a["article"], "part": part, **({"section": section} if section else {}), **rest}
        for i, paragraph in enumerate(a["paragraphs"]):
            a["paragraphs"][i], n = re.subn(r"(?<=[^\n])\bČlan(?= )", "član", paragraph)
            count += n
    if count != 19:
        raise SystemExit(f"'Član' inside a sentence found {count} times, not 19")
    return [f"'Član' inside a sentence (čl. 4 and 48, {count}×, a replacement made over the whole of the Ministry's file) written 'član', as in 59/06."]


def fix_leasing(act: dict, articles: list[dict]) -> list[str]:
    """čl. 77 prints its three paragraphs without numbers."""
    a = next(a for a in articles if a["article"] == "čl. 77")
    a["paragraphs"] = a["paragraphs"][0].split("\n")
    if len(a["paragraphs"]) != 3:
        raise SystemExit("čl. 77: not three paragraphs")
    return ["čl. 77: three paragraphs printed without numbers, as in 85/08."]


ACTS = {
    "users": {
        "slug": "zakon-o-zastiti-korisnika-finansijskih-usluga",
        "title": "Zakon o zaštiti korisnika finansijskih usluga",
        "gazette": "Službene novine Federacije BiH 31/14, 59/26",
        "url": AGENCY + "/images/zakoni_banke/Zakon_o_zastiti_korisnika_finansijskih_usluga_bos.pdf",
        "start": "I. OPĆE ODREDBE",
        "end": "Predsjedavajući Doma naroda",
        "layout": {"title_above": True},
        "fix": fix_users,
        "published": {"issue": "31/14", "date": "2014-04-23", "source": text.TOC},
        "amendments": [{"act": "59/26", "file": "59-26.html",
                        "url": REGISTER + "/bs/20-zakon-o-izmjenama-i-dopunama-zakona-o-zastiti-korisnika-finansijskih-usluga"}],
        "also": [AGENCY + "/upload/docs/zakon_o_izmjenama_i_dopunama_zakona_zastiti_korisnika_finansijkih_usluga_4nM.pdf",
                 MINISTRY + "100806?n=Zakon_o_zaštiti_korisnika_finansijskih_usluga.docx"],
        "notes": text.USERS,
    },
    "microcredit": {
        "slug": "zakon-o-mikrokreditnim-organizacijama",
        "title": "Zakon o mikrokreditnim organizacijama",
        "gazette": "Službene novine Federacije BiH 59/06, 59/26",
        "url": MINISTRY + "102935?n=Zakon_o_mikrokreditnim_organizacijama.docx",
        "start": "I OPĆE ODREDBE",
        "layout": {"line_paragraphs": True, "list_item": re.compile(r"\d{1,2}\. ")},
        "read": read_microcredit,
        "fix": fix_microcredit,
        "published": {"issue": "59/06", "date": "2006-10-04", "source": text.TOC},
        "amendments": [],
        "consolidated": True,
        "consolidation": text.CONSOLIDATION,
        "by_position": True,
        "also": [REGISTER + "/bosanski/zakoni/2006/zakoni/59_39bos.htm",
                 REGISTER + "/bs/21-zakon-o-izmjenama-i-dopunama-zakona-o-mikrokreditnim-organizacijama",
                 AGENCY + "/upload/docs/zakon_o_izmjenama_i_dopunama_zakona_o_mikrokreditnim_organizacijama_JsN.pdf"],
        "notes": text.MICROCREDIT,
    },
    "leasing": {
        "slug": "zakon-o-lizingu",
        "title": "Zakon o lizingu",
        "gazette": "Službene novine Federacije BiH 85/08, 39/09, 65/13, 104/16, 36/26",
        "url": MINISTRY + "102934?n=Zakon_o_leasingu.docx",
        "start": "DIO PRVI",
        "end": "Samostalni član Zakona o izmjeni",
        "layout": {"title_below": True},
        "fix": fix_leasing,
        "published": {"issue": "85/08", "date": "2008-12-26", "source": text.TOC},
        "amendments": [],
        "consolidated": True,
        "consolidation": text.CONSOLIDATION,
        "also": [REGISTER + "/bosanski/zakoni/2008/zakoni/39bos.htm", REGISTER + "/bosanski/zakoni/2009/zakoni/27bos.htm",
                 REGISTER + "/bosanski/zakoni/2013/zakoni/19bos.html", REGISTER + "/bosanski/zakoni/2016/zakoni/29.html",
                 REGISTER + "/bs/15-zakon-o-izmjenama-i-dopunama-zakona-o-lizingu",
                 AGENCY + "/upload/docs/zakon_o_lizingu_nesluzbeni_precisceni_tekst_2026_2Ff.pdf"],
        "notes": text.LEASING,
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only not in (None, key):
            continue
        procurement.build_act({"jurisdiction": "fbih", "reader": read_lines, **act}, args.offline)
        if act.get("by_position"):
            path = procurement.folder({"jurisdiction": "fbih", **act}) / "meta.json"
            meta = json.loads(path.read_text(encoding="utf8"))
            meta["paragraphs_by_position"] = True
            path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
