import BihLaw.Findings.Bih1633

/-!
# BIH-1643 (rejected): a height difference of a storey inside a building: the lift mandatory (FBiH Uredba 48/09 čl. 12 st. 2) and a vertical platform for any difference over 120 cm not solved by a lift (čl. 13 st. 1)

Examined in MH-1210. Uredba o prostornim standardima … (Službene novine Federacije BiH 48/09, 99/14).
* čl. 9: for differences of level 'mogu se koristiti' ramp, stairs, lift, vertical platform and inclined platform.
* čl. 12 st. 1: 'Lift se koristi kao uvjet pristupačnosti za potrebe savladavanja visinske razlike.' St. 2: 'Obavezno se primjenjuje za svladavanje
  visinske razlike od minimalno jedne etaže u unutrašnjem prostoru.'
* čl. 13 st. 1: 'Vertikalno podizna platforma se koristi kao uvjet pristupačnosti za potrebe savladavanja visinske razlike veće od 120 cm u
  unutrašnjem ili vanjskom prostoru, kada se isto ne rješava pristupačnim liftom ili drugim uvjetima pristupačnosti propisanim ovom Uredbom.'

**Why rejected: čl. 12 st. 2 is the special rule.** Čl. 13 speaks of every difference over 120 cm, inside or outside; čl. 12 st. 2 only of one of a
storey or more, inside. A storey is higher than 120 cm, so the lift's case is a strictly narrower part of the platform's, in the same act: *lex
specialis* settles the pair (`settled`).
* 'kada se isto ne rješava pristupačnim liftom' describes how the investor solves the difference. That is the very conduct čl. 12 st. 2 commands, so
  it is part of the conduct here, not of the situation. A rule for the case that there is no lift is no leave to go without one where it is
  mandatory.
* Čl. 13 keeps a field of its own: inside from 120 cm to below a storey, and every such difference outside (`platform_keeps_its_field`). Čl. 39
  st. 3 counts on a platform in place of a lift there, between levels of a public pedestrian area.
* Were the choice free under čl. 13, 'obavezno' in čl. 12 st. 2 would bind nobody. Čl. 9 ('mogu se koristiti') and čl. 7 st. 2 (the most
  favourable solution) are the general rules beside it.

**BIH-1651**, the same question in the decree of Kanton 10, is another case: there the lift is mandatory from 120 cm, exactly where the platforms
begin, so without the opposite reading the articles on platforms would never apply.

**The reading not taken.** With the clause as a fact of the situation the two conditions cross, and the pair would be a genuine conflict
(`conflict_if_fact`). On it the finding should be reopened.

Čl. 14 st. 1 (the inclined platform where the matter 'ne može' be solved by a lift) is not decided here: it is for the case that a lift is
impossible, which čl. 12 does not speak of.
-/

namespace BihLaw.Findings.Bih1643

open BihLaw
open Bih1633 (decreeSource)

/-- A height difference at a building of the decree. -/
structure Difference where
  riseCm : Nat
  /-- number of storeys it spans. -/
  storeys : Nat
  /-- 'u unutrašnjem prostoru' -/
  inside : Bool
  /-- used only by the reading not taken: that no lift or other element solves the difference is given. -/
  notSolvedOtherwise : Bool
  /-- a storey is higher than 120 cm. -/
  storey_high : 1 ≤ storeys → 120 < riseCm

/-- How it is solved. -/
structure Solution where
  lift : Bool
  platform : Bool
  deriving DecidableEq, Repr

/-- Čl. 12 st. 2 (quoted above). Conditions encoded: at least one storey, inside. Compliant: there is a lift. -/
def liftMandatory : Norm Difference Solution :=
  { source := decreeSource "čl. 12 st. 2", enacted := 20090804
    scope := fun d => 1 ≤ d.storeys ∧ d.inside = true
    deontic := .duty fun _ c => c.lift = true }

/-- Čl. 13 st. 1 (quoted above). Condition encoded: over 120 cm, inside or outside. Allowed: a platform where the difference is not solved by a
lift. -/
def platformAllowed : Norm Difference Solution :=
  { source := decreeSource "čl. 13 st. 1", enacted := 20090804
    scope := fun d => 120 < d.riseCm
    deontic := .permission fun _ c => c.platform = true ∧ c.lift = false }

/-- One storey of 3 m inside. -/
def storey : Difference :=
  { riseCm := 300, storeys := 1, inside := true, notSolvedOtherwise := true, storey_high := fun _ => by decide }

/-- 150 cm between two levels of a pedestrian area. -/
def outside : Difference :=
  { riseCm := 150, storeys := 0, inside := false, notSolvedOtherwise := true, storey_high := fun h => absurd h (by decide) }

/-- The wording does collide: what removes the defect is the priority. -/
theorem collide : Collide platformAllowed liftMandatory storey :=
  ⟨Norm.applies_of_no_exceptions rfl (by decide : 120 < 300), Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩,
    ⟨false, true⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩

/-- Čl. 12 st. 2 prevails as the special rule. -/
theorem settled : Settled liftMandatory platformAllowed :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun d h => d.storey_high h.1, outside, (by decide : 120 < 150), fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict platformAllowed liftMandatory :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- Outside, čl. 13 governs and čl. 12 st. 2 does not. -/
theorem platform_keeps_its_field : platformAllowed.applies outside ∧ ¬ liftMandatory.applies outside :=
  ⟨Norm.applies_of_no_exceptions rfl (by decide : 120 < 150), fun h => Bool.noConfusion h.1.2⟩

/-! ## The reading not taken -/

/-- Čl. 13 st. 1 with 'kada se isto ne rješava …' as a condition of the situation. -/
def platformAsFact : Norm Difference Solution :=
  { platformAllowed with scope := fun d => 120 < d.riseCm ∧ d.notSolvedOtherwise = true }

/-- One storey inside, solved otherwise. -/
def storeySolved : Difference := { storey with notSolvedOtherwise := false }

/-- On that reading the conditions cross, no rule settles the pair, and a platform without a lift is allowed by one article and forbidden by the
other. -/
theorem conflict_if_fact : GenuineConflict platformAsFact liftMandatory :=
  ⟨storey, ⟨Norm.applies_of_no_exceptions rfl ⟨(by decide : 120 < 300), rfl⟩, collide.2.1, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := outside) ⟨(by decide : 120 < 150), rfl⟩ fun h => Bool.noConfusion h.2)
      (not_moreSpecific_of (t := storeySolved) ⟨(by decide : 1 ≤ 1), rfl⟩ fun h => Bool.noConfusion h.2)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih1643
