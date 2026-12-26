import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3226: a small business gift: untaxed if its price is not above 20 KM (Zakon o PDV čl. 5 st. 2 tač. 2, st. 3) vs only if it is outside the giver's range and worth less than 20 KM (Pravilnik o primjeni Zakona o PDV čl. 13 st. 1)

Bosnia and Herzegovina: Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05 to 20/25; the Parliamentary
Assembly's unofficial consolidation) and Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik
BiH 93/05 with thirteen amending rulebooks to 45/26, applied by the project), adopted under čl. 70 of the law.
Formalized in MH-2212.

The texts.
* Law čl. 5 st. 1: goods of the business disposed of free are a supply for consideration if VAT on them or their parts can
  be deducted. St. 2 tač. 2: 'Izuzetno od odredbe stava 1. ovog člana, ne smatra se prometom dobara uz naknadu: … davanje
  poklona male vrijednosti u svrhu unapređivanja poslovne djelatnosti poreskog obveznika, ako se oni daju samo povremeno
  i ako se ne daju istim licima.' St. 3: 'Poklonima male vrijednosti … smatraju se pokloni čija pojedinačna cijena ne
  prelazi 20,00 KM.'
* Rulebook čl. 13 st. 1: 'Poklonom manje vrijednosti, u smislu člana 5. stav 2. tačka 2. Zakona, smatra se dobro koje nije
  iz proizvodno - prodajnog asortimana obveznika i pojedinačne tržišne vrijednosti manje od 20,00 KM bez PDV-a, koje
  obveznik daje povremeno različitim licima …, a da za to ne postoji pravna obaveza.' The words on the range are from
  25/25 čl. 4. St. 3: occasionally is at most one gift to a person in a tax period.

Readings.
* The law defines small value itself, by price alone. Čl. 70 st. 2 lets the Authority make rules for carrying out the law;
  a condition on where the gift comes from carries out none of its words.
* 'Cijena' may be with or without VAT. The main witness (12 KM) is below 20 KM either way; `collide_exactly_twenty`
  takes the price as the rulebook does, without VAT.
* The rulebook's own conditions that detail the law (once in a tax period, different persons, no legal duty) are met.
-/

namespace BihLaw.Findings.Bih3226

/-- One gift a taxable person makes from its business goods; amounts in fening. -/
structure Gift where
  /-- VAT on the goods or their parts can be deducted (law čl. 5 st. 1). -/
  deductible : Bool
  /-- Given to promote the giver's business (law čl. 5 st. 2 tač. 2). -/
  promotesBusiness : Bool
  /-- Given only occasionally, at most once to a person in the tax period (rulebook čl. 13 st. 3). -/
  occasional : Bool
  /-- Not given to the same persons. -/
  differentPersons : Bool
  /-- There is a legal duty to give it (rulebook čl. 13 st. 1). -/
  legallyOwed : Bool
  /-- Its individual price, as the law means it. -/
  price : Nat
  /-- Its market value without VAT. -/
  netMarketValue : Nat
  /-- It is from what the giver produces or sells. -/
  ownRange : Bool

/-- How the giver treats the gift. -/
inductive Treatment where
  | taxed
  | untaxed
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 5 st. 2 tač. 2 with st. 3: the gift is no supply for consideration, so it may stay untaxed. Conditions: price
not above 20 KM, to promote the business, only occasionally, not to the same persons. -/
def smallGiftUntaxed : Norm Gift Treatment :=
  { source := lawSrc "čl. 5 st. 2 tač. 2, st. 3"
    scope := fun s => s.promotesBusiness = true ∧ s.occasional = true ∧ s.differentPersons = true ∧ s.price ≤ 2000
    deontic := .permission fun _ t => t = .untaxed }

/-- What the rulebook accepts as a gift of small value (čl. 13 st. 1). -/
def RulebookSmall (s : Gift) : Prop :=
  s.ownRange = false ∧ s.netMarketValue < 2000 ∧ s.occasional = true ∧ s.differentPersons = true ∧ s.legallyOwed = false

/-- Rulebook čl. 13 st. 1 with law čl. 5 st. 1: a gift that is not small in the rulebook's sense is taxed. Conditions: VAT
on the goods deductible, the rulebook's definition not met. -/
def otherGiftTaxed : Norm Gift Treatment :=
  { source := rulebookSrc "čl. 13 st. 1"
    scope := fun s => s.deductible = true ∧ ¬ RulebookSmall s
    deontic := .duty fun _ t => t = .taxed }

/-- One box of the maker's own chocolates, 12 KM, to a business partner at New Year. -/
def witness : Gift :=
  { deductible := true, promotesBusiness := true, occasional := true, differentPersons := true, legallyOwed := false,
    price := 1200, netMarketValue := 1200, ownRange := true }

theorem collide_of {s : Gift} (ha : smallGiftUntaxed.scope s) (hb : otherGiftTaxed.scope s) :
    Collide smallGiftUntaxed otherGiftTaxed s :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, .untaxed, rfl,
    fun h => Treatment.noConfusion h⟩

/-- The witness in words: a chocolate maker that deducts its input VAT gives a partner one box of its own chocolates
worth 12 KM at New Year, the only gift to that partner in the period. By the law its price makes it a gift of small
value, which is not taxed. By the rulebook a product from the giver's own range is no such gift, so the free disposal
is taxed. A bylaw against its law, neither yielding: no reconciling rule decides. -/
theorem conflict : GenuineConflict smallGiftUntaxed otherGiftTaxed :=
  ⟨witness, collide_of ⟨rfl, rfl, rfl, by decide⟩ ⟨rfl, fun h => Bool.noConfusion h.1⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A bought pen set of exactly 20,00 KM without VAT collides as well ('ne prelazi' against 'manje od'). -/
theorem collide_exactly_twenty :
    Collide smallGiftUntaxed otherGiftTaxed { witness with price := 2000, netMarketValue := 2000, ownRange := false } :=
  collide_of ⟨rfl, rfl, rfl, Nat.le_refl _⟩ ⟨rfl, fun h => Nat.lt_irrefl _ h.2.1⟩

/-- Control: a gift that meets the rulebook's definition is taxed by neither. -/
theorem no_collision_if_rulebook_small {s : Gift} (h : RulebookSmall s) :
    ¬ Collide smallGiftUntaxed otherGiftTaxed s :=
  fun hc => hc.2.1.1.2 h

/-- Control: above 20 KM the law does not free the gift. -/
theorem no_collision_above_twenty {s : Gift} (h : 2000 < s.price) : ¬ Collide smallGiftUntaxed otherGiftTaxed s :=
  fun hc => Nat.not_lt.mpr hc.1.1.2.2.2 h

end BihLaw.Findings.Bih3226
