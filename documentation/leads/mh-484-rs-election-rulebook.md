# Leads from the RS rulebook on election to academic titles (MH-484)

Noticed while ingesting and extracting the RS Правилник о условима за избор у научно-наставна, умјетничко-наставна,
наставна и сарадничка звања (Službeni glasnik Republike Srpske 69/23 with 53/24;
`corpus/rs/pravilnik-o-uslovima-za-izbor-u-naucno-nastavna-umjetnicko-nastavna-nastavna-i-saradnicka-zvanja`). "Law" is the
RS Zakon o visokom obrazovanju as it stands in `corpus/` (67/20 with 107/24). **Not checked as conflicts**: each needs the
reading of scope, definitions and transitional articles that the candidate stage does (`docs/method.md`). A recurring
question for all law-vs-bylaw leads below: the law calls čl. 81–85 'minimalni uslovi' and čl. 87 st. 1 gives the minister
the rulebook 'o uslovima za izbor', while the rulebook's čl. 3 requires the conditions of the law **and** of the rulebook. A
rulebook condition stricter than the law is then a narrowing the law may allow (minimum conditions); a rulebook condition
looser than the law permits what the law does not.

## The date for BIH-0327 (law čl. 138 st. 3)

Law čl. 138 st. 3: 'Odredbe ovog zakona koje se odnose na minimalne uslove za izbore u zvanja primjenjivaće se od dana
stupanja na snagu Pravilnika iz člana 87. ovog zakona.' The act lists of Službeni glasnik Republike Srpske 2020–2026 show
two rulebooks under čl. 87: the first, 2/22 (17. 1. 2022), and the one ingested, 69/23 (2. 8. 2023), whose čl. 40 repealed
2/22 on its entry into force (10. 8. 2023, reckoned from čl. 41, 'осмог дана од дана објављивања'; `meta.json` validity).

- Certain from texts in `corpus/`: the minimum conditions of čl. 81–85 apply **no later than 10. 8. 2023** (69/23 is a
  'Pravilnik iz člana 87.').
- Likely, not certain: they apply from **25. 1. 2022**, the eighth day after 2/22 was published, if 2/22's final article
  reads as the only copy found (a consolidation in the style of a commercial database on the site of the private University
  of Bijeljina, ubn.rs.ba: čl. 9 'ступа на снагу осмог дана од дана објављивања'). That copy is not an official source; 2/22
  is not in `corpus/` (corpus/sources/rs.md, MH-484). A gazette page or the Ministry's signed copy of 2/22 would settle it.
- The RS norms BIH-0327 cites (čl. 81 st. 1 tač. 2 and 3) were further changed by 107/24 (in force on the eighth day after
  12. 12. 2024): a dating of the finding needs both dates.
- Law čl. 147 tač. 4 required the rulebook within one year of the law's entry into force (the law 67/20 was published on
  10. 7. 2020); 2/22 came about six months late. A lateness, not a conflict.

## Rulebook vs law čl. 80–87 (law_vs_bylaw)

1. **Pravilnik čl. 37 st. 4 vs law čl. 80 st. 3.** The law: 'Prilikom izbora u zvanje uzimaju se u obzir samo rezultati
   ostvareni u posljednjih pet, odnosno šest godina …' (no exception). The rulebook: 'На цитираност се не примјењује члан 5.
   став 1. овог правилника' (its čl. 5 st. 1 repeats the law's window). If citations are 'rezultati', the rulebook lets the
   senate count citations older than the window, which the law forbids. The strongest lead here (permission vs
   prohibition, same addressee, no priority clause; *lex superior*: a bylaw cannot derogate from its law, so a conflict
   would be a defect of the bylaw, as `docs/method.md` treats law_vs_bylaw). Check whether citations of older works are a
   result 'ostvaren' in the window (the citation itself may be recent).
2. **Pravilnik čl. 5 st. 2 vs law čl. 80 st. 3.** 'Уколико се ради о првом избору кандидата у звање доцента, узеће се у обзир
   сви остварени резултати кандидата' — an exception to the five/six-year window that the law does not make. Read with law
   čl. 80 st. 3 'u zavisnosti od trajanja posljednjeg izbornog perioda': a first election has no last election period, so the
   law's window may not reach it (then no conflict).
3. **Pravilnik čl. 7 tač. 2, čl. 8 tač. 2, čl. 9 tač. 2, čl. 21 tač. 2 vs law čl. 81 st. 1 tač. 1–3 podt. 2 and čl. 84 st. 1
   tač. 2 podt. 2.** Since 107/24 (its čl. 20 for čl. 81, čl. 21 for čl. 84) the law counts papers 'objavljena u naučnim časopisima,
   zbornicima i drugim naučnim publikacijama sa recenzijom'; the rulebook (2023, not amended on this point by 53/24) counts
   only papers 'објављена у научним часописима и зборницима са рецензијом'. A paper in another peer-reviewed scientific
   publication counts under the law, not under the rulebook. A bylaw narrower than its later-amended law. Temporal: from
   107/24's entry into force.
4. **Pravilnik čl. 20 tač. 2 vs law čl. 84 st. 1 tač. 1 podt. 2 and 3 (lecturer at a college).** The law lists 'pokazane
   rezultate u nastavnom radu …' (podt. 2) and 'objavljena najmanje dva naučna rada …' (podt. 3) as two conditions, both
   required. The rulebook prints the two papers as sub-item '3.' under tač. 2 ('показане резултате у наставном раду кандидата,
   а доказом се сматра: 1. … или 2. …, 3. објављена најмање два научна рада …'): read as a third alternative proof of teaching
   results, it lets a candidate with no papers be elected, which the law does not allow. Probably a drafting slip; the
   norm `#cl-20` carries the doubt as a condition.
5. **Pravilnik čl. 23 tač. 3 vs law čl. 85 tač. 1 podt. 3 (lecturer of a college in the arts).** The law accepts a trial
   lecture, a positive evaluation by the institution or positive student surveys; the rulebook only a trial lecture or
   positive student surveys. Narrower (see the recurring question above). Compare also Pravilnik čl. 14 tač. 4 and čl. 15
   tač. 4 (positive student surveys only) with law čl. 82 tač. 2 podt. 4 and tač. 3 ('pokazane rezultate u nastavnom radu,
   odnosno ima pozitivnu ocjenu …').
6. **Pravilnik čl. 7 tač. 1 vs law čl. 81 st. 1 tač. 1 podt. 1.** The rulebook adds that the doctorate be 'стечено на
   акредитованој високошколској установи'. Narrower; check the recognition rules for foreign doctorates.
7. **Pravilnik čl. 9 tač. 3, čl. 37 st. 1 vs law čl. 81 st. 1 tač. 3 podt. 3.** The law: 'ima citiranost naučnih radova'; the
   rulebook: at least five heterocitations. A specification the law delegates (čl. 86, 87); not a conflict on its face.
8. **Pravilnik čl. 30 st. 1 tač. 4 (53/24: ESCI) and čl. 34 st. 2 tač. 2 (53/24) vs law čl. 86.** The law has the Savjet za
   visoko obrazovanje propose the categorisation criteria to the minister. Whether the Savjet proposed the 53/24 changes
   cannot be read from the texts (procedure, not provable here).
9. **Pravilnik čl. 8 tač. 6, čl. 9 tač. 7, čl. 27 vs law čl. 80 st. 2 and čl. 81 st. 1 tač. 2 podt. 6, tač. 3.** The law's three
   'elementi' of čl. 80 st. 2 and the rulebook's three 'допунски услови' match by title; the rulebook's lists (čl. 27) are
   longer than the law's examples ('i drugo', 'i slično'), so no conflict seen.
10. **Pravilnik čl. 37 st. 1** cites 'чланом 9. став 1. тачка 3)' of an article without numbered paragraphs (mechanical; the
    linter resolved it to the single paragraph).

## Entity vs state

The rulebook repeats the RS law's conditions (čl. 8 tač. 5, čl. 9 tač. 6: membership of a defence committee **or**
mentoring at the second **or** third cycle; čl. 8 tač. 6: one supplementary condition) that BIH-0327 compares with the state
Okvirni zakon o visokom obrazovanju čl. 28 st. 1. Since 10. 8. 2023 the same divergence stands in the bylaw too: a candidate
finding could cite the rulebook's čl. 8 and 9 next to the law's čl. 81, or the certify stage could note that the bylaw does
not cure it.

## Decisions (MH-488)

Read first: the rulebook's čl. 1–6 (scope, the titles, čl. 3 'испуњава услове прописане Законом … и овим правилником',
the window of čl. 5), its chapters II–IX and čl. 40–41; the law's čl. 1–3, 79–89 (titles, election periods of čl. 88 and
89), 138 and 147; 107/24 has no transitional article, so its wording of čl. 81 and 84 applies from 20. 12. 2024.

Two readings decide most leads:

- **A stricter rulebook condition is no conflict.** The law's čl. 81–85 are 'minimalni uslovi' and čl. 87 st. 1 gives the
  minister the conditions of election; a rulebook that asks more (narrower publications, a doctorate from an accredited
  institution, five heterocitations, fewer proofs of teaching) stays above the floor. Their 'može biti biran' is an
  eligibility floor, not a right to be elected; the same reading as MH-146 for the RS law against the framework law.
- **A looser rulebook condition permits nothing**, because rulebook čl. 3 requires the conditions of the law **and** of the
  rulebook: the law's condition still applies through it. A collision needs a rulebook rule that is not a condition but
  says how the law's conditions are evaluated against the law's own rule (leads 1 and 2).

| Lead | Decision | Reason |
|---|---|---|
| 1. čl. 37 st. 4 vs law čl. 80 st. 3 | **candidate BIH-0384** (`permission_conflict`) | The rulebook lets the senate count citations made before the five/six-year window; the law takes into account only results of the window, with no exception, and no delegation lets the rulebook make one. Witness: an associate professor elected in 2021 (six years) applies in 2027 with heterocitations from 2018–2020 only. Doubt: whether a citation is a 'rezultat ostvaren' of the candidate. |
| 2. čl. 5 st. 2 vs law čl. 80 st. 3 | **candidate BIH-0385** (`duty_conflict`) | 'узеће се у обзир сви остварени резултати' against 'uzimaju se u obzir samo rezultati … posljednjih pet, odnosno šest godina u zavisnosti od trajanja posljednjeg izbornog perioda'. A candidate with no earlier election, or an assistant (four years, law čl. 89 tač. 2), has no five/six-year period, so there the rulebook fills a silence; a senior assistant or lektor (five years, čl. 89 tač. 4 and 5) has one. Witness: a senior assistant elected in 2021 whose only international paper is from 2019. Doubt: whether čl. 80 st. 3 reaches a period in an associate title (st. 1 speaks of 'zvanje nastavnika'). |
| 3. čl. 7–9, 21 tač. 2 vs law čl. 81 and 84 st. 1 tač. 2 after 107/24 | dropped | Stricter: the rulebook does not count papers in 'drugim naučnim publikacijama'. Above the minimum (first reading). The same holds for law čl. 81 st. 2 (107/24: a chapter in an international monograph counts as a paper in an international journal), which the rulebook (čl. 31: a SCOPUS journal) does not repeat; the rulebook does not exclude it either. The rulebook is out of date with 107/24 and the Ministry may wish to align it; that is not a defect kind. Note: law čl. 84 st. 1 tač. 1 podt. 3 (lecturer) was not changed by 107/24 and still says 'časopisima i zbornicima', as the rulebook's čl. 20. |
| 4. čl. 20 tač. 2 sub-item 3 vs law čl. 84 st. 1 tač. 1 podt. 3 | dropped | Read as a third alternative proof of teaching results, the rulebook would not require the two papers, but its čl. 3 requires the law's conditions too, so a candidate without the papers still cannot be elected (second reading). A layout slip, no collision. |
| 5. čl. 23 tač. 3, čl. 14 tač. 4, čl. 15 tač. 4 vs law čl. 85 tač. 1 podt. 3, čl. 82 tač. 2 podt. 4, tač. 3 podt. 4 | dropped | Fewer accepted proofs: stricter, above the minimum. For čl. 82 the law's 'odnosno' may even mean 'that is', and then the texts agree. |
| 6. čl. 7 tač. 1 vs law čl. 81 st. 1 tač. 1 podt. 1 | dropped | Stricter (accredited institution). A recognised foreign doctorate is a question of the recognition rules, not in this comparison. |
| 7. čl. 9 tač. 3, čl. 37 st. 1 vs law čl. 81 st. 1 tač. 3 podt. 3 | dropped | A specification of 'citiranost' that is at most stricter. |
| 8. čl. 30 st. 1 tač. 4, čl. 34 st. 2 tač. 2 (53/24) vs law čl. 86 | dropped | Whether the Savjet proposed the criteria is procedure that the texts do not show. |
| 9. čl. 8 tač. 6, čl. 9 tač. 7, čl. 27 vs law čl. 80 st. 2, čl. 81 | dropped | The supplementary conditions match the law's three elements; the longer lists fill the law's 'i drugo', 'i slično'. |
| 10. čl. 37 st. 1 'чланом 9. став 1. тачка 3)' | dropped | Mechanical; the linter resolves it to the single paragraph. |

Also compared, nothing found: rulebook čl. 2 against law čl. 79 (same titles); čl. 5 st. 3 (re-election on the conditions
of a first election) against law čl. 88–89 (re-election allowed, conditions not fixed); čl. 6 against law čl. 87 st. 3 (the
institution's general act, 'u skladu sa' the law and the rulebook); čl. 10–19, 22, 24–26 against law čl. 81 st. 1 tač. 4–6,
čl. 83, 84 st. 2 and čl. 85 (the same words, or stricter); čl. 35 st. 3 (the senate decides on textbooks 'у складу са
Законом').

**BIH-0327** (entity vs state): the rulebook's čl. 8 tač. 5 and 6 and čl. 9 tač. 6 and 7 are not added to its `norms`. The
permission the framework forbids is the law's; the rulebook repeats it and, by its čl. 3, applies together with the law, so
citing it would change neither the witness nor the collision. A note says so in its explanation.
