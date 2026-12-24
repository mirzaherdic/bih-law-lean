#!/usr/bin/env python3
"""Ingests the FBiH law on uniform principles and the framework of material support of persons with disabilities, 13/25
with 36/26 (MH-1547).

  python3 scripts/corpus/fbih_disability_support.py [--offline]

13/25 is its gazette pages on the site of the Federal Ministry of Labour and Social Policy, 36/26 the Parliament's text
as adopted. The Ministry's server sends its certificate without the intermediate, which is fetched from the address the
certificate names, so that verification stays on (as rs_cadastre.py does). The build is procurement.py's (build_act).
Python 3 standard library only.
"""
import argparse
import json
import re
import ssl
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

SLUG = "zakon-o-jedinstvenim-nacelima-i-okviru-materijalne-podrske-licima-sa-invaliditetom-u-federaciji-bosne-i-hercegovine"
GAZETTE = "https://api.fmrsp.gov.ba/files/15cd5886-d1e0-4075-a283-74f6f0d93d00"
INTERMEDIATE = "http://crt.sectigo.com/SectigoPublicServerAuthenticationCADVR36.crt"
LAW_2026 = ("https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_2026/"
            "Prijedlog%20zakona%20jedinstvena%20nacela_invalidi-%20bos.pdf")
# What the text layer or the page's line breaks did; each must occur exactly once.
REPAIRS = [("zdravstve-ne zaštite i\nsocijalne", "zdravstvene zaštite i socijalne"),
           ("za ostvarivanje\nosnovnih prava", "za ostvarivanje osnovnih prava"),
           ("dodatak p\u043e odredbama", "dodatak po odredbama"),   # a Cyrillic 'о'
           ("razvojnu podršku; lj) ", "razvojnu podršku;\nlj) "),
           ("ličnog asistenta; nj) ", "ličnog asistenta;\nnj) "),
           ("u daljnjem tekstu:\nMinistarstvo)", "u daljnjem tekstu: Ministarstvo)"),
           ('Federacije BiH", br.\n36/99', 'Federacije BiH", br. 36/99'),
           ("vještačenja zdravstvenog\nstanja", "vještačenja zdravstvenog stanja")]
NOTES = [
    "Sources: 13/25 (21. 2. 2025), Bosnian: the gazette pages with a text layer, posted by the Federal Ministry of Labour and Social "
    "Policy; 36/26 (15. 5. 2026): the Parliament's text of the law as adopted ('Usvojeni materijali_2026'), its gazette page was not "
    "read. The issues and dates are those of the act lists on sluzbenilist.ba.",
    "In force: 13/25 on the eighth day after 21. 2. 2025 (čl. 54), 1. 3. 2025; 36/26 on the eighth day after 15. 5. 2026 (its čl. 13), "
    "23. 5. 2026. 36/26 has no transitional provision.",
    "Act lists of Službene novine FBiH 2025-2026 (gazette_toc.py --gazette fbih, read 2026-12-24): no other amending act.",
    "Čl. 53 ended čl. 18a-18p of the law on the basics of social protection (36/99), "
    "corpus/fbih/zakon-o-osnovama-socijalne-zastite-zastite-civilnih-zrtava-rata-i-zastite-porodice-sa-djecom.",
    "36/26 čl. 2 ('U članu 11. stav (3) riječ „o“ briše se') is read as deleting the item letter 'o)' (the work assistant) from the list of "
    "items, since the new st. 4 gives that right to cantonal rules with item n); 'o' in 'propisima o socijalnoj zaštiti' cannot be meant.",
    "36/26 čl. 3 inserts 'kantonalnim propisima' after 'mogu ostvariti prema' in čl. 18 st. 3 with no comma, so the text reads 'prema "
    "kantonalnim propisima propisima o pravima boraca'; the same way čl. 21 st. 3 reads 'zaštiti civilnih žrtava rata kantonalnim ili drugim "
    "propisima' and čl. 31 st. 4 item c) 'civilnim žrtvama rata kantonalnim ili drugim propisima i penzijsko-invalidskom osiguranju'. "
    "The insertions are kept word for word.",
    "36/26 čl. 10 adds 'stav (2)' to čl. 36, whose only paragraph has no printed number and is left without one; the new paragraph "
    "says 'stava (1) ovog zakona' where 'ovog člana' is meant.",
    "Repairs of the text layer: words joined over a line break in čl. 1, 10 (item h), 27, 36 and 52; 'zdravstve-ne' in čl. 10, a "
    "Cyrillic 'о' in 'po' in čl. 7; items lj) and nj) of čl. 11 put on their own lines, as the page prints them.",
    "Kept as published: čl. 23 st. 2 has a second, unnumbered paragraph ('Zadržana polovina …'); čl. 19 st. 1 letters as items b) and d) "
    "what explains the groups of items a) and c); 'Uslovi za ostvarivanjem', 'će se obavit', 'lica koja ličnu'.",
    "The titles of the divisions lettered 'Odjeljak A.' to 'D.' are in 'section'; Odjeljak D begins at čl. 26, and nothing marks where "
    "C ends, so čl. 22 to 25 stand under C as printed.",
]


def fetch_ministry(url: str) -> bytes:
    context = ssl.create_default_context()
    with urllib.request.urlopen(INTERMEDIATE, timeout=60) as response:
        context.load_verify_locations(cadata=ssl.DER_cert_to_PEM_cert(response.read()))
    request = urllib.request.Request(url, headers={"User-Agent": labour_bylaws.USER_AGENT})
    with urllib.request.urlopen(request, timeout=180, context=context) as response:
        return response.read()


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    path = procurement.folder(act) / "raw" / "source.pdf"
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(fetch_ministry(GAZETTE))
    text = "\n".join(labour_bylaws.text_lines(act, path.read_bytes()))
    text = text[text.index("POGLAVLJE I - "):text.index("\nPredsjedavajući Predstavničkog doma")]
    for old, new in REPAIRS:
        if text.count(old) != 1:
            raise SystemExit(f"{SLUG}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    # The article's title stands on the line of its first paragraph.
    text, titled = re.subn(r"(?m)^(Član \d+\.\n\([^()\d][^()]*\)) (?=\S)", r"\1\n", text)
    out: list[str] = []
    part = section = ""
    in_title = False
    for line in text.split("\n"):
        if line.startswith("POGLAVLJE "):
            part, section, in_title = line, "", True
        elif line.startswith("Odjeljak "):
            section, in_title = line, False
        elif m := re.fullmatch(r"Član (\d+)\.", line):
            act["titles"][f"čl. {m.group(1)}"] = (part, section)
            in_title = False
            out.append(line)
        elif in_title:   # a chapter title over two lines
            part += " " + line
        else:
            out.append(line)
    return out, []


def set_titles(act: dict, articles: list[dict]) -> list[str]:
    for i, a in enumerate(articles):
        part, section = act["titles"][a["article"]]
        if "part" in a or "section" in a or not a.get("heading"):
            raise SystemExit(f"{a['article']}: titles misread: {a}")
        articles[i] = {"article": a["article"], "part": part, **({"section": section} if section else {}),
                       "heading": a["heading"], "paragraphs": a["paragraphs"]}
    return []


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act({
        "jurisdiction": "fbih",
        "slug": SLUG,
        "title": "Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 13/25, 36/26",
        "url": GAZETTE,
        "read": read,
        "titles": {},   # filled by read()
        "fix": set_titles,
        "start": "Član 1.",
        "amendments": [{"act": "36/26", "file": "36-26.pdf", "url": LAW_2026}],
        "published": {"issue": "13/25", "date": "2025-02-21",
                      "source": "gazette page of Službene novine FBiH 13/25; act list on sluzbenilist.ba (gazette_toc.py, MH-1547)"},
        "notes": NOTES,
    }, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
