import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3225, cross-check (MH-2406)

Second formalization, written without reading `BihLaw.Findings.Bih3225` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-2406 and the texts in
`corpus/state/zakon-o-porezu-na-dodatu-vrijednost/` and
`corpus/state/pravilnik-o-primjeni-zakona-o-porezu-na-dodatu-vrijednost/`.

**The texts.**

* Law čl. 33 st. 1: "Ako obveznik koristi isporučena ili uvezena dobra za potrebe svoje poslovne djelatnosti ili prima
  usluge da bi izvršio promet dobara i usluga s pravom ili bez prava na odbitak ulaznog poreza, može da koristi pravo na
  odbitak srazmjernog dijela tog ulaznog poreza."; st. 2: the part is the share of the turnover with the right in the
  whole turnover without VAT; st. 3: the percentage is applied to the input tax less what may not be deducted; st. 5: a
  yearly percentage "zaokružuje se na cijeli broj". No lowest share of use is asked for.
* Pravilnik čl. 63 st. 4: "Ako će se isporuka kod primatelja u beznačajnom dijelu koristiti (do 5 %) za oporezive svrhe,
  smatra se da je isporuka u cijelosti obavljena u neoporezive svrhe."; st. 2 (and čl. 72 st. 1 a): no deduction for
  untaxed supplies, as law čl. 32 st. 4 tač. 1.

**Readings.**

* The law measures the part by *turnover*, the Pravilnik's threshold by *use of the purchase*: two separate numbers here.
* "Oporezive svrhe": st. 3 of the same article names zero-rated supplies beside the taxable ones. The threshold is applied
  to both together, and the witness has no zero-rated use, so the result does not depend on this.
* Law čl. 35 lets the UIO prescribe the way of computing the deductible part "za one vrste dobara koje često služe
  dvostrukoj namjeni". It speaks of goods and of the way to compute, and is no clause by which čl. 33 yields. The witness
  is a service, which čl. 35 does not reach. Čl. 34 (buildings) has its own key: an exception of čl. 33.
* Čl. 33 st. 6 (no data, or a negligible turnover: the UIO sets the share) and st. 7 (a share per activity, with leave)
  change the key; both are exceptions.

**The witness.** A firm with 40 % taxable and 60 % exempt turnover buys an audit service with 1.000 KM VAT, used 4 % for
its taxable and 96 % for its exempt supplies. The law allows a deduction of 400 KM, the Pravilnik none.
-/

namespace BihLaw.Findings.Bih3225CrossCheck

open BihLaw

/-- A purchase by a taxable person. Uses in percent of the purchase; amounts in fening. -/
structure Situation where
  /-- the buyer is a registered "obveznik" -/
  taxablePerson : Bool
  /-- the purchase serves the buyer's business ("za potrebe svoje poslovne djelatnosti") -/
  forBusiness : Bool
  /-- a proper invoice (or import document) with VAT is held (law čl. 32 st. 7) -/
  invoiceHeld : Bool
  /-- use for supplies taxed at the standard rate -/
  useTaxed : Nat
  /-- use for zero-rated and other supplies that also give the right to deduct (čl. 32 st. 3 and 5) -/
  useZeroRated : Nat
  /-- use for supplies without the right to deduct -/
  useExempt : Nat
  /-- expenses of čl. 32 st. 6 (cars, entertainment, …) -/
  excludedExpense : Bool
  /-- building or repairing a building with two uses (čl. 34) -/
  dualUseBuilding : Bool
  /-- no turnover data of the year before, or a negligible amount (čl. 33 st. 6) -/
  noTurnoverData : Bool
  /-- a separate share for each activity, with the UIO's leave (čl. 33 st. 7) -/
  perActivityShare : Bool
  /-- the yearly turnover with the right to deduct, without VAT -/
  turnoverWithRight : Nat
  /-- the whole yearly turnover, without VAT -/
  turnoverTotal : Nat
  /-- the input tax on the purchase -/
  inputVat : Nat

/-- The input tax deducted for the purchase. -/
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

/-- Čl. 33 st. 2 and 5: the share of the turnover with the right, in percent, rounded to a whole number. -/
def percentage (s : Situation) : Nat :=
  (200 * s.turnoverWithRight + s.turnoverTotal) / (2 * s.turnoverTotal)

/-- Law čl. 33 st. 1 and 2: a taxable person that uses the purchase for its business, to make supplies "s pravom ili bez
prava na odbitak" (some of each), with an invoice (čl. 32 st. 7), "može da koristi pravo na odbitak srazmjernog
dijela". Exceptions: čl. 32 st. 6, čl. 33 st. 6 and 7, čl. 34. -/
def a : Norm Situation Conduct :=
  { source := zpdv "čl. 33 st. 1 i 2"
    scope := fun s => s.taxablePerson = true ∧ s.forBusiness = true ∧ s.invoiceHeld = true ∧
      0 < s.useTaxed + s.useZeroRated ∧ 0 < s.useExempt
    exceptions :=
      [ { source := zpdv "čl. 32 st. 6", holds := fun s => s.excludedExpense = true },
        { source := zpdv "čl. 33 st. 6", holds := fun s => s.noTurnoverData = true },
        { source := zpdv "čl. 33 st. 7", holds := fun s => s.perActivityShare = true },
        { source := zpdv "čl. 34 st. 1 i 4", holds := fun s => s.dualUseBuilding = true } ]
    deontic := .permission fun s c => c.deducted * 100 ≤ s.inputVat * percentage s }

/-- Pravilnik čl. 63 st. 4, first sentence, with st. 2: a supply of which the recipient will use an insignificant part,
"do 5 %", for taxed purposes is treated as made wholly for untaxed purposes, so no input tax is deducted. -/
def b : Norm Situation Conduct :=
  { source := pravilnik "čl. 63 st. 4"
    scope := fun s => s.taxablePerson = true ∧ 0 < s.useTaxed + s.useZeroRated ∧ s.useTaxed + s.useZeroRated ≤ 5
    deontic := .duty fun _ c => c.deducted = 0 }

/-- An audit service with 1.000 KM VAT, 4 % used for taxed and 96 % for exempt supplies; 40 % of the turnover taxed. -/
def witness : Situation :=
  { taxablePerson := true, forBusiness := true, invoiceHeld := true, useTaxed := 4, useZeroRated := 0, useExempt := 96,
    excludedExpense := false, dualUseBuilding := false, noTurnoverData := false, perActivityShare := false,
    turnoverWithRight := 40000000, turnoverTotal := 100000000, inputVat := 100000 }

theorem unsettled : ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness is under čl. 33 (business use, both kinds of supplies, an invoice, no exception) and under čl. 63 st. 4
(4 % is within "do 5 %"). The law allows 400 KM, which the Pravilnik forbids. -/
theorem conflict : GenuineConflict a b := by
  refine ⟨witness, ⟨⟨by simp [a, witness], by simp [a, witness]⟩, ⟨by simp [b, witness], by simp [b]⟩, ?_⟩, unsettled⟩
  refine ⟨⟨40000⟩, ?_, ?_⟩
  · show 40000 * 100 ≤ witness.inputVat * percentage witness
    decide
  · show ¬ (40000 = 0)
    decide

/-- The collision is not special to the witness: wherever both norms govern and the law's part is at least one fening. -/
theorem collide_of (s : Situation) (ha : a.applies s) (hb : b.applies s) (h : 100 ≤ s.inputVat * percentage s) :
    Collide a b s :=
  ⟨ha, hb, ⟨1⟩, by show 1 * 100 ≤ _; omega, by show ¬ (1 = 0); decide⟩

end BihLaw.Findings.Bih3225CrossCheck
