import BihLaw.Findings.Bih4313

/-!
# BIH-4314: BiH citizenship for the maternity benefit of an unemployed mother in Posavina Canton

Acts, abbreviations and the reading that the cantonal benefit is the federal one: `BihLaw/Findings/Bih4313.lean`.

* FF čl. 9 st. 2: 'Izuzetno od stava (1) ovoga člana, stranom državljaninu kojemu je odobren stalni boravak na teritoriji Federacije, pripadaju prava
  iz ovog zakona pod uslovima utvrđenim ovim zakonom i ukoliko je isto pravo regulisano sporazumom o socijalnom osiguranju između Bosne i Hercegovine i
  zemlje porijekla odnosno mjesta prebivališta stranog državljanina.'
* KP čl. 32 st. 1 a, st. 2: citizenship of BiH, of the mother or of the father. The rulebook 12/26 čl. 3 st. 2 a asks every claimant for 'uvjerenje o
  državljanstvu Bosne i Hercegovine' and has no exception.

**The agreement.** Read in `corpus/state/`: the agreement with the Federal Republic of Yugoslavia (Međunarodni ugovori 16/03; applied with Serbia) covers for
BiH the rules on 'novčanoj naknadi u vezi sa materinstvom i dodatku na djecu' (čl. 2 st. 1 item 5), and its čl. 12 st. 1 has cash benefits 'u slučaju
materinstva' granted under the rules of the competent institution. Those with Montenegro (10/25), Macedonia (1/06), Hungary, Switzerland, Turkey, Belgium,
Luxembourg and the Czech Republic also name maternity; those with Austria and Croatia do not, beyond health insurance. Whether 'naknada u vezi sa materinstvom' is 'isto pravo' as the aid to
an unemployed mother is for the body that decides: `sameRight`, an open term, and the theorem takes it as a hypothesis.

**Equal treatment** (čl. 4 st. 1 of that agreement: 'državljani druge države ugovornice su izjednačeni sa njenim državljanima'). If a centre read it into KP
čl. 32, she would count as a citizen and nothing would collide (`no_collision_if_treaty_read_in`). KP has no clause that gives way to a treaty, and its
rulebook asks for the certificate; the treaty shows that the cantonal condition is wrong for her, not that it is not there.
-/

namespace BihLaw.Findings.Bih4314

open BihLaw Bih4313

/-- FF čl. 9 st. 2, the condition on the agreement. -/
def sameRight : OpenTerm Claim :=
  { term := "ukoliko je isto pravo regulisano sporazumom o socijalnom osiguranju"
    source := federal "čl. 9 st. 2"
    decidedBy := "the centre for social work that decides on the claim, the cantonal ministry on appeal, the court"
    why := "the agreements name 'novčana naknada u vezi sa materinstvom' as a branch; the law does not say when that is the same right as its aid to an unemployed mother" }

/-- FF čl. 9 st. 2 with čl. 17 st. 1 and 18 (quoted above and in BIH-4313). -/
def foreignersRight : Norm Claim Grant :=
  { source := federal "čl. 9 st. 2"
    enacted := 20220709
    scope := fun s => s.motherCitizen = false ∧ s.permanentStay = true ∧ s.motherResident = true ∧ unemployedMother s ∧ sameRight.Holds s
    deontic := .permission fun _ g => g.federalBenefit = true }

/-- A citizen of Serbia with permanent stay who has lived in Orašje for five years with the child's father, also a citizen of Serbia, and is
registered with the employment service. -/
def witness : Claim :=
  { motherCitizen := false, motherResident := true, motherMonths := 60, fatherCitizen := false, fatherMonths := 60, employed := false
    unemploymentShown := true, rightEnded := false, childPlaced := false, permanentStay := true, fixedTermRanOut := false
    earlierDecision := false }

/-- If the agreement with her country regulates the same right, the federal law gives her the benefit. Neither parent is a citizen of BiH, so the
cantonal law refuses it, however long they have lived there. -/
theorem conflict (h : Determined [sameRight] witness) : GenuineConflict foreignersRight cantonalConditions :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, ⟨rfl, rfl, rfl, rfl⟩, h sameRight (List.mem_singleton.mpr rfl)⟩,
      cantonal_applies rfl rfl rfl rfl,
      { federalBenefit := true, additional := false }, rfl,
      fun h => by have := h rfl; simp [meetsCantonal, witness] at this⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Other readings and controls -/

/-- Without an agreement on the same right the federal law gives a foreigner nothing here, and nothing collides. -/
theorem no_collision_without_agreement (s : Claim) (h : ¬ sameRight.Holds s) : ¬ Collide foreignersRight cantonalConditions s :=
  fun ⟨ha, _⟩ => h ha.1.2.2.2.2

/-- If the cantonal article governed only a further right of the canton, nothing would collide (as in BIH-4313). -/
theorem no_collision_if_additional (s : Claim) :
    ¬ GenuineConflictAt { foreignersRight with deontic := .permission fun _ g => g.federalBenefit = true ∧ g.additional = false }
      (cantonalConditionsWith fun g => g.additional = true) s := by
  intro ⟨⟨_, _, g, hg, hn⟩, _⟩
  exact hn fun h => absurd (hg.2.symm.trans h) Bool.false_ne_true

/-- KP čl. 32 with the equal treatment of the agreement read into it: citizenship or an agreement on the same right, and two years. -/
def conditionsWithTreaty : Norm Claim Grant :=
  { cantonalConditions with
    deontic := .duty fun s g => g.federalBenefit = true → meetsCantonal s ∨ (sameRight.Holds s ∧ 24 ≤ s.motherMonths) }

/-- On that reading nothing collides for a foreign mother who has lived in the canton for two years. -/
theorem no_collision_if_treaty_read_in (s : Claim) (h : 24 ≤ s.motherMonths) : ¬ Collide foreignersRight conditionsWithTreaty s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Or.inr ⟨ha.1.2.2.2.2, h⟩

end BihLaw.Findings.Bih4314
