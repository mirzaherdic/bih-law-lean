import BihLaw.Patterns.Numeric

/-!
# BIH-2694 (rejected): child incapable of earning since before 35: the family benefit lasts as long as the incapacity (čl. 20 st. 1 tač. 2) vs the rights of the persons of that item end at 15, or 25 in schooling (čl. 37 st. 1 tač. 3)

FBiH Zakon o pravima branilaca i članova njihovih porodica (33/04 to 6/26, consolidated by the project). Decided in MH-3076.

* Čl. 20 st. 1 tač. 2 (60/24 čl. 1): 'djeca … do navršene 15. godine života, odnosno ako su na školovanju do kraja trajanja redovnog školovanja, a najkasnije do navršene 25. godine života, a ako su
  nesposobna za privređivanje - za vrijeme dok ta nesposobnost traje, pod uvjetom da je nesposobnost nastupila prije navršene 35. godine života'.
* Čl. 37 st. 1: 'Prava, prema ovom Zakonu, prestaju: … 3. licima iz člana 20. stav 1. tačka 2. kada navrše 15 godina života, odnosno 25 godina života, ako se nalaze na redovnom školovanju'.
* Čl. 34 st. 1: 'Prava, prema ovom Zakonu, mogu se koristiti dok postoje uvjeti za korištenje tih prava propisanih ovim Zakonom.'

**The words on incapacity are the exception to the age limits and prevail** (`settled`). Below the limits every child has the right already, so those words add something only past them, and there
every case of theirs is a case of čl. 37 tač. 3. If čl. 37 ended the right there too, they would never do anything (`never_usable_otherwise`). Read as the exception, both keep a use: the right
of a child able to work still ends at 15 or 25 (`age_limit_keeps_a_use`). Čl. 37 repeats the two ages of tač. 2 and čl. 34 st. 1 keeps a right while its conditions last. This is an inference:
čl. 37 does not say 'osim'. `conflict_if_side_by_side` proves the reading not taken.
-/

namespace BihLaw.Findings.Bih2694

open BihLaw BihLaw.Patterns

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article }

/-- A child (born, adopted or a stepchild) who uses the family benefit after a killed, deceased or missing veteran. -/
structure Child where
  age : Nat
  schooling : Bool
  /-- incapable of earning now -/
  incapable : Bool
  /-- age at which the incapacity arose -/
  onset : Nat
  deriving Repr

inductive Step where
  | pays
  | ends
  deriving DecidableEq, Repr

/-- 15 reached, or 25 for a child in regular schooling. -/
def pastLimit (s : Child) : Prop := if s.schooling then 25 ≤ s.age else 15 ≤ s.age

/-- 'nesposobna za privređivanje … dok ta nesposobnost traje', arisen before 35. -/
def lastingIncapacity (s : Child) : Prop := s.incapable = true ∧ s.onset < 35

/-- Čl. 37 st. 1 tač. 3: past the age limit the right ends. -/
def ageEnd : Norm Child Step :=
  { source := law "čl. 37 st. 1 tač. 3", scope := pastLimit, deontic := .duty fun _ c => c = .ends }

/-- Čl. 20 st. 1 tač. 2, the words on incapacity, where they add to the two before them: past the age limit, incapable since before 35. -/
def incapacity : Norm Child Step :=
  { source := law "čl. 20 st. 1 tač. 2", scope := fun s => lastingIncapacity s ∧ pastLimit s, deontic := .duty fun _ c => c = .pays }

/-- Incapable since birth, 16 years old, not in schooling. -/
def child : Child := { age := 16, schooling := false, incapable := true, onset := 0 }

theorem narrower : MoreSpecific incapacity ageEnd :=
  ⟨fun _ h => h.2, { child with incapable := false }, by simp [ageEnd, pastLimit, child], by simp [incapacity, lastingIncapacity, child]⟩

/-- **The right goes on while the incapacity lasts**: one act, the narrower rule, no clause the other way. -/
theorem settled : Settled incapacity ageEnd :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **BIH-2694 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict incapacity ageEnd :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The ground of the reading: wherever the words on incapacity add something, čl. 37 without an exception would end the right. -/
theorem never_usable_otherwise (s : Child) (h : incapacity.applies s) : Collide incapacity ageEnd s :=
  ⟨h, Norm.applies_of_no_exceptions rfl h.1.2, fun _ ⟨h1, h2⟩ => Step.noConfusion (h1.symm.trans h2)⟩

/-- With the incapable left out, čl. 37 still ends the right of a child of 16 who is able to work and not in schooling. -/
theorem age_limit_keeps_a_use : ∃ s, ageEnd.applies s ∧ ¬ incapacity.applies s :=
  ⟨{ child with incapable := false }, Norm.applies_of_no_exceptions rfl (by simp [ageEnd, pastLimit, child]),
    fun h => absurd h.1 (by simp [incapacity, lastingIncapacity, child])⟩

/-- The words on incapacity taken by themselves, for an incapable child of any age. -/
def incapacityAnyAge : Norm Child Step := { incapacity with scope := lastingIncapacity }

/-- Control, the reading not taken: two rules side by side, whose conditions cross (an incapable child of 10; a child of 16 able to work). -/
theorem conflict_if_side_by_side : GenuineConflict incapacityAnyAge ageEnd :=
  genuine_of_one_act (s := child)
    ⟨Norm.applies_of_no_exceptions rfl (by simp [incapacityAnyAge, lastingIncapacity, child]), Norm.applies_of_no_exceptions rfl (by simp [ageEnd, pastLimit, child]),
      fun _ ⟨h1, h2⟩ => Step.noConfusion (h1.symm.trans h2)⟩ rfl
    (t₁ := { child with age := 10 }) (t₂ := { child with incapable := false })
    (by simp [incapacityAnyAge, lastingIncapacity, child]) (by simp [ageEnd, pastLimit, child])
    (by simp [ageEnd, pastLimit, child]) (by simp [incapacityAnyAge, lastingIncapacity, child])
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2694
