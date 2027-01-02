#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of four Kanton Sarajevo rulebooks of ks_higher_education.py (MH-3482): student records (46/23),
public documents (46/23, 3/24), the register of student organisations (47/14) and co-financing (2026).

  python3 scripts/corpus/ks_student_records_norms.py

The norms are in the .txt file next to this script, in the format of ks_higher_education_rulebooks_norms.py, whose writer and codes it uses;
a form is cited by its entry name ('Obrazac UPISA'), its paragraphs quoted as '#1-6'. Python 3 standard library.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import ks_higher_education_rulebooks_norms as rulebooks  # noqa: E402

rulebooks.WHO.update({
    "BOOK": "registry book (matična knjiga)", "DBOOK": "book of records of issued diplomas (knjiga evidencija izdatih diploma)",
    "SERV": "higher education institution (student service; studentska služba)",
    "HSERV": "higher education institution (head of the student service; rukovodilac studentske službe)",
    "PD": "public document (javna isprava)", "DIP": "diploma", "SUP": "diploma supplement (dodatak diplomi)", "ATT": "attestation (uvjerenje)",
    "CERT": "certificate (certifikat)", "INDEX": "student record book (studentski indeks)",
    "SOF": "form of student organisation (oblik studentskog organizovanja)",
    "COUNCIL": "students' council of an organisational unit (studentsko vijeće)", "SO": "student organisation (studentska organizacija)",
    "REP": "student organisation (person authorised to represent it; osoba ovlaštena za zastupanje)",
    "MIN14": "ministry (Ministarstvo za obrazovanje, nauku i mlade Kantona Sarajevo)",
    "REGSO": "Register of student organisations (Registar studentskih organizacija)",
    "LIB": "institution of čl. 4 (Nacionalna i univerzitetska biblioteka Bosne i Hercegovine)",
    "HMU": "member unit (head; rukovodilac članice)",
})
rulebooks.SHORT.update({
    "HHEI": "higher education institution (head; rukovodilac visokoškolske ustanove)", "HMU": "member unit (head; rukovodilac članice)",
    "SERIAL": "serial number and number in the register of the registry book",
    "PERSONAL": "file number, surname, one parent's name and name, JMBG or personal identification number, sex, date, place and state of birth, "
                "citizenship, place, municipality and address of residence, change of surname or name",
    "STATUS": "status of the student (full-time, part-time) and name of the department, study programme or stream",
    "PRIOR": "data on the secondary school or higher education institution completed",
    "TRANSFER": "higher education institution from which the student transfers (name, place, academic or school year)",
    "SEMESTER": "enrolment and certification of each semester of the study year (summer and winter)",
    "SUBJECTS": "names of the subjects, dates of examinations with grades and ECTS credits",
    "RECORD": "serial number (number of the diploma); file number; surname, one parent's name and name; department, study programme or stream; "
              "average grade during the study",
    "UNITS": "two or more organisational units of one higher education institution organise the study",
    "CENTRE": "the Centre for Interdisciplinary Studies of the University of Sarajevo 'prof. dr. Zdravko Grebo'",
    "FIN": "the University of Sarajevo - Faculty of Islamic Sciences (Fakultet islamskih nauka)",
    "KBF": "the University of Sarajevo - Catholic Faculty of Theology (Katolički bogoslovni fakultet)",
    "THEO": "the specific features of the theological faculties are respected",
    "AMEND": "inserted by 3/24 (in force 26. 1. 2024)",
    "COPY": "in the original or a copy certified by the competent service, not older than 6 months",
    "LSO": "Zakon o studentskom organizovanju na području Kantona Sarajevo (11/10)",
    "L17": "Zakon o privremenom preuzimanju sufinansiranja institucija kulture i obrazovanja čiji je osnivač Bosna i Hercegovina (KS, 17/24)",
})

if __name__ == "__main__":
    sys.exit(rulebooks.main(Path(__file__).with_suffix(".txt"), "MH-3482"))
