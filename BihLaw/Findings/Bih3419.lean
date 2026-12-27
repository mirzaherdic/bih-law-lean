import BihLaw.Defects

/-!
# BIH-3419 (rejected): fine for handling goods in a duty-free shop contrary to 58/15 čl. 115 st. 3 (state Zakon o carinskim prekršajima čl. 18 st. 1 tač. d)

Formalized in MH-2418. Claimed as a dead rule: the paragraph it cites says nothing on how goods are handled.

**Text.**
* Zakon o carinskim prekršajima Bosne i Hercegovine, Službeni glasnik BiH 28/22, čl. 18 st. 1 tač. d: 'postupa s robom u bescarinskoj prodavnici u suprotnosti s članom 115. stav (3) ZCPBiH'.
* Zakon o carinskoj politici u Bosni i Hercegovini ("ZCPBiH"), Službeni glasnik BiH 58/15, čl. 115 st. 3: 'Bescarinska prodavnica može se otvoriti u dijelu međunarodnog aerodroma koji je
  određen za tranzit ili odlazak putnika u međunarodnom saobraćaju. Otvaranje bescarinske prodavnice odobrava se kao carinsko skladište iz stava (2) ovog člana.' St. 2: 'Carinsko skladište je
  svako mjesto gdje se roba može smjestiti u skladu s propisanim uslovima, koje odobri carinski organ i koje je pod carinskim nadzorom.'

**Why the rule has cases.** The paragraph sets two conditions for a duty-free shop: the place and the approval as a customs warehouse, that is as a place 'gdje se roba može smjestiti'. Whoever
places and sells goods in a shop without one of them handles goods in a duty-free shop contrary to that paragraph. This extends the point to nothing it does not name. A shop elsewhere is no
invented case: the VAT law (Zakon o porezu na dodatu vrijednost, čl. 30 st. 4) speaks of 'bescarinskim prodavnicama na međunarodnim aerodromima ili međunarodnim lukama'.

**The reading not taken** (`strict`): only a rule that itself orders or forbids a way of handling goods can be broken by handling goods. Then the point is dead
(`dead_if_only_handling_rules_count`). It is one possible reading, not what the words 'u suprotnosti s' ask for, and it leaves the point without any use.
-/

namespace BihLaw.Findings.Bih3419

open BihLaw

/-- What 'u suprotnosti s članom 115. stav (3)' asks for. -/
inductive Reading where
  /-- The goods are handled in a shop that does not meet a condition of the paragraph. -/
  | conditionsOfShop
  /-- The handling itself breaks an order or ban on handling goods in the paragraph. -/
  | strict
  deriving DecidableEq, Repr

/-- Someone places, keeps or sells goods. -/
structure Handling where
  /-- The offender is a legal person or 'drugo lice' (čl. 18 st. 1). -/
  legalOrOther : Bool
  /-- 'u bescarinskoj prodavnici' -/
  inDutyFreeShop : Bool
  /-- In the part of an international airport for transit or departure. -/
  atDepartures : Bool
  /-- Approved as a customs warehouse. -/
  approved : Bool
  deriving Repr

/-- What the two sentences of čl. 115 st. 3 regulate. -/
inductive Subject where
  | place
  | approval
  | handling
  deriving DecidableEq

/-- Sentence 1: the place; sentence 2: the approval. -/
def sentences : List Subject := [.place, .approval]

/-- Handling contrary to čl. 115 st. 3. -/
def contrary : Reading → Handling → Prop
  | .conditionsOfShop, h => h.atDepartures = false ∨ h.approved = false
  | .strict, _ => Subject.handling ∈ sentences

/-- Čl. 18 st. 1 tač. d (quoted above): 500 to 7.000 KM. Conditions: offender; goods handled in a duty-free shop; contrary to čl. 115 st. 3. -/
def offence (r : Reading) : Norm Handling Nat :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o carinskim prekršajima Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 28/22", article := "čl. 18 st. 1 tač. d" }
    enacted := 20220514
    scope := fun h => h.legalOrOther = true ∧ h.inDutyFreeShop = true ∧ contrary r h
    deontic := .duty fun _ f => 500 ≤ f ∧ f ≤ 7000 }

/-- A firm sells goods in a duty-free shop in an international port, or at an airport without approval: the rule has cases. -/
theorem not_dead : ¬ DeadRule (offence .conditionsOfShop) :=
  not_deadRule_of_scope (s := ⟨true, true, false, true⟩) ⟨rfl, rfl, Or.inl rfl⟩

theorem live_without_approval : (offence .conditionsOfShop).scope ⟨true, true, true, false⟩ := ⟨rfl, rfl, Or.inr rfl⟩

/-- An approved shop in the right place meets the paragraph: the rule does not reach every handling of goods. -/
theorem lawful_shop_not_reached (h : Handling) (hp : h.atDepartures = true) (ha : h.approved = true) :
    ¬ (offence .conditionsOfShop).scope h := by
  intro ⟨_, _, hc⟩
  rcases hc with hc | hc
  · exact Bool.noConfusion (hp.symm.trans hc)
  · exact Bool.noConfusion (ha.symm.trans hc)

/-- Reading not taken: if only a rule on handling could be broken by handling, the point would be dead. -/
theorem dead_if_only_handling_rules_count : DeadRule (offence .strict) := by
  intro h ⟨_, _, hc⟩
  revert hc
  show ¬ (Subject.handling ∈ sentences)
  decide

end BihLaw.Findings.Bih3419
