import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2219: gender-based killing of a woman who is a close person, a child or pregnant: ten years of prison or long-term prison (čl. 166a st. 1) vs at least ten years or long-term prison (čl. 166 st. 2 tač. f, g). Rejected: the two punishments are the same

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1618.

The law: 'Ko učini rodno zasnovano ubistvo ženske osobe, kaznit će se kaznom zatvora od deset godina ili kaznom dugotrajnog zatvora.' (čl. 166a st. 1). 'Kaznom
zatvora najmanje deset godina ili kaznom dugotrajnog zatvora kaznit će se: … f) ko usmrti člana porodice ili blisku osobu; g) ko usmrti dijete ili trudnu ženu.' (čl. 166 st. 2).

Modelling choices.
* 'Od deset godina': exactly ten years, or from ten years up? By itself it can mean either: a sentence 'od deset godina' is one of ten years, and 'od' also opens
  every range of the act ('od jedne do osam godina'). Read here as the lower end of a range whose upper end is the general maximum of 20 years (čl. 43 st. 1):
  - a fixed term is no 'granice' within which the court could weigh the circumstances, as čl. 49 st. 1 tells it to for every offence, and it would be the only
    fixed prison term in the act;
  - čl. 166a st. 2 lists circumstances (a close person, earlier abuse, sexual violence) that tell a gender-based killing; čl. 2 st. 41 speaks of a 'teže kažnjavanje' for
    gender-based violence. With a fixed term a court that does not go to long-term prison could give ten years only, while čl. 166 st. 1 lets it give up to 20 for any
    other killing: the graver offence would have the lower prison maximum;
  - there would be a gap between ten years and 21 (čl. 43b st. 1) that nothing explains.
  The missing 'najmanje' is a slip of the text (58/25 čl. 26; čl. 25 of the same act has the word).
* So read, both provisions allow and require the same sentences, and nothing collides, whichever is special: `no_conflict`, `no_conflict_reversed`.
* On the literal reading the conflict would be genuine, since the conditions cross: `conflict_if_fixed_term`. That reading is not taken.
* A range is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay within it (čl. 49 st. 1: 'Sud će učinitelju krivičnog
  djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping ranges would not collide.
-/

namespace BihLaw.Findings.Bih2219

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- Conduct: the sentence determined for the killing. -/
inductive Sentence where
  /-- 'Kazna zatvora', in months. -/
  | prison (months : Nat)
  /-- 'Kazna dugotrajnog zatvora', in whole years (čl. 43b st. 4). -/
  | longTerm (years : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora najmanje deset godina ili kaznom dugotrajnog zatvora': ten to 20 years (čl. 43 st. 1: 'ni duža od 20 godina'), or 21 to 45 (čl. 43b st. 1). -/
def atLeastTenOrLongTerm : Sentence → Prop
  | .prison m => 120 ≤ m ∧ m ≤ 240
  | .longTerm y => 21 ≤ y ∧ y ≤ 45

/-- A person intentionally kills another. -/
structure Case where
  /-- The victim is a woman or girl (čl. 2 st. 42). -/
  woman : Bool
  /-- The killing is gender-based (čl. 166a st. 1, 2; čl. 2 st. 41). -/
  genderBased : Bool
  /-- The victim is a family member or close person (čl. 166 st. 2 tač. f; čl. 2 st. 15, 16). -/
  close : Bool
  /-- The victim is a child or a pregnant woman (čl. 166 st. 2 tač. g). -/
  childOrPregnant : Bool

/-- The conditions of čl. 166a st. 1. -/
def isFemicide (s : Case) : Prop := s.woman = true ∧ s.genderBased = true

/-- The conditions of čl. 166 st. 2 tač. f and g. -/
def isAggravated (s : Case) : Prop := s.close = true ∨ s.childOrPregnant = true

/-- čl. 166 st. 2 tač. f, g: the court may impose any sentence of the range. -/
def aggravated : Norm Case Sentence :=
  { source := kzSource "čl. 166 st. 2 tač. f, g"
    scope := isAggravated
    deontic := .permission fun _ => atLeastTenOrLongTerm }

/-- čl. 166 st. 2 tač. f, g: the court must stay within the range. -/
def aggravatedLimit : Norm Case Sentence :=
  { aggravated with deontic := .duty fun _ => atLeastTenOrLongTerm }

/-- čl. 166a st. 1, 'od deset godina' read as 'from ten years': the court must stay within the range. -/
def femicideLimit : Norm Case Sentence :=
  { source := kzSource "čl. 166a st. 1"
    scope := isFemicide
    deontic := .duty fun _ => atLeastTenOrLongTerm }

/-- čl. 166a st. 1, so read: the court may impose any sentence of the range. -/
def femicide : Norm Case Sentence :=
  { femicideLimit with deontic := .permission fun _ => atLeastTenOrLongTerm }

/-- Every sentence čl. 166 st. 2 allows is one čl. 166a allows. -/
theorem no_conflict : ¬ GenuineConflict aggravated femicideLimit := by
  intro ⟨_, ⟨_, _, _, h, hn⟩, _⟩
  exact hn h

/-- And the reverse. -/
theorem no_conflict_reversed : ¬ GenuineConflict femicide aggravatedLimit := by
  intro ⟨_, ⟨_, _, _, h, hn⟩, _⟩
  exact hn h

/-! ## The literal reading, not taken -/

/-- čl. 166a st. 1 with 'od deset godina' as a fixed term: ten years, or long-term prison. -/
def femicideFixed : Norm Case Sentence :=
  { femicideLimit with
    deontic := .duty fun _ c => match c with
      | .prison m => m = 120
      | .longTerm y => 21 ≤ y ∧ y ≤ 45 }

/-- A man kills his wife because she is a woman. -/
def witness : Case := { woman := true, genderBased := true, close := true, childOrPregnant := false }

/-- He kills a woman he does not know, for that reason: čl. 166a only. -/
def stranger : Case := { witness with close := false }

/-- A husband is killed: čl. 166 st. 2 tač. f only. -/
def husband : Case := { witness with woman := false, genderBased := false }

/-- With a fixed term, 15 years for the killing of a wife would be allowed by čl. 166 st. 2 tač. f and forbidden by čl. 166a st. 1. -/
theorem conflict_if_fixed_term : GenuineConflict aggravated femicideFixed :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .prison 180, ⟨by decide, by decide⟩, fun h => absurd (show (180 : Nat) = 120 from h) (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := husband) (Or.inl rfl) (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := stranger) ⟨rfl, rfl⟩ (fun h => h.elim Bool.noConfusion Bool.noConfusion))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2219
