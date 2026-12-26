import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3221: heating oil in the registered store of a petrol station: may be sold at the station (Zakon o akcizama u BiH čl. 33 st. 1) vs must be delivered by tanker to the buyer's address (čl. 33 st. 4)

Bosnia and Herzegovina: Zakon o akcizama u Bosni i Hercegovini (Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22; the
Parliamentary Assembly's unofficial consolidation of August 2022). Formalized in MH-2211.

The texts.
* Čl. 33 st. 1: 'Promet lož-ulja (ekstra lako i lako specijalno EL i LS) može se vršiti na benzinskim pumpama, u za to
  posebno predviđenom skladištu izdvojenom od mjesta predviđenog za snabdijevanje pogonskim gorivom motornih vozila i vozila
  na motorni pogon, ili iz samostalnih posebnih skladišta ili direktnom isporukom potrošaču.' St. 2: 'Skladišta iz stava (1)
  ovog člana moraju biti registrirana kod UIO.'
* Čl. 33 st. 4: 'Držalac skladišta za prodaju lož-ulja iz stava (1) ovog člana dužan je lož-ulje dostavljati autocisternama
  na adresu kupca, te o svim isporukama voditi urednu evidenciju.' Čl. 41 st. 1 tač. e fines trade contrary to čl. 33.
* Pravilnik o primjeni Zakona o akcizama čl. 55 st. 2 counts a petrol station 'kao maloprodajni objekat u kojem se promet na
  malo ulja za loženje EL i LS obavlja preko verifikovanih uređaja za istakanje' as a store in the sense of čl. 33, and čl. 57
  separates sale there (st. 4) from sale 'dostavom na adresu kupca' (st. 1). A bylaw cannot change the law's words; it is
  cited for the readings only.

Readings the proof rests on. The text leaves three points open; each control shows what the other answer gives.
* **What st. 1 allows at a station (`StationReading`).** `handOver`: sale on the spot. 'na benzinskim pumpama' stands beside
  'direktnom isporukom potrošaču' as another way of trading, and the rulebook reads it so. `placeOnly`: only that the oil is
  kept and sold from there, however it reaches the buyer; then nothing collides (`no_collision_if_place_only`).
* **What st. 4 asks (`TankerReading`).** `always`: the keeper delivers, by tanker. `ifDelivered`: when it delivers, it uses a
  tanker; then nothing collides (`no_collision_if_only_when_delivered`). The words are 'dužan je lož-ulje dostavljati', with
  no 'ako'.
* **Which stores st. 4 means.** 'skladišta … iz stava (1)' names no limit, st. 1 calls the station's place 'skladište' and st. 2
  registers 'Skladišta iz stava (1)', the station's included.
* **Comparing the conditions.** St. 1 and st. 4 both cover several channels, which are different facts. Compared one by one on both
  sides (`docs/method/conflicts.md`, 'Which conditions to compare for specialis'), the station's store has the same conditions in
  both and nothing orders them (`conflict`). Two mixed comparisons would settle the pair, in opposite ways: the station case
  of st. 1 against the whole st. 4 (`settled_for_station_if_st4_whole`), and the whole st. 1, direct supply without a store
  included, against the whole st. 4 (`settled_for_tanker_if_both_whole`).
-/

namespace BihLaw.Findings.Bih3221

/-- The channels of čl. 33 st. 1. -/
inductive Channel where
  /-- The separate store of a petrol station. -/
  | stationStore
  /-- An independent special store. -/
  | independentStore
  /-- Direct supply to the consumer, without a store. -/
  | direct
  deriving Repr, DecidableEq

/-- A sale of extra light or light special heating oil (EL, LS). -/
structure Sale where
  channel : Channel
  /-- The store meets st. 1 and 2: apart from the motor fuel pumps where it is a station's, and registered. -/
  storeInOrder : Bool
  deriving Repr

/-- How the oil reaches the buyer. -/
inductive Handing where
  /-- Handed over at the station or store. -/
  | onTheSpot
  /-- By tanker to the buyer's address. -/
  | tankerToAddress
  /-- To the buyer's address in some other way. -/
  | otherDelivery
  deriving Repr, DecidableEq

/-- What 'promet … na benzinskim pumpama' allows. -/
inductive StationReading where
  | handOver
  | placeOnly
  deriving Repr, DecidableEq

/-- What 'dužan je lož-ulje dostavljati autocisternama' asks. -/
inductive TankerReading where
  | always
  | ifDelivered
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22", article }

/-- What st. 1 allows in each channel: sale on the spot at a station (on `handOver`), a tanker everywhere. -/
def allowedBySt1 (r : StationReading) (s : Sale) (c : Handing) : Prop :=
  c = .tankerToAddress ∨ (r = .handOver ∧ s.channel = .stationStore ∧ c = .onTheSpot)

/-- What st. 4 asks. -/
def askedBySt4 : TankerReading → Handing → Prop
  | .always, c => c = .tankerToAddress
  | .ifDelivered, c => c ≠ .otherDelivery

/-- Čl. 33 st. 1, the station: "Promet lož-ulja (ekstra lako i lako specijalno EL i LS) može se vršiti na benzinskim
pumpama, u za to posebno predviđenom skladištu izdvojenom od mjesta predviđenog za snabdijevanje pogonskim gorivom motornih
vozila …"; st. 2: the store is registered. Conditions: EL or LS oil (the situation type), a station's store in order. -/
def saleAtStation (r : StationReading) : Norm Sale Handing :=
  { source := src "čl. 33 st. 1"
    scope := fun s => s.channel = .stationStore ∧ s.storeInOrder = true
    deontic := .permission (allowedBySt1 r) }

/-- Čl. 33 st. 4 for the station's store: "Držalac skladišta za prodaju lož-ulja iz stava (1) ovog člana dužan je lož-ulje
dostavljati autocisternama na adresu kupca, …". Conditions: the keeper sells from a station's store of st. 1, in order. -/
def deliverByTanker (t : TankerReading) : Norm Sale Handing :=
  { source := src "čl. 33 st. 4"
    scope := fun s => s.channel = .stationStore ∧ s.storeInOrder = true
    deontic := .duty fun _ c => askedBySt4 t c }

/-- A sale from a petrol station's registered store. -/
def witness : Sale := { channel := .stationStore, storeInOrder := true }

theorem collide : Collide (saleAtStation .handOver) (deliverByTanker .always) witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨.onTheSpot, Or.inr ⟨rfl, rfl, rfl⟩, fun h => Handing.noConfusion h⟩⟩

/-- The witness in words: a petrol station keeps extra light heating oil in a separate store registered with the Authority. A
buyer comes with two canisters and is served there. Čl. 33 st. 1 allows trade in heating oil at petrol stations from such a
store, so the sale is allowed. Čl. 33 st. 4 obliges the keeper of a store of st. 1 to deliver the oil by tanker to the
buyer's address, so handing it over at the station breaks it (and čl. 41 st. 1 tač. e fines trade contrary to čl. 33). One
act, the same conditions, no clause on priority: nothing decides. -/
theorem conflict : GenuineConflict (saleAtStation .handOver) (deliverByTanker .always) :=
  ⟨witness, collide, unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    (fun _ h => h)⟩

/-- The reading not taken: if st. 4 only says how oil is delivered when it is delivered, nothing collides. -/
theorem no_collision_if_only_when_delivered (r : StationReading) (s : Sale) :
    ¬ Collide (saleAtStation r) (deliverByTanker .ifDelivered) s := by
  intro ⟨_, _, c, hc, hn⟩
  apply hn
  show c ≠ .otherDelivery
  rcases hc with h | ⟨_, _, h⟩ <;> rw [h] <;> intro e <;> cases e

/-- The reading not taken: if st. 1 only says where the oil is kept and sold from, nothing collides. -/
theorem no_collision_if_place_only (t : TankerReading) (s : Sale) :
    ¬ Collide (saleAtStation .placeOnly) (deliverByTanker t) s := by
  intro ⟨_, _, c, hc, hn⟩
  apply hn
  rcases hc with h | ⟨h, _, _⟩
  · subst h
    cases t with
    | always => rfl
    | ifDelivered => intro e; cases e
  · cases h

/-- St. 4 as one rule for every store of st. 1. -/
def deliverByTankerWhole : Norm Sale Handing :=
  { deliverByTanker .always with scope := fun s => s.channel ≠ .direct ∧ s.storeInOrder = true }

/-- St. 1 as one rule for every channel. -/
def saleWhole : Norm Sale Handing :=
  { saleAtStation .handOver with scope := fun s => s.channel ≠ .direct → s.storeInOrder = true }

/-- The station case of st. 1 against st. 4 taken whole: the station's sale would be the special rule and prevail. -/
theorem settled_for_station_if_st4_whole : Settled (saleAtStation .handOver) deliverByTankerWhole := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ⟨.independentStore, true⟩, ⟨?_, rfl⟩, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨h, ho⟩
    refine ⟨?_, ho⟩
    rw [h]
    intro e; cases e
  · intro e; cases e
  · intro ⟨h, _⟩; cases h

/-- Both paragraphs taken whole: st. 4 would be the special rule (stores only) and prevail. -/
theorem settled_for_tanker_if_both_whole : Settled deliverByTankerWhole saleWhole := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ⟨.direct, false⟩, ?_, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨_, ho⟩ _
    exact ho
  · intro h; exact absurd rfl h
  · intro ⟨h, _⟩; exact h rfl

end BihLaw.Findings.Bih3221
