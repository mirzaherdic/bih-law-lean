import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3630: light bodily injury of one's own child: a fine or up to one year (Brčko Krivični zakon čl. 170 st. 1) vs one to five years as domestic violence against a child (čl. 218 st. 4)

The Krivični zakon Brčko distrikta (19/20, consolidated text, with 3/24 and 14/24 applied in corpus/). Formalized in MH-2645.

Modelling choices.
* The blow is violence that endangers the child's bodily integrity (čl. 218 st. 1): it has injured it. No article asks for repetition.
* Čl. 218 st. 4 has two grounds: a grievous injury, and a child victim. Both are written. A grievous injury is no case of čl. 170.
* The heavier form for a partner (čl. 170 st. 2) is not met by a child: the general st. 1 applies to one's own child. Release from
  punishment after a provocation (čl. 170 st. 3) is a power about the sentence and is not met by the witness.
* Neither article is special: čl. 218 st. 4 also covers violence without injury, čl. 170 st. 1 also a stranger.
* Not taken: that čl. 218 takes every light injury in the family out of čl. 170. No words say so, and čl. 170 st. 2 itself punishes the
  light injury of a partner, a family member (čl. 2 st. 26). With such an exception nothing collides (`no_collision_if_displaced`).
* One offence described twice: the same blow, the same child, the same harm to its body. The family tie and the age are what čl. 218 adds.
* A range is read as a permission to impose any sentence within it and a duty to stay within it (čl. 49 st. 1: 'Sud će učiniocu krivičnog
  djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping ranges would not
  collide. 'Do …' starts at 30 days (čl. 43 st. 1), written as one month.
* Mitigation (čl. 50, 51) lowers a floor and never lifts a ceiling: the witness sentence of `conflict` is above a ceiling.
* Priority: one act, so *posterior* does not order the two; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3630

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- Conduct: the punishment the court fixes for the one act; prison in months (čl. 43 st. 2). -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- An intended act of one person against another. -/
structure Case where
  /-- The victim is a member of the offender's family (čl. 2 st. 26). -/
  family : Bool
  /-- The victim is under 18 (čl. 2 st. 13). -/
  child : Bool
  /-- Violence, or insolent or reckless behaviour, endangers the victim's peace, bodily integrity or mental health, or economic damage is
  done to them (čl. 218 st. 1, and with it st. 2 and 3). -/
  violence : Bool
  /-- The victim is lightly injured in body or health (čl. 170 st. 1). -/
  light : Bool
  /-- The victim is grievously injured in body or health (čl. 218 st. 4, first ground). -/
  grievous : Bool

/-- Čl. 218 st. 4: "Ako je krivičnim djelom iz stavova od 1 do 3 ovoga člana član porodice teško tjelesno ozlijeđen ili mu je zdravlje
teško narušeno, ili ako je krivično djelo iz stavova od 1 do 3 ovoga člana počinjeno prema djetetu, učinilac će se kazniti kaznom zatvora
od jedne do pet godina." Conditions encoded: domestic violence of st. 1 to 3 against a family member; a grievous injury or a child victim.
The court may impose any sentence of the range; a fine is not provided. -/
def violenceAgainstChild : Norm Case Punishment :=
  { source := kzSource "čl. 218 st. 1, st. 4"
    scope := fun s => s.violence = true ∧ s.family = true ∧ (s.grievous = true ∨ s.child = true)
    deontic := .permission fun _ c => match c with
      | .fine => False
      | .prison m => 12 ≤ m ∧ m ≤ 60 }

/-- Čl. 170 st. 1: "Ko drugog lako tjelesno povrijedi ili mu zdravlje lako naruši, kaznit će se novčanom kaznom ili kaznom zatvora do
jedne godine." Conditions encoded: a light injury and no grievous one. The court must stay within the range. -/
def lightInjury : Norm Case Punishment :=
  { source := kzSource "čl. 170 st. 1"
    scope := fun s => s.light = true ∧ s.grievous = false
    deontic := .duty fun _ c => match c with
      | .fine => True
      | .prison m => 1 ≤ m ∧ m ≤ 12 }

/-- Čl. 218 st. 4 as a duty to stay within the range. -/
def mustViolence : Norm Case Punishment :=
  { violenceAgainstChild with deontic := .duty fun _ c => match c with
      | .fine => False
      | .prison m => 12 ≤ m ∧ m ≤ 60 }

/-- Čl. 170 st. 1 as a permission. -/
def mayLight : Norm Case Punishment :=
  { lightInjury with deontic := .permission fun _ c => match c with
      | .fine => True
      | .prison m => 1 ≤ m ∧ m ≤ 12 }

/-- Witness: a father hits his son of ten and cuts his lip. -/
def witness : Case := { family := true, child := true, violence := true, light := true, grievous := false }

/-- He threatens the boy with a beating and does not touch him: čl. 218 st. 4 only. -/
def noInjury : Case := { witness with light := false }

/-- He hits a neighbour's child: čl. 170 st. 1 only. -/
def strangersChild : Case := { witness with family := false }

/-- The witness in words: a father hits his son of ten and cuts his lip. That is violence against a child of the family (čl. 218 st. 4), for
which the court may impose four years, and a light injury of another (čl. 170 st. 1), for which it may not go above one year. -/
theorem conflict : GenuineConflict violenceAgainstChild lightInjury :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [violenceAgainstChild, lightInjury, mustViolence, mayLight, witness, noInjury, strangersChild]),
      Norm.applies_of_no_exceptions rfl (by simp [violenceAgainstChild, lightInjury, mustViolence, mayLight, witness, noInjury, strangersChild]),
      .prison 48, by simp [violenceAgainstChild, lightInjury, mustViolence, mayLight, witness, noInjury, strangersChild], by simp [violenceAgainstChild, lightInjury, mustViolence, mayLight, witness, noInjury, strangersChild]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noInjury) (by simp [violenceAgainstChild, lightInjury, mustViolence, mayLight, witness, noInjury, strangersChild]) (by simp [violenceAgainstChild, lightInjury, mustViolence, mayLight, witness, noInjury, strangersChild]))
      (not_moreSpecific_of (t := strangersChild) (by simp [violenceAgainstChild, lightInjury, mustViolence, mayLight, witness, noInjury, strangersChild]) (by simp [violenceAgainstChild, lightInjury, mustViolence, mayLight, witness, noInjury, strangersChild]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other direction: čl. 170 st. 1 allows a fine, čl. 218 st. 4 knows only prison. This one supposes no mitigating circumstances. -/
theorem conflict_reverse : GenuineConflict mayLight mustViolence :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [violenceAgainstChild, lightInjury, mustViolence, mayLight, witness, noInjury, strangersChild]),
      Norm.applies_of_no_exceptions rfl (by simp [violenceAgainstChild, lightInjury, mustViolence, mayLight, witness, noInjury, strangersChild]),
      .fine, by simp [violenceAgainstChild, lightInjury, mustViolence, mayLight, witness, noInjury, strangersChild], by simp [violenceAgainstChild, lightInjury, mustViolence, mayLight, witness, noInjury, strangersChild]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := strangersChild) (by simp [violenceAgainstChild, lightInjury, mustViolence, mayLight, witness, noInjury, strangersChild]) (by simp [violenceAgainstChild, lightInjury, mustViolence, mayLight, witness, noInjury, strangersChild]))
      (not_moreSpecific_of (t := noInjury) (by simp [violenceAgainstChild, lightInjury, mustViolence, mayLight, witness, noInjury, strangersChild]) (by simp [violenceAgainstChild, lightInjury, mustViolence, mayLight, witness, noInjury, strangersChild]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- As two duties the ranges meet at exactly one year. -/
theorem common_sentence (m : Nat) : ((12 ≤ m ∧ m ≤ 60) ∧ (1 ≤ m ∧ m ≤ 12)) ↔ m = 12 := by omega

/-! ## The reading that čl. 218 displaces čl. 170 in the family -/

/-- Čl. 170 st. 1 with an exception for domestic violence that the text does not state. -/
def lightInjuryIfDisplaced : Norm Case Punishment :=
  { lightInjury with
    exceptions := [{ source := kzSource "čl. 218", holds := fun s => s.violence = true ∧ s.family = true }] }

/-- Not taken: with such an exception nothing would collide. -/
theorem no_collision_if_displaced (s : Case) : ¬ GenuineConflictAt violenceAgainstChild lightInjuryIfDisplaced s := by
  intro hg
  have h : s.violence = true ∧ s.family = true := ⟨hg.1.1.1.1, hg.1.1.1.2.1⟩
  exact not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, h⟩) hg

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Punishment) : Norm Case (Bool × Punishment) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true violenceAgainstChild) (ifTwo false lightInjury) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3630
