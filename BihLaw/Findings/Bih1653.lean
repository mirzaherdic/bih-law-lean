import BihLaw.Findings.Bih1652

/-!
# BIH-1653: steepest ramp in Kanton Sarajevo: 1:12, 8,3 % allowed (KS Uredba 5/00 Prilog tač. 1.3.1) vs at most 6 % (FBiH Uredba 48/09 čl. 10 st. 2 tač. 1)

Formalized in MH-1218. Sources, the description of the building and the federal exceptions are those of BIH-1652.

* KS Prilog tač. 1.3.1: 'Rampom se smatra čvrsta, izravnana, hrapava površina koja povezuje dva nivoa čiji je poželjni nagib 1:20 (5%), a
  najveći dopušteni nagib 1:12 (8,3%) …'
* FBiH čl. 10 st. 2: 'Kosina mora omogućavati ispunjavanje sljedećih uvjeta, odnosno imati: 1) dopušteni nagib do max. 6%'.

**A permission, not only a ceiling.** Two ceilings never collide between duties: the stricter meets both (`not_genuine_if_only_ceiling`),
and a period for performing a duty is no leave to wait (BIH-1633). The cantonal clause says more than a ceiling. It has two steps, a
slope that is desirable ('poželjni') and a steeper one that is allowed ('dopušteni'), so it tells the investor in words that a slope
between 5 % and 8,3 % may be chosen. That is read as a permission; the federal 'mora … imati … do max. 6%' forbids part of it. The other
reading is kept as the doubt of the finding.

**Čl. 1 st. 2 of the federal decree** ('uvjeta većeg stepena pristupačnosti') does not reach the pair: it protects the application of
stricter conditions, and leave to build a steeper ramp is not one. It is left out of the exceptions for that reason.

Slopes are in tenths of a percent (8,3 % is 83, 6 % is 60).
-/

namespace BihLaw.Findings.Bih1653

open BihLaw BihLaw.Findings.Bih1652

/-- KS tač. 1.3.1 with 1.3 and 4.1. Conditions encoded: a building of tač. 4.1 joined to the public pedestrian area by a ramp. Allowed:
any slope up to 8,3 %. -/
def cantonal : Norm Ramp Nat :=
  { source := cantonSrc "Prilog tač. 1.3.1"
    enacted := 20000411
    scope := fun r => r.building.inKS ∧ r.overcomesLevel = true
    deontic := .permission fun _ g => g ≤ 83 }

/-- Čl. 10 st. 2 tač. 1. Conditions encoded: a building of čl. 5, a ramp used to overcome a difference of level; exceptions of čl. 52
and 53. -/
def federal : Norm Ramp Nat :=
  { source := decreeSrc "čl. 10 st. 2 tač. 1"
    enacted := 20090804
    scope := fun r => r.building.inFed ∧ r.overcomesLevel = true
    exceptions := [heritage Ramp.building, nature Ramp.building]
    deontic := .duty fun _ g => g ≤ 60 }

theorem governs_school : cantonal.applies witness ∧ federal.applies witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩, ⟨Or.inl rfl, rfl⟩, ?_⟩
  intro e he
  simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact Bool.noConfusion

/-- The witness in words: a new primary school in Kanton Sarajevo gets a ramp with a slope of 8 %. Tač. 1.3.1 allows it, čl. 10 st. 2 tač. 1
does not. Two legal orders, and neither act has a clause that gives way. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, ⟨governs_school.1, governs_school.2, 80, by decide, by decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The cantonal clause as a ceiling only. -/
def ceiling : Norm Ramp Nat :=
  { cantonal with deontic := .duty fun _ g => g ≤ 83 }

/-- The reading not taken: as a ceiling only, a ramp of at most 6 % honours both and there is no conflict. -/
theorem not_genuine_if_only_ceiling : ¬ GenuineConflict ceiling federal := by
  intro ⟨_, ⟨_, _, hc⟩, _⟩
  exact hc 60 ⟨(by decide : (60 : Nat) ≤ 83), Nat.le_refl 60⟩

end BihLaw.Findings.Bih1653
