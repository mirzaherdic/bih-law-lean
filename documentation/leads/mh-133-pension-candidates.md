# Candidates, pension and disability insurance sweep (MH-133): leads weighed and pairs dropped

Five readers swept the six pension and disability insurance acts in `corpus/` (the FBiH Zakon o penzijskom i invalidskom osiguranju 13/18 … 6/26;
the RS Zakon 134/11 … 105/24; the RS Pravilnik o Listi profesionalnih bolesti 84/18, Pravilnik o Listi tjelesnih oštećenja 84/18, Pravilnik o
postupku utvrđivanja radnih mjesta … uvećanim trajanjem 57/13 with 45/14, and Uredba o medicinskom vještačenju 71/23). Each read scope, definitions
and transitional articles first and weighed every lead of MH-131 and MH-132 (`mh-131-pension.md`). The state and Brčko District have no pension
law, and no state act in `corpus/` binds the entity pension bodies (cluster E notes), so there is no entity-vs-state pair. FBiH/RS differences are
not recorded. Each recorded pair was then reread against `articles.jsonl` by the coordinator before it entered `findings/findings.json`; the
coordinator lowered BIH-0187 to low severity (as its RS twin BIH-0195) and confirmed the 134/11 wording of RS čl. 69 that BIH-0193 relies on in the
MH-405 transliteration of the gazette page. The notes below are the readers' records. "#n" in them is the n-th draft of the cluster:

| Cluster | Acts | Draft | Finding |
|---|---|---|---|
| A | FBiH ZPIO, pairs with a provision in čl. 1–71 | #1 | BIH-0187 (candidate) |
|  |  | #2 | BIH-0188 (candidate) |
|  |  | #3 | BIH-0189 (candidate) |
|  |  | #4 | BIH-0204 (rejected) |
|  |  | #5 | BIH-0205 (rejected) |
| B | FBiH ZPIO čl. 72–153 | #1 | BIH-0190 (candidate) |
|  |  | #2 | BIH-0191 (candidate) |
|  |  | #3 | BIH-0192 (candidate) |
|  |  | #4 | BIH-0206 (rejected) |
|  |  | #5 | BIH-0207 (rejected) |
| C | RS ZPIO, pairs with a provision in čl. 1–79 | #1 | BIH-0193 (candidate) |
|  |  | #2 | BIH-0194 (candidate) |
|  |  | #3 | BIH-0195 (candidate) |
|  |  | #4 | BIH-0208 (rejected) |
|  |  | #5 | BIH-0209 (rejected) |
| D | RS ZPIO čl. 80–185 | #1 | BIH-0196 (candidate) |
|  |  | #2 | BIH-0197 (candidate) |
|  |  | #3 | BIH-0198 (candidate) |
|  |  | #4 | BIH-0199 (candidate) |
|  |  | #5 | BIH-0210 (rejected) |
|  |  | #6 | BIH-0211 (rejected) |
| E | RS bylaws (lists 84/18, Pravilnik 57/13 with 45/14, Uredba 71/23) vs RS ZPIO; state acts | #1 | BIH-0200 (candidate) |
|  |  | #2 | BIH-0201 (candidate) |
|  |  | #3 | BIH-0202 (candidate) |
|  |  | #4 | BIH-0203 (candidate) |
|  |  | #5 | BIH-0212 (rejected) |
|  |  | #6 | BIH-0213 (rejected) |

## Cluster A notes (MH-133): FBiH Zakon o penzijskom i invalidskom osiguranju (13/18 … 6/26), pairs with one provision in čl. 1–71, and amendment scope

Before the leads, I read the scope, definition and transitional articles, and the meta.json notes on the five amending laws.
- Scope (čl. 1): the act governs compulsory insurance based on intergenerational solidarity, and voluntary insurance for persons not compulsorily insured, with the rights and duties under both.
- Definitions: čl. 2 (osiguranik, osigurano lice, penzijski staž, najniža penzija, and others) and čl. 9–15 (the insured).
- Principles: čl. 3–8. čl. 4 st. 2 says rights are acquired and used only "pod uslovima propisanim ovim zakonom". čl. 8 st. 2 makes ZUP apply "ako ovim zakonom nije drugačije određeno".
- Transitional and final articles, čl. 140–153:
  - čl. 140 keeps rights acquired under earlier rules, and its st. 4 forbids recomputing them.
  - čl. 142–143 set transitional ages "Izuzetno od člana 40". They are the only express exceptions to an article in my range, and they settle their overlap with čl. 40.
  - čl. 144 (90/21) lowers the age by special staž. čl. 145–146 reduce or increase pensions for retiring before or after 65.
  - čl. 147 st. 1 was replaced by 6/26 čl. 12.
  - čl. 148–150 deal with bylaws. čl. 151 leaves pending cases under the old rules. čl. 152 repeals the old law, and čl. 153 sets entry into force.

None of these articles orders two provisions of čl. 1–71 against each other.

The amendments that touch čl. 1–71 are:
- 90/21: čl. 44 st. 5.
- 19/22: čl. 2 tač. k, čl. 7 st. 2, čl. 49 st. 1 tač. c and čl. 69.
- 6/26: čl. 67 st. 4.

meta.json mentions no transitional rule in them, except that 6/26 applies from 1 January 2026. I did not read the amending acts themselves, only the amendment record. Its "expect" string shows that the čl. 81 replaced by 6/26 began "(1) Najniži iznos penzije". That matters for lead 6 of čl. 40–71.

### Leads weighed

| Lead | Verdict | Reason |
|---|---|---|
| čl. 1–39 no. 1: funeral costs, čl. 39 tač. c vs čl. 147 st. 1 | rejected (#4) | čl. 39 is a catalogue of rights. It defers twice to "u skladu sa ovim zakonom", and čl. 4 st. 2 adds that rights exist only under the act's conditions. "smrti osiguranika, odnosno korisnika" names the risk for both rights of tač. c together. The family pension does arise on an insured person's death (čl. 68). The conditions for funeral costs are in čl. 147 alone. |
| čl. 1–39 no. 2: čl. 5 st. 2 "ne mogu zastarjeti" vs čl. 113 st. 2 (three months) | dropped | Different objects. čl. 5 st. 2 protects the right itself, and čl. 113 st. 2 limits matured instalments. Heirs under čl. 5 st. 3 inherit claims that carry that limit. Honouring one never breaks the other. Whether three months is wise is policy. čl. 113 vs čl. 136 is a lead of čl. 110–153. |
| čl. 1–39 no. 3: voluntary insurance inside "obavezno osigurano" (čl. 2 tač. b vs čl. 9) | mechanical | Checked as a possible definition_defect: one term, one scope. On the literal words, a voluntarily insured person is not an osiguranik under tač. b ("obavezno osigurano"; čl. 1 and 19 give voluntary insurance to those not compulsorily insured), but is one under čl. 9. The failure does not survive the reading the act suggests. Tač. b's own parenthesis lists "dobrovoljno osiguranje" as a ground, and čl. 9, 24, 48 st. 6 and 88 treat the voluntarily insured as osiguranici. No rule's outcome turns on the literal reading. |
| čl. 1–39 no. 4: "međugeneracijske" vs "generacijske solidarnosti" | mechanical | Terminology only. |
| čl. 1–39 no. 5: risks listed differently (čl. 3, čl. 4 st. 1, čl. 39) | dropped | These are catalogue and principle articles with no conditions of their own. The specific articles grant the rights (čl. 4 st. 2). There is no situation where one grants and another refuses. |
| čl. 1–39 no. 6: temporary work, čl. 11 tač. j vs čl. 17 tač. g; čl. 12 tač. e | dropped | The overlap is doubtful. Zakon o radu FBiH čl. 166 and 166a govern temporary-work contracts with an employer, including with students. They do not mention youth cooperatives, so cooperative work is not clearly done "u skladu sa propisima o radu". If both articles apply, čl. 17 tač. g is the special rule for that group. Within this act, both statuses are met by registration (čl. 16, 18); only the contribution differs, and the special law sets it (čl. 126). For čl. 12 tač. e vs čl. 11 tač. j: different contracts, and čl. 10 st. 2 ranks them. |
| čl. 1–39 no. 7: public function, wage (čl. 11 tač. f) vs fee (čl. 12 tač. f) | dropped | Settled by the express ranking in čl. 10 st. 2: the employee ground comes first. |
| čl. 1–39 no. 8: two definitions of the farmer; "not insured on another ground" in čl. 12 tač. g, 13, 14 | dropped | čl. 10 st. 1 names the four categories, and čl. 11–14 define each one. Tač. d is a label ("u daljnjem tekstu"). Take a religious official who is also a registered farmer. čl. 13 and čl. 14 each require "not insured on another ground", so they exclude each other. But čl. 10 st. 2 picks one: the earlier point (tač. c) excludes the later (tač. d). That gives one meaning, so there is no definition_defect. |
| čl. 1–39 no. 9: no body named for workplaces outside the rulebook (čl. 33 st. 3) | dropped | čl. 33 st. 2 says the Ministry "utvrđuje" the workplaces with increased staž, after expert opinions. It is not limited to the rulebook. St. 3 adds who proposes the others and on what analysis. A body is named, so this is not a gap. |
| čl. 1–39 no. 10: revision deadline (čl. 35 st. 4–5) for rulebook and čl. 34 workplaces | dropped | St. 5 is an express consequence wherever its condition holds. Whether rulebook workplaces fall under it is a reading question. For workplaces set by another law (čl. 34), any clash would be with that law (law_vs_law, outside this slice), not within this act. |
| čl. 1–39 no. 11: čl. 27 st. 2 cites "čl. 10. i 11." | mechanical | Possibly meant čl. 11 only. |
| čl. 1–39 no. 12: voluntary insurance up to 65 (čl. 19, 20) | dropped | čl. 19 sets the window for joining, and čl. 20 excludes pensioners. Someone who reaches 65 without 15 years of staž osiguranja can no longer join. That is a policy outcome, not a collision. |
| čl. 1–39 no. 13: čl. 36 st. 2 "za penzije ostvarene po zakonu" (budget funding) | dropped | čl. 36 st. 2 is an unconditional funding duty. čl. 129 st. 1 tač. b is a funding duty "u skladu sa finansijskim mogućnostima". Full funding honours both. Since 6/26, the budget funds all rights (čl. 124 st. 1). The phrase is vague (mechanical at most). |
| čl. 40–71 no. 1: late request, čl. 67 st. 6 vs čl. 106 st. 2, 107 st. 2, 108 st. 3, 112 | dropped | Different rights. čl. 106–108 and 112 govern pensions. čl. 67 st. 6 governs the physical-disability allowance, which is not a pension (čl. 2 tač. f, i). No situation falls under both. čl. 121 st. 2 covers a renewed request after payment stopped, which is another situation. |
| čl. 40–71 no. 2: commuting injuries, čl. 49 st. 1 tač. b vs st. 2 tač. a | rejected (#5) | St. 2 lists causes. "kao i na redovnom putu" says where the cause of tač. a (intent or gross negligence) counts. A place is not a cause. On any reading, st. 2 is the act's own exclusion from st. 1, and a rule that only an exception empties is not a dead rule. |
| čl. 40–71 no. 3: burden of proof on the employer (čl. 49 st. 3) | dropped | čl. 8 st. 2 lets the act depart from ZUP. Where there is no employer, st. 3 has no addressee, which is not a conflict. Used as a doubt in #2. |
| čl. 40–71 no. 4: čl. 49 st. 1 tač. c cites čl. 17 tač. h | mechanical | Possibly a wrong reference. Weighing tač. c against st. 2 gave candidate #2. |
| čl. 40–71 no. 5: čl. 44 st. 4 (0,083333) vs st. 5 (0,083332) | mechanical | 0,083332 is 2 × 0,041666 (90/21), a rounding slip against 1/12. The gap is a millionth of a point per month. St. 5 is in any case the special rule for special-staž points. The reference to st. (3) in st. 6 is also mechanical. |
| čl. 40–71 no. 6: "najniži iznos penzije isplaćen u decembru 2024" (čl. 67 st. 4) vs čl. 81 | dropped | The base is a historical figure: the lowest pension paid in December 2024 under the čl. 81 then in force. That article began "(1) Najniži iznos penzije", so in 2024 the law knew one lowest amount. The graded amounts of today's čl. 81 st. 2 and 4 date from 6/26. Anyone re-proposing this lead must first read the 13/18 and 19/22 text of čl. 81, which is not in corpus. Reading the phrase as the smallest amount anyone was paid would make the base a small pro-rata pension, which čl. 82 st. 1 exempts from the minimum. That ignores the term of art. The same applies to čl. 74 st. 1 and čl. 81 st. 5 (leads of čl. 72–109). |
| čl. 40–71 no. 7: "bolesti uzrokovane radom" (čl. 67 st. 2) vs "profesionalna bolest" | mechanical | Terminology. čl. 50 defines profesionalna bolest as a disease caused by the work process, so the phrase reads as a paraphrase. A later session could argue the wider sense ("work-related disease"), but the act never uses it elsewhere. |
| čl. 40–71 no. 8: "utvrđuju se zakonom" with no law (čl. 67 st. 3) | dropped | A law not yet passed is a failure to implement. The method excludes it from `gap`. |
| čl. 40–71 no. 9: staž osiguranja 40 (čl. 62) vs penzijski staž 40 (čl. 63 st. 2) | dropped | Different situations: one cause vs mixed causes. St. 2 is an express cap on the mixed pension. Each year counts the same in the points (čl. 44 st. 2, 4). Weighing čl. 61–62 here gave candidate #1. |
| čl. 40–71 no. 10: čl. 66 "osiguranik iz člana 17" vs čl. 2 tač. c "osigurano lice" | mechanical | Terminology. čl. 18 also calls these persons osiguranik. |
| čl. 40–71 no. 11: čl. 59 "i" for "odnosno" | mechanical | Wording only. |
| čl. 40–71 no. 12: čl. 70 st. 8 "300 dana nakon" | mechanical | "Within 300 days" is presumably meant. It is not a dead rule, because a child can be born on that day. |
| čl. 40–71 no. 13: čl. 71 st. 8 adds nothing? | dropped | It adds something. A widower under 55 at his wife's death, with no children and no incapacity, never qualifies under st. 1–7 (st. 6 needs 55 at the death), but under st. 8 he qualifies at 60. It is not a dead rule. The lower age for widows (čl. 70 st. 9) is policy. Reading "izuzetno od uslova" as taking away the routes of st. 1 tač. b and c would be absurd: it adds a route. |
| čl. 40–71 no. 14: extramarital partner (čl. 69, 19/22) vs "supruga/supruge" in čl. 70–71 | mechanical | čl. 69 tač. a labels spouse and partner alike "udovica odnosno udovac", so čl. 70–71 reach the partner. Considered under amendment scope: 19/22 left the spouse wording in čl. 77, 91 and 122–123. Partners are treated differently there (for example, a widow under 50 who starts a new extramarital union keeps her pension), but that is a difference, not a collision. "stava (1)" against the unnumbered first paragraph is also mechanical. |
| čl. 40–71 no. 15: whom the condition in čl. 55 tač. c limits | dropped | Read as limiting tač. c only. čl. 52 st. 1 and čl. 53 give the other rights whatever the cause. Neither reading creates a collision. Weighing čl. 55–57 gave candidate #3. |
| čl. 40–71 no. 16: two age floors, čl. 42 st. 2 (45) vs čl. 144 (58) | dropped | Each provision lowers the čl. 40 age on its own route, with its own floor. Nothing says the two add up, and the insured uses whichever route he meets. No conduct is excluded. The floor question arises only if one assumes they add up, which the text does not say. |
| čl. 40–71 no. 17: čl. 48 st. 7 vs čl. 73 st. 7 (near-duplicate wording) | dropped | Two different terms. This is not one term defined twice, so it is not a definition_defect. |
| Own: čl. 61 vs čl. 62 (work-injury pension with under 15 years of staž osiguranja) | candidate (#1) | Both fix the staž for the computation, at 15 and at 40 years. Their classes overlap and neither contains the other, and there is no express clause. The strong purposive reading favouring 40 is written out as a doubt. |
| Own: čl. 49 st. 1 tač. c (19/22) vs st. 2 tač. c, d | candidate (#2) | Amendment scope: 19/22 added defence injuries from 1991–1995 but left the exclusions for third-party fault and force majeure untouched. |
| Own: čl. 57 st. 3 vs čl. 56 st. 3 (lower-wage compensation) | candidate (#3) | "Exactly the difference" vs "not below the lowest wage". Specialis cannot simply favour čl. 57, because that would leave čl. 56 st. 3 with no case at all. Severity is low, and three readings that remove the clash are written out. |
| Own: čl. 56 st. 3 vs čl. 57 st. 1, 2 (low earner's base below the lowest wage) | dropped | The floor must override something, or it governs nothing. For the waiting and retraining compensations, a floor on the computed amount is the only reading that gives st. 3 any effect, and it is sensible. This argument is used inside #3. |
| Own: čl. 58 st. 1 tač. b vs st. 2 (under 30: one year of staž osiguranja) | dropped | St. 2's conditions are those of st. 1 tač. b plus one year of staž osiguranja. As a grant it would add nothing, so it is the special rule for under-30s (lex specialis). |
| Own: čl. 48 st. 1, 3 vs st. 5 (farmers) | dropped | A farmer is compulsorily insured (čl. 10 st. 1 tač. d), so both definitions reach him. St. 5 is the special rule: invalidity means total incapacity for farming, from a non-work injury or illness. My guess is that this follows the old model in which farmers did not pay the work-injury contribution (not checked). A session weighing farmers' work injuries should read st. 5 with čl. 49 st. 1 tač. b. |
| Own: čl. 48 st. 6 (voluntarily insured) vs čl. 48 st. 3 and čl. 58 | dropped | I. kategorija is defined only for the compulsorily insured, and čl. 58 grants the pension only to I. kategorija. Literally, then, a voluntarily insured person found totally unable to earn gets no invalidity pension. This is not a gap: čl. 4 st. 2 gives an outcome. An a fortiori reading (total incapacity for earning is more than loss of working capacity) gives the pension. A drafting note at most. |
| Own: čl. 17 vs čl. 16, 18 (insured "dok se nalazi u … okolnostima" vs status by registration) | dropped | Status arises by law, and registration is the contributor's duty. This is the same two-step structure as for employees (čl. 10–11, 16). A missing registration breaches čl. 18; it does not create a collision. The contributions law (čl. 126) names the contributor. |
| Own: čl. 17 tač. a (rescue from disasters "prouzrokovane višom silom") vs čl. 49 st. 2 tač. d | dropped | Rescue injuries not caused by the disaster itself remain, such as falls and accidents. čl. 17 tač. a keeps cases, so this is a tension of purpose, not a collision. It is related to #2. |
| Own: čl. 68 (the deceased must have met the conditions for an invalidity pension) vs čl. 17 (insured against death from injury at work) | dropped | A person killed outright never had invalidity established. Read as the staž conditions (none for work injury, čl. 58 st. 1 tač. a), the family pension follows. A reading question. |
| Own: čl. 52–53 vs čl. 85 ("jedan od uslova" for an old-age pension) | dropped | čl. 85 is an express exclusion and decides the case. Its literal breadth is a reading issue. |
| Own: čl. 40 vs čl. 142–146; čl. 58 vs čl. 83, 89 st. 2, 107 | not weighed here | čl. 142–143 say "Izuzetno od člana 40", which settles that overlap. The reduction and bonus (čl. 145–146) and the start of the invalidity pension are leads of čl. 110–153 and čl. 72–109. I left them to those readers. |

### Mechanical slips (for the linter, not findings)

- čl. 2 tač. k (Policijski službenik, extended by 19/22) defines a term the act never uses.
- čl. 45 st. 2 takes "the period" from čl. 44 st. 5, which gives points for special staž.
- čl. 44 st. 6 refers to st. (3), which has no months or days.
- čl. 46 st. 8 gives an annual coefficient "per month" (0,041666) and "per day" (0,001388). That only makes sense as points; the result, a coefficient of 0.5, is the same either way.
- čl. 8 st. 1 and čl. 94 repeat each other.
- čl. 13 reads "lice koja".
- Other slips are noted in the table: čl. 27 st. 2, čl. 44 st. 4–5, čl. 49 st. 1 tač. c, čl. 59, čl. 69 st. 2 and čl. 70 st. 8.

### Quote check

Every quote was cut from `articles.jsonl` by script and checked with `check_quotes` from `scripts/check_findings.py`; all are verbatim. `check_finding` passes on each draft (run with a dummy id).

### Drafts

1. Invalidity pension after an injury at work with under 15 years of insurance: determined for 15 years of staž osiguranja (čl. 61) vs for 40 years (čl. 62). Candidate, duty_conflict, intra_act, medium.
2. Wartime defence injuries: deemed injuries at work (čl. 49 st. 1 tač. c, 19/22) vs no injury at work where caused solely by a third person or by force majeure (čl. 49 st. 2 tač. c and d). Candidate, duty_conflict, amendment, medium.
3. Compensation for a lower wage after redeployment: exactly the wage difference (čl. 57 st. 3) vs never less than the lowest wage of the general collective agreement (čl. 56 st. 3). Candidate, duty_conflict, intra_act, low.
4. Funeral costs: čl. 39 tač. c vs čl. 147 st. 1. Rejected.
5. Commuting injuries: čl. 49 st. 1 tač. b vs st. 2 tač. a. Rejected.

## Cluster B notes (MH-133): FBiH Zakon o penzijskom i invalidskom osiguranju (13/18 … 6/26), intra-act, čl. 72–153

Before the leads, I read the subject, definition and principle articles (čl. 1–8), the transitional and final articles
(čl. 140–153), and the meta.json notes on 90/21, 19/22, 47/24, 19/25 and 6/26 with the amendment record
(`scripts/corpus/amendments/fbih-…json`). I also read the articles of čl. 1–71 that my pairs rely on: čl. 12, 36, 40, 58, 59,
69–71. What they settle:
- Čl. 2 tač. g defines "najniža penzija" in the singular. Čl. 8 st. 2 makes ZUP subsidiary ("ako ovim zakonom nije drugačije
  određeno"). Čl. 132 st. 1 does the same for the law of obligations. So procedural and recovery rules of the act prevail over
  those laws and are not candidates against them.
- 6/26 applies from 1 January 2026 (its čl. 13), though it entered into force later. It wrote čl. 74, 78 (part), 79, 81, 82,
  114 st. 4, 124, 125 and 130 st. 3 and deleted čl. 80 and 130 st. 4–5.
- 47/24 deleted čl. 116 (suspension of payment to a pensioner who becomes insured) and inserted čl. 89 st. 2 (invalidity pension
  only to a beneficiary not in compulsory insurance). It wrote no such rule for old-age pensioners, so a working old-age pensioner
  now keeps his pension. Čl. 117 still offers to resume a suspended payment.
- The base text of čl. 81 before 6/26 (in the amendment record, `expect` "(1) Najniži iznos penzije"; the full 13/18 text is in the
  MH-129 copy of the register page) knew one "najniži iznos penzije" for old-age, survivor's and invalidity pensions. 19/22
  changed only its st. 3. So in December 2024 there was one lowest pension, which decides lead 6 below.
- Čl. 140–146 are transitional. Čl. 142 and 143 open with "Izuzetno od člana 40.", which settles them against čl. 40. 90/21
  rewrote čl. 144 without that opening.

### Leads weighed

| Lead | Verdict | Reason |
|---|---|---|
| 72–109 #1: čl. 82 st. 5 cites "člana 81. st. (2) i (3)" | mechanical | 6/26 wrote both articles. St. 5 surely means čl. 82 st. (2) i (3), as st. 6 does. Holders under čl. 82 st. 3 are not left without a start date: the general rule of čl. 112 covers them. A wrong reference, not a collision. |
| 72–109 #2: čl. 79 st. 4 refers to "člana 79." | mechanical | Self-reference. It plainly means st. 1. |
| 72–109 #3: čl. 78 st. 2 still points to čl. 79 st. 1 after 6/26 | dropped | The rule is workable. If the scope of gross wages changes, the yearly point adjustment uses the čl. 79 st. 1 mix for the last half-year. That is odd but not impossible, and st. 3 caps it at two years. No situation where no conduct honours both. |
| 72–109 #4: point indexed by wages (čl. 78 st. 1), pensions by a CPI/wage mix (čl. 79 st. 1) | dropped | Different objects (the general point for new pensions, the amounts of existing pensions). Both can be applied. |
| 72–109 #5: čl. 79 st. 6 (no adjustment in the year of acquisition) vs two adjustments a year (st. 1) | dropped | St. 6 is the narrower rule in the same article and settles it: a pension acquired in March gets no July adjustment. "Usklađene za sva pripadajuća povećanja na dan ostvarivanja prava" in čl. 74 st. 1 and 81 st. 3 and 5 adjusts base amounts, not individual pensions. |
| 72–109 #6: "najniža penzija iz decembra 2024" (čl. 74 st. 1, čl. 81 st. 5) ambiguous | dropped | In December 2024 the law in force (old čl. 81 st. 1–2) had one lowest amount for all pensions, and čl. 2 tač. g defines the term in the singular. The reference is to that historical figure, determinable from the insurer's data. Not a `definition_defect`. Reader A has the same point for čl. 67 st. 4. |
| 72–109 #7: lowest pension at 40+ years (čl. 81 st. 2 tač. f) vs guaranteed pension (st. 3) | dropped | Both are floors ("ne može biti niža od"; zajamčena "pripada" to a pension set below it). Paying the higher amount honours both. The two use different service concepts (penzijski staž and staž osiguranja), but that is design, not a collision. |
| 72–109 #8: čl. 107 st. 1 (from onset) vs st. 2 (from establishment); čl. 83 and 89 st. 2 | candidate (#1) | One timely request gives two start dates: onset (st. 1, and čl. 112 from the day conditions are met) or the day invalidity is established (st. 2). Čl. 83 is folded in: the witness uses the day after insurance ends. Čl. 89 st. 2 concerns a beneficiary who becomes insured, not the start date. Main doubt: "dan utvrđivanja" may mean the onset date as found. |
| 72–109 #9: deadlines from different events; čl. 108 st. 2 start vs conditions met | candidate (#2) | For a survivor of a pensioner who meets the conditions after the death (widow at 47 who turns 50, čl. 70 st. 6), čl. 108 st. 2 gives the pension from the month after death, and čl. 112 from the day the conditions are met. The ordinary case (conditions met at death) is settled by specialis with čl. 118 st. 2. Different trigger events in čl. 106 and 107 alone are design, not conflict. |
| 72–109 #10: household with grandchildren (čl. 74 st. 2) vs family member (čl. 69 tač. e) | dropped | One defines whose income counts in the support test, the other who may claim. A grandchild with a living parent can count in the household without being a claimant. Nothing collides. (Pair with čl. 69 is reader A's range; weighed because listed here.) |
| 72–109 #11: heading of POGLAVLJE VII | mechanical | Cosmetic. 6/26 did not retitle the chapter. |
| 72–109 #12: slips in čl. 79 st. 3, čl. 82 st. 2/3, čl. 93 | mechanical | None changes the meaning. |
| 110–153 #1: čl. 117 still resumes a payment čl. 116 used to suspend (deleted by 47/24) | mechanical | Stale amendment leftover with no colliding norm. A working old-age pensioner keeps his pension, and the recalculation option still works. Not a `dead_rule`: the resume option still has cases (payments suspended under old čl. 116 before 47/24 took effect). Čl. 83 does not suspend either: it fixes the moment of acquisition, and 47/24's separate čl. 89 st. 2 for invalidity would be pointless if čl. 83 already suspended. |
| 110–153 #2: čl. 114 st. 4 "Izuzetno od člana 125. stav (1)" | rejected (#4) | Read as a permission against čl. 130 st. 1 (operations through budget accounts), it is settled by specialis: payments abroad only, with "Izuzetno". The wrong reference is mechanical. |
| 110–153 #3: čl. 140 st. 2 and st. 3 share 31.07.1998 | candidate (#3) | A right acquired on 31.07.1998 falls in both ranges, with +10% and +5%. No specialis. Low severity. |
| 110–153 #4: čl. 150 st. 2 (deferral of čl. 130) vs 6/26 financing | rejected (#5) | "Najduže od dvije godine" is an outer limit that ran out in early 2020. 6/26 itself treats čl. 130 as applicable. |
| 110–153 #5: čl. 131 st. 1 "iz čl. 129. i 130." after 6/26 | dropped | The Federation can still provide the budgeted amounts (čl. 130 st. 3 financial plan, čl. 129) monthly by the 5th. That fits čl. 113 st. 1 (pensions paid in arrears for the previous month). A leftover phrase at most, and no situation where no conduct honours both. |
| 110–153 #6: čl. 144 double-counts special service; "ne više od 58" | dropped | Two favourable rules applying cumulatively is not a conflict (one may ask whether it was intended). "A ne više od 58 godina života" is best read as "not below 58". That is a drafting ambiguity, not a collision. The kept title "Izuzetna" is cosmetic. |
| 110–153 #7: reduction (čl. 145) and bonus (čl. 146) vs čl. 40 | dropped | Čl. 145 reduces only pensions under čl. 142/143. A person who meets both čl. 40 (40 years of staž osiguranja) and čl. 142 is granted on the basis he claims (čl. 111 logic). Retiring before 65 under čl. 40 carries no reduction, so no rule requires both. |
| 110–153 #8: three-month limitation (čl. 113 st. 2) vs arrears rules, čl. 136, čl. 132 st. 1 | dropped | Čl. 113 st. 2 bars matured unpaid instalments. Čl. 110 st. 1, 112 and 121 st. 2 fix from when a right runs, and čl. 136 bars the insurer's own claims. These are different objects. Čl. 132 st. 1 yields to the act ("ako ovim zakonom nije drugačije uređeno"). The pair čl. 5 st. 2 / čl. 113 st. 2 is reader A's: one concerns the right, the other matured payments. |
| 110–153 #9: čl. 139 tač. b "Ministarstvima" | mechanical | Plural slip. Čl. 137 st. 1 names one Ministry. |
| 110–153 #10: one fine range for employer and insured (čl. 138 st. 1) | dropped | No collision. An open-ended offence clause is a legality or proportionality question, and no defect kind fits. |
| 110–153 #11: čl. 110 st. 3 has no subject | mechanical | Read as the widow of čl. 70 st. 8. |
| 110–153 #12: čl. 124 st. 2 prints the same words twice | mechanical | Recorded in meta.json. |
| Own: čl. 106 st. 2 (late request, "i za tri mjeseca unazad ako su na taj dan ispunjeni uslovi") vs čl. 112 for a person who reaches 65 after insurance ends | dropped | "Ako su na taj dan ispunjeni uslovi" limits the arrears to days on which the conditions held, so the two give the same start. Unlike čl. 108 st. 2, which has no such clause (#2). |
| Own: čl. 108 st. 2 vs čl. 112 where the conditions are met at death (month after death vs day of death) | dropped | Settled by specialis, with čl. 118 st. 2 (the deceased's pension is paid for the whole month of death). Recorded inside #2. |
| Own: čl. 110 st. 3, čl. 82 st. 5, čl. 93 st. 1 (start dates) vs čl. 112 | dropped | Each is an express special start rule for its case and prevails over the general čl. 112. |
| Own: čl. 82 st. 1 excludes all of čl. 81, so the highest pension (st. 5, 6/26) does not cap proportional pensions or pensions of non-residents | dropped | Express exclusion that 6/26 wrote together with st. 5. It is a policy oddity (a pensioner abroad is uncapped), not a collision. |
| Own: čl. 81 st. 4 exception guarantees survivors of a lowest-pension old-age pensioner only "najniži iznos penzije koji je pripadao umrlom korisniku" (60–95%), sometimes below the 90% floor | dropped | An express exception ("izuzev"). It may disadvantage some survivors, but the act has no purpose provision to support an `inverted_rule`. |
| Own: čl. 145 reduction vs čl. 81 lowest pension | dropped | The rules apply in sequence. The reduced pension, if below the floor, is raised to the lowest pension (čl. 81 st. 1 "određena u manjem iznosu"). |
| Own: čl. 81 st. 5 cap vs čl. 140 st. 1 (pre-2018 rights kept "u dostignutom iznosu") | dropped | The cap is fixed "na dan ostvarivanja prava", so it applies to pensions acquired after 6/26 and not to rights already in payment. |
| Own: čl. 129 st. 1 "u skladu sa finansijskim mogućnostima" vs čl. 124 st. 1 (6/26, all funds from the budget) | dropped | Both concern the Federation's funding of the insurer, not the insurer's duty to pay beneficiaries, which stands either way. A leftover of the dual financing, with no situation where no conduct honours both. |
| Own: čl. 89 st. 2 (47/24) without the old čl. 116 exception for insured persons under čl. 12 tač. c–f | dropped | A policy change by the amendment, with no remaining norm relying on the exception. |

### Drafts (B.json)

1. candidate, duty_conflict, high: invalidity pension start, čl. 107 st. 1 / čl. 112 (with čl. 83) vs čl. 107 st. 2.
2. candidate, duty_conflict, medium: survivor's pension after a pensioner, čl. 108 st. 2 vs čl. 112 (witness under čl. 70 st. 6).
3. candidate, duty_conflict, low: čl. 140 st. 2 (+10% "do 31.07.1998.") vs st. 3 (+5% "od 31.07.1998.").
4. rejected, permission_conflict: čl. 114 st. 4 vs čl. 130 st. 1 (specialis; wrong reference to čl. 125 st. 1 is mechanical).
5. rejected, amendment: čl. 150 st. 2 vs čl. 124 st. 1 and čl. 130 st. 3 (the two-year limit expired in 2020).

## Cluster C notes (MH-133): RS Zakon o penzijskom i invalidskom osiguranju, intra-act pairs with at least one provision in čl. 1–79

Version read: the corpus text. It is 134/11 with 82/13, 96/13 (U-38/12), 103/15, 111/21, 15/22, 132/22, 43/23 (U-95/21) and
105/24 (U-76/23) applied by hand. It is not an official consolidated text. The amendment record
(scripts/corpus/amendments/rs-zakon-o-penzijskom-i-invalidskom-osiguranju.json) gives the old wording for partial edits only.
For the articles replaced whole, I read the old wording of čl. 19, 20, 39, 69, 87, 89, 93, 95 and 141 on the 134/11 gazette
page: the Ministry's copy in meta.json source_urls, downloaded to a scratch folder, since removed, and read with scripts/corpus/pdf_text.py.
That text is not in corpus/ and none of it is cited as a norm.

I read these articles first:
- čl. 1: the domain, compulsory and voluntary insurance and "prava i obaveze na osnovu tih osiguranja".
- čl. 9–21: who is insured.
- čl. 22–23: the definitions of staž. Penzijski staž is staž osiguranja plus poseban staž. Staž osiguranja is effective plus
  increased-duration service.
- čl. 40: the list of rights.
- čl. 172–185: the transitional and final provisions.

What the transitional articles settle:
- čl. 172 keeps rights acquired under the old rules.
- čl. 173 counts service under the old rules.
- čl. 174 lets pending proceedings finish under the old law.
- čl. 177 (to 2018) and čl. 178 (to 2024) have run out. Since 2025 čl. 41 and 42 apply alone. The schedules lead into the
  permanent rule without a gap, so no pair with čl. 41–42 is left there.
- čl. 182 keeps the old bylaws until new ones are adopted.
- čl. 184 repeals the 2000 law.

None of these articles takes a case out of the pairs below.

Two amendments shape the drafts:
- 111/21 widened čl. 69. The family pension after an insured person now also lies where he met only the old-age conditions.
  It used to require the invalidity-pension conditions. čl. 79 st. 1 was not touched (#1).
- 103/15 čl. 8 narrowed čl. 60 st. 1. The loss of capacity must arise before the age of čl. 41, whatever the service.

Other amendment edits checked for stale reliance found only mechanical slips: the 82/13 edits to čl. 14, 34, 85 and the
103/15 edits to čl. 11, 19, 20, 42, 45–47. The 15/22 edit to čl. 39 (renouncing special service is now allowed) leaves
nothing behind. Once the decision is annulled, čl. 38 no longer applies to the period, which is the edit's purpose.

### Leads weighed

| Lead | Verdict | Reason |
|---|---|---|
| čl. 1–43 #1 youth cooperative, čl. 11 tač. i vs čl. 17 tač. e | rejected (#5) | čl. 17 adds cover for a risk and limits no one's other insurance. Full cover under čl. 11 includes it. čl. 136 lets the person choose where status matters (čl. 68). The contribution owed is in a separate law, not in corpus/. |
| čl. 1–43 #2 farmer: "poljoprivrednog" (čl. 10) vs "komercijalnog" (čl. 14) | candidate (#2) | Two definitions of "osiguranik poljoprivrednik". Recorded as definition_defect (unsatisfiable), scope intra_act. The age and health conditions were already in čl. 14 in 134/11, and 82/13 widened the difference. Main doubt: čl. 10 read as an index of the categories that čl. 11–14 define. |
| čl. 1–43 #3 Brčko District, čl. 11 tač. b vs tač. v | dropped | The points of čl. 11 are alternatives, so tač. b alone makes the person insured. Registration in the Jedinstveni sistem is required of everyone anyway (čl. 16). An overlap, not a conflict. |
| čl. 1–43 #4 čl. 42 st. 1 (penzijski staž) vs st. 2 (staž osiguranja) | dropped | Two alternative routes to the same right. Each only grants it. Different counting is a policy choice, not a collision. |
| čl. 1–43 #5 čl. 43 lowers only the čl. 41 age | dropped | Silence on čl. 42. čl. 177–178 are expired and do not extend it. A gap by silence is not a candidate. |
| čl. 1–43 #6 "Ministarstva" in čl. 34 st. 5 | mechanical | The short form is defined later, in čl. 101 st. 3 tač. a ("Ministarstvo rada i boračko-invalidske zaštite (u daljem tekstu: Ministarstvo)"), not in čl. 169 as the lead says. A forward use of a term, not a conflict. |
| čl. 1–43 #7 čl. 16 "uplatilaca doprinosa" | mechanical | The gazette's slip, kept as printed. |
| čl. 1–43 #8 čl. 37 st. 1 tač. b "do demobilizacije" vs st. 4 cap 19. 6. 1996 | dropped | St. 4 caps st. 1 tač. b expressly. The article is consistent. |
| čl. 1–43 #9 čl. 19 upper age "iz člana 41." | dropped | Read as the age of 65. It is an entry condition. čl. 21 sets no end at 65, which is silence, not a conflict. |
| čl. 44–79 #1 čl. 45 st. 4 cites itself | mechanical | 103/15 čl. 5 renumbered the paragraphs. It means st. 3. |
| čl. 44–79 #2 čl. 46 st. 2 → čl. 45 st. 4 | mechanical | The same renumbering. It means st. 3, the numeric expression. Read literally (30 days = one month) the rule still works. |
| čl. 44–79 #3 čl. 47 renumbered | mechanical | No reference to čl. 47 st. N in the act, nor to čl. 45–47 in the four RS pension bylaws in corpus/ (grep). |
| čl. 44–79 #4 čl. 60 st. 2 vs čl. 56 st. 2 | rejected (#4) | Proposed as a dead rule. čl. 56 st. 1 states the right's condition, and st. 2 only limits when requalification is provided. čl. 89 and čl. 60 st. 2 make a coherent scheme. Uredba 71/23 čl. 15 st. 3 tač. 5 sets the finding "са преквалификацијом" with no age limit. |
| čl. 44–79 #5 čl. 77 names only čl. 76 st. 1 | dropped | čl. 77 says "bez obzira na godine života i na visinu prosječnog mjesečnog prihoda". That overrides the age in čl. 75 and the support test (čl. 70 tač. d, čl. 76), an express override. The narrow "izuzetno od" is a drafting slip. |
| čl. 44–79 #6 čl. 76 st. 1 "najniže penzije iz člana 85. stav 2." | dropped | St. 2 was a floor in 134/11 too. 82/13 changed only st. 3–4. The figure is the Government's amount for the general minimum under čl. 85 st. 4. An open figure, not a conflict, and no amendment left it stale. |
| čl. 44–79 #7 penzijski staž (čl. 45) vs staž osiguranja (čl. 62, 63, 65 st. 2) | dropped | Reconciled by the definitions. čl. 62 and 63 fix staž osiguranja, poseban staž is added (čl. 22), and čl. 45 st. 2 caps penzijski staž at 40. The pair čl. 62 vs čl. 63, found while weighing this lead, is candidate #3. |
| čl. 44–79 #8 čl. 49 st. 7 vs čl. 74 st. 7 | dropped | Two different terms, each defined once. Uredba čl. 15 st. 3 tač. 8–9 keeps them apart. čl. 74 st. 5 uses the bare "nesposobnost za privređivanje" without "potpuna", a terminology slip (note only). |
| čl. 44–79 #9 military-period dates (čl. 37, 52, 64, 77, 78) | dropped | čl. 52 and 64 reach the čl. 37 period through "lica iz člana 37" and "okolnosti oružanih sukoba". The end dates agree through čl. 37 st. 4. |
| čl. 44–79 #10 coefficient 1,3 in čl. 64 and čl. 79 st. 3 | dropped | Both are floors and compatible. "Poginuli borac" in čl. 79 st. 3 is not tied to čl. 37, an undefined term (note only). |
| čl. 44–79 #11 čl. 54 st. 2: insured persons without an employer | dropped | čl. 54 st. 1 with st. 2 and čl. 57–58 ("naknada plate", the employer's salary movement) reads as limited to insured persons who have an employer. The self-employed then simply have no such right, which is silence, not a gap. Who decides on these rights (čl. 122 vs 125–126) is lead 9 of čl. 80–133, another slice. |
| own: čl. 69 (111/21) vs čl. 79 st. 1, with čl. 60 st. 1 (103/15) | candidate (#1) | impossible_duty, scope amendment. Family pension after an insured person who died of illness after 65 without having retired: the right exists, but the only basis for the amount is an invalidity pension that cannot belong to him. |
| own: čl. 62 vs čl. 63 | candidate (#3) | Low severity. Injury at work with less than 15 years of service: 15 vs 40 years. The scopes overlap only in part, so formal specialis does not decide. Likely rejected on purpose and layout. |
| own: čl. 46 st. 3 (103/15, coefficient 1 without data after 1970) vs čl. 66, 67 and čl. 47 st. 6 | dropped | čl. 67 is strictly narrower (specialis). čl. 66 applies where data exist, so st. 3 does not. čl. 47 st. 6 covers missing years and st. 3 covers no data at all. |
| own: čl. 64 (at least 1,3) vs čl. 46 st. 3 (= 1) | dropped | The floor "ne može biti manji od" reads as overriding the computation. The witness, a fighter whose only service after 1970 falls in 1992–1993 (excluded by čl. 47 st. 1), is rare. |
| own: čl. 49 st. 5 (farmer's invalidity only from a non-work injury or illness) vs čl. 49 st. 1, 4 and čl. 60 st. 3, 63 | dropped | St. 5 is nested in st. 1 (specialis for farmers) and settles it. The result, no work-injury cover for farmers, is a policy point. |
| own: čl. 89 "jedan od uslova za … starosnu penziju" vs čl. 54 st. 1 | dropped | Read literally (15 years of service alone suffices), the exception would swallow čl. 54 and make the 58 limit of čl. 56 st. 2 almost idle. The usual reading is "meets the conditions by any route". An exception that removes cases is not a conflict. Ambiguity, note only. |
| own: čl. 17 persons and death (čl. 2, 69) | dropped | čl. 17 grants cover for invalidity. It does not exclude a family pension. |
| own: čl. 10 st. 2 (one basis of insurance) vs čl. 27 and 29 (staž from contracted fees "po svim osnovima") | dropped | Whether contributions on a second income count is decided by the contributions law (čl. 154), not in corpus/. |
| own: čl. 16 (status by registration) vs čl. 11 (status by employment) | dropped | They compose: who must be insured, and when the status starts. Late contributions are covered by čl. 156 st. 2–4. |
| own: čl. 42 st. 3 (police, any age) vs čl. 178 st. 1 | dropped | Both only grant. čl. 178 has expired. |
| own: čl. 36 st. 4–5 for jobs fixed under the old law | dropped | A temporal question, with no rule against it. |

Outside my slice, for the coordinator: čl. 80 (amount by the number of members) vs čl. 81 (spouse and divorced spouse share
the amount for one member). It is unclear what happens when children also have the right. Both articles are above čl. 79,
so the pair was not weighed here.

### Drafts (C.json)

1. candidate, impossible_duty, amendment, medium: family pension after an insured person who died past the old-age age.
   čl. 79 st. 1 bases the amount on an invalidity pension "koja bi mu pripadala", which čl. 60 st. 1 rules out. čl. 69
   (111/21) nevertheless grants the right.
2. candidate, definition_defect (unsatisfiable), intra_act, medium: "osiguranik poljoprivrednik" in čl. 10 st. 1 tač. g
   vs čl. 14 and its st. 2 (82/13). The effect shows in voluntary insurance (čl. 19).
3. candidate, duty_conflict, intra_act, low: invalidity pension after an injury at work with less than 15 years of
   service. 15 years (čl. 62) vs 40 years (čl. 63).
4. rejected, dead_rule: čl. 60 st. 2 "sa pravom na prekvalifikaciju" after 58 vs čl. 56 st. 2.
5. rejected, duty_conflict: youth cooperative, čl. 11 tač. i vs čl. 17 tač. e.

## Cluster D notes (MH-133): RS Zakon o penzijskom i invalidskom osiguranju, intra-act, čl. 80–185 (and amendment pairs)

Before the leads, I read the scope, definition and transitional articles: čl. 1–10 (scope, the four kinds of compulsory insured person, the order of bases in čl. 10 st. 2), čl. 11–15 and 40–41, 49, 54, 60, 69–72 and 79 where my pairs relied on them, and čl. 172–185 (transitional and final). I also read meta.json and the edit record `scripts/corpus/amendments/rs-zakon-o-penzijskom-i-invalidskom-osiguranju.json` for 82/13, 103/15, 111/21, 15/22, 132/22 and the three Constitutional Court decisions. U-38/12 struck the original čl. 141 st. 1, and 103/15 čl. 14 later replaced the whole article. U-95/21 struck čl. 95 and U-76/23 struck čl. 164 st. 4 and čl. 166. No article still refers to čl. 95, 164 st. 4 or 166. čl. 171 st. 1 tač. đ cites čl. 164 st. 1 and 165, which still stand. 103/15 shapes most of this slice. It moved financing into the budget (čl. 152, deleted čl. 157–159). It freed čl. 12–14 insured persons from the end-of-insurance condition for the old-age pension (čl. 87 st. 2, čl. 118 st. 2). It widened čl. 87 st. 1 from "starosnu i invalidsku penziju" to "penziju", replaced čl. 141 (a family pension is suspended while the beneficiary is insured), added čl. 112 st. 4 and inserted čl. 179a. The transitional schedules in čl. 177 (to 2018) and čl. 178 (to 2024) have run out, and they lead into čl. 41 and čl. 42 without a gap. čl. 172–176 deal only with rights and procedures that started before 2012, so none of them settles a current pair. For one witness I read the RS Zakon o radu čl. 176 tač. 1: employment ends on the day the employer receives formal notice of the loss of working capacity.

### Leads weighed

| Lead | Verdict | Reason |
|---|---|---|
| 80–133 #1: čl. 87 st. 2 / 118 st. 2 (103/15) vs čl. 131: no start day for čl. 12–14 insured who stay insured | candidate (#1, `gap`, amendment) | čl. 131 st. 1 counts the start day and the deadline only from the end of insurance. St. 2 applies only after that deadline has run. For a farmer or craftsman whose insurance continues, no provision gives a start day. čl. 137 st. 1 presupposes a start day and does not supply one. |
| 80–133 #2: čl. 87 st. 1 now covers every pension (family pensions; čl. 141; čl. 132) | candidate for the čl. 132 part (#2); dropped for the family part | Family pension: "prestanak osiguranja" can mean the deceased's insurance, which his death ended. Read as the claimant's own insurance, čl. 87 st. 1 and čl. 141 both lead to the same result: no payment while she is insured. So no conduct collides. Invalidity pension: čl. 87 st. 1 has named it since 2011. For an employee, čl. 132 st. 1–2 put the start day while he is still insured (Zakon o radu čl. 176 tač. 1). So the Fund must pay under čl. 132 and may not pay under čl. 87, unless čl. 87 is read as delaying only the payout (doubt written in #2). |
| 80–133 #3: invalidity pension gets no "three months back" | dropped | Each pension type has its own start rule (čl. 131, 132, 133). A deliberate difference between different rights is not a collision. |
| 80–133 #4: "taj dan" in čl. 131 st. 2 / 133 st. 3 | dropped | This is an ambiguity of reading. One provision, read either way, does not set two norms against each other. |
| 80–133 #5: "amount" references to čl. 85 now that it sets only floors (čl. 85 st. 1, 85a st. 1, 76 st. 1) | mechanical (not a conflict) | The amount is still fixed inside čl. 85, through the Government act of st. 4, so "utvrđenog ovim članom" still reads. čl. 85a has the Government set the amounts, which is consistent with st. 4. The floors of st. 2 and st. 3 apply together, so none conflicts with another. čl. 76 belongs to reader C. |
| 80–133 #6: no publication of the pension percentage after an extraordinary adjustment (čl. 84a st. 3) | dropped | This is silence, not a collision. The act states no domain that would make it a `gap`. |
| 80–133 #7: čl. 111 st. 3 official secret vs čl. 114 access to information | dropped | čl. 114 refers to the access-to-information and statistics rules, which have their own exemptions. It grants no permission to disclose. That act is not in corpus, so no collision can be shown from this text. |
| 80–133 #8: čl. 112 st. 1 "samo na lični zahtjev" vs st. 4 employer's request | rejected (#6) | St. 4 is the special rule for a different certificate (pension service, to the employer, for labour rights), and it sits in the same article. "Samo" limits when the Fund must issue the insured's own certificate. Lex specialis also settles čl. 111 st. 3, and with it čl. 171 st. 1 tač. v. |
| 80–133 #9: who decides on rights based on reduced working capacity (čl. 122, 125–126, 54 st. 2) | dropped | čl. 54 st. 2 names the employer. čl. 98 tač. g and čl. 124 give the capacity finding to the Fund's expert organs. čl. 169 st. 2 puts the employer's conduct under labour inspection, and čl. 170 st. 1 tač. b punishes failures. The outcome is assigned, so this is no `gap`. Whether the employer's decision has two instances is a labour-law matter, not read. |
| 80–133 #10: no organ adopts the Fund's financial plan | dropped | Since 103/15 the Fund is financed from the Republic budget (čl. 152 st. 1) under the budget rules. Deleting the plan was deliberate, and nothing collides. |
| 80–133 #11: approval bodies (čl. 102 st. 1 tač. b, d, g; čl. 104 tač. d; čl. 99 st. 2) | dropped | The provisions cover different acts, each with its own approving body. čl. 99 st. 2 says which acts organise the service, and čl. 104 tač. d says who adopts one of them. These are consistent. |
| 80–133 #12: "birani" in čl. 101 st. 5 vs "imenuje" | mechanical (not a conflict) | Wording only. |
| 134–185 ref: čl. 181 st. 2 → čl. 158 st. 3 (deleted by 103/15) | mechanical (not a conflict) | A stale reference, and its deadline expired in 2012. čl. 182 has no other case through it. |
| 134–185 ref: čl. 171 st. 1 tač. a → čl. 85 st. 4 (now a duty of the Government, 82/13) | mechanical (not a conflict) | A penal reference left behind by 82/13. The Fund cannot breach st. 4, so only the čl. 84 part bites. This is a stale cross-reference under the brief, not a dead_rule: tač. a still has the čl. 84 case. |
| 134–185 ref: čl. 144 → čl. 176 st. 2 (meant st. 1) | mechanical (not a conflict) | A wrong paragraph number. The same chain runs through čl. 146 st. 3 and 148 st. 2. |
| 134–185 ref: čl. 162 numbering | mechanical (not a conflict) | The first paragraph is unnumbered and "(2)" was added by 82/13. This is formal only. |
| 134–185 ref: čl. 170 st. 1 tač. v → čl. 156 st. 1 (employer vs payer) | dropped | The penal rule is narrower than the duty it enforces. That leaves a lacuna in punishment, not a collision. Possible double punishment under the contributions law cannot be checked here: no RS contributions law is in corpus. |
| 134–185: čl. 179 (90 days) vs čl. 179a (60 days) | rejected (#5) | Meeting the 60-day deadline honours both. Read as 103/15 wrote it, čl. 179a runs from 1 January 2016. Both deadlines have expired. |
| 134–185: čl. 139 st. 1 (pay in RS or BiH) vs čl. 140 st. 2 (life certificate if paid "van Republike") | dropped | The two norms bind different addressees and both can be honoured: the Fund pays in FBiH or Brčko, and the pensioner sends the certificate. Suspension under čl. 140 st. 3 is the special consequence and prevails over the general duty to pay in čl. 139. |
| 134–185: čl. 137 st. 1 "od dana priznavanja prava" vs čl. 131, 133, 135 st. 3, 156 st. 4 | dropped | "Dan priznavanja prava" reads as the day from which the decision recognises the right. Reading it as the decision date would empty čl. 131 st. 2 and 133 st. 3 ("za tři mjeseca unazad"). čl. 110 tač. b separates "datum ostvarivanja prava" from "datum početka isplate" for suspensions (čl. 140 st. 3, 141). |
| 134–185: čl. 138 (12 months back) vs čl. 131 st. 2 / 133 st. 3 (3 months back) | dropped | The situations differ: amounts already due but unpaid because of the beneficiary (čl. 138), and a late first request (čl. 131 st. 2, 133 st. 3). They cannot overlap. |
| 134–185: čl. 135 st. 3 (widow, čl. 71 st. 9, from the day of death) vs čl. 133 | candidate for late requests (#4); settled for timely ones | For a timely request, čl. 135 st. 3 is plainly the special rule against čl. 133 st. 1–2. For a late request, čl. 133 st. 3 is special too, and neither rule contains the other. |
| 134–185: čl. 150 vs čl. 151 (remarriage ages 50/60) | dropped | The provisions govern different persons and mirror čl. 71 and 72. Equal treatment is not an intra-act conflict. |
| 134–185: čl. 155 (higher rate) vs čl. 154 (rates by a separate law) | dropped | čl. 155 states a substantive rule that the separate law can carry out. Both can be honoured. Whether the RS contributions law follows it is a law_vs_law question, and that law is not in corpus. |
| 134–185: čl. 152 st. 2 / čl. 153 (budget vs Fund's use list) | dropped | Budget money allocated to the Fund is spent on the čl. 153 items. Nothing collides. |
| 134–185 annulled: čl. 141 (family pension suspended) vs čl. 142 (old-age or disability pensioner keeps the pension) | dropped | The two govern different pension types. A person entitled to both chooses one (čl. 136). |
| 134–185 annulled: čl. 164 st. 4 and čl. 166 struck; čl. 171 st. 1 tač. đ | dropped | tač. đ cites only čl. 164 st. 1 and 165, which stand. No reference to the annulled text remains. |
| 134–185 annulled: čl. 177 and 178 schedules ended | dropped | Spent transitional rules. The 2024 row of čl. 178 (59 years 8 months) leads into čl. 42 st. 1 (60). |
| own: čl. 133 st. 1 vs st. 2, deceased who was both pensioner and insured (čl. 142 st. 1, čl. 87 st. 2) | candidate (#3) | The death day under st. 1, the next month under st. 2. Neither paragraph is the special one. čl. 145 st. 2 suggests st. 2 by purpose (doubt written). |
| own: čl. 146 st. 3 / 148 st. 2 (re-application: from the request) vs čl. 131 and 133 | dropped | Lex specialis: re-application after a right ended is a subset of claims, and these rules expressly fix the start. |
| own: čl. 147 st. 3 (ends from the decision) vs čl. 161 tač. a (repay) | dropped | čl. 147 st. 3 fixes when the right ends. čl. 161 tač. a imposes repayment and does not forbid anything čl. 147 requires. |
| own: čl. 142 st. 1 (compulsory insurance only since 103/15) vs čl. 176 st. 1 (any insurance period) | dropped | The rules cover different groups of pensioners (rights recognised under this law vs before it). An asymmetry, not a collision. |
| own: čl. 87 st. 2 pensioner who stays insured vs čl. 142 st. 1 "stekne status osiguranika" | dropped | Whether "stekne" covers a status that continued is a question of reading. No two norms collide. |
| own: čl. 85a (Government sets amounts from the adjusted month's average) vs čl. 85 st. 2–3 (floors on the December average) | dropped | No witness: an upward extraordinary adjustment keeps the amounts above the floors. |
| own: čl. 116 st. 2 (request complete when foreign data arrive) vs čl. 131 st. 1 (filed within 3 months) | dropped | Filing and completeness are different events. Both can be met. |

For reader C or the coordinator, outside my pairs:
- čl. 89 "ispuni jedan od uslova za … starosnu penziju" could be read as 15 years of service alone, which would cut off reduced-capacity rights (čl. 54–58).
- čl. 79 st. 1 vs st. 2 (basis of the family pension) has the same both-insured-and-pensioner overlap as #3.
- čl. 7 st. 2 (amounts left without heirs belong to the Fund) sits against čl. 152 st. 2 (revenues belong to the budget), a weak pair.

### Drafts (D.json)

1. `gap`, amendment, medium: old-age pension start for čl. 12–14 insured who stay insured (čl. 87 st. 2, 118 st. 2 vs čl. 131 st. 1–2).
2. `duty_conflict`, intra_act, medium: invalidity pension while still employed (čl. 87 st. 1 vs čl. 132 st. 1–2; Zakon o radu čl. 176 tač. 1 for the witness). It has a quote_exceptions entry for čl. 87 st. 1 (unnumbered first paragraph).
3. `duty_conflict`, intra_act, low: family pension after a pensioner who was insured again at death (čl. 133 st. 1 vs st. 2).
4. `duty_conflict`, intra_act, low: posthumous-child widow with a late request (čl. 135 st. 3 vs čl. 133 st. 3).
5. rejected: čl. 179 vs čl. 179a deadlines.
6. rejected: čl. 112 st. 1 / čl. 111 st. 3 vs čl. 112 st. 4.

All quotes were taken from articles.jsonl by script. They pass `scripts/check_findings.py` check_quotes and check_finding, run on the drafts in memory without touching the repository.

## Cluster E notes (MH-133): RS pension bylaws vs RS Zakon o PIO (Правилник о Листи професионалних болести 84/18; Правилник о Листи тјелесних оштећења 84/18; Правилник о поступку утврђивања радних мјеста ... са увећаним трајањем 57/13, 45/14; Уредба о медицинском вјештачењу 71/23); state acts

Read first. All four bylaws in full. The law's čl. 1–11 (scope, insured persons), 22–39 (insurance periods, increased
duration, special periods), 40–75 (rights, invalidity, professional disease, injury at work), 114–145 (procedure,
review, payment), 160–171 (damages, supervision, penalties) and its transitional and final chapter XI, čl. 172–185. For
the doubts: Zakon o radu RS čl. 15, 79, 83, 89–92, 117, 131, 176 (corpus/rs/zakon-o-radu).

What they settle:
- Legal bases. Lista tjelesnih: Zakon čl. 32 st. 5. Lista profesionalnih bolesti: čl. 53 st. 2. Pravilnik o postupku:
  čl. 34 st. 8 (procedure of establishment and review, kinds of risk, documentation, conditions for authorised
  organisations; nothing on counting periods or on records). Uredba: čl. 124 st. 2 (assessment procedure, documentation,
  findings, forms, "postupak revizije i kontrole nalaza"); čl. 180 had ordered it within six months.
- The cited law articles (čl. 30–36, 53, 60, 116, 119, 124) are base text 134/11. The only amendment touching them is
  82/13 čl. 2, which changed cross-references in čl. 34 st. 6 and 8.
- Transitional articles, 2011. No article deals with jobs on which periods counted with increased duration under the
  earlier regulations. Čl. 173 keeps periods acquired under those regulations. Čl. 174 finishes pending procedures under
  the old rules. Čl. 181 orders the three ministerial bylaws within six months. Čl. 182 keeps the old bylaws until then
  "ako nisu u suprotnosti sa ovim zakonom". No review time limit is named for old jobs. This is the temporal question
  behind E#2: three readings are open, written out in its explanation. Under two of them the clash with čl. 36 st. 5 is
  direct. Under the third (a time limit under the pre-2012 rules, which are not in corpus) the clash is with čl. 30 st. 1
  and čl. 34 st. 1 for the months after 2011.
- Authorisation of 45/14 čl. 12a: counting past periods by an employer–Fund agreement at a later decision's degree is
  not procedure, risk, documentation or organisation conditions. So it has no visible basis in čl. 34 st. 8. Recorded
  inside E#2, not as a separate finding (it is not `competence` in the method's sense).
- The bylaws' own transitional articles. Both lists repeal their 116/12 predecessors, and the Uredba repeals 2/13.
  Uredba čl. 44 finishes started procedures under 2/13. None of this bears on the pairs.
- Both lists were amended by 103/25, whose text is not in corpus. By the Ministry's draft, it touches only the annex
  (not ingested) and the five-year renewal clause, so no pair here depends on it.

State acts (task check). There are 56 acts in corpus/state. Searching for penzij/invalidsk/пензиј/инвалидск finds no act
that regulates pension and disability insurance or binds the entity pension bodies. The hits:
- Zakon o radu u institucijama BiH čl. 104 st. 1: until state laws on pension and disability insurance are passed,
  entity and Brčko laws apply by the employee's residence. This is a renvoi to entity law, not a state rule on it.
- Same law čl. 45, 46: the "nadležna zdravstvena institucija za odlučivanje o pravima iz ... penziono-invalidskog
  osiguranja" assesses state employees. That refers to the entity body and gives it no duty. Čl. 55: injury benefits
  follow the pension regulations.
- Zakon o javnim nabavkama čl. 45: bidders prove paid pension contributions.
- Incidental words only: Izborni zakon (retirement age of CIK members), prinudna naplata indirektnih poreza (seizure of
  pensions), AML law (voluntary pension funds), VAT (disability organisations).
No entity_vs_state or cross_jurisdiction pair exists for this slice.

### Leads weighed (mh-131-pension.md, "RS pension and disability insurance bylaws (noticed in MH-132)")

| Lead | Verdict | Reason |
|---|---|---|
| 1. Pravilnik čl. 2 joins with 'и' the two grounds of Zakon čl. 31 st. 1 and st. 2 (and čl. 11 st. 1 vs Zakon čl. 36 st. 2) | **candidate** (E#1, high) | Read as written, the bylaw needs both grounds, and it has no separate route for the st. 2 kind (age-related decline). The law's čl. 30 st. 1 ('kao i') and čl. 31 make them alternatives. Witness: a st. 2 job without continuous harmful influence, or a st. 1 job without age-related decline. Main doubt, written out: the bylaw's 'и' could be read as closing a list of alternatives, as in its čl. 9. The parallel with the law's own cumulative 'i' in čl. 31 st. 1 favours the cumulative reading. |
| 2. Pravilnik čl. 12a (45/14) counts increased duration from the expiry of the review time limit vs Zakon čl. 36 st. 5 (counting stops) | **candidate** (E#2, medium) | Under čl. 12a st. 2 and 5, months after the expiry count at the new decision's degree, by agreement. Under čl. 36 st. 5, counting has stopped. Temporal question: see above. Under readings (a) and (b) the clash is direct. Under (c) it moves to čl. 30 st. 1 and čl. 34 st. 1. Čl. 34 st. 8 does not authorise the rule. Witness: old decision 1 July 2009, time limit expired 1 July 2014 (after 45/14 came into force on 11 June 2014), new decision 1 March 2016. |
| 3. Lista profesionalnih bolesti čl. 2 widens Zakon čl. 53 st. 1 | **rejected** (E#5) | Čl. 53 st. 2 delegates 'uslove pod kojima se smatraju profesionalnim'. Bylaw čl. 4 st. 1 tač. 1 still requires proof of the link between the disease and exposure at work. The missing words 'настале у току осигурања' leave no witness: a disease caused by exposure at work during insurance arose during insurance, and one without such exposure meets neither limb. Recorded because a later session would re-propose it. |
| 4. Pravilnik čl. 3 st. 2 employer duty to file vs Zakon čl. 34 st. 2 'može da podnese' (competence?) | **rejected** (E#6) | A duty to file sometimes is compatible with standing to file, so neither kind of conflict arises. Who must start the procedure is 'postupak utvrđivanja' (čl. 34 st. 8). No sanction attaches. Not `competence` in the method's sense, which is constitutional competence. |
| 5. Pravilnik čl. 4 st. 1, 3 'подносилац захтјева из члана 3. став 2.' | mechanical (not a conflict) | Read literally, čl. 4 names only the employer who files under the duty of čl. 3 st. 2. Where the inspector, union or worker files, čl. 3 st. 4 makes the employer obtain the documents. An employer who files voluntarily under st. 1 is not named, and a systematic reading covers him. The reference should cite čl. 3 as a whole. A drafting slip; no two norms collide. |
| 6. Lista tjelesnih oštećenja čl. 2, 3 (at least 30%) and čl. 1 vs Zakon čl. 32 st. 1 tač. a (at least 70%) | dropped | Čl. 3 shows the 30% is the floor for an individual impairment, and several individual impairments add up to the total (capped at 100%). The List gives the percentages, and the law sets the 70% threshold for the total. Čl. 1's 'на основу којих се стаж ... рачуна са увећаним трајањем, у складу са Законом' defers to the law's threshold. The annex is not ingested. |
| 7. Pravilnik čl. 10 (13–18 per 12 months) vs Zakon čl. 30 st. 2 (at most 50%) | dropped | 18/12 is exactly 150%, within the law. |
| 8. Uredba references into the law (čl. 15 st. 3 tač. 4–12); Uredba 'ревизија' (čl. 26–28) vs Zakon 'revizija' (čl. 128, 129) | dropped | Each reference was checked and is right (čl. 49 st. 2, 3, 5, 7; čl. 74 st. 7; čl. 55 st. 5; čl. 37 st. 1). The Uredba's review checks an expert finding before the decision, which Zakon čl. 124 st. 2 expressly authorises ('postupak revizije i kontrole nalaza'). The law's revizija is a second-instance check of first-instance decisions. They are two procedures with one name; their situations do not overlap. |
| 9. Uredba čl. 19 st. 2 and st. 6 (control examination within three years; request 60 days before the time limit expires) | dropped | Both run from the same anchor: st. 6 counts back from the expiry of 'рока из става 2', and st. 2 runs 'од дана утврђивања инвалидности'. The expert sets the date of the examination, at most three years. The law has no provision on control examinations; čl. 124 st. 2 covers 'kontrole nalaza'. No collision. Slip: st. 8 says the procedure was started 'у складу са ставом 1.' where st. 6 is meant (mechanical). |

### Pairs found in this reading

| Pair | Verdict | Reason |
|---|---|---|
| Uredba čl. 7 st. 2, 3 (employer may file a request to assess an employed worker's capacity) vs Zakon čl. 119 st. 1, 2 (invalidity procedure starts on the insured's request, or his legal representative's) | **candidate** (E#3, medium) | The Uredba makes the employer a 'подносилац захтјева' and binds the Fund to assess the worker. The law starts the invalidity procedure only on the insured's request. Doubts, written out: Uredba čl. 8 st. 1 tač. 4 treats employer requests as distinct from rights requests. Zakon o radu RS čl. 15 st. 1 tač. 5 obliges the worker to undergo a work-capacity assessment at the employer's request, which may be read as a statutory basis; then the question moves to law_vs_law. |
| Pravilnik čl. 15 st. 1 tač. д (sick leave from a work injury or professional disease kept in 'ефективно трајање') vs Zakon čl. 33 st. 1, 3 (only time effectively at work, plus annual and paid leave) | **candidate** (E#4, low) | RS labour law separates paid leave (ZR čl. 89–91) from temporary incapacity (ZR čl. 79 st. 3, 83 st. 2). The record would show twelve months of effective work where the law allows nine. Doubts: the article governs a record's content; 'plaćeno odsustvo' could be read broadly. |
| Pravilnik čl. 3 st. 3 (others file if the employer fails its duty) vs čl. 3 st. 1 and Zakon čl. 34 st. 2 (all four may file) | dropped | St. 3 names one case. It does not take away the general standing of st. 1, which repeats the law. |
| Pravilnik čl. 12 (review request until the čl. 36 st. 4 time limit) vs Zakon čl. 36 st. 4, 5 | dropped | Same rule. |
| Uredba čl. 32 st. 1 (Zavod za medicinu rada i sporta expertise) vs Lista profesionalnih bolesti čl. 4 st. 1 ('референтној установи медицине рада') | dropped | Consistent: the expertise confirms the disease under the List, and nothing requires two different bodies. |
| Uredba čl. 41–43 (extraordinary control of findings behind granted pensions) vs Zakon čl. 5 st. 2 (acquired rights cease only in cases set by law) | dropped | The control produces a new expert finding, not a decision on the right. Čl. 124 st. 2 authorises 'kontrole nalaza'. Any change of the right needs a decision under the law. |
| Uredba čl. 40 st. 3 (applicant bears expertise costs where he hid foreign insurance periods) | dropped | The law is silent on the costs of expertise; silence is not a conflict. |
| Uredba čl. 22 st. 2 (on appeal, only documents made before the first-instance assessment) vs the general administrative procedure (new facts on appeal; Zakon o PIO čl. 116 refers to it) | not weighed (outside the slice) | The pair is with the RS Zakon o opštem upravnom postupku, not with the Zakon o PIO. A possible lead for a sweep that reads that law. |

### Drafts (E.json)

1. E#1 candidate, high: Pravilnik o postupku čl. 2 (and čl. 11 st. 1) vs Zakon čl. 31 st. 1, 2: both grounds required against either ground.
2. E#2 candidate, medium: Pravilnik o postupku čl. 12a st. 1, 2 vs Zakon čl. 36 st. 4, 5: counting after the review time limit.
3. E#3 candidate, medium: Uredba čl. 7 st. 2, 3 vs Zakon čl. 119 st. 1, 2: employer starts a disability assessment.
4. E#4 candidate, low: Pravilnik o postupku čl. 15 st. 1 vs Zakon čl. 33 st. 1, 3: sick leave counted as effective work.
5. E#5 rejected: Lista profesionalnih bolesti čl. 2 vs Zakon čl. 53 st. 1 (lead 3).
6. E#6 rejected: Pravilnik o postupku čl. 3 st. 2 vs Zakon čl. 34 st. 2, 8 (lead 4).

All quotes were copied from articles.jsonl and checked with scripts/check_findings.py `check_quotes`. Cyrillic points
are cited by paragraph only ('čl. 15 st. 1', 'čl. 2'), because the article pattern accepts Latin point letters only.
