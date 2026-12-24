#!/usr/bin/env python3
"""Ingests the FBiH law on the basics of social protection, protection of civilian victims of war and of families with
children, 36/99 with 54/04, 39/06, 14/09, 45/16, 40/18 and 16/23 (MH-1536).

  python3 scripts/corpus/fbih_social_protection.py [--offline]

The law of 1999 is the Government of FBiH's old register page (Wayback Machine), which prints Bosnian without any
diacritics; they were restored in scripts/corpus/transcribed/fbih-<slug>-36-99.txt, and read() checks that this file
without its diacritics is the page word for word. 54/04, 39/06, 14/09 and 40/18 are gazette pages in one PDF, the first
three in a YU font (yu_font.py). Articles that later laws ended are emptied (ENDED). The build is procurement.py's
(build_act). Python 3 standard library only.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
import yu_font  # noqa: E402
from fbih_social_protection_notes import ENDED, NOTES  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
HERE = Path(__file__).resolve().parent
SLUG = "zakon-o-osnovama-socijalne-zastite-zastite-civilnih-zrtava-rata-i-zastite-porodice-sa-djecom"
OLD = "http://www.fbihvlada.gov.ba/bosanski/zakoni/"
BASE = f"https://web.archive.org/web/20090501073421id_/{OLD}1999/zakoni/zakoni%20x/zak%20o%20osnovama%20soc%20zastite.htm"
GAZETTE = "https://centar.ba/upload/modules/documents/2023/921353dd00a761bbca5aa293e5054ae3.pdf"
LAW_2016 = f"https://web.archive.org/web/20191025113647id_/{OLD}2016/zakoni/13.html"
LAW_2023 = "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2023/socijalna%20za%C5%A1tita-irfan-bos.pdf"
FILES = {"source.html": BASE, "gazette.pdf": GAZETTE, "45-16.html": LAW_2016, "16-23.pdf": LAW_2023}
PLAIN = str.maketrans("čćšžđČĆŠŽĐ", "ccszdCCSZD")
# An amending law's text in the PDF of gazette pages: its lines from "ZAKON" number n to the signatures.
IN_GAZETTE = {"54/04": 2, "39/06": 3, "14/09": 4, "40/18": 7}
# Letters the PDF's text layer splits or misreads; the page itself prints the word on the right.
LAYER = [("or gan", "organ"), ("stu pa ", "stupa "), ("tor ture", "torture"), ("Sta tus", "Status"), ("sta tus", "status"),
         ("rnože", "može"), ("in valid", "invalid"), ("prebi - vališta", "prebivališta"),
         ("mini sta - rstvo", "ministarstvo"), ("mini - starstvo", "ministarstvo"), ("poni - šteno", "poništeno"),
         ("nedovo - ljna", "nedovoljna"), ("raspolo -\nživa", "raspoloživa"), ("rješe nje", "rješenje")]
PAGE_HEAD = re.compile(r"(Broj \d+ [-–] Strani\w+ \d+ )?(Godina XVI – Broj 14 )?SLUŽBENE NOVINE FEDERACIJE BiH \w+, [\d.]+ ?"
                       r"|\w+, [\d.]+ SLUŽBENE NOVINE FEDERACIJE BiH Broj \d+ [-–] Strani\w+ \d+ ?")


# "III - ZAŠTITA CIVILNIH ŽRTAVA RATA", "2. OSNOVNA PRAVA …", "a) LIČNA INVALIDNINA": three levels the splitter mixes up.
TITLE = re.compile(r"([IVX]+ - |\d\. |[a-f]\) )[A-ZČĆŠŽĐ][A-ZČĆŠŽĐ, ]+")
GROUP = re.compile(r"[IV]+\. grupa - ")   # čl. 56: lines of its list, which the splitter would not take for list items


def raw(name: str) -> bytes:
    return (procurement.ROOT / "corpus" / "fbih" / SLUG / "raw" / name).read_bytes()


def words(text: str) -> list[str]:
    return re.findall(r"\w+", text.translate(PLAIN))


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The transcription's lines, after checking them against the register's page."""
    lines = (HERE / "transcribed" / f"fbih-{SLUG}-36-99.txt").read_text(encoding="utf8").splitlines()
    page = words("\n".join(fbih_register.text_lines(raw("source.html"))).replace("novcanihprimanja", "novcanih primanja"))
    text = words("\n".join(lines[1:]))
    first = next((i for i in range(len(page)) if page[i:i + 6] == text[:6]), None)
    if first is None or page[first:first + len(text)] != text:
        import difflib
        ops = [(o, page[a:b], text[c:d]) for o, a, b, c, d in
               difflib.SequenceMatcher(None, page, text, autojunk=False).get_opcodes() if o != "equal"]
        raise SystemExit(f"{act['slug']}: the transcription differs from the register's page: {ops[:12]}")
    out: list[str] = []
    titles, part, section = act["titles"], "", ""
    for line in lines[1:]:
        if TITLE.fullmatch(line):
            if line[0] in "IVX":
                part, section = line, ""
            elif line[0].isdigit():
                section = line
            else:
                section = section.split(" / ")[0] + " / " + line
            continue
        if m := re.fullmatch(r"Član (\d+)\.", line):
            titles[f"čl. {m.group(1)}"] = (part, section)
        out.append("- " + line if GROUP.match(line) else line)
    return out, []


def set_titles(act: dict, articles: list[dict]) -> list[str]:
    for i, a in enumerate(articles):
        part, section = act["titles"][a["article"]]
        paragraphs = [re.sub(r"\n- (?=[IV]+\. grupa - )", "\n", p) for p in a["paragraphs"]]
        if "part" in a or "section" in a or "heading" in a:
            raise SystemExit(f"{a['article']}: a line was read as a title: {a}")
        articles[i] = {"article": a["article"], "part": part, **({"section": section} if section else {}), "paragraphs": paragraphs}
    return []


def gazette_laws(pdf: bytes) -> dict[str, str]:
    """The Bosnian text of each amending law of IN_GAZETTE, from its title to the signatures."""
    lines = [yu_font.decode(line) for line in labour_bylaws.text_lines({}, pdf)]
    starts = [i for i, line in enumerate(lines) if line == "ZAKON"]
    out = {}
    for act, n in IN_GAZETTE.items():
        i = starts[n - 1]
        end = next(k for k in range(i, len(lines)) if lines[k].startswith("Predsjedavajuć"))
        text = "\n".join(PAGE_HEAD.sub("", line) for line in lines[i:end])
        for old, new in LAYER:
            text = text.replace(old, new)
        out[act] = text
    return out


def amending() -> list[dict]:
    out = [{"act": act, "file": "gazette.pdf", "url": GAZETTE, "transcription": text}
           for act, text in gazette_laws(raw("gazette.pdf")).items()]
    out.append({"act": "45/16", "file": "45-16.html", "url": LAW_2016,
                "transcription": "\n".join(fbih_register.text_lines(raw("45-16.html")))})
    out.append({"act": "16/23", "file": "16-23.pdf", "url": LAW_2023,
                "transcription": "\n".join(labour_bylaws.text_lines({}, raw("16-23.pdf")))})
    # The laws that ended parts of this one insert nothing; their clauses are quoted in ENDED.
    return out


def act() -> dict:
    repealed = {f"čl. {n}": {"by": by, "kind": "act", "footnote": clause} for by, clause, articles in ENDED for n in articles}
    return {
        "jurisdiction": "fbih",
        "slug": SLUG,
        "title": "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom",
        "gazette": "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23",
        "url": BASE,
        "urls": [BASE, GAZETTE, LAW_2016, LAW_2023],
        "read": read,
        "titles": {},   # filled by read()
        "fix": set_titles,
        "start": "Član 1.",
        "layout": {"line_paragraphs": True},
        "amendments": amending(),
        "repealed": repealed,
        "published": {"issue": "36/99", "date": "1999-09-06",
                      "source": "act list of Službene novine FBiH 36/99 on sluzbenilist.ba (gazette_toc.py, MH-1536)"},
        "notes": NOTES,
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    base = procurement.ROOT / "corpus" / "fbih" / SLUG
    if not parser.parse_args().offline:   # each file once: four of the amending laws are in one PDF
        (base / "raw").mkdir(parents=True, exist_ok=True)
        for name, url in FILES.items():
            (base / "raw" / name).write_bytes(labour_bylaws.fetch(url))
    procurement.build_act(act(), True)
    path = base / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["source_urls"] = list(dict.fromkeys(meta["source_urls"]))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
