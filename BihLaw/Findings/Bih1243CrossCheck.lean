import BihLaw.Defeasible

/-!
# BIH-1243, cross-check (MH-1259)

Second formalization, written from the claim and the text in `corpus/` only, before the first one was opened.

**The texts** (Kanton 10, Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji):

* čl. 48 st. 4: "Upravno vijeće broji 5 do 7 članova čiji mandat traje četiri godine."
* čl. 49 st. 1: "Članovi Upravnog vijeća imenuju se prema načelu paritetne zastupljenosti osnivača, vijeća roditelja i
  stručnog osoblja predškolske ustanove." (after state Okvirni zakon čl. 36 st. 2)
* čl. 47 st. 1: "Predškolskom ustanovom upravlja Upravno vijeće kojeg imenuje osnivač."
* Zakon o ustanovama (Kanton 10) čl. 34 st. 3: details "o sastavu" of the board are laid down "zakonom, odnosno aktom o
  osnivanju i statutom ustanove"; st. 2 has its own limits, three to seven.

**Readings.** (1) Čl. 48 st. 4 leaves the founder the choice of five, six or seven; a range is needed only if more than
one of its numbers can be used. Read as an outer limit that other rules narrow, it is met together with čl. 49 st. 1 by
a board of six, and nothing collides (`no_collision_if_limit`). (2) 'Paritetna zastupljenost' of three groups is the
same number of members from each, and čl. 49 st. 1 speaks of the members without setting any apart. It has no softening
words, while st. 2 of the same article has ('u principu'). If shares as equal as the size permits were enough, five and
seven would do (`five_and_seven_near_parity`).

`conflict` rests on both readings.
-/

namespace BihLaw.Findings.Bih1243CrossCheck

/-- The appointment of the governing board of a preschool institution in Kanton 10. The act makes no difference between
public and private institutions here, so nothing about the institution matters. -/
structure Situation where

/-- Members of the board by the group they represent. -/
structure Board where
  founder : Nat
  parents : Nat
  staff : Nat
  /-- members of none of the three groups -/
  others : Nat

def Board.size (b : Board) : Nat := b.founder + b.parents + b.staff + b.others

def Board.Parity (b : Board) : Prop := b.others = 0 ∧ b.founder = b.parents ∧ b.parents = b.staff

def law (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji"
    gazette := "Narodne novine Hercegbosanske županije 8/09", article }

/-- Čl. 48 st. 4: the founder may appoint a board of five, six or seven members. -/
def size : Norm Situation Board where
  source := law "čl. 48 st. 4"
  enacted := 20091031
  scope := fun _ => True
  deontic := .permission fun _ b => 5 ≤ b.size ∧ b.size ≤ 7

/-- Čl. 49 st. 1: the members are appointed at parity of the founder, the parents' council and the staff. -/
def parity : Norm Situation Board where
  source := law "čl. 49 st. 1"
  enacted := 20091031
  scope := fun _ => True
  deontic := .duty fun _ b => b.Parity

/-- Of the sizes čl. 48 st. 4 names, parity admits six only. -/
theorem parity_only_six {b : Board} (h : b.Parity) (h5 : 5 ≤ b.size) (h7 : b.size ≤ 7) : b.size = 6 := by
  obtain ⟨h0, h1, h2⟩ := h
  unfold Board.size at *
  omega

/-- Witness: a founder appoints a board of five, two of its own members, two of the parents and one of the staff. Čl. 48
st. 4 allows the size; čl. 49 st. 1 forbids every board of five or seven. Both govern every board, in one act, without a
clause on priority. -/
theorem conflict : GenuineConflict size parity :=
  ⟨⟨⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial,
      ⟨2, 2, 1, 0⟩, by decide, fun h => absurd h.2.2 (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 48 st. 4 read as a mere limit on the size. -/
def sizeLimit : Norm Situation Board :=
  { size with deontic := .duty fun _ b => 5 ≤ b.size ∧ b.size ≤ 7 }

/-- On that reading a board of six (2-2-2) honours both, so nothing collides. -/
theorem no_collision_if_limit (s : Situation) : ¬ Collide sizeLimit parity s :=
  fun h => h.2.2 ⟨2, 2, 2, 0⟩ ⟨⟨by show 5 ≤ 6; decide, by show 6 ≤ 7; decide⟩, rfl, rfl, rfl⟩

/-- No group has more than one member more than another. -/
def Board.NearParity (b : Board) : Prop :=
  b.others = 0 ∧ b.founder ≤ b.parents + 1 ∧ b.founder ≤ b.staff + 1 ∧ b.parents ≤ b.founder + 1 ∧
    b.parents ≤ b.staff + 1 ∧ b.staff ≤ b.founder + 1 ∧ b.staff ≤ b.parents + 1

/-- With near-equal shares, boards of five and seven could be filled. -/
theorem five_and_seven_near_parity :
    (∃ b : Board, b.size = 5 ∧ b.NearParity) ∧ ∃ b : Board, b.size = 7 ∧ b.NearParity :=
  ⟨⟨⟨2, 2, 1, 0⟩, rfl, by unfold Board.NearParity; decide⟩, ⟨⟨3, 2, 2, 0⟩, rfl, by unfold Board.NearParity; decide⟩⟩

end BihLaw.Findings.Bih1243CrossCheck
