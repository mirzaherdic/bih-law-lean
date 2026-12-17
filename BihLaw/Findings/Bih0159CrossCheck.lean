import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0159, cross-check (MH-457)

Second formalization, written without reading `BihLaw.Findings.Bih0159` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/rs/zakon-o-obaveznom-zdravstvenom-osiguranju/` (93/22 with 132/22 and 67/26, applied by
hand, MH-341) and `corpus/rs/pravilnik-o-postupku-utvrdjivanja-privremene-sprijecenosti-za-rad/`
(82/26).

**The provisions.** Zakon o obaveznom zdravstvenom osiguranju (Službeni glasnik Republike Srpske
93/22, 132/22, 67/26):

* čl. 76 st. 1 (as worded by 132/22 čl. 12, which struck "duže od 30 dana", so it covers every
  establishment of temporary incapacity, also the first 30 days): "Postojanje osnova i dužina
  privremene spriječenosti za rad utvrđuje se na osnovu pregleda osiguranika izvršenog od strane
  doktora medicine odgovarajuće grane specijalnosti u zdravstvenoj ustanovi iz člana 46. stav 1. ovog
  zakona i medicinskog nalaza doktora medicine odgovarajuće grane specijalnosti kojim se izjasnio da
  osiguranik nije sposoban za rad, a za osigurano lice koje je nepokretno ili teško pokretno,
  trudnice, kao i za osiguranike koji su oboljeli od zaraznih bolesti ili im je izrečena mjera
  obavezne izolacije … a koji se ne nalaze na liječenju u bolničkoj zdravstvenoj ustanovi
  utvrđivanje privremene spriječenosti za rad može se izvršiti na osnovu medicinske dokumentacije,
  bez prisustva osiguranika."
* čl. 46 st. 1: the health institutions with which the Fund concludes contracts.
* čl. 74 st. 6: absence during hospital treatment, as the companion of a hospitalised person
  (čl. 35 st. 3) or during the approved continuous treatment of a child abroad is incapacity "za koju
  se ne vrši utvrđivanje".
* čl. 74 st. 1: incapacity of up to 30 days is established by "doktor medicine u timu porodične
  medicine kod kojeg je lice registrovano" (competence; it says who decides, not on whose
  examination).
* čl. 76 st. 5: the Fund's Management Board, with the minister's consent, prescribes the procedure
  by a pravilnik. No clause of the law lets the pravilnik depart from st. 1.

Правилник о поступку утврђивања привремене спријечености за рад (Službeni glasnik Republike Srpske
82/26), adopted under ZZO čl. 76 st. 5 (preamble):

* čl. 5 st. 1: "Постојање основа и дужине привремене спријечености за рад утврђује се на основу
  прегледа и медицинског налаза изабраног доктора медицине у тиму породичне медицине или доктора
  медицине одговарајуће гране специјалности у здравственој установи са којом Фонд има закључен
  одговарајући уговор којим се изјаснио да осигураник Фонда није способан за рад."
* čl. 2 st. 1: incapacity of up to 30 days is established by "изабрани доктор медицине у тиму
  породичне медицине: доктор медицине специјалиста породичне медицине или доктор медицине или
  доктор медицине специјалиста друге гране медицине", with whom the insured is registered and to
  whom the Fund has assigned a code for establishing incapacity.
* čl. 4 st. 2: hospital treatment, companion, continuous treatment of a child: "не врши се оцјена".
* čl. 4 st. 3: the same categories as ZZO čl. 76 st. 1 (immobile, pregnant, infectious or isolated,
  not in hospital) may be assessed on medical documentation without being present.
* čl. 6 st. 1, 2: within six days of being found fit, or after 45 days or more in the previous six
  months, the chosen doctor refers the insured to the first-instance commission.
* čl. 25: in force on the eighth day after publication in 82/26 (2. 9. 2026), so 10. 9. 2026.

**The collision.** An insured person of the Fund, not in hospital and not in a category of čl. 76
st. 1's second clause, falls ill. The insured's chosen doctor in the family-medicine team, with whom
the insured is registered and who has the Fund's code, is a doctor of medicine without a specialisation
(the second category of Pravilnik čl. 2 st. 1). The doctor examines the insured in a contracted health
centre, gives a finding that the insured is unfit for work, and on that basis establishes ten days of incapacity. Pravilnik čl. 5
st. 1 allows the chosen doctor's own examination and finding as the basis; ZZO čl. 76 st. 1 requires
the examination and finding of a doctor of the appropriate branch of specialty, which a doctor without
any specialisation is not.

**Priority.** A law and its bylaw of the RS legal order; neither yields to the other. Genuine
(`unsettled_of_rank_ne`); the law is applied as the higher norm (`law_prevails`).

**Readings.**

* "doktor medicine odgovarajuće grane specijalnosti" is a specialist doctor whose branch suits the
  case. Which branch is appropriate is a medical determination; the duty below keeps only "a
  specialist of some branch". That weakens the duty (more conduct complies), so the conflict holds a
  fortiori, and no open term is needed: a doctor of medicine without specialisation belongs to no
  branch of specialty. Pravilnik čl. 2 st. 1 itself names "доктор медицине" apart from the two
  kinds of "доктор медицине специјалиста", as ZZO čl. 75 st. 5, 6 sets "doktor medicine
  specijalista" apart.
* The permission keeps only the first alternative of Pravilnik čl. 5 st. 1 (the chosen doctor's
  examination and finding); the second (a doctor of the appropriate specialty) is the law's own basis
  and cannot collide with it. Narrowing a permission only makes the conflict harder to prove.
* ZZO čl. 74 st. 1 gives a doctor of medicine in the family-medicine team the competence to establish
  incapacity of up to 30 days. Read with čl. 76 st. 1 it means that doctor decides on the basis of a
  specialist's examination and finding (the pravilnik itself, čl. 9 st. 7, has the chosen doctor record
  "налазе и мишљења доктора медицине одговарајуће специјалности"); it is not read as a permission to
  decide on one's own examination without specialisation, which would empty čl. 76 st. 1 for every
  case under 30 days, the cases 132/22 brought into it.
* The second clause of čl. 76 st. 1 and Pravilnik čl. 4 st. 3 (documentation without presence) are
  taken as exceptions to both norms: they replace the examination, so the witness lies outside them.
  ZZO čl. 74 st. 6 and Pravilnik čl. 4 st. 2 (no establishment at all) likewise. Pravilnik čl. 6 st. 1,
  2 (referral to the commission) are exceptions to the permission; čl. 6 st. 3's exemptions from st. 2
  are left out, which only widens that exception.
* Dates: the witness falls on or after 10. 9. 2026, when both texts govern (the law's last amendment,
  67/26, was in force from 29. 7. 2026 and did not change čl. 76 st. 1). `enacted` is 1. 1. 2023 for
  the law (132/22, which wrote the present wording of čl. 76 st. 1, in force that day, its čl. 19) and
  10. 9. 2026 for the pravilnik; posterior does not reach across ranks either way.
-/

namespace BihLaw.Findings.Bih0159CrossCheck

open BihLaw

/-- The three kinds of chosen doctor in the family-medicine team (Pravilnik čl. 2 st. 1). -/
inductive Qualification where
  /-- "доктор медицине специјалиста породичне медицине" -/
  | familyMedicineSpecialist
  /-- "доктор медицине", without a specialisation -/
  | doctorOfMedicine
  /-- "доктор медицине специјалиста друге гране медицине" -/
  | otherSpecialist
  deriving Repr, DecidableEq

/-- A case in which temporary incapacity for work of an insured person of the RS Fund is to be
established. -/
structure Situation where
  /-- the person is insured with the Fund (ZZO; Pravilnik čl. 1) -/
  insured : Bool
  /-- hospital treatment, companion of a hospitalised person or approved continuous treatment of a
  child abroad (ZZO čl. 74 st. 6; Pravilnik čl. 4 st. 2) -/
  hospitalCase : Bool
  /-- immobile or hardly mobile, pregnant, ill with an infectious disease or under compulsory
  isolation, and not in hospital (ZZO čl. 76 st. 1 second clause; Pravilnik čl. 4 st. 3) -/
  documentationCategory : Bool
  /-- days of continuous incapacity the establishment covers (Pravilnik čl. 2 st. 1: up to 30) -/
  durationDays : Nat
  /-- the insured is registered with the chosen doctor (Pravilnik čl. 2 st. 1) -/
  registered : Bool
  /-- the Fund has assigned the chosen doctor a code for establishing incapacity (čl. 2 st. 1) -/
  fundCode : Bool
  /-- the chosen doctor's qualification (čl. 2 st. 1) -/
  chosenDoctor : Qualification
  /-- found fit within the previous six days and re-established for the same diagnosis (čl. 6 st. 1) -/
  reassessmentWithinSixDays : Bool
  /-- days of incapacity the chosen doctor established in the previous six months (čl. 6 st. 2) -/
  priorDaysSixMonths : Nat
  deriving Repr, DecidableEq

/-- The basis on which incapacity is established: whose examination and finding. -/
structure Conduct where
  /-- the examination and finding are the chosen doctor's -/
  byChosenDoctor : Bool
  /-- the qualification of the doctor who examined and gave the finding -/
  examiner : Qualification
  /-- the examination took place in a health institution under contract with the Fund (ZZO čl. 76
  st. 1 with čl. 46 st. 1; Pravilnik čl. 5 st. 1) -/
  contractedInstitution : Bool
  /-- the finding declares the insured unfit for work -/
  findingUnfit : Bool
  deriving Repr, DecidableEq

def zzoSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку утврђивања привремене спријечености за рад",
    gazette := "Službeni glasnik Republike Srpske 82/26", article }

/-- ZZO čl. 74 st. 6: incapacity "za koju se ne vrši utvrđivanje". -/
def zzoHospital : Exception Situation :=
  { source := zzoSrc "čl. 74 st. 6", holds := fun s => s.hospitalCase = true }

/-- ZZO čl. 76 st. 1 second clause: "može se izvršiti na osnovu medicinske dokumentacije, bez
prisustva osiguranika". -/
def zzoDocumentation : Exception Situation :=
  { source := zzoSrc "čl. 76 st. 1", holds := fun s => s.documentationCategory = true }

/-- ZZO čl. 76 st. 1: "Postojanje osnova i dužina privremene spriječenosti za rad utvrđuje se na
osnovu pregleda osiguranika izvršenog od strane doktora medicine odgovarajuće grane specijalnosti u
zdravstvenoj ustanovi iz člana 46. stav 1. ovog zakona i medicinskog nalaza doktora medicine
odgovarajuće grane specijalnosti kojim se izjasnio da osiguranik nije sposoban za rad". Conditions:
an insured person whose incapacity is established (any duration since 132/22). Duty: the basis is an
examination and an unfit finding by a specialist (the branch's appropriateness left out, which only
weakens the duty), in a contracted institution. Exceptions: čl. 74 st. 6, čl. 76 st. 1 second clause. -/
def specialistBasis : Norm Situation Conduct :=
  { source := zzoSrc "čl. 76 st. 1",
    enacted := 20230101,
    scope := fun s => s.insured = true,
    exceptions := [zzoHospital, zzoDocumentation],
    deontic := .duty fun _ c =>
      c.examiner ≠ .doctorOfMedicine ∧ c.contractedInstitution = true ∧ c.findingUnfit = true }

/-- Pravilnik čl. 4 st. 2: "не врши се оцјена". -/
def pravHospital : Exception Situation :=
  { source := pravSrc "čl. 4 st. 2", holds := fun s => s.hospitalCase = true }

/-- Pravilnik čl. 4 st. 3: "може се извршити на основу медицинске документације, без присуства
осигураника". -/
def pravDocumentation : Exception Situation :=
  { source := pravSrc "čl. 4 st. 3", holds := fun s => s.documentationCategory = true }

/-- Pravilnik čl. 6 st. 1: referral to the first-instance commission after being found fit. -/
def pravReassessment : Exception Situation :=
  { source := pravSrc "čl. 6 st. 1", holds := fun s => s.reassessmentWithinSixDays = true }

/-- Pravilnik čl. 6 st. 2: referral after 45 days or more in the previous six months (its st. 3
exemptions left out, which only widens this exception). -/
def pravFortyFive : Exception Situation :=
  { source := pravSrc "čl. 6 st. 2", holds := fun s => 45 ≤ s.priorDaysSixMonths }

/-- Pravilnik čl. 5 st. 1 with čl. 2 st. 1: "утврђује се на основу прегледа и медицинског налаза
изабраног доктора медицине у тиму породичне медицине … у здравственој установи са којом Фонд има
закључен одговарајући уговор којим се изјаснио да осигураник Фонда није способан за рад"; the chosen
doctor is "доктор медицине специјалиста породичне медицине или доктор медицине или доктор медицине
специјалиста друге гране медицине", with whom the insured is registered and who has the Fund's code,
for incapacity "у трајању до 30 дана непрекидно". Conditions: an insured person, up to 30 days,
registered, code assigned. Allows: the chosen doctor's own examination and unfit finding in a
contracted institution. Exceptions: čl. 4 st. 2, 3, čl. 6 st. 1, 2. -/
def chosenDoctorBasis : Norm Situation Conduct :=
  { source := pravSrc "čl. 5 st. 1, čl. 2 st. 1",
    enacted := 20260910,
    scope := fun s => s.insured = true ∧ s.durationDays ≤ 30 ∧ s.registered = true ∧
      s.fundCode = true,
    exceptions := [pravHospital, pravDocumentation, pravReassessment, pravFortyFive],
    deontic := .permission fun s c =>
      c.byChosenDoctor = true ∧ c.examiner = s.chosenDoctor ∧ c.contractedInstitution = true ∧
        c.findingUnfit = true }

/-- The witness: an insured person, not in hospital and in no documentation category, whose chosen
doctor is a doctor of medicine without specialisation; ten days, no earlier incapacity. -/
def witness : Situation :=
  { insured := true, hospitalCase := false, documentationCategory := false, durationDays := 10,
    registered := true, fundCode := true, chosenDoctor := .doctorOfMedicine,
    reassessmentWithinSixDays := false, priorDaysSixMonths := 0 }

/-- The chosen doctor's own examination and unfit finding in a contracted health centre. -/
def ownExamination : Conduct :=
  { byChosenDoctor := true, examiner := .doctorOfMedicine, contractedInstitution := true,
    findingUnfit := true }

theorem collide : Collide chosenDoctorBasis specialistBasis witness := by
  refine ⟨⟨⟨rfl, by decide, rfl, rfl⟩, ?_⟩, ⟨rfl, ?_⟩, ownExamination, ?_, ?_⟩
  · intro e he
    simp only [chosenDoctorBasis, List.mem_cons, List.mem_nil_iff, or_false] at he
    rcases he with rfl | rfl | rfl | rfl <;>
      simp [pravHospital, pravDocumentation, pravReassessment, pravFortyFive, witness]
  · intro e he
    simp only [specialistBasis, List.mem_cons, List.mem_nil_iff, or_false] at he
    rcases he with rfl | rfl <;> simp [zzoHospital, zzoDocumentation, witness]
  · exact ⟨rfl, rfl, rfl, rfl⟩
  · intro h
    exact h.1 rfl

theorem unsettled :
    ¬ Settled chosenDoctorBasis specialistBasis ∧ ¬ Settled specialistBasis chosenDoctorBasis :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is applied where they collide: it is the higher norm of one legal order. -/
theorem law_prevails : Prevails specialistBasis chosenDoctorBasis witness :=
  (superior_beats_posterior (a := specialistBasis) (b := chosenDoctorBasis) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- An insured person of the RS Fund, not in hospital and in no category that may be assessed on
documentation, is examined by the chosen family-medicine doctor, a doctor of medicine without a
specialisation, in a contracted health centre; on that doctor's own finding of unfitness the doctor
establishes ten days of incapacity. Pravilnik čl. 5 st. 1 with čl. 2 st. 1 allows that basis; ZZO čl. 76 st. 1
requires the examination and finding of a doctor of the appropriate branch of specialty,
and this doctor is a specialist of no branch. Bylaw against its law: no reconciling rule decides it. -/
theorem conflict : GenuineConflict chosenDoctorBasis specialistBasis :=
  ⟨witness, collide, unsettled⟩

end BihLaw.Findings.Bih0159CrossCheck
