import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2025: the percentage of the risk premium after the year of a reduction: fixed once (FBiH Zakon o dugu čl. 52 st. 6) vs a reduction for at most one fiscal year (guarantee rulebook, Prilog 2)

Formalized in MH-1449; the issuers of čl. 54 added in the cross-check (MH-1796).

Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 45/25), čl. 52 st. 6: 'Premija rizika
proporcionalna je nivou rizika po izdatoj garanciji i iskazuje se u procentu od iznosa duga na koji se izdaje garancija. Procenat premije
rizika se utvrđuje jednokratno prilikom odobravanja izdavanja garancije, a premija rizika se utvrđuje i naplaćuje godišnje, primjenom
utvrđenog procenta na ostatak duga koji garancija pokriva.' Čl. 52 speaks of the Federal Ministry of Finance (st. 1), so of guarantees of the
Federation; čl. 54 extends it to the others: 'Odredbe čl. 50. do 53. na odgovarajući način primjenjuju kantoni, gradovi i općine.'

Pravilnik o postupku izdavanja garancija (Službene novine Federacije BiH 98/25), Prilog 2 (applicants without an international credit rating,
Član 1 st. 1):
* Član 2 st. 3: 'Utvrđena premija rizika iz stava (3) može se dodatno umanjiti do 30%, ukoliko kanton, grad ili općina kumulativno ispunjava
  sljedeće kriterije: …';
* Član 2 st. 4: 'Umanjenje premije rizika se primjenjuje na baznu stopu premije rizika utvrđenu prema klasifikaciji iz stava (2) ovog člana …';
* Član 2 st. 5: 'Umanjenje premije rizika se primjenjuje najduže za jednu fiskalnu godinu, uz obaveznu reviziju dokumentacije.'
Član 3 st. 2 to 4 (enterprises) and Član 4 st. 3 to 5 (banks) have the same three rules.

**The reading** (`Fixed`): which percentage is the one 'utvrđen jednokratno'. `.reduced`: the percentage as approved, with the reduction. `.base`:
the base rate alone, the reduction being a step of the yearly account (st. 6: 'dokumentuje se u godišnjem obračunu'). The provisions collide on
both, in different years: on `.reduced` after the reduction has run out (`conflict`), on `.base` in the year of the reduction
(`conflict_base`), because the law has the premium of every year charged with the one percentage. Without a reduction they agree (`agree_without_reduction`).

**Priority.** A law and a bylaw: *lex superior* names the law and settles nothing. Čl. 44 lets the minister prescribe 'način obračuna i naplate
premije'; it does not say that the percentage may change, so no clause of the law yields.
-/

namespace BihLaw.Findings.Bih2025

/-- A guarantee in one fiscal year of its life. Rates are in hundredths of a per cent (0,60 % is 60). -/
structure GuaranteeYear where
  /-- An issued guarantee, of the Federation (čl. 52 st. 1) or of a canton, city or municipality (čl. 54). -/
  issued : Bool
  /-- The applicant has a valid international credit rating (then Prilog 2 does not apply). -/
  rated : Bool
  /-- The rate of the matrix for the applicant's class and the maturity. -/
  baseRate : Nat
  /-- The rate with the reduction granted at approval; none if no reduction was granted. -/
  reducedRate : Option Nat
  /-- The fiscal year, counted from the one the reduction was granted for (0). -/
  year : Nat
  /-- A new reduction was granted for this year after the review of the documents. -/
  renewed : Bool
  deriving Repr

/-- The rate with which the premium of the year is charged. -/
abbrev Rate := Nat

/-- Which percentage čl. 52 st. 6 fixes at approval. -/
inductive Fixed where
  | reduced
  | base
  deriving Repr, DecidableEq

/-- The percentage fixed at approval. -/
def fixedRate (f : Fixed) (g : GuaranteeYear) : Nat :=
  match f with
  | .reduced => g.reducedRate.getD g.baseRate
  | .base => g.baseRate

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/25", article := article }

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku izdavanja garancija",
    gazette := "Službene novine Federacije BiH 98/25", article := article }

/-- Čl. 52 st. 6 (quoted above). Conditions encoded: an issued guarantee, of any issuer (čl. 54). Compliant: the premium of the year is charged with the
percentage fixed at approval. -/
def fixedOnce (f : Fixed) : Norm GuaranteeYear Rate :=
  { source := law "čl. 52 st. 6"
    enacted := 20250626
    scope := fun g => g.issued = true
    deontic := .duty fun g r => r = fixedRate f g }

/-- Prilog 2, Član 2 st. 5 (Član 3 st. 4, Član 4 st. 5). Conditions encoded: no credit rating; a reduction was granted at approval; its fiscal
year is over and no new one was granted. Compliant: the reduction is no longer applied, so the rate is the base rate. -/
def oneYearOnly : Norm GuaranteeYear Rate :=
  { source := rulebook "Prilog 2"
    enacted := 20251225
    scope := fun g => g.rated = false ∧ g.reducedRate.isSome = true ∧ 0 < g.year ∧ g.renewed = false
    deontic := .duty fun g r => r = g.baseRate }

/-- Prilog 2, Član 2 st. 3 to 5: in its fiscal year the reduced rate may be charged ('može se dodatno umanjiti'). -/
def reductionInItsYear : Norm GuaranteeYear Rate :=
  { source := rulebook "Prilog 2"
    enacted := 20251225
    scope := fun g => g.rated = false ∧ g.reducedRate.isSome = true ∧ g.year = 0
    deontic := .permission fun g r => g.reducedRate = some r }

/-- A canton without a rating that meets four fiscal limits, a federal guarantee for a loan of seven years: base rate 0,60 %, reduced by 30 % to
0,42 %; the second fiscal year after the reduction, none granted again. -/
def witness : GuaranteeYear :=
  { issued := true, rated := false, baseRate := 60, reducedRate := some 42, year := 2, renewed := false }

/-- The guarantee was approved with 0,42 %. The law has every year's premium charged with that percentage; the annex ends the reduction, so
0,60 % is due. A law and a bylaw, no yielding clause: genuine. -/
theorem conflict : GenuineConflict (fixedOnce .reduced) oneYearOnly :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl⟩,
    fun r ⟨(h1 : r = 42), (h2 : r = 60)⟩ => absurd (h1.symm.trans h2) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading the collision moves to the year of the reduction: the annex allows 0,42 %, the law requires the fixed 0,60 %. -/
theorem conflict_base : GenuineConflict (fixedOnce .base) reductionInItsYear :=
  ⟨{ witness with year := 0 }, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨42, rfl, show ¬ ((42 : Nat) = 60) by decide⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: on `.base` the end of the reduction itself collides with nothing. -/
theorem no_conflict_base_later : ¬ GenuineConflict (fixedOnce .base) oneYearOnly :=
  fun ⟨g, ⟨_, _, h⟩, _⟩ => h g.baseRate ⟨rfl, rfl⟩

/-- Control: where no reduction was granted, both readings fix the base rate. -/
theorem agree_without_reduction (f : Fixed) (g : GuaranteeYear) (h : g.reducedRate = none) : fixedRate f g = g.baseRate := by
  cases f <;> simp [fixedRate, h]

end BihLaw.Findings.Bih2025
