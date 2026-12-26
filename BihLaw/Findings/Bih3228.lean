import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3228: electricity exchanged with a household that has solar panels: the base is the value of what is supplied (Zakon o PDV čl. 4 st. 3 tač. 7, čl. 20 st. 4) vs the net difference (Pravilnik o primjeni Zakona o PDV čl. 10 st. 2, čl. 22 st. 9)

Bosnia and Herzegovina: Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05 to 20/25; the Parliamentary
Assembly's unofficial consolidation) and Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik
BiH 93/05 with thirteen amending rulebooks to 45/26, applied by the project), adopted under čl. 70 of the law.
Formalized in MH-2212.

The texts.
* Law čl. 4 st. 1: a supply of goods is 'prijenos prava raspolaganja na stvarima … licu koje tim dobrima može raspolagati
  kao vlasnik'; st. 2: 'Dobrima se smatraju i … električna energija'; st. 3 tač. 7: 'razmjena dobara za druga dobra ili
  usluge'. Čl. 20 st. 1: the base is the consideration 'u novcu, stvarima ili uslugama'; st. 3: a consideration in
  goods counts at its market value; st. 4: 'Pri razmjeni dobara i usluga, osnovicom se smatra vrijednost dobara ili
  usluga koje su predmet razmjene' (printed 'supredmet').
* Rulebook čl. 10 st. 2 and čl. 22 st. 9 (25/25 čl. 2 and 6): the mutual delivery of electricity within the distribution
  system between a taxable person and a person who is not one, who produces it for own needs from renewable sources and
  does not become a taxable person by it, is no exchange 'pri čemu lice koje nije porezni obveznik tom aktivnošću
  skladišti električnu energiju'; the base is 'pozitivna razlika' between the two values.

Readings.
* The storage view. If the household only stored its power, the supplier would return what was never its own. The law asks
  whether the right to dispose passes. Power fed into the grid goes to other customers at once and is not kept apart, so
  it passes to the supplier, and other power comes back later. The law's norm asks for that (`supplierDisposes`);
  `no_collision_if_only_stored` shows that without it nothing collides. The rulebook's word cannot change what the law
  calls a supply.
* Whether it is called exchange or part payment in goods, the base is the same (`same_base_as_payment_in_goods`): the
  goods received count at their value, the rest is money.
* Values are taken at one price per kWh for both directions, without VAT.
-/

namespace BihLaw.Findings.Bih3228

/-- The deliveries between an electricity supplier (a taxable person) and one customer in a billing period; values in
fening, without VAT. -/
structure Period where
  /-- Both deliveries run within the distribution system. -/
  withinDistribution : Bool
  /-- The customer is not a taxable person and does not become one by its deliveries. -/
  customerNotTaxable : Bool
  /-- The customer produces for its own needs from renewable sources, to use later what it feeds in. -/
  ownNeedsRenewable : Bool
  /-- The supplier may dispose of the power fed in as an owner, and the customer of the power supplied (čl. 4 st. 1). -/
  supplierDisposes : Bool
  /-- Value of the power the supplier delivers. -/
  delivered : Nat
  /-- Value of the power the customer feeds in. -/
  received : Nat

/-- The base the supplier declares for its deliveries. -/
structure Return where
  base : Nat

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 4 st. 2, st. 3 tač. 7 with čl. 20 st. 4. Conditions: electricity passes each way with the right to dispose of
it, one delivery being given for the other. Compliant: the base is the value of the goods supplied. -/
def exchangeFullValue : Norm Period Return :=
  { source := lawSrc "čl. 4 st. 3 tač. 7, čl. 20 st. 4"
    scope := fun s => s.supplierDisposes = true ∧ 0 < s.delivered ∧ 0 < s.received
    deontic := .duty fun s r => r.base = s.delivered }

/-- Rulebook čl. 10 st. 2 with čl. 22 st. 9. Conditions: mutual delivery within the distribution system, with a customer
who is not and does not become a taxable person and produces for own needs from renewable sources. Compliant: the base
is the positive difference of the two values (`Nat` subtraction: nothing where the customer delivers more). -/
def netDifference : Norm Period Return :=
  { source := rulebookSrc "čl. 10 st. 2, čl. 22 st. 9"
    scope := fun s => s.withinDistribution = true ∧ s.customerNotTaxable = true ∧ s.ownNeedsRenewable = true ∧
      0 < s.delivered ∧ 0 < s.received
    deontic := .duty fun s r => r.base = s.delivered - s.received }

/-- In a month the supplier delivers power worth 100 KM and receives power worth 80 KM. -/
def witness : Period :=
  { withinDistribution := true, customerNotTaxable := true, ownNeedsRenewable := true, supplierDisposes := true,
    delivered := 10000, received := 8000 }

/-- Every period in which both norms govern collides. -/
theorem collide_of {s : Period} (ha : exchangeFullValue.scope s) (hb : netDifference.scope s) :
    Collide exchangeFullValue netDifference s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, ?_⟩
  intro r ⟨h₁, h₂⟩
  have h₁ : r.base = s.delivered := h₁
  have h₂ : r.base = s.delivered - s.received := h₂
  have h₃ : 0 < s.delivered := ha.2.1
  have h₄ : 0 < s.received := ha.2.2
  omega

/-- The witness in words: a household with solar panels for its own needs, not a taxable person, feeds in by day power
worth 80 KM, which the supplier sells to other customers, and takes by night power worth 100 KM. By the law electricity
is goods, goods are given for goods, and the supplier's base is the value of what it supplied, 100 KM. By the rulebook
this is no exchange and the base is 20 KM. A bylaw against its law, neither yielding: no reconciling rule decides. -/
theorem conflict : GenuineConflict exchangeFullValue netDifference :=
  ⟨witness, collide_of ⟨rfl, by decide, by decide⟩ ⟨rfl, rfl, rfl, by decide, by decide⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- If the power fed in is seen as part payment in goods (čl. 20 st. 1 and 3), its value and the money for the rest again
make up the full value. -/
theorem same_base_as_payment_in_goods {s : Period} (h : s.received ≤ s.delivered) :
    s.received + (s.delivered - s.received) = s.delivered := by omega

/-- Control: if the household only stored its power and no right to dispose passed, the law's rule is not in play. -/
theorem no_collision_if_only_stored {s : Period} (h : s.supplierDisposes = false) :
    ¬ Collide exchangeFullValue netDifference s := by
  intro hc
  have h' : s.supplierDisposes = true := hc.1.1.1
  rw [h] at h'
  exact Bool.noConfusion h'

/-- Control: a customer who is a taxable person is outside the rulebook's rule. -/
theorem no_collision_if_customer_taxable {s : Period} (h : s.customerNotTaxable = false) :
    ¬ Collide exchangeFullValue netDifference s := by
  intro hc
  have h' : s.customerNotTaxable = true := hc.2.1.1.2.1
  rw [h] at h'
  exact Bool.noConfusion h'

end BihLaw.Findings.Bih3228
