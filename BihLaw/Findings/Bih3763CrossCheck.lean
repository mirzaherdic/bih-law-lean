import BihLaw.Defeasible

/-!
# BIH-3763, cross-check (MH-2563)

Written without sight of the first module. RS code of criminal procedure čl. 408 st. 2 (with st. 1) against the
Constitution of Republika Srpska čl. 17 st. 2: compensation for a wrongly convicted person who deliberately caused the
conviction by a false confession.
-/

namespace BihLaw.Findings.Bih3763CrossCheck

open BihLaw

/-- The code of criminal procedure (53/12 with 91/17, 66/18 and 15/21 applied). -/
def zkp (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article }

/-- The Constitution of Republika Srpska. -/
def ustav (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05",
    article }

/-- How the new proceedings after an extraordinary legal remedy ended (čl. 408 st. 1). -/
inductive NewOutcome where
  | none
  /-- 'правоснажно обустављен' -/
  | discontinued
  /-- 'правоснажном пресудом ослобођен од оптужбе' -/
  | acquitted
  /-- 'оптужба одбијена' -/
  | chargeRejected
  deriving DecidableEq

/-- A person convicted by a final judgment who claims compensation. -/
structure Situation where
  /-- A criminal sanction was finally imposed, or they were found guilty and released from punishment. -/
  finallyConvicted : Bool
  /-- They did not commit the offence. -/
  innocent : Bool
  newOutcome : NewOutcome
  /-- St. 1 a): the prosecutor withdrew in the new proceedings under an agreement with the accused. -/
  withdrawnByAgreement : Bool
  /-- St. 1 b): the charge failed for lack of jurisdiction and no prosecution followed before the right court. -/
  onlyJurisdiction : Bool
  /-- They caused the conviction by their own false confession or in another way. -/
  causedByOwnConfessionOrOtherwise : Bool
  /-- 'намјерно' -/
  deliberately : Bool
  /-- 'на то био принуђен' -/
  forced : Bool
  /-- They suffered damage and claimed it in time (čl. 409, 410). -/
  timelyClaimWithDamage : Bool

/-- 'неоправдана осуда' as čl. 408 st. 1 describes it, with its exceptions a) and b) left out. -/
def UnjustifiedByCode (s : Situation) : Prop :=
  s.finallyConvicted = true ∧ s.newOutcome ≠ .none ∧ s.withdrawnByAgreement = false ∧ s.onlyJurisdiction = false

/-- 'neopravdano osuđeno' (Ustav čl. 17 st. 2), taken narrowly: the code's case, and the person is innocent and was
acquitted. The narrower the Constitution's norm is written, the less it can collide. -/
def Unjustified (s : Situation) : Prop :=
  UnjustifiedByCode s ∧ s.innocent = true ∧ s.newOutcome = .acquitted

/-- The conduct: whether compensation is awarded on the claim. -/
abbrev Conduct := Bool

/-- Čl. 408 st. 2, end: 'осим ако је на то био принуђен'. -/
def coercion : Exception Situation :=
  { source := zkp "čl. 408 st. 2"
    holds := fun s => s.forced = true }

/-- Čl. 408 st. 2: 'Осуђени нема право на накнаду штете ако је својим лажним признањем или на други начин намјерно
проузроковао своју осуду, осим ако је на то био принуђен.' -/
def noCompensation : Norm Situation Conduct :=
  { source := zkp "čl. 408 st. 2"
    scope := fun s => UnjustifiedByCode s ∧ s.causedByOwnConfessionOrOtherwise = true ∧ s.deliberately = true ∧
      s.timelyClaimWithDamage = true
    exceptions := [coercion]
    deontic := .duty fun _ c => c = false }

/-- Ustav čl. 17 st. 2: 'Lice koje je neopravdano osuđeno ili nezakonito i bez osnova lišeno slobode, ima pravo na
rehabilitaciju, naknadu štete, javno izvinjenje i druga zakonom utvrđena prava.' No exception for the person's own
part in the conviction; 'zakonom utvrđena' goes with 'druga prava', and čl. 49 st. 2 lets a law lay down only how a
right is exercised. -/
def compensation : Norm Situation Conduct :=
  { source := ustav "čl. 17 st. 2"
    scope := fun s => Unjustified s ∧ s.timelyClaimWithDamage = true
    deontic := .duty fun _ c => c = true }

/-- An innocent person confesses, unforced, to shield a relative and is finally convicted. The relative is found out, the
proceedings are reopened and the person is finally acquitted. -/
def witness : Situation :=
  { finallyConvicted := true, innocent := true, newOutcome := .acquitted, withdrawnByAgreement := false,
    onlyJurisdiction := false, causedByOwnConfessionOrOtherwise := true, deliberately := true, forced := false,
    timelyClaimWithDamage := true }

/-- In the witness the code refuses compensation for the deliberate false confession, and the Constitution gives it to
whoever was convicted without justification, which this innocent and acquitted person was. No decision on the claim
meets both, and between a law and the Constitution nothing settles the pair. -/
theorem conflict : GenuineConflict noCompensation compensation := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ?_, ?_⟩, ?_⟩
  · exact ⟨⟨rfl, by decide, rfl, rfl⟩, rfl, rfl, rfl⟩
  · intro e he
    have : e = coercion := by simpa [noCompensation] using he
    subst this
    simp [coercion, witness]
  · exact Norm.applies_of_no_exceptions rfl ⟨⟨⟨rfl, by decide, rfl, rfl⟩, rfl, rfl⟩, rfl⟩
  · intro c hc
    exact Bool.noConfusion (hc.1.symm.trans hc.2)
  · exact unsettled_of_rank_ne (by decide) id id

/-- The first reading not taken: a conviction the person deliberately brought about is not 'neopravdana'. -/
def compensationNotSelfCaused : Norm Situation Conduct :=
  { compensation with
    scope := fun s => compensation.scope s ∧
      ¬ (s.causedByOwnConfessionOrOtherwise = true ∧ s.deliberately = true) }

/-- Control: on that reading nothing collides. Against it: čl. 408 itself, under the heading 'Накнада штете због
неоправдане осуде', calls the conviction unjustified and then takes the compensation away. -/
theorem no_collision_if_self_caused_is_justified : ¬ GenuineConflict noCompensation compensationNotSelfCaused :=
  fun ⟨_, hc, _⟩ => hc.2.1.1.2 ⟨hc.1.1.2.1, hc.1.1.2.2.1⟩

/-- The second reading not taken: 'zakonom utvrđena' covers compensation too, so the law may leave cases out. -/
def compensationAsLawProvides : Norm Situation Conduct :=
  { compensation with
    exceptions := [{ source := zkp "čl. 408 st. 2", holds := noCompensation.applies }] }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_law_sets_conditions : ¬ GenuineConflict noCompensation compensationAsLawProvides :=
  fun ⟨_, hc, _⟩ => hc.2.1.2 _ (List.Mem.head _) hc.1

end BihLaw.Findings.Bih3763CrossCheck
