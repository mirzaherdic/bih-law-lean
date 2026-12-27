import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3215: VAT refund to a visitor who takes home goods worth 200 KM or less: due (Zakon o PDV čl. 54 st. 1) vs refused (Pravilnik o primjeni Zakona o PDV čl. 100 st. 1 tač. c, st. 2; čl. 102 st. 1)

Zakon o porezu na dodatu vrijednost (BiH; Službeni glasnik BiH 9/05 to 20/25; the Parliamentary Assembly's unofficial
consolidated text) and the Governing Board of the Indirect Taxation Authority's Pravilnik o primjeni Zakona o porezu na
dodatu vrijednost (93/05 to 45/26; 93/05 with the thirteen amending rulebooks applied in `corpus/`). Formalized in MH-2214.

Modelling choices.
* Situation: a private person's purchase in BiH, taken out of BiH, for which the refund is asked. Conduct: the refund is
  paid or not.
* Law čl. 54 st. 1 is read as a permission: paying the refund is lawful wherever its conditions hold. Its closing words
  'osim na: mineralna ulja, alkohol …' are a condition of the same sentence and stand in the scope.
* Rulebook čl. 100 st. 1 lists five things the Authority establishes (a to e); the form is certified 'ako su ispunjeni
  uslovi' (st. 2), and the tax is paid back only on a certified form (čl. 102 st. 1). Read a contrario as a duty not to
  pay where one of them fails or the form reaches the seller too late. All are encoded; the conflict rests on c alone.
* The law's st. 2 has the UIO regulate 'bliže … uslovi i način povrata': read as working out the law's conditions and the
  procedure, not as leave to take the right away below a value. If 'uslovi' covered a minimum value, nothing would collide.
-/

namespace BihLaw.Findings.Bih3215

open BihLaw

/-- Goods bought in BiH by a private person, and the request for the refund of the VAT on them. -/
structure Purchase where
  /-- The buyer is a natural person. -/
  naturalPerson : Bool
  /-- The buyer has a permanent residence in BiH (law čl. 54 st. 1, negated there; rulebook čl. 96 st. 1). -/
  residentInBiH : Bool
  /-- The goods were bought in BiH. -/
  boughtInBiH : Bool
  /-- The buyer takes the goods out of BiH. -/
  takenOut : Bool
  /-- Mineral oils, alcohol and alcoholic drinks, or tobacco products (law čl. 54 st. 1; rulebook čl. 101). -/
  excludedGoods : Bool
  /-- The refund is asked for on the form PDV-SL-2, shown to the Authority on leaving (rulebook čl. 97, 99). -/
  requested : Bool
  /-- Rulebook čl. 100 st. 1 tač. a: the identity document matches the form. -/
  identityMatches : Bool
  /-- Tač. b: the goods shown are those of the form and the invoices, and unused. -/
  goodsMatchUnused : Bool
  /-- Tač. c: total value of the goods with VAT stated on the form, in fening. -/
  value : Nat
  /-- Tač. d: the goods leave within three months of the purchase. -/
  withinThreeMonths : Bool
  /-- Tač. e: the seller certified and signed the form. -/
  sellerSigned : Bool
  /-- Rulebook čl. 102 st. 1: the certified form reaches the seller within three months of the invoice (added in MH-2410). -/
  returnedInTime : Bool
  deriving Repr

/-- Whether the VAT is refunded. -/
structure Decision where
  refunded : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- The law's conditions (čl. 54 st. 1). -/
def lawConditions (p : Purchase) : Prop :=
  p.naturalPerson = true ∧ p.residentInBiH = false ∧ p.boughtInBiH = true ∧ p.takenOut = true ∧ p.excludedGoods = false

/-- Rulebook čl. 100 st. 1 tač. a to e and the time limit of čl. 102 st. 1, all together. The value must be 'veća od 200
(dvjesto) KM'. -/
def refundable (p : Purchase) : Prop :=
  p.identityMatches = true ∧ p.goodsMatchUnused = true ∧ 20000 < p.value ∧ p.withinThreeMonths = true ∧
    p.sellerSigned = true ∧ p.returnedInTime = true

/-- Law čl. 54 st. 1: "Fizička lica koja nemaju stalno mjesto prebivališta u Bosni i Hercegovini imaju pravo na povrat
PDV-a na robu koju kupe u Bosni i Hercegovini i iznesu je izvan Bosne i Hercegovine,osim na: mineralna ulja, alkohol i
alkoholna pića i prerađevine od duhana."

Conditions encoded: a natural person, no permanent residence in BiH, goods bought in BiH and taken out, not of the
excluded kinds. Allowed: the refund. -/
def lawRefund : Norm Purchase Decision :=
  { source := lawSrc "čl. 54 st. 1"
    scope := lawConditions
    deontic := .permission fun _ d => d.refunded = true }

/-- Rulebook čl. 100 st. 1 ("Uprava … utvrđuje da li: … c) je ukupna vrijednost dobara sa PDV iskazana na obrascu
"PDV-SL-2" veća od 200 (dvjesto) KM, …"), st. 2 ("Ako su ispunjeni uslovi iz stava 1. ovog člana Uprava ovjerava original
obrazac") and čl. 102 st. 1 ("plaćeni PDV se vraća ako, u roku od tri mjeseca od dana izdavanja računa, … dostavi
ovjeren original obrasca „PDV- SL-2“ na kome je potvrđeno da su ispunjeni uslovi iz člana 100. stav 1."), a contrario.

Conditions encoded: a natural person resident abroad (čl. 96 st. 1) asks for the refund on goods bought in BiH and taken
out, and one of a to e or the time limit of čl. 102 st. 1 fails. Compliant: no refund. -/
def rulebookRefusal : Norm Purchase Decision :=
  { source := rulebookSrc "čl. 100 st. 1-2, čl. 102 st. 1"
    scope := fun p => p.naturalPerson = true ∧ p.residentInBiH = false ∧ p.boughtInBiH = true ∧ p.takenOut = true ∧
      p.requested = true ∧ ¬ refundable p
    deontic := .duty fun _ d => d.refunded = false }

/-- Witness: shoes for 150 KM; everything but the value is in order. -/
def witness : Purchase :=
  { naturalPerson := true, residentInBiH := false, boughtInBiH := true, takenOut := true, excludedGoods := false,
    requested := true, identityMatches := true, goodsMatchUnused := true, value := 15000, withinThreeMonths := true,
    sellerSigned := true, returnedInTime := true }

/-- Every requested refund on goods worth 200 KM or less that meets the law's conditions collides. -/
theorem collide_of_value (p : Purchase) (hl : lawConditions p) (hr : p.requested = true) (hv : p.value ≤ 20000) :
    Collide rulebookRefusal lawRefund p :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hl.1, hl.2.1, hl.2.2.1, hl.2.2.2.1, hr, fun h => Nat.not_lt.mpr hv h.2.2.1⟩,
    Norm.applies_of_no_exceptions rfl hl, ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

theorem collide : Collide rulebookRefusal lawRefund witness :=
  collide_of_value witness ⟨rfl, rfl, rfl, rfl, rfl⟩ rfl (by decide)

/-- The witness in words: a visitor whose permanent residence is in Zagreb buys unused shoes in Sarajevo for 150 KM with
VAT, takes them out the same day and shows the Authority the goods, the invoice and the signed form. Law čl. 54 st. 1
gives the right to the refund, whatever the value. Under rulebook čl. 100 st. 1 tač. c the form is not certified, so the
VAT is not refunded. The rulebook is a bylaw of the law and neither yields, so no reconciling rule decides (*lex
superior* names the law). -/
theorem conflict : GenuineConflict rulebookRefusal lawRefund :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: above 200 KM, with a, b, d and e and the time limit of čl. 102 st. 1 met, the rulebook does not
refuse and nothing collides. -/
theorem no_collision_if_refundable (p : Purchase) (h : refundable p) : ¬ Collide rulebookRefusal lawRefund p :=
  fun hc => hc.1.1.2.2.2.2.2 h

/-- Control: for tobacco, alcohol and mineral oils the law gives no refund either. -/
theorem no_collision_excluded_goods (p : Purchase) (h : p.excludedGoods = true) :
    ¬ Collide rulebookRefusal lawRefund p := by
  intro hc
  have h' : p.excludedGoods = false := hc.2.1.1.2.2.2.2
  rw [h] at h'
  exact Bool.noConfusion h'

end BihLaw.Findings.Bih3215
