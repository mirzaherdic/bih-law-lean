import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2005: risk premium for a guaranteed debt with a maturity of exactly 10 (or 15) years: two rates (FBiH Pravilnik o postupku izdavanja garancija, Prilog 2, matrices of Član 2, 3 and 4)

Formalized in MH-1440.

Pravilnik o postupku izdavanja garancija (Službene novine Federacije BiH 98/25), Prilog 2:
* Član 1 st. 1: the methodology applies to applicants 'koji ne posjeduju važeći kreditni rejting'; st. 2: cantons, cities and municipalities;
  non-financial entities; banks. St. 3: the premium is set 'na osnovu procjene kreditne sposobnosti i ročnosti garantiranog duga, primjenom …
  pripadajućih matrica'.
* The three matrices have the columns 'Ročnost < 5 god. | Ročnost 5 do 10 god. | Ročnost 10 do15 god. | Ročnost 15 do 25 god.' Rates:
  - Član 2 st. 2 (limits met): '≥4 | 0,50% | 0,60% | 0,75% | 0,90%', '3 | 0,75% | 0,90% | 1,10% | 1,30%', '2 | 1,00% | 1,20% | 1,40% | 1,60%',
    '≤1 | 1,25% | 1,50% | 1,75% | 2,00%';
  - Član 3 st. 1: 'Visoka | 0,75% | 0,90% | 1,10% | 1,30%', 'Prihvatljiva | 1,00% | 1,20% | 1,40% | 1,60%', 'Loša | 1,50% | 1,75% | 2,00% | 2,25%',
    'Vrlo loša | 2,00% | 2,25% | 2,50% | 2,75%';
  - Član 4 st. 2: '≥4 | 0,50% | 0,65% | 0,85% | 1,05%', '3 | 0,75% | 0,95% | 1,15% | 1,35%', '2 | 1,00% | 1,50% | 1,75% | 2,00%',
    '≤1 | 1,25% | 2,00% | 2,25% | 2,50%'.

Modelling choices.
* A column is a norm: for a maturity in it, the rate is the one of the applicant's row. The rate is the one the matrix gives, before the reduction
  of up to 30 % (Član 2 st. 3, Član 3 st. 2, Član 4 st. 3), which applies to the rate so set.
* Maturity is counted in months. The class 'Granična' has no row in the matrix (BIH-2007) and is not among the rows here.
* **The reading**: 'do 10' and 'do 15' include 10 and 15. The rulebook's čl. 4 st. 1 and the law's čl. 42 st. 1 allow a guarantee 'najduže do 25
  godina', which includes 25, so the last column 'do 25' must include it too or such a guarantee would have no rate; and the annex writes '<' where
  it means below ('< 5 god.'). The three columns are worded alike. Read as 'below', the columns do not meet (`apart_if_below`).
-/

namespace BihLaw.Findings.Bih2005

open BihLaw.Patterns

/-- How many limits (Član 2) or indicators (Član 4) are met. -/
inductive Met where
  | fourOrMore | three | two | oneOrLess
  deriving Repr, DecidableEq

/-- The classes of Član 3 that have a row in the matrix. -/
inductive Class where
  | visoka | prihvatljiva | losa | vrloLosa
  deriving Repr, DecidableEq

/-- The applicant's matrix and row. -/
inductive Row where
  /-- Član 2: a canton, city or municipality -/
  | government (m : Met)
  /-- Član 3: a non-financial entity -/
  | entity (c : Class)
  /-- Član 4: a bank -/
  | bank (m : Met)
  deriving Repr, DecidableEq

structure Request where
  row : Row
  /-- A valid rating of an international agency (then the methodology does not apply). -/
  rated : Bool
  /-- The maturity of the guaranteed debt. -/
  maturity : Qty .month
  deriving Repr

/-- The columns that share an end. -/
inductive Column where
  | from5to10 | from10to15 | from15to25
  deriving Repr, DecidableEq

def years (n : Nat) : Qty .month := ⟨n * 12⟩

/-- 'Ročnost 5 do 10 god.', 'Ročnost 10 do15 god.', 'Ročnost 15 do 25 god.', both ends included. -/
def Column.band : Column → Band .month
  | .from5to10 => ⟨.atLeast (years 5), .atMost (years 10)⟩
  | .from10to15 => ⟨.atLeast (years 10), .atMost (years 15)⟩
  | .from15to25 => ⟨.atLeast (years 15), .atMost (years 25)⟩

/-- The rates of the three matrices, in 0,01 %. -/
def rate : Row → Column → Qty .basisPoint
  | .government .fourOrMore, .from5to10 => pct 0 60
  | .government .fourOrMore, .from10to15 => pct 0 75
  | .government .fourOrMore, .from15to25 => pct 0 90
  | .government .three, .from5to10 => pct 0 90
  | .government .three, .from10to15 => pct 1 10
  | .government .three, .from15to25 => pct 1 30
  | .government .two, .from5to10 => pct 1 20
  | .government .two, .from10to15 => pct 1 40
  | .government .two, .from15to25 => pct 1 60
  | .government .oneOrLess, .from5to10 => pct 1 50
  | .government .oneOrLess, .from10to15 => pct 1 75
  | .government .oneOrLess, .from15to25 => pct 2 0
  | .entity .visoka, .from5to10 => pct 0 90
  | .entity .visoka, .from10to15 => pct 1 10
  | .entity .visoka, .from15to25 => pct 1 30
  | .entity .prihvatljiva, .from5to10 => pct 1 20
  | .entity .prihvatljiva, .from10to15 => pct 1 40
  | .entity .prihvatljiva, .from15to25 => pct 1 60
  | .entity .losa, .from5to10 => pct 1 75
  | .entity .losa, .from10to15 => pct 2 0
  | .entity .losa, .from15to25 => pct 2 25
  | .entity .vrloLosa, .from5to10 => pct 2 25
  | .entity .vrloLosa, .from10to15 => pct 2 50
  | .entity .vrloLosa, .from15to25 => pct 2 75
  | .bank .fourOrMore, .from5to10 => pct 0 65
  | .bank .fourOrMore, .from10to15 => pct 0 85
  | .bank .fourOrMore, .from15to25 => pct 1 5
  | .bank .three, .from5to10 => pct 0 95
  | .bank .three, .from10to15 => pct 1 15
  | .bank .three, .from15to25 => pct 1 35
  | .bank .two, .from5to10 => pct 1 50
  | .bank .two, .from10to15 => pct 1 75
  | .bank .two, .from15to25 => pct 2 0
  | .bank .oneOrLess, .from5to10 => pct 2 0
  | .bank .oneOrLess, .from10to15 => pct 2 25
  | .bank .oneOrLess, .from15to25 => pct 2 50

/-- One column of the matrices (quoted above). Conditions encoded: an applicant without a rating (Član 1 st. 1) and a maturity in the column.
Compliant: the rate of the applicant's row in that column. -/
def column (c : Column) : Norm Request (Qty .basisPoint) :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku izdavanja garancija",
        gazette := "Službene novine Federacije BiH 98/25", article := "Prilog 2" }
    enacted := 20251225
    scope := fun q => q.rated = false ∧ c.band.Contains q.maturity
    deontic := exactly fun q => rate q.row c }

/-- In every row of the three matrices neighbouring columns have different rates. -/
theorem rates_differ (r : Row) :
    rate r .from5to10 ≠ rate r .from10to15 ∧ rate r .from10to15 ≠ rate r .from15to25 := by
  cases r with
  | government m => cases m <;> decide
  | entity c => cases c <;> decide
  | bank m => cases m <;> decide

/-- At exactly 10 years every applicant without a rating has two rates. -/
theorem collide_at_10 (r : Row) : Collide (column .from5to10) (column .from10to15) ⟨r, false, years 10⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, (show Column.from5to10.band.Contains (years 10) by decide)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, (show Column.from10to15.band.Contains (years 10) by decide)⟩,
    clash_exactly (rates_differ r).1⟩

/-- The same at exactly 15 years. -/
theorem collide_at_15 (r : Row) : Collide (column .from10to15) (column .from15to25) ⟨r, false, years 15⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, (show Column.from10to15.band.Contains (years 15) by decide)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, (show Column.from15to25.band.Contains (years 15) by decide)⟩,
    clash_exactly (rates_differ r).2⟩

/-- A canton that meets four of the fiscal limits asks for a guarantee of a loan with a maturity of exactly 10 years. The column '5 do 10' gives
0,60 %, the column '10 do15' 0,75 %. Neither column is narrower (7 and 12 years), one act, no clause on priority: genuine. -/
theorem conflict : GenuineConflict (column .from5to10) (column .from10to15) :=
  genuine_of_one_act (collide_at_10 (.government .fourOrMore)) rfl
    (t₁ := ⟨.government .fourOrMore, false, years 7⟩) (t₂ := ⟨.government .fourOrMore, false, years 12⟩)
    ⟨rfl, by decide⟩ (fun h => absurd h.2 (by decide)) ⟨rfl, by decide⟩ (fun h => absurd h.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same for 15 years: 0,75 % and 0,90 %. -/
theorem conflict_15 : GenuineConflict (column .from10to15) (column .from15to25) :=
  genuine_of_one_act (collide_at_15 (.government .fourOrMore)) rfl
    (t₁ := ⟨.government .fourOrMore, false, years 12⟩) (t₂ := ⟨.government .fourOrMore, false, years 20⟩)
    ⟨rfl, by decide⟩ (fun h => absurd h.2 (by decide)) ⟨rfl, by decide⟩ (fun h => absurd h.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: with 'do' read as 'below' the columns do not meet. -/
theorem apart_if_below :
    (Band.mk (.atLeast (years 5)) (.below (years 10))).Disjoint ⟨.atLeast (years 10), .below (years 15)⟩ ∧
      (Band.mk (.atLeast (years 10)) (.below (years 15))).Disjoint ⟨.atLeast (years 15), .below (years 25)⟩ :=
  ⟨Band.halfOpen_disjoint _ _ _, Band.halfOpen_disjoint _ _ _⟩

end BihLaw.Findings.Bih2005
