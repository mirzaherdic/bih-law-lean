import BihLaw.Findings.Bih3756

/-!
# BIH-3763: no compensation for a person wrongly convicted after a deliberate false confession (RS Zakon o krivičnom postupku čl. 408 st. 2) vs the right of everyone convicted without justification (Ustav Republike Srpske čl. 17 st. 2)

Formalized in MH-2479.

**The code**, čl. 408, headed 'Накнада штете због неоправдане осуде': st. 1 'Право на накнаду штете због неоправдане осуде има лице према коме је била правоснажно изречена кривична санкција …, а касније је поводом ванредног правног лијека … правоснажном
пресудом ослобођен од оптужбе, …'. St. 2 'Осуђени нема право на накнаду штете ако је својим лажним признањем или на други начин намјерно проузроковао своју осуду, осим ако је на то био принуђен.' Coercion is an `Exception`. Čl. 409: three years, and first
to the Ministry of Justice.

**The Constitution**, čl. 17 st. 2: 'Lice koje je neopravdano osuđeno …, ima pravo na rehabilitaciju, naknadu štete, javno izvinjenje i druga zakonom utvrđena prava.' No exception for the person's own part; a law may lay down only the manner of using a
right (čl. 49 st. 2).

**Readings of 'neopravdano osuđeno'** (`Reading`):
* `.setAside`, the theorem's: a conviction later replaced by an acquittal. The code uses the word so: st. 1 defines 'неоправдана осуда' without a look at the person's conduct, and st. 2 takes the right away from someone who would otherwise have it.
* `.notSelfInflicted`: a conviction the person brought about on purpose is not without justification as far as the state is concerned. Then nothing collides (`no_collision_if_self_inflicted_excluded`). This is the main objection: it follows a general
  principle, that nobody claims damage they caused on purpose. The Constitution does not state it.
-/

namespace BihLaw.Findings.Bih3763

open Bih3756 (zkpSource ustavSource unsettled prevails)

/-- A claim for compensation for a conviction. -/
structure Claim where
  /-- finally convicted, and later finally acquitted on an extraordinary remedy (čl. 408 st. 1) -/
  acquittedLater : Bool
  /-- the person caused the conviction on purpose, by a false confession or otherwise (čl. 408 st. 2) -/
  causedOnPurpose : Bool
  /-- they were coerced to do so (čl. 408 st. 2) -/
  coerced : Bool
  damage : Bool
  /-- made in time and first to the Ministry of Justice (čl. 409) -/
  properlyClaimed : Bool
  deriving Repr

/-- Whether compensation is granted. -/
abbrev Granted := Bool

inductive Reading where
  | setAside
  | notSelfInflicted
  deriving Repr, DecidableEq

/-- ZKP čl. 408 st. 2 (quoted above). Compliant: no compensation. -/
def exclusion : Norm Claim Granted :=
  { source := zkpSource "čl. 408 st. 2"
    scope := fun s => s.properlyClaimed = true ∧ s.acquittedLater = true ∧ s.causedOnPurpose = true
    exceptions := [{ source := zkpSource "čl. 408 st. 2", holds := fun s => s.coerced = true }]
    deontic := .duty fun _ c => c = false }

/-- Constitution čl. 17 st. 2 (quoted above), for a claim properly made and with damage. Compliant: compensation is granted. -/
def right (r : Reading) : Norm Claim Granted :=
  { source := ustavSource "čl. 17 st. 2"
    scope := fun s => s.properlyClaimed = true ∧ s.acquittedLater = true ∧ s.damage = true ∧ (r = .notSelfInflicted → s.causedOnPurpose = false)
    deontic := .duty fun _ c => c = true }

def witness : Claim := ⟨true, true, false, true, true⟩

theorem law_applies : exclusion.applies witness := ⟨⟨rfl, rfl, rfl⟩, by simp [exclusion, witness]⟩

theorem const_applies : (right .setAside).applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, fun h => Reading.noConfusion h⟩

/-- The witness in words: a parent, not pressed by anyone, confesses to the offence of their child, is convicted and serves the sentence. The case is reopened and the parent is finally acquitted. They suffered damage and claim compensation in time. ZKP
čl. 408 st. 2 has it refused; the Constitution gives everyone convicted without justification a right to it. -/
theorem conflict : GenuineConflict exclusion (right .setAside) := by
  refine ⟨witness, ⟨law_applies, const_applies, ?_⟩, unsettled rfl rfl id id⟩
  intro c hc
  exact Bool.noConfusion (hc.1.symm.trans hc.2)

theorem constitution_prevails : Prevails (right .setAside) exclusion witness :=
  prevails rfl rfl rfl id id const_applies law_applies

/-! ## Controls -/

/-- If a self-inflicted conviction is not 'neopravdana', nothing collides. -/
theorem no_collision_if_self_inflicted_excluded (s : Claim) : ¬ Collide exclusion (right .notSelfInflicted) s :=
  fun h => Bool.noConfusion ((h.2.1.1.2.2.2 rfl).symm.trans h.1.1.2.2)

/-- A coerced confession: the code keeps the right too. -/
theorem no_collision_if_coerced (r : Reading) (s : Claim) (h : s.coerced = true) : ¬ Collide exclusion (right r) s :=
  not_collide_of_defeated_left ⟨_, List.Mem.head _, h⟩

end BihLaw.Findings.Bih3763
