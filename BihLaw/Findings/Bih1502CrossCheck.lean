import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1502, cross-check (MH-1416)

Second formalization, written without reading `BihLaw.Findings.Bih1502` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1416 and the texts in `corpus/`.

**The texts.**

* Canton, čl. 152 st. 1, 2, 4: "Na rješenje županijskog inspektora o naloženim upravnim mjerama može se izjaviti žalba …"; "O
  žalbi rješava županijsko ministarstvo iz upravne oblasti na koju se odnosi inspekcijski nadzor ako zakonom nije određeno da o
  žalbi rješava drugo županijsko tijelo uprave."; the same for a conclusion open to appeal.
* Canton, čl. 60 st. 1 tač. b: the cantonal environmental inspection oversees "provođenje federalnih zakona i drugih federalnih
  propisa, u dijelu koji je prenesen u nadležnost Županije"; čl. 149 st. 5 and čl. 164 st. 3 (money to the budget of the level
  whose regulation was enforced) confirm that the procedure of this law covers such supervision.
* FBiH, čl. 137 st. 2: "O žalbi na rješenje i zaključak kantonalnog inspektora koje je doneseno po federalnim ili propisima BiH
  rješava direktor Federalne uprave." ZUP čl. 224 st. 4 says the same in general: the competent federal body decides.

**Readings.** Čl. 152 st. 2 makes no difference by the regulation applied. Its reservation covers only another *cantonal* body
('drugo županijsko tijelo uprave'), which the director of a federal administration is not. An appeal is decided by one
second-instance body, so each article names the only one.
-/

namespace BihLaw.Findings.Bih1502CrossCheck

open BihLaw

/-- Whose inspector carries out the supervision. -/
inductive Level where
  | federal
  | cantonal
  deriving Repr, DecidableEq

/-- Whose regulation the supervision enforces. -/
inductive Regulation where
  | federalOrState
  | cantonal
  deriving Repr, DecidableEq

/-- An appeal against an act of an inspector. -/
structure Situation where
  inspector : Level
  regulation : Regulation
  /-- the act orders administrative measures, or is a conclusion open to appeal (canton čl. 152 st. 1 and 4) -/
  appealable : Bool
  /-- a law names another cantonal administrative body for the appeal (canton čl. 152 st. 2) -/
  otherCantonalBodyNamed : Bool
  deriving Repr, DecidableEq

/-- Who decides the appeal. -/
inductive Decider where
  | cantonalMinistry
  | otherCantonalBody
  | directorFederalAdministration
  deriving Repr, DecidableEq

/-- Where the exception is written. -/
def exceptionSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o inspekcijama Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article := "čl. 152 st. 2" }

/-- Canton čl. 152 st. 2, with its reservation as an exception. -/
def cantonal : Norm Situation Decider where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o inspekcijama Županije Zapadnohercegovačke"
      gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article := "čl. 152 st. 2" }
  enacted := 20090326
  scope s := s.inspector = .cantonal ∧ s.appealable = true
  exceptions := [⟨exceptionSource, fun s => s.otherCantonalBodyNamed = true⟩]
  deontic := .duty fun _ c => c = .cantonalMinistry

/-- FBiH čl. 137 st. 2: a decision or conclusion of a cantonal inspector under federal or BiH regulations. -/
def federal : Norm Situation Decider where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o inspekcijama Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article := "čl. 137 st. 2" }
  enacted := 20140911
  scope s := s.inspector = .cantonal ∧ s.regulation = .federalOrState ∧ s.appealable = true
  deontic := .duty fun _ c => c = .directorFederalAdministration

/-- A cantonal environmental inspector orders a measure under a federal law; no law names another cantonal body. -/
def witness : Situation := ⟨.cantonal, .federalOrState, true, false⟩

/-- The witness falls under čl. 152 (a cantonal inspector's decision on measures) and under čl. 137 st. 2 (made under a federal
law). The ministry and the federal director cannot both be the body that decides. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl⟩, by simp [cantonal, witness]⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, by
      intro c h
      have h1 : c = Decider.cantonalMinistry := h.1
      have h2 : c = Decider.directorFederalAdministration := h.2
      rw [h1] at h2
      cases h2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: under cantonal regulations čl. 137 st. 2 does not apply and nothing collides. -/
theorem no_collision_cantonal_regulation (s : Situation) (h : s.regulation = .cantonal) : ¬ Collide cantonal federal s := by
  intro ⟨_, hb, _⟩
  have := hb.1.2.1
  rw [h] at this
  cases this

end BihLaw.Findings.Bih1502CrossCheck
