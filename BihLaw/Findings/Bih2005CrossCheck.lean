import BihLaw.Defeasible

/-!
# BIH-2005, cross-check (MH-1777)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

The rate of the risk premium is read from a matrix by the applicant's class and the maturity of the guaranteed debt:
'< 5 god.', '5 do 10 god.', '10 do15 god.', '15 do 25 god.'. A debt of exactly 10 years stands in two columns, and so
does one of exactly 15 years.
-/

namespace BihLaw.Findings.Bih2005CrossCheck

/-- A maturity: full years and the days beyond them. -/
structure Maturity where
  years : Nat
  days : Nat

/-- At least `n` years. -/
def Maturity.AtLeast (m : Maturity) (n : Nat) : Prop := n ≤ m.years

/-- At most `n` years. -/
def Maturity.AtMost (m : Maturity) (n : Nat) : Prop := m.years < n ∨ (m.years = n ∧ m.days = 0)

/-- The rows of the three matrices. -/
inductive Row where
  /-- Član 2 (cantons, cities, municipalities): fiscal limits met, ≥4, 3, 2, ≤1 -/
  | pub4 | pub3 | pub2 | pub1
  /-- Član 3 (non-financial subjects): Visoka, Prihvatljiva, Loša, Vrlo loša -/
  | high | acceptable | bad | veryBad
  /-- Član 4 (banks): prudential limits met, ≥4, 3, 2, ≤1 -/
  | bank4 | bank3 | bank2 | bank1
  deriving DecidableEq

/-- The last three columns. -/
inductive Column where
  | from5to10 | from10to15 | from15to25
  deriving DecidableEq

/-- The matrices of Član 2 st. 2, Član 3 st. 1 and Član 4 st. 2, in hundredths of a per cent. -/
def rate : Row → Column → Nat
  | .pub4, .from5to10 => 60 | .pub4, .from10to15 => 75 | .pub4, .from15to25 => 90
  | .pub3, .from5to10 => 90 | .pub3, .from10to15 => 110 | .pub3, .from15to25 => 130
  | .pub2, .from5to10 => 120 | .pub2, .from10to15 => 140 | .pub2, .from15to25 => 160
  | .pub1, .from5to10 => 150 | .pub1, .from10to15 => 175 | .pub1, .from15to25 => 200
  | .high, .from5to10 => 90 | .high, .from10to15 => 110 | .high, .from15to25 => 130
  | .acceptable, .from5to10 => 120 | .acceptable, .from10to15 => 140 | .acceptable, .from15to25 => 160
  | .bad, .from5to10 => 175 | .bad, .from10to15 => 200 | .bad, .from15to25 => 225
  | .veryBad, .from5to10 => 225 | .veryBad, .from10to15 => 250 | .veryBad, .from15to25 => 275
  | .bank4, .from5to10 => 65 | .bank4, .from10to15 => 85 | .bank4, .from15to25 => 105
  | .bank3, .from5to10 => 95 | .bank3, .from10to15 => 115 | .bank3, .from15to25 => 135
  | .bank2, .from5to10 => 150 | .bank2, .from10to15 => 175 | .bank2, .from15to25 => 200
  | .bank1, .from5to10 => 200 | .bank1, .from10to15 => 225 | .bank1, .from15to25 => 250

/-- 'Ročnost 5 do 10 god.', '10 do15 god.', '15 do 25 god.', both ends included. The lower end: the first column is
'< 5 god.', so exactly 5 years can only stand in '5 do 10'. The upper end: the longest guaranteed debt has 25 years
('najduže do 25 godina', law čl. 42 st. 1, rulebook čl. 4 st. 1), and it can only stand in '15 do 25'. The three
headings are worded alike, so each takes in both its ends. -/
def Column.Holds : Column → Maturity → Prop
  | .from5to10, m => m.AtLeast 5 ∧ m.AtMost 10
  | .from10to15, m => m.AtLeast 10 ∧ m.AtMost 15
  | .from15to25, m => m.AtLeast 15 ∧ m.AtMost 25

/-- An applicant for a guarantee whose premium rate is being set. -/
structure Situation where
  /-- has a valid rating of an international agency (Prilog 2, Član 1 st. 1; čl. 10 st. 6 and 7) -/
  hasRating : Bool
  /-- the row the applicant falls in; `none` where the matrix has no row for it (the class 'Granična' of Član 3) -/
  row : Option Row
  /-- 'ročnost garantiranog duga' -/
  maturity : Maturity

def rulebookSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .bylaw
  act := "Pravilnik o postupku izdavanja garancija"
  gazette := "Službene novine Federacije BiH 98/25"
  article := article

/-- One column of the matrices as a norm; the conduct is the rate read from the matrix, in hundredths of a per cent.

Čl. 10 st. 7: 'Visina stope premije rizika za tražioce garancije koji ne posjeduju važeći kreditni rejting … određuje se
… u skladu sa Metodologijom iz Priloga 2'. Prilog 2, Član 1 st. 1: 'primjenjuje na sve tražioce garancije koji ne
posjeduju važeći kreditni rejting'; Član 2 st. 2: 'Stopa premije rizika se određuje na osnovu broja zadovoljenih
fiskalnih limita … i ročnosti garantiranog duga, prema sljedećoj matrici'; Član 3 st. 1 and Član 4 st. 2 likewise.

The reductions (Član 2 st. 3, Član 3 st. 2, Član 4 st. 3) and the additions of Član 3 are made on the rate so found:
they presuppose it and do not choose the column. In force on 25. 12. 2025, the day after publication (čl. 15). -/
def columnRate (k : Column) : Norm Situation Nat where
  source := rulebookSource "Prilog 2"
  enacted := 20251225
  scope s := s.hasRating = false ∧ s.row.isSome = true ∧ k.Holds s.maturity
  deontic := .duty fun s c => ∀ r, s.row = some r → c = rate r k

/-- A canton without a rating that meets three of the five limits, and a debt of `m`. -/
def canton (m : Maturity) : Situation := ⟨false, some .pub3, m⟩

/-- Two columns that share an end, each with a maturity of its own, and rates that differ in every row. -/
theorem conflict_of {k l : Column} (r : Row) (m mk ml : Maturity) (hk : k.Holds m) (hl : l.Holds m)
    (hk1 : k.Holds mk) (hk2 : ¬ l.Holds mk) (hl1 : l.Holds ml) (hl2 : ¬ k.Holds ml)
    (hne : rate r k ≠ rate r l) : GenuineConflict (columnRate k) (columnRate l) := by
  refine ⟨⟨false, some r, m⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, hk⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, hl⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := canton mk) ⟨rfl, rfl, hk1⟩ (fun h => hk2 h.2.2))
      (not_moreSpecific_of (t := canton ml) ⟨rfl, rfl, hl1⟩ (fun h => hl2 h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro c ⟨h, h'⟩
  exact hne ((h r rfl).symm.trans (h' r rfl))

/-- Every row of the three matrices, a debt of exactly 10 years. -/
theorem conflict_at_10 (r : Row) : GenuineConflict (columnRate .from5to10) (columnRate .from10to15) :=
  conflict_of r ⟨10, 0⟩ ⟨5, 0⟩ ⟨12, 0⟩ (by simp [Column.Holds, Maturity.AtLeast, Maturity.AtMost])
    (by simp [Column.Holds, Maturity.AtLeast, Maturity.AtMost])
    (by simp [Column.Holds, Maturity.AtLeast, Maturity.AtMost])
    (by simp [Column.Holds, Maturity.AtLeast, Maturity.AtMost])
    (by simp [Column.Holds, Maturity.AtLeast, Maturity.AtMost])
    (by simp [Column.Holds, Maturity.AtLeast, Maturity.AtMost])
    (by cases r <;> decide)

/-- Every row, a debt of exactly 15 years. -/
theorem conflict_at_15 (r : Row) : GenuineConflict (columnRate .from10to15) (columnRate .from15to25) :=
  conflict_of r ⟨15, 0⟩ ⟨12, 0⟩ ⟨20, 0⟩ (by simp [Column.Holds, Maturity.AtLeast, Maturity.AtMost])
    (by simp [Column.Holds, Maturity.AtLeast, Maturity.AtMost])
    (by simp [Column.Holds, Maturity.AtLeast, Maturity.AtMost])
    (by simp [Column.Holds, Maturity.AtLeast, Maturity.AtMost])
    (by simp [Column.Holds, Maturity.AtLeast, Maturity.AtMost])
    (by simp [Column.Holds, Maturity.AtLeast, Maturity.AtMost])
    (by cases r <;> decide)

/-- A canton without a rating meets three fiscal limits and asks for a guarantee of a debt of exactly 10 years. The
column '5 do 10' gives 0,90%, the column '10 do15' 1,10%; the premium has one rate. Neither column is narrower than the
other, and the rulebook does not say which takes the shared year. -/
theorem conflict : GenuineConflict (columnRate .from5to10) (columnRate .from10to15) :=
  conflict_at_10 .pub3

/-- Control: a day more than 10 years and only one of the two columns holds. -/
theorem no_overlap_past_10 (y d : Nat) (h : 10 < y ∨ (y = 10 ∧ 0 < d)) : ¬ Column.from5to10.Holds ⟨y, d⟩ := by
  simp only [Column.Holds, Maturity.AtLeast, Maturity.AtMost]
  omega

/-- Control: below 10 years the column '10 do15' does not hold. -/
theorem no_overlap_below_10 (y d : Nat) (h : y < 10) : ¬ Column.from10to15.Holds ⟨y, d⟩ := by
  simp only [Column.Holds, Maturity.AtLeast, Maturity.AtMost]
  omega

end BihLaw.Findings.Bih2005CrossCheck
