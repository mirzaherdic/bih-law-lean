import BihLaw.Defeasible

/-!
# BIH-3221, cross-check (MH-2404)

Independent second formalization, written from the claim and the articles only.
Heating oil from the registered store of a petrol station: čl. 33 st. 1 of the excise law lets it be
sold at the station, st. 4 has the holder of the store deliver it by tanker to the buyer's address.
-/

namespace BihLaw.Findings.Bih3221CrossCheck

/-- The ways of trade čl. 33 st. 1 names. -/
inductive Way where
  /-- 'na benzinskim pumpama, u za to posebno predviđenom skladištu' -/
  | stationStore
  /-- 'iz samostalnih posebnih skladišta' -/
  | separateStore
  /-- 'direktnom isporukom potrošaču' -/
  | directDelivery
  deriving DecidableEq, Repr

/-- A sale of heating oil. -/
structure Sale where
  way : Way
  /-- the oil is 'ekstra lako i lako specijalno EL i LS' -/
  elOrLs : Bool
  /-- a station's store stands apart from the place where vehicles are filled -/
  apartFromMotorFuel : Bool
  /-- the store is registered with the UIO (čl. 33 st. 2) -/
  registered : Bool
  /-- the seller is the store's holder ('držalac skladišta') -/
  sellerHoldsStore : Bool
  deriving DecidableEq, Repr

/-- How the oil reaches the buyer. -/
inductive Handover where
  | atTheStore
  | tankerToBuyersAddress
  deriving DecidableEq, Repr

/-- A store 'iz stava (1)': at a station and apart from the motor fuel, or a separate one. -/
def storeOfSt1 (s : Sale) : Prop :=
  (s.way = .stationStore ∧ s.apartFromMotorFuel = true) ∨ s.way = .separateStore

def src (article : String) : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o akcizama u Bosni i Hercegovini"
  gazette := "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22"
  article := article

/-- Čl. 33 st. 1: "Promet lož-ulja (ekstra lako i lako specijalno EL i LS) može se vršiti na benzinskim
pumpama, u za to posebno predviđenom skladištu izdvojenom od mjesta predviđenog za snabdijevanje
pogonskim gorivom motornih vozila i vozila na motorni pogon, ili iz samostalnih posebnih skladišta ili
direktnom isporukom potrošaču." St. 2: "Skladišta iz stava (1) ovog člana moraju biti registrirana kod
UIO." The norm is the permission to trade from a store. Since 'direktna isporuka potrošaču' is a way of
its own beside the stores ('ili'), trade from a store includes handing the oil over there. -/
def sellAtStore : Norm Sale Handover where
  source := src "čl. 33 st. 1"
  scope s := s.elOrLs = true ∧ storeOfSt1 s ∧ s.registered = true ∧ s.sellerHoldsStore = true
  deontic := .permission fun _ _ => True

/-- Čl. 33 st. 4: "Držalac skladišta za prodaju lož-ulja iz stava (1) ovog člana dužan je lož-ulje
dostavljati autocisternama na adresu kupca, te o svim isporukama voditi urednu evidenciju." The words
'skladišta … iz stava (1)' take in the station's store as well as the separate one; no exception. -/
def deliverByTanker : Norm Sale Handover where
  source := src "čl. 33 st. 4"
  scope s := s.elOrLs = true ∧ storeOfSt1 s ∧ s.registered = true ∧ s.sellerHoldsStore = true
  deontic := .duty fun _ c => c = .tankerToBuyersAddress

def witness : Sale where
  way := .stationStore
  elOrLs := true
  apartFromMotorFuel := true
  registered := true
  sellerHoldsStore := true

/-- Witness: a petrol station keeps extra light heating oil in a registered store apart from its motor
fuel pumps, and a buyer takes the oil there. St. 1 names this place of trade; st. 4 has the same holder
bring the oil to the buyer's address by tanker. Both paragraphs speak of the same stores, so neither is
narrower, they stand in one act, and neither has a clause on priority. -/
theorem conflict : GenuineConflict sellAtStore deliverByTanker := by
  refine ⟨witness, ⟨⟨by simp [sellAtStore, storeOfSt1, witness], by simp [sellAtStore]⟩,
    ⟨by simp [deliverByTanker, storeOfSt1, witness], by simp [deliverByTanker]⟩, ?_⟩, ?_⟩
  · exact ⟨.atTheStore, trivial, by simp⟩
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h)
      (fun _ h => h) (fun _ h => h)

/-- Only the station's store, both paragraphs read for it alone. -/
def onlyStation (n : Norm Sale Handover) : Norm Sale Handover :=
  { n with scope := fun s => n.scope s ∧ s.way = .stationStore }

/-- Control: comparing the two paragraphs for the station's store alone gives the same result. -/
theorem conflict_station_alone :
    GenuineConflict (onlyStation sellAtStore) (onlyStation deliverByTanker) := by
  refine ⟨witness, ⟨⟨by simp [onlyStation, sellAtStore, storeOfSt1, witness],
      by simp [onlyStation, sellAtStore]⟩,
    ⟨by simp [onlyStation, deliverByTanker, storeOfSt1, witness],
      by simp [onlyStation, deliverByTanker]⟩, ?_⟩, ?_⟩
  · exact ⟨.atTheStore, trivial, by simp⟩
  · exact unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h)
      (fun _ h => h) (fun _ h => h)

/-- Control, the reading not taken: the permission cut down to the station's store and set against the
duty for all stores would be the special rule and prevail. It divides the stores on one side only,
although st. 4 takes them over from st. 1 by name. -/
theorem settled_if_divided_on_one_side : Settled (onlyStation sellAtStore) deliverByTanker := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, ?_⟩ (fun _ h => h)
    (fun _ h => h) (fun _ h => h)
  exact ⟨{ witness with way := .separateStore }, by simp [deliverByTanker, storeOfSt1, witness],
    by simp [onlyStation]⟩

end BihLaw.Findings.Bih3221CrossCheck
