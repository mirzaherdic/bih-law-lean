import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0158, cross-check (MH-431)

Second formalization, written without reading `BihLaw.Findings.Bih0158` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-obaveznom-zdravstvenom-osiguranju/` and
`corpus/rs/pravilnik-o-postupku-utvrdjivanja-privremene-sprijecenosti-za-rad/`.

**The law.** Zakon o obaveznom zdravstvenom osiguranju (Službeni glasnik Republike Srpske 93/22,
132/22, 67/26; čl. 74 was replaced whole by 67/26 čl. 33, in force on the eighth day after 21 July
2026; the corpus applies it):

* čl. 72 st. 1: temporary incapacity is absence for "bolest", "povreda van rada", "medicinsko
  ispitivanje", "njega oboljelog člana uže porodice", … and "bolest ili komplikacija u vezi sa
  održavanjem trudnoće" (tač. 9).
* čl. 74 st. 1: incapacity "u trajanju do 30 dana neprekidno utvrđuje doktor medicine u timu porodične
  medicine kod kojeg je lice registrovano".
* čl. 74 st. 4: "Izuzetno od stava 1. ovog člana, ukoliko je osiguraniku u prethodnih šest mjeseci
  izabrani doktor medicine u timu porodične medicine utvrdio privremenu spriječenost za rad u ukupnom
  trajanju od 45 dana ili duže po osnovu iste ili različite dijagnoze, prilikom ponovnog utvrđivanja
  privremene spriječenosti za rad, izabrani doktor medicine u timu porodične medicine osiguranika bez
  odlaganja upućuje prvostepenoj komisiji za ocjenu privremene spriječenosti za rad."
* čl. 74 st. 6: incapacity "za koju se ne vrši utvrđivanje u skladu sa st. 1. do 4. ovog člana" is
  absence during hospital treatment, as an escort of a hospitalised person (čl. 35 st. 3), and during
  approved continuous treatment of a child abroad: the law's only exception to st. 4.
* čl. 74 st. 7 tač. 2: the first-instance commission establishes incapacity "u slučaju iz st. 3. i 4.
  ovog člana".
* Where the law means to spare pregnancy it says so: čl. 80 ("osim u slučaju da je uzrok privremene
  spriječenosti za rad medicinsko stanje povezano sa trudnoćom") for the referral to the pension
  insurer. Čl. 74 has no such words; čl. 73 (care of a family member) caps the days but says nothing
  of čl. 74 st. 4; čl. 76 st. 1 lets pregnant women be assessed on documents, which changes how, not
  who.

**The bylaw.** Правилник о поступку утврђивања привремене спријечености за рад (Službeni glasnik
Republike Srpske 82/26), adopted by the Fund's Management Board under ZZO čl. 76 st. 5; in force on the
eighth day after 2 September 2026:

* čl. 2 st. 1: the chosen family-medicine doctor "код кога је осигураник Фонда регистрован … и коме
  је Фонд додијелио шифру" establishes incapacity "у трајању до 30 дана непрекидно".
* čl. 6 st. 2: the 45-day rule, worded as ZZO čl. 74 st. 4.
* čl. 6 st. 3: "Одредба из става 2. овог члана се не односи на осигуранике Фонда код којих је узрок
  привремене спријечености за рад медицинско стање повезано са трудноћом и осигуранике из члана 7. и
  члана 9. став 3. овог правилника."
* čl. 7 st. 1: care of a sick close family member, within caps per person per calendar year; st. 3:
  "Изабрани доктор медицине у тиму породичне медицине привремену спријеченост за рад осигураника Фонда
  због његе обољелог члана уже породице утврђује у складу са чланом 2. овог правилника."
* čl. 9 st. 3: hospital treatment, escort, continuous treatment of a child abroad (= ZZO čl. 74 st. 6).
* čl. 23: procedures begun before it entered into force are decided under the rulebook 15/26.

**The collision.** An insured woman whose chosen doctor established 50 days of incapacity (for any
diagnosis) in the previous six months; incapacity is now established again, for a complication of
pregnancy, for a period well under 30 days, in a procedure begun under 82/26, not in hospital. ZZO
čl. 74 st. 4 obliges the chosen doctor to refer her without delay to the first-instance commission
(which then decides, st. 7 tač. 2); the Pravilnik (čl. 6 st. 3 with čl. 2 st. 1) lets the doctor
establish it alone, without a referral. The same holds for the care of a sick family member (čl. 6
st. 3 with čl. 7 st. 3; `conflict_familyCare`). A bylaw against its law, neither yielding: genuine
(`conflict`); the law is applied (`law_prevails`).

**Readings.**

* Čl. 6 st. 3 does more than repeat the law: by taking these insured persons out of st. 2 it leaves
  them to čl. 2 st. 1 (for care, čl. 7 st. 3 says so expressly), so the doctor may establish the
  incapacity alone. It is formalized as that permission, with the conduct "refer" against "establish
  without referral".
* "медицинско стање повезано са трудноћом" (Pravilnik) and "bolest ili komplikacija u vezi sa
  održavanjem trudnoće" (ZZO čl. 72 st. 1 tač. 9) are read as one cause, `pregnancy`; the witness is a
  complication of pregnancy, which both words cover.
* "Izuzetno od stava 1." in st. 4 places the rule within st. 1's cases (incapacity up to 30 days
  established by the chosen doctor): encoded as `currentDays ≤ 30` in both norms.
* The count of 45 days is the days the chosen doctor established in the previous six months, of any
  diagnosis ("po osnovu iste ili različite dijagnoze"); one number, `priorDays`, in both norms.
* ZZO čl. 76 st. 5–6 delegate "postupak utvrđivanja"; no clause lets the rulebook depart from čl. 74
  st. 4, so no `yields`/`overrides`.
* The bylaw's čl. 9 st. 3 group is the law's own exception (st. 6); it is an `Exception` of the duty,
  and the permission does not cover it (there no one establishes anything, Pravilnik čl. 4 st. 2).
* The caps of čl. 7 st. 1 (ZZO čl. 73 st. 1) are a condition of the care permission (`careWithinCaps`).
* Added after the comparison with the first module (the blind version, commit "Blind cross-check
  modules", left it out): Pravilnik čl. 6 st. 1 (assessed fit, and within six days incapacity on the
  same diagnosis is needed again: the doctor refers) is an `Exception` of the permission, since čl. 6
  st. 3 lifts only st. 2. The witness is no such case, so the conflict is unchanged.
-/

namespace BihLaw.Findings.Bih0158CrossCheck

open BihLaw

/-- The cause of the incapacity now being established (ZZO čl. 72 st. 1). -/
inductive Cause where
  | illness
  | injuryOutsideWork
  | medicalExamination
  | familyCare
  | occupationalDisease
  | injuryAtWork
  | isolation
  | organDonation
  /-- "bolest ili komplikacija u vezi sa održavanjem trudnoće" (tač. 9); the Pravilnik's
  "медицинско стање повезано са трудноћом" -/
  | pregnancy
  deriving Repr, DecidableEq

/-- An insured person for whom the chosen doctor establishes incapacity (again). -/
structure Situation where
  /-- an insured person of the Fund (osiguranik) -/
  insured : Bool
  /-- incapacity is being established again ("prilikom ponovnog utvrđivanja") -/
  reestablishing : Bool
  /-- days of incapacity the chosen family-medicine doctor established in the previous six months,
  for the same or a different diagnosis -/
  priorDays : Nat
  cause : Cause
  /-- continuous days of the incapacity being established -/
  currentDays : Nat
  /-- hospital treatment, escort of a hospitalised person, or approved continuous treatment of a
  child abroad (ZZO čl. 74 st. 6; Pravilnik čl. 9 st. 3, čl. 4 st. 2) -/
  hospitalEscortOrChildAbroad : Bool
  /-- the Fund gave the chosen doctor a code for establishing incapacity (Pravilnik čl. 2 st. 1) -/
  doctorHasCode : Bool
  /-- for care of a family member: within the caps of the calendar year (Pravilnik čl. 7 st. 1, ZZO
  čl. 73 st. 1) -/
  careWithinCaps : Bool
  /-- the procedure was begun before the Pravilnik 82/26 entered into force (its čl. 23) -/
  begunBefore82_26 : Bool
  /-- assessed fit for work and, within the next six days, incapacity on the same diagnosis needed
  again (Pravilnik čl. 6 st. 1; ZZO čl. 74 st. 3) -/
  sixDayRelapse : Bool
  deriving Repr, DecidableEq

/-- What the chosen doctor does when establishing incapacity again. -/
inductive Conduct where
  | referToCommission
  | establishWithoutReferral
  deriving Repr, DecidableEq

def zzoSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања привремене спријечености за рад",
    gazette := "Službeni glasnik Republike Srpske 82/26", article }

/-- ZZO čl. 74 st. 6: incapacity "za koju se ne vrši utvrđivanje u skladu sa st. 1. do 4.". -/
def hospitalCases : Exception Situation :=
  { source := zzoSrc "čl. 74 st. 6",
    holds := fun s => s.hospitalEscortOrChildAbroad = true }

/-- Pravilnik čl. 23: procedures begun before it are decided under the rulebook 15/26. -/
def begunUnderOldRulebook : Exception Situation :=
  { source := pravSrc "čl. 23",
    holds := fun s => s.begunBefore82_26 = true }

/-- Pravilnik čl. 6 st. 1: "У случају да осигураник Фонда буде оцијењен као способан за рад …, а
изабрани доктор медицине … у наредних шест дана процијени да … постоји потреба за поновним утврђивањем
привремене спријечености за рад осигураника по истој дијагнози, осигураника без одлагања упућује
надлежној првостепеној комисији"; čl. 6 st. 3 does not lift it. -/
def sixDayRelapseCase : Exception Situation :=
  { source := pravSrc "čl. 6 st. 1",
    holds := fun s => s.sixDayRelapse = true }

/-- ZZO čl. 74 st. 4. Conditions: "osiguraniku", "u prethodnih šest mjeseci izabrani doktor medicine
… utvrdio privremenu spriječenost za rad u ukupnom trajanju od 45 dana ili duže po osnovu iste ili
različite dijagnoze", "prilikom ponovnog utvrđivanja"; "Izuzetno od stava 1." (incapacity up to 30
days, st. 1). Exception: st. 6. Duty: "osiguranika bez odlaganja upućuje prvostepenoj komisiji". -/
def mustRefer : Norm Situation Conduct :=
  { source := zzoSrc "čl. 74 st. 4",
    scope := fun s => s.insured = true ∧ s.reestablishing = true ∧ 45 ≤ s.priorDays ∧
      s.currentDays ≤ 30,
    exceptions := [hospitalCases],
    deontic := .duty fun _ c => c = .referToCommission }

/-- Pravilnik čl. 6 st. 3 with čl. 2 st. 1 and čl. 7 st. 3. Conditions: "осигураник Фонда", the
chosen doctor "коме је Фонд додијелио шифру", incapacity "у трајању до 30 дана непрекидно" (čl. 2
st. 1), and the cause "медицинско стање повезано са трудноћом" or care of a sick close family member
(čl. 7, within its caps). Exceptions: čl. 6 st. 1 (the six-day case), čl. 23. Permission: čl. 6 st. 2 "се не односи" on them, so the
chosen doctor establishes the incapacity under čl. 2 st. 1, without a referral. -/
def noReferralPregnancyOrCare : Norm Situation Conduct :=
  { source := pravSrc "čl. 6 st. 3; čl. 7 st. 3; čl. 2 st. 1",
    scope := fun s => s.insured = true ∧ s.doctorHasCode = true ∧ s.currentDays ≤ 30 ∧
      (s.cause = .pregnancy ∨ (s.cause = .familyCare ∧ s.careWithinCaps = true)),
    exceptions := [sixDayRelapseCase, begunUnderOldRulebook],
    deontic := .permission fun _ c => c = .establishWithoutReferral }

/-- The witness: an insured woman with 50 days established by her chosen doctor in the previous six
months, now incapacity established again for 10 days for a complication of pregnancy, outside
hospital, not a relapse within six days of an assessment as fit, by a doctor with a Fund code, in a
procedure begun under 82/26. -/
def witness : Situation :=
  { insured := true, reestablishing := true, priorDays := 50, cause := .pregnancy,
    currentDays := 10, hospitalEscortOrChildAbroad := false, doctorHasCode := true,
    careWithinCaps := false, begunBefore82_26 := false, sixDayRelapse := false }

theorem notHospital (s : Situation) (h : s.hospitalEscortOrChildAbroad = false) :
    ∀ e ∈ [hospitalCases], ¬ e.holds s := by
  intro e he
  simp only [List.mem_singleton] at he
  subst he
  show ¬ (s.hospitalEscortOrChildAbroad = true)
  rw [h]
  decide

theorem notOld (s : Situation) (h6 : s.sixDayRelapse = false) (h : s.begunBefore82_26 = false) :
    ∀ e ∈ [sixDayRelapseCase, begunUnderOldRulebook], ¬ e.holds s := by
  intro e he
  simp only [List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl
  · show ¬ (s.sixDayRelapse = true)
    rw [h6]
    decide
  · show ¬ (s.begunBefore82_26 = true)
    rw [h]
    decide

theorem collide : Collide noReferralPregnancyOrCare mustRefer witness :=
  ⟨⟨⟨rfl, rfl, by decide, Or.inl rfl⟩, notOld witness rfl rfl⟩,
    ⟨⟨rfl, rfl, by decide, by decide⟩, notHospital witness rfl⟩,
    .establishWithoutReferral, rfl, by decide⟩

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled noReferralPregnancyOrCare mustRefer ∧
    ¬ Settled mustRefer noReferralPregnancyOrCare :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails mustRefer noReferralPregnancyOrCare witness :=
  (superior_beats_posterior (a := mustRefer) (b := noReferralPregnancyOrCare) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- An insured woman whose chosen doctor established 50 days of incapacity in the previous six
months has incapacity established again, for 10 days, for a complication of pregnancy, outside
hospital, in a procedure begun under 82/26. ZZO čl. 74 st. 4 obliges the doctor to refer her to the
first-instance commission without delay; Pravilnik čl. 6 st. 3 (with čl. 2 st. 1) lets the doctor
establish it without a referral. -/
theorem conflict : GenuineConflict noReferralPregnancyOrCare mustRefer :=
  ⟨witness, collide, unsettled⟩

/-- The same for an insured person caring for a sick child within the caps of čl. 7 st. 1 (Pravilnik
čl. 6 st. 3 with čl. 7 st. 3). -/
theorem conflict_familyCare : GenuineConflict noReferralPregnancyOrCare mustRefer :=
  ⟨{ witness with cause := .familyCare, careWithinCaps := true },
    ⟨⟨⟨rfl, rfl, by decide, Or.inr ⟨rfl, rfl⟩⟩, notOld _ rfl rfl⟩,
      ⟨⟨rfl, rfl, by decide, by decide⟩, notHospital _ rfl⟩,
      .establishWithoutReferral, rfl, by decide⟩,
    unsettled⟩

/-- Control: below 45 prior days the law's duty does not govern, so there is no collision. -/
theorem no_collision_below_45 (s : Situation) (h : s.priorDays < 45) :
    ¬ Collide noReferralPregnancyOrCare mustRefer s := by
  intro hc
  have := hc.2.1.1.2.2.1
  omega

/-- Control: in hospital (ZZO čl. 74 st. 6) the law's duty is defeated, so there is no collision. -/
theorem no_collision_in_hospital (s : Situation) (h : s.hospitalEscortOrChildAbroad = true) :
    ¬ Collide noReferralPregnancyOrCare mustRefer s :=
  not_collide_of_defeated_right ⟨hospitalCases, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih0158CrossCheck
