import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0753, cross-check (MH-1126)

Second formalization, written without reading `BihLaw.Findings.Bih0753` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the texts in
`corpus/canton-bosansko-podrinjski/zakon-o-prostornom-uredjenju-i-gradjenju/` (7/13 with the amendments up to 7/26
applied) and `corpus/fbih/zakon-o-prostornom-planiranju-i-koristenju-zemljista-na-nivou-federacije-bosne-i-hercegovine/`
(2/06 with the amendments up to 72/24 applied).

**Federal law.** čl. 7: "Obavezno je donošenje sljedećih planskih dokumenata: … 4) za općine (osim za općine koje
ulaze u sastav gradova) - Prostorni plan općine". čl. 16 st. 3: "Prostorni plan općine je dugoročni plan a donosi ga
općinsko vijeće za period utvrđen u zakonu o prostornom uređenju kantona."

**Cantonal law.** čl. 27 st. 2: "općine u sastavu Kantona mogu donijeti odluku da, obzirom na veličinu teritorije, neće
donositi prostorne planove općina, te da će se Prostorni plan Kantona, tačnije njegovi dijelovi koji pokrivaju područja
općina u sastavu Kantona, primjenjivati kao prostorni planovi općina." čl. 185 st. 1 sentence 2: in the cases of
čl. 24 st. 2 and čl. 27 st. 2 "općinska vijeća moraju donijeti odgovarajuću odluku … u roku od 3 mjeseca od dana
stupanja na snagu ovog Zakona".

**Readings.**

* čl. 24 st. 1 tač. c of the cantonal law makes the municipal plan mandatory too; čl. 27 st. 2 is the exception to it.
  The pair here is that exception against the federal duty, which has no such exception.
* čl. 24 st. 2 (a joint plan, or the making of the municipal plan transferred to the canton) is another case: there a
  municipal plan still comes about. In čl. 27 st. 2 none does.
* The cantonal plan 'applied as' a municipal plan is not what the federal law asks for: čl. 6 and 7 list the plan of the
  canton and the plan of the municipality as two documents, and the second is adopted by the municipal council.
* 'Obzirom na veličinu teritorije' is the ground the council itself gives in its decision, so it is a fact about the
  decision, not a term another body determines.
* The three months of čl. 185 st. 1 are kept as a condition of the permission: a council that let them pass may not be
  able to rely on čl. 27 st. 2. Whether they are preclusive does not matter for the conflict, as the witness is in time.

**Priority.** Two legal orders. The federal čl. 16 st. 4 leaves to the cantonal law "pribavljanje saglasnosti …, kao i
ostala pitanja vezana za donošenje Prostornog plana općine": how the plan is adopted, not whether, which čl. 7 settles
itself. It is no clause of yielding. čl. 116a has the cantons bring their planning laws into line with the federal law.
The cantonal law has no clause giving way to the federal one or overriding it.
-/

namespace BihLaw.Findings.Bih0753CrossCheck

open BihLaw

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26",
    article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
    article }

/-- A municipality of the Federation, with the decision its council may have taken under the cantonal čl. 27 st. 2.

* `inBpk`: 'općine u sastavu Kantona', the Bosansko-podrinjski kanton.
* `partOfCity`: 'općine koje ulaze u sastav gradova' (federal čl. 7 tač. 4).
* `decidedNoPlan`: the municipality decided not to adopt a municipal plan and to have the parts of the cantonal plan
  covering its area applied as one.
* `groundTerritorySize`: the decision was taken 'obzirom na veličinu teritorije'.
* `monthsToDecision`: months from the cantonal law's entry into force to that decision (čl. 185 st. 1). -/
structure Municipality where
  inBpk : Bool
  partOfCity : Bool
  decidedNoPlan : Bool
  groundTerritorySize : Bool
  monthsToDecision : Nat
  deriving Repr, DecidableEq

/-- What the municipality does about its spatial plan. -/
inductive Conduct where
  /-- The municipal council adopts the 'Prostorni plan općine'. -/
  | councilAdoptsPlan
  /-- No municipal plan is adopted; the parts of the cantonal plan are applied instead. -/
  | cantonalPlanInstead
  deriving Repr, DecidableEq

/-- Cantonal čl. 27 st. 2 with čl. 185 st. 1: a municipality 'u sastavu Kantona', 'odluku da, obzirom na veličinu
teritorije, neće donositi prostorne planove', taken 'u roku od 3 mjeseca'. It may then go without its own plan. -/
def mayGoWithout : Norm Municipality Conduct :=
  { source := cantonSrc "čl. 27 st. 2"
    enacted := 20100106
    scope := fun m => m.inBpk = true ∧ m.decidedNoPlan = true ∧ m.groundTerritorySize = true ∧ m.monthsToDecision ≤ 3
    deontic := .permission fun _ c => c = .cantonalPlanInstead }

/-- Federal čl. 7 tač. 4 with čl. 16 st. 3: 'Obavezno je donošenje … za općine (osim za općine koje ulaze u sastav
gradova) - Prostorni plan općine'; 'donosi ga općinsko vijeće'. The bracket is part of the item itself, so it is a
condition of the scope. -/
def mustAdopt : Norm Municipality Conduct :=
  { source := fbihSrc "čl. 7 tač. 4, čl. 16 st. 3"
    scope := fun m => m.partOfCity = false
    deontic := .duty fun _ c => c = .councilAdoptsPlan }

/-- The two collide for every municipality of the canton outside a city that took the decision in time. -/
theorem collide_of (m : Municipality) (h : mayGoWithout.scope m) (hc : m.partOfCity = false) :
    Collide mayGoWithout mustAdopt m :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl hc,
    .cantonalPlanInstead, rfl, fun e => nomatch e⟩

/-- A small municipality of the canton outside a city, whose council decided two months after the cantonal law entered
into force that, given the size of its territory, it will adopt no spatial plan. -/
def witness : Municipality :=
  { inBpk := true, partOfCity := false, decidedNoPlan := true, groundTerritorySize := true, monthsToDecision := 2 }

/-- In the witness the cantonal law lets the municipality go without its own plan, the cantonal plan being applied, while
the federal law obliges its council to adopt one. The municipality is 'u sastavu Kantona' and is not part of a city, so
both articles govern it. The norms are of two legal orders and neither gives way to the other. -/
theorem conflict : GenuineConflict mayGoWithout mustAdopt :=
  ⟨witness, collide_of witness ⟨rfl, rfl, rfl, by decide⟩ rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The bracket of the federal čl. 7 tač. 4: a municipality that is part of a city has no conflict. -/
theorem no_conflict_in_city (m : Municipality) (h : m.partOfCity = true) :
    ¬ GenuineConflictAt mayGoWithout mustAdopt m := by
  intro hg
  have h' : m.partOfCity = false := hg.1.2.1.1
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih0753CrossCheck
