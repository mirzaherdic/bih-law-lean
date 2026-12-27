import BihLaw.Defeasible

/-!
# BIH-3702 (rejected): a child of 14 selling what it bought with its own earnings (RS Porodični zakon čl. 334 st. 2, čl. 94)

Porodični zakon (Službeni glasnik Republike Srpske 17/23, 27/24, 59/24, 20/25, 61/25). Formalized in MH-2458.

* Čl. 334 st. 2: 'Dijete samostalno upravlja i raspolaže imovinom koju je steklo svojim radom.'
* Čl. 94 st. 1: 'Dijete koje je navršilo 14 godina života može preduzimati pravne poslove kojima stiče isključivo prava, pravne poslove kojima ne stiče ni prava ni obaveze i pravne poslove
  manjeg značaja, kao i sve ostale pravne poslove uz prethodnu ili naknadnu saglasnost roditelja, odnosno staratelja.'
* Čl. 94 st. 2: 'Dijete koje je navršilo 15 godina života može preduzimati pravne poslove kojima upravlja i raspolaže svojom imovinom koju je steklo sopstvenim radom …'
* Čl. 94 st. 3: full capacity on majority or on a marriage the court allowed.

**Čl. 94 st. 2 fixes the age for čl. 334 st. 2.** Both speak of the same thing: a child managing and disposing of what it earned. Čl. 94 is the article on the child's legal capacity and says from
what age it can do so by legal transactions; čl. 334, on the property of minors, says whose business that property is, the child's and not the parents' (st. 3 'osim one koju je maloljetnik
stekao svojim radom'). If čl. 334 st. 2 freed such transactions at any age, the age in čl. 94 st. 2 would free nobody and exclude nobody (`age_idle_if_alone`), and a child of six could sell
its property alone. Read with the age, čl. 334 st. 2 keeps a use at every age for what is no legal transaction, as keeping and using the thing (`keeps_use`). Čl. 237 st. 2 and 267 st. 1 have
the same age of 15 for a ward's and a child's own earnings. So the limit is written as an exception of čl. 334 st. 2, and nothing collides (`not_genuine`).

This is an inference: čl. 334 does not refer to čl. 94. Read alone it would collide at 14 (`conflict_if_alone`).
-/

namespace BihLaw.Findings.Bih3702

def pz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Porodični zakon",
    gazette := "Službeni glasnik Republike Srpske 17/23, 27/24, 59/24, 20/25, 61/25", article }

/-- A child about to manage or dispose of a thing it owns. -/
structure Case where
  age : Nat
  /-- 'imovinom koju je steklo svojim radom' -/
  earned : Bool
  /-- it is done by a legal transaction ('pravni posao'), not by keeping or using the thing -/
  transaction : Bool
  /-- the transaction brings only rights, neither rights nor duties, or is of minor importance (čl. 94 st. 1) -/
  free : Bool
  /-- married with the court's permission (čl. 94 st. 3) -/
  married : Bool

inductive Act where
  | alone
  | withConsent
  deriving DecidableEq

/-- Čl. 334 st. 2 by its words alone: a child (under 18, čl. 94 st. 4) and property from its own work. -/
def ownAlone : Norm Case Act :=
  { source := pz "čl. 334 st. 2", scope := fun s => s.age < 18 ∧ s.earned = true, deontic := .permission fun _ c => c = .alone }

/-- The age of čl. 94 st. 2: below 15 the child cannot dispose of its earnings by a legal transaction on that ground. -/
def underFifteen : Exception Case :=
  { source := pz "čl. 94 st. 2", holds := fun s => s.transaction = true ∧ s.age < 15 }

/-- Čl. 334 st. 2 with that age. -/
def own : Norm Case Act := { ownAlone with exceptions := [underFifteen] }

/-- Čl. 94 st. 1, last limb: a child of 14 does all other legal transactions only with the consent of the parents or guardian. Exceptions: st. 2 (earnings from 15) and st. 3 (marriage). -/
def consent : Norm Case Act :=
  { source := pz "čl. 94 st. 1"
    scope := fun s => 14 ≤ s.age ∧ s.age < 18 ∧ s.transaction = true ∧ s.free = false
    exceptions := [{ source := pz "čl. 94 st. 2", holds := fun s => 15 ≤ s.age ∧ s.earned = true },
                   { source := pz "čl. 94 st. 3", holds := fun s => s.married = true }]
    deontic := .duty fun _ c => c = .withConsent }

/-- With the age of čl. 94 st. 2 no case falls under both. -/
theorem no_collision (s : Case) : ¬ Collide own consent s := by
  intro ⟨ha, hb, _⟩
  have h1 : ¬ (s.transaction = true ∧ s.age < 15) := ha.2 _ (List.mem_singleton.2 rfl)
  have h2 : ¬ (15 ≤ s.age ∧ s.earned = true) := hb.2 _ (List.mem_cons_self ..)
  exact h2 ⟨Nat.not_lt.1 fun h => h1 ⟨hb.1.2.2.1, h⟩, ha.1.2⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict own consent := fun ⟨s, h⟩ => no_collision s h.1

/-- With the age, čl. 334 st. 2 still lets a child of ten keep and use what it earned. -/
theorem keeps_use : own.applies ⟨10, true, false, false, false⟩ :=
  ⟨⟨by decide, rfl⟩, fun e he h => by
    rw [List.mem_singleton.1 he] at h
    exact Bool.noConfusion h.1⟩

/-! ## The reading not taken: čl. 334 st. 2 alone -/

/-- Čl. 94 st. 2 as a permission. -/
def fromFifteen : Norm Case Act :=
  { source := pz "čl. 94 st. 2", scope := fun s => 15 ≤ s.age ∧ s.age < 18 ∧ s.earned = true ∧ s.transaction = true, deontic := .permission fun _ c => c = .alone }

/-- Then čl. 94 st. 2 would allow nothing that čl. 334 st. 2 does not, and its age would decide no case: the sale it leaves out at 14 would be free too. -/
theorem age_idle_if_alone : (∀ s, fromFifteen.scope s → ownAlone.scope s) ∧ ownAlone.scope ⟨14, true, true, false, false⟩ ∧ ¬ fromFifteen.scope ⟨14, true, true, false, false⟩ :=
  ⟨fun _ h => ⟨h.2.1, h.2.2.1⟩, ⟨by decide, rfl⟩, fun h => absurd h.1 (by decide)⟩

/-- A girl of 14 sells the camera she bought with her fee. -/
def witness : Case := ⟨14, true, true, false, false⟩

/-- And the sale would be allowed by čl. 334 st. 2 and need consent under čl. 94 st. 1; the conditions cross. -/
theorem conflict_if_alone : GenuineConflict ownAlone consent := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, ⟨⟨by decide, by decide, rfl, rfl⟩, fun e he h => ?_⟩, .alone, rfl, fun h => Act.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨10, true, true, false, false⟩) ⟨by decide, rfl⟩ (fun h => absurd h.1 (by decide)))
      (not_moreSpecific_of (t := ⟨14, false, true, false, false⟩) ⟨by decide, by decide, rfl, rfl⟩ (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  rcases List.mem_cons.1 he with rfl | he
  · exact absurd h.1 (by decide)
  · rw [List.mem_singleton.1 he] at h
    exact Bool.noConfusion h

end BihLaw.Findings.Bih3702
