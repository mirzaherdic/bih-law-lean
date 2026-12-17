import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0343: governing board of a Brčko preschool institution: five members (Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu BiH čl. 35 st. 4) chosen from three groups on the principle of equal representation of those groups (st. 5, 6)

Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta
BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25; čl. 35 as replaced by 39/08 čl. 14,
applied by hand, MH-424). Formalized in MH-489.

čl. 35 st. 4: 'Upravni odbor sastoji se od pet članova.'
čl. 35 st. 5: 'Članovi upravnog odbora biraju se iz reda: a) osoblja predškolske ustanove; b) osnivača; c) roditelja.'
čl. 35 st. 6: 'Članovi upravnog odbora biraju se u skladu s propisanom procedurom, a na principu ravnopravne
zastupljenosti predstavnika navedenih struktura.'
čl. 35 st. 2, 3: the gradonačelnik appoints the members for an institution the District founds, the founder for a
private one.

**The reading decides it (MH-489).** 'Na principu ravnopravne zastupljenosti predstavnika navedenih struktura' read
as equal numbers needs a multiple of three members, never the five of st. 4 (`collide_strict`). Read as the
corpus uses the words, as near equal as the body's size allows (every group represented, none more than one member
ahead of another), a board of two, two and one honours both paragraphs (`compatible`, `no_genuine`). The second is
the act's reading: st. 4 and st. 6 are one article, replaced together, and read as equal numbers st. 6 could never
be honoured by any board; and in BiH legislation 'ravnopravna zastupljenost' does not mean equal numbers (the
Izborni zakon BiH čl. 2.14 st. 1 and čl. 2.19 st. 13 take it as reached in a body of three when one sex holds one
seat, čl. 4.19 st. 3 at 40 %). The finding is rejected with `compatible`.

Modelling choices.
* Situation: a preschool institution of the District (all boards are under both paragraphs; who appoints does not
  change the composition rules). The situation type has no field the norms test.
* Conduct: the board's composition, as the number of members from each of the three groups of st. 5 (every member
  comes from one of them, for both norms alike).
* st. 5 and st. 6 are one rule (st. 6 qualifies the choice st. 5 describes), cited as st. 6.
* No exception and no priority clause; one act; the two norms have the same conditions.
-/

namespace BihLaw.Findings.Bih0343

/-- A preschool institution of Brčko District whose governing board is appointed. -/
structure Institution where
  /-- The District founded it (the gradonačelnik appoints, st. 2); otherwise its founder appoints (st. 3). -/
  districtFounded : Bool
  deriving Repr

/-- The board's composition: members from each group of st. 5. -/
structure Board where
  staff : Nat
  founder : Nat
  parents : Nat
  deriving Repr

def Board.size (b : Board) : Nat := b.staff + b.founder + b.parents

/-- The two readings of 'na principu ravnopravne zastupljenosti predstavnika navedenih struktura'. -/
inductive Reading where
  /-- The same number of members from each group. -/
  | equalNumbers
  /-- As near equal as the board's size allows: each group represented, none more than one member above another. -/
  | balanced
  deriving Repr, DecidableEq

/-- What st. 6 asks of a composition, on each reading. -/
def Reading.equalRep : Reading → Board → Prop
  | .equalNumbers, b => b.staff = b.founder ∧ b.founder = b.parents
  | .balanced, b =>
      let xs := [b.staff, b.founder, b.parents]
      (∀ x ∈ xs, 1 ≤ x) ∧ ∀ x ∈ xs, ∀ y ∈ xs, x ≤ y + 1

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25",
    article }

/-- čl. 35 st. 4: "Upravni odbor sastoji se od pet članova."

Conditions encoded: every governing board of a preschool institution. Compliant: five members. -/
def fiveMembers : Norm Institution Board :=
  { source := src "čl. 35 st. 4"
    scope := fun _ => True
    deontic := .duty fun _ b => b.size = 5 }

/-- čl. 35 st. 5–6: "Članovi upravnog odbora biraju se iz reda: a) osoblja predškolske ustanove; b) osnivača;
c) roditelja." "… a na principu ravnopravne zastupljenosti predstavnika navedenih struktura."

Conditions encoded: every governing board. Compliant: the composition meets the principle on reading `r`. -/
def equalRepresentation (r : Reading) : Norm Institution Board :=
  { source := src "čl. 35 st. 6"
    scope := fun _ => True
    deontic := .duty fun _ b => r.equalRep b }

/-- Witness for the strict reading: the gradonačelnik appoints the board of a District kindergarten. -/
def witness : Institution := { districtFounded := true }

/-- Read as equal numbers, st. 6 asks for the same number of members from the staff, the founder and the parents, so a
multiple of three, and st. 4 for five: no board honours both. This is the candidate's collision; it rests on the
reading the act does not bear. -/
theorem collide_strict : Collide fiveMembers (equalRepresentation .equalNumbers) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro b ⟨h5, h1, h2⟩
  simp only [Board.size] at h5
  omega

/-- On the act's reading a board of two staff members, two of the founder and one parent honours both paragraphs: no
collision in any situation. -/
theorem compatible (s : Institution) : ¬ Collide fiveMembers (equalRepresentation .balanced) s := by
  intro ⟨_, _, hc⟩
  refine hc ⟨2, 2, 1⟩ ⟨rfl, ?_⟩
  show (∀ x ∈ [2, 2, 1], 1 ≤ x) ∧ ∀ x ∈ [2, 2, 1], ∀ y ∈ [2, 2, 1], x ≤ y + 1
  decide

/-- So, on the act's reading, there is no genuine conflict in any situation. -/
theorem no_genuine (s : Institution) :
    ¬ GenuineConflictAt fiveMembers (equalRepresentation .balanced) s :=
  fun h => compatible s h.1

end BihLaw.Findings.Bih0343
