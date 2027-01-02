#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the three Srednjobosanski kanton acts on accreditation in higher education of
sbk_higher_education.py (MH-3513): the rulebook (5/25), its authentic interpretation (12/25) and the decision on costs (8/25).

  python3 scripts/corpus/sbk_accreditation_norms.py

The norms are in the .txt file next to this script, in the format of ks_higher_education_rulebooks_norms.py, whose writer it uses with its own
codes. Python 3 standard library.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ks_higher_education_rulebooks_norms as rulebooks  # noqa: E402

KO = "accreditation commission (Komisija stručnjaka"
rulebooks.WHO = {
    "RB": "this Rulebook", "DC": "this Decision", "AI": "this Authentic Interpretation",
    "MIN": "ministry (Ministarstvo obrazovanja, nauke, mladih, kulture i sporta)", "MR": "minister", "GOV": "government (Vlada Kantona)",
    "HEI": "higher education institution (visokoškolska ustanova)", "HEA": "higher education institution (accredited)",
    "HEN": "higher education institution (newly founded; novoosnovana)", "SEN": "higher education institution (senate; senat)",
    "AG": "accreditation agency (Agencija za razvoj visokog obrazovanja i osiguranje kvaliteta, HEA)",
    "KO": KO + ")", "KOM": "accreditation commission member (Komisija stručnjaka)", "KOP": KO + "; president; predsjednik)",
    "KOS": KO + "; secretary; sekretar)", "REV": "reviewer (recenzent)", "ACC": "accreditation (akreditacija)",
    "PAR": "participants in the accreditation procedure (učesnici u postupku akreditacije)", "INS": "inspection (inspekcijski organ)",
    "COST": "costs of accreditation (troškovi akreditacije)", "REP": "self-evaluation report (samoevaluacijski izvještaj)",
}
rulebooks.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "HEL": "Zakon o visokom obrazovanju (SBK, 4/13)",
    "FHEL": "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini", "DCOST": "Odluka o visini troškova akreditacije (SBK, 8/25)",
    "RULES": "Pravilnik o postupku akreditacije (SBK, 5/25)",
    "INT29": "read with the authentic interpretation 12/25 čl. I (binding, in force 2025-10-16): only the general outcomes of the process and visit and the main findings are communicated, without an opinion on the grades of the criteria or on the final outcome",
    "INT31": "read with the authentic interpretation 12/25 čl. II (binding, in force 2025-10-16): the institution comments on errors of fact in the data and technical errors only, and the report sent to it holds no opinion on grades and outcome",
    "NET": "net, after tax", "NONET": "the item does not say that the amount is net",
    "INTEG": "one or more integrated study programmes are in the procedure", "NOINTEG": "no integrated study programme is in the procedure",
    "EXPLET": "establishing whether the recommendations for removing defects and reaching the criteria set by a letter of expectation are met",
}

if __name__ == "__main__":
    sys.exit(rulebooks.main(Path(__file__).with_suffix(".txt"), "MH-3513"))
