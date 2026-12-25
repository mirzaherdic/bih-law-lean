import BihLaw.Findings.Bih1861

/-!
# BIH-2286: detention of a deputy of the Assembly of Zapadnohercegovački kanton: allowed on the grounds of the law alone (FBiH Zakon o krivičnom postupku čl. 153 st. 1, 146 st. 1, 148 st. 1) vs never without the Assembly's approval (Ustav Županije Zapadnohercegovačke čl. 25 st. 2)

Formalized in MH-1706, the pair of BIH-1861 in another canton. The federal norms, the situation, the open terms and the reading of the
law on immunity (čl. 5 and 8) are those of `BihLaw.Findings.Bih1861`.

Ustav Županije Zapadnohercegovačke čl. 25 st. 2: 'Nijedan zastupnik neće biti pritvoren ili uhićen od strane bilo kojeg tijela federalne ili
županijske vlasti bez odobrenja Skupštine.'

Modelling choices.
* 'uhićen' is arrested: the police taking the person's liberty (ZKP čl. 153 st. 1).
* **Narrower than HNK čl. 34 st. 2**: only bodies of the federal and the cantonal authority are named. The field `namedBody` holds it; the
  canton's police and the cantonal court are such bodies. A municipal body or one of the state is outside.
-/

namespace BihLaw.Findings.Bih2286

open BihLaw.Findings.Bih1861 (Measure policeArrest courtDetention groundsForSuspicion reasonableSuspicion necessity)

/-- The case of BIH-1861 with the body that acts. -/
structure Case where
  base : Bih1861.Case
  /-- The body belongs to 'federalne ili županijske vlasti'. -/
  namedBody : Bool

/-- A federal norm on the larger situation, allowing the measure `m`: it does not look at which level the body belongs to. -/
def lift (n : Norm Bih1861.Case Measure) (m : Measure) : Norm Case Measure :=
  { source := n.source
    enacted := n.enacted
    scope := fun s => n.scope s.base
    deontic := .permission fun _ x => x = m }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution,
    act := "Ustav Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11; Službene novine Federacije BiH 56/18 (presuda Ustavnog suda FBiH U-48/17)",
    article := article }

/-- Čl. 25 st. 2 (quoted above). Conditions encoded: a deputy, a body of the federal or cantonal authority, no approval of the Assembly. -/
def approvalNeeded : Norm Case Measure :=
  { source := constitutionSource "čl. 25 st. 2"
    enacted := 19960326
    scope := fun s => s.base.deputy = true ∧ s.namedBody = true ∧ s.base.approved = false
    deontic := .duty fun _ m => m = .atLiberty }

/-- A deputy suspected of a bribe outside the work of the Assembly is in hiding; the canton's police find the deputy. The Assembly has
decided nothing. -/
def witness : Case := { base := Bih1861.witness, namedBody := true }

/-- The canton's police may take the deputy's liberty under čl. 153 st. 1, and čl. 25 st. 2 forbids it before the Assembly approves. -/
theorem conflict (h : groundsForSuspicion.Holds witness.base) : GenuineConflict (lift policeArrest .arrest) approvalNeeded :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨h, Or.inl (Or.inl rfl)⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨.arrest, rfl, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for the court that orders detention. -/
theorem conflict_detention (hs : reasonableSuspicion.Holds witness.base) (hn : necessity.Holds witness.base) :
    GenuineConflict (lift courtDetention .detention) approvalNeeded :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨hs, Or.inl (Or.inl rfl), hn, rfl, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨.detention, rfl, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with the approval, or for a body the paragraph does not name, nothing collides. -/
theorem no_collision (s : Case) (h : s.base.approved = true ∨ s.namedBody = false) :
    ¬ Collide (lift policeArrest .arrest) approvalNeeded s := by
  intro hc
  obtain ⟨_, hb, ha⟩ := hc.2.1.1
  rcases h with h | h
  · rw [h] at ha; cases ha
  · rw [h] at hb; cases hb

end BihLaw.Findings.Bih2286
