import BihLaw.Defeasible

/-!
# BIH-2734 (rejected): a change in a plant with dangerous substances, not reported: 20.000 to 200.000 KM (čl. 141 st. 1 tač. g) or 5.000 to 15.000 KM (čl. 142 st. 1 tač. b)

Decided in MH-1973: two duties to report, so two misdemeanours, each with its own fine; nothing collides.

FBiH Zakon o zaštiti okoliša (15/21). Čl. 141 st. 1: 'Novčanom kaznom od 20.000,00 KM do 200.000,00 KM kaznit će se za prekršaj pravno lice ako: … g) ne obavijesti
Federalno ministarstvo o svakoj promjeni u radu postrojenja (član 95.);'. Čl. 142 st. 1: 'Novčanom kaznom od 5.000,00 KM do 15.000,00 KM kaznit će se za prekršaj pravno
lice ako: … b) ne postupi u skladu sa odredbom člana 104. stav (3) ovoga Zakona;'.

* Čl. 95 st. 1: the operator who, 'tokom trajanja važenja izdate okolinske dozvole **planira** promjenu prirode ili funkcionisanja postrojenja ili proširenje postrojenja koje
  može uticati na okoliš', tells the body that issues the permit. The notice has the existing and the **planned** part and the preliminary design (st. 2); the
  ministry then decides whether the **proposed** change is substantial and needs a new permit (st. 5, 6).
* Čl. 104 st. 3: 'U slučaju znatnog povećanja u količini ili znatne promjene u prirodi ili fizičkom obliku prisutne opasne supstance ili svake promjene postupka u kojem se
  upotrebljava opasna supstanca, promjene u radu pogona i postrojenja ili uređaja koja bi mogla znatno uticati na opasnost od velikih razmjera …, operater obavještava Federalno
  ministarstvo **o promjeni stanja**.' It brings up to date the data of st. 1 on dangerous substances.

**Two rules** (`docs/method/conflicts--fines-and-penalties.md`, 'Two fine ranges for one act'). Each point names its own article. One notice comes before the change,
for the permit; the other when the state has changed, for the danger of a major accident. Each can be broken alone: an operator who reports the plan and not the
change made (`only_state`), one who reports the change only once it is made (`only_plan`). An inference from the two articles; no words say how many misdemeanours there are.
Then a fine is fixed for each (FBiH Zakon o prekršajima čl. 24 st. 1) and each range bounds its own.

The closing of a plant (čl. 141 st. 5), where both notices follow the same fact, is a finding of its own.
-/

namespace BihLaw.Findings.Bih2734

/-- A change in a plant run by a legal person, for which the Federal Ministry is competent. -/
structure Change where
  /-- A permit is in force (čl. 95 st. 1). -/
  permit : Bool
  /-- The change may affect the environment (čl. 95 st. 1). -/
  mayAffect : Bool
  /-- Dangerous substances above the quantities of the bylaw (čl. 102 st. 1, čl. 104 st. 1). -/
  overThreshold : Bool
  /-- The change is one of čl. 104 st. 3. -/
  dangerChange : Bool
  /-- The change has been made. -/
  made : Bool
  /-- The plan was reported before the change (čl. 95). -/
  planReported : Bool
  /-- The changed state was reported (čl. 104 st. 3). -/
  stateReported : Bool
  /-- The court mitigates the fine (Zakon o prekršajima čl. 19). -/
  mitigated : Bool
  deriving Repr

/-- One fine for each point (Zakon o prekršajima čl. 24 st. 1), in KM. -/
structure Fines where
  forPlan : Nat
  forState : Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti okoliša", gazette := "Službene novine Federacije BiH 15/21", article }

/-- A fine within a range, or a mitigated one from 500 KM (Zakon o prekršajima čl. 19, čl. 22 st. 4). -/
def Within (lo hi : Nat) (s : Change) (c : Nat) : Prop :=
  (lo ≤ c ∨ (s.mitigated = true ∧ 500 ≤ c)) ∧ c ≤ hi

/-- Čl. 141 st. 1 tač. g with čl. 95 st. 1: a planned change that may affect the environment, under a permit in force, not reported. -/
def PlanNotReported (s : Change) : Prop := s.permit = true ∧ s.mayAffect = true ∧ s.planReported = false

/-- Čl. 142 st. 1 tač. b with čl. 104 st. 3: a change of that paragraph, made in a plant above the quantities, not reported. -/
def StateNotReported (s : Change) : Prop :=
  s.overThreshold = true ∧ s.dangerChange = true ∧ s.made = true ∧ s.stateReported = false

def planFine : Norm Change Fines :=
  { source := src "čl. 141 st. 1 tač. g, čl. 95 st. 1", scope := PlanNotReported
    deontic := .duty fun s f => Within 20000 200000 s f.forPlan }

def stateFine : Norm Change Fines :=
  { source := src "čl. 142 st. 1 tač. b, čl. 104 st. 3", scope := StateNotReported
    deontic := .duty fun s f => Within 5000 15000 s f.forState }

/-- A chemical plant changes its process so that the danger grows, and tells the ministry nothing: both points apply. -/
def silent : Change :=
  { permit := true, mayAffect := true, overThreshold := true, dangerChange := true, made := true
    planReported := false, stateReported := false, mitigated := false }

theorem silent_both : planFine.applies silent ∧ stateFine.applies silent :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩⟩

/-- The plan was reported, the change made was not. -/
theorem only_state : StateNotReported { silent with planReported := true } ∧ ¬ PlanNotReported { silent with planReported := true } :=
  ⟨⟨rfl, rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.2⟩

/-- The change was reported only once it was made. -/
theorem only_plan : PlanNotReported { silent with stateReported := true } ∧ ¬ StateNotReported { silent with stateReported := true } :=
  ⟨⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.2.2⟩

/-- Each range bounds its own fine: 20.000 KM for the plan and 5.000 KM for the state meet both. -/
theorem no_collision (s : Change) : ¬ Collide planFine stateFine s :=
  fun h => h.2.2 ⟨20000, 5000⟩ ⟨⟨Or.inl (by decide), by decide⟩, Or.inl (by decide), by decide⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict planFine stateFine :=
  fun ⟨s, h⟩ => no_collision s h.1

/-! ## Controls: the reading not taken, one misdemeanour described twice -/

def planOne : Norm Change Nat :=
  { source := planFine.source, scope := PlanNotReported, deontic := .duty fun s c => Within 20000 200000 s c }

def stateOne : Norm Change Nat :=
  { source := stateFine.source, scope := StateNotReported, deontic := .duty fun s c => Within 5000 15000 s c }

theorem collide_if_one : Collide planOne stateOne silent :=
  ⟨Norm.applies_of_no_exceptions rfl silent_both.1.1, Norm.applies_of_no_exceptions rfl silent_both.2.1, fun c ⟨h1, h2⟩ => by
    rcases h1.1 with h | h
    · exact absurd (Nat.le_trans h h2.2) (by decide)
    · exact Bool.noConfusion h.1⟩

/-- As one misdemeanour the conditions would cross and the conflict would be genuine. -/
theorem genuine_if_one : GenuineConflict planOne stateOne :=
  ⟨silent, collide_if_one, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of only_plan.1 only_plan.2) (not_moreSpecific_of only_state.1 only_state.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 104 st. 3 if it were only the form that the duty of čl. 95 takes in plants with dangerous substances. -/
def stateOneWithin : Norm Change Nat :=
  { stateOne with scope := fun s => StateNotReported s ∧ PlanNotReported s }

/-- Then it would be the narrower rule, and even as one misdemeanour the pair would be settled for the lower range. -/
theorem settled_if_one_and_within : Settled stateOneWithin planOne :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { silent with stateReported := true }, only_plan.1, fun h => only_plan.2 h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2734
