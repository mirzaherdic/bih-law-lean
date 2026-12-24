#!/usr/bin/env python3
"""Ingests the state law on the civil service in the institutions of Bosnia and Herzegovina (MH-1516).

  python3 scripts/corpus/state_civil_service.py [--offline]

Zakon o državnoj službi u institucijama Bosne i Hercegovine (19/02 to 18/24): the Parliamentary Assembly's unofficial
consolidated text of September 2023, which ends with 93/17, without the words it prints struck through (struck_text.py), and
18/24 applied by amend.py (scripts/corpus/amendments/state-<slug>.json) from its act page on sluzbenilist.ba.
Before 18/24 is applied, every line is looked up, whitespace, punctuation and case removed, in the gazette pages the Agency for
Civil Service posted (Wayback Machine): 12/02, 19/02 and the amending laws. 43/09 is posted in the Croatian edition only, so lines
it wrote are looked up in the Agency's own integral text. A line found nowhere must be counted in EDITED (read by hand in
MH-1516), else the run fails. The build is procurement.py's (build_act). Python 3 standard library and the vendored pypdf.
"""
import argparse
import io
import json
import re
import sys
from collections import Counter
from contextlib import redirect_stderr
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import procurement  # noqa: E402
import struck_text  # noqa: E402
import yu_font  # noqa: E402
from state_civil_service_notes import NOTES  # noqa: E402

PARLIAMENT = "https://www.parlament.ba/law/"
GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
WAYBACK = "https://web.archive.org/web/{}id_/http://ads.gov.ba/v2/attachments/117_"
OLD_FONT = {   # gazette pages in the Latin YU font (yu_fonts.py; 35/03 a retyped copy that keeps its key codes)
    "12-02.pdf": WAYBACK.format("20160829084902") + "116_Zakon_o_drzavnoj_sluzbi_u_institucijama_BiH.pdf",
    "19-02.pdf": WAYBACK.format("20160829143309") + "116_Zakon_o_drzavnoj_sluzbi_u_institucijama_BiH_19.pdf",
    "35-03.pdf": WAYBACK.format("20160829141349") + "105_Zakon_o_izmjenama_i_dopunama_Zakona_o_drzavnoj_sluzbi_35.pdf",
    "4-04.pdf": WAYBACK.format("20160829090023") + "106_Zakon_o_izmjenama_i_dopunama_Zakona_o_drzavnoj_sluzbi_04.pdf",
    "17-04.pdf": WAYBACK.format("20160829143255") + "109_Zakon_o_izmjenama_i_dopunama_Zakona_o_drzavnoj_sluzbi_06.pdf",
    "26-04.pdf": WAYBACK.format("20160829085131") + "110_Zakon_o_izmjenama_i_dopunama_Zakona_o_drzavnoj_sluzbi_26.pdf",
    "37-04.pdf": WAYBACK.format("20160829090055") + "111_Zakon_o_izmjenama_i_dopunama_Zakona_o_drzavnoj_sluzbi_37.pdf",
    "48-05.pdf": WAYBACK.format("20160829085916") + "112_Zakon_o_izmjenama_i_dopunama_Zakona_o_drzavnoj_sluzbi_48.pdf",
    "2-06.pdf": WAYBACK.format("20160829141317") + "113_Zakon_o_dopuni_Zakona_o_drzavnoj_sluzbi_02.pdf",
    "8-10.pdf": WAYBACK.format("20160829083026") + "384_Zakon_o_izmjeni_zakona_o_drzavnoj_sluzbi_u_instittucijama_BiH.pdf",
}
PLAIN = {
    "40-12.pdf": WAYBACK.format("20160829143333") + "2510_zakon%20o%20izmjeni%20zakona%20o%20drzavnoj%20slubi%20BiH%2040-12.pdf",
    "93-17.pdf": "https://web.archive.org/web/20190922224237id_/http://www.ads.gov.ba/v2/attachments/117_zakon-o-izmjeni-zds-93-17.pdf",
    "integral.pdf": WAYBACK.format("20160829092125") + "117_Zakon_o_drzavnoj_sluzbi_BiH_INTEGRALNO.PDF",
}
READ = {   # read by hand, not compared: 43/09 in Croatian, 32/07 only adopts 17/04
    "32-07.pdf": WAYBACK.format("20160829090002") + "Zakon%20o%20izmjeni%20Zakona%20Slu%C5%BEbeni%20glasnik%20BiH%20br.32-07.pdf",
    "43-09.pdf": WAYBACK.format("20160829085527") + "Zakon%20o%20izmjeni%20Zakona%20Slu%C5%BEbeni%20glasnik%20BiH%20br.43-09.pdf",
}
SHIFTED = str.maketrans("ţĉĎĊŢĈ", "žčđđŽČ")   # the integral text's fonts
SENTENCES = [   # sentences the PDF starts on a new line inside a paragraph; one line in the gazette and the integral text
    ("krivično djelo.", "U tom slučaju, državni"), ("mišljenju Agencije.", "Državni službenik može od"),
    ("državnog službenika.", "Na sporazum daju"), ("godišnju ocjenu rada.", "Ponovna dodjela mandata"),
]
CORRECTED = [   # slips of the consolidation against the amending law; each stands once
    ("b) mandat sekretara domova, sekretara Zajedničke službe i savjetnika ne", "b) mandat sekretara domova i sekretara Zajedničke službe ne"),   # 37/04 čl. 4
    ("upražnjenog radnog mjesta u;", "upražnjenog radnog mjesta;"),   # 43/09 čl. 7 deletes 'u "Službenom glasniku …"'
    ("diplomatskokonzularnu", "diplomatsko-konzularnu"),   # 48/05 čl. 3; the hyphen stands at a line end
]
# Articles 43/09 čl. 33 deletes as a whole; the consolidation prints them struck through. Each follows the article named.
DELETED = {"35": ["36", "37", "38", "39", "40", "41", "42", "42a", "43", "44"], "67": ["68", "69"]}
START = re.compile(r"Član \d+[a-z]?\.$|POGLAVLJE |\d{1,2}\.\)? |\d{1,2}\) |[a-zčćžšđ]\) ")   # a line that starts a unit of its own
# Lines found in no compared text, by article: an amending law changes words inside them. Read by hand in MH-1516.
EDITED = {
    "čl. 4": 1, "čl. 5": 1, "čl. 6": 5, "čl. 7": 1, "čl. 13": 1, "čl. 16": 2, "čl. 18": 8, "čl. 19": 1, "čl. 20": 1, "čl. 21": 1, "čl. 22": 2,
    "čl. 24": 1, "čl. 25": 1, "čl. 27": 1, "čl. 28": 3, "čl. 29": 1, "čl. 31": 1, "čl. 32a": 1, "čl. 34": 1, "čl. 45": 1, "čl. 50": 1, "čl. 54": 1,
    "čl. 55": 2, "čl. 63": 7, "čl. 64": 4, "čl. 65": 1, "čl. 66": 1, "čl. 67": 1,
}


def with_deleted(lines: list[str]) -> list[str]:
    """Puts the deleted articles in their places. "1. Brisano" keeps the splitter from reading the word as a title; fix()
    turns it into "(brisano)"."""
    out = list(lines)
    for after, numbers in DELETED.items():
        at = out.index(f"Član {after}.") + 1
        while not re.match(r"Član \d+[a-z]?\.$|POGLAVLJE ", out[at]):
            at += 1
        out[at:at] = [x for n in numbers for x in (f"Član {n}.", "1. Brisano")]
    return out


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    raw = procurement.folder(act) / "raw"
    raw.mkdir(parents=True, exist_ok=True)
    if not offline:
        for name, url in {"source.pdf": act["url"], **OLD_FONT, **PLAIN, **READ}.items():
            (raw / name).write_bytes(fetch_act.download(url)[0])
    with redirect_stderr(io.StringIO()):
        lines = struck_text.without_struck(struck_text.struck_lines((raw / "source.pdf").read_bytes()))
    lines = lines[lines.index("POGLAVLJE I."):lines.index("*")]
    lines = [re.sub(r"^Član (\d+)\.([a-z])\)?$", r"Član \1\2.", line) for line in lines]   # 'Član 4.a', 'Član 42.a)'
    out: list[str] = []
    joins = []
    title = False   # the line under an article heading is its title, unless a paragraph starts there
    for line in lines:
        previous = out[-1] if out else ""
        fresh = START.match(line) and not re.match(r"1\.a\) ovog zakona", line)
        if out and not fresh and not title and re.search(r"(\w|,|tekstu:|člana 7\.)$", previous) and not re.match(r"Član |POGLAVLJE ", previous) \
                and not previous.isupper() and not line.isupper() and line != "Radni staž osiguranja koeficijent" \
                and not re.match(r"Član \d+[a-z]?\.$", out[-2]):
            joins.append(f"{previous[-20:]!r} + {line[:20]!r}")
            out[-1] += " " + line
        elif line.isupper() and previous.isupper() and not previous.startswith("POGLAVLJE"):
            out[-1] += " " + line
        else:
            out.append(line)
        title = bool(re.match(r"Član \d+[a-z]?\.$", line))
    out.remove("e)")   # čl. 63 st. 4: the letter of the struck-through point
    text = "\n".join(out)
    for end, begin in SENTENCES:
        if text.count(f"{end}\n{begin}") != 1:
            raise SystemExit(f"not found once: {begin!r}")
        text = text.replace(f"{end}\n{begin}", f"{end} {begin}")
    for old, new in CORRECTED:
        if text.count(old) != 1:
            raise SystemExit(f"not found once: {old!r}")
        text = text.replace(old, new)
    return with_deleted(text.split("\n")), [f"Lines the page breaks inside a sentence joined ({len(joins)}×): " + "; ".join(joins) + "."]


def squeeze(text: str) -> str:
    return re.sub(r"[^\w]+", "", text).lower()


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Compares the text up to 93/17, before 18/24 is applied; every line must be found or counted in EDITED."""
    raw = procurement.folder(act) / "raw"
    sources = ""
    for name in [*OLD_FONT, *PLAIN]:
        with redirect_stderr(io.StringIO()):
            text = "".join(pdf_text.pdf_lines((raw / name).read_bytes()))
        text = yu_font.decode(text) if name in OLD_FONT else text.translate(SHIFTED) if name == "integral.pdf" else text
        sources += squeeze(text) + "\n"
    first = next(a for a in articles if a["article"] == "čl. 4")["paragraphs"]
    first[:1] = re.split(r"\n(?=2\. sekretari )", first[0])   # st. 2, printed with a small letter (37/04)
    differ = Counter()
    for a in articles:
        if a.get("part") == "POGLAVLJE IXa. KAZNENE ODREDBE":   # the only chapter whose number and title share a line
            a["part"] = "POGLAVLJE IXa. - KAZNENE ODREDBE"
        if a["paragraphs"] == ["1. Brisano"]:
            a["paragraphs"] = ["(brisano)"]
            continue
        for line in [a.get("heading", "")] + [x for p in a["paragraphs"] for x in p.split("\n")]:
            if squeeze(line) not in sources:
                differ[a["article"]] += 1
                if a["article"] not in EDITED:
                    print(a["article"], "|", line[:150], file=sys.stderr)
    if dict(differ) != EDITED:
        raise SystemExit(f"lines found in no compared text: {dict(differ)}")
    return []


ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-drzavnoj-sluzbi-u-institucijama-bosne-i-hercegovine",
    "title": "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    "gazette": "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24",
    "url": PARLIAMENT + "DownloadDocument?lawDocumentId=0ceb9d17-d541-47be-a2e1-b9e2296de5ba&langTag=bs",
    "published": {"issue": "19/02", "date": "2002-07-25",
                  "source": "act list of Službeni glasnik BiH 19/02 on sluzbenilist.ba (gazette_toc.py, MH-1516)"},
    "consolidated": False,
    "read": read,
    "start": "POGLAVLJE I.",
    "layout": {"numbered_paragraphs": True, "title_below": True},
    "fix": fix,
    "amendments": [{"act": "18/24", "file": "18-24.html", "url": GAZETTE + "CPjSoNLMioQ="}],
    "also": [PARLIAMENT + "LawDetails?lawId=1207", *OLD_FONT.values(), *PLAIN.values(), *READ.values()],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
