import BihLaw.Defeasible

/-!
# BIH-3356, blind cross-check (MH-2491)

Written from the claim and the corpus text, before the first formalization was opened.

Zakon o obligacionim odnosima (FBiH; the corpus text is the ekavian SFRJ edition):

* Čl. 204 st. 1: 'Potraživanje naknade nematerijalne štete prelazi na naslednika samo ako je priznato pravnosnažnom odlukom ili pismenim sporazumom.'
  St. 2: 'Pod istim uslovima, to potraživanje može biti predmet ustupanja, prebijanja i prinudnog izvršenja.'
* Čl. 341: 'Ne može prestati prebijanjem: 1) potraživanje koje se ne može zapleniti; … 3) potraživanje nastalo namernim prouzrokovanjem štete;
  4) potraživanje naknade štete pričinjene oštećenjem zdravlja ili prouzrokovanjem smrti; …'
* Čl. 336: set-off needs mutual claims, both for money or other fungible things of one kind and quality, both due. Čl. 337: one side declares it to the other.
* Čl. 200 st. 1 and 201: money for non-material damage: physical pain, mental pain for reduced life activity, disfigurement, injury to reputation, honour,
  freedom or rights of personality, the death of a close person, fear.

Tač. 4 says 'naknada štete' without 'materijalne'. The law writes 'materijalne' where it means only that (čl. 198, 200, 205), so the words take in the money
for pain after an injury to health and for a death. An inference; `no_common_case_if_material_only` is the other reading.

The conditions cross: čl. 204 also covers honour and reputation, tač. 4 also lost earnings and costs of treatment and claims nobody has recognised. No clause orders
the two, both stand in one act since 1978. Čl. 204 st. 2 may also be read as a condition only (no set-off before recognition), which leaves čl. 341 to
exclude some recognised claims: `no_clash_if_condition_only`.
-/

namespace BihLaw.Findings.Bih3356CrossCheck

open BihLaw

/-- What the damage was caused by. -/
inductive Cause where
  /-- 'oštećenje zdravlja' -/
  | healthInjury
  /-- 'prouzrokovanje smrti' -/
  | death
  /-- honour, reputation, freedom, rights of personality (čl. 200 st. 1), things -/
  | other
  deriving DecidableEq, Repr

/-- How the claim was recognised (čl. 204 st. 1). -/
inductive Recognition where
  /-- 'pravnosnažna odluka' -/
  | finalDecision
  /-- 'pismeni sporazum' -/
  | writtenAgreement
  | none
  deriving DecidableEq, Repr

/-- A claim for damages of the injured person (or close relative) that one side wants to set off against a claim of the liable person. -/
structure Case where
  /-- the claim is for 'nematerijalna šteta' (else material) -/
  nonMaterial : Bool
  cause : Cause
  recognition : Recognition
  /-- čl. 336: the two persons owe each other -/
  reciprocal : Bool
  /-- čl. 336: both claims are for money or fungible things of one kind and quality -/
  sameKind : Bool
  /-- čl. 336: both are due -/
  bothDue : Bool
  deriving DecidableEq, Repr

/-- Who declares the set-off (čl. 337 st. 1), if anyone. -/
inductive Conduct where
  | liableDeclares
  | injuredDeclares
  | noSetOff
  deriving DecidableEq, Repr

/-- The claim for damages ends by set-off. -/
def Conduct.EndsClaim (c : Conduct) : Prop := c ≠ .noSetOff

def Case.Recognised (s : Case) : Prop := s.recognition = .finalDecision ∨ s.recognition = .writtenAgreement

/-- Čl. 336, the general conditions of every set-off. -/
def Case.General (s : Case) : Prop := s.reciprocal = true ∧ s.sameKind = true ∧ s.bothDue = true

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima"
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11"
    article }

/-- Čl. 204 st. 2 with st. 1 and čl. 336: a claim for non-material damage, recognised by a final decision or a written agreement, may be the object of set-off where
the general conditions of set-off are met. -/
def maySetOff : Norm Case Conduct where
  source := source "čl. 204 st. 1 i 2"
  enacted := 19781001
  scope s := s.nonMaterial = true ∧ s.Recognised ∧ s.General
  deontic := .permission fun _ c => c.EndsClaim

/-- Čl. 341 tač. 4: a claim for damage from an injury to health or from causing a death cannot end by set-off. No condition on the kind of damage, on recognition or on
who declares; without the conditions of čl. 336 the ban is idle, but its words do not name them. -/
def noSetOff : Norm Case Conduct where
  source := source "čl. 341 tač. 4"
  enacted := 19781001
  scope s := s.cause = .healthInjury ∨ s.cause = .death
  deontic := .duty fun _ c => ¬ c.EndsClaim

/-- Recognised money for injured honour: under čl. 204 only. -/
def honour : Case := ⟨true, .other, .finalDecision, true, true, true⟩

/-- Costs of treatment, not yet recognised: under čl. 341 only. -/
def treatment : Case := ⟨false, .healthInjury, .none, true, true, true⟩

theorem not_narrower_permission : ¬ MoreSpecific maySetOff noSetOff :=
  not_moreSpecific_of (t := honour) ⟨rfl, Or.inl rfl, rfl, rfl, rfl⟩ (fun h => by rcases h with h | h <;> cases h)

theorem not_narrower_ban : ¬ MoreSpecific noSetOff maySetOff :=
  not_moreSpecific_of (t := treatment) (Or.inl rfl) (fun h => by cases h.1)

theorem unsettled : ¬ Settled maySetOff noSetOff ∧ ¬ Settled noSetOff maySetOff :=
  unsettled_within_act_of_incomparable rfl not_narrower_permission not_narrower_ban
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem liable_ends : Conduct.EndsClaim .liableDeclares := by intro h; cases h

/-- Every case under both articles collides, whoever declares the set-off. -/
theorem conflict_each {s : Case} (ha : maySetOff.scope s) (hb : noSetOff.scope s) : GenuineConflictAt maySetOff noSetOff s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb,
    .liableDeclares, liable_ends, fun h => h liable_ends⟩, unsettled⟩

/-- A final judgment gives a person hurt in a traffic accident caused by negligence money for physical pain; the driver has a due money claim against that person. -/
def witness : Case := ⟨true, .healthInjury, .finalDecision, true, true, true⟩

/-- Money for the mental pain of a spouse after a death, agreed in writing. -/
def witnessDeath : Case := ⟨true, .death, .writtenAgreement, true, true, true⟩

/-- **BIH-3356.** The witness: money for pain after an injury to health, granted by a final judgment, both claims due and in money. Čl. 204 st. 2 lets the claim be
set off because it is recognised; čl. 341 tač. 4 says that it cannot end by set-off because it comes from an injury to health. -/
theorem conflict : GenuineConflict maySetOff noSetOff :=
  ⟨witness, conflict_each ⟨rfl, Or.inl rfl, rfl, rfl, rfl⟩ (Or.inl rfl)⟩

theorem conflict_death : GenuineConflictAt maySetOff noSetOff witnessDeath :=
  conflict_each ⟨rfl, Or.inr rfl, rfl, rfl, rfl⟩ (Or.inr rfl)

/-! ## Controls: the readings not taken -/

/-- Tač. 4 read as covering material damage only. -/
def noSetOffMaterial : Norm Case Conduct :=
  { noSetOff with scope := fun s => s.nonMaterial = false ∧ noSetOff.scope s }

theorem no_common_case_if_material_only : ¬ GenuineConflict maySetOff noSetOffMaterial := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h₁ : s.nonMaterial = true := ha.1.1
  have h₂ : s.nonMaterial = false := hb.1.1
  rw [h₁] at h₂
  cases h₂

/-- Čl. 204 st. 2 read as a condition only: a claim for non-material damage is not set off unless it is recognised. -/
def onlyIfRecognised : Norm Case Conduct where
  source := source "čl. 204 st. 2"
  enacted := 19781001
  scope s := s.nonMaterial = true
  deontic := .duty fun s c => c.EndsClaim → s.Recognised

theorem no_clash_if_condition_only : ¬ GenuineConflict onlyIfRecognised noSetOff := by
  intro ⟨s, ⟨_, _, hc⟩, _⟩
  exact hc .noSetOff ⟨fun h => absurd rfl h, fun h => h rfl⟩

/-- Čl. 341 tač. 4 read as an exception of čl. 204 st. 2, though neither article names the other. -/
def maySetOffExcept : Norm Case Conduct :=
  { maySetOff with exceptions := [{ source := source "čl. 341 tač. 4", holds := noSetOff.scope }] }

theorem no_conflict_if_exception : ¬ GenuineConflict maySetOffExcept noSetOff :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h.1.2.1.1⟩) h

end BihLaw.Findings.Bih3356CrossCheck
