#!/usr/bin/env python3
"""Writes norms.jsonl of the two RS laws on transplantation, of organs and of tissues and cells (both 14/10) (MH-3367).

  python3 scripts/corpus/rs_transplantation_norms.py

The norms are written by hand, after reading each article of both laws, in rs_transplantation_norms.txt. Line format, cites, list items and
quotes are those of rs_pharmacy_chambers_norms.py. The laws are parallel, so a line under '== both' is a norm of each: {O} stands for
"human organs" or "human tissues and cells", and 'a/b' as cite gives the place in the organs law and in the tissues law where they differ.
The quote is always cut from the law's own text. A provision that differs in substance has its own line under '== organs' or '== tissues'.
Lines are sorted by article, paragraph and list item. Running it again overwrites both files: do so after a rebuild of the texts.
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import rs_pharmacy_chambers_norms as writer  # noqa: E402

ACTS = {"organs": ("rs/zakon-o-transplantaciji-ljudskih-organa", "human organs"),
        "tissues": ("rs/zakon-o-transplantaciji-ljudskih-tkiva-i-celija", "human tissues and cells")}
WHO = {
    "LAW": "this Law", "ANY": "any person", "M": "Minister of Health and Social Welfare of RS (ministar zdravlja i socijalne zaštite)",
    "MIN": "Ministry of Health and Social Welfare of RS (Ministarstvo)",
    "CC": "Coordination Centre for Transplantation (Koordinacioni centar za transplantaciju)",
    "HI": "health care institution (zdravstvena ustanova)", "HT": "health care institution (that transplants or takes organs, tissues or cells)",
    "HOSP": "health care institution (intensive care unit of a hospital of the third or fourth level)",
    "HEAD": "head of health care institution (direktor)",
    "HEADBL": "head of health care institution (direktor of the fourth-level hospital seated in Banja Luka)",
    "DOC": "health worker (doctor of medicine; doktor medicine)", "GYN": "health worker (doctor, specialist in gynaecology and obstetrics)",
    "GP": "chosen doctor (izabrani doktor medicine)", "HW": "health worker (zdravstveni radnik)",
    "DON": "donor (davalac)", "LD": "donor (living; živi davalac)", "REC": "recipient (primalac)",
    "EC": "ethics committee (Etički odbor)", "COM": "medical commission (Komisija for establishing brain death)",
    "BANK": "bank of biological material or stem cells (Banka)", "BRP": "responsible person of the bank (odgovorno lice Banke)",
    "BST": "employee of the bank (lice zaposleno u Banci)", "INS": "health inspector (zdravstveno-sanitarna inspekcija; nadležni inspektor)",
    "RP": "responsible person in the health care institution (odgovorno lice)",
    "MEDIA": "legal person engaged in public information (pravno lice koje se bavi javnim informisanjem)",
    "RPM": "responsible person in the legal person engaged in public information (odgovorno lice)",
}
VALUES = {"FI": "fine_min_km=20000; fine_max_km=100000", "FD": "fine_min_km=5000; fine_max_km=10000",
          "FM": "fine_min_km=10000; fine_max_km=50000", "FR": "fine_min_km=2000; fine_max_km=10000",
          "D1": "deadline_years=1; deadline_from=entry into force of this Law"}


def order(line: str) -> list[int]:
    """Article, paragraph and the list item's place in the alphabet, for a stable sort."""
    place, _, item = line.split("|")[0].strip().partition("@")
    n, _, st = place.partition(".")
    return [int(n), int(st or 0), "абвгдђежзијклљмнњопрстћ".index(item.lstrip("+").translate(str.maketrans("ae", "ае"))) if item else -1]


def main() -> int:
    writer.WHO, writer.VALUES = WHO, VALUES
    lines: dict[str, list[str]] = {act: [] for act in ACTS}
    section = ""
    for line in (HERE / "rs_transplantation_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("== "):
            section = line[3:].strip()
        elif line and not line.startswith("#"):
            cite, rest = re.split(r"\s*\|", line, maxsplit=1)
            places = cite.split("/")
            for k, act in enumerate(ACTS):
                if section in ("both", act):
                    lines[act].append(f"{places[k if len(places) > 1 else 0]} |{rest}".replace("{O}", ACTS[act][1]))
    return 1 if [p for act, rows in lines.items() for p in writer.build(ACTS[act][0], sorted(rows, key=order))] else 0


if __name__ == "__main__":
    sys.exit(main())
