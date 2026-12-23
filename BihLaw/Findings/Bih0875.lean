import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0875: the governing board of a health institution owned by a municipality in Kanton 10: five members (HBŽ Zakon o zdravstvenoj zaštiti čl. 43 st. 2, as replaced by 10/22) vs three members (FBiH Zakon o zdravstvenoj zaštiti čl. 64 st. 5)

Kanton 10 (Hercegbosanska županija): Zakon o zdravstvenoj zaštiti (Narodne novine Hercegbosanske županije 11/05, 10/22;
11/05 with 10/22 applied in `corpus/`, not an official consolidation). Federation: Zakon o zdravstvenoj zaštiti (Službene
novine Federacije BiH 46/10, 75/13; 75/13 replaces only čl. 53). Formalized in MH-829.

Dates. Cantonal čl. 43 is the text of 10/22 čl. 1 (issue of 13 September 2022, in force on the eighth day after
publication, its čl. 7: 21 September 2022). Federal čl. 64 is the text of 46/10 (published 2 August 2010, in force on the
eighth day after, čl. 249: 10 August 2010). The witness is of 2026, when both govern.

Why both texts govern the case.
* The federal law governs health care in the whole Federation (čl. 1). Its čl. 64 writes the board by owner: st. 2 the
  Federation, st. 3 cantons and the Federation together, st. 4 a canton, st. 5 a municipality; st. 8 has the municipal
  council appoint the board of st. 5 on the municipal head's proposal.
* The cantonal čl. 43 st. 2 has one formula for institutions 'u vlasništvu Županije, odnosno općine'; st. 3 has the same
  municipal council appoint on the same proposal ('odnosno općinsko vijeće na prijedlog općinskog načelnika').
* Both laws let a municipality found a dom zdravlja (cantonal čl. 33 st. 4, čl. 34 st. 2; federal čl. 53 st. 5, čl. 54
  st. 3).

Why no reconciling rule decides. The norms belong to two legal orders, so *lex specialis* and *lex posterior* do not order
them (`unsettled_of_order_ne`). Neither yields on composition: cantonal st. 4 and federal st. 9 leave the municipality only
the 'bliže kriterije' for appointment, st. 8 / st. 16 concern the procedure of appointment, and cantonal st. 10 and federal
st. 17 ('ako ovim zakonom nije drukčije određeno') the manner of election, recall and mandate. Health is a competence
shared by the Federation and the cantons (FBiH Constitution čl. III.2 tač. b); no priority clause of the Constitution is
encoded, as in BIH-0458 and BIH-0460.

Modelling choices.
* Situation: a public health institution and its owner. Conduct: the board, counted by whom each member represents; each
  member represents one group.
* The founder's 'tri člana, od kojih jedan mora biti u ime županijskoga ministarstva' (cantonal) are counted as `founder +
  ministry = 3` with at least one for the ministry; the federal st. 5 lists the ministry's member beside the founder's.
  The collision does not rest on that reading: the sizes alone, five and three, exclude each other
  (`collide_of`).
* Private and mixed institutions (cantonal čl. 51 st. 2: at least three members, appointed by the owner) are under neither
  norm.
-/

namespace BihLaw.Findings.Bih0875

open BihLaw

/-- Who owns the health institution (cantonal čl. 34, čl. 43 st. 2, čl. 51; federal čl. 54, čl. 64 st. 2–5). -/
inductive Owner where
  | federation
  | cantonsAndFederation
  | canton
  | municipality
  | privateOrMixed
  deriving DecidableEq, Repr

/-- A health institution in Kanton 10 whose governing board is appointed. -/
structure Institution where
  owner : Owner
  deriving Repr

/-- The board, counted by whom each member represents. -/
structure Board where
  /-- Members representing the founder, other than those sitting for the cantonal ministry. -/
  founder : Nat
  /-- Members sitting for the cantonal ministry of health. -/
  ministry : Nat
  /-- Members representing the professional staff. -/
  staff : Nat
  /-- Of `staff`, those who are health workers. -/
  staffHealth : Nat
  deriving DecidableEq, Repr

/-- The number of members. -/
def Board.size (b : Board) : Nat := b.founder + b.ministry + b.staff

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Cantonal čl. 43 st. 2: "Upravno vijeće zdravstvene ustanove u vlasništvu Županije, odnosno općine ima pet članova i
čine ga predstavnici: - osnivača - tri člana, od kojih jedan mora biti u ime županijskoga ministarstva zdravstva, -
stručnih djelatnika zdravstvenih ustanova - dva člana, od kojih jedan mora biti iz reda zdravstvenih djelatnika."

Conditions encoded: an institution owned by the Županija or a municipality. Compliant: five members, three for the founder
(at least one of them for the ministry), two for the staff (at least one a health worker). -/
def cantonalBoard : Norm Institution Board :=
  { source := cantonSrc "čl. 43 st. 2"
    enacted := 20220921
    scope := fun i => i.owner = .canton ∨ i.owner = .municipality
    deontic := .duty fun _ b =>
      b.size = 5 ∧ b.founder + b.ministry = 3 ∧ 1 ≤ b.ministry ∧ b.staff = 2 ∧
        1 ≤ b.staffHealth ∧ b.staffHealth ≤ b.staff }

/-- Federal čl. 64 st. 5: "Upravni odbor zdravstvene ustanove u svojini opštine ima tri člana i čine ga predstavnici: •
osnivača - jedan član; • stručnih radnika zdravstvene ustanove - jedan član; • kantonalnog ministarstva - jedan član."

Conditions encoded: an institution owned by a municipality. Compliant: three members, one for each group. -/
def federalMunicipalBoard : Norm Institution Board :=
  { source := fbihSrc "čl. 64 st. 5"
    enacted := 20100810
    scope := fun i => i.owner = .municipality
    deontic := .duty fun _ b =>
      b.size = 3 ∧ b.founder = 1 ∧ b.staff = 1 ∧ b.ministry = 1 ∧ b.staffHealth ≤ b.staff }

/-- Federal čl. 64 st. 4 (control): "Upravni odbor zdravstvene ustanove u svojini kantona ima pet članova i čine ga
predstavnici: • osnivača - tri člana, od kojih jedan mora biti u ime kantonalnog ministarstva, • stručnih radnika
zdravstvenih ustanova - dva člana, od kojih jedan mora biti iz reda zdravstvenih radnika." -/
def federalCantonalBoard : Norm Institution Board :=
  { source := fbihSrc "čl. 64 st. 4"
    enacted := 20100810
    scope := fun i => i.owner = .canton
    deontic := .duty fun _ b =>
      b.size = 5 ∧ b.founder + b.ministry = 3 ∧ 1 ≤ b.ministry ∧ b.staff = 2 ∧
        1 ≤ b.staffHealth ∧ b.staffHealth ≤ b.staff }

/-- Witness: a dom zdravlja founded and owned by a municipality in Kanton 10. -/
def witness : Institution := { owner := .municipality }

/-- Every municipal institution collides, by the size of the board alone. -/
theorem collide_of (i : Institution) (h : i.owner = .municipality) :
    Collide cantonalBoard federalMunicipalBoard i :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inr h), Norm.applies_of_no_exceptions rfl h,
    fun _ ⟨⟨h5, _⟩, ⟨h3, _⟩⟩ => by omega⟩

/-- The witness in words: in 2026 the council of a municipality in Kanton 10 appoints, on the municipal head's proposal,
the governing board of a dom zdravlja the municipality founded and owns. Cantonal čl. 43 st. 2 governs it as an
institution 'u vlasništvu … općine': five members, three for the founder (one of them for the cantonal ministry) and two
for the professional staff. Federal čl. 64 st. 5 governs it as an institution 'u svojini opštine': three members, one each
for the founder, the staff and the cantonal ministry. No board has both five and three members. The norms are of two legal
orders and neither yields, so no reconciling rule decides. -/
theorem conflict : GenuineConflict cantonalBoard federalMunicipalBoard :=
  ⟨witness, collide_of witness rfl, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: each norm can be met on its own. -/
theorem each_meetable :
    (∃ b : Board, b.size = 5 ∧ b.founder + b.ministry = 3 ∧ 1 ≤ b.ministry ∧ b.staff = 2 ∧
      1 ≤ b.staffHealth ∧ b.staffHealth ≤ b.staff) ∧
    (∃ b : Board, b.size = 3 ∧ b.founder = 1 ∧ b.staff = 1 ∧ b.ministry = 1 ∧ b.staffHealth ≤ b.staff) :=
  ⟨⟨⟨2, 1, 2, 1⟩, by decide⟩, ⟨⟨1, 1, 1, 1⟩, by decide⟩⟩

/-- Control: for an institution of the canton the two laws ask for the same board (federal st. 4); nothing collides. -/
theorem cantonal_compatible (i : Institution) : ¬ Collide cantonalBoard federalCantonalBoard i := by
  intro ⟨_, _, h⟩
  have hb : Board.size ⟨2, 1, 2, 1⟩ = 5 ∧ 2 + 1 = 3 ∧ 1 ≤ 1 ∧ 2 = 2 ∧ 1 ≤ 1 ∧ 1 ≤ 2 := by decide
  exact h ⟨2, 1, 2, 1⟩ ⟨hb, hb⟩

/-- Control: an institution not owned by a municipality is outside federal čl. 64 st. 5. -/
theorem no_collision_other_owner (i : Institution) (h : i.owner ≠ .municipality) :
    ¬ Collide cantonalBoard federalMunicipalBoard i :=
  fun hc => h hc.2.1.1

end BihLaw.Findings.Bih0875
