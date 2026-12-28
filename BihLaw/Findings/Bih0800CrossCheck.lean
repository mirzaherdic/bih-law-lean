import BihLaw.Defeasible

/-!
# BIH-0800, cross-check: who hears an appeal against the cantonal health inspector (ŽZH)

Second, independent formalization (MH-2732), written from the articles only.

The health care law of the Županija Zapadnohercegovačka (ŽZH) sends the appeal against a decision of the cantonal
health inspector to the cantonal Ministry, whose decision is final. The health care law of the Federation sends
the appeal against a decision of a cantonal health inspector to the director of the Federal Administration for
Inspection Affairs. For decisions issued under federal law the federal inspection law and the federal law on
administrative procedure say the same as the latter.
-/

namespace BihLaw.Findings.Bih0800CrossCheck

/-- The regulation a decision was issued under. -/
inductive Basis where
  | cantonal
  | federal
  deriving DecidableEq, Repr

/-- The inspector's level (health care laws, ŽZH čl. 164 st. 3, FBiH čl. 194 st. 2 and 3). -/
inductive Level where
  | cantonal
  | federal
  deriving DecidableEq, Repr

/-- A first-instance decision ('rješenje') of an inspector in the Federation against which an appeal is made. -/
structure Decision where
  level : Level
  /-- The inspector is a health inspector ('zdravstveni inspektor'). -/
  health : Bool
  /-- The inspector is one of the Županija Zapadnohercegovačka. -/
  inZzh : Bool
  basis : Basis
  deriving DecidableEq, Repr

/-- Who may be the second-instance body. -/
inductive Body where
  | cantonalMinistry
  | federalDirector
  | federalMinistry
  | other
  deriving DecidableEq, Repr

/-- How one appeal is dealt with: the body it is addressed to and the body whose decision on it is final in the
administrative procedure. Where the paper is physically handed in is a different matter (Zakon o upravnom postupku
FBiH čl. 230: 'Žalba se neposredno predaje ili šalje poštom organu koji je donio prvostepeno rješenje'). -/
structure Handling where
  addressedTo : Body
  decidedBy : Body
  deriving DecidableEq, Repr

def zzhLaw (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22"
    article }

def fbihLaw (act gazette article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act, gazette, article }

/-- ŽZH čl. 172 st. 1: 'Protiv rješenja Županijskog zdravstvenog inspektora dopuštena je žalba koja se podnosi
Ministarstvu u roku od osam dana od dana prijema rješenja.' St. 3: 'Rješenje Ministarstva donijeto po žalbi protiv
rješenja Županijskog zdravstvenog inspektora je konačno u upravnome postupku …'

Conditions: a decision of the health inspector of this canton. The article names no legal basis of the decision,
and the inspector supervises 'zakona, drugih propisa i općih akata u djelatnosti zdravstva' (čl. 164 st. 1), not
cantonal law only. 'Ministarstvo' is the canton's: st. 2 calls the other one 'Federalno ministarstvo'.
In force on the eighth day after 8 February 2013 (čl. 208). -/
def cantonal : Norm Decision Handling where
  source := zzhLaw "čl. 172 st. 1, 3"
  enacted := 20130216
  scope d := d.level = .cantonal ∧ d.health = true ∧ d.inZzh = true
  deontic := .duty fun _ h => h.addressedTo = .cantonalMinistry ∧ h.decidedBy = .cantonalMinistry

/-- FBiH health care law čl. 202 st. 1: 'Protiv rješenja kantonalnog zdravstvenog inspektora dopuštena je žalba koja
se podnosi direktoru Federalne uprave za inspekcijske poslove u roku od osam dana od dana prijema rješenja.'

Conditions: a decision of a cantonal health inspector, in any canton, on any legal basis. The paragraph itself
says only to whom the appeal goes. In force on the eighth day after 2 August 2010 (čl. 249). -/
def federal : Norm Decision Handling where
  source := fbihLaw "Zakon o zdravstvenoj zaštiti" "Službene novine Federacije BiH 46/10, 75/13" "čl. 202 st. 1"
  enacted := 20100810
  scope d := d.level = .cantonal ∧ d.health = true
  deontic := .duty fun _ h => h.addressedTo = .federalDirector

/-- FBiH inspection law čl. 137 st. 2: 'O žalbi na rješenje i zaključak kantonalnog inspektora koje je doneseno po
federalnim ili propisima BiH rješava direktor Federalne uprave.'

Conditions: a decision of any cantonal inspector, issued under federal (or state) regulations. -/
def inspections : Norm Decision Handling where
  source := fbihLaw "Zakon o inspekcijama Federacije Bosne i Hercegovine"
    "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)" "čl. 137 st. 2"
  enacted := 20140911
  scope d := d.level = .cantonal ∧ d.basis = .federal
  deontic := .duty fun _ h => h.decidedBy = .federalDirector

/-- FBiH law on administrative procedure čl. 224 st. 4: 'O žalbi protiv prvostepenih rješenja kantonalnih organa
uprave i kantonalnih ustanova donesenih na osnovu federalnih zakona i drugih federalnih propisa rješavaju nadležni
federalni organ uprave odnosno federalna ustanova iz odgovarajuće upravne oblasti.'

It does not name the federal body, so either the director or a federal ministry would comply. -/
def procedure : Norm Decision Handling where
  source := fbihLaw "Zakon o upravnom postupku" "Službene novine Federacije BiH 2/98, 48/99, 61/22" "čl. 224 st. 4"
  scope d := d.level = .cantonal ∧ d.basis = .federal
  deontic := .duty fun _ h => h.decidedBy = .federalDirector ∨ h.decidedBy = .federalMinistry

/-- The witness: the health inspector of the Županija Zapadnohercegovačka bans the work of a private practice that
does not meet the conditions of the federal health care law (FBiH čl. 198), by a decision issued under that law. -/
def witness : Decision := { level := .cantonal, health := true, inZzh := true, basis := .federal }

theorem cantonal_applies : cantonal.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- **BIH-0800.** The witness decision is one of the ŽZH health inspector, so čl. 172 sends the appeal to the
cantonal Ministry; it is one of a cantonal health inspector, so FBiH čl. 202 st. 1 sends it to the federal director.
One appeal has one second-instance body. The laws belong to two legal orders and neither gives way to the other,
so no reconciling rule decides. -/
theorem conflict : GenuineConflict cantonal federal := by
  refine ⟨witness, ⟨cantonal_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro h ⟨hc, hf⟩
  have hc' : h.addressedTo = .cantonalMinistry := hc.1
  have hf' : h.addressedTo = .federalDirector := hf
  rw [hc'] at hf'
  cases hf'

/-- The same appeal against the inspection law: the director decides it, not the cantonal Ministry. This holds also
if čl. 178 st. 3 of that law ended čl. 202 of the health care law as a rule of inspection procedure. -/
theorem conflict_inspections : GenuineConflict cantonal inspections := by
  refine ⟨witness, ⟨cantonal_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro h ⟨hc, hf⟩
  have hc' : h.decidedBy = .cantonalMinistry := hc.2
  have hf' : h.decidedBy = .federalDirector := hf
  rw [hc'] at hf'
  cases hf'

/-- And against the law on administrative procedure: a federal body decides it. -/
theorem conflict_procedure : GenuineConflict cantonal procedure := by
  refine ⟨witness, ⟨cantonal_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro h ⟨hc, hf⟩
  have hc' : h.decidedBy = .cantonalMinistry := hc.2
  have hf' : h.decidedBy = .federalDirector ∨ h.decidedBy = .federalMinistry := hf
  rw [hc'] at hf'
  cases hf' with
  | inl h => cases h
  | inr h => cases h

/-! ## Controls -/

/-- The reading not taken: čl. 172 only for decisions issued under cantonal law, which is the field that čl. 222
st. 2 and čl. 224 st. 1 of the federal law on administrative procedure leave to the canton. The article has no
such words. -/
def cantonalNarrow : Norm Decision Handling :=
  { cantonal with scope := fun d => cantonal.scope d ∧ d.basis = .cantonal }

/-- On that reading nothing collides with the inspection law … -/
theorem no_collision_if_cantonal_basis_only (d : Decision) : ¬ Collide cantonalNarrow inspections d := by
  intro ⟨hc, hi, _⟩
  have h₁ : d.basis = .cantonal := hc.1.2
  have h₂ : d.basis = .federal := hi.1.2
  rw [h₁] at h₂
  cases h₂

/-- … but čl. 202 st. 1 of the federal health care law, which names no basis either, still collides. -/
theorem conflict_even_if_cantonal_basis_only : GenuineConflict cantonalNarrow federal := by
  refine ⟨{ witness with basis := .cantonal },
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro h ⟨hc, hf⟩
  have hc' : h.addressedTo = .cantonalMinistry := hc.1
  have hf' : h.addressedTo = .federalDirector := hf
  rw [hc'] at hf'
  cases hf'

/-- Only if both readings are narrowed, the canton's to cantonal law and the federal one to federal law, does the
collision disappear. -/
theorem no_collision_if_both_narrowed (d : Decision) :
    ¬ Collide cantonalNarrow { federal with scope := fun d => federal.scope d ∧ d.basis = .federal } d := by
  intro ⟨hc, hf, _⟩
  have h₁ : d.basis = .cantonal := hc.1.2
  have h₂ : d.basis = .federal := hf.1.2
  rw [h₁] at h₂
  cases h₂

end BihLaw.Findings.Bih0800CrossCheck
