import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0163 (rejected): specialist-consultative care in occupational medicine and gynaecology in outpatient institutions (Odluka o osnovnom paketu čl. VII st. 5) vs 'other' specialties only in hospital institutions (čl. VII st. 7)

Odluka o utvrđivanju osnovnog paketa zdravstvenih prava (FBiH; Službene novine Federacije BiH 21/09, as published;
no amending act found). Formalized in MH-443.

čl. VII st. 1 lists the specialties of specialist-consultative care (internal medicine, neurology, psychiatry, …,
paediatrics, …, occupational medicine, surgery, gynaecology and obstetrics, ORL, ophthalmology, orthopaedics, urology,
…), st. 2 those of stomatology. Then:

* st. 5: 'Osigurane osobe ostvaruju pravo na zdravstvene usluge iz specijalističko-konsultativne zdravstvene zaštite,
  u pravilu, u okviru bolničkih zdravstvenih ustanova, osim djelatnosti pedijatrije, medicine rada, ginekologije i
  djelatnosti stomatologije, koje ostvaruju u okviru vanbolničkih zdravstvenih ustanova tipa zavoda i domova
  zdravlja.'
* st. 6: 'Pravo na zdravstvene usluge specijalističko-konsultativne djelatnosti iz interne medicine, pedijatrije, opće
  i abdominalne kirurgije, neurologije, ORL, oftalmologije, ortopedije i dermatologije, osigurane osobe ostvaruju u
  zdravstvenim ustanovama, u općini u kojoj imaju prebivalište.'
* st. 7: 'Pravo na zdravstvene usluge iz ostalih specijalističko-konsultativnih djelatnosti se mogu ostvariti samo u
  okviru bolničkih zdravstvenih ustanova.'

Two readings of 'ostalih'. Read as the specialties other than those of st. 6 alone (`Reading.otherThanSt6`), st. 7
forbids outside hospitals what st. 5 places in outpatient institutions for occupational medicine, gynaecology and
stomatology (`literal_collides`), and it does so for every case of those three: st. 5's exception would govern only
paediatrics, which st. 6 names anyway (`literal_empties_exception`), and stomatology would be a hospital service. Read
as the specialties other than those named in st. 5's exception and st. 6 (`Reading.otherThanNamed`), the paragraphs
never collide (`compatible`): st. 5 sets the rule and its exception, st. 6 the place for the specialties it lists,
and st. 7 makes the hospital rule strict ('samo') for the specialties neither paragraph names. St. 7 follows both
paragraphs, and 'ostalih' refers back to the specialties named before it; the first reading would leave st. 5's
exception without effect. The second reading is the act's, so the finding is rejected.

Modelling choices.
* Situation: the specialty of a specialist-consultative service. The specialties neither paragraph names are one
  constructor (`other`); the stomatology specialties of st. 2 are one (`stomatology`), as st. 5 names 'djelatnosti
  stomatologije' as a whole.
* Conduct: the kind of institution where the service is used: a hospital, or an outpatient institution 'tipa zavoda
  i domova zdravlja'. The two kinds are disjoint.
* St. 5's exception is written as a permission (the right is exercised there); written as a duty, the collision and
  the compatibility are the same.
-/

namespace BihLaw.Findings.Bih0163

/-- The specialty of a specialist-consultative service (čl. VII st. 1, 2). -/
inductive Specialty where
  | internalMedicine
  | paediatrics
  | generalAbdominalSurgery
  | neurology
  | orl
  | ophthalmology
  | orthopaedics
  | dermatology
  | occupationalMedicine
  | gynaecology
  | stomatology
  /-- Any specialty of st. 1 neither st. 5's exception nor st. 6 names (urology, psychiatry, …). -/
  | other
  deriving Repr, DecidableEq

/-- Where the service is used. -/
inductive Institution where
  | hospital
  /-- 'vanbolničke zdravstvene ustanove tipa zavoda i domova zdravlja'. -/
  | outpatient
  deriving Repr, DecidableEq

/-- The specialties of st. 5's exception: 'pedijatrije, medicine rada, ginekologije i djelatnosti stomatologije'. -/
def st5Exception : Specialty → Bool
  | .paediatrics | .occupationalMedicine | .gynaecology | .stomatology => true
  | _ => false

/-- The specialties of st. 6: 'interne medicine, pedijatrije, opće i abdominalne kirurgije, neurologije, ORL,
oftalmologije, ortopedije i dermatologije'. -/
def st6 : Specialty → Bool
  | .internalMedicine | .paediatrics | .generalAbdominalSurgery | .neurology | .orl | .ophthalmology
  | .orthopaedics | .dermatology => true
  | _ => false

/-- The readings of 'ostalih' in st. 7. -/
inductive Reading where
  /-- The specialties other than those of st. 6. -/
  | otherThanSt6
  /-- The specialties other than those named in st. 5's exception and in st. 6. -/
  | otherThanNamed
  deriving Repr, DecidableEq

/-- The specialties st. 7 covers on a reading. -/
def st7Covers : Reading → Specialty → Bool
  | .otherThanSt6, sp => !st6 sp
  | .otherThanNamed, sp => !st6 sp && !st5Exception sp

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Odluka o utvrđivanju osnovnog paketa zdravstvenih prava",
    gazette := "Službene novine Federacije BiH 21/09", article }

/-- čl. VII st. 5: "… u pravilu, u okviru bolničkih zdravstvenih ustanova, osim djelatnosti pedijatrije, medicine
rada, ginekologije i djelatnosti stomatologije, koje ostvaruju u okviru vanbolničkih zdravstvenih ustanova tipa
zavoda i domova zdravlja."

Conditions encoded: a service of paediatrics, occupational medicine, gynaecology or stomatology. Allows: using it in
an outpatient institution. -/
def st5Outpatient : Norm Specialty Institution :=
  { source := src "čl. VII st. 5"
    scope := fun sp => st5Exception sp = true
    deontic := .permission fun _ i => i = .outpatient }

/-- čl. VII st. 7: "Pravo na zdravstvene usluge iz ostalih specijalističko-konsultativnih djelatnosti se mogu
ostvariti samo u okviru bolničkih zdravstvenih ustanova."

Conditions encoded: a service of a specialty 'ostalih' covers on the reading. Compliant: used in a hospital. -/
def st7HospitalOnly (r : Reading) : Norm Specialty Institution :=
  { source := src "čl. VII st. 7"
    scope := fun sp => st7Covers r sp = true
    deontic := .duty fun _ i => i = .hospital }

/-- On the first reading the paragraphs collide on a gynaecological examination in a dom zdravlja. -/
theorem literal_collides : Collide st5Outpatient (st7HospitalOnly .otherThanSt6) .gynaecology :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, .outpatient, rfl,
    fun h => Institution.noConfusion h⟩

/-- On the first reading st. 5's exception collides with st. 7 in every case outside st. 6: of its four specialties
only paediatrics, which st. 6 names, would be left to it. -/
theorem literal_empties_exception (sp : Specialty) (h5 : st5Exception sp = true) (h6 : st6 sp = false) :
    Collide st5Outpatient (st7HospitalOnly .otherThanSt6) sp :=
  ⟨Norm.applies_of_no_exceptions rfl h5, Norm.applies_of_no_exceptions rfl (by simp [st7HospitalOnly, st7Covers, h6]),
    .outpatient, rfl, fun h => Institution.noConfusion h⟩

/-- On the act's reading the two paragraphs never collide. -/
theorem compatible (sp : Specialty) : ¬ Collide st5Outpatient (st7HospitalOnly .otherThanNamed) sp := by
  intro ⟨⟨h5, _⟩, ⟨h7, _⟩, _⟩
  simp only [st5Outpatient] at h5
  simp only [st7HospitalOnly, st7Covers, h5] at h7
  simp at h7

/-- So, on the act's reading, the paragraphs are in no genuine conflict in any situation. -/
theorem no_genuine (sp : Specialty) :
    ¬ GenuineConflictAt st5Outpatient (st7HospitalOnly .otherThanNamed) sp :=
  fun h => compatible sp h.1

end BihLaw.Findings.Bih0163
