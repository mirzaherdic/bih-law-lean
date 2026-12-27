import BihLaw.Defeasible

/-!
# BIH-3559: two lower limits of mitigation, three months and thirty days, for the same lowest punishment of one year

State Krivični zakon, čl. 50 st. 1: 'Kad postoje uvjeti za ublažavanje kazne iz člana 49. (Ublažavanje kazne) ovog zakona, sud će ublažiti kaznu u ovim granicama:'

* tač. d: 'ako je za krivično djelo kao najmanja mjera kazne propisana kazna zatvora od jedne godine, kazna se može ublažiti do tri mjeseca zatvora;'
* tač. e: 'ako je za krivično djelo kao najmanja mjera kazne propisana kazna zatvora od jedne godine, kazna se može ublažiti do trideset dana zatvora;'

The conditions are the same words, so no item is the special one. The opening words ('u ovim granicama') make tač. d a limit, and tač. e allows what is below it.

**A slip of drafting is likely.** The correction 32/03 of the High Representative's text has 'do jedne godine' in tač. e: a lowest punishment up to one year. With those
words, read as less than one year, nothing collides (`no_collision_as_corrected`). The law the Assembly adopted and published as 37/03 has 'od jedne godine', and the
theorem is about that text.

**The reading not taken**: tač. d as a power only, not a limit. Then the two items are two powers and the wider one stands beside the other (`no_collision_if_power_only`).
-/

namespace BihLaw.Findings.Bih3559

open BihLaw

/-- An offender to be sentenced to prison for one offence. -/
structure Case where
  /-- the lowest prison sentence laid down for the offence, in months; `none` where none is named (tač. f) -/
  lowest : Option Nat
  /-- čl. 49 tač. a: 'kad zakon propisuje da se učinilac može blaže kazniti' -/
  lawAllows : Bool
  /-- the court is empowered to release the offender from punishment and may mitigate without the limits (čl. 51 st. 2) -/
  releasable : Bool
  deriving Repr

/-- The law of 37/03 as amended to 47/23 (amendments applied in `corpus/`, no official consolidated text). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23",
    article }

/-- The other ground for mitigation, čl. 49 tač. b. The witness does not use it. -/
def mitigating : OpenTerm Case :=
  { term := "osobito olakšavajuće okolnosti koje ukazuju da se i s ublaženom kaznom može postići svrha kažnjavanja"
    source := src "čl. 49 tač. b", decidedBy := "the court that sentences"
    why := "the law gives no criteria for it" }

/-- 'Kad postoje uvjeti za ublažavanje kazne iz člana 49.' -/
def MayMitigate (s : Case) : Prop := s.lawAllows = true ∨ mitigating.Holds s

/-- čl. 51 st. 2: 'Kad je sud ovlašten učinioca krivičnog djela osloboditi od kazne, može mu kaznu ublažiti bez ograničenja propisanih za ublažavanje kazne'. -/
def noLimits : Exception Case := { source := src "čl. 51 st. 2", holds := fun s => s.releasable = true }

/-- A month counted as 30 days. The conduct below is the mitigated prison sentence in days. -/
def month : Nat := 30

/-- čl. 50 st. 1 tač. d. Conditions: grounds of čl. 49, lowest punishment one year. Exception: čl. 51 st. 2. Compliant: not below three months. -/
def itemD : Norm Case Nat :=
  { source := src "čl. 50 st. 1 tač. d", enacted := 20030301
    scope := fun s => MayMitigate s ∧ s.lowest = some 12
    exceptions := [noLimits]
    deontic := .duty fun _ days => 3 * month ≤ days }

/-- čl. 50 st. 1 tač. e with the condition `p` on the lowest punishment. Allowed: from thirty days, also the least prison sentence of čl. 42 st. 1, to less than one year. -/
def itemEFor (p : Nat → Prop) : Norm Case Nat :=
  { source := src "čl. 50 st. 1 tač. e", enacted := 20030301
    scope := fun s => MayMitigate s ∧ ∃ m, s.lowest = some m ∧ p m
    exceptions := [noLimits]
    deontic := .permission fun _ days => 30 ≤ days ∧ days < 12 * month }

/-- čl. 50 st. 1 tač. e as published in 37/03: 'od jedne godine'. -/
def itemE : Norm Case Nat := itemEFor (· = 12)

theorem same_scope (s : Case) : itemE.scope s ↔ itemD.scope s := by
  constructor
  · intro ⟨h, m, hm, h12⟩
    exact ⟨h, by rw [hm, h12]⟩
  · intro ⟨h, hm⟩
    exact ⟨h, 12, hm, rfl⟩

/-- An offence punishable by at least one year (as čl. 163 st. 1, one to ten years), and a provision that lets the offender be punished more mildly. -/
def offender : Case := ⟨some 12, true, false⟩

theorem not_released : ∀ e ∈ [noLimits], ¬ e.holds offender := by
  intro e he
  rw [List.mem_singleton] at he
  rw [he]
  exact Bool.false_ne_true

/-- Witness: the offender above is sentenced to two months. Tač. e allows any sentence from thirty days; tač. d, for the same lowest punishment, forbids less than three
months. -/
theorem conflict : GenuineConflict itemE itemD := by
  refine ⟨offender, ⟨⟨⟨Or.inl rfl, 12, rfl, rfl⟩, not_released⟩, ⟨⟨Or.inl rfl, rfl⟩, not_released⟩, 2 * month, ?_, ?_⟩, ?_⟩
  · show 30 ≤ 2 * 30 ∧ 2 * 30 < 12 * 30
    decide
  · show ¬ 3 * 30 ≤ 2 * 30
    decide
  · exact unsettled_within_act rfl rfl same_scope (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: with tač. e as 32/03 corrected it ('do jedne godine'), read as a lowest punishment under one year, no case falls under both items. -/
theorem no_collision_as_corrected (s : Case) : ¬ Collide (itemEFor (· < 12)) itemD s := by
  intro ⟨⟨⟨_, m, hm, hlt⟩, _⟩, ⟨⟨_, h12⟩, _⟩, _⟩
  rw [hm] at h12
  injection h12 with h
  exact absurd hlt (by rw [h]; decide)

/-- The reading not taken: tač. d as a power to go down to three months, with no limit in it. -/
def itemDPower : Norm Case Nat := { itemD with deontic := .permission fun _ days => 3 * month ≤ days ∧ days < 12 * month }

/-- Control: two powers never collide. -/
theorem no_collision_if_power_only (s : Case) : ¬ Collide itemE itemDPower s := fun h => h.2.2

/-- Control: a sentence of three months or more, below one year, meets both items. -/
theorem three_months_meets_both : (30 ≤ 3 * month ∧ 3 * month < 12 * month) ∧ 3 * month ≤ 3 * month := by decide

end BihLaw.Findings.Bih3559
