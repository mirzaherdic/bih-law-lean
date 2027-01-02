import BihLaw.Defeasible

/-!
# BIH-4549, cross-check (MH-3977)

Second formalization, made from the claim and the two acts alone (`docs/method/cross-check.md`).

Decision of the Government of Kanton Sarajevo (11/25) čl. 2 st. 3: changes of the enrolment plan are approved only by the Government,
except for private secondary schools, the Gazi Husrev-begova medresa and the Catholic school centre, where the founder decides.
School law (27/24) čl. 66 st. 3: the plan may be changed only with the consent of the Government.
-/

namespace BihLaw.Findings.Bih4549CrossCheck

inductive School where
  /-- A public school of the canton or another one the decision does not name. -/
  | other
  /-- 'privatne srednje škole'. -/
  | privateSchool
  /-- 'Javna ustanova Gazi Husrev-begova medresa'. -/
  | medresa
  /-- 'Katolički školski centar (Opća-realna gimnazija i Srednja medicinska škola)'. -/
  | catholicCentre
  deriving DecidableEq

structure Situation where
  /-- The law (applied from 2024/25) and the decision (in force 21. 3. 2025) apply to the school year. -/
  bothInForce : Bool
  school : School
  /-- The plan of the year, set by the Government, has the number of candidates for this school. -/
  planSet : Bool
  /-- The school is a public institution founded by a church or religious community, and the contract of law čl. 11 st. 3 regulates who
  changes its enrolment plan. -/
  contractOnPlan : Bool

/-- A change of the plan for the school. -/
structure Change where
  decidedByFounder : Bool
  /-- It keeps to the criteria of the decision and to the pedagogical standards. -/
  withinStandards : Bool
  /-- The Government consented to this change. -/
  governmentConsent : Bool

def decision (article : String) : Source where
  jurisdiction := .canton "Sarajevo"
  rank := .bylaw
  act := "Odluka o kriterijima za upis učenika u prvi razred srednjih škola Kantona Sarajevo"
  gazette := "Službene novine Kantona Sarajevo 11/25, 37/25"
  article := article

def schoolLaw (article : String) : Source where
  jurisdiction := .canton "Sarajevo"
  rank := .law
  act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
  gazette := "Službene novine Kantona Sarajevo 27/24"
  article := article

/-- Decision čl. 2 st. 3: 'Izmjene i dopune, odnosno proširenje Plana upisa … može odobriti samo Vlada, osim za privatne srednje škole,
Javnu ustanovu Gazi Husrev-begova medresa i Katolički školski centar …, čiju odluku donosi osnivač, a u skladu s kriterijima iz ove
odluke i Pedagoškim standardima i normativima'. 'Samo Vlada, osim' leaves the Government out for these schools. -/
def founder : Norm Situation Change where
  source := decision "čl. 2 st. 3"
  enacted := 20250321
  scope := fun s => s.bothInForce = true ∧ s.planSet = true ∧ s.school ≠ .other
  deontic := .permission fun _ c => c.decidedByFounder = true ∧ c.withinStandards = true

/-- Law čl. 11 st. 3, 4: for a public institution founded by a church or religious community a contract with the Government regulates
named matters and 'druga pitanja koja su specifična za ovu vrstu škola'; the other provisions of the law apply 'osim u dijelovima
utvrđenim u stavu (3)'. -/
def contract : Exception Situation where
  source := schoolLaw "čl. 11 st. 3 i 4"
  holds := fun s => s.contractOnPlan = true

/-- Law čl. 66 st. 3: 'Elemente iz stava (2) ovog člana utvrđuje Vlada, na prijedlog Ministarstva … i isti se može mijenjati samo uz
saglasnost Vlade.' St. 2 tač. a: 'plan upisa u prvi razred srednje škole (broj kandidata po školama i zanimanjima)'. The law is about
every secondary school, whoever founded it (čl. 1 st. 1 tač. a, st. 4 tač. v; čl. 11), and has no exception for private ones here,
while it names them where it means to ('škole čiji osnivač nije Kanton', čl. 65 st. 3, for primary schools). -/
def law : Norm Situation Change where
  source := schoolLaw "čl. 66 st. 2 tač. a i st. 3"
  enacted := 20240719
  scope := fun s => s.bothInForce = true ∧ s.planSet = true
  exceptions := [contract]
  deontic := .duty fun _ c => c.governmentConsent = true

theorem unsettled : ¬ Settled founder law ∧ ¬ Settled law founder :=
  unsettled_of_rank_ne (by decide) id id

/-- A private grammar school in the plan for 2025/26; čl. 11 st. 3 does not concern it. -/
def witness : Situation where
  bothInForce := true
  school := .privateSchool
  planSet := true
  contractOnPlan := false

/-- For each of the named schools, unless a contract under čl. 11 st. 3 regulates the matter. -/
theorem conflict_at {s : Situation} (h : founder.scope s) (hk : s.contractOnPlan = false) : GenuineConflictAt founder law s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl h, ⟨⟨h.1, h.2.1⟩, ?_⟩, ⟨true, true, false⟩, ⟨rfl, rfl⟩, Bool.noConfusion⟩, unsettled⟩
  intro e he hs
  rw [List.mem_singleton.mp he] at hs
  exact Bool.noConfusion (hk.symm.trans hs)

/-- The founder of the private school may add a class within the standards by its own decision; the law allows the change only with
the consent of the Government. -/
theorem conflict : GenuineConflict founder law :=
  ⟨witness, conflict_at ⟨rfl, rfl, by decide⟩ rfl⟩

/-- Control: where the contract with the church or community regulates it, the law steps back. -/
theorem no_collision_if_contract {s : Situation} (h : s.contractOnPlan = true) : ¬ Collide founder law s :=
  not_collide_of_defeated_right ⟨contract, List.mem_singleton.mpr rfl, h⟩

/-- The reading not taken: with čl. 2 st. 3 the Government, whose decision this is, consented in advance to every change a founder
makes within the standards. The law asks for consent to the change of the plan ('isti se može mijenjati samo uz saglasnost'), which
presupposes a change to consent to; the decision does not speak of consent but takes the approval from the Government. -/
def lawAdvanceConsent : Norm Situation Change :=
  { law with deontic := .duty fun s c => c.governmentConsent = true ∨
      (s.school ≠ .other ∧ c.decidedByFounder = true ∧ c.withinStandards = true) }

theorem no_collision_if_consent_in_advance (s : Situation) : ¬ Collide founder lawAdvanceConsent s :=
  fun ⟨h1, _, _, hp, hn⟩ => hn (Or.inr ⟨h1.1.2.2, hp⟩)

/-- The reading not taken: the plan of the law covers public schools only, as čl. 2 st. 1 of the decision describes it. The law has no
such words, and čl. 2 st. 3 of the decision itself treats these schools as part of the plan. -/
def lawPublicOnly : Norm Situation Change :=
  { law with scope := fun s => law.scope s ∧ s.school = .other }

theorem no_collision_if_public_only (s : Situation) : ¬ Collide founder lawPublicOnly s :=
  fun h => h.1.1.2.2 h.2.1.1.2

end BihLaw.Findings.Bih4549CrossCheck
