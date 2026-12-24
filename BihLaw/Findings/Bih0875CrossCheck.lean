import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0875, cross-check (MH-1158)

Second formalization, written without reading `BihLaw.Findings.Bih0875` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1158 and the texts in
`corpus/canton-10/zakon-o-zdravstvenoj-zastiti/` (Narodne novine Hercegbosanske županije 11/05, 10/22) and
`corpus/fbih/zakon-o-zdravstvenoj-zastiti/` (Službene novine Federacije BiH 46/10, 75/13).

**The texts.**

* Cantonal čl. 43 st. 2 (as replaced by 10/22): "Upravno vijeće zdravstvene ustanove u vlasništvu Županije, odnosno općine ima
  pet članova i čine ga predstavnici: - osnivača - tri člana, od kojih jedan mora biti u ime županijskoga ministarstva
  zdravstva, - stručnih djelatnika zdravstvenih ustanova - dva člana, od kojih jedan mora biti iz reda zdravstvenih djelatnika."
* Federal čl. 64 st. 5: "Upravni odbor zdravstvene ustanove u svojini opštine ima tri člana i čine ga predstavnici: • osnivača -
  jedan član; • stručnih radnika zdravstvene ustanove - jedan član; • kantonalnog ministarstva - jedan član."
* Federal čl. 64 st. 4: for an institution owned by a canton, five members divided as in the cantonal st. 2.
* The body is the same one: "Zdravstvenom ustanovom upravlja upravno vijeće" (cantonal čl. 43 st. 1), "… upravlja upravni odbor"
  (federal čl. 64 st. 1). For a municipality's institution the municipal council appoints it on the mayor's proposal under
  both laws (cantonal čl. 43 st. 3, federal čl. 64 st. 8), so one appointment has to follow both.
* The federal law governs health care "na teritoriji Federacije Bosne i Hercegovine" (čl. 1). Its čl. 53 st. 7 lets cantons
  "bliže odrediti osnivanje" of primary-care institutions: their founding, not the make-up of their boards. Čl. 64 st. 17
  refers to the rules on institutions only for the election, recall and term, and only "ako ovim zakonom nije drugačije
  određeno"; cantonal čl. 43 st. 10 says the same. Neither st. 2 nor st. 5 yields to the other law.

**Readings.** "Od kojih jedan mora biti" is read as at least one. The members are counted by the group they represent;
nothing depends on that, since the total alone differs (`sizes_differ`).

**The witness.** The council of a municipality in Kanton 10 appoints the board of the dom zdravlja it owns.
-/

namespace BihLaw.Findings.Bih0875CrossCheck

open BihLaw

/-- Who owns ('u vlasništvu', 'u svojini') the health institution. -/
inductive Owner where
  | municipality
  | canton
  | federation
  /-- a canton or cantons together with the Federation (federal čl. 64 st. 3) -/
  | joint
  | privatePerson
  deriving DecidableEq, Repr

/-- The governing board of a health institution is being appointed. -/
structure Situation where
  owner : Owner
  /-- the institution is in Kanton 10 -/
  inCanton10 : Bool
  deriving DecidableEq, Repr

/-- The board appointed: how many members represent each group. -/
structure Board where
  /-- representatives of the founder -/
  founder : Nat
  /-- of these, members in the name of the cantonal ministry of health -/
  founderForMinistry : Nat
  /-- representatives of the professional staff -/
  staff : Nat
  /-- of these, health workers -/
  staffHealthWorkers : Nat
  /-- members representing the cantonal ministry as a group of its own -/
  ministry : Nat
  deriving DecidableEq, Repr

def Board.size (b : Board) : Nat := b.founder + b.staff + b.ministry

/-- Five members: three for the founder, one of them for the ministry; two for the staff, one of them a health worker. -/
def FiveMembers (b : Board) : Prop :=
  b.founder = 3 ∧ 1 ≤ b.founderForMinistry ∧ b.founderForMinistry ≤ b.founder ∧
    b.staff = 2 ∧ 1 ≤ b.staffHealthWorkers ∧ b.staffHealthWorkers ≤ b.staff ∧ b.ministry = 0

/-- Three members: one each for the founder, the staff and the cantonal ministry. -/
def ThreeMembers (b : Board) : Prop :=
  b.founder = 1 ∧ b.staff = 1 ∧ b.ministry = 1

def cantonSrc : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article := "čl. 43 st. 2" }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Cantonal čl. 43 st. 2: an institution 'u vlasništvu Županije, odnosno općine' in the canton. -/
def cantonBoard : Norm Situation Board where
  source := cantonSrc
  enacted := 20220921
  scope s := s.inCanton10 = true ∧ (s.owner = .canton ∨ s.owner = .municipality)
  deontic := .duty fun _ b => FiveMembers b

/-- Federal čl. 64 st. 5: an institution 'u svojini opštine', anywhere in the Federation. -/
def fbihBoard : Norm Situation Board where
  source := fbihSrc "čl. 64 st. 5"
  enacted := 20100810
  scope s := s.owner = .municipality
  deontic := .duty fun _ b => ThreeMembers b

/-- Federal čl. 64 st. 4: an institution 'u svojini kantona' (the control). -/
def fbihBoardCantonOwned : Norm Situation Board where
  source := fbihSrc "čl. 64 st. 4"
  enacted := 20100810
  scope s := s.owner = .canton
  deontic := .duty fun _ b => FiveMembers b

/-- However the seats are labelled, the cantonal board has five members and the federal one three. -/
theorem sizes_differ (b : Board) : (FiveMembers b → b.size = 5) ∧ (ThreeMembers b → b.size = 3) := by
  constructor
  · intro ⟨h1, _, _, h2, _, _, h3⟩
    simp [Board.size, h1, h2, h3]
  · intro ⟨h1, h2, h3⟩
    simp [Board.size, h1, h2, h3]

def municipalClinic : Situation := { owner := .municipality, inCanton10 := true }

/-- The board of a dom zdravlja owned by a municipality in Kanton 10: the cantonal law asks for five members, the federal law
for three, and no board has both sizes. The laws are of two legal orders and neither yields. -/
theorem conflict : GenuineConflict cantonBoard fbihBoard := by
  refine ⟨municipalClinic, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by simp [cantonBoard, fbihBoard, cantonSrc, fbihSrc]) (fun h => h) (fun h => h)⟩
  intro b ⟨h5, h3⟩
  have a := (sizes_differ b).1 h5
  have c := (sizes_differ b).2 h3
  omega

/-- No clash where the canton owns the institution: the two laws ask for the same board. -/
theorem no_clash_canton_owned (s : Situation) : ¬ Collide cantonBoard fbihBoardCantonOwned s := by
  intro ⟨_, _, h⟩
  have hb : FiveMembers ⟨3, 1, 2, 1, 0⟩ := by simp [FiveMembers]
  exact h ⟨3, 1, 2, 1, 0⟩ ⟨hb, hb⟩

end BihLaw.Findings.Bih0875CrossCheck
