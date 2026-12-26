import BihLaw.Defeasible

/-!
# BIH-2380: persons who meet the conditions for an old-age pension may not do the licensed work (FBiH rulebooks 23/21 čl. 12 st. 2, 24/21 čl. 9) vs no discrimination by age in the conditions for a job (Zakon o radu čl. 8, 10)

Formalized in MH-1787.

**Modelling choices.**
* Who acts: an authorised organisation, as employer, choosing a person for the licensed work. The conduct is whether the person is given it.
* The bar is met by the conditions for an old-age pension, which are 'uvjeti za sticanje prava iz penzijsko-invalidskog osiguranja' on every reading of these
  words (BIH-2381 has the disputed part). Pension law čl. 40: 65 years of age with 15 years of insurance or 20 of pension service, or 40 years of insurance.
* A refusal is 'uzrokovano' by age (čl. 8 st. 3) when the same person, younger, would not be barred (`DueToAge`). 40 years of insurance bar at any age, so
  that case is outside the claim: it could only be indirect discrimination (čl. 8 st. 4) (`not_due_to_age_at_forty_years`).
* The Zakon o radu forbids refusing for this reason, not refusing at all. The situation is therefore one where nothing but the bar stands against the person.
* Čl. 11 st. 1 is an exception of the ban and an open term: the conflict stands only if age is **not** a 'stvarni i odlučujući uvjet' of the work with a justified aim.
* Čl. 94 of the same law ends the contract at the same age, but only if the parties do not agree otherwise. It is no ground to refuse and no exception to čl. 8.
* Zakon o zaštiti na radu čl. 66 st. 3 and 72 st. 3 let the minister lay down staff conditions. They name no age and say nothing of čl. 8, so no clause
  lifts the ban.
-/

namespace BihLaw.Findings.Bih2380

open BihLaw

/-- A person who seeks the licensed work with an authorised organisation, or already works there. -/
structure Person where
  age : Nat
  /-- Years of 'staž osiguranja'. -/
  insuranceYears : Nat
  /-- Years of 'penzijski staž'. -/
  pensionYears : Nat
  /-- Another alternative of the bar holds (another right from the insurance, a director elsewhere, insurance in Republika Srpska). -/
  otherwiseBarred : Bool
  /-- Education, experience and examination are met, and the organisation would choose this person but for the bar. -/
  chosenButForBar : Bool
  deriving Repr

def labourSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article := article }

def organisationsSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu",
    gazette := "Službene novine Federacije BiH 23/21", article := "čl. 12 st. 2" }

def shorterHoursSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o postupku skraćivanja radnog vremena na poslovima sa povećanim rizikom",
    gazette := "Službene novine Federacije BiH 24/21", article := "čl. 9" }

/-- Pension law čl. 40: 'kada navrši 65 godina života i najmanje 15 godina staža osiguranja, odnosno najmanje 20 godina penzijskog staža ili kada navrši 40
godina staža osiguranja bez obzira na godine života'. The lower age for service counted with a bonus (čl. 41) only widens the bar and is left out. -/
def OldAgePension (p : Person) : Prop :=
  (65 ≤ p.age ∧ (15 ≤ p.insuranceYears ∨ 20 ≤ p.pensionYears)) ∨ 40 ≤ p.insuranceYears

/-- The bar of the rulebooks: 'uvjete za sticanje prava iz penzijsko-invalidskog osiguranja', or another alternative of the sentence. -/
def Barred (p : Person) : Prop := OldAgePension p ∨ p.otherwiseBarred = true

/-- The person is barred, and would not be at some younger age with all else equal. -/
def DueToAge (p : Person) : Prop := Barred p ∧ ∃ a, a < p.age ∧ ¬ Barred { p with age := a }

/-- 'Poslove iz člana 4. ovog pravilnika ne može obavljati lice koje je … ispunilo …'. The organisation may not give the work to a barred person. -/
def workBar (src : Source) (inForce : Nat) : Norm Person Bool :=
  { source := src
    enacted := inForce
    scope := Barred
    deontic := .duty fun _ given => given = false }

/-- 23/21, in force on the day after its publication on 24. 3. 2021 (čl. 26). -/
def organisations : Norm Person Bool := workBar organisationsSource 20210325

/-- 24/21, in force on the day after its publication on 26. 3. 2021 (čl. 25). -/
def shorterHours : Norm Person Bool := workBar shorterHoursSource 20210327

/-- Zakon o radu čl. 11 st. 1. `Holds`: a characteristic connected with age is such a condition of this work, and the aim is justified. -/
def genuineRequirement : OpenTerm Person :=
  { term := "stvarni i odlučujući uvjet obavljanja posla, te da je svrha koja se time želi postići opravdana"
    source := labourSource "čl. 11 st. 1"
    decidedBy := "the employer first, then the court in the suit of čl. 12"
    why := "whether the nature of the work makes age decisive, and whether the aim is justified, is a judgment; the rulebooks give no reason" }

/-- Čl. 11 st. 1: 'Ne smatraju se diskriminacijom pravljenje razlike, isključenje … kada je priroda posla takva …'. -/
def requirementException : Exception Person :=
  { source := labourSource "čl. 11 st. 1", holds := fun p => genuineRequirement.Holds p }

/-- Čl. 8 st. 1: 'Zabranjena je diskriminacija radnika kao i lica koje traži zaposlenje, s obzirom na … starost'; st. 3: 'svako postupanje uzrokovano nekim od
osnova'; čl. 10 st. 1 tač. a: 'uvjete za zapošljavanje i izbor kandidata za obavljanje određenog posla'. Conditions encoded: the person would be chosen
but for the bar, and is barred because of age. Then refusing the work is discrimination. -/
def noAgeDiscrimination : Norm Person Bool :=
  { source := labourSource "čl. 8 st. 1, čl. 10 st. 1 tač. a"
    scope := fun p => p.chosenButForBar = true ∧ DueToAge p
    exceptions := [requirementException]
    deontic := .duty fun _ given => given = true }

/-- An engineer of 66 with 20 years of insurance who would be chosen but for the bar. -/
def engineer : Person := { age := 66, insuranceYears := 20, pensionYears := 20, otherwiseBarred := false, chosenButForBar := true }

theorem engineer_barred : Barred engineer := Or.inl (Or.inl (by decide))

theorem engineer_due_to_age : DueToAge engineer :=
  ⟨engineer_barred, 50, by decide, by simp [Barred, OldAgePension, engineer]⟩

theorem genuine_of_workBar (src : Source) (d : Nat) (hr : src.rank = .bylaw) (h : ¬ genuineRequirement.Holds engineer) :
    GenuineConflict (workBar src d) noAgeDiscrimination := by
  refine ⟨engineer, ⟨Norm.applies_of_no_exceptions rfl engineer_barred, ⟨⟨rfl, engineer_due_to_age⟩, ?_⟩, ?_⟩, ?_⟩
  · intro e he hh
    cases List.mem_singleton.mp he
    exact h hh
  · intro c hc
    exact Bool.noConfusion (hc.1.symm.trans hc.2)
  · exact unsettled_of_rank_ne (by simp [workBar, noAgeDiscrimination, labourSource, hr]) (fun h => h) (fun h => h)

/-- The rulebook has the organisation refuse the engineer of 66, who would have the work at 50; the Zakon o radu forbids refusing for age, unless age is a
genuine and decisive requirement of the work. -/
theorem conflict (h : ¬ genuineRequirement.Holds engineer) : GenuineConflict organisations noAgeDiscrimination :=
  genuine_of_workBar _ _ rfl h

/-- The same for expert findings on shorter hours (24/21). -/
theorem conflict_shorter_hours (h : ¬ genuineRequirement.Holds engineer) : GenuineConflict shorterHours noAgeDiscrimination :=
  genuine_of_workBar _ _ rfl h

/-- The law is the norm to apply; this does not reconcile the two. -/
theorem law_superior : PrevailsBy .superior noAgeDiscrimination organisations :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- Where the court finds the requirement genuine, čl. 11 st. 1 takes the case out of the ban and nothing collides. -/
theorem no_collision_if_requirement (p : Person) (h : genuineRequirement.Holds p) : ¬ Collide organisations noAgeDiscrimination p :=
  not_collide_of_defeated_right ⟨requirementException, List.mem_singleton.mpr rfl, h⟩

/-- 40 years of insurance bar at any age: that refusal is not due to age in the sense used here. -/
theorem not_due_to_age_at_forty_years (p : Person) (h : 40 ≤ p.insuranceYears) : ¬ DueToAge p :=
  fun ⟨_, _, _, hn⟩ => hn (Or.inl (Or.inr h))

end BihLaw.Findings.Bih2380
