import BihLaw.Findings.Bih2128

/-!
# BIH-2129: who decides on placing a resident of another canton in a home in Kanton Sarajevo

* FZ (the federal law, `Bih2128.federal`) čl. 42 st. 1: 'O smještaju u ustanove odlučuje centar za socijalni rad na čijem području lice ima
  prebivalište, na osnovu mišljenja stručnog tima centra, …'. St. 2: 'Centar za socijalni rad, koji je smjestio lice u ustanovu, dužan je …
  pratiti njegov tretman u ustanovi.' Čl. 44: '… obavijestiti centar za socijalni rad koji je donio odluku o njegovom smještaju'. Čl. 41: who can be placed.
* KZ (the law of Kanton Sarajevo, `Bih2128.cantonal`) čl. 58b st. 1: 'Izuzetno od člana 7. ovog zakona, ustanova može na smještaj primiti i osobu
  koja ima prebivalište na teritoriji Federacije Bosne i Hercegovine, a najviše do 3% smještajnog kapaciteta ustanove.' St. 2: 'Nadležni organ za
  socijalnu zaštitu općine na kojoj osoba iz stava 1. ovog člana ima prebivalište, podnosi zahtjev za smještaj ove osobe Centru, koji u skladu sa
  odredbama Federalnog zakona i ovog zakona rješenjem odlučuje o ovom zahtjevu.' 'Centar' is the cantonal centre of Sarajevo (KZ čl. 4 st. 1).

**Two readings are taken, both inferences.**

1. What the Centre decides under KZ čl. 58b st. 2 is the placement. For it: the request is one 'za smještaj ove osobe', the Centre decides on it by
   'rješenje', and KZ čl. 57 st. 1 calls the act on a placement 'rješenje o smještaju'; the home body is left a request. Against it: 'u skladu sa
   odredbama Federalnog zakona' may bring in FZ čl. 42 st. 1, so that the Centre only consents to an admission within the 3 % after the home centre
   has decided. Then nothing collides (`no_collision_if_consent`).
2. A placement has one decision of one body. For it: FZ čl. 42 st. 2 and 44 speak of the one centre that placed the person and made the decision, and
   give it the duties that follow. If both centres could decide, nothing would collide (`no_collision_if_both_may_decide`).

No words decide either question.

**Priority.** Two legal orders; 'u skladu sa odredbama Federalnog zakona' tells the Centre by which rules to decide, and is not encoded as a clause by
which KZ čl. 58b gives way: on the reading where it would move the decision to the home centre, it is the consent reading above.
-/

namespace BihLaw.Findings.Bih2129

open BihLaw
open BihLaw.Findings.Bih2128 (federal cantonal)

/-- A person for whom a place in an institution of social protection in Kanton Sarajevo is sought. -/
structure Placement where
  /-- Needs constant care that the family or another way cannot give (FZ čl. 41). -/
  needsPlacement : Bool
  /-- Residence ('prebivalište') in the Federation. -/
  residesInFederation : Bool
  /-- Residence in Kanton Sarajevo. -/
  residesInCanton : Bool
  /-- Had residence in the canton on 30. 4. 1992 and has the established status of a returnee (KZ čl. 7 st. 2). -/
  returneeOf1992 : Bool
  /-- The place is taken under a private contract (KZ čl. 58c), not through the bodies of social protection. -/
  privateContract : Bool
  /-- The body of the home municipality has filed the request of KZ čl. 58b st. 2. -/
  requestFiled : Bool
  /-- Barred from the rights of the federal law (FZ čl. 7 st. 1, 2, 4). -/
  barredByArt7 : Bool

/-- What the two centres do in the matter. -/
structure Handling where
  /-- The centre of the person's residence makes the decision on the placement. -/
  homePlaces : Bool
  /-- The Centre of Kanton Sarajevo makes the decision on the placement. -/
  sarajevoPlaces : Bool
  /-- The Centre of Kanton Sarajevo consents by 'rješenje' to the admission within the 3 %. -/
  sarajevoConsents : Bool

/-- What KZ čl. 58b st. 2 has the Centre decide. -/
inductive Request where
  | placement
  | consent

/-- FZ čl. 42 st. 1 (quoted above). Conditions encoded: the person can be placed (čl. 41), has residence in the Federation, so that there is a centre of the
residence, and the placement goes through a centre. Exception: FZ čl. 7. Compliant: the centre of the residence decides; with `sole`, no other body does. -/
def homeCentreDecides (sole : Bool) : Norm Placement Handling :=
  { source := federal "čl. 42 st. 1"
    scope := fun s => s.needsPlacement = true ∧ s.residesInFederation = true ∧ s.privateContract = false
    exceptions := [{ source := federal "čl. 7 st. 1, 2, 4", holds := fun s => s.barredByArt7 = true }]
    deontic := .duty fun _ a => a.homePlaces = true ∧ (sole = true → a.sarajevoPlaces = false) }

/-- KZ čl. 58b st. 2 (quoted above). Conditions encoded: residence in the Federation outside the canton (st. 1), no private contract (čl. 58c has its own rule),
the request filed. Exception: KZ čl. 7 st. 2, who has the rights of the law without čl. 58b. Compliant: the Centre decides on the request, as `r` reads it. -/
def sarajevoCentreDecides (r : Request) : Norm Placement Handling :=
  { source := cantonal "čl. 58b st. 2"
    scope := fun s => s.residesInFederation = true ∧ s.residesInCanton = false ∧ s.privateContract = false ∧ s.requestFiled = true
    exceptions := [{ source := cantonal "čl. 7 st. 2", holds := fun s => s.returneeOf1992 = true }]
    deontic := .duty fun _ a => match r with
      | .placement => a.sarajevoPlaces = true
      | .consent => a.sarajevoConsents = true }

/-- Witness: a citizen of 80 who lives in Zenica, has no family and needs constant care. A home in Sarajevo has free places and only one resident from
outside the canton among 100. The body for social protection in Zenica has asked the Sarajevo Centre for the placement. -/
def witness : Placement :=
  { needsPlacement := true, residesInFederation := true, residesInCanton := false, returneeOf1992 := false, privateContract := false,
    requestFiled := true, barredByArt7 := false }

/-- The federal law has the centre in Zenica decide on the placement, because the person has residence there; the cantonal law has the Centre of Kanton
Sarajevo decide on it, because the home is in that canton and the person comes from another. One decision cannot be both. -/
theorem conflict : GenuineConflict (homeCentreDecides true) (sarajevoCentreDecides .placement) := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e h
    cases List.mem_singleton.1 h
    simp [witness]
  · intro e h
    cases List.mem_singleton.1 h
    simp [witness]
  · intro a ⟨h1, h2⟩
    cases (h1.2 rfl).symm.trans h2

/-- Control: if the Sarajevo Centre only consents to the admission, the home centre places the person and nothing collides. -/
theorem no_collision_if_consent (sole : Bool) (s : Placement) :
    ¬ Collide (homeCentreDecides sole) (sarajevoCentreDecides .consent) s :=
  fun ⟨_, _, hc⟩ => hc ⟨true, false, true⟩ ⟨⟨rfl, fun _ => rfl⟩, rfl⟩

/-- Control: if both centres may decide on the placement, both do and nothing collides. -/
theorem no_collision_if_both_may_decide (r : Request) (s : Placement) :
    ¬ Collide (homeCentreDecides false) (sarajevoCentreDecides r) s :=
  fun ⟨_, _, hc⟩ => hc ⟨true, true, true⟩ ⟨⟨rfl, fun h => by cases h⟩, by cases r <;> rfl⟩

/-- Control: for a resident of Kanton Sarajevo the two laws name the same centre, and KZ čl. 58b does not apply. -/
theorem no_collision_for_residents (sole : Bool) (r : Request) (s : Placement) (h : s.residesInCanton = true) :
    ¬ Collide (homeCentreDecides sole) (sarajevoCentreDecides r) s :=
  fun ⟨_, hb, _⟩ => by cases h.symm.trans hb.1.2.1

end BihLaw.Findings.Bih2129
