import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1243: governing board of a preschool institution in Kanton 10: five to seven members (Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji čl. 48 st. 4) vs members appointed on the principle of parity of the founder, the parents' council and the professional staff (čl. 49 st. 1), which a board of five or seven cannot meet

Formalized in MH-963. The question is that of BIH-0672 (Tuzlanski kanton, three to five members), proved once.

Narodne novine Hercegbosanske županije 8/09; paragraphs counted by position:
* čl. 48 st. 4: 'Upravno vijeće broji 5 do 7 članova čiji mandat traje četiri godine.'
* čl. 49 st. 1: 'Članovi Upravnog vijeća imenuju se prema načelu paritetne zastupljenosti osnivača, vijeća roditelja i stručnog
  osoblja predškolske ustanove.'
* čl. 47 st. 1: 'Predškolskom ustanovom upravlja Upravno vijeće kojeg imenuje osnivač.'

Modelling choices.
* Situation: a preschool institution whose founder appoints a full board. Neither provision distinguishes institutions, so the
  type has one field, the founder's kind, which neither condition uses.
* Conduct: the number of members of the board the founder sets up. Only the size is compared: čl. 48 st. 4 says nothing of the
  composition, so no lopsided board of five is claimed to be allowed by it.
* čl. 48 st. 4 is read as a choice of the founder among five, six and seven, as the ranges of BIH-0565 (certified) and
  BIH-0672. If it is only an outer limit, a second duty beside čl. 49 st. 1, the founder appoints six and nothing collides
  (`limit_no_collision`). **The finding rests on the reading as a choice.**
* 'paritetna zastupljenost' is read as the same number of members from each group, as BIH-0261 (certified) reads the same words
  of framework čl. 36 st. 2 and as MH-489 set them apart from 'ravnopravna zastupljenost' (BIH-0343). 'Članovi' are all the
  members, so none comes from outside the three groups. If parity asked only that no group be more than one member ahead,
  every size would do (`near_equal_no_collision`).
* A board of six honours both (`jointly_met`): a permission conflict, not a duty conflict.
* Not modelled: the national structure of čl. 49 st. 2 ('u principu').
-/

namespace BihLaw.Findings.Bih1243

/-- A preschool institution of the canton whose founder appoints the governing board. -/
structure Institution where
  /-- A private preschool institution (čl. 10 st. 3); both provisions govern it either way. -/
  isPrivate : Bool
  deriving Repr

def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 8/09",
    article := article }

/-- `n` seats can be filled with the same number of members from the founder, the parents' council and the staff. -/
def EqualSplit (n : Nat) : Prop :=
  ∃ founder parents staff : Nat, founder + parents + staff = n ∧ founder = parents ∧ parents = staff

/-- `n` seats can be filled so that no group is more than one member ahead of another. -/
def NearEqualSplit (n : Nat) : Prop :=
  ∃ founder parents staff : Nat, founder + parents + staff = n ∧
    founder ≤ parents + 1 ∧ founder ≤ staff + 1 ∧ parents ≤ founder + 1 ∧ parents ≤ staff + 1 ∧
    staff ≤ founder + 1 ∧ staff ≤ parents + 1

/-- čl. 48 st. 4: 'Upravno vijeće broji 5 do 7 članova …'.

Conditions encoded: any preschool institution. Allowed: a board of five, six or seven. -/
def size : Norm Institution Nat :=
  { source := k10 "čl. 48 st. 4"
    scope := fun _ => True
    deontic := .permission fun _ n => 5 ≤ n ∧ n ≤ 7 }

/-- čl. 49 st. 1: 'Članovi Upravnog vijeća imenuju se prema načelu paritetne zastupljenosti osnivača, vijeća roditelja i
stručnog osoblja predškolske ustanove.'

Conditions encoded: any preschool institution. Compliant: a board that can be, and is, filled equally from the three groups. -/
def parity : Norm Institution Nat :=
  { source := k10 "čl. 49 st. 1"
    scope := fun _ => True
    deontic := .duty fun _ n => EqualSplit n }

theorem five_not_equal : ¬ EqualSplit 5 := by
  intro ⟨f, p, s, h, h1, h2⟩
  omega

/-- Witness: a municipal kindergarten in Kupres; the municipality appoints the board. -/
def witness : Institution := { isPrivate := false }

/-- The municipality sets up a board of five. čl. 48 st. 4 allows it; no filling of five seats meets čl. 49 st. 1. -/
theorem collide : Collide size parity witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    5, ⟨by decide, by decide⟩, five_not_equal⟩

/-- One act, the same conditions, no clause on priority: neither provision is settled over the other. -/
theorem conflict : GenuineConflict size parity :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Of the sizes čl. 48 st. 4 names, parity admits only six. -/
theorem only_six (n : Nat) (h5 : 5 ≤ n) (h7 : n ≤ 7) (hp : EqualSplit n) : n = 6 := by
  obtain ⟨f, p, s, h, h1, h2⟩ := hp
  omega

/-- A board of six, two from each group, honours both. -/
theorem jointly_met : (5 ≤ 6 ∧ 6 ≤ 7) ∧ EqualSplit 6 :=
  ⟨by decide, 2, 2, 2, rfl, rfl, rfl⟩

/-- The other reading of čl. 48 st. 4, not taken: an outer limit, no choice. -/
def sizeLimit : Norm Institution Nat :=
  { size with deontic := .duty fun _ n => 5 ≤ n ∧ n ≤ 7 }

/-- On that reading nothing collides: the founder appoints six. -/
theorem limit_no_collision (i : Institution) : ¬ Collide sizeLimit parity i :=
  fun h => h.2.2 6 jointly_met

/-- The weaker reading of parity, not taken. -/
def nearParity : Norm Institution Nat :=
  { parity with deontic := .duty fun _ n => NearEqualSplit n }

/-- On that reading every size čl. 48 st. 4 names can be filled, and nothing collides. -/
theorem near_equal_no_collision (i : Institution) : ¬ Collide size nearParity i := by
  intro ⟨_, _, n, ⟨h5, h7⟩, hn⟩
  apply hn
  have h : n = 5 ∨ n = 6 ∨ n = 7 := by omega
  rcases h with rfl | rfl | rfl
  · exact ⟨2, 2, 1, by decide⟩
  · exact ⟨2, 2, 2, by decide⟩
  · exact ⟨3, 2, 2, by decide⟩

end BihLaw.Findings.Bih1243
