import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1020, cross-check (MH-1208)

Second formalization, written without reading `BihLaw.Findings.Bih1020` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1208 and the text in
`corpus/canton-bosansko-podrinjski/zakon-o-kantonalnom-zavodu-zdravstvenog-osiguranja/` (8/97 with 8/99 and 5/16 applied).

**The text.** čl. 13 st. 2: "Upravni odbor ima 9 članova od kojih je jedan predsjednik." čl. 14 st. 2: the board
"sastoji se od: - tri člana iz reda korisnika osiguranja, - dva člana iz reda poslodavca, - jednog člana iz
Kantonalne bolnice Goražde, i - jednog člana predstavnika Domova zdravlja sa područja Kantona."

**How it arose.** 8/97 said seven in both places. 8/99 čl. 8 changed the number in čl. 13 st. 2 from 7 to 9; 8/99 čl. 9
deleted the words "7 članova i to" from čl. 14 st. 2 and left the list, which still adds up to seven.

**The list is read as complete.** "sastoji se od" says what the board is made of, the list is closed by "i", and no
provision says who fills further seats. Under the other reading (the list names seven of the nine and the Government
fills two seats freely, which the deletion in 8/99 may have been meant to allow) nothing collides
(`compatible_if_list_is_minimum`); the text has no 'najmanje', 'između ostalih' or the like to carry it.

**The president.** čl. 13 st. 2 counts the president among the nine. Even if the president stood outside the list of čl. 14
st. 2, the board would have eight members, not nine (`collides_with_president_outside`).

**Other provisions checked.** čl. 14 st. 1 and čl. 24: the Government appoints the president and members, for any term;
no article gives an exception or a clause on priority, and the Statute (st. 4) sets only the board's tasks and powers.
-/

namespace BihLaw.Findings.Bih1020CrossCheck

open BihLaw

/-- An appointment by the Government of the canton. -/
structure Situation where
  /-- the body is the governing board ("Upravni odbor") of the Kantonalni zavod zdravstvenog osiguranja (čl. 13 st. 1) -/
  boardOfTheInstitute : Bool
  /-- the Government appoints the whole board ("Predsjednika i članove Upravnog odbora imenuje Vlada", čl. 14 st. 1) -/
  wholeBoardAppointed : Bool
  deriving DecidableEq, Repr

/-- A governing board as appointed: how many members were taken for each kind of seat. Every member holds one seat. -/
structure Board where
  /-- "iz reda korisnika osiguranja" -/
  insured : Nat
  /-- "iz reda poslodavca" -/
  employers : Nat
  /-- "iz Kantonalne bolnice Goražde" -/
  hospital : Nat
  /-- "predstavnika Domova zdravlja sa područja Kantona" -/
  healthCentres : Nat
  /-- members from anywhere else -/
  others : Nat
  deriving DecidableEq, Repr

/-- All members, the president among them. -/
def Board.total (b : Board) : Nat := b.insured + b.employers + b.hospital + b.healthCentres + b.others

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Zakon o Kantonalnom zavodu zdravstvenog osiguranja"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/97, 8/99, 5/16", article }

/-- Both paragraphs speak of the institute's board; they bind the Government when it appoints it. -/
def Appointment (s : Situation) : Prop :=
  s.boardOfTheInstitute = true ∧ s.wholeBoardAppointed = true

/-- čl. 13 st. 2: "Upravni odbor ima 9 članova od kojih je jedan predsjednik." In these words since 18 June 1999. -/
def nineMembers : Norm Situation Board :=
  { source := src "čl. 13 st. 2"
    enacted := 19990618
    scope := Appointment
    deontic := .duty fun _ b => b.total = 9 }

/-- čl. 14 st. 2: the board consists of three members from the insurance users, two from the employers, one from the
Cantonal Hospital Goražde and one representing the health centres; no other seat is named. -/
def listedMembers : Norm Situation Board :=
  { source := src "čl. 14 st. 2"
    enacted := 19990618
    scope := Appointment
    deontic := .duty fun _ b =>
      b.insured = 3 ∧ b.employers = 2 ∧ b.hospital = 1 ∧ b.healthCentres = 1 ∧ b.others = 0 }

theorem unsettled : ¬ Settled nineMembers listedMembers ∧ ¬ Settled listedMembers nineMembers :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The list adds up to seven. -/
theorem listed_total {s : Situation} {b : Board}
    (h : b.insured = 3 ∧ b.employers = 2 ∧ b.hospital = 1 ∧ b.healthCentres = 1 ∧ b.others = 0) (_ : Appointment s) :
    b.total = 7 := by
  obtain ⟨h1, h2, h3, h4, h5⟩ := h
  simp [Board.total, h1, h2, h3, h4, h5]

/-- Every appointment of the board meets the clash. -/
theorem collide_always (s : Situation) (hs : Appointment s) : GenuineConflictAt nineMembers listedMembers s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hs, ?_⟩, unsettled⟩
  intro b hb
  have h9 : b.total = 9 := hb.1
  have h7 : b.total = 7 := listed_total hb.2 hs
  omega

/-- The Government of the canton appoints the institute's whole governing board. -/
def witness : Situation := { boardOfTheInstitute := true, wholeBoardAppointed := true }

/-- When the Government appoints the board, čl. 13 st. 2 requires nine members and čl. 14 st. 2 a board made up of
3 + 2 + 1 + 1 = 7. No board meets both; one law, the same case, no clause on priority. -/
theorem conflict : GenuineConflict nineMembers listedMembers :=
  ⟨witness, collide_always witness ⟨rfl, rfl⟩⟩

/-- Control: with the president added to the list as one more seat, the board still does not reach nine. -/
theorem collides_with_president_outside (b : Board)
    (h : b.insured = 3 ∧ b.employers = 2 ∧ b.hospital = 1 ∧ b.healthCentres = 1 ∧ b.others = 1) : b.total ≠ 9 := by
  obtain ⟨h1, h2, h3, h4, h5⟩ := h
  simp [Board.total, h1, h2, h3, h4, h5]

/-- Control: were the list only a minimum, a board with two further members would meet both paragraphs. -/
theorem compatible_if_list_is_minimum :
    ∃ b : Board, b.total = 9 ∧ 3 ≤ b.insured ∧ 2 ≤ b.employers ∧ 1 ≤ b.hospital ∧ 1 ≤ b.healthCentres :=
  ⟨⟨3, 2, 1, 1, 2⟩, by decide⟩

end BihLaw.Findings.Bih1020CrossCheck
