import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2747 (rejected): planting trees and shrubs in the flood area with the consent of the water authority: čl. 96 st. 2 tač. 1 is the other rule that čl. 96 st. 1 tač. 1 makes room for

Decided in MH-1975. FBiH Zakon o vodama, Službene novine Federacije BiH 70/06 (no amendment found).

**The text.**
* čl. 96 st. 1 tač. 1: forbidden 'na odbrambenom nasipu, odnosno obodnom kanalu i inundacionom području kopati zemlju, saditi drveće i grmlje, pobijati kolje i druge predmete, kao i
  postavljati rampe, ako ovim Zakonom nije drugačije određeno;'
* čl. 96 st. 2 tač. 1: 'Zabranjeno je, bez pisane saglasnosti nadležnog organa za vode: 1. u inundacionom području saditi drveće i grmlje, sjeći drveće i krčiti rastinje;'

**Why it is no finding.** Tač. 1 of st. 1 gives way where the act provides otherwise, and st. 2 does so for planting in the flood area with the written consent: `settled`. Two inferences:
* **The proviso covers the whole item, not only the ramps.** It stands after a comma at the end of one list joined by 'kao i'. The act has no other provision on putting up ramps (the word
  comes back only in tač. 9, on damaging them), so a proviso for the ramps alone would refer to nothing.
* **St. 2 allows planting with the consent.** It forbids it only 'bez pisane saglasnosti'; were it forbidden anyway, those words would have no effect for planting.

**Controls.** Without the proviso the two collide (`collide`); compared for planting, the rule with the consent is still the narrower and prevails (`settled_by_specialis_for_planting`). The conflict
would be genuine only with the proviso confined to the ramps **and** st. 2 compared with the felling it also covers (`conflict_if_ramps_only_and_whole`).
Tač. 15 of st. 1 (trees within 10 metres of the high-water line) has no such proviso; it is not part of this claim, and the witness stands outside that strip.
-/

namespace BihLaw.Findings.Bih2747

open BihLaw

inductive Place where
  /-- 'odbrambeni nasip, odnosno obodni kanal' -/
  | embankmentOrCanal
  /-- 'inundaciono područje', outside the strips of tač. 3 to 6 and 15 -/
  | floodArea
  deriving DecidableEq, Repr

inductive Work where
  | plant
  | dig
  | putUpRamp
  | fell
  deriving DecidableEq, Repr

structure Case where
  place : Place
  work : Work
  /-- 'pisana saglasnost nadležnog organa za vode' -/
  consent : Bool
  deriving DecidableEq, Repr

/-- The person does the work or does not. -/
abbrev Conduct := Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o vodama",
    gazette := "Službene novine Federacije BiH 70/06", article }

/-- čl. 96 st. 2 tač. 1 (quoted above): with the written consent, planting and felling in the flood area are allowed. -/
def withConsent : Norm Case Conduct :=
  { source := src "čl. 96 st. 2 tač. 1"
    scope := fun s => s.place = .floodArea ∧ (s.work = .plant ∨ s.work = .fell) ∧ s.consent = true
    deontic := .permission fun _ c => c = true }

/-- čl. 96 st. 1 tač. 1 without its proviso: digging, planting and ramps at the three places. -/
def banBare : Norm Case Conduct :=
  { source := src "čl. 96 st. 1 tač. 1"
    scope := fun s => s.work = .dig ∨ s.work = .plant ∨ s.work = .putUpRamp
    deontic := .duty fun _ c => c = false }

/-- čl. 96 st. 1 tač. 1 as written: it yields 'ako ovim Zakonom nije drugačije određeno', here to čl. 96 st. 2 tač. 1. -/
def ban : Norm Case Conduct := { banBare with yields := fun s => s = withConsent.source }

/-- A farmer plants poplars in the flood area with the written consent. -/
def witness : Case := { place := .floodArea, work := .plant, consent := true }

/-- Felling with the consent: only st. 2. -/
def felling : Case := { witness with work := .fell }

/-- Planting without the consent: both paragraphs forbid it. -/
def noConsent : Case := { witness with consent := false }

theorem not_narrower : ¬ MoreSpecific ban withConsent :=
  not_moreSpecific_of (t := noConsent) (Or.inr (Or.inl rfl)) (fun h => Bool.noConfusion h.2.2)

/-- By the proviso the rule with the consent prevails. -/
theorem settled : Settled withConsent ban := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_narrower hp.2.2
  | posterior => exact hp.2.2.1 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (Nat.lt_irrefl _)
    · cases h
    · exact h

theorem not_genuine : ¬ GenuineConflict withConsent ban :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Controls -/

/-- Without the proviso the two collide on the poplars. -/
theorem collide : Collide withConsent banBare witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl rfl)),
    true, rfl, fun h => Bool.noConfusion h⟩

/-- St. 2 tač. 1 for planting alone. -/
def plantingWithConsent : Norm Case Conduct :=
  { withConsent with scope := fun s => s.place = .floodArea ∧ s.work = .plant ∧ s.consent = true }

/-- Even without the proviso it is the narrower rule on planting. -/
theorem settled_by_specialis_for_planting : Settled plantingWithConsent banBare :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr (Or.inl h.2.1), noConsent, Or.inr (Or.inl rfl), fun h => Bool.noConfusion h.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The reading not taken: the proviso for the ramps only, and st. 2 compared with the felling as well. -/
theorem conflict_if_ramps_only_and_whole : GenuineConflict withConsent banBare :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := felling) ⟨rfl, Or.inr rfl, rfl⟩
        (fun h => h.elim (fun h => Work.noConfusion h) (fun h => h.elim (fun h => Work.noConfusion h) (fun h => Work.noConfusion h))))
      (not_moreSpecific_of (t := noConsent) (Or.inr (Or.inl rfl)) (fun h => Bool.noConfusion h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2747
