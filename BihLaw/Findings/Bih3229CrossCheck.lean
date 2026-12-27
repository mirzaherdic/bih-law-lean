import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3229, cross-check (MH-2406)

Second formalization, written without reading `BihLaw.Findings.Bih3229` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-2406 and the texts in
`corpus/state/zakon-o-porezu-na-dodatu-vrijednost/` and
`corpus/state/pravilnik-o-primjeni-zakona-o-porezu-na-dodatu-vrijednost/`.

**The texts.**

* Law čl. 32 st. 6: "Obveznik ne može ostvariti pravo na odbitak ulaznog poreza na: … 2. izdatke za poslovne zabave i
  smještaj; …". Tač. 1 carves out exclusive business use ("osim ako … koristi isključivo za obavljanje svoje poslovne
  djelatnosti"); tač. 2 has no such words.
* Pravilnik čl. 63 st. 1: the right to deduct where a) the invoice shows VAT, b) the supplier is a taxable person, c) the
  right is not excluded "prema članu 32. Zakona", d) the supply was made for business purposes; st. 9: "Smještaj u smislu
  člana 32. stav 6. tačka 2. Zakona, odnosi se samo na smještaj za poslovne zabave."

**Readings.**

* *Tač. 2 names two objects*, "poslovne zabave" and "smještaj". "Smještaj" has no adjective or purpose of its own, and
  "poslovne" agrees with "zabave" only, so accommodation is covered whatever it is for. The other reading, accommodation
  at an entertainment, needs words that are not there; the Pravilnik adds them with "samo". It is a reading someone may
  defend, so `disjoint_if_narrow` shows that nothing collides on it.
* *St. 9 fixes what condition c) of st. 1 means* for whoever applies the Pravilnik: accommodation not for an entertainment
  is not excluded, so st. 1 gives the right.
* Law čl. 70 st. 2 (rules "za provođenje ovog zakona") is no clause by which čl. 32 yields.

**The witness.** A firm that makes only taxable supplies pays a hotel (a taxable person) for its employee's night on a
business trip to a client; the invoice shows 17 KM VAT. No entertainment, no hospitality, no benefit in kind.
-/

namespace BihLaw.Findings.Bih3229CrossCheck

open BihLaw

/-- A purchase by a taxable person. Amounts in fening. -/
structure Situation where
  /-- the buyer is a registered "obveznik" that makes taxable supplies with the purchase (law čl. 32 st. 2) -/
  taxablePerson : Bool
  usedForTaxedSupplies : Bool
  /-- made for business purposes (Pravilnik st. 1 d) -/
  forBusiness : Bool
  /-- the invoice shows VAT under čl. 55 of the law (Pravilnik st. 1 a) -/
  invoiceShowsVat : Bool
  /-- the supplier is a taxable person (Pravilnik st. 1 b) -/
  supplierTaxable : Bool
  /-- an expense for accommodation -/
  accommodation : Bool
  /-- an expense for a business entertainment, or for accommodation at one -/
  forEntertainment : Bool
  /-- excluded by another point of čl. 32 st. 6 (vehicles, homes and leisure buildings, hospitality, pay in kind) or by
  another paragraph of čl. 32 -/
  otherExclusion : Bool
  inputVat : Nat

/-- The input tax deducted. -/
structure Conduct where
  deducted : Nat

/-- The law read: the Parliamentary Assembly's unofficial consolidated text (April 2025). -/
def zpdv (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 32 st. 6 tač. 2: no deduction on "izdatke za poslovne zabave i smještaj". Condition: a taxable person's
expense for a business entertainment or for accommodation. -/
def a : Norm Situation Conduct :=
  { source := zpdv "čl. 32 st. 6 tač. 2"
    scope := fun s => s.taxablePerson = true ∧ (s.forEntertainment = true ∨ s.accommodation = true)
    deontic := .duty fun _ c => c.deducted = 0 }

/-- Pravilnik čl. 63 st. 1 with st. 9: a taxable person making taxable supplies may deduct where a), b) and d) hold and
c) čl. 32 does not exclude it; by st. 9 accommodation is excluded only when it is for an entertainment. -/
def b : Norm Situation Conduct :=
  { source := pravilnik "čl. 63 st. 1 i 9"
    scope := fun s => s.taxablePerson = true ∧ s.usedForTaxedSupplies = true ∧ s.forBusiness = true ∧
      s.invoiceShowsVat = true ∧ s.supplierTaxable = true ∧ s.forEntertainment = false ∧ s.otherExclusion = false
    deontic := .permission fun s c => c.deducted ≤ s.inputVat }

/-- An employee's hotel night on a business trip, 17 KM VAT. -/
def witness : Situation :=
  { taxablePerson := true, usedForTaxedSupplies := true, forBusiness := true, invoiceShowsVat := true,
    supplierTaxable := true, accommodation := true, forEntertainment := false, otherExclusion := false, inputVat := 1700 }

theorem unsettled : ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The hotel night is "smještaj" (law) and is not for an entertainment (Pravilnik st. 9), with every condition of st. 1
met. The Pravilnik allows the deduction of 17 KM that the law forbids. -/
theorem conflict : GenuineConflict a b := by
  refine ⟨witness, ⟨⟨by simp [a, witness], by simp [a]⟩, ⟨by simp [b, witness], by simp [b]⟩, ?_⟩, unsettled⟩
  refine ⟨⟨1700⟩, ?_, ?_⟩
  · show 1700 ≤ witness.inputVat
    decide
  · show ¬ (1700 = 0)
    decide

/-- The reading not taken: tač. 2 bans only entertainments and accommodation at them. -/
def aNarrow : Norm Situation Conduct :=
  { a with scope := fun s => s.taxablePerson = true ∧ s.forEntertainment = true }

/-- Control: on that reading no situation falls under both norms. -/
theorem disjoint_if_narrow : ¬ GenuineConflict aNarrow b := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : s.forEntertainment = true := ha.1.2
  have h2 : s.forEntertainment = false := hb.1.2.2.2.2.2.1
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih3229CrossCheck
