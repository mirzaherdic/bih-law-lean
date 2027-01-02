import BihLaw.Defeasible

/-!
# BIH-3046: which ministry of the interior inspects a fuel or gas trader's small store, FBiH Zakon o zaštiti od požara i vatrogastvu: the federal one (čl. 151 st. 1 tač. 9) or the cantonal one (čl. 151 st. 2 tač. 3, 4)

Formalized in MH-2118. Službene novine Federacije BiH 64/09, 77/25 (77/25 replaced only čl. 112 and 114).

**The text.**
* čl. 150 st. 1: the ministries of the interior inspect the fire protection measures, 'osim u pitanjima koja su u čl. 145. i 148. ovog zakona, stavljena u nadležnost inspekcije Federalne, odnosno kantonalne uprave civilne zaštite'.
* čl. 151 st. 1: the federal ministry inspects 'u sljedećim oblastima: … 5) skladištima zapaljivih tečnosti kapaciteta iznad 1000 m³; … 7) skladištima zapaljivih gasova u bocama kapaciteta iznad 5000 kg; … 9) pravnim licima koja
  se bave prometom eksplozivnih materija, zapaljivih tečnosti i gasova …'.
* čl. 2 tač. 29: 'Promet zapaljivih, eksplozivnih i drugih opasnih materija … podrazumijeva nabavku, distribuciju, smještaj, prodaju i upotrebu u skladištima, priručnim skladištima i prodavnicama'.
* čl. 151 st. 2: the cantonal ministries inspect '3) u skladištima zapaljivih tečnosti kapaciteta do 1000 m³; 4) u skladištima zapaljivih gasova u bocama kapaciteta do 5000 kg'.
* čl. 151 st. 3: the work 'iz nadležnosti Federalnog ministarstva' is done by federal inspectors, that 'iz nadležnosti kantonalnih' by cantonal ones. čl. 155 st. 1, 2 and 156 st. 1: measures are ordered by a decision; the appeal goes to
  the federal minister from a federal inspector, to the federal inspection from a cantonal one.

**Modelling choices.**
* Situation: a fire protection measure to be ordered (čl. 152, 154) at a place. Conduct: which inspectorate decides on it at first instance.
* **Are the competences exclusive?** For the visit, no words say so: two inspectors can look at one store, and nothing collides (`no_collision_if_both_may`). For the decision, they are read as exclusive here. The FBiH Zakon o upravnom
  postupku (2/98, 48/99, 61/22), by which inspections proceed, gives a matter to one body: 'Nijedan organ ne može preuzeti određenu upravnu stvar iz nadležnosti drugog organa i sam je riješiti' (čl. 20 st. 1); where two claim 'istu
  upravnu stvar', the decision of the one without competence is annulled (čl. 34 st. 1, 2). It lets the first to begin keep the case only for local competence (čl. 22 st. 1). čl. 151 itself divides stores at one figure, 'iznad' and
  'do', and sends the appeals to two bodies. This is an inference, not a clause: čl. 20 and 34 protect one competence against a body that has none, and do not say that a law cannot give it to two.
* **Priority.** One act, no clause. St. 1 tač. 9 goes by the person's business, st. 2 by the size of the store: the conditions cross.
-/

namespace BihLaw.Findings.Bih3046

/-- What the place is. -/
inductive Place where
  /-- a store of flammable liquids, capacity in m³ -/
  | liquidStore (cubicMetres : Nat)
  /-- a store of flammable gas in bottles, capacity in kg -/
  | bottledGasStore (kilograms : Nat)
  /-- a place that is no store: a shop, an office, a vehicle yard -/
  | other
  deriving DecidableEq, Repr

structure Matter where
  place : Place
  /-- the holder is a legal person that deals in explosives, flammable liquids or gases: čl. 151 st. 1 tač. 9 -/
  traderLegalPerson : Bool
  /-- the question belongs to the civil protection inspectorates: čl. 145, 148, left out by čl. 150 st. 1 -/
  civilProtectionQuestion : Bool
  deriving DecidableEq, Repr

/-- Which inspectorate decides on the measure at first instance. -/
structure Decides where
  federal : Bool
  cantonal : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti od požara i vatrogastvu", gazette := "Službene novine Federacije BiH 64/09, 77/25", article }

/-- A store within the cantonal limits: 'do 1000 m³', 'do 5000 kg'. -/
def SmallStore : Place → Prop
  | .liquidStore v => v ≤ 1000
  | .bottledGasStore m => m ≤ 5000
  | .other => False

/-- čl. 151 st. 1 tač. 9 with čl. 2 tač. 29 and čl. 150 st. 1 (quoted above). Conditions: a legal person that deals in the named goods, wherever it keeps or sells them (the definition names stores, small stores and shops); not a question
of the civil protection inspectorates. Compliant: the federal ministry decides, and it alone. -/
def federalMinistry : Norm Matter Decides :=
  { source := src "čl. 151 st. 1 tač. 9, st. 3; čl. 2 st. 1 tač. 29"
    scope := fun s => s.traderLegalPerson = true ∧ s.civilProtectionQuestion = false
    deontic := .duty fun _ c => c.federal = true ∧ c.cantonal = false }

/-- čl. 151 st. 2 tač. 3 and 4 with čl. 150 st. 1 (quoted above). Conditions: a store up to the limit, whoever holds it; not a question of the civil protection inspectorates. Compliant: the cantonal ministry decides, and it alone. -/
def cantonalMinistry : Norm Matter Decides :=
  { source := src "čl. 151 st. 2 tač. 3, 4, st. 3"
    scope := fun s => SmallStore s.place ∧ s.civilProtectionQuestion = false
    deontic := .duty fun _ c => c.cantonal = true ∧ c.federal = false }

theorem clash (s : Matter) : Deontic.Clash federalMinistry.deontic cantonalMinistry.deontic s := by
  rintro ⟨f, k⟩ ⟨⟨h₁, _⟩, _, h₂⟩
  exact Bool.noConfusion (h₁.symm.trans h₂)

/-- A company that sells gas in bottles keeps them in a store of 2,000 kg; its wiring is to be repaired (čl. 152 st. 1 tač. 2). -/
def witness : Matter := { place := .bottledGasStore 2000, traderLegalPerson := true, civilProtectionQuestion := false }

theorem small : SmallStore (.bottledGasStore 2000) := by unfold SmallStore; decide

/-- The witness in words: the company deals in flammable gas, and dealing includes keeping it in stores (čl. 2 tač. 29), so the federal inspector decides; its store holds less than 5,000 kg, so the cantonal one does. One act, no clause,
conditions that cross: the conflict is genuine if the decision belongs to one body alone. -/
theorem conflict : GenuineConflict federalMinistry cantonalMinistry :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨small, rfl⟩, clash _⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with place := .other }) ⟨rfl, rfl⟩ (fun h => h.1))
      (not_moreSpecific_of (t := { witness with traderLegalPerson := false }) ⟨small, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same for liquids: a fuel trader's store of 1,000 m³, the limit itself. -/
theorem conflict_liquids : ∃ s, s.place = .liquidStore 1000 ∧ Collide federalMinistry cantonalMinistry s :=
  ⟨{ witness with place := .liquidStore 1000 }, rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨Nat.le_refl _, rfl⟩, clash _⟩

/-! ## Controls: the readings not taken -/

/-- The two provisions if each only orders its ministry to inspect and does not shut the other out. -/
def federalMay : Norm Matter Decides := { federalMinistry with deontic := .duty fun _ c => c.federal = true }
def cantonalMay : Norm Matter Decides := { cantonalMinistry with deontic := .duty fun _ c => c.cantonal = true }

/-- Then both act and nothing collides. -/
theorem no_collision_if_both_may (s : Matter) : ¬ Collide federalMay cantonalMay s :=
  fun h => h.2.2 ⟨true, true⟩ ⟨rfl, rfl⟩

/-- St. 1 tač. 9 if it meant the trader's business outside its stores, because st. 1 tač. 5 to 7 and st. 2 tač. 3 and 4 divide the stores by size. -/
def federalOutsideStores : Norm Matter Decides :=
  { federalMinistry with scope := fun s => s.place = .other ∧ s.traderLegalPerson = true ∧ s.civilProtectionQuestion = false }

/-- Then nothing collides. For it: with tač. 9 reaching stores, the limits of size would no longer matter for traders. Against it: the law's own definition of 'promet' names keeping the goods in stores. -/
theorem no_collision_if_stores_apart (s : Matter) : ¬ Collide federalOutsideStores cantonalMinistry s := by
  rintro ⟨⟨⟨h, _⟩, _⟩, ⟨⟨h', _⟩, _⟩, _⟩
  rw [h] at h'
  exact h'

/-- Compared for traders alone, the small store is the narrower case, and the cantonal rule would prevail. Not taken: st. 2 covers the stores of all holders, so compared whole neither is narrower. -/
theorem settled_if_compared_for_traders :
    Settled { cantonalMinistry with scope := fun s => s.traderLegalPerson = true ∧ cantonalMinistry.scope s } federalMinistry :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.2⟩, { witness with place := .other }, ⟨rfl, rfl⟩, fun h => h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3046
