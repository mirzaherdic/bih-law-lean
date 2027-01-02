import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2384, cross-check (MH-2194)

Second formalization, written without reading `BihLaw.Findings.Bih2384` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2194 and
`corpus/fbih/zakon-o-elektricnoj-energiji-federacije-bosne-i-hercegovine/` (Službene novine Federacije BiH 60/23, no amendment).

**The texts.**

* čl. 35 st. 1 tač. d: "Proizvođač električne energije ima obavezu da: … d) zadovoljava tehničke i pogonske uslove definisane
  tehničkim propisima i standardima, uključujući vođenje pogonske i tehničke dokumentacije". The duty both items sanction.
* čl. 6 st. 1 tač. l: an "elektroenergetski subjekt" is a legal or natural person, not a final customer, that carries out at
  least one electricity activity; production is one (čl. 9 st. 1 tač. a).
* čl. 162 st. 1 tač. d: "Novčanom kaznom od 20.000 KM do 60.000 KM kaznit će se za prekršaj elektroenergetski subjekt kao pravno
  lice ako: … d) ne zadovoljava tehničke i pogonske uslove definisane tehničkim propisima i standardima, uključujući vođenje
  pogonske i tehničke dokumentacije (član 35. stav (1) tačka d))".
* čl. 163 st. 1 tač. b: "Novčanom kaznom od 5.000 KM do 20.000 KM kaznit će se za prekršaj elektroenergetski subjekt kao pravno
  lice ako: … b)" and then the same words with the same reference.
* st. 2 of each: the responsible person, 3.000 to 9.000 KM (čl. 162) and 2.000 to 6.000 KM (čl. 163).

**Reading.** The two items have the same addressee, the same omission in the same words and the same cited duty: one
misdemeanour described twice. So čl. 24 of the FBiH Zakon o prekršajima (several misdemeanours, one joint fine) has nothing to
join, and both ranges bound the one fine. `no_collision_if_two` is the control for the other reading.

**The collision.** The ranges touch at 20.000 KM, so no two duties clash (`touching_fine`). But čl. 163 lets the court fine every
amount from 5.000 KM on, and čl. 162 forbids all below 20.000 KM: a permission against a duty.

**Mitigation.** Čl. 19 of the Zakon o prekršajima lets a fine go below the minimum where there were no graver consequences and
there are mitigating circumstances. It is written as an exception of the duty of čl. 162; the witness has none.

**Priority.** One act, one day of entry into force, equal conditions, no clause: nothing orders the two items.
-/

namespace BihLaw.Findings.Bih2384CrossCheck

open BihLaw

/-- A case before the court that fixes the fine. -/
structure Situation where
  /-- the offender is a producer of electricity and so an electricity undertaking (čl. 35, čl. 6 st. 1 tač. l) -/
  producer : Bool
  /-- the offender is a legal person ("kao pravno lice") -/
  legalPerson : Bool
  /-- it does not meet the technical and operating conditions of the technical rules and standards (čl. 35 st. 1 tač. d) -/
  conditionsNotMet : Bool
  /-- no graver consequences and mitigating circumstances (Zakon o prekršajima čl. 19) -/
  mitigation : Bool
  deriving Repr, DecidableEq

/-- The fine fixed for the omission, in KM. -/
abbrev Fine := Nat

def zee (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article }

/-- The conditions both items write: "elektroenergetski subjekt kao pravno lice", which breaches čl. 35 st. 1 tač. d. -/
def item (s : Situation) : Prop :=
  s.producer = true ∧ s.legalPerson = true ∧ s.conditionsNotMet = true

/-- FBiH Zakon o prekršajima čl. 19: "propisana kazna može se ublažiti tako što će se izreći kazna ispod najmanje mjere". -/
def mitigated : Exception Situation :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
                gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 19" }
    holds := fun s => s.mitigation = true }

/-- Čl. 163 st. 1 tač. b: the court may fix any fine from 5.000 to 20.000 KM. -/
def lighter : Norm Situation Fine :=
  { source := zee "čl. 163 st. 1 tač. b", enacted := 20230817, scope := item
    deontic := .permission fun _ f => 5000 ≤ f ∧ f ≤ 20000 }

/-- Čl. 162 st. 1 tač. d: the fine is from 20.000 to 60.000 KM, unless mitigated. -/
def heavier : Norm Situation Fine :=
  { source := zee "čl. 162 st. 1 tač. d", enacted := 20230817, scope := item, exceptions := [mitigated]
    deontic := .duty fun _ f => 20000 ≤ f ∧ f ≤ 60000 }

/-- A company that runs a power plant without the technical records the standards ask for; nothing mitigates. -/
def witness : Situation :=
  { producer := true, legalPerson := true, conditionsNotMet := true, mitigation := false }

theorem collide : Collide lighter heavier witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩, 5000, by decide, ?_⟩
  · intro e he
    simp only [heavier, List.mem_singleton] at he
    subst he
    exact fun h => absurd (show witness.mitigation = true from h) (by decide)
  · exact fun h => absurd h.1 (by decide)

/-- The company of the witness falls under both items by the same words. Čl. 163 lets the court fine it 5.000 KM; čl. 162 asks
for at least 20.000 KM. One act, equal conditions, no clause of priority: the conflict is genuine. -/
theorem conflict : GenuineConflict lighter heavier :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Only a fine of exactly 20.000 KM is in both ranges. -/
theorem touching_fine (f : Nat) :
    ((5000 ≤ f ∧ f ≤ 20000) ∧ (20000 ≤ f ∧ f ≤ 60000)) ↔ f = 20000 := by omega

/-! ## Control: two misdemeanours (the reading not taken) -/

/-- Were the two items two misdemeanours, each range would bound a fine of its own (Zakon o prekršajima čl. 24 st. 1), and any
fine čl. 163 allows could stand beside one that meets čl. 162. -/
theorem no_collision_if_two (f163 : Fine) (_ : 5000 ≤ f163 ∧ f163 ≤ 20000) :
    ∃ fines : Fine × Fine, fines.1 = f163 ∧ 20000 ≤ fines.2 ∧ fines.2 ≤ 60000 :=
  ⟨(f163, 20000), rfl, Nat.le_refl 20000, (by decide : (20000 : Nat) ≤ 60000)⟩

end BihLaw.Findings.Bih2384CrossCheck
