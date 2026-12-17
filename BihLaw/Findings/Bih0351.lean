import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0351: board of a Brčko school: five members (Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta BiH čl. 125 st. 4) chosen from four groups on the principle of equal representation of those groups (st. 5, 6)

Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta
BiH 21/24, prečišćeni tekst, 27/26, 35/26 ispravka; čl. 125 not touched by 27/26). Formalized in MH-147.

čl. 125 st. 4: 'Školski odbor škole ima pet članova.'
čl. 125 st. 5: 'Članovi školskog odbora biraju se iz reda: a) osnivača škole; b) osoblja škole; c) roditelja i
d) lokalne zajednice.'
čl. 125 st. 6: 'Članovi školskog odbora biraju se u skladu s propisanom procedurom, a na principu ravnopravne
zastupljenosti predstavnika navedenih struktura.'
čl. 125 st. 2, 3: the Mayor appoints the members for a school the District founds, the founder for a private school.

**The finding rests on a reading.** 'Na principu ravnopravne zastupljenosti predstavnika navedenih struktura' is read
two ways (`Reading`):
* `equalNumbers`: each of the four groups has the same number of members. Then four, eight or twelve members, never
  five: `conflict`.
* `nearlyEqual`: each group is represented and no group has more than one member above another (representation on
  an equal footing, as near equal as five seats allow). Then a 2-1-1-1 board honours both paragraphs: `compatible`.
The text does not say which. For the first: 'ravnopravna zastupljenost' is the words used for equal representation of
groups. For the second: st. 4 and st. 5 were written together, and read as equal numbers the paragraph could never be
honoured by any board. The finding stays a candidate on the first reading, with both readings stated.

Modelling choices.
* Situation: a school of the District (all boards are under both paragraphs; who appoints, st. 2 or 3, does not
  change the composition rules). The situation type has no fields the norms test.
* Conduct: the board's composition, as the number of members from each of the four groups of st. 5 (every member
  comes from one of them).
* st. 5 and st. 6 are one rule (st. 6 qualifies the choice st. 5 describes), cited as st. 6.
* No exception and no priority clause; one act; the two norms have the same conditions (every school board), so
  neither is narrower (`unsettled_within_act`).
-/

namespace BihLaw.Findings.Bih0351

/-- A school of Brčko District whose board is appointed. -/
structure School where
  /-- The District founded the school (the Mayor appoints, st. 2); otherwise its founder appoints (st. 3). -/
  districtFounded : Bool
  deriving Repr

/-- The board's composition: members from each group of st. 5. -/
structure Board where
  founder : Nat
  staff : Nat
  parents : Nat
  community : Nat
  deriving Repr

def Board.size (b : Board) : Nat := b.founder + b.staff + b.parents + b.community

/-- The two readings of 'na principu ravnopravne zastupljenosti predstavnika navedenih struktura'. -/
inductive Reading where
  /-- The same number of members from each group. -/
  | equalNumbers
  /-- Each group represented, none more than one member above another. -/
  | nearlyEqual
  deriving Repr, DecidableEq

/-- What st. 6 asks of a composition, on each reading. -/
def Reading.equalRep : Reading → Board → Prop
  | .equalNumbers, b => b.founder = b.staff ∧ b.staff = b.parents ∧ b.parents = b.community
  | .nearlyEqual, b =>
      let xs := [b.founder, b.staff, b.parents, b.community]
      (∀ x ∈ xs, 1 ≤ x) ∧ ∀ x ∈ xs, ∀ y ∈ xs, x ≤ y + 1

def act : String := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine"

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act,
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)", article }

/-- čl. 125 st. 4: "Školski odbor škole ima pet članova."

Conditions encoded: every school board. Compliant: five members. -/
def fiveMembers : Norm School Board :=
  { source := src "čl. 125 st. 4"
    scope := fun _ => True
    deontic := .duty fun _ b => b.size = 5 }

/-- čl. 125 st. 5–6: "Članovi školskog odbora biraju se iz reda: a) osnivača škole; b) osoblja škole; c) roditelja i
d) lokalne zajednice." "… a na principu ravnopravne zastupljenosti predstavnika navedenih struktura."

Conditions encoded: every school board. Compliant: the composition meets the principle on reading `r`. -/
def equalRepresentation (r : Reading) : Norm School Board :=
  { source := src "čl. 125 st. 6"
    scope := fun _ => True
    deontic := .duty fun _ b => r.equalRep b }

/-- Witness: the Mayor appoints the board of a primary school the District founded. -/
def witness : School := { districtFounded := true }

theorem collide : Collide fiveMembers (equalRepresentation .equalNumbers) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro b ⟨h5, h1, h2, h3⟩
  simp only [Board.size] at h5
  omega

/-- The witness in words: the Mayor appoints the board of a primary school the District founded. čl. 125 st. 4 asks
for five members; st. 5 and 6, read as equal numbers from the founder, the staff, the parents and the local community,
ask for the same number from each, so a multiple of four. No board honours both. Both paragraphs are of one article
and govern every school board alike; neither has a priority clause, so no rule settles them. -/
theorem conflict : GenuineConflict fiveMembers (equalRepresentation .equalNumbers) :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the other reading a board of the founder's two and one member from each other group honours both: no
collision anywhere. -/
theorem compatible (s : School) : ¬ Collide fiveMembers (equalRepresentation .nearlyEqual) s := by
  intro ⟨_, _, hc⟩
  refine hc ⟨2, 1, 1, 1⟩ ⟨rfl, ?_⟩
  show (∀ x ∈ [2, 1, 1, 1], 1 ≤ x) ∧ ∀ x ∈ [2, 1, 1, 1], ∀ y ∈ [2, 1, 1, 1], x ≤ y + 1
  decide

/-- So, on the near-equal reading, there is no genuine conflict in any situation (MH-489). -/
theorem no_genuine (s : School) : ¬ GenuineConflictAt fiveMembers (equalRepresentation .nearlyEqual) s :=
  fun h => compatible s h.1

end BihLaw.Findings.Bih0351
