#!/usr/bin/env python3
"""Writes norms.jsonl of the Goražde law on veterans' supplementary rights (MH-3287).

  python3 scripts/corpus/bpk_veterans_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script; its format is that of
tk_social_protection_norms.py, whose reader is used with the codes below. Python 3 standard library.
"""
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import tk_social_protection_norms as tk  # noqa: E402

ACT = "canton-bosansko-podrinjski/zakon-o-dopunskim-pravima-branilaca-i-clanova-njihovih-porodica-u-bosansko-podrinjskom-kantonu-gorazde"
SUPP = "supplementary rights (dopunska prava)"
tk.WHO = {
    "LAW": "this Law", "SUPP": SUPP, "RIGHTS": "rights under this Law",
    "P1": "person of čl. 1 (veterans, war and peacetime military invalids, holders of war honours and family members; lica iz člana 1)",
    "P12": "person of čl. 1 and 2 (veterans, war and peacetime military invalids, holders of war honours and family members; lica iz članova 1. i 2.)",
    "RVI": "war military invalid (ratni vojni invalid)", "DEM": "demobilised veteran (demobilizirani branilac)",
    "MVA": "Ministry for Veterans' Affairs (Ministarstvo za boračka pitanja)",
    "MIR": "Minister for Veterans' Affairs (ministar za boračka pitanja)", "GOV": "Government of the Canton (Vlada Kantona)",
    "ASM": "Assembly of the Canton (Skupština Kantona)", "CAN": "Canton (Kanton)", "FI": "first-instance authority (prvostepeni organ)",
    "CB": "competent cantonal bodies (nadležni kantonalni organi)", "MUN": "city and municipalities in the Canton (grad/općine)",
    "SER": "city or municipal service (gradska/općinska služba)", "ES": "Employment Service of the Canton (Služba za zapošljavanje)",
    "SUB": "cantonal administration bodies and administrative organisations, city and municipalities in the Canton, and legal persons founded by them "
           "or financed from the budget with a share of at least 50 %",
    "NEN": "subsistence cash allowance (novčana egzistencijalna naknada)", "DD": "child benefit for children of war military invalids (dječiji dodatak)",
    "BEN": "beneficiary (korisnik prava)", "LP": "legal person (pravno lice)",
    "RP": "responsible person in an administration body, institution, public enterprise or other legal person (odgovorno lice)",
    "PAID": "person paid an amount or given a right under this Law to which it had no right",
}
tk.SHORT = {
    "RESID": "registered residence or stay in the Canton or in the municipalities of čl. 1 st. 2 (čl. 3 st. 2)",
    "NOELSE": "the right cannot be exercised on another ground", "CONS": "with the consent of the Government of the Canton",
    "BUDG": "within the available budget funds", "PASSIVE": "the text names no actor (passive)",
    "A424": "wording of 4/24, in force from 8. 5. 2024", "SNEN": "subsistence cash allowance (novčana egzistencijalna naknada)",
    "SAPP": "how, under which conditions and by which criteria",
    "FZB": "Zakon o pravima branilaca i članova njihovih porodica (FBiH)",
    "ZPP": "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica (FBiH)",
    "ZDB": "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica (FBiH)",
    "OPS": "Odluka o posebnim pravima nositelja „Partizanske spomenice 1941.” i članova njihovih porodica (FBiH) 6/06",
    "ZVI": "Zakon o osnovnim pravima vojnih invalida i porodica palih boraca (RBiH)",
    "ZNR": "Zakon o zaštiti boraca narodnooslobodilačkog rata (SRBiH) 35/90", "PZ": "Porodični zakon Federacije Bosne i Hercegovine",
    "ZZZ": "Zakon o zdravstvenoj zaštiti (FBiH)", "ZZO": "Zakon o zdravstvenom osiguranju (FBiH)", "ZUP": "Zakon o upravnom postupku (FBiH)",
    "ZPR": "Zakon o profesionalnoj rehabilitaciji, osposobljavanju i zapošljavanju lica sa invaliditetom (FBiH) 9/10",
}
tk.FINES = {"FL": "fine_max_km=50000", "FR": "fine_km=20000", "FN": "fine_min_km=5000, fine_max_km=10000"}


def main() -> int:
    folder = tk.writer.CORPUS / ACT
    entries = {e["article"]: e for e in map(json.loads, (folder / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
    norms, seen = [], {}
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line and not line.startswith("#"):
            norms.append(tk.norm(line, ACT, entries, seen))
    (folder / "norms.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in norms), encoding="utf-8")
    print(ACT, len(norms), "norms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
