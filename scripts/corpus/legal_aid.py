#!/usr/bin/env python3
"""Ingests the laws on free legal aid of RS and on the Office for legal aid of the Brčko District (MH-2885).

  python3 scripts/corpus/legal_aid.py [--offline] [--only rs|brcko]

  rs      Zakon o ostvarivanju prava na besplatnu pravnu pomoć u Republici Srpskoj 67/20 with 67/26 applied. The text is the gazette's
          pages 43-47, which the Centre for free legal aid posts (mpr-centar.org). The amending law is the National Assembly's
          adopted Cyrillic text, a Word 97 file in the ZIP of acts the RS Council of Peoples posts for each session.
  brcko   Zakon o Kancelariji za pravnu pomoć 19/07 with 23/19 applied, from the Assembly's register (skupstinabd.ba)

Edit lists: scripts/corpus/amendments/<jurisdiction>-<slug>.json. Each file is tied to its SHA-256. The build is procurement.py's
(build_act). Python 3 standard library only (and the vendored pypdf).
"""
import argparse
import hashlib
import io
import re
import sys
import urllib.parse
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import brcko_criminal_special  # noqa: E402
import doc_text  # noqa: E402
import procurement  # noqa: E402
from legal_aid_notes import NOTES  # noqa: E402
from tax import brcko_page, brcko_url  # noqa: E402

COUNCIL = "https://www.vijecenarodars.net/"
SESSION = "Акти_усвојени_на_39._посебној_сједници_НСРС_одржаној_9._јула_2026._године_ћирилица.zip"
SHA256 = {
    "410562f9ad337b4e39a186a5f7fc6c3cf0c8a57ec52d941d9dd15ab8e7a7ea9c",   # RS 67/20
    "55459060496182d86bf25d2939334dc04ae8e19af45efb16e7e1c9b08cedb69a",   # RS 67/26 (the session's ZIP)
    "1e82b57ae010198277d11bfaa5e4899fd22a0d1efc4f1eb0317b3cd86be981a9",   # Brčko 19/07
    "eda2f135b2fb914f3fb4bc87121cdfd573874af8c40e61712455f1a0559578e9",   # Brčko 23/19
}
# Letters 67/26 types in Latin inside Cyrillic text (its (1) of čl. 41 and čl. 28a)
LOOKALIKES = [("„(1) Kao ", "„(1) Као "), ("одобр\u0061ва", "одобрава")]


def lines_of(raw: bytes) -> list[str]:
    """A PDF's lines, or those of the amending law in the ZIP of the session."""
    if hashlib.sha256(raw).hexdigest() not in SHA256:
        raise SystemExit(f"not a file that was read: {hashlib.sha256(raw).hexdigest()}")
    if raw[:4] == b"%PDF":
        return brcko_criminal_special.file_lines(raw)
    with zipfile.ZipFile(io.BytesIO(raw)) as archive:
        name, = [n for n in archive.namelist() if n.endswith("Zak o bespl pravnoj pomoci.doc")]
        text = "\n".join(doc_text.doc_paragraphs(archive.read(name)))
    for old, new in LOOKALIKES:
        if text.count(old) != 1:
            raise SystemExit(f"67/26: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    return [re.sub(r"\s+", " ", line).strip() for line in text.split("\n") if line.strip()]


def read_rs(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """Joins what the gazette's columns break: the title of a chapter, printed on several lines, is put after its number."""
    lines, notes = brcko_criminal_special.read(act, offline)
    out: list[str] = []
    for line in lines:
        if out and out[-1].startswith("ГЛАВА ") and re.fullmatch(r"[^a-zа-шђјљњћџ\d]+", line):
            out[-1] += (" " if " - " in out[-1] else " - ") + line
        else:
            out.append(line)
    return out, notes


FOLDER = "Zakon o Kancelariji za pravnu pomoc-"
ACTS = {
    "rs": {
        "jurisdiction": "rs",
        "slug": "zakon-o-ostvarivanju-prava-na-besplatnu-pravnu-pomoc-u-republici-srpskoj",
        "title": "Zakon o ostvarivanju prava na besplatnu pravnu pomoć u Republici Srpskoj",
        "gazette": "Službeni glasnik Republike Srpske 67/20, 67/26",
        "published": {"issue": "67/20", "date": "2020-07-10",
                      "source": "act list of Službeni glasnik Republike Srpske 67/20 on online.slglasnik.org (gazette_toc.py, MH-2885: '067/2020 [10. јул 2020.]')"},
        "url": "https://mpr-centar.org/wp-content/uploads/2023/10/Zakon-o-ostvarivanju-prava-na-BPP-u-Republici-Srpskoj.pdf",
        "read": read_rs,
        "first": "ГЛАВА I",
        "last": "Овај закон ступа на снагу осмог дана",
        "line_fixes": [   # columns and pages of the gazette
            ("на ослобађање од\nплаћања", "на ослобађање од плаћања"),
            ("бесплатна правна\nпомоћ промијени", "бесплатна правна помоћ промијени"),
            ("остваривања права на\nбесплатну", "остваривања права на бесплатну"),
        ],
        "amendments": [{"act": "67/26", "file": "67-26.zip", "url": COUNCIL + "images/" + urllib.parse.quote(SESSION)}],
        "also": [COUNCIL + "index.php/materijali-za-sjednice", "https://mpr-centar.org/",
                 "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni"],
    },
    "brcko": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-kancelariji-za-pravnu-pomoc-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o Kancelariji za pravnu pomoć Brčko distrikta Bosne i Hercegovine",
        "gazette": brcko_criminal_special.GAZETTE + "19/07, 23/19",
        "url": brcko_url(FOLDER, "000 19-07 Zakon o Kancelariji za pravnu pomoc- Brc--ko Distrikta BiH.pdf"),
        "read": brcko_criminal_special.read,
        "first": "I. OPĆE ODREDBE",
        "last": "Ovaj zakon stupa na snagu 8. (osmog) dana",
        "layout": {"title_below": True},
        "amendments": [brcko_criminal_special.amendment(FOLDER, "23/19", "002B23-19 Zakon o izmjeni Zakona o Kancelariji za pravnu pomoc.pdf")],
        "also": [brcko_page(FOLDER)],
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        procurement.build_act({"lines": lines_of, "reader": lines_of, "notes": NOTES[key], **ACTS[key]}, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
