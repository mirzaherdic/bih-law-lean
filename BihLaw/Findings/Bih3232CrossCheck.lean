import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3232, cross-check (MH-2406)

Second formalization, written without reading `BihLaw.Findings.Bih3232` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-2406 and the texts in
`corpus/state/zakon-o-porezu-na-dodatu-vrijednost/` and
`corpus/state/pravilnik-o-primjeni-zakona-o-porezu-na-dodatu-vrijednost/`.

**The texts.**

* Law čl. 47 st. 9: "Preprodavci koji obračunavaju PDV u skladu s ovim članom i čl. 48. i 49. ovog zakona ne mogu na
  ispostavljenim fakturama iskazati PDV ili navesti bilo koji podatak na osnovu kojeg se može PDV obračunati."; st. 1 and
  7: who a "preprodavac" is and from whom the goods must come; st. 8: exports are exempt.
* Pravilnik čl. 85 (the article on these dealers) st. 4: "Poreska faktura se izdaje u skladu sa članom 106. Pravilnika.";
  čl. 106 st. 1: a taxable person "je dužan da svakom kupcu izda poresku fakturu za svaki promet dobara i usluga, izuzev
  za onaj promet koji je oslobođen plaćanja PDV-a (član 24. i 25. Zakona) …"; čl. 107 st. 1: "Poreska faktura iz
  predhodnog člana mora sadržavati najmanje sljedeće podatke: … i) PDV stopu i ukupan iznos PDV-a, …"; st. 2: where the
  goods are not taxable, the invoice names the article of the law instead.

**Readings.**

* The law's ban is met by an invoice without VAT, or by none; the Pravilnik asks for an invoice with it. The conduct is
  therefore the invoice, if any, and what it shows.
* A margin-scheme sale is taxable (law čl. 48 st. 1: the base is the margin), so čl. 107 st. 2 does not take it out. An
  exempt sale (čl. 47 st. 8 with čl. 27) is: an exception of the Pravilnik's norm. Where the margin is nil or negative
  the base is nil (čl. 48 st. 4); the witness has a margin.
* Čl. 47 st. 10 lets the UIO issue rules on "zahtjeve za fakturiranjem" for the scheme. That is leave to carry the
  article out, not a clause by which st. 9 yields. The article on auctions (law čl. 51 st. 6) has the same ban.
* The penal clause čl. 67 st. 1 tač. 12, garbled in the text, names čl. 47 and 51 but lays down no duty to show the VAT.
* Čl. 114 to 116 (till receipts for cash sales) also ask for the VAT; the witness is not a cash sale.

**The witness.** A registered used-goods dealer that opted for the margin scheme bought a used machine from a private
person for 1.000 KM and sells it in BiH to a firm for 1.500 KM, paid by bank transfer.
-/

namespace BihLaw.Findings.Bih3232CrossCheck

open BihLaw

/-- A sale by a taxable person. -/
structure Situation where
  /-- the seller is a registered "obveznik" -/
  taxablePerson : Bool
  /-- "preprodavac": acquires used goods, works of art, collectors' items or antiques to resell them (law čl. 47 st. 1) -/
  dealer : Bool
  /-- acquired from a person of čl. 47 st. 7 (Pravilnik čl. 85 st. 1), or a case of čl. 49 -/
  eligibleOrigin : Bool
  /-- the dealer computes the VAT on this sale under čl. 47 to 49 (the margin) -/
  marginScheme : Bool
  /-- exempt under čl. 24 or 25, or a service of public interest or a financial service (Pravilnik čl. 106 st. 1) -/
  exemptWithoutDeduction : Bool
  /-- not taxed for another reason: an export (law čl. 47 st. 8, čl. 27) -/
  otherwiseUntaxed : Bool
  /-- selling price less purchase price, in fening -/
  margin : Int

/-- The seller's invoice, if any. -/
structure Conduct where
  invoiceIssued : Bool
  /-- shows the VAT rate and the total VAT -/
  showsVat : Bool
  /-- gives any (other) data from which the VAT can be computed -/
  showsVatData : Bool

/-- The law read: the Parliamentary Assembly's unofficial consolidated text (April 2025). -/
def zpdv (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 47 st. 9: a dealer that computes VAT under čl. 47 to 49 may not, on the invoices issued, show VAT or any data
from which it can be computed. Conditions: a taxable person, a dealer (st. 1), goods of eligible origin (st. 7, čl. 49),
the margin scheme used for the sale. -/
def a : Norm Situation Conduct :=
  { source := zpdv "čl. 47 st. 9"
    scope := fun s => s.taxablePerson = true ∧ s.dealer = true ∧ s.eligibleOrigin = true ∧ s.marginScheme = true
    deontic := .duty fun _ c => c.invoiceIssued = true → c.showsVat = false ∧ c.showsVatData = false }

/-- Pravilnik čl. 106 st. 1, to which čl. 85 st. 4 sends the dealers, with čl. 107 st. 1 tač. i: a taxable person issues
every buyer a tax invoice for every supply, with the VAT rate and the total VAT. Its own exception (čl. 24 and 25 of the
law, services of public interest, financial services) and čl. 107 st. 2 (untaxed goods) are exceptions. -/
def b : Norm Situation Conduct :=
  { source := pravilnik "čl. 85 st. 4, čl. 106 st. 1, čl. 107 st. 1 tač. i"
    scope := fun s => s.taxablePerson = true
    exceptions :=
      [ { source := pravilnik "čl. 106 st. 1", holds := fun s => s.exemptWithoutDeduction = true },
        { source := pravilnik "čl. 107 st. 2", holds := fun s => s.otherwiseUntaxed = true } ]
    deontic := .duty fun _ c => c.invoiceIssued = true ∧ c.showsVat = true }

/-- A used machine bought from a private person for 1.000 KM and sold to a firm for 1.500 KM. -/
def witness : Situation :=
  { taxablePerson := true, dealer := true, eligibleOrigin := true, marginScheme := true,
    exemptWithoutDeduction := false, otherwiseUntaxed := false, margin := 50000 }

theorem unsettled : ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Wherever both norms govern, no invoice, and no failure to issue one, meets both. -/
theorem collide_of (s : Situation) (ha : a.applies s) (hb : b.applies s) : Collide a b s := by
  refine ⟨ha, hb, ?_⟩
  intro c ⟨h1, h2⟩
  have h3 := (h1 h2.1).1
  rw [h2.2] at h3
  cases h3

/-- The dealer of the witness computes VAT on the margin, so its invoice may not show VAT; the sale is taxable and not
exempt, so the Pravilnik asks for an invoice with the VAT rate and amount. -/
theorem conflict : GenuineConflict a b :=
  ⟨witness, collide_of witness ⟨by simp [a, witness], by simp [a]⟩ ⟨by simp [b, witness], by simp [b, witness]⟩, unsettled⟩

/-- Control: a sale the dealer taxes under the general rules is not under the ban, so nothing collides. -/
theorem no_collision_general_rules (s : Situation) (h : s.marginScheme = false) : ¬ Collide a b s := by
  intro hc
  have h1 : s.marginScheme = true := hc.1.1.2.2.2
  rw [h] at h1
  cases h1

end BihLaw.Findings.Bih3232CrossCheck
