# Other bars because of started criminal proceedings, against the FBiH ZKP čl. 19 (MH-2336)

Remainder of `mh-1947-bars-on-indictment.md` (its section "Located by the word search, not compared"). Every listed article was read whole.
The common question (is a bar a 'ograničenje određenih prava' in the sense of čl. 19?) is answered there: yes. The certify batch that takes it up first (MH-2333)
was not finished when this search was made. **If it answers no**, the bars fall together: all candidates below except BIH-3451 (taking of weapons an owner already
has) and BIH-3460 (removal of a notary in office).

**Batch 1 (MH-2432)**: BIH-3424, 3435, 3439, 3452, 3457, 3451 and 3460 proved once, on the common reading (yes, MH-2333). Shared parts for the civil service in `BihLaw/Findings/Bih3424.lean`.

- **'Ne vodi se krivični postupak'** names no stage, so čl. 19 can be read as giving the first day of the bar, and then nothing collides (`no_collision_if_zkp_sets_the_day`, usable for the other batches). Not taken, but open:
  BIH-3424, 3435, 3439, 3452. It is stronger against BIH-3451 ('u slučaju pokretanja', the words of čl. 19). BIH-3457 (confirmed indictment) and BIH-3460 (filed indictment) name the stage and are free of it.
- **K10**: if the least measure of two years limits the proceedings too, only heavier offences before the indictment is confirmed are left.
- **Notaries**: the entry into force (28. 9. 2002) counts, not the first day of application, so the law is the earlier one. As in BIH-3312, the later ZKP settles the pair if the times of čl. 19 are conditions.

**Cross-check of BIH-3451 and 3460 (MH-2515)**: both proved twice, both stay candidates. BIH-3451 for the reason of BIH-2682 and 3311: 'u slučaju pokretanja' names no day, so čl. 19 can give it
(`no_collision_if_completed` in `Bih3451CrossCheck.lean`). BIH-3460 for the reason of BIH-3312: if the second sentence of čl. 19 is a rule of its own, the later ZKP settles the pair (`settled_if_second_sentence_alone`).

## Candidates

| Id | Order | Provision | Who |
|---|---|---|---|
| BIH-3424 | USK | Zakon o državnoj službi čl. 35 st. 1 tač. g, čl. 76 st. 1 tač. g | civil servant, employee |
| BIH-3425 | USK | Zakon o osnovnom odgoju čl. 110 st. 1 tač. g, Zakon o predškolskom odgoju čl. 42 st. 1 tač. g | school and preschool staff |
| BIH-3426 | USK | Zakon o predškolskom odgoju čl. 13 st. 6, čl. 23 st. 2 | founder of a preschool institution or playroom |
| BIH-3427 | USK | Zakon o policijskim službenicima čl. 46 tač. f, čl. 75 st. 2 tač. c +, čl. 125 st. 4 tač. g | entry, promotion, police board |
| BIH-3428 | USK | Zakon o unutrašnjim poslovima čl. 30 st. 1 tač. g | independent board |
| BIH-3429 | USK | Zakon o oružju i municiji čl. 9 st. 2 tač. d | weapon approval |
| BIH-3430 | ZDK | Zakon o policijskim službenicima čl. 46 tač. g, čl. 75 st. 2 tač. c | entry, promotion |
| BIH-3431 | ZDK | Zakon o unutrašnjim poslovima čl. 26 tač. g, čl. 33 tač. f, čl. 56 st. 1 tač. g + | commissioner, independent board, complaints office |
| BIH-3432 | ZDK | Zakon o nabavljanju, držanju i nošenju oružja i municije čl. 8 st. 2 tač. c | weapon approval; an investigation is enough |
| BIH-3433 | KS | Zakon o unutrašnjim poslovima čl. 27 tač. g, čl. 64 st. 4 tač. g | independent board, complaints board |
| BIH-3434 | KS | Zakon o policijskim službenicima čl. 121 st. 4 tač. g | police board |
| BIH-3435 | K10 | Zakon o državnim službenicima i namještenicima čl. 35 st. 1 tač. h, čl. 89 st. 1 tač. h | civil servant, employee; scope of the bar open |
| BIH-3436 | K10 | Zakon o unutarnjim poslovima čl. 29 tač. h, čl. 59 tač. g | independent board, complaints office |
| BIH-3437 | K10 | Zakon o policijskim službenicima čl. 86 st. 2 tač. f | promotion |
| BIH-3438 | K10 | Zakon o oružju i streljivu čl. 9 st. 2 tač. d | weapon approval |
| BIH-3439 | Posavina | Zakon o državnim službenicima i namještenicima čl. 28 tač. g, čl. 64 tač. g | civil servant, employee |
| BIH-3440 | Posavina | Zakon o unutarnjim poslovima čl. 28 tač. h, čl. 57 tač. g | independent board, complaints office; confirmed indictment |
| BIH-3441 | Posavina | Zakon o policijskim službenicima čl. 57 tač. f, čl. 84 st. 1 tač. e | entry, promotion |
| BIH-3442 | Posavina | Zakon o oružju i streljivu čl. 11 st. 2 tač. c, d | weapon approval, listed offences |
| BIH-3443 | BPK | Закон о основном одгоју čl. 89 tač. a, Закон о средњем образовању čl. 136 tač. b | head of a school |
| BIH-3444 | BPK | Zakon o unutrašnjim poslovima čl. 26 tač. g, čl. 35 tač. f | independent board, commissioner |
| BIH-3445 | BPK | Zakon o policijskim službenicima čl. 86 st. 2 tač. c | promotion; weakest wording ('ili') |
| BIH-3446 | BPK | Закон о набављању, држању и ношењу оружја čl. 10 st. 4 tač. d | weapon approval; confirmed indictment |
| BIH-3447 | HNK | Zakon o policijskim službenicima čl. 46 tač. f, čl. 47, čl. 75 st. 2 tač. 3 | entry, promotion |
| BIH-3448 | HNK | Zakon o oružju i municiji čl. 10 st. 2 tač. c | weapon approval |
| BIH-3449 | SBK | Zakon o policijskim službenicima čl. 46 tač. f, čl. 75 st. 2 tač. c | entry, promotion |
| BIH-3450 | SBK | Zakon o nabavci, držanju i nošenju oružja čl. 11 st. 2 tač. d | weapon approval |
| BIH-3451 | SBK | the same law čl. 46 st. 3 | owner of a weapon: taken away until the proceedings end |
| BIH-3452 | TK | Закон о државној служби čl. 38 st. 1 tač. g | civil servant |
| BIH-3453 | TK | Закон о основном одгоју čl. 75a st. 1 tač. e, Закон о средњем образовању čl. 94a st. 1 tač. e | school staff, listed offences |
| BIH-3454 | TK | Zakon o unutarnjim poslovima čl. 25 st. 1 tač. f, čl. 33 tač. f | independent board, director |
| BIH-3455 | TK | Zakon o policijskim službenicima čl. 52 tač. f, čl. 53 st. 1 tač. b, čl. 81 st. 2 tač. 3 | entry, promotion |
| BIH-3456 | TK | Zakon o oružju i municiji čl. 10 st. 2 tač. d | weapon approval |
| BIH-3457 | ŽZH | Zakon o državnim službenicima čl. 28 tač. g | civil servant; confirmed indictment |
| BIH-3458 | ŽZH | Zakon o odgoju i obrazovanju u osnovnoj školi čl. 74 st. 2 tač. f, u srednjoj školi čl. 83 st. 2 tač. f | school staff; confirmed indictment |
| BIH-3459 | ŽZH | Zakon o policijskim službenicima čl. 75 st. 2 tač. 3 | promotion |
| BIH-3460 | FBiH | Zakon o notarima čl. 124 st. 2 | notary in office, intentional offence (`law_vs_law`) |

\+ Not in the list of MH-1947; found when the word search was repeated over all cantonal and federal acts.

**Police entry and promotion (MH-2434)**: BIH-3427, 3430, 3437, 3441, 3445, 3447, 3449, 3455 and 3459 proved once, on the reading of MH-2333. Shared parts in `BihLaw/Findings/Bih3427.lean`, with these decisions:

- **'Vodi računa da … ispunjava sve sljedeće kriterije' is binding**: no promotion without the recommendation (st. 1), 'uzima u obzir' for what is only weighed, and the acts call the criteria 'uvjete'. BIH-3459 rests on it alone.
- **'Ili' between the criteria asks for all of them** (USK, ZDK, BPK). As alternatives: in USK and BPK (BIH-3445 rests on it alone) the conflict stays, because the act orders the suspension once the indictment is
  confirmed, unless čl. 19 holds that back too (BIH-2146, 2147); in ZDK the promotion rule drops out.
- **No day named**: all but the entry rule of Posavina (BIH-3441, 'ili potvrđena optužnica') say only 'pokrenut' or 'ne vodi', so the reading that čl. 19 gives the first day stays open (`no_collision_if_zkp_sets_the_day`).
- **Police board of USK**: čl. 125b st. 4 tač. a orders the dismissal of a member who no longer meets a condition of čl. 125. Added to BIH-3427; it does not depend on whether čl. 19 covers rights still to be acquired.

**Cross-check (MH-2516)**: BIH-3441 certified for the entry rule only (čl. 57 tač. f names the confirmed indictment); its promotion rule, čl. 84 st. 1 tač. e, is taken out. BIH-3427, 3430, 3437 and 3445 are
proved twice on the literal reading and stay candidates: 'pokrenut' and 'ne vodi' name no day, so čl. 19 can be read as giving it (as BIH-3306). This holds for the dismissal from the USK police board too. The same
question decides BIH-3447, 3449, 3455 and 3459.

**Batch 4 (MH-2435)**: BIH-3428, 3431, 3433, 3434, 3436, 3440, 3444 and 3454 proved once; shared parts in `BihLaw/Findings/Bih3428.lean`.

- **A member already on a board is dismissed on the same condition** ('prestane ispunjavati bilo koji od uslova na osnovu kojih je imenovan'): USK čl. 34, ZDK čl. 32 and 59, KS čl. 31, K10 čl. 33 and 63, Posavina
  čl. 32 and 61, BPK čl. 30 and 58, TK čl. 29 and 60. Added to the findings: it takes away a post already held, so it does not depend on whether čl. 19 covers rights still to be acquired. Only the KS
  complaints board and police board (BIH-3434) have no such rule. Look for it in the other bars, as in the police boards of USK (BIH-3427).
- **The complaints boards of BPK (čl. 58 st. 2) and TK (čl. 59 st. 2)** take the condition over by reference: added.
- **Only Posavina (BIH-3440) names a stage** (the confirmed indictment). The others say 'ne vodi' or 'nije pokrenut' and no day, so the reading that čl. 19 gives the day
  (MH-2421, in `mh-1947-bars-on-indictment.md`) is open for them; it is proved as a control.

**Cross-check of batch 4 (MH-2518)**: BIH-3428, 3431, 3433, 3434 and 3436 are proved twice on the literal reading and stay candidates: 'ne vodi' names no day, so čl. 19 can be read as giving it (as BIH-3306).
The dismissal of a member only refers back to that condition and is open in the same way. BIH-3444 and 3454 have the same question.

Readings the certifying session has to take, said in each finding:

- **'Ili' between two conditions.** Weapons laws of USK, K10, HNK, TK ('nije osuđivan … ili da se … ne vodi'): both are asked for, because the next article of each law
  asks for proof that no proceedings run (USK čl. 10 st. 6, K10 čl. 10 st. 5, HNK čl. 11 st. 4, TK čl. 11 st. 6). Promotion in BPK (alone in BIH-3445), ZDK and USK: only
  the lead-in 'sve sljedeće kriterije' supports it.
- **'Vodi računa da … ispunjava sve sljedeće kriterije'** (promotion in USK, HNK, SBK, TK, ŽZH): binding, not a mere factor.
- **K10 civil service**: whether 'kazna od najmanje dvije godine' and the list of offences also limit the proceedings; compare BIH-2215.
- **Notaries**: in force before the ZKP, applied only after it (below).

**Schools and preschools (MH-2433)**: BIH-3425, 3426, 3443, 3453 and 3458 proved once, on the reading of MH-2333; what they share is in `BihLaw/Findings/Bih3425.lean`. BIH-3458 names the confirmed
indictment and is the strongest. The other four say only 'ne vodi se krivični postupak' and name no day, so čl. 19 can be read as giving it and nothing collides (`no_collision_if_zkp_sets_the_day`;
`mh-1947-bars-on-indictment.md`, "Cross-check of batch 1"). 'Ne vodi se' states a fact on the day of the decision, a little stronger than 'pokrenut'; the words do not decide. The later batches with these words need
the same control.

**Cross-check (MH-2513)**: BIH-3458 certified. BIH-3425, 3426, 3443 and 3453 proved twice, but they name only running proceedings and no stage, so čl. 19 may supply the first day: they stay candidates, as BIH-3306 does.

**Batch 5 (MH-2436, weapon approvals)**: BIH-3429, 3432, 3438, 3442, 3446, 3448, 3450 and 3456 proved once on the reading of MH-2333; shared parts in `BihLaw/Findings/Bih3429.lean`.

- **'Nije osuđivan … ili da se … ne vodi'** (USK, K10, HNK, TK) asks for both conditions: the article on proof has each established for every applicant, and as alternatives the point would admit
  a convicted person. The other reading is a control.
- **The act names a stage** in ZDK and Posavina (investigation) and BPK (confirmed indictment). USK, K10, HNK, SBK and TK say only 'ne vodi se': the reading that keeps BIH-3311 a candidate (čl. 19 gives the
  first day) is open there too and is proved as a control. In TK čl. 50 st. 2 takes the weapon 'odmah', which names the time.
- **Withdrawals added**, which stay on the narrow reading of čl. 19 (only rights already held): USK čl. 21, 48; ZDK čl. 23, 37; K10 čl. 21, 48; Posavina čl. 20; BPK čl. 25, 50; HNK čl. 21, 46; SBK čl. 22; TK čl. 22, 48, 50.
  Not claimed: Posavina čl. 42 (st. 2 weighs milder cases), SBK čl. 46 (BIH-3451).
- **Cross-check (MH-2521)**: BIH-3456 certified for TK čl. 50 st. 2 only ('odmah' names the time); its refusal and withdrawals (čl. 10, 22, 48) are taken out. BIH-3429, 3438, 3448 and 3450 are proved twice on the
  literal reading and stay candidates: 'ne vodi se' names no day, so čl. 19 can be read as giving it (`no_conflict_if_zkp_sets_the_day` in each cross-check module). The withdrawals only refer to that condition and share the doubt.

## Federal laws

The ZKP was published in 35/03 (28. 7. 2003) and is in force since 1. 8. 2003. A later federal law that ties a bar to the proceedings is later and more special: settled.

| Law | Published | Provision | Result |
|---|---|---|---|
| Zakon o notarima | 45/02 of 20. 9. 2002, in force 28. 9. 2002, applied after 18 months (čl. 135) | čl. 124 st. 2 | **earlier** special law: not settled, BIH-3460. Counted from its first day of application (March 2004) it would be later; doubt in the finding |
| Zakon o policijskim službenicima | 27/05 | čl. 46, 75 | later and special |
| Zakon o tržištu vrijednosnih papira | 85/08 | čl. 107 | later and special; also 'može' |
| Zakon o zaštiti od požara i vatrogastvu | 64/09 | čl. 105 | later and special |
| Zakon o deviznom poslovanju | 47/10 | čl. 39 | later and special |
| Zakon o ličnom imenu | 7/12 | čl. 14, 16 | later and special |
| Zakon o zaštiti prirode | 66/13 (čl. 158a inserted by 10/25) | čl. 158a | later and special |
| Zakon o unutrašnjim poslovima | 81/14 | čl. 49, 54 | later and special |
| Zakon o državljanstvu | 34/16 | čl. 8, 20 | later and special |
| Zakon o hraniteljstvu | 19/17 | čl. 18 | later and special |
| Zakon o bankama | 27/17 | čl. 51 | later and special |
| Zakon o Agenciji za bankarstvo | 75/17 | čl. 18, 28 | later and special; čl. 28 'mogu' |
| Zakon o računovodstvu i reviziji | 15/21 | čl. 58, 62, 120 | later and special |
| Zakon o zaštiti civilnih žrtava rata | 60/23 | čl. 13 | later and special |
| Zakon o advokaturi | 1/25 | čl. 47 | later and special; also asks that the attorney obstructs the disciplinary procedure |
| Zakon o jedinstvenim načelima … licima sa invaliditetom | 13/25 | čl. 22 | later and special |

## Dropped cantonal provisions

| Provision | Reason |
|---|---|
| SBK Zakon o zaštiti od požara i vatrogastvu čl. 105 st. 2 tač. c | repeats čl. 105 of the federal law 64/09, which itself governs the professional units of cantons and municipalities (st. 1) and is later and more special than the ZKP: federal law orders the same bar |
| HNK Zakon o policijskim službenicima čl. 127 st. 3 tač. 4, 5 | extraordinary award of ranks: only if the Government chooses to adopt a bylaw ('može donijeti'), a transitional rule; the ordinary promotion is in BIH-3447 |
| ŽZH čl. 74 st. 2 tač. h, čl. 83 st. 2 tač. h (filed indictment, offences against children) | no candidate of its own; said in BIH-3458 |

Also located by the repeated word search and not candidates: provisions on proof of a bar set elsewhere (K10 and FBiH decrees on admission to the public sector čl. 6),
taking of weapons on the circumstances of the case (KS čl. 53, BPK čl. 52), and the federal Zakon o pravima branilaca čl. 37 st. 2 (half of the benefit during
detention, which the ZKP leaves to its own rules).

## Finite cases and thresholds

**Unsupported**, for the reason given in MH-1592 and MH-1947: each pair joins two acts, nearly all of two legal orders, and a schedule takes one act. Compared by hand.
