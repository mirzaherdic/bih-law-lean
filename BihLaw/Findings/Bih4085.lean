import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4085: the governing board of a Brčko public preschool institution: five members from the staff, the founder and the parents (Zakon o predškolskom vaspitanju i obrazovanju čl. 35 st. 4 to 6) and parity of the founder, the parents' council and the professional staff (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 36 st. 2)

Formalized in MH-3553, with the reading of parity of the certified BIH-0261, 1031, 1081 and 1202.

* District law (13/07 to 31/25; čl. 35 as replaced by 39/08, applied by hand) čl. 35 st. 4: 'Upravni odbor sastoji se od pet članova.'
  st. 5: 'Članovi upravnog odbora biraju se iz reda: a) osoblja predškolske ustanove; b) osnivača; c) roditelja.' st. 6: they are chosen
  '… na principu ravnopravne zastupljenosti predstavnika navedenih struktura.' Čl. 46 tač. e: the parents' council 'kandiduje
  predstavnika roditelja u upravni odbor'.
* Framework law (88/07) čl. 36 st. 1: 'Organ upravljanja u javnoj predškolskoj ustanovi je upravni odbor.' st. 2: 'Članovi upravnog
  odbora biraju se na osnovu javnog konkursa po principu paritetne zastupljenosti osnivača, vijeća roditelja i stručnog osoblja
  predškolske ustanove …'.

**Parity** is the same number of members from each group: the texts in `corpus/` that say what it is say 'isti broj' (Ustav FBiH
čl. IV.A.6 st. 1, Ustav RS čl. 71, Izborni zakon BiH čl. 11.10 st. 1). **'Ravnopravna zastupljenost'** of st. 6 is the weaker standard of
the rejected BIH-0343: every group represented, none more than one member ahead. If 'paritetna' meant no more than that, a board of
2–2–1 would honour both (`compatible_balanced`).

**The staff.** 'Osoblje' (District) is wider than 'stručno osoblje' (framework), so a board could hold staff members who are not
professional staff. The framework norm is given its mildest form: equal numbers from its three groups, nothing on other members. Then
five seats alone do not exclude parity (`five_seats_alone`: one member of each group and two other staff members); st. 6 does, as the staff
would be two ahead. If all members must come from the framework's three groups, five seats alone exclude it (`no_parity_of_five`). The
conflict holds either way. The parents' members are the council's, which proposes them (čl. 46 tač. e; framework čl. 38 st. 3 tač. e).

**Scope.** Public institutions: framework čl. 36 st. 1 speaks of these. Čl. 53 st. 2 extends the law to private ones; whether st. 2
then reaches their boards is not claimed.

**Priority.** Two legal orders, no clause gives way. Framework čl. 3 and 51 bind the District by name, the Statut čl. 1 st. 4 has District
laws conform to state laws; that does not settle a collision. The State's power in preschool education is not decided here.
-/

namespace BihLaw.Findings.Bih4085

/-- A preschool institution in the District whose governing board is appointed. -/
structure Institution where
  /-- Founded by the District, with the status of a public institution (District čl. 6 st. 2, 35 st. 2). -/
  isPublic : Bool
  deriving Repr

/-- The members from each group. -/
structure Board where
  founder : Nat
  parents : Nat
  professionalStaff : Nat
  /-- Staff who are not professional staff. -/
  otherStaff : Nat
  deriving Repr

/-- Every group represented, none more than one member ahead (BIH-0343). -/
def Balanced (a b c : Nat) : Prop :=
  0 < a ∧ 0 < b ∧ 0 < c ∧ a ≤ b + 1 ∧ b ≤ a + 1 ∧ a ≤ c + 1 ∧ c ≤ a + 1 ∧ b ≤ c + 1 ∧ c ≤ b + 1

def districtSource : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25",
    article := "čl. 35 st. 4, 5, 6" }

def frameworkSource : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := "čl. 36 st. 2" }

/-- District čl. 35 st. 4 to 6 (quoted above). Conditions: none beyond a preschool institution (st. 1; st. 2 and 3 name who appoints
in a public and in a private one). Compliant: five members, all from the staff, the founder and the parents, in balance. -/
def fiveMembers : Norm Institution Board :=
  { source := districtSource
    scope := fun _ => True
    deontic := .duty fun _ b =>
      b.founder + b.parents + b.professionalStaff + b.otherStaff = 5 ∧
        Balanced b.founder b.parents (b.professionalStaff + b.otherStaff) }

/-- Framework čl. 36 st. 2 (quoted above). Conditions: a public preschool institution (st. 1). Compliant: the same number of members
from the founder, the parents' council and the professional staff. -/
def parity : Norm Institution Board :=
  { source := frameworkSource
    scope := fun i => i.isPublic = true
    deontic := .duty fun _ b => b.founder = b.parents ∧ b.parents = b.professionalStaff }

/-- The gradonačelnik appoints a new board of the District's kindergarten. -/
def witness : Institution := { isPublic := true }

/-- Both norms govern the board of a public kindergarten, and no board of five in balance has the same number of members from the
founder, the parents and the professional staff. -/
theorem conflict : GenuineConflict fiveMembers parity :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
      fun b ⟨⟨h5, hb⟩, h1, h2⟩ => by
        unfold Balanced at hb
        omega⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Without members from outside the framework's three groups, five seats alone exclude parity. -/
theorem no_parity_of_five (b : Board) (h : b.founder + b.parents + b.professionalStaff + b.otherStaff = 5)
    (ho : b.otherStaff = 0) : ¬ (b.founder = b.parents ∧ b.parents = b.professionalStaff) := by
  intro ⟨h1, h2⟩
  omega

/-- With two staff members who are not professional staff, five seats and parity of the other three go together; čl. 35 st. 6 does not
allow that board. -/
theorem five_seats_alone : ∃ b : Board, b.founder + b.parents + b.professionalStaff + b.otherStaff = 5 ∧
    (b.founder = b.parents ∧ b.parents = b.professionalStaff) ∧
    ¬ Balanced b.founder b.parents (b.professionalStaff + b.otherStaff) :=
  ⟨⟨1, 1, 1, 2⟩, rfl, ⟨rfl, rfl⟩, by unfold Balanced; decide⟩

/-- Control: a private institution is not under framework čl. 36 st. 2 as read here. -/
theorem no_collision_private : ¬ Collide fiveMembers parity { isPublic := false } :=
  fun ⟨_, h, _⟩ => Bool.noConfusion h.1

/-- The weaker reading of 'paritetna', not taken: balance, as in District st. 6. -/
def balance : Norm Institution Board :=
  { parity with deontic := .duty fun _ b => Balanced b.founder b.parents b.professionalStaff }

/-- On that reading a board of two, two and one honours both. -/
theorem compatible_balanced (i : Institution) : ¬ Collide fiveMembers balance i := by
  intro ⟨_, _, h⟩
  refine h ⟨2, 1, 2, 0⟩ ⟨⟨rfl, ?_⟩, ?_⟩
  · show Balanced 2 1 2
    unfold Balanced; decide
  · show Balanced 2 1 2
    unfold Balanced; decide

end BihLaw.Findings.Bih4085
