import BihLaw.Defeasible

/-!
# BIH-2018 (rejected): the employer does the risk assessment (FBiH Zakon o zaštiti na radu čl. 23 st. 4, 33 st. 2) vs a licensed organisation makes the risk assessment act (Pravila o procjeni rizika 23/21 čl. 5, 7, 8)

Formalized in MH-1441. "ZZNR": Zakon o zaštiti na radu, Službene novine Federacije BiH 79/20, in force 7. 11. 2020. "Rules": Pravila o procjeni rizika, 23/21,
issued under ZZNR čl. 23 st. 4, published 24. 3. 2021, in force the next day (čl. 21).

* ZZNR čl. 23 st. 4: 'Poslodavac vrši procjenu rizika na osnovu pravila koja donosi federalni ministar …'
* ZZNR čl. 33 st. 2: without professional staff the employer engages an authorised organisation.
* ZZNR čl. 64 st. 1 tač. d: the minister licenses organisations for 'procjenu rizika na mjestima rada i radne okoline iz člana 23. ovog zakona'.
* Rules čl. 4 st. 1: 'Poslodavac vrši procjenu rizika …' Čl. 5: 'Akt o procjeni rizika može izraditi ovlaštena organizacija koja ima dozvolu …' Čl. 7
  tač. a, 8 tač. e: the act holds the date of the employer's request to the organisation and its name.

**Why there is no conflict.** The rules are read as strictly as they can be: only a licensed organisation makes the act. Even so, what the law gives in čl. 23
st. 4 (and 22 tač. b) is a **duty**, to have the risks assessed, on the basis of the minister's rules. An employer that engages a licensed organisation meets it;
the rules themselves put the two side by side (čl. 4 st. 1, 5). It also meets čl. 33 st. 2. So one conduct honours everything in every case (`all_met`).

**No permission in the law.** The candidate needs a right to do the assessment without an organisation. No provision gives one. Čl. 33 st. 2 orders engagement where
staff is missing and is silent where it is not. Where the law lets the employer do a licensed task with its own staff it says so: training, čl. 49 st. 2 ('poslodavac
može obaviti ako ima zaposlena lica …'). For risk assessment there is no such clause.

**The weight of čl. 64 st. 1 tač. d.** It counts the very assessment of čl. 23 among the 'stručni poslovi' for which organisations are licensed. Čl. 3 st. 1 tač. i
defines them by it, and čl. 35 st. 1 tač. a gives the safety worker only a part ('učešće') in making the act. That does not by itself forbid the employer to do
it, but it shows the rules choose a way the law provides for.

**Readings not taken.** Were čl. 23 st. 4 also a permission to assess with one's own staff, it would be one 'na osnovu pravila', within the rules, and still nothing
would collide (`no_conflict_if_permission_under_rules`). Only an unconditional right to do so would (`conflict_if_unconditional_right`), and the text has none.
-/

namespace BihLaw.Findings.Bih2018

open BihLaw

structure Employer where
  /-- has professional staff able to assess the risks -/
  professionalStaff : Bool
  deriving Repr

/-- How the risk assessment act comes about. -/
inductive Assessment where
  | notMade
  /-- by the employer's own staff, no organisation engaged -/
  | ownStaff
  /-- by a licensed organisation the employer engaged -/
  | licensedOrganisation
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu",
    gazette := "Službene novine Federacije BiH 79/20", article }

/-- ZZNR čl. 23 st. 4 with čl. 22 tač. b: every employer. Compliant: the assessment is made. -/
def assess : Norm Employer Assessment :=
  { source := law "čl. 23 st. 4"
    enacted := 20201107
    scope := fun _ => True
    deontic := .duty fun _ c => c ≠ .notMade }

/-- ZZNR čl. 33 st. 2, for the assessment. Condition: no professional staff (that the work then cannot be organised is left out, which only widens the duty). -/
def engage : Norm Employer Assessment :=
  { source := law "čl. 33 st. 2"
    enacted := 20201107
    scope := fun s => s.professionalStaff = false
    deontic := .duty fun _ c => c = .licensedOrganisation }

/-- Rules čl. 5 with čl. 7 tač. a, 8 tač. e, on the strictest reading: every employer; the act is made by a licensed organisation. -/
def licensedMakes : Norm Employer Assessment :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Pravila o procjeni rizika",
        gazette := "Službene novine Federacije BiH 23/21", article := "čl. 5" }
    enacted := 20210325
    scope := fun _ => True
    deontic := .duty fun _ c => c = .licensedOrganisation }

/-- Engaging a licensed organisation honours the two duties of the law and the rules. -/
theorem all_met : ∃ c : Assessment, c ≠ .notMade ∧ c = .licensedOrganisation :=
  ⟨.licensedOrganisation, fun h => Assessment.noConfusion h, rfl⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict assess licensedMakes :=
  fun ⟨_, h, _⟩ => all_met.elim fun c hc => h.2.2 c hc

/-- The same for čl. 33 st. 2. -/
theorem not_genuine_engage : ¬ GenuineConflict engage licensedMakes :=
  fun ⟨_, h, _⟩ => h.2.2 .licensedOrganisation ⟨rfl, rfl⟩

/-! ## Readings not taken -/

/-- Čl. 23 st. 4 as a permission 'na osnovu pravila': own staff may assess where the rules allow it. -/
def mayAssessUnderRules : Norm Employer Assessment :=
  { assess with
    scope := fun s => s.professionalStaff = true
    deontic := .permission fun _ c => c ≠ .notMade ∧ c = .licensedOrganisation }

theorem no_conflict_if_permission_under_rules : ¬ GenuineConflict mayAssessUnderRules licensedMakes :=
  fun ⟨_, h, _⟩ => h.2.2.elim fun _ hc => hc.2 hc.1.2

/-- An unconditional right of an employer with professional staff to do the assessment itself. No provision states it. -/
def mayAssess : Norm Employer Assessment :=
  { assess with
    scope := fun s => s.professionalStaff = true
    deontic := .permission fun _ c => c = .ownStaff }

theorem conflict_if_unconditional_right : GenuineConflict mayAssess licensedMakes :=
  ⟨{ professionalStaff := true },
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, .ownStaff, rfl, fun h => Assessment.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2018
