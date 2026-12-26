import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3231: Electricity, gas or water supplied to a user of a free zone: exempt as goods delivered within the zone (Zakon o PDV čl. 30 st. 1 tač. 2 podtač. c) vs taxed (Pravilnik o primjeni Zakona o PDV čl. 60 st. 3)

Zakon o porezu na dodatu vrijednost (BiH; Službeni glasnik BiH 9/05 to 20/25; the Parliamentary Assembly's unofficial
consolidated text) and the Governing Board of the Indirect Taxation Authority's Pravilnik o primjeni Zakona o porezu na
dodatu vrijednost (93/05 to 45/26; 93/05 with the thirteen amending rulebooks applied in `corpus/`). Formalized in MH-2214.

Modelling choices.
* Situation: one supply of goods for consideration by a taxable person, delivered in a free zone. Conduct: VAT is charged
  on it or not.
* Law čl. 30 st. 1 tač. 2: the places a to d are alternatives (four different places; a supply 'within the free zone' is
  not one 'for a customs warehouse'). Read as a permission not to charge the tax. Čl. 4 st. 2 makes water, electricity,
  gas and heat goods. St. 3 is a condition of every exemption of the article and stands in the scope: the goods are not
  released into free circulation, and the tax that falls due on release equals the tax on import and within BiH.
* The witness is piped water that goes into a drink made for export, not electricity: power is used up at once, and one
  could argue about st. 3 for it. Water that leaves BiH in the product is plainly not released into free circulation here,
  so the clash does not depend on that question.
* Rulebook čl. 60 st. 3 takes goods delivered through lines and pipes out of the exemption, names water, gas, electricity
  and energy for heating or cooling, and applies the general rules on deduction to them, which presuppose that the tax is
  charged. It is read as a duty to charge, unless another article exempts the supply.
* Law čl. 70 st. 2 has the UIO make rules 'uključujući i kriterije u vezi s oslobađanjima, te način na koji se mogu
  ostvariti': read as criteria for applying the exemption, not as leave to take out goods the law itself names as goods.
  If 'kriteriji' covered that, nothing would collide.
-/

namespace BihLaw.Findings.Bih3231

open BihLaw

/-- What is supplied. -/
inductive Goods where
  | water
  | electricity
  | gas
  | heatOrCold
  | other
  deriving DecidableEq, Repr

/-- A supply of goods to a user of a free zone. -/
structure Supply where
  /-- A supply for consideration by a taxable person in its business (law čl. 3 st. 1 tač. 1). -/
  taxableSupply : Bool
  goods : Goods
  /-- The goods are delivered within a free zone (law čl. 30 st. 1 tač. 2 podtač. c; rulebook čl. 60 st. 1 tač. b). -/
  deliveredInZone : Bool
  /-- The goods are released into free circulation (law čl. 30 st. 3, negated there). -/
  releasedToFreeCirculation : Bool
  /-- The tax due on release would equal the tax on import and within BiH (law čl. 30 st. 3). -/
  equalTaxOnRelease : Bool
  /-- The delivery runs through a transmission and distribution system of lines or pipes (rulebook čl. 60 st. 3). -/
  throughLinesOrPipes : Bool
  /-- Another article of the law exempts the supply. -/
  otherExemption : Bool
  deriving Repr

/-- Whether VAT is charged on the supply. -/
structure Treatment where
  vatCharged : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- Law čl. 30 st. 1 tač. 2 podtač. c: "Sljedeće se oslobađa od plaćanja PDV-a: … 2. isporuka dobara, pod uslovom da su:
… c) isporučena unutar slobodne zone i slobodnih skladišta;", with čl. 4 st. 2 ("Dobrima se smatraju i voda, električna
energija, plin, toplotna energija ili slično.") and čl. 30 st. 3 ("Svako oslobađanje od PDV-a po odredbama ovog člana
priznaje se samo pod uslovom da određena dobra nisu puštena u slobodan promet i da je iznos PDV-a koji dospijeva puštanjem
robe u slobodni promet jednak iznosu …").

Conditions encoded: a taxable supply of goods (every `Goods` value, by čl. 4) delivered within a free zone, with both
conditions of st. 3. Allowed: no VAT is charged. -/
def zoneExemption : Norm Supply Treatment :=
  { source := lawSrc "čl. 30 st. 1 tač. 2 podtač. c"
    scope := fun s => s.taxableSupply = true ∧ s.deliveredInZone = true ∧ s.releasedToFreeCirculation = false ∧
      s.equalTaxOnRelease = true
    deontic := .permission fun _ t => t.vatCharged = false }

/-- Rulebook čl. 60 st. 3: "Oslobađanje iz stava (1) ovog člana ne odnosi se na dobra čija se isporuka vrši putem
prijenosnog i distributivnog sistema upotrebom energetskih vodova i cjevovoda (gas, električna energija, energija za
grijanje ili hlađenje i voda). Na unos ovih dobara primjenjuju opće odredbe o pravu na odbitak PDV."

Conditions encoded: a taxable supply in the zone of water, electricity, gas or heat through lines or pipes, not exempt
under another article. Compliant: VAT is charged. -/
def noExemption : Norm Supply Treatment :=
  { source := rulebookSrc "čl. 60 st. 3"
    scope := fun s => s.taxableSupply = true ∧ s.deliveredInZone = true ∧ s.throughLinesOrPipes = true ∧
      s.goods ≠ .other ∧ s.otherExemption = false
    deontic := .duty fun _ t => t.vatCharged = true }

/-- Witness: piped water delivered in the zone to a maker of drinks for export. -/
def witness : Supply :=
  { taxableSupply := true, goods := .water, deliveredInZone := true, releasedToFreeCirculation := false,
    equalTaxOnRelease := true, throughLinesOrPipes := true, otherExemption := false }

/-- Every supply under both articles collides. -/
theorem collide_of (s : Supply) (hr : noExemption.scope s) (hl : zoneExemption.scope s) :
    Collide noExemption zoneExemption s :=
  ⟨Norm.applies_of_no_exceptions rfl hr, Norm.applies_of_no_exceptions rfl hl,
    ⟨⟨false⟩, rfl, fun h => Bool.noConfusion h⟩⟩

theorem collide : Collide noExemption zoneExemption witness :=
  collide_of witness ⟨rfl, rfl, rfl, fun h => Goods.noConfusion h, rfl⟩ ⟨rfl, rfl, rfl, rfl⟩

/-- The witness in words: a waterworks registered for VAT delivers water by pipe to a plant in a free zone, which puts it
into drinks it makes there for export. Water is goods (law čl. 4 st. 2), is delivered within the zone and is not released
into free circulation, so under law čl. 30 st. 1 tač. 2 podtač. c no VAT is charged. Rulebook čl. 60 st. 3 takes the
delivery out of the exemption because it runs through a pipe, so VAT is charged. The rulebook is a bylaw of the law and
neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict noExemption zoneExemption :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Electricity collides too, if it is not released into free circulation when the plant uses it. -/
theorem collide_electricity : Collide noExemption zoneExemption { witness with goods := .electricity } :=
  collide_of _ ⟨rfl, rfl, rfl, fun h => Goods.noConfusion h, rfl⟩ ⟨rfl, rfl, rfl, rfl⟩

/-- Control: goods released into free circulation are outside the exemption (čl. 30 st. 3); nothing collides. If energy
used up in the zone counted as released, this would be its case. -/
theorem no_collision_if_released (s : Supply) (h : s.releasedToFreeCirculation = true) :
    ¬ Collide noExemption zoneExemption s := by
  intro hc
  have h' : s.releasedToFreeCirculation = false := hc.2.1.1.2.2.1
  rw [h] at h'
  exact Bool.noConfusion h'

/-- Control: goods brought in by other means (water in bottles) are outside rulebook čl. 60 st. 3. -/
theorem no_collision_other_delivery (s : Supply) (h : s.throughLinesOrPipes = false) :
    ¬ Collide noExemption zoneExemption s := by
  intro hc
  have h' : s.throughLinesOrPipes = true := hc.1.1.2.2.1
  rw [h] at h'
  exact Bool.noConfusion h'

end BihLaw.Findings.Bih3231
