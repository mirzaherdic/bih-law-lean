import BihLaw.Defeasible

/-!
# BIH-3666, blind cross-check (MH-2727)

Independent second formalization, from the claim and the corpus text only. Čl. 219 punishes whoever does not pay maintenance fixed by an enforceable
decision or settlement; čl. 217 whoever by a gross breach of statutory family duties leaves a family member who cannot look after themselves in a hard
position. Maintenance is such a duty: čl. 217 st. 3 speaks of the duty of 'zbrinjavanja, odgoja i uzdržavanja'.

Each article has a graver second paragraph, so each is written as one norm whose maximum depends on the result. Čl. 49 st. 1 binds the court to the
range; prison is counted in full months. The proofs use a sentence above the lower ceiling, which mitigation (čl. 50, 51) does not move.
-/

namespace BihLaw.Findings.Bih3666CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- What followed for the relative. -/
inductive Result where
  | none
  /-- 'teško tjelesno ozlijeđen, ili mu je zdravlje teško narušeno' -/
  | graveHarm
  | death
  deriving DecidableEq

/-- One person's conduct towards one relative. -/
structure Situation where
  /-- the relative is one the person must support by law -/
  mustSupport : Bool
  /-- 'utvrđena izvršnom sudskom odlukom ili izvršnim poravnanjem' -/
  fixedByDecision : Bool
  /-- support is not given in the way, amount and time fixed -/
  notSupported : Bool
  /-- another statutory family duty (care, upbringing, help) is breached -/
  otherDutyBreached : Bool
  /-- 'član porodice' (čl. 2 st. 26: spouses and former spouses, their children, relatives in the direct line, …) -/
  familyMember : Bool
  /-- 'koji nije u stanju da se sam o sebi stara' -/
  helpless : Bool
  result : Result
  /-- intent (čl. 37) as to the omission -/
  intentional : Bool

/-- A sentence: a fine, or prison in full months. -/
inductive Sentence where
  | fine
  | prison (months : Nat)

/-- Čl. 219 st. 4: 'Neće se kazniti učinilac djela iz stava 1 ovog člana ako iz opravdanih razloga nije davao izdržavanje.' -/
def justifiedReasons : OpenTerm Situation where
  term := "opravdanih razloga"
  source := kz "čl. 219 st. 4"
  decidedBy := "the criminal court"
  why := "The code does not say which reasons excuse a debtor of maintenance."

/-- Čl. 217 st. 1: 'grubim kršenjem svojih zakonskih porodičnih obaveza'. -/
def grossBreach : OpenTerm Situation where
  term := "grubim kršenjem"
  source := kz "čl. 217 st. 1"
  decidedBy := "the criminal court"
  why := "The code does not say when a breach of family duties is gross."

/-- Čl. 217 st. 1: 'ostavi u teškom položaju'. -/
def hardPosition : OpenTerm Situation where
  term := "u teškom položaju"
  source := kz "čl. 217 st. 1"
  decidedBy := "the criminal court"
  why := "The code does not say how hard the position of the family member must be."

/-- Čl. 219 st. 1: 'Ko ne izdržava lice koje je po zakonu dužan da izdržava, a ta dužnost je utvrđena izvršnom sudskom odlukom ili izvršnim poravnanjem
… i to na način, u visini i u rokovima kako je to … utvrđeno, kaznit će se novčanom kaznom ili kaznom zatvora do dvije godine.' St. 2: 'Ako su usljed
djela iz stava 1 ovog člana nastupile teške posljedice za izdržavano lice, … kaznom zatvora do tri godine.' Grave harm to health and death are such
consequences. -/
def maintenance : Norm Situation Sentence where
  source := kz "čl. 219 st. 1 i 2, čl. 43 st. 1, čl. 49 st. 1"
  scope s := s.mustSupport = true ∧ s.fixedByDecision = true ∧ s.notSupported = true ∧ s.intentional = true
  exceptions := [{ source := kz "čl. 219 st. 4", holds := fun s => justifiedReasons.Holds s }]
  deontic := .duty fun s c => match c with
    | .fine => s.result = .none
    | .prison p => 1 ≤ p ∧ p ≤ (if s.result = .none then 24 else 36)

/-- Čl. 217 st. 1: 'Ko grubim kršenjem svojih zakonskih porodičnih obaveza ostavi u teškom položaju člana porodice koji nije u stanju da se sam o sebi
stara, kaznit će se kaznom zatvora od tri mjeseca do tri godine.' St. 2: with death, grave injury or grave damage to health 'kaznom zatvora od jedne
do osam godina'. -/
def familyDuties : Norm Situation Sentence where
  source := kz "čl. 217 st. 1 i 2, čl. 2 st. 26, čl. 49 st. 1"
  scope s := ((s.mustSupport = true ∧ s.notSupported = true) ∨ s.otherDutyBreached = true) ∧ grossBreach.Holds s ∧ hardPosition.Holds s ∧
    s.familyMember = true ∧ s.helpless = true ∧ s.intentional = true
  deontic := .permission fun s c => match c with
    | .fine => False
    | .prison p => if s.result = .none then 3 ≤ p ∧ p ≤ 36 else 12 ≤ p ∧ p ≤ 96

/-- A father with a good income pays nothing for two years of the maintenance a court fixed for his daughter of six, who is left without enough
food and heating. `r`: what follows for her health. -/
def witness (r : Result) : Situation :=
  { mustSupport := true, fixedByDecision := true, notSupported := true, otherDutyBreached := false, familyMember := true, helpless := true
    result := r, intentional := true }

/-- Only čl. 219: the maintained person, a former spouse, can look after themselves. -/
def selfReliant : Situation := { witness .none with helpless := false }

/-- What the court has to find in the case: a gross breach, a hard position and no justified reason. -/
def Found (s : Situation) : Prop := Determined [grossBreach, hardPosition] s ∧ ¬ justifiedReasons.Holds s

/-- Only čl. 217: the same father before any decision or settlement on maintenance. -/
def noDecision : Situation := { witness .none with fixedByDecision := false }

/-- Neither article is the narrower one. That čl. 217 also reaches a case without a decision needs the court's finding there. -/
theorem unsettled (h : Determined [grossBreach, hardPosition] noDecision) :
    ¬ Settled familyDuties maintenance ∧ ¬ Settled maintenance familyDuties := by
  have hg := h grossBreach (by simp)
  have hp := h hardPosition (by simp)
  exact unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := noDecision) ⟨Or.inl ⟨rfl, rfl⟩, hg, hp, rfl, rfl, rfl⟩ (by simp [maintenance, noDecision, witness]))
    (not_moreSpecific_of (t := selfReliant) (by simp [maintenance, selfReliant, witness]) (by simp [familyDuties, selfReliant, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The collision for every result: st. 1 against st. 1, and st. 2 against st. 2. -/
theorem conflict_at (r : Result) (h : Found (witness r)) (hn : Determined [grossBreach, hardPosition] noDecision) :
    GenuineConflictAt familyDuties maintenance (witness r) := by
  have hg := h.1 grossBreach (by simp)
  have hp := h.1 hardPosition (by simp)
  refine ⟨⟨⟨⟨Or.inl ⟨rfl, rfl⟩, hg, hp, rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ?_⟩, unsettled hn⟩
  · intro e he; cases he
  · intro e he
    simp only [maintenance, List.mem_singleton] at he
    subst he
    exact h.2
  · cases r
    · exact ⟨.prison 30, by simp [witness], by simp [witness]⟩
    · exact ⟨.prison 60, by simp [witness], by simp [witness]⟩
    · exact ⟨.prison 60, by simp [witness], by simp [witness]⟩

/-- The father who leaves his daughter without support. If the court finds a gross breach, a hard position and no justified reason, čl. 217 st. 1 lets
it impose two and a half years, čl. 219 st. 1 at most two. -/
theorem conflict (h : Found (witness .none)) (hn : Determined [grossBreach, hardPosition] noDecision) :
    GenuineConflict familyDuties maintenance := ⟨witness .none, conflict_at .none h hn⟩

/-- The same where her health is gravely damaged: up to eight years against three. -/
theorem conflict_grave (h : Found (witness .graveHarm)) (hn : Determined [grossBreach, hardPosition] noDecision) :
    GenuineConflict familyDuties maintenance := ⟨witness .graveHarm, conflict_at .graveHarm h hn⟩

/-- Control: with a justified reason (čl. 219 st. 4) čl. 219 does not apply and nothing collides. -/
theorem no_collision_if_justified (r : Result) (h : justifiedReasons.Holds (witness r)) :
    ¬ Collide familyDuties maintenance (witness r) :=
  not_collide_of_defeated_right ⟨{ source := kz "čl. 219 st. 4", holds := fun s => justifiedReasons.Holds s }, by simp [maintenance], h⟩

/-- Čl. 217 for the breach of a fixed duty of maintenance alone, compared as a case of its own. -/
def familyDutiesForMaintenance : Norm Situation Sentence :=
  { familyDuties with scope := fun s => familyDuties.scope s ∧ s.mustSupport = true ∧ s.fixedByDecision = true ∧ s.notSupported = true }

/-- Control: were čl. 217 compared only for unpaid fixed maintenance, it would be the narrower rule and prevail. It names 'porodične obaveze' as a
class. -/
theorem settled_if_maintenance_alone : Settled familyDutiesForMaintenance maintenance :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t h
      obtain ⟨⟨_, _, _, _, _, hi⟩, hm, hf, hn⟩ := h
      exact ⟨hm, hf, hn, hi⟩,
     selfReliant, by simp [maintenance, selfReliant, witness],
     by simp [familyDutiesForMaintenance, familyDuties, selfReliant, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one omission two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b : Nat, (1 ≤ a ∧ a ≤ 24) ∧ (3 ≤ b ∧ b ≤ 36) := ⟨12, 30, by omega⟩

end BihLaw.Findings.Bih3666CrossCheck
