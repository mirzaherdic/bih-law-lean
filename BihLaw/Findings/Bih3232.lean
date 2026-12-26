import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3232: sale of second-hand goods under the margin scheme: no VAT on the invoice (Zakon o PDV čl. 47 st. 9) vs a tax invoice with the VAT rate and amount (Pravilnik o primjeni Zakona o PDV čl. 85 st. 4, čl. 106 st. 1, čl. 107 st. 1 tač. i)

Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25; the
Parliamentary Assembly's unofficial consolidated text of April 2025 in `corpus/`). Pravilnik o primjeni Zakona o porezu
na dodatu vrijednost (Službeni glasnik BiH 93/05 with thirteen amending rulebooks to 45/26 applied in `corpus/`).
Formalized in MH-2213.

The doubts of the candidate, settled on the text.
* Rulebook čl. 85 st. 4 might be meant only for the dealer's sales under the general rules. The result does not need st. 4:
  čl. 106 st. 1 by itself orders a tax invoice 'za svaki promet dobara i usluga' except supplies exempt under law čl. 24 and
  25, and a margin sale is a taxed supply (law čl. 48 st. 1). St. 4 confirms it: it stands in the article on these dealers,
  names no kind of sale, and states no other content for the invoice.
* Rulebook čl. 107 st. 1 might ask for the rate and amount only where VAT is charged separately. Its words are 'mora
  sadržavati najmanje', with no condition; the only softer rule, st. 2, is for supplies that are not taxable. The reading
  not taken is `no_conflict_if_vat_line_optional`.
* Law čl. 47 st. 10 lets the Authority regulate how the special scheme is applied, 'uključujući zahtjeve za fakturiranjem'.
  That is a power to carry out st. 9, not to set it aside. No clause makes either norm yield.
* Čl. 47 st. 9 is narrower than the rulebook's rule, but *lex specialis* does not reach across ranks: no rulebook provision
  excepts margin sales, so the dealer who follows the rulebook breaks the law.
-/

namespace BihLaw.Findings.Bih3232

/-- One sale by a taxpayer. -/
structure Sale where
  /-- The seller is a dealer (preprodavac) who bought second-hand goods, works of art, collectors' items or antiques to
  resell them (law čl. 47 st. 1), from one of the persons of st. 7. -/
  dealerGoods : Bool
  /-- It calculates VAT on this sale under law čl. 47 to 49, on the margin. -/
  marginScheme : Bool
  /-- A supply exempt under law čl. 24 or 25 (rulebook čl. 106 st. 1). -/
  exemptNoInvoice : Bool
  /-- A supply that is not taxed on another ground, as an export (law čl. 47 st. 8; rulebook čl. 107 st. 2). -/
  untaxed : Bool
  deriving Repr

/-- What the seller hands to the buyer. -/
structure Invoice where
  /-- An invoice is issued. -/
  issued : Bool
  /-- It states the VAT rate. -/
  showsRate : Bool
  /-- It states the total amount of VAT. -/
  showsAmount : Bool
  /-- It states other data from which the VAT can be calculated, as the margin. -/
  showsOtherData : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 47 st. 9: "Preprodavci koji obračunavaju PDV u skladu s ovim članom i čl. 48. i 49. ovog zakona ne mogu na
ispostavljenim fakturama iskazati PDV ili navesti bilo koji podatak na osnovu kojeg se može PDV obračunati."

Conditions encoded: a dealer's sale of these goods, with VAT calculated on the margin. Compliant: an invoice, if issued,
states neither the VAT nor data from which it can be calculated (the rate is such a datum). -/
def noVatOnInvoice : Norm Sale Invoice :=
  { source := lawSrc "čl. 47 st. 9"
    scope := fun s => s.dealerGoods = true ∧ s.marginScheme = true
    deontic := .duty fun _ i => i.issued = true →
      i.showsRate = false ∧ i.showsAmount = false ∧ i.showsOtherData = false }

/-- Rulebook čl. 107 st. 2: "U slučajevima kada je obveznik dužan izdati poresku fakturu, a isporučena dobra ili usluge nisu
oporezive PDV-om, na poreskoj fakturi je dužan naznačiti član Zakona po kome se obračun PDV-a ne vrši." -/
def untaxedSupplyRule : Exception Sale :=
  { source := rulebookSrc "čl. 107 st. 2", holds := fun s => s.untaxed = true }

/-- Rulebook čl. 106 st. 1: "Obveznik PDV-a je dužan da svakom kupcu izda poresku fakturu za svaki promet dobara i usluga,
izuzev za onaj promet koji je oslobođen plaćanja PDV-a (član 24. i 25. Zakona), …" Čl. 85 st. 4 (dealers): "Poreska faktura
se izdaje u skladu sa članom 106. Pravilnika." Čl. 107 st. 1: "Poreska faktura iz predhodnog člana mora sadržavati najmanje
sljedeće podatke: … i) PDV stopu i ukupan iznos PDV-a, …"

Conditions encoded: a supply not exempt under law čl. 24 or 25. Exception: an untaxed supply (čl. 107 st. 2). Compliant: an
invoice is issued and states the rate and the amount. -/
def fullTaxInvoice : Norm Sale Invoice :=
  { source := rulebookSrc "čl. 85 st. 4, čl. 106 st. 1, čl. 107 st. 1 tač. i"
    scope := fun s => s.exemptNoInvoice = false
    exceptions := [untaxedSupplyRule]
    deontic := .duty fun _ i => i.issued = true ∧ i.showsRate = true ∧ i.showsAmount = true }

/-- Witness: a used car sold in BiH under the margin scheme. -/
def witness : Sale :=
  { dealerGoods := true, marginScheme := true, exemptNoInvoice := false, untaxed := false }

/-- Every taxed sale under the margin scheme collides. -/
theorem collide_of_margin_sale (s : Sale) (hd : s.dealerGoods = true) (hm : s.marginScheme = true)
    (he : s.exemptNoInvoice = false) (hu : s.untaxed = false) : Collide noVatOnInvoice fullTaxInvoice s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hd, hm⟩, ⟨he, ?_⟩, ?_⟩
  · intro e h
    simp only [fullTaxInvoice, List.mem_singleton] at h
    subst h
    show ¬ s.untaxed = true
    rw [hu]
    exact Bool.noConfusion
  · intro i ⟨h₁, h₂⟩
    have hb : i.issued = true ∧ i.showsRate = true ∧ i.showsAmount = true := h₂
    have ha : i.showsRate = false ∧ i.showsAmount = false ∧ i.showsOtherData = false := h₁ hb.1
    rw [hb.2.1] at ha
    exact Bool.noConfusion ha.1

theorem collide : Collide noVatOnInvoice fullTaxInvoice witness :=
  collide_of_margin_sale witness rfl rfl rfl rfl

/-- The witness in words: a car dealer registered for VAT buys a used car for 10.000,00 KM from a private person and sells it
in BiH for 12.000,00 KM, calculating VAT on the margin of 2.000,00 KM. Law čl. 47 st. 9: the invoice may show neither VAT nor
data from which it can be calculated. Rulebook čl. 106 and 107: the dealer must give the buyer a tax invoice that states the
VAT rate and amount. No invoice meets both, and issuing none breaks the rulebook. The rulebook is a bylaw of the law and
neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict noVatOnInvoice fullTaxInvoice :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The rulebook's rule on the reading not taken: the rate and amount only where VAT is charged separately, so in a margin
sale an invoice is enough. -/
def invoiceOnly : Norm Sale Invoice :=
  { fullTaxInvoice with deontic := .duty fun s i => i.issued = true ∧
      (s.marginScheme = false → i.showsRate = true ∧ i.showsAmount = true) }

/-- Control: on that reading an invoice without VAT meets both. -/
theorem no_conflict_if_vat_line_optional : ¬ GenuineConflict noVatOnInvoice invoiceOnly := by
  intro ⟨s, ⟨ha, _, hc⟩, _⟩
  have hm : s.marginScheme = true := ha.1.2
  refine hc ⟨true, false, false, false⟩ ⟨fun _ => ⟨rfl, rfl, rfl⟩, rfl, fun h => ?_⟩
  rw [hm] at h
  exact Bool.noConfusion h

/-- Control: a sale under the general rules is outside law čl. 47 st. 9. -/
theorem no_collision_general_rules (s : Sale) (h : s.marginScheme = false) :
    ¬ Collide noVatOnInvoice fullTaxInvoice s := by
  intro ⟨ha, _⟩
  have hm : s.marginScheme = true := ha.1.2
  rw [h] at hm
  exact Bool.noConfusion hm

/-- Control: an untaxed sale (an export under law čl. 47 st. 8) names the article instead of the VAT. -/
theorem no_collision_untaxed (s : Sale) (h : s.untaxed = true) : ¬ Collide noVatOnInvoice fullTaxInvoice s :=
  not_collide_of_defeated_right ⟨untaxedSupplyRule, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih3232
