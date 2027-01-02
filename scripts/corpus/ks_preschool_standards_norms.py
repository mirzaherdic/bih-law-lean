#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Kanton Sarajevo pedagogical standards for preschool education (46/16 with 12/21,
20/22, 35/24 and 3/25; the text: ks_preschool_standards.py) (MH-3484).

  python3 scripts/corpus/ks_preschool_standards_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script. The format and the writer are those
of bpk_preschool_standards_norms.py; here `p:` names the position of a paragraph of an article no `st.` reaches (čl. 16 opens
with '1.', čl. 20 closes with the unnumbered 'b. Koordinator …'). Python 3 standard library.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import bpk_preschool_standards_norms as bpk  # noqa: E402

bpk.__file__ = __file__  # its main() reads the .txt next to this path
bpk.ISSUE = "MH-3484"
bpk.ACT = "canton-sarajevo/odluka-o-pedagoskim-standardima-i-normativima-za-predskolski-odgoj-i-obrazovanje"
bpk.WHO = {
    "ANY": "any person", "STD": "these Standards (standardi i normativi)", "PI": "preschool institution (predškolska ustanova)",
    "PIH": "preschool institution (home for children without parental care; dom za djecu bez roditeljskog staranja)",
    "PIS": "preschool institution (institution for special education; ustanova za specijalni odgoj i obrazovanje)",
    "PIC": "preschool institution (centre; centar)", "GR": "preschool institution (educational group; odgojna grupa)",
    "CDP": "comprehensive development programme (cjeloviti razvojni program)", "ED": "educator (odgajatelj)",
    "EDS": "educator (in an institution for special education; odgajatelj)", "NU": "nurse (medicinska sestra)",
    "AS": "assistant in the group (asistent u grupi)", "RET": "educator (retrained; polaznik programa necikličnog obrazovanja)",
    "PED": "professional associate (pedagogue, pedagogue-psychologist; pedagog, pedagog-psiholog)",
    "PSY": "professional associate (psychologist; psiholog)", "SOC": "professional associate (social worker; socijalni radnik)",
    "DEF": "professional associate (defectologist; defektolog / edukator-rehabilitator)",
    "PA": "professional associate (stručni saradnik)",
    "COE": "preschool institution (coordinator of educational work; koordinator odgojno-obrazovnog rada)",
    "COC": "preschool institution (coordinator of the compulsory programme; koordinator obaveznog programa)",
    "DIR": "preschool institution (director; direktor)", "AD": "preschool institution (assistant director; pomoćnik direktora)",
    "HL": "preschool institution (head of the Legal and General Affairs Section; rukovodilac Sektora pravnih i općih poslova)",
    "HA": "preschool institution (head of the Accounting and Finance Section; rukovodilac Sektora računovodstva i finansija)",
    "HP": "preschool institution (head of the Procurement, Distribution and Maintenance Section; rukovodilac Sektora nabavke, distribucije i održavanja)",
    "ADM": "preschool institution employee (administrative and financial staff; administrativno-finansijsko osoblje)",
}
bpk.SHORT = {
    "PASSIVE": "the text names no actor (passive)",
    "R12": "as replaced by 12/21 (in force on adoption, 11. 3. 2021)",
    "R20": "as replaced by 20/22 (in force on adoption, 6. 5. 2022, applied from its publication, 19. 5. 2022)",
    "I35": "inserted by 35/24 (in force on adoption, 27. 8. 2024, applied from its publication, 5. 9. 2024)",
    "R35": "as replaced by 35/24 (in force on adoption, 27. 8. 2024, applied from its publication, 5. 9. 2024)",
    "I3": "inserted by 3/25 (in force the day after its publication, 24. 1. 2025)",
    "ZPO": "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
}
bpk.placed = lambda position: f"paragraph {position} of the article by position, which no printed number names"

if __name__ == "__main__":
    sys.exit(bpk.main())
