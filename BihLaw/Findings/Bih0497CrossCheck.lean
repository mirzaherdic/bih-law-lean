import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0497, cross-check (MH-609)

Second formalization, written without reading `BihLaw.Findings.Bih0497` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23,
20/25):

* čl. 3 tač. 1: VAT is paid on supplies of services a taxpayer makes in BiH for consideration.
* čl. 15 st. 2 tač. 2: transport is supplied where it is performed; for international transport only the
  part in BiH is taxed.
* čl. 20 st. 1: the base is "oporezivi iznos naknade … koju obveznik primi ili treba da primi za … pružene
  usluge, … u koju nije uključen PDV, ako ovim zakonom nije drukčije propisano".
* čl. 20 st. 8: if the consideration is lower than the market value, the base is the market value.
  So under the law the base of a passenger transport service is the consideration, or the market value where
  that is higher. Neither paragraph sets a minimum per passenger-kilometre; no article of the law exempts
  domestic passenger transport (čl. 24 to 30 read).

**Bylaw.** Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05, 21/06,
60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26), čl. 22:

* st. 7: the base of "usluge prijevoza putnika izvršene vozilom za prijevoz putnika (autobus, minibus i
  drugo vozilo licencirano za prijevoz putnika)" is the part of the service's value proportional to the
  kilometres in BiH (for a trip wholly in BiH, the whole value).
* st. 8: "Porezna osnovica iz stava (7) ovog člana ne može biti niža od prosječne naknade koju čini prosječan
  iznos vrijednosti po putniku i po jednom kilometru od 0,10 konvertibilnih maraka pomnožen sa brojem putnika
  koji putuju i brojem kilometara koje vozilo prelazi preko teritorije BiH."

**The conduct.** The base the carrier declares, in fening. Amounts in fening, distances in whole km.
-/

namespace BihLaw.Findings.Bih0497CrossCheck

open BihLaw

/-- A passenger transport service by bus. -/
structure Situation where
  /-- a taxable supply of a service for consideration by a taxpayer (law čl. 3 tač. 1, čl. 20 st. 1) -/
  taxableSupply : Bool
  /-- passenger transport by a vehicle licensed for passenger transport (bylaw čl. 22 st. 7) -/
  passengerTransportByVehicle : Bool
  /-- the whole trip is in BiH (law čl. 15 st. 2 tač. 2; bylaw čl. 22 st. 7) -/
  wholeTripInBiH : Bool
  /-- one of the special bases of law čl. 20 st. 3 to 7 applies -/
  specialBase : Bool
  /-- the consideration for the trip, without VAT, in fening -/
  consideration : Nat
  /-- the market value of the trip, without VAT, in fening -/
  marketValue : Nat
  /-- passengers carried -/
  passengers : Nat
  /-- kilometres travelled in BiH -/
  kmInBiH : Nat
  deriving Repr, DecidableEq

/-- The declared base, in fening. -/
structure Conduct where
  base : Nat
  deriving Repr, DecidableEq

def zpdv (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- The base the law fixes (čl. 20 st. 1 with st. 8): the consideration, or the market value where the
consideration is lower. -/
def lawBase (s : Situation) : Nat := max s.consideration s.marketValue

/-- The bylaw's minimum (čl. 22 st. 8): 0,10 KM = 10 fening per passenger and kilometre in BiH. -/
def floorBase (s : Situation) : Nat := 10 * s.passengers * s.kmInBiH

/-- Law čl. 20 st. 1 and 8: the base is "oporezivi iznos naknade … koju obveznik primi ili treba da primi",
and "Ako je naknada … manja od tržišne vrijednosti …, osnovica je tržišna vrijednost". Conditions: a taxable
supply, none of the special bases. Compliant: the base is the consideration or, if higher, the market value. -/
def lawConsideration : Norm Situation Conduct :=
  { source := zpdv "čl. 20 st. 1",
    scope := fun s => s.taxableSupply = true ∧ s.specialBase = false,
    deontic := .duty fun s c => c.base = lawBase s }

/-- Bylaw čl. 22 st. 8 (with st. 7): the base of passenger transport by a licensed vehicle "ne može biti
niža od … 0,10 konvertibilnih maraka pomnožen sa brojem putnika … i brojem kilometara … preko teritorije
BiH". Conditions: a taxable supply, passenger transport by such a vehicle. Compliant: a base at least the
floor. -/
def bylawFloor : Norm Situation Conduct :=
  { source := pravilnik "čl. 22 st. 8",
    scope := fun s => s.taxableSupply = true ∧ s.passengerTransportByVehicle = true,
    deontic := .duty fun s c => floorBase s ≤ c.base }

/-- The witness: a carrier runs a chartered bus trip of 100 km within BiH with 50 passengers for 200 KM
without VAT (4 KM a passenger), which is also the market value of such a trip. The floor is 0,10 KM × 50 ×
100 = 500 KM. -/
def witness : Situation :=
  { taxableSupply := true, passengerTransportByVehicle := true, wholeTripInBiH := true,
    specialBase := false, consideration := 20000, marketValue := 20000, passengers := 50, kmInBiH := 100 }

theorem law_applies : lawConsideration.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem bylaw_applies : bylawFloor.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem clash : Deontic.Clash lawConsideration.deontic bylawFloor.deontic witness := by
  intro c ⟨h1, h2⟩
  simp only [lawBase, floorBase, witness] at h1 h2
  omega

/-- A 100 km bus trip in BiH with 50 passengers for 200 KM, its market value: the law makes 200 KM the base;
the bylaw requires at least 500 KM. No base is both. A bylaw against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict lawConsideration bylawFloor :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0497CrossCheck
