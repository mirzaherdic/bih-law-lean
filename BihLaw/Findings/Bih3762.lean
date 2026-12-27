import BihLaw.Findings.Bih3756

/-!
# BIH-3762: no compensation for a person whose improper conduct led to an unlawful detention (RS Zakon o krivičnom postupku čl. 412 st. 3) vs the right of everyone unlawfully and groundlessly deprived of liberty (Ustav Republike Srpske čl. 17 st. 2)

Formalized in MH-2479; the witness's words changed in the cross-check (MH-2563).

**The code**, čl. 412: st. 1 'Право на накнаду штете припада и лицу које: … в) је усљед грешке или незаконитог рада органа неосновано лишено слободе …'. St. 3 'Накнада штете не припада лицу које је својим недопуштеним поступцима проузроковало лишење
слободе. У случајевима из става 1. тачка а) овог члана искључено је право на накнаду штете иако су постојале околности …'. Čl. 409 st. 1 and 2 (with čl. 412 st. 4): three years, and first to the Ministry of Justice.

**The Constitution**, čl. 17 st. 2: 'Lice koje je neopravdano osuđeno ili nezakonito i bez osnova lišeno slobode, ima pravo na rehabilitaciju, naknadu štete, javno izvinjenje i druga zakonom utvrđena prava.' Two conditions, 'nezakonito i bez osnova',
both in `scope`. No exception for conduct. 'Zakonom utvrđena' goes with the other rights; a law may lay down only the manner of using a right (čl. 49 st. 2).

**Readings of st. 3** (`Reading`):
* `.every`, the theorem's: its first sentence has no limit, while the second names 'став 1. тачка а)' and adds a bar for that case only. So the first covers tač. v too.
* `.lawfulOnly`: where the authority broke the law, its error and not the conduct 'caused' the detention. Then nothing collides (`no_collision_if_lawful_only`). This is the main objection. The text does not say so: both can be causes, since without the
  conduct nobody would have asked for the detention.
-/

namespace BihLaw.Findings.Bih3762

open Bih3756 (zkpSource ustavSource unsettled prevails)

/-- A claim for compensation for a deprivation of liberty. -/
structure Claim where
  /-- by an unlawful act of the authorities -/
  unlawful : Bool
  /-- without grounds -/
  groundless : Bool
  /-- the person's own improper conduct led to it (čl. 412 st. 3) -/
  ownImproperConduct : Bool
  damage : Bool
  /-- made in time and first to the Ministry of Justice (čl. 409) -/
  properlyClaimed : Bool
  deriving Repr

/-- Whether compensation is granted. -/
abbrev Granted := Bool

inductive Reading where
  | every
  | lawfulOnly
  deriving Repr, DecidableEq

/-- ZKP čl. 412 st. 3, first sentence (quoted above). Compliant: no compensation. -/
def exclusion (r : Reading) : Norm Claim Granted :=
  { source := zkpSource "čl. 412 st. 3"
    scope := fun s => s.properlyClaimed = true ∧ s.ownImproperConduct = true ∧ (r = .lawfulOnly → s.unlawful = false)
    deontic := .duty fun _ c => c = false }

/-- Constitution čl. 17 st. 2 (quoted above), for a claim properly made and with damage. Compliant: compensation is granted. -/
def right : Norm Claim Granted :=
  { source := ustavSource "čl. 17 st. 2"
    scope := fun s => s.properlyClaimed = true ∧ s.unlawful = true ∧ s.groundless = true ∧ s.damage = true
    deontic := .duty fun _ c => c = true }

def witness : Claim := ⟨true, true, true, true, true⟩

theorem law_applies : (exclusion .every).applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun h => Reading.noConfusion h⟩

theorem const_applies : right.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

/-- The witness in words: a person did something a regulation forbids as a misdemeanour, which is improper but no criminal offence. They were detained for it although there was no well-founded suspicion that they had committed an offence, which čl. 197 st. 1 requires: unlawfully and without
grounds. They suffered damage and claim compensation in time. ZKP čl. 412 st. 3 has it refused because their conduct led to the detention; the Constitution has it granted. -/
theorem conflict : GenuineConflict (exclusion .every) right := by
  refine ⟨witness, ⟨law_applies, const_applies, ?_⟩, unsettled rfl rfl id id⟩
  intro c hc
  exact Bool.noConfusion (hc.1.symm.trans hc.2)

theorem constitution_prevails : Prevails right (exclusion .every) witness :=
  prevails rfl rfl rfl id id const_applies law_applies

/-! ## Controls -/

/-- If st. 3 leaves out detentions the authorities got wrong, nothing collides. -/
theorem no_collision_if_lawful_only (s : Claim) : ¬ Collide (exclusion .lawfulOnly) right s :=
  fun h => Bool.noConfusion ((h.1.1.2.2 rfl).symm.trans h.2.1.1.2.1)

/-- A lawful detention: čl. 17 st. 2 gives no right and st. 3 is free to refuse. -/
theorem no_collision_if_lawful (r : Reading) (s : Claim) (h : s.unlawful = false) : ¬ Collide (exclusion r) right s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.1)

end BihLaw.Findings.Bih3762
