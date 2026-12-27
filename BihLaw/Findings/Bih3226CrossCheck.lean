import BihLaw.Defeasible

/-!
# BIH-3226, second formalization (MH-2405)

Written from the claim and the articles alone. The law does not tax an occasional business gift of a price up to 20,00 KM; the rulebook counts
as such a gift only a thing outside the giver's own range and of a market value below 20,00 KM.
-/

namespace BihLaw.Findings.Bih3226CrossCheck

/-- The VAT law, consolidated text of April 2025. -/
def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article := article }

/-- The rulebook the Upravni odbor UIO issued under čl. 70 of the law. -/
def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26"
    article := article }

/-- A gift by a taxpayer in Bosnia and Herzegovina. Money is in fening. -/
structure Situation where
  /-- The thing is a business asset with wholly or partly deductible input VAT (čl. 5 st. 1). -/
  deductibleAsset : Bool
  /-- 'u svrhu unapređivanja poslovne djelatnosti' -/
  promotesBusiness : Bool
  /-- 'samo povremeno'; rulebook čl. 13 st. 3: at most one gift to a person in a tax period. -/
  occasional : Bool
  /-- 'ako se ne daju istim licima' -/
  differentPersons : Bool
  /-- There is a legal obligation to give it (rulebook čl. 13 st. 1). -/
  legallyOwed : Bool
  /-- The thing is from the giver's own production or sales range. -/
  ownRange : Bool
  /-- 'pojedinačna cijena' -/
  price : Nat
  /-- 'pojedinačna tržišna vrijednost bez PDV-a' -/
  marketNoVat : Nat
  deriving Repr, DecidableEq

inductive Treatment where
  /-- Taxed as a supply of goods for consideration (čl. 5 st. 1). -/
  | taxed
  | untaxed
  deriving Repr, DecidableEq

/-- Čl. 5 st. 2 tač. 2: "Izuzetno od odredbe stava 1. ovog člana, ne smatra se prometom dobara uz naknadu: … davanje poklona
male vrijednosti u svrhu unapređivanja poslovne djelatnosti poreskog obveznika, ako se oni daju samo povremeno i ako se ne
daju istim licima." St. 3: "Poklonima male vrijednosti … smatraju se pokloni čija pojedinačna cijena ne prelazi 20,00 KM."
The origin of the thing is no condition. -/
def lawGift : Norm Situation Treatment :=
  { source := law "čl. 5 st. 2 tač. 2; čl. 5 st. 3"
    scope := fun s => s.deductibleAsset = true ∧ s.promotesBusiness = true ∧ s.occasional = true ∧
      s.differentPersons = true ∧ s.price ≤ 2000
    deontic := .permission fun _ c => c = .untaxed }

/-- Rulebook čl. 13 st. 1: "Poklonom manje vrijednosti, u smislu člana 5. stav 2. tačka 2. Zakona, smatra se dobro koje nije
iz proizvodno - prodajnog asortimana obveznika i pojedinačne tržišne vrijednosti manje od 20,00 KM bez PDV-a, koje obveznik
daje povremeno različitim licima (…), a da za to ne postoji pravna obaveza." -/
def rulebookGift (s : Situation) : Prop :=
  s.ownRange = false ∧ s.marketNoVat < 2000 ∧ s.occasional = true ∧ s.differentPersons = true ∧ s.legallyOwed = false

/-- The definition closes the exception: a business gift outside it falls back under čl. 5 st. 1 (goods disposed of free of
charge) and is taxed. -/
def rulebookTaxes : Norm Situation Treatment :=
  { source := rulebook "čl. 13 st. 1"
    scope := fun s => s.deductibleAsset = true ∧ s.promotesBusiness = true ∧ ¬ rulebookGift s
    deontic := .duty fun _ c => c = .taxed }

/-- A producer gives a business partner, once, one of its own products worth 10 KM. -/
def ownProduct : Situation :=
  { deductibleAsset := true, promotesBusiness := true, occasional := true, differentPersons := true, legallyOwed := false
    ownRange := true, price := 1000, marketNoVat := 1000 }

/-- A bought thing worth exactly 20,00 KM without VAT, from outside the range. -/
def exactlyTwenty : Situation := { ownProduct with ownRange := false, price := 2000, marketNoVat := 2000 }

theorem collide_of {s : Situation} (h : lawGift.scope s) (h' : ¬ rulebookGift s) :
    GenuineConflictAt lawGift rulebookTaxes s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1, h'⟩,
      .untaxed, rfl, fun e => by cases e⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- **BIH-3226.** The own product is an untaxed gift under the law and no such gift under the rulebook. Its value is far
below both limits, so this holds whether 'cijena' is with or without VAT. -/
theorem conflict : GenuineConflict lawGift rulebookTaxes :=
  ⟨ownProduct, collide_of ⟨rfl, rfl, rfl, rfl, by decide⟩ (fun h => Bool.noConfusion h.1)⟩

/-- The value limit alone: 'ne prelazi 20,00 KM' takes a gift of exactly 20,00 KM in, 'manje od 20,00 KM' leaves it out. It
needs the 'cijena' of the law read without VAT, as the rulebook reads it. -/
theorem conflict_at_twenty : GenuineConflictAt lawGift rulebookTaxes exactlyTwenty :=
  collide_of ⟨rfl, rfl, rfl, rfl, by decide⟩ (fun h => absurd h.2.1 (by decide))

/-- On the other reading (price with VAT of 17 %, so 100 · price = 117 · market value) a thing priced at up to 20,00 KM is
always below the rulebook's limit: only the range condition then collides. -/
theorem limit_harmless_with_vat (s : Situation) (hv : 100 * s.price = 117 * s.marketNoVat) (h : s.price ≤ 2000) :
    s.marketNoVat < 2000 := by omega

/-- Control: a gift that meets the rulebook's definition is taxed by neither. -/
theorem no_collision_inside (s : Situation) (h : rulebookGift s) : ¬ Collide lawGift rulebookTaxes s :=
  fun hc => hc.2.1.1.2.2 h

end BihLaw.Findings.Bih3226CrossCheck
