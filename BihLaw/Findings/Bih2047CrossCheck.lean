import BihLaw.Defeasible

/-!
# BIH-2047, cross-check (MH-1815)

Seniority increase of the salary of a police officer of Tuzlanski kanton. The cantonal pay law counts full years of
*insurance service* (`staž osiguranja`), into which 12 months of police work go as 16; the federal pay law, with whose
čl. 7 the cantonal rule must be aligned, counts full years of *service at work* (`radni staž`).

Written from the claim and the corpus only, before the first module was opened.
-/

namespace BihLaw.Findings.Bih2047CrossCheck

/-- One monthly salary of one police officer. Times are in months, up to the month the salary is for. -/
structure Case where
  /-- Officer of the Uprava policije of the Ministry of Interior of Tuzlanski kanton, with police powers
  (pay law čl. 1, čl. 2 tač. a; police law čl. 2 st. 1 and 2). -/
  tuzlanskiOfficer : Bool
  /-- Police officer in some cantonal ministry of interior (federal law čl. 31 st. 1). -/
  cantonalMinistryOfficer : Bool
  /-- Months effectively spent on police duties, full time ('efektivno provedenih … na poslovima i zadacima'). -/
  policeMonths : Nat
  /-- Months of other employment, insured and counted once. -/
  otherWorkMonths : Nat
  /-- Months insured without work (voluntary insurance, contributions for the unemployed: pension law čl. 24, 28). -/
  insuredWithoutWork : Nat
  /-- The added contribution for the increased duration was paid (pension law čl. 30 st. 1). -/
  addedContributionPaid : Bool

/-- An officer of the cantonal ministry of Tuzlanski kanton is one of 'a cantonal ministry'. -/
def Case.Coherent (s : Case) : Prop := s.tuzlanskiOfficer = true → s.cantonalMinistryOfficer = true

/-- Police law čl. 110: 'Policijskim službenicima svakih efektivno provedenih 12 mjeseci na poslovima i zadacima računa
se kao 16 mjeseci staža osiguranja.' Each whole 12 months count as 16; a remainder counts once. Without the added
contribution (pension law čl. 30 st. 1) the time counts once. -/
def countedPoliceMonths (s : Case) : Nat :=
  if s.addedContributionPaid then s.policeMonths / 12 * 16 + s.policeMonths % 12 else s.policeMonths

/-- `Staž osiguranja`. FBiH pension law čl. 23: 'staž osiguranja sa efektivnim trajanjem i staž osiguranja sa uvećanim
trajanjem'; both kinds count. -/
def insuranceMonths (s : Case) : Nat :=
  countedPoliceMonths s + s.otherWorkMonths + s.insuredWithoutWork

/-- `Radni staž`: time at work, each month once. The federal pay law does not define it, but keeps it apart from
'penzijski staž' (čl. 18), the wider notion that takes in service of increased duration. -/
def workMonths (s : Case) : Nat := s.policeMonths + s.otherWorkMonths

/-- The increase in tenths of a percent: 0,5 % a year, at most 20 %. -/
def increase (years : Nat) : Nat := min (5 * years) 200

/-- TK pay law čl. 9 st. 3: 'Plaća iz stava (2) ovog člana povećava se za 0,5% za svaku punu godinu staža osiguranja, s
tim da ukupno povećanje po ovom osnovu ne može biti veće od 20%.' Conditions: an officer of the canton's Uprava policije.
The conduct is the increase applied, in tenths of a percent of the salary of st. 2 (basic salary, special supplement,
compensations), the same base as in the federal čl. 7 st. 2 and 3. In force from 16. 9. 2022 (čl. 38). -/
def cantonal : Norm Case Nat :=
  { source :=
      { jurisdiction := .canton "Tuzlanski"
        rank := .law
        act := "Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona"
        gazette := "Službene novine Tuzlanskog kantona 16/22, 7/24 – autentično tumačenje, 8/26"
        article := "čl. 9 st. 3" }
    enacted := 20220916
    scope := fun s => s.tuzlanskiOfficer = true
    deontic := .duty fun s c => c = increase (insuranceMonths s / 12) }

/-- FBiH pay law čl. 31 st. 1: 'Visina i način ostvarivanja plaća, naknada, dodataka na plaću, koeficijenti i platni
razredi policijskih službenika u kantonalnim ministarstvima unutrašnjih poslova …, utvrdit će se kantonalnim propisom koji
će … biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona', with čl. 7 st. 3: 'Plaća iz stava 2. ovog člana se
povećava za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno povećanje ne može biti veće od 20 %.' Conditions: a
police officer in a cantonal ministry of interior. In force from 30. 7. 2010 (čl. 41). -/
def federal : Norm Case Nat :=
  { source :=
      { jurisdiction := .fbih
        rank := .law
        act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 45/10"
        article := "čl. 31 st. 1, čl. 7 st. 3" }
    enacted := 20100730
    scope := fun s => s.cantonalMinistryOfficer = true
    deontic := .duty fun s c => c = increase (workMonths s / 12) }

/-- Three years of police work and nothing else. -/
def witness : Case :=
  { tuzlanskiOfficer := true, cantonalMinistryOfficer := true, policeMonths := 36, otherWorkMonths := 0,
    insuredWithoutWork := 0, addedContributionPaid := true }

theorem witness_coherent : witness.Coherent := fun _ => rfl

/-- Neither law yields to the other, and they belong to different legal orders: no reconciling rule decides. -/
theorem unsettled : ¬ Settled cantonal federal ∧ ¬ Settled federal cantonal :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- **The conflict.** An officer of the Tuzlanski police with exactly three years of effective police work, the added
contribution paid, has 48 months of insurance service: the canton's law gives four times 0,5 %, 2 %; the federal rule
three times, 1,5 %. The officer works in the canton's Uprava policije (čl. 9 with čl. 1 and 2) and so in a cantonal
ministry of interior (federal čl. 31), and one salary is increased by one percentage. -/
theorem conflict : GenuineConflict cantonal federal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩, unsettled⟩
  intro c ⟨h₁, h₂⟩
  have h : (20 : Nat) = 15 := h₁.symm.trans h₂
  exact absurd h (by decide)

/-- Control: where the added contribution was not paid and there is no insurance without work, the two agree. -/
theorem agree_without_added_service (s : Case) (h : s.addedContributionPaid = false) (h' : s.insuredWithoutWork = 0) :
    increase (insuranceMonths s / 12) = increase (workMonths s / 12) := by
  simp [insuranceMonths, workMonths, countedPoliceMonths, h, h']

/-- Control: from 40 years of work on both laws give the ceiling of 20 %. -/
theorem agree_at_ceiling :
    increase (insuranceMonths { witness with policeMonths := 480 } / 12) =
      increase (workMonths { witness with policeMonths := 480 } / 12) := by decide

end BihLaw.Findings.Bih2047CrossCheck
