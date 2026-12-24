import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0985, cross-check (MH-1204)

Second formalization, written without reading `BihLaw.Findings.Bih0985` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1204 and the text in `corpus/`.

**Is the cantonal threshold a bar?** Čl. 66 st. 1 repeats the parents' right without a threshold, and st. 5 alone could
be read as saying only where a council *must* be formed. St. 6 excludes that: with fewer groups the council's role
"mijenja se općim roditeljskim sastankom", so there is no council there.

**Does the framework law leave the threshold to the canton?** Čl. 38 st. 2 leaves only "način i procedura osnivanja i
rada" to the institution's general act, and čl. 35 st. 1 procedures and the competence of bodies to the laws of the
authorities. Neither lets them take the right away from the parents of some institutions; čl. 3 obliges the cantons to
respect the law's norms. Čl. 36 st. 2 and 3 also presuppose a parents' council in every public institution.
-/

namespace BihLaw.Findings.Bih0985CrossCheck

open BihLaw

/-- A preschool institution whose parents want a parents' council. -/
structure Situation where
  /-- a registered preschool institution, public or private -/
  preschool : Bool
  /-- it is in Zeničko-dobojski kanton -/
  inCanton : Bool
  /-- number of 'odgojne grupe' -/
  groups : Nat
  /-- it already existed when the cantonal law entered into force -/
  existing : Bool
  day : Nat
  deriving DecidableEq, Repr

inductive Conduct where
  /-- the parents found a parents' council and elect its members, with the institution's help -/
  | foundCouncil
  /-- no council; a general parents' meeting takes its role -/
  | generalMeeting
  deriving DecidableEq, Repr

def zdk (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o predškolskom odgoju i obrazovanju"
    gazette := "Službene novine Zeničko-dobojskog kantona 12/26", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 88/07", article }

/-- Framework law čl. 38 st. 1: "Roditelji imaju pravo osnovati vijeće roditelja, a predškolska ustanova ima obavezu da
im u tome pomogne. Članove ovog vijeća biraju roditelji." For every preschool institution, whatever its size; čl. 53
st. 2: private ones too. A right, so not founding one is lawful as well. -/
def rightToCouncil : Norm Situation Conduct :=
  { source := okvirni "čl. 38 st. 1"
    enacted := 20071121
    scope := fun s => 20071121 ≤ s.day ∧ s.preschool = true
    deontic := .permission fun _ _ => True }

/-- Cantonal čl. 83 st. 1: institutions align their organisation and acts "u roku od šest mjeseci" from the law's entry
into force (6. 6. 2026). -/
def alignmentPeriod : Exception Situation :=
  { source := zdk "čl. 83 st. 1", holds := fun s => s.existing = true ∧ s.day ≤ 20261206 }

/-- Cantonal čl. 66 st. 5: "Vijeće roditelja se formira u predškolskim ustanovama koje imaju minimalno tri odgojne
grupe."; st. 6: "U ustanovama s manjim brojem grupa uloga Vijeća roditelja mijenja se općim roditeljskim sastankom."
In force from 6. 6. 2026 (čl. 87); public and private institutions (čl. 85 st. 1). -/
def noCouncilBelowThree : Norm Situation Conduct :=
  { source := zdk "čl. 66 st. 5 i 6"
    enacted := 20260606
    scope := fun s => 20260606 ≤ s.day ∧ s.preschool = true ∧ s.inCanton = true ∧ 0 < s.groups ∧ s.groups < 3
    exceptions := [alignmentPeriod]
    deontic := .duty fun _ c => c = .generalMeeting }

/-- Wherever both govern, they collide: in every institution of the canton with one or two groups. -/
theorem collide_everywhere (s : Situation) (hs : rightToCouncil.applies s) (hz : noCouncilBelowThree.applies s) :
    GenuineConflictAt rightToCouncil noCouncilBelowThree s :=
  ⟨⟨hs, hz, .foundCouncil, trivial, by simp⟩,
    unsettled_of_order_ne (by simp [rightToCouncil, noCouncilBelowThree, zdk, okvirni]) id id⟩

/-- A two-group institution after the alignment period. -/
def witness : Situation :=
  { preschool := true, inCanton := true, groups := 2, existing := true, day := 20261224 }

/-- Witness: the parents of a preschool institution with two groups want to found a parents' council. The framework law
gives them the right in every institution; the cantonal law forms councils only from three groups up and puts a general
parents' meeting in their place below that. Different legal orders, and neither law yields to the other. -/
theorem conflict : GenuineConflict rightToCouncil noCouncilBelowThree := by
  refine ⟨witness, collide_everywhere _
    (Norm.applies_of_no_exceptions rfl (by simp [rightToCouncil, witness])) ⟨by simp [noCouncilBelowThree, witness], ?_⟩⟩
  intro e he
  simp [noCouncilBelowThree] at he
  subst he
  simp [alignmentPeriod, witness]

end BihLaw.Findings.Bih0985CrossCheck
