import BihLaw.Defeasible

/-!
# BIH-4550, cross-check (MH-3977)

Second formalization, made from the claim and the two acts alone (`docs/method/cross-check.md`).

Decision of the Government of Kanton Sarajevo (11/25) čl. 7 st. 1: candidates for the Catholic school centre who finished its primary
school or are registered for its boarding house are enrolled only by special criteria the founder adopts; čl. 2 st. 5: in the centre
and in the Gazi Husrev-begova medresa part of the enrolment goes by such criteria. School law (27/24) čl. 66 st. 2 tač. b, st. 3:
the criteria for enrolment in the first grade are set by the Government.
-/

namespace BihLaw.Findings.Bih4550CrossCheck

inductive School where
  | other
  | medresa
  /-- 'Opća-realna gimnazija ili Srednja medicinska škola' of the Catholic school centre. -/
  | catholicCentre
  deriving DecidableEq

structure Situation where
  /-- The law (applied from 2024/25) and the decision (in force 21. 3. 2025) apply to the enrolment. -/
  bothInForce : Bool
  school : School
  /-- The candidate finished 'Katolički školski centar Osnovnu školu Sarajevo'. -/
  finishedItsPrimary : Bool
  /-- The candidate is registered for 'boravak u Internatu pri Katoličkom školskom centru'. -/
  boarder : Bool
  /-- The school is a public institution founded by a church or religious community, and the contract of law čl. 11 st. 3 regulates
  its enrolment criteria. -/
  contractOnCriteria : Bool

inductive Author where
  | government
  | founder
  deriving DecidableEq

/-- How the candidate is enrolled. -/
structure Enrolment where
  /-- Whose criteria are applied. -/
  criteriaOf : Author → Bool
  /-- The candidate stands on the ranking list after an application through EMIS. -/
  throughEmis : Bool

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

/-- Decision čl. 7 st. 1: 'Kandidati koji konkurišu u Katolički školski centar …, a završili su Katolički školski centar Osnovnu školu
Sarajevo ili su prijavljeni za boravak u Internatu … upisuju se isključivo prema posebnim kriterijima koje donosi osnivač škole i iste
dostavlja Ministarstvu na uvid.' 'Ili': either is enough. 'Na uvid': the Ministry gets them to see, not to approve. -/
def founder : Norm Situation Enrolment where
  source := decision "čl. 7 st. 1; čl. 2 st. 5"
  enacted := 20250321
  scope := fun s => s.bothInForce = true ∧ s.school = .catholicCentre ∧ (s.finishedItsPrimary = true ∨ s.boarder = true)
  deontic := .duty fun _ c => c.criteriaOf .founder = true ∧ c.criteriaOf .government = false

/-- Law čl. 11 st. 3, 4: for a public institution founded by a church or religious community a contract with the Government regulates
named matters, enrolment not among them, and 'druga pitanja koja su specifična za ovu vrstu škola'; the rest of the law applies
'osim u dijelovima utvrđenim u stavu (3)'. Whether enrolment is such a matter need not be decided where no contract regulates it:
the decision does not refer to one. -/
def contract : Exception Situation where
  source := schoolLaw "čl. 11 st. 3 i 4"
  holds := fun s => s.contractOnCriteria = true

/-- Law čl. 66 st. 2 tač. b: the competition contains 'kriterije za upis učenika u prvi razred'; st. 3: 'Elemente iz stava (2) ovog
člana utvrđuje Vlada, na prijedlog Ministarstva'. Pupils are enrolled on that competition (st. 1). Every secondary school; no other
author of criteria is named. -/
def law : Norm Situation Enrolment where
  source := schoolLaw "čl. 66 st. 1, st. 2 tač. b i st. 3"
  enacted := 20240719
  scope := fun s => s.bothInForce = true
  exceptions := [contract]
  deontic := .duty fun _ c => c.criteriaOf .government = true ∧ c.criteriaOf .founder = false

theorem unsettled : ¬ Settled founder law ∧ ¬ Settled law founder :=
  unsettled_of_rank_ne (by decide) id id

/-- A candidate for the grammar school of the centre who finished its primary school; no contract regulates enrolment. -/
def witness : Situation where
  bothInForce := true
  school := .catholicCentre
  finishedItsPrimary := true
  boarder := false
  contractOnCriteria := false

theorem conflict_at {s : Situation} (h : founder.scope s) (hk : s.contractOnCriteria = false) : GenuineConflictAt founder law s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl h, ⟨h.1, ?_⟩, ?_⟩, unsettled⟩
  · intro e he hs
    rw [List.mem_singleton.mp he] at hs
    exact Bool.noConfusion (hk.symm.trans hs)
  · intro c ⟨h1, h2⟩
    exact Bool.noConfusion (h1.1.symm.trans h2.2)

/-- The candidate of `witness` is enrolled only by the founder's criteria under the decision, and by the Government's under the law. -/
theorem conflict : GenuineConflict founder law :=
  ⟨witness, conflict_at ⟨rfl, rfl, Or.inl rfl⟩ rfl⟩

/-- The collision does not rest on the law shutting out further criteria beside the Government's: 'isključivo' already shuts out
the Government's. -/
theorem collision_if_law_allows_further_criteria {s : Situation} (h : founder.scope s) (hk : s.contractOnCriteria = false) :
    Collide founder { law with deontic := .duty fun _ c => c.criteriaOf .government = true } s :=
  ⟨Norm.applies_of_no_exceptions rfl h, (conflict_at h hk).1.2.1,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.2.symm.trans h2)⟩

/-- Decision čl. 2 st. 5 for the medresa: 'dio putem Informacionog sistema EMIS, a dio po posebnim kriterijima koje donosi osnivač
škole'. It does not say which candidates are in which part, so the situation is a candidate of that second part. -/
def medresa : Norm Situation Enrolment :=
  { founder with
    source := decision "čl. 2 st. 5"
    scope := fun s => s.bothInForce = true ∧ s.school = .medresa }

theorem medresa_collides {s : Situation} (h : medresa.scope s) (hk : s.contractOnCriteria = false) : Collide medresa law s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, ⟨h.1, ?_⟩, fun c ⟨h1, h2⟩ => Bool.noConfusion (h1.1.symm.trans h2.2)⟩
  intro e he hs
  rw [List.mem_singleton.mp he] at hs
  exact Bool.noConfusion (hk.symm.trans hs)

/-- Control: where a contract under čl. 11 st. 3 regulates the criteria, the law steps back. -/
theorem no_collision_if_contract {s : Situation} (h : s.contractOnCriteria = true) : ¬ Collide founder law s :=
  not_collide_of_defeated_right ⟨contract, List.mem_singleton.mpr rfl, h⟩

/-- The reading not taken: by sending to the founder's criteria the Government 'utvrđuje' them too. The decision says who adopts them
('koje donosi osnivač'), and the Ministry, which proposes the criteria under the law, only sees them. -/
def lawDelegable : Norm Situation Enrolment :=
  { law with deontic := .duty fun s c => c.criteriaOf .government = true ∨ (s.school ≠ .other ∧ c.criteriaOf .founder = true) }

theorem no_collision_if_delegable (s : Situation) : ¬ Collide founder lawDelegable s := by
  intro h
  refine h.2.2 ⟨fun a => a = .founder, false⟩ ⟨⟨rfl, rfl⟩, Or.inr ⟨?_, rfl⟩⟩
  rw [h.1.1.2.1]
  decide

end BihLaw.Findings.Bih4550CrossCheck
