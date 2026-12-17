# Leads from the List of medical devices (RS, MH-462)

MH-462 extracted norms from Prilog 1, the List of medical devices, of the RS Правилник о условима и поступку за
обезбјеђивање медицинских средстава (Službeni glasnik Republike Srpske 14/25, 20/25 (ispravka), 28/26;
`corpus/rs/pravilnik-o-uslovima-i-postupku-za-obezbjedjivanje-medicinskih-sredstava`, entry `Prilog 1`, the List as
28/26 čl. 1 replaced it). Each row's norm is `Prilog 1 tač. G.R` in the act's `norms.jsonl`.

These are leads for the health insurance certify batches: places where the List says what the articles do not, or
the reverse. They are not findings. Read each against `articles.jsonl` before you use it.

## Who proposes and who prescribes

1. **Dental devices (group 5; BIH-0154, rejected by MH-458 as settled by row 6050001, which weighed these rows).** Čl. 20 st. 2 says an 'овлашћени доктор медицине специјалиста
   одговарајуће гране медицине' prescribes dental devices. The List names these proposers:
   - 5.1.1 (complete acrylic dentures): 'Доктор стоматологије, Специјалиста протетике'. Its chosen-doctor column
     reads 'ДА (Доктор стоматологије)'. This is the only row where that column is filled in for a dentist.
   - 5.2.1–5.2.10 (orthodontic appliances): 'Специјалиста ортодонт'.
   - 5.3.1: 'Специјалиста оралне хирургије, специјалиста ортодонт, специјалиста максилофацијалне хирургије'.
   - 5.3.2 (fixed orthodontic appliance): a 'Конзилијум' of plastic surgery, paediatrics, ORL, maxillofacial surgery
     and orthodontics.
   - 5.4.1–5.4.2: maxillofacial surgery.
   - 5.4.3: 'Специјалиста протетике'.

   In every dental row the 'Доктор специјалиста' column is 'ДА'. Orthodontics, prosthodontics and oral surgery are
   specialties of dentistry. So the List supports reading čl. 20 st. 2 as a slip for a specialist doctor of
   dentistry, as čl. 33 st. 1 tač. 2 and čl. 6 st. 2 ('доктора медицине или доктора стоматологије') suggest.
   Maxillofacial surgery (5.3.1, 5.4.1–5.4.2) and the konzilijum (5.3.2) do fit 'доктор медицине'.
   MH-458 rejected BIH-0154 with this reading, as settled by lex specialis for row 6050001. Its explanation also weighs
   the rows naming dental specialists. Nothing remains open here.
2. **'Other' devices (group 7) and čl. 22 st. 2 (BIH-0155).** Čl. 22 st. 2 says the doctor in the family medicine
   team prescribes all 'other' devices, on a specialist's proposal. The List agrees for most of group 7: in 7.1, 7.2,
   7.4.1, 7.4.5–7.4.9, 7.5 and 7.6.1–7.6.7 only the column 'Изабр. др породичне мед./педијатар' is 'ДА'. That
   column heading also names the paediatrician, which bears on the rejected BIH-0155. But in these rows only the
   'Доктор специјалиста' column is 'ДА', not the chosen doctor's:
   - 7.3.1–7.3.9 (respiratory devices);
   - 7.4.2–7.4.4 (insulin pump catheter, reservoir, battery);
   - 7.4.10–7.4.11 (glucose sensors);
   - 7.6.8 (the epidermolysis bullosa set).

   Here a specialist prescribes, not the family doctor. This is a List against čl. 22 st. 2 lead (within the act,
   annex against article).
3. **Diabetes devices on prescription (čl. 46 st. 2).** Čl. 46 st. 2 names the chosen doctor 'у тиму породичне
   медицине' as the one who issues the prescription. In 7.4.5–7.4.9 the List's column is
   'Изабр. др породичне мед./педијатар' (the paediatrician too).
4. **First prescription of prostheses, orthoprostheses and some orthoses and aids.** For first prescriptions, most rows
   of 1.1, 1.2 and 1.3.1, six of 1.3.2 (orthoses), 1.5.6 and 1.6.5–1.6.6 name the proposer as 'стручни тим уговорне здравствене установе оспособљене за израду и апликацију ортопедских
   помагала'. For following prescriptions they name PMR or orthopaedic specialists, and some rows name only the team.
   Čl. 9 st. 4 and čl. 10 st. 2 say an 'овлашћени доктор медицине специјалиста' prescribes the kind of prosthesis.
   Čl. 33 st. 1 tač. 5 defines the stručni tim as 'три доктора медицине одговарајуће гране медицине', which is
   not tied to an institution qualified for orthopaedic aids. Probably compatible, but check before a
   competence candidate.
5. **6.4 (blood pressure device for blind persons).** Both prescribing columns are 'ДА': chosen doctor and doctor
   specialist. This is the only row in the List where both are filled in.

## Internal inconsistencies of the List

6. **The incontinence set (note under 7.2).** The note allows the set 'код медицинских средстава под редним бројем
   од 1 до 4'. Under 7.2, rows 1–4 are 6020055 (urine bag), 6020069 and 6020136 (urostomy bags) and 6020056
   (urinary condom). The set table printed in the same note lists 6020055, 6020056, 6020247 (single-use catheter)
   and 6020213 (diapers), which are rows 1, 4, 7 and 8. The note also has separate rules for adult diapers 'у
   оквиру сета'. A mechanical defect (`docs/method.md` "Mechanical errors": a wrong internal reference) or an open
   term.
7. **Article column.** Rows 7.2.1–7.2.9 (urogenital) cite 'Чл. 22, 23. и 24.', but čl. 23 is the gastrointestinal
   article. This may be on purpose: the last note under 7.2 gives urostomy users gastrointestinal discs and paste.
   Row 7.6.8 (epidermolysis bullosa set, 6020285) has an empty article cell, though čl. 28 st. 1 names the set.
   Low value.
8. **Rows without a code.** 7.4.5–7.4.9 (strips, lancets, urine strips, insulin applicator, pen needles) print no
   code. Čl. 35 asks for the device's code on the Nalog when a konzilijum proposes a device outside the List's
   indications or quantities. These items are issued on prescription (čl. 31 st. 3, čl. 46), not on a Nalog, so
   this is probably harmless.

## Commissions

9. **'По процјени комисије' (note under 1.6).** The note gives an insured person up to 26 in regular schooling a
   second wheelchair 'по процјени комисије'. The articles name the Комисија стручно-медицинских консултаната
   (čl. 41 st. 3), which assesses proposals that need a decision of the Fund. The note does not say which
   commission it means.

## Outcome (MH-469)

Each lead read against `articles.jsonl` (čl. 1–58 and the entry `Prilog 1`) and `norms.jsonl`:

1. Dropped: BIH-0154 (rejected in MH-458, `Bih0154.settled`) already weighs every dental row; no new finding.
2. Candidate **BIH-0257**: in 7.3.1–7.3.9, 7.4.2–7.4.4, 7.4.10–7.4.11 and 7.6.8 the List gives the prescription to the
   specialist, čl. 22 st. 2 to the family medicine doctor on a specialist's proposal (permission conflict within the act,
   the annex being part of the rulebook, čl. 6 st. 1). Čl. 25 st. 2, 26 st. 2 and 28 st. 2 ('прописују се и одобравају …
   у складу са … условима из Листе') and lex specialis (as for row 6050001 in BIH-0154) probably settle it; left to the
   certify batch to prove `Settled` or a genuine conflict.
3. Dropped: the paediatrician in the column heading is the reading MH-448 gave čl. 22 st. 2 in rejecting BIH-0155
   (the chosen primary-care doctor); čl. 46 st. 2 adds nothing new; no duplicate.
4. Dropped: in these rows the stručni tim is in the proposer column ('Медицинско средство предлаже', with 'Прво
   прописивање –' naming which prescription the proposal is for) and the prescribing column is 'Доктор специјалиста',
   as čl. 9 st. 4 and 10 st. 2 say; a team proposing and a specialist prescribing do not collide, and first fitting at
   the qualified institution is what čl. 9 st. 5 and 10 st. 3 provide.
5. Dropped: two permissions (chosen doctor and specialist, both within čl. 33 st. 1 tač. 1 and 3) never collide, and
   čl. 21 names no prescriber for typhlotechnical devices.
6. Dropped: 'под редним бројем од 1 до 4' reads as the numbers 1. to 4. of the set table printed in the same note
   (6020055, 6020056, 6020247, 6020213), the four items the set holds; read so, nothing is inconsistent. The reading of
   the List's rows 1–4 of 7.2 would put urostomy bags in an incontinence set and leave out the table's own catheter and
   diapers. Not a mechanical error either: the reference has a target on both readings.
7. Dropped: the article column only points to the articles; čl. 24 st. 1 itself takes discs, paste and belt from the
   gastrointestinal group (čl. 23), and an empty article cell in 7.6.8 creates and removes no rule.
8. Dropped: those items are issued on prescription (čl. 31 st. 3, čl. 46 st. 1–2), not on a Nalog, and get their codes
   in the Fund's information system (čl. 46 st. 3); čl. 35 (code on the Nalog) does not reach them.
9. Dropped: a second wheelchair is beyond the List's quantity ('Изузетно'), so the procedure is čl. 35 and čl. 43 st. 2,
   a decision on the proposal of the Комисија стручно-медицинских консултаната (čl. 41 st. 3); the note's 'комисије'
   names that commission, and nothing collides.
