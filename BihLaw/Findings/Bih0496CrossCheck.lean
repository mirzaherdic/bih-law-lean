import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0496, cross-check (MH-609)

Second formalization, written without reading `BihLaw.Findings.Bih0496` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23,
20/25), čl. 20 (its paragraphs are not numbered in the text; counted in order):

* st. 1: the base is "oporezivi iznos naknade … koju obveznik primi ili treba da primi za isporučena dobra
  ili pružene usluge, … u koju nije uključen PDV, ako ovim zakonom nije drukčije propisano".
* st. 3 to 7 give other bases for payment in kind, exchange, a supplier not established in BiH, the deemed
  supplies of čl. 5 and 6 and the services of čl. 9; the witness is none of these (a sale for money by a
  taxpayer established in BiH).
* st. 8: "Ako je naknada za promet dobara ili usluga manja od tržišne vrijednosti ili ako je promet izvršen
  bez naknade, osnovica je tržišna vrijednost dobara, odnosno usluga u momentu njihovog prometa, bez PDV-a."
  No condition on a relationship between the parties.
* st. 10 tač. 1: discounts given on the invoice at the latest when the supply is made are not part of the
  base. Read as an exception to st. 8 (a price lowered by such a discount is not lifted back to market value);
  the witness's low price is the agreed price, not an invoice discount, so the exception does not hold.

**Bylaw.** Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05, 21/06,
60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26), čl. 22 st. 3: "Član 20.
stav (8) Zakona odnosi se samo na promet dobara ili usluga koji uključuje postojanje porodičnih ili drugih
bliskih ličnih veza, te odnosa upravljanja, vlasništva, članstva, finansijskih ili pravnih odnosa između
dobavljača i kupca i to samo kada je ta veza ili odnos, a ne neki dokazivi komercijalni razlozi, dovela do
vrijednosti niže od one tržišne." Outside those cases the market-value rule does not apply, and the base is
the consideration of law čl. 20 st. 1.

**The conduct.** The base the supplier declares, in fening.
-/

namespace BihLaw.Findings.Bih0496CrossCheck

open BihLaw

/-- A taxable supply of goods for money by a VAT taxpayer established in BiH. -/
structure Situation where
  /-- a supply of goods or services for consideration by a taxpayer in the course of business in BiH
  (law čl. 3 tač. 1, čl. 20 st. 1) -/
  taxableSupply : Bool
  /-- one of the special bases of law čl. 20 st. 3 to 7 applies (payment in kind, exchange, supplier not
  established in BiH, čl. 5, 6 or 9) -/
  specialBase : Bool
  /-- the consideration, without VAT, in fening -/
  consideration : Nat
  /-- the market value at the time of supply, without VAT, in fening -/
  marketValue : Nat
  /-- the lower price comes from a discount on the invoice (law čl. 20 st. 10 tač. 1) -/
  invoiceDiscount : Bool
  /-- a family, personal, management, ownership, membership, financial or legal relationship between
  supplier and buyer led to the price below market value (bylaw čl. 22 st. 3) -/
  relationshipCausedLowPrice : Bool
  deriving Repr, DecidableEq

/-- The declared base, in fening. -/
structure Conduct where
  base : Nat
  deriving Repr, DecidableEq

def zpdv (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 20 st. 10 tač. 1, read as an exception to st. 8: an invoice discount stays out of the base. -/
def invoiceDiscountException : Exception Situation :=
  { source := zpdv "čl. 20 st. 10 tač. 1", holds := fun s => s.invoiceDiscount = true }

/-- Law čl. 20 st. 8: "Ako je naknada za promet dobara ili usluga manja od tržišne vrijednosti …, osnovica je
tržišna vrijednost dobara, odnosno usluga u momentu njihovog prometa, bez PDV-a." Conditions: a taxable
supply, none of the special bases, the consideration below market value. Exception: an invoice discount.
Compliant: the base is the market value. -/
def lawMarketValue : Norm Situation Conduct :=
  { source := zpdv "čl. 20 st. 8",
    scope := fun s => s.taxableSupply = true ∧ s.specialBase = false ∧ s.consideration < s.marketValue,
    exceptions := [invoiceDiscountException],
    deontic := .duty fun s c => c.base = s.marketValue }

/-- Bylaw čl. 22 st. 3 (with law čl. 20 st. 1): st. 8 of the law "odnosi se samo na promet … između dobavljača
i kupca [u odnosu] … i to samo kada je ta veza ili odnos … dovela do vrijednosti niže od one tržišne".
Conditions: a taxable supply, none of the special bases, no relationship that caused the low price.
Compliant: the base is the consideration (law čl. 20 st. 1). -/
def bylawConsideration : Norm Situation Conduct :=
  { source := pravilnik "čl. 22 st. 3",
    scope := fun s => s.taxableSupply = true ∧ s.specialBase = false ∧
      s.relationshipCausedLowPrice = false,
    deontic := .duty fun s c => c.base = s.consideration }

/-- The witness: a wholesaler sells a lot of seasonal goods to an unrelated retailer for 8.000 KM, at a list
price it set below the 10.000 KM market value to clear its stock (a commercial reason; no relationship of
any kind between the two). The price is the agreed price, not a discount shown on the invoice. -/
def witness : Situation :=
  { taxableSupply := true, specialBase := false, consideration := 800000, marketValue := 1000000,
    invoiceDiscount := false, relationshipCausedLowPrice := false }

theorem law_applies : lawMarketValue.applies witness := by
  refine ⟨⟨rfl, rfl, by decide⟩, ?_⟩
  intro e he
  simp only [lawMarketValue, List.mem_singleton] at he
  subst he
  simp [invoiceDiscountException, witness]

theorem bylaw_applies : bylawConsideration.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

theorem clash : Deontic.Clash lawMarketValue.deontic bylawConsideration.deontic witness := by
  intro c ⟨h1, h2⟩
  simp only [witness] at h1 h2
  omega

/-- A sale for 8.000 KM of goods worth 10.000 KM to an unrelated buyer, the low price set for commercial
reasons: the law makes the market value (10.000 KM) the base whenever the consideration is lower; the bylaw
confines that rule to low prices a relationship caused, leaving the consideration (8.000 KM) as the base. No
base is both. A bylaw against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict lawMarketValue bylawConsideration :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0496CrossCheck
