import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0475, cross-check (MH-576)

Second formalization, written without reading `BihLaw.Findings.Bih0475` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-576 and the texts in
`corpus/fbih/zakon-o-porezu-na-dobit/` (the Tax Administration's unofficial consolidation of 15/16 and 15/20)
and `corpus/fbih/pravilnik-o-primjeni-zakona-o-porezu-na-dobit/` (its unofficial consolidation to 39/26).

**The texts.**

* Zakon o porezu na dobit čl. 32 st. 4: "Ukoliko tokom poreznog perioda rezident Federacije ostvaruje prihod izvan
  teritorije Bosne i Hercegovine, porez na dobit koji taj rezident treba platiti u Federaciji umanjuje se za iznos
  poreza po odbitku koji je platio izvan teritorije Bosne i Hercegovine." St. 3: "Umanjenje poreza na dobit
  predviđeno st. (1) i (2) ovog člana ne može preći iznos poreza koji bi se inače platio za taj iznos dobiti …" —
  it names the branch credits of st. 1 and 2 only. St. 5: "Odredbe iz st. (3) i (4) ovog člana primjenjuju se u
  skladu sa članom 35. ovog zakona" (treaties have priority, čl. 35 st. 1). čl. 31: the rate is 10 %. čl. 7 st. 3:
  every income is in the tax base unless the law says otherwise.
* Pravilnik o primjeni Zakona o porezu na dobit čl. 54 st. 1: withholding tax a taxpayer of čl. 3 st. 1–3 or
  čl. 4 st. 2 of the law paid abroad "za prihod ostvaren povremenim obavljanjem djelatnosti izvan teritorija Bosne i
  Hercegovine, priznaje se kao porezni kredit"; st. 2 tač. a: the income is in the tax base; st. 4: "Ukoliko je
  plaćen porez u državi s kojom Bosna i Hercegovina nema potpisan Ugovor o izbjegavanju dvostrukog oporezivanja,
  porezni kredit priznaje se u visini poreza po odbitku od 5% za dividendu odnosno 10% za sve ostale prihode."

**Reading.** The law is a permission: the resident may reduce its FBiH tax by the withholding tax it paid abroad,
up to the FBiH tax it owes (a reduction cannot turn the tax into a refund; no more is claimed). St. 3 is read as
written: it caps the credits of st. 1 and 2, not that of st. 4 (`capped_reading_agrees` shows that with st. 3 read
into st. 4 the two agree on other income). The Pravilnik's st. 4 is read as a ceiling: no credit above 5 % of a
dividend or 10 % of other income (the duty). Read as a fixed amount ("u visini") it forbids the same claim in the
witness, so the weaker reading is the one encoded. St. 4 is read within st. 1 (occasional activity abroad) and
st. 2 tač. a (income in the base); the witness meets both.

**The witness.** An FBiH company earns a consulting fee of 10.000 KM for occasional work in a state without a
double-tax treaty with BiH, which withholds 20 % (2.000 KM); the fee is in the company's tax base and its FBiH
profit tax for the year is 5.000 KM. The law lets it reduce that tax by 2.000 KM; the Pravilnik allows at most
1.000 KM. Amounts are in fening.
-/

namespace BihLaw.Findings.Bih0475CrossCheck

open BihLaw

/-- A resident's income from abroad in one tax period; amounts in fening. -/
structure Situation where
  /-- a taxpayer of čl. 3 st. 1–3 or čl. 4 st. 2: a resident of the Federation -/
  resident : Bool
  /-- the income is earned outside BiH -/
  incomeAbroad : Bool
  /-- it is earned by occasional activity outside BiH (Pravilnik čl. 54 st. 1) -/
  occasional : Bool
  /-- it is in the tax base (Pravilnik čl. 54 st. 2 tač. a; law čl. 7 st. 3) -/
  inTaxBase : Bool
  /-- the income is a dividend -/
  dividend : Bool
  /-- BiH has a double-tax treaty with the state where the tax was paid -/
  treatyState : Bool
  /-- the gross income -/
  income : Nat
  /-- the profit attributable to that income (for the reading with st. 3) -/
  profitFromIncome : Nat
  /-- withholding tax paid outside BiH on it -/
  withholdingPaid : Nat
  /-- the FBiH profit tax owed for the period before the credit -/
  fbihTax : Nat

/-- What the taxpayer claims. -/
structure Conduct where
  /-- the reduction of its FBiH profit tax for the tax paid abroad -/
  credit : Nat

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Zakon o porezu na dobit čl. 32 st. 4: the resident's FBiH tax "umanjuje se za iznos poreza po odbitku koji je
platio izvan teritorije Bosne i Hercegovine". Conditions: a resident; income outside BiH; withholding tax paid
there. Allowed: a credit of the tax paid, within the FBiH tax owed. -/
def lawCredit : Permission Situation Conduct :=
  { source := zpd "čl. 32 st. 4"
    applies := fun s => s.resident = true ∧ s.incomeAbroad = true ∧ 0 < s.withholdingPaid
    allows := fun s c => c.credit = s.withholdingPaid ∧ c.credit ≤ s.fbihTax }

/-- The Pravilnik's ceiling: 5 % of a dividend, 10 % of other income. -/
def ceilingRate (s : Situation) : Nat := if s.dividend then 5 else 10

/-- Pravilnik čl. 54 st. 4 (with st. 1 and st. 2 tač. a): "porezni kredit priznaje se u visini poreza po odbitku od
5% za dividendu odnosno 10% za sve ostale prihode". Conditions: a resident; income from occasional activity
abroad, in the tax base; tax paid in a state without a treaty. Compliant: a credit of at most the rate of the
gross income. -/
def bylawCeiling : Duty Situation Conduct :=
  { source := pravilnik "čl. 54 st. 4"
    applies := fun s => s.resident = true ∧ s.incomeAbroad = true ∧ s.occasional = true ∧
      s.inTaxBase = true ∧ s.treatyState = false ∧ 0 < s.withholdingPaid
    compliant := fun s c => c.credit * 100 ≤ s.income * ceilingRate s }

def a : Norm Situation Conduct := lawCredit.toNorm
def b : Norm Situation Conduct := bylawCeiling.toNorm

/-- A 10.000 KM consulting fee from a state without a treaty, 2.000 KM withheld there, FBiH tax 5.000 KM. -/
def witness : Situation :=
  { resident := true, incomeAbroad := true, occasional := true, inTaxBase := true, dividend := false,
    treatyState := false, income := 1000000, profitFromIncome := 1000000, withholdingPaid := 200000,
    fbihTax := 500000 }

theorem collision : PermissionConflict lawCredit bylawCeiling :=
  ⟨witness, ⟨200000⟩, ⟨rfl, rfl, by decide⟩, ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩,
    ⟨rfl, by decide⟩, fun h =>
      Nat.not_le_of_gt (by decide) (h : 200000 * 100 ≤ 1000000 * 10)⟩

theorem rank_ne : a.source.rank ≠ b.source.rank := by decide

/-- In the witness the law lets the company credit the 2.000 KM withheld abroad and the Pravilnik allows at most
1.000 KM; a bylaw against its law, neither yielding: no reconciling rule decides it. -/
theorem conflict : GenuineConflict a b := by
  obtain ⟨s, hc⟩ := (permissionConflict_iff _ _).mp collision
  exact ⟨s, hc, unsettled_of_rank_ne rank_ne (fun h => h) (fun h => h)⟩

/-- The reading not taken: st. 3 read into st. 4, the credit at most the FBiH tax (10 %, čl. 31) on the profit
from that income. -/
def lawCreditCapped : Permission Situation Conduct :=
  { lawCredit with
    allows := fun s c => c.credit = s.withholdingPaid ∧ c.credit ≤ s.fbihTax ∧
      c.credit * 10 ≤ s.profitFromIncome }

/-- On that reading the two agree for income other than dividends: a credit within 10 % of the profit from the
income is within 10 % of the income. The finding rests on reading st. 3 as written. -/
theorem capped_reading_agrees (s : Situation) (hd : s.dividend = false)
    (hp : s.profitFromIncome ≤ s.income) (c : Conduct) (h : lawCreditCapped.allows s c) :
    bylawCeiling.compliant s c := by
  show c.credit * 100 ≤ s.income * ceilingRate s
  simp only [ceilingRate, hd]
  have := h.2.2
  show c.credit * 100 ≤ s.income * 10
  omega

end BihLaw.Findings.Bih0475CrossCheck
