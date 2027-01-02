import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0567: governing board of a preschool institution in Županija Posavska: three to five members (Zakon o predškolskom odgoju i obrazovanju čl. 62 st. 4) vs members appointed on the principle of parity of the founder, the parents' council and the professional staff (čl. 63 st. 1), which a board of four or five cannot meet

Formalized in MH-3029. The question is that of BIH-0672 (Tuzlanski kanton, three to five members) and BIH-1243 (Kanton 10, five
to seven), both certified.

Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj (Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26; the
amendments applied by hand in `corpus/`, no consolidated text found):
* čl. 61 st. 1: 'Predškolskom ustanovom upravlja Upravno vijeće kojeg imenuje osnivač.'
* čl. 62 st. 4, as 6/26 worded it (before: '5 do 7'): 'Upravno vijeće broji 3 do 5 članova čiji mandat traje četiri godine.'
* čl. 63 st. 1: 'Članovi Upravnog vijeća imenuju se prema načelu paritetne zastupljenosti osnivača, vijeća roditelja i stručnog
  osoblja predškolske ustanove.'
Zakon o ustanovama (Županija Posavska) čl. 34 st. 2 and 4: a board has three to seven members; 'Pobliže odredbe o sastavu …
utvrđuju se zakonom, odnosno aktom o osnivanju i statutom ustanove.'

Modelling choices.
* Situation: a preschool institution whose founder appoints a full board. Neither provision distinguishes institutions, so the
  type has one field, which neither condition uses.
* Conduct: the size of the board. čl. 63 st. 1 is met by a size that can be filled by groups as it asks (`Board`).
* čl. 62 st. 4 is read as a choice of the founder among three, four and five. It says nothing of the composition. If it is only
  an outer limit, a duty beside čl. 63 st. 1, the founder appoints three and nothing collides (`limit_no_collision`). For the
  choice: '3 do 5' would otherwise always mean three, and the founding act and statute settle what the law leaves open.
* 'paritetna zastupljenost' is read as the same number of members from each group, as in the certified BIH-0261, 0672 and 1243;
  MH-489 set the words apart from 'ravnopravna zastupljenost'. čl. 63 st. 1 has no softening words, its st. 2 has ('u principu').
  'Članovi' are all the members, so none comes from outside the groups. If parity asked only that no group be more than one
  member ahead, every size would do (`near_parity_no_collision`).
* **The finding rests on both readings.**
* A board of three honours both (`jointly_met`): a permission conflict, not a duty conflict.
* Not modelled: the national structure of čl. 63 st. 2.
-/

namespace BihLaw.Findings.Bih0567

/-- A preschool institution whose founder appoints the governing board. -/
structure Institution where
  /-- A private preschool institution (čl. 16 st. 4); both provisions govern it either way. -/
  isPrivate : Bool
  deriving Repr

/-- The board the founder appoints, by the group each member represents. -/
structure Board where
  founder : Nat
  parents : Nat
  staff : Nat
  outside : Nat
  deriving Repr

def Board.size (b : Board) : Nat := b.founder + b.parents + b.staff + b.outside

/-- The same number from each of the three groups, and nobody else. -/
def Board.Parity (b : Board) : Prop :=
  b.founder = b.parents ∧ b.parents = b.staff ∧ b.outside = 0

/-- No group more than one member ahead of another, and nobody else. -/
def Board.NearParity (b : Board) : Prop :=
  b.founder ≤ b.parents + 1 ∧ b.founder ≤ b.staff + 1 ∧ b.parents ≤ b.founder + 1 ∧
    b.parents ≤ b.staff + 1 ∧ b.staff ≤ b.founder + 1 ∧ b.staff ≤ b.parents + 1 ∧ b.outside = 0

def zp (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26",
    article := article }

/-- čl. 62 st. 4: 'Upravno vijeće broji 3 do 5 članova …'.

Conditions encoded: any preschool institution. Allowed, as far as this paragraph goes: to fix the board at any size `n` from
three to five. -/
def size : Norm Institution Nat :=
  { source := zp "čl. 62 st. 4"
    enacted := 20260517
    scope := fun _ => True
    deontic := .permission fun _ n => 3 ≤ n ∧ n ≤ 5 }

/-- čl. 63 st. 1: 'Članovi Upravnog vijeća imenuju se prema načelu paritetne zastupljenosti osnivača, vijeća roditelja i
stručnog osoblja predškolske ustanove.'

Conditions encoded: any preschool institution. Compliant: a size that some board of equal groups fills. -/
def parity : Norm Institution Nat :=
  { source := zp "čl. 63 st. 1"
    enacted := 20081212
    scope := fun _ => True
    deontic := .duty fun _ n => ∃ b : Board, b.size = n ∧ b.Parity }

/-- Parity fills only boards whose size is a multiple of three. -/
theorem parity_size {b : Board} (h : b.Parity) : b.size = 3 * b.founder := by
  obtain ⟨h1, h2, h3⟩ := h
  unfold Board.size
  omega

/-- Witness: a municipal kindergarten; the municipality appoints the board. -/
def witness : Institution := { isPrivate := false }

/-- The founder sets up a board of five. čl. 62 st. 4 allows it; no filling of five seats meets čl. 63 st. 1. -/
theorem collide : Collide size parity witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
    5, ⟨by decide, by decide⟩, fun ⟨b, hs, hp⟩ => by have := parity_size hp; omega⟩

/-- A municipality whose kindergarten's statute fixes a board of five, as čl. 62 st. 4 allows, appoints it: five seats cannot be
shared equally among the founder, the parents and the staff, as čl. 63 st. 1 asks. One act, the same conditions, no clause on
priority: neither provision is settled over the other, 6/26 being an amendment of the same act. -/
theorem conflict : GenuineConflict size parity :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Of the sizes čl. 62 st. 4 names, parity admits only three. -/
theorem only_three (b : Board) (h3 : 3 ≤ b.size) (h5 : b.size ≤ 5) (hp : b.Parity) : b.size = 3 := by
  have := parity_size hp
  omega

/-- A board of three, one from each group, honours both. -/
theorem jointly_met : (3 ≤ 3 ∧ 3 ≤ 5) ∧ ∃ b : Board, b.size = 3 ∧ b.Parity :=
  ⟨by decide, ⟨1, 1, 1, 0⟩, rfl, rfl, rfl, rfl⟩

/-- The other reading of čl. 62 st. 4, not taken: an outer limit, no choice. -/
def sizeLimit : Norm Institution Nat :=
  { size with deontic := .duty fun _ n => 3 ≤ n ∧ n ≤ 5 }

/-- On that reading nothing collides: the founder appoints three. -/
theorem limit_no_collision (i : Institution) : ¬ Collide sizeLimit parity i :=
  fun h => h.2.2 3 jointly_met

/-- The weaker reading of parity, not taken. -/
def nearParity : Norm Institution Nat :=
  { parity with deontic := .duty fun _ n => ∃ b : Board, b.size = n ∧ b.NearParity }

/-- On that reading every size čl. 62 st. 4 names can be filled, and nothing collides. -/
theorem near_parity_no_collision (i : Institution) : ¬ Collide size nearParity i := by
  intro ⟨_, _, n, ⟨h3, h5⟩, hn⟩
  apply hn
  have h : n = 3 ∨ n = 4 ∨ n = 5 := by omega
  rcases h with rfl | rfl | rfl
  · exact ⟨⟨1, 1, 1, 0⟩, rfl, by simp [Board.NearParity]⟩
  · exact ⟨⟨2, 1, 1, 0⟩, rfl, by simp [Board.NearParity]⟩
  · exact ⟨⟨2, 2, 1, 0⟩, rfl, by simp [Board.NearParity]⟩

end BihLaw.Findings.Bih0567
