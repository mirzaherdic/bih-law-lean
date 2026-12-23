import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1021: the governing board of the Bosansko-podrinjski kanton Goražde health insurance institute: 3 + 2 + 1 + 1 members (cantonal Zakon o Kantonalnom zavodu zdravstvenog osiguranja čl. 14 st. 2) vs 3 + 2 + 4 = nine (FBiH Zakon o zdravstvenom osiguranju čl. 101 st. 2)

Canton: Zakon o Kantonalnom zavodu zdravstvenog osiguranja (Službene novine Bosansko-podrinjskog kantona Goražde 8/97,
8/99, 5/16; applied by hand in `corpus/`, 8/99 read in a typescript). Federation: Zakon o zdravstvenom osiguranju (Službene
novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22; the amending acts applied in `corpus/`). Formalized in MH-910.

The reading (`ListReading`) is that of BIH-1020: 'sastoji se od' with the cantonal list is the whole board (`complete`). The
reasons are in `BihLaw/Findings/Bih1020.lean`: the words, the list of 8/97 that 8/99 left as it was, and laws of the same
kind that write the list without a total and mean the whole board. Read as a minimum, a board of nine meets both laws
(`minimum_reading_compatible`).

Why both texts govern the case.
* The federal law has every canton's institute founded (čl. 15) and composes the board of each (čl. 101 st. 1 and 2); the
  Federal institute's board is under čl. 102.
* Federal čl. 128 (in force 2 January 1998) ended the application of the regulations 'koji su uređivali oblast zdravstvene
  zaštite i zdravstvenog osiguranja'. It is read as not reaching the law that founds the institute: the same act presupposes
  the founded institutes (čl. 15, 120, 121, 123), and the Assembly amended this law as one in force in 1999, čl. 14
  included, and in 2016.

Why no rule decides. Two legal orders, so *lex specialis* and *lex posterior* do not order the norms
(`unsettled_of_order_ne`). Neither yields on composition: cantonal čl. 4 refers to 'federalnim i ovim zakonom' only for the
institute's rights, duties and responsibility as a legal person, and federal čl. 101 has no proviso for cantonal law. No
priority clause of the Constitution is encoded, as in BIH-0458 and BIH-0875.

Modelling choices.
* A member sits for one group. 'Korisnici osiguranja' (cantonal) and 'osiguranici' (federal) are counted as one group, the
  reading that favours compatibility; so are 'poslodavac' and 'poslodavci'.
* The members from the hospital and the health centres, and any further ones, may or may not be health workers
  (`healthWorkers` counts those who are): the cantonal law does not say.
* The federal proposal of the cantonal minister is not part of the claim: the cantonal law is silent on it.
-/

namespace BihLaw.Findings.Bih1021

open BihLaw

/-- The health insurance institute whose governing board is appointed (federal čl. 15, 101, 102). -/
inductive Institute where
  /-- The institute of Bosansko-podrinjski kanton Goražde. -/
  | gorazde
  /-- The institute of another canton. -/
  | otherCanton
  /-- The Federal institute of insurance and reinsurance. -/
  | federal
  deriving DecidableEq, Repr

/-- The appointment of an institute's governing board. -/
structure Appointment where
  institute : Institute
  deriving Repr

/-- The board, counted by the group each member comes from. -/
structure Board where
  /-- From the insured ('korisnika osiguranja'; 'osiguranika zdravstvenog osiguranja'). -/
  insured : Nat
  /-- From the employers. -/
  employers : Nat
  /-- From the Cantonal Hospital Goražde. -/
  hospital : Nat
  /-- Representing the health centres of the canton. -/
  healthCentres : Nat
  /-- Members from none of these groups. -/
  others : Nat
  /-- Of `hospital`, `healthCentres` and `others`, those who sit from the ranks of the health workers. -/
  healthWorkers : Nat
  deriving DecidableEq, Repr

/-- The total number of members. -/
def Board.size (b : Board) : Nat :=
  b.insured + b.employers + b.hospital + b.healthCentres + b.others

/-- The two readings of 'sastoji se od' in cantonal čl. 14 st. 2 (as in BIH-1020). -/
inductive ListReading where
  /-- The list is the whole board. -/
  | complete
  /-- The list names seats that must be filled; the Government may add others. -/
  | minimum
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o Kantonalnom zavodu zdravstvenog osiguranja",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 8/97, 8/99, 5/16", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- Cantonal čl. 14 st. 2: "Upravni odobr sastoji se od: - tri člana iz reda korisnika osiguranja, - dva člana iz reda
poslodavca, - jednog člana iz Kantonalne bolnice Goražde, i - jednog člana predstavnika Domova zdravlja sa područja
Kantona."

Conditions encoded: the board of this canton's institute (čl. 1, čl. 13 st. 1). Compliant: the seats of the list are filled
and, on the reading `complete`, no member is added to them. -/
def cantonalBoard (r : ListReading) : Norm Appointment Board :=
  { source := cantonSrc "čl. 14 st. 2"
    enacted := 19990618
    scope := fun a => a.institute = .gorazde
    deontic := .duty fun _ b =>
      b.insured = 3 ∧ b.employers = 2 ∧ b.hospital = 1 ∧ b.healthCentres = 1 ∧
        (r = .complete → b.others = 0) }

/-- Federal čl. 101 st. 2: "Upravni odbor se sastoji od devet članova koje imenuje Vlada kantona na prijedlog kantonalnog
ministra, i to: - tri člana iz reda osiguranika zdravstvenog osiguranja, - dva člana iz reda poslodavaca, - četiri člana iz
reda zdravstvenih radnika."

Conditions encoded: the board of a cantonal institute (st. 1). Compliant: nine members, three of the insured, two of the
employers and four of the health workers. -/
def federalBoard : Norm Appointment Board :=
  { source := fbihSrc "čl. 101 st. 2"
    enacted := 19980102
    scope := fun a => a.institute = .gorazde ∨ a.institute = .otherCanton
    deontic := .duty fun _ b =>
      b.size = 9 ∧ b.insured = 3 ∧ b.employers = 2 ∧ b.healthWorkers = 4 ∧
        b.healthWorkers ≤ b.hospital + b.healthCentres + b.others }

/-- Witness: the Government appoints the board of this canton's institute. -/
def witness : Appointment := { institute := .gorazde }

/-- On the reading `complete` every appointment of this institute's board collides: seven members against nine. -/
theorem collide_of (a : Appointment) (h : a.institute = .gorazde) :
    Collide (cantonalBoard .complete) federalBoard a :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl (Or.inl h), fun b hb => by
    obtain ⟨h1, h2, h3, h4, h5⟩ := hb.1
    have h9 : b.insured + b.employers + b.hospital + b.healthCentres + b.others = 9 := hb.2.1
    have h0 := h5 rfl
    omega⟩

/-- The witness in words: in 2026 the Government of Bosansko-podrinjski kanton Goražde appoints the governing board of the
canton's health insurance institute. Cantonal čl. 14 st. 2, read as the whole board, wants three members from the insurance
beneficiaries, two from the employers, one from the Cantonal Hospital and one from the health centres: seven, at most two of
them health workers' seats. Federal čl. 101 st. 2 wants nine, four of them from the health workers. No board has both. The
norms are of two legal orders and neither yields, so no reconciling rule decides. -/
theorem conflict : GenuineConflict (cantonalBoard .complete) federalBoard :=
  ⟨witness, collide_of witness rfl, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The collision does not need the total: the seats for the health sector alone, two against four, exclude each other. -/
theorem health_seats_exclude (b : Board)
    (hc : b.hospital = 1 ∧ b.healthCentres = 1 ∧ b.others = 0) :
    ¬ (b.healthWorkers = 4 ∧ b.healthWorkers ≤ b.hospital + b.healthCentres + b.others) := by
  omega

/-- The other reading: if the cantonal list is a minimum, a board of nine whose hospital and health centre members and two
further members are health workers meets both laws. The finding rests on the reading `complete`. -/
theorem minimum_reading_compatible (a : Appointment) : ¬ Collide (cantonalBoard .minimum) federalBoard a := by
  intro ⟨_, _, h⟩
  exact h ⟨3, 2, 1, 1, 2, 4⟩
    ⟨⟨rfl, rfl, rfl, rfl, fun h => ListReading.noConfusion h⟩, rfl, rfl, rfl, rfl, by decide⟩

/-- Control: the board of another canton's institute, or of the Federal one, is outside the cantonal law. -/
theorem no_collision_elsewhere (a : Appointment) (h : a.institute ≠ .gorazde) (r : ListReading) :
    ¬ Collide (cantonalBoard r) federalBoard a :=
  fun hc => h hc.1.1

end BihLaw.Findings.Bih1021
