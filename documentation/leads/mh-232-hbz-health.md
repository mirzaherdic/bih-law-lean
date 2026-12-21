# MH-232: Kanton 10 (Hercegbosanska županija), health care: leads read

Act searched (every entry read in full, MH-232):

- Kanton 10 Zakon o zdravstvenoj zaštiti, Narodne novine Hercegbosanske županije 11/05 with 10/22 applied (142
  entries, čl. 44 deleted; in force 28. 12. 2005, the 10/22 provisions čl. 43, 43a, 45, 46 from 21. 9. 2022;
  `corpus/canton-10/zakon-o-zdravstvenoj-zastiti`). It is the canton's only health care law in `corpus/` (MH-231).

Definitions, scope and transitional articles read first: čl. 1 (domain and the definition of health care), 4 st. 3
('ministarstvo zdravstva' is the cantonal ministry), 5 ('privatna praksa'), 33 st. 1 ('federalni Zakon'), 38 st. 2,
72 st. 2 and 4, 75, 77, 78 st. 2, 81, 87; čl. 135–141.

Counterparts read where the act meets them (all in `corpus/`): FBiH Zakon o zdravstvenoj zaštiti 46/10, 75/13
(čl. 1, 35–39, 47, 49–77, 96–100, 134–136, 137–161, 162–180, 181–190, 191–210, 221–232, 233–249; 75/13 changed only
čl. 53 st. 5, adding 'lječilišta'), FBiH Pravilnik o bližim uvjetima prostora, opreme i kadra 5/20, 1/26 (čl. 149,
for čl. 64), and the other cantonal health laws as a map (Posavski 6/03 …, MH-160 and MH-541; ŽZH 3/13 …, MH-214;
TK 12/25, MH-169). Not in corpus and so not compared: the FBiH Zakon o prekršajima, the FBiH Zakon o pravima,
obavezama i odgovornostima pacijenata (for čl. 27–28), the FBiH law on protection of persons with mental disorders
(for čl. 31), the federal Zakon o zdravstvenoj zaštiti 29/97 the act was written under, the federal regulations on
specialisations and on health-management education, the Zakon o ustanovama, the cantonal Zakon o zdravstvenom
osiguranju 12/05 (čl. 37–38, 105).

Tools run: `python3 scripts/bulk/triage.py corpus/canton-10/zakon-o-zdravstvenoj-zastiti` (10 groups, none
eligible: each is one provision with one period, count or age; finite lead čl. 123; joint leads čl. 43, 51),
`python3 scripts/bulk/reading_leads.py --text …` (domain čl. 1; temporal čl. 135–141; six event deadlines, all from
the 11/05 entry into force, none amended; one exclusive-and lead, čl. 33 st. 1), `python3 scripts/corpus/definitions.py
…` (1 definition, čl. 57 st. 2; 7 aliases; no circle, no same-scope pair).

## Kept (13 candidates)

| Id | Kind | Provisions | Note |
|---|---|---|---|
| BIH-0875 | duty_conflict | HBŽ čl. 43 st. 2 (10/22) vs FBiH čl. 64 st. 5 | municipal board: five members against three |
| BIH-0876 | duty_conflict | HBŽ čl. 47 st. 3 vs FBiH čl. 69 st. 3 | dismissal when the board fails: government against minister (as BIH-0460) |
| BIH-0877 | permission_conflict | HBŽ čl. 78 st. 1, 79, 80 st. 1 vs FBiH čl. 142 st. 1, 3, 145 st. 2 | Bologna graduates: one-year internship against none |
| BIH-0878 | permission_conflict | HBŽ čl. 100 st. 1 vs čl. 129 alineja 7 | suspension of private practice (as BIH-0464) |
| BIH-0879 | permission_conflict | HBŽ čl. 121 st. 2 alineja 2 vs čl. 122 st. 1–2 | epidemiological autopsy against the director's waiver (as BIH-0167) |
| BIH-0880 | permission_conflict | HBŽ čl. 122 st. 1–2 vs FBiH čl. 209 st. 2 tač. 3 | waiver for a death within 24 hours of admission |
| BIH-0881 | dead_rule | HBŽ čl. 127 st. 1 alineja 6 with čl. 33 st. 1, FBiH čl. 47 | ceasing activity 'suprotno … članka 47.' (as BIH-0578) |
| BIH-0882 | duty_conflict | HBŽ čl. 118 st. 1 vs FBiH čl. 205 st. 1 | coroners: municipal body against cantonal ministry |
| BIH-0883 | duty_conflict | HBŽ čl. 88 st. 3 vs FBiH čl. 154 st. 3 | specialisation approval: cantonal ministry against federal minister |
| BIH-0884 | permission_conflict | HBŽ čl. 64 st. 3 vs FBiH čl. 98 st. 1, Pravilnik čl. 149 | general hospital without paediatrics |
| BIH-0885 | permission_conflict | HBŽ čl. 33 st. 4 vs FBiH čl. 53 st. 5, 7 | municipal hospitals (a contrario reading of the federal list) |
| BIH-0886 | permission_conflict | HBŽ čl. 91 st. 1, 129 alineja 2 vs FBiH čl. 164 st. 3 | general nurse's private nursing without supervision |
| BIH-0887 | duty_conflict | HBŽ čl. 127 st. 1 alineja 11 vs FBiH čl. 225 st. 1 tač. 25 | fine ranges disjoint (as BIH-0709); also alineja 2, 5, 13 |

## Dropped after rereading

| Lead | Reason |
|---|---|
| HBŽ čl. 45 st. 6 (director: VSS of health, law or economics) vs FBiH čl. 66 st. 6 (medical, dental or pharmacy faculty) | Both are qualification bars ('mora imati'); they add up and a medical graduate meets both. No express permission to appoint a lawyer, unlike the ŽZH text of BIH-0799; as MH-541 decided for the Posavski twin (čl. 42 st. 1). |
| HBŽ čl. 45 st. 7 (a director without health-management knowledge may be appointed, to acquire it in 24 months) vs FBiH čl. 66 st. 6 | FBiH čl. 66 st. 8 and čl. 243 require that knowledge only once the federal minister's regulation (čl. 152 st. 4) is adopted and the education has started; whether both have happened is not in `corpus/`. Until then nothing collides; after it, the cantonal permission would. Not recorded on an unread fact. |
| HBŽ čl. 45 st. 4–5 (director appointed with the prior consent of the Vlada / the municipal council) vs FBiH čl. 66 st. 4–5 (cantonal minister / municipal head) | Both consents can be obtained; cumulative (as rejected BIH-0397 and MH-541's Posavski čl. 41 st. 2). |
| HBŽ čl. 46 st. 1 (acting director appointed on the day the mandate ends) vs FBiH čl. 67 st. 1 (acting director if no director is appointed within 60 days of the end of the competition) | The federal rule says when the board must appoint an acting director, not that it may not do so earlier; the cantonal rule fills the interval. |
| HBŽ čl. 43 st. 2–6 for canton-owned institutions vs FBiH čl. 64 st. 4, 7, 9, 12 | Same composition (3 + 2), same appointing body, criteria and fee body. |
| HBŽ čl. 47 st. 2 vs FBiH čl. 69 st. 2 (grounds) | Both lists are duties to dismiss; the federal list is longer, the cantonal one forbids nothing. |
| HBŽ čl. 39 st. 2 with čl. 33 st. 3 (rješenje on conditions for clinics founded with other cantons: cantonal minister) vs FBiH čl. 57 st. 2 | The cantonal st. 3 names no Federation as co-founder, so FBiH čl. 53 st. 3 and čl. 57 st. 2 (Federation co-founding) are not reached; unlike BIH-0463. |
| HBŽ čl. 39 st. 2 silent on canton-owned institutions (čl. 33 st. 2) | FBiH čl. 57 st. 3 (cantonal minister) gives the outcome; no gap. |
| HBŽ čl. 33 st. 2 (canton may found a polyclinic) vs FBiH čl. 53 st. 4 | Noted in BIH-0885 as a further lead of the same a contrario reading; not recorded apart. |
| HBŽ čl. 33 st. 1 ('na temelju suglasnosti iz članka 37.' of the federal law), čl. 89 ('članku 114.'), čl. 93 st. 1 ('članka 37. stavak 2. i 3.') | References written for 29/97; under 46/10 they point to unrelated articles. Not offences or conditions that can never hold; mechanical references (lint, MH-231's stage), noted in BIH-0881. |
| HBŽ čl. 61 ('ljekarničku djelatnost u smislu članka 55.') | Wrong reference (čl. 57 meant, as čl. 128 st. 1 alineja 3 shows); the prohibition is not dead (it would reach more, not nothing). Mechanical. |
| HBŽ čl. 127 st. 3 (private practitioner fined for points including 'ne primi zdravstvene djelatnike na pripravnički staž (članak 84. stavak 4.)') | The bracket names a duty of institutions; whether st. 3 reaches a private practitioner for that point depends on reading the brackets as conditions, which the act's other points do not support uniformly. Not a rule dead on its own words. |
| HBŽ čl. 127 st. 1 alineja 4 (no consent of the minister 'članak 37., 39. i 40.') | The conduct can occur; the cited articles hold no consent duty, but the offence is not unsatisfiable. |
| HBŽ čl. 90 st. 4 (a foreign natural person may run a private practice) vs FBiH čl. 162 st. 1 tač. 2 (BiH citizen resident in the Federation) | HBŽ čl. 92 st. 1 grants approval only once the conditions 'propisani ovim Zakonom i važećim propisima' are met, which takes in the federal ones (MH-541 on the Posavski čl. 88 st. 1); settled by the express clause. |
| HBŽ čl. 90 st. 1 vs FBiH čl. 162 st. 1 (licence, residence, positive opinion) | Same clause of čl. 92 st. 1; the cantonal list is laxer, not a permission. |
| HBŽ čl. 104 (private practice barred: all pathology; transplantation except autotransplantation) vs FBiH čl. 51, 178 (pathology except pathohistology; heterologous transplantation and autologous bone-marrow transplantation) | Where the canton bars more (pathohistology) the bars add up; where it bars less (autologous bone marrow), čl. 92 st. 1 makes the approval subject to the federal bars. Settled. |
| HBŽ čl. 100 st. 1 notice (more than 30 working days in a year) vs FBiH čl. 173 st. 3–4 (more than 30 working days continuously; request within eight days) | Two notice duties; giving both honours both. |
| HBŽ čl. 102 st. 1 (practice ends on losing citizenship, on unpaid contributions) vs FBiH čl. 175 | Additional cantonal grounds of ending; the federal law grants no right to continue. |
| HBŽ čl. 88 st. 1 (two years in the canton, under 35) vs FBiH čl. 154 st. 1 (one year) | Conditions for approving ('može se odobriti'); stricter conditions add up. |
| HBŽ čl. 80 st. 2 (VŠS and SSS exam before the cantonal commission) vs FBiH čl. 145 st. 1 | Secondary school: same commission. Higher school (VŠS) has no federal category. |
| HBŽ čl. 117 st. 3, 118 st. 1 (another trained health worker may establish death) vs FBiH čl. 204 st. 2 | Federal čl. 206 st. 2 itself speaks of the 'zdravstveni radnik koji utvrđuje vrijeme i uzrok smrti'; exclusivity of doctors not settled. Noted in BIH-0882. |
| HBŽ čl. 119 st. 2 (report to the municipal health body or the police) vs FBiH čl. 206 st. 3 (cantonal ministry / cantonal MUP) | Notice duties to different bodies; both can be met. |
| HBŽ čl. 120 vs FBiH čl. 207 (burial 24–48 hours) | Same rule. |
| HBŽ čl. 121 st. 2 alineja 4 (autopsy of every death in an institution) vs čl. 122 st. 1 (waiver) | The waiver is the special rule for exactly that case; settled (as MH-541 for Posavski). |
| HBŽ čl. 110 st. 2–3 (inspector: five years, inspector exam within a year of appointment) vs FBiH čl. 195 st. 1 | Qualification bars add up (MH-541 on Posavski čl. 104 st. 3–4); the one-year term is implied, not an express permission to act without the exam. |
| HBŽ čl. 109–116 (inspection) vs FBiH čl. 194–203 | No cantonal appeal rule (unlike BIH-0461, BIH-0800); powers are cumulative. |
| HBŽ čl. 123 (four chambers) vs FBiH čl. 221 st. 1 (seven, including dentists, graduate nurses, graduate engineers) | Membership duties are not exclusive; joining both chambers honours both. |
| HBŽ čl. 125 (chamber tasks) vs FBiH čl. 221 st. 6, 222 | No cantonal task taken from the federal chamber (unlike BIH-0684). |
| HBŽ čl. 72 st. 7, 133 (working time set by the ministry) vs FBiH čl. 181 st. 8 (cantonal regulation after the chamber's opinion) | Same level; the chamber's opinion adds a step. |
| HBŽ čl. 72 st. 5 vs FBiH čl. 181 st. 7 (not leaving the post without a replacement) | Same duty. |
| HBŽ čl. 135 (founder may sell or lease capacity of primary care with the ministry's consent) vs FBiH čl. 134–136 (lease of part of capacity, board decision, public announcement) | The cantonal permission does not exclude the federal procedure (unlike ŽZH 'bez javnog natječaja', BIH-0801); leasing the whole capacity is forbidden federally only by an a contrario reading of 'dio'. Consents cumulative. |
| HBŽ čl. 36–38 (network, tender by the cantonal insurance institute with the minister's consent) vs FBiH čl. 52 | The federal law has no network rule; the minister's consent adds a step. |
| HBŽ čl. 50 st. 3, 48–49 vs FBiH čl. 63 st. 3, 73–74 | Same rules. |
| HBŽ čl. 51 st. 2 (private board, at least three, appointed by the owner) | FBiH čl. 64 governs only public institutions. |
| HBŽ čl. 129, 130 vs FBiH čl. 229, 230 (fine ranges for private practitioners and health workers) | Ranges overlap (500–1.500 KM; 300 KM within 250–1.000). |
| HBŽ čl. 127 st. 2 vs FBiH čl. 225 st. 2, 226 st. 2 (responsible person) | Ranges meet at 500 KM. |
| HBŽ čl. 84 st. 3 vs st. 5 (internship in institutions; part with a private practitioner) | St. 5 is the express exception for a part (compare BIH-0574, where a bylaw allowed the whole). |
| HBŽ čl. 90 st. 1 alineja 2 vs st. 4 (citizenship; foreigners) | St. 4 is the special rule. |
| HBŽ čl. 45 st. 7 (24 months to acquire management knowledge) as an impossible duty | Whether education is offered is a fact, not in the text; the federal law makes the Federal Ministry organise it (čl. 152 st. 2). |
