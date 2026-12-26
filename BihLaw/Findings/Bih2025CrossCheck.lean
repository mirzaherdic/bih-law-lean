import BihLaw.Defeasible

/-!
# BIH-2025, cross-check (MH-1796)

Second formalization, written without reading `BihLaw.Findings.Bih2025` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1796 and the text in `corpus/`.

**The law** (Zakon o dugu, zaduživanju i garancijama u FBiH, čl. 52 st. 6): "Premija rizika proporcionalna je nivou rizika po
izdatoj garanciji i iskazuje se u procentu od iznosa duga na koji se izdaje garancija. Procenat premije rizika se utvrđuje
jednokratno prilikom odobravanja izdavanja garancije, a premija rizika se utvrđuje i naplaćuje godišnje, primjenom utvrđenog
procenta na ostatak duga koji garancija pokriva." So one percentage, fixed once, is applied in every year. Čl. 54 applies
čl. 50 to 53 to cantons, cities and municipalities.

**The rulebook** (Pravilnik o postupku izdavanja garancija, Prilog 2), for applicants without a valid international credit
rating (Član 1 st. 1; čl. 10 st. 7). A reduction of the premium of up to 30 % may be given to a canton, city or municipality
(Član 2 st. 3), a non-financial entity (Član 3 st. 2) and a bank (Član 4 st. 3), on listed criteria. It "se primjenjuje na
baznu stopu premije rizika" and "se primjenjuje najduže za jednu fiskalnu godinu, uz obaveznu reviziju dokumentacije"
(Član 2 st. 5, Član 3 st. 4, Član 4 st. 5). When the fiscal year is over, the rate is again the one without the reduction.

**Readings.** (1) "Uz obaveznu reviziju dokumentacije" could mean that the reduction may be given anew after a review. The
rulebook norm below therefore governs only years for which no new reduction was given; the conflict does not depend on whether
one could be. (2) The percentage 'fixed at approval' is the one the first premium was charged by, the reduced one. If instead
the rate before the reduction were the fixed one, the reduced first year itself would depart from the law
(`conflict_if_base_is_fixed`). (3) A percentage fixed at approval as a schedule (reduced for one year, full afterwards) is not
what the law describes: it speaks of one 'procenat', applied each year to the remaining debt.

**Other rules looked at.** The Government's Odluka o uspostavljanju i upravljanju Garancijskim fondom (3/26), tač. VIII st. 1,
repeats čl. 52 st. 6 for guarantees of the Federation and has no reduction. It is a bylaw, does not repeal the rulebook, and
does not cover guarantees of cantons, cities and municipalities (`conflict_canton`). Čl. 44 lets the minister prescribe how the
premium is calculated and charged; it gives no power to depart from čl. 52 st. 6.
-/

namespace BihLaw.Findings.Bih2025CrossCheck

open BihLaw

/-- Who issues the guarantee (čl. 39 st. 1; rulebook čl. 1 st. 2). -/
inductive Issuer where
  | federacija
  | kanton
  | gradOpcina
  deriving DecidableEq, Repr

/-- The conditions of a bank's reduction, Prilog 2 Član 4 st. 3 a), items 1 to 6. -/
structure BankConditions where
  noSupervisoryMeasures : Bool
  positiveResult : Bool
  nplAndCoverage : Bool
  liquidity : Bool
  relatedExposure : Bool
  cleanAudit : Bool
  deriving DecidableEq, Repr

def BankConditions.count (b : BankConditions) : Nat :=
  b.noSupervisoryMeasures.toNat + b.positiveResult.toNat + b.nplAndCoverage.toNat + b.liquidity.toNat +
    b.relatedExposure.toNat + b.cleanAudit.toNat

/-- The applicant (Prilog 2 Član 1 st. 2), with the criteria of the reduction for its category. -/
inductive Applicant where
  /-- Član 2 st. 3: a) pays wages, contributions and debt on time; b) no overdue debts to suppliers; c) surplus or balanced
  budget in the last two years -/
  | kantonGradOpcina (onTime noArrears balanced : Bool)
  /-- Član 3 st. 2: a) no delay towards the issuer in two years; b) positive audit opinions; c) adopted business and
  repayment plan -/
  | nefinansijski (onTime cleanAudit plan : Bool)
  /-- Član 4 st. 3 -/
  | banka (conditions : BankConditions)
  deriving DecidableEq, Repr

/-- The largest reduction, in percent of the rate, the rulebook lets the applicant have. -/
def maxReduction : Applicant → Nat
  | .kantonGradOpcina a b c => if a && b && c then 30 else 0
  | .nefinansijski a b c => if a && b && c then 30 else 0
  | .banka b =>
    if b.count = 6 then 30
    else if 4 ≤ b.count ∧ b.noSupervisoryMeasures ∧ b.nplAndCoverage then 20
    else if 3 ≤ b.count ∧ b.noSupervisoryMeasures then 10
    else 0

/-- A yearly premium of an issued guarantee. Rates are in 1/10 000 of a percent (0,60 % is 6 000). -/
structure Situation where
  issuer : Issuer
  applicant : Applicant
  /-- a valid rating of Moody's, Standard & Poor's or Fitch -/
  rated : Bool
  /-- the rate the matrix of Prilog 2 gives, before any reduction -/
  baseRate : Nat
  /-- the reduction applied when the guarantee was approved, in percent of the rate -/
  reduction : Nat
  /-- the day the guarantee was approved, `YYYYMMDD` -/
  approved : Nat
  /-- the fiscal (calendar) year in which the reduction was first applied: that of approval -/
  firstYear : Nat
  /-- the fiscal year for which the premium is charged -/
  premiumYear : Nat
  /-- a new reduction has been given for the premium's year after a review of the documents -/
  renewed : Bool
  /-- the guarantee is still in force and covers debt not yet repaid -/
  outstanding : Bool
  deriving DecidableEq, Repr

/-- The rate the first premium was charged by. -/
def Situation.reducedRate (s : Situation) : Nat := s.baseRate * (100 - s.reduction) / 100

/-- The percentage by which the year's premium is calculated. -/
abbrev Rate := Nat

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/25"
    article := "čl. 52 st. 6" }

def rulebookSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o postupku izdavanja garancija"
    gazette := "Službene novine Federacije BiH 98/25"
    article := "Prilog 2, Član 2 st. 5, Član 3 st. 4, Član 4 st. 5" }

/-- Čl. 52 st. 6 with st. 1 ('za svaku izdatu garanciju') and čl. 54: every guarantee, of any issuer, approved under the law
(in force from 26. 6. 2025, čl. 94), in every year in which it covers debt. The premium is calculated by the percentage fixed
once at approval, `fixed s`. -/
def fixedOnce (fixed : Situation → Rate) : Norm Situation Rate where
  source := lawSource
  enacted := 20250626
  scope s := 20250626 ≤ s.approved ∧ s.firstYear = s.approved / 10000 ∧ s.firstYear ≤ s.premiumYear ∧ s.outstanding = true
  deontic := .duty fun s c => c = fixed s

/-- Prilog 2 Član 1 st. 1 and Član 2 st. 5, Član 3 st. 4, Član 4 st. 5: an applicant without a rating, a reduction granted
within the limits of its category, a fiscal year after the one it was applied in, and no new reduction for that year. The old
reduction may no longer be applied: the rate is not below the rate before it. In force from 25. 12. 2025 (čl. 15). -/
def reductionEnds : Norm Situation Rate where
  source := rulebookSource
  enacted := 20251225
  scope s := s.rated = false ∧ 20251225 ≤ s.approved ∧ s.firstYear = s.approved / 10000 ∧ s.outstanding = true ∧
    0 < s.reduction ∧ s.reduction ≤ maxReduction s.applicant ∧ s.firstYear < s.premiumYear ∧ s.renewed = false
  deontic := .duty fun s c => s.baseRate ≤ c

/-- Prilog 2 Član 2 st. 3, Član 3 st. 2, Član 4 st. 3: in the first fiscal year the reduced rate may be applied. -/
def reductionAllowed : Norm Situation Rate where
  source := { rulebookSource with article := "Prilog 2, Član 2 st. 3, Član 3 st. 2, Član 4 st. 3" }
  enacted := 20251225
  scope s := s.rated = false ∧ 20251225 ≤ s.approved ∧ s.firstYear = s.approved / 10000 ∧ s.outstanding = true ∧
    0 < s.reduction ∧ s.reduction ≤ maxReduction s.applicant ∧ s.premiumYear = s.firstYear
  deontic := .permission fun s c => c = s.reducedRate

/-- A city that meets all three criteria of Član 2 st. 3 and four fiscal limits, for a debt of 5 to 10 years: 0,60 %, reduced
by 30 % to 0,42 %. The Federation approved the guarantee on 2. 3. 2026; the premium is that of 2027, with no new reduction. -/
def witness : Situation :=
  ⟨.federacija, .kantonGradOpcina true true true, false, 6000, 30, 20260302, 2026, 2027, false, true⟩

/-- In `witness` the law keeps the premium of 2027 at the percentage fixed at approval, 0,42 %; the rulebook ends the
reduction with the fiscal year 2026, so the rate may not be below 0,60 %. No rate honours both. A bylaw against its law:
neither gives way by a reconciling rule. -/
theorem conflict : GenuineConflict (fixedOnce Situation.reducedRate) reductionEnds :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by unfold fixedOnce; decide),
      Norm.applies_of_no_exceptions rfl (by unfold reductionEnds; decide),
      fun c ⟨h, h'⟩ => by
        have h1 : @Eq Nat c 4200 := h
        have h2 : @LE.le Nat _ 6000 c := h'
        omega⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a guarantee a canton gives the city (čl. 54), which the Government's decision 3/26 does not concern. -/
theorem conflict_canton :
    GenuineConflictAt (fixedOnce Situation.reducedRate) reductionEnds { witness with issuer := .kanton } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl (by unfold fixedOnce; decide),
      Norm.applies_of_no_exceptions rfl (by unfold reductionEnds; decide),
      fun c ⟨h, h'⟩ => by
        have h1 : @Eq Nat c 4200 := h
        have h2 : @LE.le Nat _ 6000 c := h'
        omega⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other reading: if the percentage fixed at approval is the rate before the reduction, the reduced premium of the first
year, which the rulebook allows, already departs from it. -/
theorem conflict_if_base_is_fixed : GenuineConflict reductionAllowed (fixedOnce Situation.baseRate) :=
  ⟨{ witness with premiumYear := 2026 },
    ⟨Norm.applies_of_no_exceptions rfl (by unfold reductionAllowed; decide),
      Norm.applies_of_no_exceptions rfl (by unfold fixedOnce; decide),
      4200, by decide, by intro h; have h1 : (4200 : Nat) = 6000 := h; omega⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Without a reduction the rulebook norm asks nothing, so the two never collide. -/
theorem no_collision_without_reduction {f : Situation → Rate} {s : Situation} (h : s.reduction = 0) :
    ¬ Collide (fixedOnce f) reductionEnds s := by
  intro ⟨_, hb, _⟩
  have := hb.1.2.2.2.2.1
  omega

end BihLaw.Findings.Bih2025CrossCheck
