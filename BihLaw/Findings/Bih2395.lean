import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2395: a municipal communal inspector who has ordered measures and finds an offence for which the minimum fine is enough: must file a request with the court (SBK Zakon o komunalnim djelatnostima čl. 57 st. 1) vs the request only where a misdemeanour order cannot be issued (FBiH Zakon o prekršajima čl. 53 st. 2)

Srednjobosanski kanton, Zakon o komunalnim djelatnostima (Službene novine Srednjobosanskog kantona 13/13); FBiH Zakon o prekršajima (Službene novine
Federacije BiH 63/14, 19/25). Formalized in MH-1801.

* SBK čl. 51 st. 4: 'Inspektor rješenjem naređuje izvršenje određenih mjera i određuje rok za njihovo izvršenje …' Čl. 57 st. 1: 'Inspektor koji je donio
  rješenje u smislu stava (4) člana 51. ovoga zakona dužan je nadležnom sudu podnijeti zahtjev za pokretanje prekršajnoga postupka.'
* FBiH čl. 53 st. 1: proceedings start '1) izdavanjem prekršajnog naloga ili 2) podnošenjem zahtjeva za pokretanje prekršajnog postupka sudu'. St. 2:
  'Zahtjev za pokretanje prekršajnog postupka podnijet će se samo u slučajevima kada ne postoje uvjeti za izdavanje prekršajnog naloga određeni u
  članu 54. ovog zakona.'
* FBiH čl. 54 st. 1: the authorised body 'izdat će prekršajni nalog' for an offence of its competence found in one of the listed ways, first
  'neposrednim opažanjem od ovlaštene službene osobe prilikom inspekcije'. St. 2: only for a fixed fine, a fine computed by a formula, or 'kada
  ovlašteni organ odluči izreći minimalnu novčanu kaznu'.

Modelling choices.
* Conduct: how the inspector starts the proceedings, if at all.
* **The offence is a condition of both norms.** Čl. 57 st. 1 attaches its duty to every ruling under čl. 51 st. 4; a request without an offence makes no
  sense, so it is read as limited to offences. That only narrows the finding.
* **The request to the court is meant.** Čl. 57 st. 1 names it and the court; st. 2 uses the same words of the provider, as a power. That it means only 'start
  proceedings in the form the procedural law gives' is the reading not taken (`no_collision_if_any_form`).
* The inspector's decision that the minimum fine is enough is a fact of the situation: the federal law leaves that decision to the body, and the canton's
  law does not take it away. All fines of SBK čl. 53 to 56 are ranges, so this is the way to an order here.
* An inspection body is an 'ovlašteni organ' (FBiH čl. 3 st. 1 tač. 1 b).
* Priority: FBiH čl. 113 st. 2 ('U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon') is
  written as `overrides`. It names the norm to apply; across legal orders the canton's rule stays a finding (`docs/method/conflicts.md`, 'Čl. 113 of the
  FBiH misdemeanour law'). Neither norm yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih2395

open BihLaw

/-- An inspection by a municipal communal inspector in Srednjobosanski kanton. -/
structure Inspection where
  /-- the inspector ordered measures by a ruling (SBK čl. 51 st. 4) -/
  rulingIssued : Bool
  /-- a misdemeanour within the inspector's competence was committed (SBK čl. 53 to 56) -/
  offence : Bool
  /-- it was established in one of the ways of FBiH čl. 54 st. 1 -/
  establishedAsListed : Bool
  /-- the inspector decided that the minimum fine is to be imposed, or the fine is fixed or computed (FBiH čl. 54 st. 2) -/
  fineFitsOrder : Bool
  deriving Repr

inductive Step where
  | misdemeanourOrder
  | requestToCourt
  | nothing
  deriving Repr, DecidableEq

/-- The conditions of FBiH čl. 54 for a misdemeanour order. -/
def OrderPossible (s : Inspection) : Prop := s.establishedAsListed = true ∧ s.fineFitsOrder = true

def cantonSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o komunalnim djelatnostima",
    gazette := "Službene novine Srednjobosanskog kantona 13/13", article := "čl. 57 st. 1" }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 53 st. 2" }

/-- SBK čl. 57 st. 1 with čl. 51 st. 4 (quoted above). Conditions encoded: a ruling ordering measures, and an offence. Compliant: the request to
the court. -/
def canton : Norm Inspection Step :=
  { source := cantonSource
    scope := fun s => s.rulingIssued = true ∧ s.offence = true
    deontic := .duty fun _ c => c = .requestToCourt }

/-- FBiH čl. 53 st. 2 with čl. 54 (quoted above). Condition encoded: an offence of the body's competence. Compliant: a request to the court only
where the conditions for an order are not met. -/
def federal : Norm Inspection Step :=
  { source := federalSource
    scope := fun s => s.offence = true
    overrides := fun _ => True
    deontic := .duty fun s c => c = .requestToCourt → ¬ OrderPossible s }

/-- Witness: the inspector sees that a utility gave no notice of a planned interruption (SBK čl. 53 st. 1 tač. a), orders measures and decides that
the minimum fine is enough. -/
def witness : Inspection :=
  { rulingIssued := true, offence := true, establishedAsListed := true, fineFitsOrder := true }

theorem collide : Collide canton federal witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => h.2 h.1 ⟨rfl, rfl⟩⟩

/-- The inspector saw the offence, ordered measures and finds the minimum fine enough. The canton's law obliges the inspector to file a request with
the court; the federal law allows the request only where an order cannot be issued, and here it can. No step keeps both. Two legal orders,
neither norm yielding: genuine. -/
theorem conflict : GenuineConflict canton federal :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the inspector wants more than the minimum fine, the request keeps both laws. -/
theorem no_collision_above_minimum (s : Inspection) (h : s.fineFitsOrder = false) : ¬ Collide canton federal s := by
  intro ⟨_, _, hc⟩
  refine hc .requestToCourt ⟨rfl, fun _ ho => ?_⟩
  have h' := ho.2
  rw [h] at h'
  exact Bool.noConfusion h'

/-- The reading not taken: čl. 57 st. 1 only orders that proceedings be started, in whichever form the federal law gives. -/
def cantonAnyForm : Norm Inspection Step :=
  { canton with deontic := .duty fun _ c => c = .requestToCourt ∨ c = .misdemeanourOrder }

theorem no_collision_if_any_form (s : Inspection) : ¬ Collide cantonAnyForm federal s := by
  intro ⟨_, _, hc⟩
  exact hc .misdemeanourOrder ⟨Or.inr rfl, fun h => Step.noConfusion h⟩

end BihLaw.Findings.Bih2395
