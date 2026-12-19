import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0497: a bus carrier whose fares, at market value, come to less than 0,10 KM per passenger-kilometre in BiH: the base is the consideration (Zakon o porezu na dodatu vrijednost čl. 20 st. 1, 5 and 8) vs at least 0,10 KM × passengers × kilometres (Pravilnik o primjeni Zakona o PDV čl. 22 st. 7 and 8)

Bosnia and Herzegovina: Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23,
80/23, 20/25; the Parliamentary Assembly's consolidation) and the Indirect Taxation Authority Governing Board's
Pravilnik o primjeni Zakona o porezu na dodatu vrijednost (Službeni glasnik BiH 93/05 and thirteen amending rulebooks to
45/26), adopted under čl. 70 of the law. Formalized in MH-604.

Dates. Rulebook čl. 22 st. 7 and 8 and čl. 78a were inserted by 47/22 (čl. 2 and čl. 8 of the Pravilnik o izmjenama i
dopunama, Službeni glasnik BiH 47/22; the edit list
`scripts/corpus/amendments/state-pravilnik-o-primjeni-zakona-o-porezu-na-dodatu-vrijednost.json`); 87/22, 62/23, 25/25
and 45/26 did not change them (25/25 replaced st. 2 and added st. 9). The witnesses are in 2026, when both govern.

The texts.
* Law čl. 20 st. 1: the base is 'oporezivi iznos naknade … koju obveznik primi ili treba da primi za … pružene usluge,
  …, u koju nije uključen PDV, ako ovim zakonom nije drukčije propisano.' St. 5: for a taxpayer with no business
  established in BiH the base is the consideration the recipient paid or will pay. St. 8: where the consideration is
  below market value, the base is the market value. Čl. 15 st. 2 tač. 2: in international transport the law applies
  only to the part of the transport carried out in BiH. St. 16 lets the Authority set norms only for goods taken for
  private use; čl. 70 st. 2: 'UIO donosi propise za provođenje ovog zakona, …'. The law sets no minimum base.
* Rulebook čl. 22 st. 7: 'Poreznu osnovicu za usluge prijevoza putnika izvršene vozilom za prijevoz putnika (autobus,
  minibus i drugo vozilo licencirano za prijevoz putnika) čini onaj dio od ukupne vrijednost usluge koji se srazmjerno
  broju kilometara koje vozilo prelazi preko teritorije BiH oporezuje u BiH.' St. 8: 'Porezna osnovica iz stava (7)
  ovog člana ne može biti niža od prosječne naknade koju čini prosječan iznos vrijednosti po putniku i po jednom
  kilometru od 0,10 konvertibilnih maraka pomnožen sa brojem putnika koji putuju i brojem kilometara koje vozilo prelazi
  preko teritorije BiH.'
* Rulebook čl. 78a st. 1: a foreign passenger carrier is anyone carrying passengers in BiH without a seat or domicile in
  BiH; st. 7: for a foreign carrier without a tax proxy the customs office makes the final VAT calculation 'na osnovicu
  utvrđenu na način iz člana 22. stav (7) i (8)'.

Readings the proof rests on.
* **Who st. 7–8 reach (`Reading`).** St. 7 and 8 name no carrier: any passenger transport by a licensed passenger
  vehicle, and for a line wholly within BiH the share of st. 7 is the whole value (`Reading.asWritten`). Čl. 78a st. 7
  applies them to foreign carriers without a proxy; it does not say they reach only those, and they stand in čl. 22,
  the general article on the base. On the narrower reading that 47/22 wrote them only for foreign carriers
  (`Reading.foreignOnly`), a domestic carrier is outside them, but a foreign carrier's base under law čl. 20 st. 5 is
  still the consideration, so the conflict holds there too (`conflict_on_foreignOnly`). The finding does not depend on
  the reading, only its reach does.
* The consideration is at market value (rulebook čl. 22 st. 4: the fares any passenger pays under fair competition), so
  law čl. 20 st. 8 does not raise the base; and the floor is no market value: st. 8 calls it an 'average consideration'
  fixed at 0,10 KM whatever the market. Law čl. 20 st. 1 and 5 then fix the base at the consideration for the BiH part
  (st. 7's kilometre share, which the module takes as given: the conflict is with the floor, not with the share).
* Kind: two duties fixing one base: `duty_conflict`, as recorded.

Modelling choices.
* Situation: one trip of a licensed passenger vehicle, its taxable supply in BiH; whether the carrier is foreign (no
  seat or domicile in BiH, čl. 78a st. 1); the passengers carried and the kilometres the vehicle covers in BiH; the
  consideration for the BiH part and its market value, in fening, without VAT. Conduct: the base reported, in fening.
* 0,10 KM is 10 fening, so the floor is `10 * passengers * kmInBiH` fening, exactly.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0497

/-- Whom rulebook čl. 22 st. 7–8 reach. -/
inductive Reading where
  /-- Every carrier of passengers by a licensed passenger vehicle, as the paragraphs are written. -/
  | asWritten
  /-- Only foreign carriers (čl. 78a). -/
  | foreignOnly
  deriving Repr, DecidableEq

/-- One trip of a licensed passenger vehicle (bus, minibus …). -/
structure Trip where
  /-- Passenger transport by a vehicle licensed for passengers, a taxable supply of services in BiH (law čl. 3 tač. 1,
  čl. 15 st. 2 tač. 2; rulebook čl. 22 st. 7). -/
  taxablePassengerTransport : Bool
  /-- The carrier has no seat or domicile in BiH (rulebook čl. 78a st. 1; law čl. 20 st. 5). -/
  foreignCarrier : Bool
  /-- Passengers carried. -/
  passengers : Nat
  /-- Kilometres the vehicle covers in BiH. -/
  kmInBiH : Nat
  /-- The consideration for the part of the transport in BiH, without VAT, in fening. -/
  consideration : Nat
  /-- Its market value, without VAT, in fening (rulebook čl. 22 st. 4). -/
  marketValue : Nat
  deriving Repr

/-- The carrier's (or its proxy's, or the customs office's) VAT calculation for the trip. -/
structure Calculation where
  /-- The base, in fening. -/
  base : Nat
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 93/05, 21/06, 60/06, 6/07, 100/07, 35/08, 65/10, 85/17, 44/20, 47/22, 87/22, 62/23, 25/25, 45/26",
    article }

/-- The floor of rulebook čl. 22 st. 8 in fening: 0,10 KM per passenger and kilometre in BiH. -/
def floor (s : Trip) : Nat := 10 * s.passengers * s.kmInBiH

/-- Law čl. 20 st. 1: "Poreska osnovica … prometa dobara i usluga jeste oporezivi iznos naknade (u novcu, stvarima ili
uslugama) koju obveznik primi ili treba da primi za isporučena dobra ili pružene usluge, …, u koju nije uključen PDV,
ako ovim zakonom nije drukčije propisano."; st. 5 (no business established in BiH): "Osnovicu … čini naknada koju je
primalac dobara ili usluga platio ili će platiti …"; st. 8 raises the base only where the consideration is below
market value.

Conditions encoded: a taxable passenger transport whose consideration is not below market value. Compliant: the base
is the consideration. -/
def considerationBase : Norm Trip Calculation :=
  { source := lawSrc "čl. 20 st. 1, 5 i 8"
    scope := fun s => s.taxablePassengerTransport = true ∧ s.marketValue ≤ s.consideration
    deontic := .duty fun s c => c.base = s.consideration }

/-- On `Reading.foreignOnly`, a carrier with a seat or domicile in BiH is outside st. 7–8. -/
def domesticOutside (r : Reading) : Exception Trip :=
  { source := rulebookSrc "čl. 22 st. 7 i 8 with čl. 78a (read as reaching foreign carriers only)",
    holds := fun s => r = .foreignOnly ∧ s.foreignCarrier = false }

/-- Rulebook čl. 22 st. 8 (with st. 7): "Porezna osnovica iz stava (7) ovog člana ne može biti niža od prosječne naknade
koju čini prosječan iznos vrijednosti po putniku i po jednom kilometru od 0,10 konvertibilnih maraka pomnožen sa brojem
putnika koji putuju i brojem kilometara koje vozilo prelazi preko teritorije BiH."

Conditions encoded: a taxable passenger transport by a licensed passenger vehicle. Compliant: the base is at least
0,10 KM × passengers × kilometres in BiH. Exception: on `Reading.foreignOnly`, a domestic carrier. -/
def minimumBase (r : Reading) : Norm Trip Calculation :=
  { source := rulebookSrc "čl. 22 st. 7 i 8"
    scope := fun s => s.taxablePassengerTransport = true
    exceptions := [domesticOutside r]
    deontic := .duty fun s c => floor s ≤ c.base }

theorem clash (r : Reading) (s : Trip) (h : s.consideration < floor s) :
    Deontic.Clash considerationBase.deontic (minimumBase r).deontic s := by
  intro c ⟨h₁, h₂⟩
  have : c.base = s.consideration := h₁
  have : floor s ≤ c.base := h₂
  omega

theorem minimumBase_applies {r : Reading} {s : Trip} (ht : s.taxablePassengerTransport = true)
    (hr : r = .asWritten ∨ s.foreignCarrier = true) : (minimumBase r).applies s := by
  refine ⟨ht, ?_⟩
  intro e he
  simp only [minimumBase, List.mem_singleton] at he
  subst he
  intro ⟨hf, hd⟩
  rcases hr with hr | hr
  · rw [hr] at hf
    exact Reading.noConfusion hf
  · rw [hr] at hd
    exact Bool.noConfusion hd

/-- Every trip at market value whose consideration is below the floor collides, on `Reading.asWritten`. -/
theorem collide_iff (s : Trip) (ht : s.taxablePassengerTransport = true) (hm : s.marketValue ≤ s.consideration) :
    Collide considerationBase (minimumBase .asWritten) s ↔ s.consideration < floor s := by
  constructor
  · intro ⟨_, _, hc⟩
    refine Nat.lt_of_not_le fun hle => hc ⟨s.consideration⟩ ⟨rfl, hle⟩
  · intro h
    exact ⟨Norm.applies_of_no_exceptions rfl ⟨ht, hm⟩, minimumBase_applies ht (.inl rfl), clash _ s h⟩

/-- Witness: a domestic carrier's suburban line wholly in BiH, 100 km, 40 passengers, fares at market value totalling
280,00 KM (0,07 KM per passenger-kilometre); the floor is 400,00 KM. -/
def witness : Trip :=
  { taxablePassengerTransport := true, foreignCarrier := false, passengers := 40, kmInBiH := 100,
    consideration := 28000, marketValue := 28000 }

theorem collide : Collide considerationBase (minimumBase .asWritten) witness :=
  (collide_iff witness rfl (by decide)).mpr (by decide)

/-- The witness in words: in 2026 a VAT-registered bus company seated in Tuzla runs a scheduled line of 100 km wholly in
BiH; on one trip it carries 40 passengers, most of them on monthly student and pensioner passes, and the fares for the
trip, at the prices every passenger pays under the approved timetable and fare list, come to 280,00 KM without VAT.
Law čl. 20 st. 1 (st. 8 does not apply: the fares are the market value): the base is 280,00 KM. Rulebook čl. 22 st. 7
and 8: the base for passenger transport by bus may not be lower than 0,10 KM × 40 × 100 = 400,00 KM. The carrier must
report one base. The rulebook is a bylaw of the law and neither yields, so no reconciling rule decides (*lex superior*
names the law). -/
theorem conflict : GenuineConflict considerationBase (minimumBase .asWritten) :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- A foreign carrier without business in BiH: a line from Zagreb to Sarajevo, 120 km of it in BiH, 40 passengers, the
fares for the BiH part 336,00 KM (0,07 KM per passenger-kilometre); the floor is 480,00 KM. -/
def foreignWitness : Trip :=
  { taxablePassengerTransport := true, foreignCarrier := true, passengers := 40, kmInBiH := 120,
    consideration := 33600, marketValue := 33600 }

/-- On `Reading.foreignOnly` the conflict holds too: a foreign carrier's base is its consideration under law čl. 20
st. 5, and the floor still applies to it. -/
theorem conflict_on_foreignOnly : GenuineConflict considerationBase (minimumBase .foreignOnly) :=
  ⟨foreignWitness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, minimumBase_applies rfl (.inr rfl),
      clash _ foreignWitness (by decide)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: fares of at least 0,10 KM per passenger-kilometre meet both. -/
theorem no_collision_at_or_above_floor (r : Reading) (s : Trip) (h : floor s ≤ s.consideration) :
    ¬ Collide considerationBase (minimumBase r) s := by
  intro ⟨_, _, hc⟩
  exact hc ⟨s.consideration⟩ ⟨rfl, h⟩

/-- Control: on `Reading.foreignOnly` a domestic carrier is outside the floor. -/
theorem no_collision_domestic_on_foreignOnly (s : Trip) (h : s.foreignCarrier = false) :
    ¬ Collide considerationBase (minimumBase .foreignOnly) s := by
  intro ⟨_, ⟨_, hall⟩, _⟩
  exact hall (domesticOutside .foreignOnly) (List.mem_singleton.mpr rfl) ⟨rfl, h⟩

end BihLaw.Findings.Bih0497
