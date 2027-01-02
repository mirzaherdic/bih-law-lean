#!/usr/bin/env python3
"""Writes norms.jsonl of the RS law on infertility treatment by assisted reproduction (68/20) (MH-3366).

  python3 scripts/corpus/rs_infertility_norms.py

The norms are written by hand, after reading each article, in rs_infertility_norms.txt, one line per norm, in the format of
rs_pharmacy_chambers_norms.py, whose build() writes them. The words of SHORT, in braces, stand for the terms the law repeats.
Running it again overwrites the file: do so after a rebuild of the text.
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import rs_pharmacy_chambers_norms as base  # noqa: E402

ACT = "rs/zakon-o-lijecenju-neplodnosti-postupcima-biomedicinski-potpomognute-oplodnje"
WHO = {
    "LAW": "this Law", "ANY": "any person", "AU": "authority", "M": "Minister of Health and Social Welfare of RS (ministar zdravlja i socijalne zaštite)",
    "MIN": "Ministry of Health and Social Welfare of RS (Ministarstvo)",
    "HI": "health care institution (with a Centre for assisted reproduction; zdravstvena ustanova)",
    "HG": "health care institution (carrying out gynaecology and obstetrics)",
    "C": "health care institution (Centre for assisted reproduction; Centar za BMPO)",
    "B": "health care institution (Bank of reproductive tissues and/or cells and embryos; Banka)",
    "DI": "head of health care institution (with a Centre for assisted reproduction; direktor)",
    "DB": "head of health care institution (Bank; direktor Banke)", "FB": "founder (osnivač) of the Bank",
    "S": "person with special powers and responsibilities (lice sa posebnim ovlaštenjima i odgovornostima)",
    "EAC": "Expert Advisory Commission for assisted reproduction (Stručna savjetodavna komisija u BMPO)",
    "COM": "Commission for establishing that the conditions are met (Komisija za utvrđivanje ispunjenosti uslova)",
    "SUP": "commission for expert supervision (komisija za stručni nadzor)",
    "HW": "health worker; health associate", "DOC": "health worker (doctor, specialist in gynaecology and obstetrics)",
    "MD": "health worker (doctor of medicine)", "PSY": "health associate (graduate psychologist; diplomirani psiholog)",
    "JUR": "graduate lawyer of the Centre (diplomirani pravnik)",
    "P": "spouses or extramarital partners (bračni, odnosno vanbračni supružnici)",
    "D": "donor of reproductive tissues and/or cells (davalac)", "DE": "donor of embryos (davalac embriona)",
    "R": "recipient of reproductive tissues and/or cells (primalac)", "RE": "recipient of embryos (primalac embriona)",
    "W": "woman (adult, with legal capacity)", "INS": "health inspector (zdravstveni inspektor)",
    "LP": "legal person (pravno lice)", "RP": "responsible person in the legal person (odgovorno lice)",
    "NP": "natural person (fizičko lice)",
}
VALUES = {"F73": "fine_min_km=10000; fine_max_km=100000", "F74": "fine_min_km=1000; fine_max_km=10000",
          "Y1": "deadline_years=1; deadline_from=entry into force of this Law"}
SHORT = {
    "TE": "reproductive tissues and/or cells and embryos", "T": "reproductive tissues and/or cells", "AR": "assisted reproduction (BMPO)",
    "P": "spouses or extramarital partners", "HOM": "homologous in vitro fertilisation", "HET": "heterologous in vitro fertilisation",
    "SUB": "a subspecialisation in fertility and sterility", "REC": "the recipient of reproductive tissues and/or cells and the recipient of embryos",
    "DON": "the donor of reproductive tissues and/or cells and the donor of embryos", "SE": "serious adverse events", "SR": "serious adverse reactions",
    "NB": "the text names no body", "PGD": "preimplantation genetic diagnosis",
}


def item_text(unit: str, item: str) -> tuple[str, str]:
    """As in the base module, but an item keeps the lines printed under it ("1.", "2.", … in čl. 20 item 3)."""
    lead, *lines = re.split(r"\n(?=\d+\) )", unit)
    return lead, next(x.split(") ", 1)[1] for x in lines if x.startswith(item + ") "))


def main() -> int:
    base.WHO, base.VALUES, base.AMENDED, base.item_text = WHO, VALUES, {}, item_text
    text = (HERE / "rs_infertility_norms.txt").read_text(encoding="utf8")
    text = re.sub(r"\{(\w+)\}", lambda m: SHORT[m[1]], text)
    return 1 if base.build(ACT, [x for x in text.split("\n") if x and not x.startswith("#")]) else 0


if __name__ == "__main__":
    sys.exit(main())
