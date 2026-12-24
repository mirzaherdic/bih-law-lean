import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1021, cross-check (MH-1208)

Second formalization, written without reading `BihLaw.Findings.Bih1021` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1208 and the text in
`corpus/canton-bosansko-podrinjski/zakon-o-kantonalnom-zavodu-zdravstvenog-osiguranja/` (8/97 with 8/99 and 5/16 applied)
and `corpus/fbih/zakon-o-zdravstvenom-osiguranju/`.

**The text.** Cantonal law čl. 14 st. 2: the board "sastoji se od: - tri člana iz reda korisnika osiguranja, - dva člana
iz reda poslodavca, - jednog člana iz Kantonalne bolnice Goražde, i - jednog člana predstavnika Domova zdravlja sa
područja Kantona." Federal law čl. 101 st. 2: "Upravni odbor se sastoji od devet članova koje imenuje Vlada kantona na
prijedlog kantonalnog ministra, i to: - tri člana iz reda osiguranika zdravstvenog osiguranja, - dva člana iz reda
poslodavaca, - četiri člana iz reda zdravstvenih radnika."

**The federal article governs this board.** The institute of čl. 101 is the "zavod zdravstvenog osiguranja kantona" each
canton has (čl. 15), and čl. 101 addresses the cantonal Government directly. It leaves the canton no choice of number or
make-up; only the board's tasks and powers go to the Statute (st. 4).

**The groups.** The first two items agree ('korisnici osiguranja' are read as the insured). The hospital's and the health
centres' members may themselves be health workers, so the two lists are not opposed on those two seats; the clash is that
the cantonal list has two such seats and the federal one four. It rests on the number alone (`differ_in_number`).

**Not decisive.** The cantonal nine of čl. 13 st. 2 agrees with the federal number, but čl. 14 st. 2 does not (BIH-1020).
Were its list only a minimum, a board could meet both laws (`compatible_if_list_is_minimum`); "sastoji se od" with a
closed list does not say so. Federal čl. 127 (six months to bring business into line) and čl. 128 (earlier rules on health
insurance cease to apply) concern the time around 1998. The canton amended čl. 14 st. 2 itself in 1999 (8/99 čl. 9) and the
law again in 2016, so the cantonal paragraph is in force as a later text and čl. 128 does not take it away.
-/

namespace BihLaw.Findings.Bih1021CrossCheck

open BihLaw

/-- An appointment of the governing board of a canton's health insurance institute. -/
structure Situation where
  /-- the canton whose institute it is -/
  canton : String
  /-- the body is the governing board of the "kantonalni zavod osiguranja" (federal law čl. 15, 101 st. 1) -/
  boardOfCantonalInstitute : Bool
  /-- the cantonal Government appoints the whole board (cantonal law čl. 14 st. 1, federal law čl. 101 st. 2) -/
  wholeBoardAppointed : Bool
  deriving DecidableEq, Repr

/-- A governing board as appointed: how many members were taken for each kind of seat. Every member holds one seat. -/
structure Board where
  /-- "iz reda korisnika osiguranja" (cantonal law), "iz reda osiguranika zdravstvenog osiguranja" (federal law) -/
  insured : Nat
  /-- "iz reda poslodavca" / "iz reda poslodavaca" -/
  employers : Nat
  /-- "iz Kantonalne bolnice Goražde" -/
  hospital : Nat
  /-- "predstavnika Domova zdravlja sa područja Kantona" -/
  healthCentres : Nat
  /-- members from anywhere else -/
  others : Nat
  /-- how many of the last three groups are appointed "iz reda zdravstvenih radnika" -/
  healthWorkers : Nat
  deriving DecidableEq, Repr

/-- All members, the president among them. -/
def Board.total (b : Board) : Nat := b.insured + b.employers + b.hospital + b.healthCentres + b.others

/-- Cantonal law čl. 14 st. 2: three members from the insurance users, two from the employers, one from the Cantonal
Hospital Goražde and one representing the health centres; no other seat is named. It says nothing on whether the last two
are health workers. In these words since 18 June 1999. -/
def cantonalList : Norm Situation Board :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
        act := "Zakon o Kantonalnom zavodu zdravstvenog osiguranja"
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/97, 8/99, 5/16", article := "čl. 14 st. 2" }
    enacted := 19990618
    scope := fun s => s.canton = "Bosansko-podrinjski" ∧ s.boardOfCantonalInstitute = true ∧ s.wholeBoardAppointed = true
    deontic := .duty fun _ b =>
      b.insured = 3 ∧ b.employers = 2 ∧ b.hospital = 1 ∧ b.healthCentres = 1 ∧ b.others = 0 }

/-- Federal law čl. 101 st. 2: nine members, "i to" three from the insured, two from the employers and four from the health
workers. In any canton; a hospital or health centre member counts among the four when appointed as a health worker. -/
def federalList : Norm Situation Board :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju"
        gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article := "čl. 101 st. 2" }
    enacted := 19980102
    scope := fun s => s.boardOfCantonalInstitute = true ∧ s.wholeBoardAppointed = true
    deontic := .duty fun _ b => b.total = 9 ∧ b.insured = 3 ∧ b.employers = 2 ∧ b.healthWorkers = 4 }

/-- Two legal orders and no clause by which either gives way: that the federal law binds the canton makes the cantonal
paragraph unlawful, it does not reconcile the two. -/
theorem unsettled : ¬ Settled cantonalList federalList ∧ ¬ Settled federalList cantonalList :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- A board after the cantonal list has seven members, whoever fills the seats. -/
theorem differ_in_number (b : Board)
    (h : b.insured = 3 ∧ b.employers = 2 ∧ b.hospital = 1 ∧ b.healthCentres = 1 ∧ b.others = 0) : b.total ≠ 9 := by
  obtain ⟨h1, h2, h3, h4, h5⟩ := h
  simp [Board.total, h1, h2, h3, h4, h5]

/-- Every appointment of the Goražde institute's board meets the clash. -/
theorem collide_always (s : Situation) (hs : cantonalList.scope s) : GenuineConflictAt cantonalList federalList s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hs.2,
    fun b hb => differ_in_number b hb.1 hb.2.1⟩, unsettled⟩

/-- The Government of the Bosansko-podrinjski kanton Goražde appoints the whole board of its institute. -/
def witness : Situation :=
  { canton := "Bosansko-podrinjski", boardOfCantonalInstitute := true, wholeBoardAppointed := true }

/-- For the Goražde board the cantonal law prescribes 3 + 2 + 1 + 1 = 7 members, two of them from health institutions; the
federal law prescribes 3 + 2 + 4 = 9, four of them health workers. No board meets both. -/
theorem conflict : GenuineConflict cantonalList federalList :=
  ⟨witness, collide_always witness ⟨rfl, rfl, rfl⟩⟩

/-- Control: were the cantonal list only a minimum, a board with two more health workers would meet both laws. -/
theorem compatible_if_list_is_minimum :
    ∃ b : Board, (3 ≤ b.insured ∧ 2 ≤ b.employers ∧ 1 ≤ b.hospital ∧ 1 ≤ b.healthCentres) ∧
      b.total = 9 ∧ b.insured = 3 ∧ b.employers = 2 ∧ b.healthWorkers = 4 :=
  ⟨⟨3, 2, 1, 1, 2, 4⟩, by decide⟩

end BihLaw.Findings.Bih1021CrossCheck
