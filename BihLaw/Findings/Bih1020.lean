import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1020: the governing board of the Bosansko-podrinjski kanton Goražde health insurance institute: nine members (Zakon o Kantonalnom zavodu zdravstvenog osiguranja čl. 13 st. 2) vs a composition of 3 + 2 + 1 + 1 (čl. 14 st. 2)

Zakon o Kantonalnom zavodu zdravstvenog osiguranja (Službene novine Bosansko-podrinjskog kantona Goražde 8/97, 8/99, 5/16;
8/97 with the two amending laws applied in `corpus/`, not an official consolidation; 8/99 read in a typescript, not on the
gazette page). Formalized in MH-910.

How the text arose. 8/97 čl. 13 st. 2: 'Upravni odbor ima 7 članova od kojih je jedan predsjednik'; čl. 14 st. 2: 'Upravni
odobr sastoji se od 7 članova i to:' and the list, 3 + 2 + 1 + 1 = 7. 8/99 čl. 8 put '9' for '7' in čl. 13; 8/99 čl. 9
deleted '7 članova i to' in čl. 14 st. 2 and left the list. In force since 18 June 1999 (8/99 čl. 14).

The reading (`ListReading`). Is 'sastoji se od' with the list the whole board, or a minimum the Government fills up to nine?
Read as the whole board (`complete`):
* 'sastoji se od' says what a thing is made of; the list gives fixed numbers and no 'najmanje', 'i drugi' or rule on who
  chooses further members and from whom.
* It was the whole board in 8/97, and 8/99 did not touch the list. The deletion of '7 članova i to' removes a number that
  would have contradicted the new čl. 13; it adds no seat.
* Laws of the same kind write the number in one article and the list, without a total, in the next, and the list is the
  whole board: TK Zakon o preuzimanju prava osnivača nad JZU Klinički centar Tuzla čl. 14 st. 1 (seven) and čl. 15 st. 1
  ('Upravni odbor se sastoji od:' three and four); ZDK Zakon o osnivanju Javne ustanove Kantonalni zavod za zdravstveno
  osiguranje čl. 13 st. 2 (nine) and čl. 14 st. 2 ('Upravni odbor čine:' three, two and four).
The other reading (`minimum`) is possible, and on it nothing collides (`minimum_reading_compatible`): the finding rests on
the reading.

Does the law of 1997 still govern? Federal Zakon o zdravstvenom osiguranju čl. 128 (in force 2 January 1998) ended the
application of 'propisa koji su uređivali oblast zdravstvene zaštite i zdravstvenog osiguranja na teritoriji Federacije'.
It is read as not reaching this law: the same act has a cantonal institute founded (čl. 15), gives it staff, assets and 60
days for its statute (čl. 120, 121, 123), so it presupposes the acts that found the institutes; and the Assembly amended the
law as one in force after that date, in 1999 (these two articles) and in 2016.

No rule decides: one act, the same boards, no clause that yields (`unsettled_within_act`).
-/

namespace BihLaw.Findings.Bih1020

open BihLaw

/-- A body to be appointed in the institute (čl. 13 st. 1, čl. 16 st. 1). -/
inductive Organ where
  | governingBoard
  | director
  deriving DecidableEq, Repr

/-- An appointment in the cantonal health insurance institute by the Government of the canton. -/
structure Appointment where
  organ : Organ
  deriving Repr

/-- The board, counted by the group each member comes from. -/
structure Board where
  /-- 'iz reda korisnika osiguranja' -/
  beneficiaries : Nat
  /-- 'iz reda poslodavca' -/
  employers : Nat
  /-- 'iz Kantonalne bolnice Goražde' -/
  hospital : Nat
  /-- 'predstavnika Domova zdravlja sa područja Kantona' -/
  healthCentres : Nat
  /-- Members appointed beyond the seats the list names. -/
  others : Nat
  deriving DecidableEq, Repr

/-- The total number of members, the president included ('od kojih je jedan predsjednik'). -/
def Board.size (b : Board) : Nat :=
  b.beneficiaries + b.employers + b.hospital + b.healthCentres + b.others

/-- The two readings of 'sastoji se od' in čl. 14 st. 2. -/
inductive ListReading where
  /-- The list is the whole board. -/
  | complete
  /-- The list names seats that must be filled; the Government may add others. -/
  | minimum
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o Kantonalnom zavodu zdravstvenog osiguranja",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/97, 8/99, 5/16", article }

/-- Čl. 13 st. 2 (8/99 čl. 8): "Upravni odbor ima 9 članova od kojih je jedan predsjednik."

Conditions encoded: the governing board of the institute (st. 1). Compliant: nine members in all. -/
def boardSize : Norm Appointment Board :=
  { source := src "čl. 13 st. 2"
    enacted := 19990618
    scope := fun a => a.organ = .governingBoard
    deontic := .duty fun _ b => b.size = 9 }

/-- Čl. 14 st. 2 (8/99 čl. 9): "Upravni odobr sastoji se od: - tri člana iz reda korisnika osiguranja, - dva člana iz reda
poslodavca, - jednog člana iz Kantonalne bolnice Goražde, i - jednog člana predstavnika Domova zdravlja sa područja
Kantona."

Conditions encoded: the governing board of the institute. Compliant: the seats of the list are filled and, on the reading
`complete`, no member is added to them. -/
def boardComposition (r : ListReading) : Norm Appointment Board :=
  { source := src "čl. 14 st. 2"
    enacted := 19990618
    scope := fun a => a.organ = .governingBoard
    deontic := .duty fun _ b =>
      b.beneficiaries = 3 ∧ b.employers = 2 ∧ b.hospital = 1 ∧ b.healthCentres = 1 ∧
        (r = .complete → b.others = 0) }

/-- Witness: the Government appoints the governing board. -/
def witness : Appointment := { organ := .governingBoard }

/-- On the reading `complete` every appointment of the board collides: the list makes seven. -/
theorem collide_of (a : Appointment) (h : a.organ = .governingBoard) :
    Collide boardSize (boardComposition .complete) a :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, fun b hb => by
    have h9 : b.beneficiaries + b.employers + b.hospital + b.healthCentres + b.others = 9 := hb.1
    obtain ⟨h1, h2, h3, h4, h5⟩ := hb.2
    have h0 := h5 rfl
    omega⟩

/-- The witness in words: in 2026 the Government of the canton appoints the governing board of the health insurance
institute for two years (čl. 14 st. 1). Čl. 13 st. 2 wants nine members, the president among them. Čl. 14 st. 2, read as the
whole board, wants three members from the insurance beneficiaries, two from the employers, one from the Cantonal Hospital
and one from the health centres: seven. No board has both. Both provisions govern every such appointment, stand in one act
and have no clause on priority. -/
theorem conflict : GenuineConflict boardSize (boardComposition .complete) :=
  ⟨witness, collide_of witness rfl,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The other reading: if the list is a minimum, a board with two further members meets both provisions, so nothing
collides. The finding rests on the reading `complete`. -/
theorem minimum_reading_compatible (a : Appointment) : ¬ Collide boardSize (boardComposition .minimum) a := by
  intro ⟨_, _, h⟩
  exact h ⟨3, 2, 1, 1, 2⟩ ⟨rfl, rfl, rfl, rfl, rfl, fun h => ListReading.noConfusion h⟩

/-- Control: each provision can be met on its own; the board of the list has seven members, as čl. 13 st. 2 said in 8/97. -/
theorem list_board_has_seven :
    (∃ b : Board, b.size = 9) ∧
    ∀ b : Board, b.beneficiaries = 3 ∧ b.employers = 2 ∧ b.hospital = 1 ∧ b.healthCentres = 1 ∧ b.others = 0 →
      b.size = 7 := by
  refine ⟨⟨⟨3, 2, 1, 1, 2⟩, rfl⟩, ?_⟩
  intro b ⟨h1, h2, h3, h4, h5⟩
  show b.beneficiaries + b.employers + b.hospital + b.healthCentres + b.others = 7
  omega

/-- Control: the appointment of the director is under neither provision. -/
theorem no_collision_director (a : Appointment) (h : a.organ = .director) (r : ListReading) :
    ¬ Collide boardSize (boardComposition r) a := by
  intro hc
  have hg : a.organ = .governingBoard := hc.1.1
  rw [h] at hg
  exact Organ.noConfusion hg

end BihLaw.Findings.Bih1020
