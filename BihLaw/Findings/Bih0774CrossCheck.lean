import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0774, cross-check (MH-1132)

Second formalization, written without reading `BihLaw.Findings.Bih0774` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the text in `corpus/`: Zakon o visokom obrazovanju u
Hercegovačko-neretvanskom kantonu (Službene novine Hercegovačko-neretvanskog kantona 4/12).

* čl. 18 st. 1: an institution may start work "ako ispunjava kriterije, standarde i normative za visoko obrazovanje
  ( u daljem tekstu: Standardi i normativi) koje propisuje Vlada"; st. 2: "Standarde i normative iz stava 1. ovog
  člana donosi Vlada." ('Vlada' is the Government of the canton, čl. 14 st. 8.)
* čl. 129 st. 1: "Ministarstvo će u roku dvanaest (12) mjeseci od dana stupanja na snagu ovog Zakona donijeti
  propise o: … b) kriterijima, standardima i normativima (član 18. ovog Zakona); c) akreditaciji visokoškolskih
  ustanova (član 27. ovog Zakona); …" ('Ministarstvo': čl. 14 st. 5.) In the points around b) the Ministry is the
  body the main articles name too (čl. 15 st. 5, čl. 27 st. 5).
* čl. 139 st. 2: earlier regulations apply until those of čl. 129 are adopted; it moves no competence.

**Readings.**

* 'Donosi Vlada' is exclusive: 'Standardi i normativi' are by definition those the Government prescribes. An act on
  them adopted by the Ministry does not honour čl. 18, whether or not the Government adopts another.
* 'Ministarstvo će … donijeti propise' is a duty to adopt, not to prepare or propose a text for the Government.
* The twelve months are the time for complying, not a condition: the Ministry stays bound after them.
* *Lex specialis.* čl. 129 st. 1 tač. b) names the very regulation of čl. 18 ('član 18. ovog Zakona') and gives no
  special case with another adopter. The sentence as a whole covers the first implementing regulations on all its
  subjects; čl. 18 covers the Standards whenever adopted, later changes included. The conditions cross (`conflict`).
  Taken point by point, both norms name the same regulation and their conditions are equal (`conflict_point_b`).
  Neither is narrower in either form.
-/

namespace BihLaw.Findings.Bih0774CrossCheck

open BihLaw

/-- The subjects of čl. 129 st. 1, the one at issue and the rest. -/
inductive Subject where
  /-- "kriterijima, standardima i normativima (član 18. ovog Zakona)" -/
  | standards
  /-- another subject of the list, as "akreditaciji visokoškolskih ustanova (član 27. ovog Zakona)" -/
  | other
  deriving Repr, DecidableEq

/-- A regulation to be adopted under the act. -/
structure Regulation where
  subject : Subject
  /-- the first one, called for by the act's entry into force (čl. 129), not a later change -/
  implementing : Bool

/-- Who adopts it, and when (months from the act's entry into force). -/
structure Adoption where
  byGovernment : Bool
  byMinistry : Bool
  month : Nat

def hnk (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law
    act := "Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/12", article }

/-- čl. 18 st. 1 and 2: the Standards are adopted by the Government, and by no one else. -/
def government : Norm Regulation Adoption :=
  { source := hnk "čl. 18 st. 2"
    scope := fun r => r.subject = .standards
    deontic := .duty fun _ a => a.byGovernment = true ∧ a.byMinistry = false }

/-- čl. 129 st. 1: the Ministry adopts the implementing regulations on the listed subjects within twelve months. -/
def ministry : Norm Regulation Adoption :=
  { source := hnk "čl. 129 st. 1 tač. b"
    scope := fun r => r.implementing = true
    deontic := .duty fun _ a => a.byMinistry = true ∧ a.month ≤ 12 }

/-- The first regulation on the criteria, standards and norms of čl. 18. -/
def witness : Regulation := { subject := .standards, implementing := true }

/-- The first Standards under the act: čl. 18 has the Government adopt them, čl. 129 the Ministry. Whoever adopts
them, one duty is broken. One act, no priority clause, crossing conditions: nothing settles it. -/
theorem conflict : GenuineConflict government ministry := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.standards, false⟩) rfl (by simp [ministry]))
      (not_moreSpecific_of (t := ⟨.other, true⟩) rfl (by simp [government]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro a ⟨⟨_, h⟩, h', _⟩
  rw [h] at h'
  cases h'

/-- tač. b) alone, read as naming the regulation of čl. 18 itself. -/
def ministryPointB : Norm Regulation Adoption :=
  { ministry with scope := fun r => r.subject = .standards }

/-- The conflict on the point-by-point reading, with equal conditions. -/
theorem conflict_point_b : GenuineConflict government ministryPointB := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro a ⟨⟨_, h⟩, h', _⟩
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih0774CrossCheck
