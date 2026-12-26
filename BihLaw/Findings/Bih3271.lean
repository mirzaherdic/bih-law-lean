import BihLaw.Findings.Bih2286

/-!
# BIH-3271: detention of a deputy of the Assembly of the Posavina canton: allowed on the grounds of the law alone (FBiH Zakon o krivičnom postupku čl. 153 st. 1, 146 st. 1, 148 st. 1) vs never without the Assembly's approval (Ustav Županije Posavske čl. 25 st. 2)

Formalized in MH-2264, the pair of BIH-2286 and BIH-1861 in a third canton. The federal norms, the open terms and the reading of the law on
immunity (čl. 5 and 8) are those of `BihLaw.Findings.Bih1861`; the situation, with the body that acts, is that of `BihLaw.Findings.Bih2286`.

Ustav Županije Posavske čl. 25 (official consolidated text 15/23):
* st. 1: 'Zastupnici u Skupštini neće biti krivično gonjeni ni odgovorni u građanskom postupku za djela u vršenju svoje dužnosti.'
* st. 2: 'Nijedan zastupnik neće biti pritvoren ili uhićen od strane bilo kojeg tijela federalne ili županijske vlasti bez odobrenja Skupštine.'

Modelling choices.
* St. 2 has the words of Ustav Županije Zapadnohercegovačke čl. 25 st. 2, so its norm has the same conditions: a deputy, a body of the federal
  or cantonal authority, no approval. It is not limited to acts in office; only st. 1 is.
* **Acts in office** are left out of the claim: for them the law on immunity čl. 3 st. 1 itself excludes liability. The witness is a bribe
  outside the work of the Assembly.
-/

namespace BihLaw.Findings.Bih3271

open BihLaw.Findings.Bih1861 (Measure policeArrest courtDetention groundsForSuspicion reasonableSuspicion necessity repealed approvalByAnalogy)
open BihLaw.Findings.Bih2286 (Case lift)

def constitutionSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .constitution,
    act := "Ustav Županije Posavske",
    gazette := "Narodne novine Županije Posavske 15/23 (pročišćeni tekst; 1/96, 3/96, 7/99, 3/00, 5/00, 7/04, 18/21)",
    article }

/-- Čl. 25 st. 2 (quoted above). Conditions encoded: a deputy, a body of the federal or cantonal authority, no approval of the Assembly. -/
def approvalNeeded : Norm Case Measure :=
  { source := constitutionSource "čl. 25 st. 2"
    enacted := 19960410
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

/-- The same for the court that orders detention on the prosecutor's motion. -/
theorem conflict_detention (hs : reasonableSuspicion.Holds witness.base) (hn : necessity.Holds witness.base) :
    GenuineConflict (lift courtDetention .detention) approvalNeeded :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨hs, Or.inl (Or.inl rfl), hn, rfl, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨.detention, rfl, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- With the approval, for a body the paragraph does not name, or for a person who is no deputy, nothing collides. -/
theorem no_collision (s : Case) (h : s.base.approved = true ∨ s.namedBody = false ∨ s.base.deputy = false) :
    ¬ Collide (lift policeArrest .arrest) approvalNeeded s := by
  intro hc
  obtain ⟨hd, hb, ha⟩ := hc.2.1.1
  rcases h with h | h | h
  · rw [h] at ha; cases ha
  · rw [h] at hb; cases hb
  · rw [h] at hd; cases hd

/-- If čl. 8 of the law on immunity had ended the approval itself, nothing would be left to collide. -/
theorem no_collision_if_repealed (s : Case) :
    ¬ Collide (lift policeArrest .arrest)
      { approvalNeeded with exceptions := [{ source := repealed.source, holds := fun s => repealed.holds s.base }] } s := by
  intro hc
  exact hc.2.1.2 _ (List.Mem.head _) trivial

/-- If ZKP čl. 223 (approval 'za krivično gonjenje') reached an arrest by analogy, the federal law itself would give way. -/
theorem no_collision_if_223_extends (s : Case) :
    ¬ Collide { lift policeArrest .arrest with
        exceptions := [{ source := approvalByAnalogy.source, holds := fun s => approvalByAnalogy.holds s.base }] } approvalNeeded s := by
  intro hc
  exact hc.1.2 _ (List.Mem.head _) ⟨hc.2.1.1.1, hc.2.1.1.2.2⟩

end BihLaw.Findings.Bih3271
