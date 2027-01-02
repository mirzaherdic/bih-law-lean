#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Tuzlanski kanton rulebooks on hiring in public schools (17/17 with eight amendments) and
on breaches of duty in secondary schools (9/14) of tk_school_staff.py (MH-3560).

  python3 scripts/corpus/tk_hiring_breaches_norms.py

The norms are written by hand, after reading each article, in the .txt file next to this script, in the format of
ks_higher_education_rulebooks_norms.py, whose `main` writes them; the codes of addressees and the short forms are here ('7..a' is čl. 7 tač. a).
Of its own: the quote '@а' is the item printed 'а)' in Cyrillic (or Latin) letters, without its letter; 'AM 12/23', 'IN 12/23' and 'RE 12/23' in
a condition say that the amending act amended, inserted or replaced the provision. Python 3 standard library.
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import ks_higher_education_rulebooks_norms as rulebooks  # noqa: E402

APP, SEL = "job applicant (kandidat)", "selection committee (komisija za {})"
rulebooks.WHO = {
    "RB": "this Rulebook", "S": "school", "D": "school (director; direktor)", "B": "school (school board; školski odbor)",
    "BM": "school (school board member; član školskog odbora)", "BO": "school (organs competent to appoint the committees; nadležni organi škole)",
    "SEC": "school (secretary; sekretar)", "TC": "school (teachers' council; nastavničko vijeće)",
    "MIN": "ministry (Ministarstvo obrazovanja, nauke, kulture i sporta TK)", "MR": "minister", "CH": "church (nadležna crkva)",
    "A": APP, "AS": "job applicant (selected; izabrani kandidat)", "AF": "job applicant (first-ranked; prvorangirani kandidat)",
    "AN": "job applicant (next-ranked; sljedeće rangirani kandidat)", "AP": "job applicant (trainee post; kandidat za pripravnika)",
    "AT": "job applicant (for a post of teacher, professional associate or associate)",
    "APT": "job applicant (for a post of teacher of practical or vocational-theoretical teaching)",
    "AU": "job applicant (for a post of auxiliary-technical staff; pomoćno-tehničko osoblje)",
    "SC": SEL.format("bodovanje; scoring"), "IC": SEL.format("intervju; interview"), "PC": SEL.format("praktičan rad; practical work"),
    "SEL": "selection committees (komisije)", "AC": "selection committee that carried out the disputed part (postupajuća komisija)",
    "ITC": "commission on the interpretation of the rulebook (komisija)", "RL": "ranking list (rang-lista)", "SCO": "scoring of applicants (bodovanje)",
    "E": "school employee (zaposlenik)", "ET": "teacher, professional associate or associate (nastavnik, stručni saradnik, saradnik)",
    "DC": "disciplinary commission (Komisija)", "DCP": "disciplinary commission (president; predsjednik Komisije)",
    "DMC": "commission on damage (tročlana komisija)", "INI": "school employee, school board member, parent (through the parents' council) or pupil",
    "CT": "court",
}
LABOUR, VET = "Zakon o radu", "Zakon o dopunskim pravima branilaca i članova njihovih porodica – prečišćeni tekst (Službene novine TK 5/12 i 5/14)"
rulebooks.SHORT = {
    "PASSIVE": "the text names no actor (passive)", "VETLAW": VET, "FLAB": LABOUR,
    "SECLAW": "Zakon o srednjem obrazovanju i odgoju (TK)",
    "MINOR": "a minor breach of work duties (lakša povreda)", "SERIOUS": "a serious breach of work duties (teža povreda)",
    "UNEMPLOYED": "the applicant is unemployed and on the records of the employment service, whatever their age, and meets the conditions for the post",
    "NOTLOST": "the applicant's employment did not end through their own fault, they took no severance pay after it ended, and they draw no family pension",
    "APPDECISION": "the Ministry has approved the application software (aplikacija) by a special decision",
}
for code in ("E; employer (poslodavac)", "D; school (school board; školski odbor)", "D; disciplinary commission (Komisija)",
             "D; commission on damage (tročlana komisija)"):   # two addressees
    rulebooks.WHO[code] = rulebooks.WHO[code[0]] + code[1:]
plain_value, plain_quote, plain_expand = rulebooks.writer.value, rulebooks.quote, rulebooks.expand
rulebooks.writer.value = lambda text: float(text) if re.fullmatch(r"\d+\.\d+", text) else plain_value(text)
AMENDED = {"AM": "as amended by", "IN": "inserted by", "RE": "as replaced by"}


def expand(text: str) -> str:
    return plain_expand(re.sub(r"\b(AM|IN|RE) (?=\d+/\d\d)", lambda m: AMENDED[m[1]] + " ", text))


def quote(entry: dict, article: str, choice: str) -> str:
    if not choice.startswith("@"):
        return plain_quote(entry, article, choice)
    text, problem = check_norms.provision(entry["paragraphs"], check_norms.ARTICLE.fullmatch(article))
    lines = [x for x in (text or "").split("\n") if x.startswith(choice[1:] + ") ")]
    if problem or len(lines) != 1:
        sys.exit(f"{article} {choice}: {problem or 'item not found once'}")
    return lines[0][len(choice) + 1:]


rulebooks.expand, rulebooks.quote = expand, quote

if __name__ == "__main__":
    sys.exit(rulebooks.main(Path(__file__).with_suffix(".txt"), "MH-3560"))
