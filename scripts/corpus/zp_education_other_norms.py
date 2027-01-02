#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of five education acts of Županija Posavska: the laws on education inspection,
recognition of foreign qualifications, textbooks and scientific research, and the textbook standard (MH-3525).

  python3 scripts/corpus/zp_education_other_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of
hbz_school_standards_norms.py, whose writer this script uses with its own addressees and abbreviations. Run it again after a
rebuild of the text (zp_education_other.py). Python 3 standard library.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import hbz_school_standards_norms as form  # noqa: E402

form.ISSUE = "MH-3525"
form.WHO = {
    "LAW": "this Law", "ST": "this Standard (Udžbenički standard)",
    "MIN": "ministry (Ministarstvo prosvjete, znanosti, kulture i sporta Županije Posavske)", "MR": "minister",
    "GOV": "government (Vlada Županije Posavske)", "ASM": "Assembly (Skupština Županije Posavske)",
    "CAN": "canton (Županija Posavska; its budget)", "INS": "pedagogical institute (Zavod za školstvo)", "AP": "any person",
    # inspection
    "EI": "educational inspector (prosvjetni inspektor)", "IN": "Educational Inspection (Prosvjetna inspekcija)",
    "CE": "candidate for educational inspector", "HU": "head of the organisational unit (rukovoditelj unutarnje ustrojstvene jedinice), or a person authorised by the head",
    "SI": "supervised institution (nadzirana ustanova)", "SID": "supervised institution (director; ravnatelj)",
    "SIC": "supervised institution (chair of the school board; predsjednik školskog odbora)",
    "SIE": "supervised institution (employee; zaposlenik)", "PS": "person authorised for professional-pedagogical supervision (stručno-pedagoški nadzor)",
    "OFF": "offender (prekršitelj)",
    # recognition
    "FQ": "foreign educational qualification (inozemna obrazovna kvalifikacija)", "HQ": "holder of the qualification (nositelj kvalifikacije)",
    "RA": "recognition authority (Ministry, or the expert body of the higher education institution)",
    "CIP": "recognition centre (CIP)", "HEI": "higher education institution (visokoškolska ustanova)",
    "EB": "higher education institution (expert body for academic recognition; stručno tijelo)",
    "TC": "secondary school (teachers' council; nastavničko vijeće)",
    # textbooks
    "TB": "textbook (udžbenik)", "TA": "textbook or teaching aid (udžbenik ili drugo nastavno sredstvo)", "PUB": "publisher (nakladnik)",
    "PE": "publisher (editor; urednik)", "AU": "textbook author (autor)", "CO": "Council (Vijeće za usklađivanje udžbeničke politike)",
    "EC": "expert commission (stručno povjerenstvo)", "ECM": "expert commission (member; član stručnog povjerenstva)",
    "REV": "reviewer (recenzent)", "S": "school (primary or secondary)", "TG": "teacher (members of the subject teachers' groups; stručni aktivi)",
    "SR": "school (responsible person; odgovorna osoba)", "PR": "publisher (responsible person; odgovorna osoba)",
    "MAN": "teachers' manual (priručnik za nastavnike)", "RC": "religious community (vjerska zajednica)",
    "ET": "textbook (electronic textbook or electronic part; elektronički udžbenik / elektronički dio)", "PT": "textbook (printed; tiskani udžbenik)",
    # research
    "SC": "council (Vijeće za znanost Županije Posavske)", "SCM": "council member (Vijeće za znanost Županije Posavske)",
    "RW": "scientific research (znanstvenoistraživačka djelatnost)", "RI": "research institute as an institution (znanstvenoistraživački institut kao ustanova)",
    "RJ": "research institute (znanstvenoistraživački institut; as an organisational unit or as an institution)",
    "RF": "founder (osnivač) of a research institute as an institution", "RG": "research institute as an institution (governing board; upravni odbor)",
    "RC2": "research institute as an institution (council; Vijeće instituta)", "RD": "research institute as an institution (director; ravnatelj)",
    "RAD": "research institute as an institution (acting director; vršitelj dužnosti ravnatelja)",
    "RK": "research institute as an institution (commission for the election of the director; povjerenstvo)", "CD": "candidate for director of a research institute",
    "XC": "expert commission (ekspertno povjerenstvo)", "XS": "special expert commission (posebno ekspertno povjerenstvo)",
    "PC": "professional commission (stručno povjerenstvo)", "MC": "registrar commission (povjerenstvo matičara)",
    "RS": "research staff member (znanstvenoistraživačko osoblje)", "WC": "commission for the withdrawal of a title (povjerenstvo)",
    "INSP": "inspection (inspekcija za područje obrazovanja)", "RR": "research institute (responsible person; odgovorna osoba)",
}
form.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "A724": "as amended by 7/24 (in force 2024-06-01)", "R724": "as replaced by 7/24 (in force 2024-06-01)",
    "I724": "inserted by 7/24 (in force 2024-06-01)", "A326": "as amended by 7/25 (in force on adoption, 2025-05-30) and 3/26 (in force on adoption, 2026-02-04)",
    "ZUP": "Zakon o upravnom postupku", "ZVO": "Zakon o visokom obrazovanju (Narodne novine Županije Posavske 1/10, 4/11)",
    "ASRULE": "as a rule (u pravilu)", "STDLAW": "Zakon o udžbenicima i drugim nastavnim sredstvima za osnovne i srednje škole u Županiji Posavskoj",
}


def main() -> int:
    acts, problems = [], []
    for line in Path(__file__).with_suffix(".txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            acts.append((line[2:].strip(), []))
        elif line and not line.startswith("#"):
            acts[-1][1].append(line)
    for act, lines in acts:
        folder = form.writer.CORPUS / act
        (folder / "coverage.jsonl").unlink(missing_ok=True)   # an act without records gets no file
        form.write(act, [], lines)
        problems += check_norms.check(folder, folder / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
