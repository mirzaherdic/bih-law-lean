import BihLaw.Findings.Bih4435

/-!
# BIH-4436: BiH citizenship for the cash aid to an unemployed mother in Kanton 10

Acts, abbreviations and the reading that the monthly aid of OD is the federal one: `BihLaw/Findings/Bih4435.lean`.

* FF čl. 9 st. 2: 'Izuzetno od stava (1) ovoga člana, stranom državljaninu kojemu je odobren stalni boravak na teritoriji Federacije, pripadaju prava
  iz ovog zakona pod uslovima utvrđenim ovim zakonom i ukoliko je isto pravo regulisano sporazumom o socijalnom osiguranju između Bosne i Hercegovine i
  zemlje porijekla odnosno mjesta prebivališta stranog državljanina.' St. 3: the foreigner must prove 'da ne ostvaruje po istom osnovu prava u mjestu
  svog prebivališta, odnosno u zemlji porijekla'.
* OD čl. 3 st. 1 a, st. 2: citizenship of BiH, of the mother or of the father. OD čl. 6 st. 4 a asks for 'Uvjerenje o državljanstvu' and has no exception.

**Residence.** A foreigner with permanent stay has a 'prebivalište' (state Zakon o strancima čl. 100 st. 2), so OD čl. 3 reaches her.

**The agreement.** The one with the Federal Republic of Yugoslavia (Međunarodni ugovori 16/03) covers for BiH the rules on 'novčanoj naknadi u vezi sa
materinstvom i dodatku na djecu' (čl. 2 st. 1 item 5); its čl. 12 st. 1 has cash benefits 'u slučaju materinstva' granted under the rules of the
competent institution. Whether that is 'isto pravo' as the aid to an unemployed mother is for the body that decides: `sameRight`, an open term, and the
theorem takes it as a hypothesis.

**Equal treatment** (čl. 4 st. 1 of that agreement: 'državljani druge države ugovornice su izjednačeni sa njenim državljanima'). Read into OD čl. 3 it would
make her a citizen for that article, and nothing would collide (`no_collision_if_treaty_read_in`). OD has no clause that gives way to a treaty.

**International protection (FF čl. 9 st. 4) is left out.** Such a mother has the rights 'u skladu s odredbama Pravilnika' 43/17 of the state, which makes the
aid to an unemployed mother a right of its own (čl. 8 c, 12 c), frees from local conditions she cannot meet (čl. 13 st. 1) and has the state pay (čl. 20): a centre
can grant it and keep OD (`no_collision_under_protection`; so BIH-3995, rejected).
-/

namespace BihLaw.Findings.Bih4436

open BihLaw Bih4435

/-- FF čl. 9 st. 2, the condition on the agreement. -/
def sameRight : OpenTerm Claim :=
  { term := "ukoliko je isto pravo regulisano sporazumom o socijalnom osiguranju"
    source := federal "čl. 9 st. 2"
    decidedBy := "the centre for social work or municipal service that decides on the claim, the cantonal ministry on appeal, the court"
    why := "the agreements name 'novčana naknada u vezi sa materinstvom' as a branch; the law does not say when that is the same right as its aid to an unemployed mother" }

/-- FF čl. 9 st. 2 and 3 with čl. 17 st. 1, 18 and 20 st. 1 (quoted above and in BIH-4435). -/
def foreignersRight : Norm Claim Ruling :=
  { source := federal "čl. 9 st. 2"
    enacted := 20220709
    scope := fun s => s.motherCitizen = false ∧ s.permanentStay = true ∧ s.motherResident = true ∧ s.paidInCountryOfOrigin = false ∧
      unemployedMother s ∧ sameRight.Holds s
    deontic := .duty fun _ r => r.federalAid = true }

/-- A citizen of Serbia with permanent stay who has lived in Livno for six years with the child's father, also a citizen of Serbia, is registered with
the employment service and receives nothing for the birth in Serbia. -/
def witness : Claim :=
  { motherCitizen := false, motherResident := true, motherMonths := 72, fatherCitizen := false, fatherMonths := 72, employed := false
    unemploymentShown := true, rightEnded := false, permanentStay := true, paidInCountryOfOrigin := false }

/-- If the agreement with her country regulates the same right, the federal law has the aid recognised. Neither parent is a citizen of BiH, so the
decision has it refused, however long they have lived there. -/
theorem conflict (h : Determined [sameRight] witness) : GenuineConflict foreignersRight cantonalConditions :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, ⟨rfl, rfl, rfl⟩, h sameRight (List.mem_singleton.mpr rfl)⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ ⟨h1, h2⟩ => by have := h2 h1; simp [meetsCantonal, witness] at this⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Other readings and controls -/

/-- Without an agreement on the same right the federal law gives a foreigner nothing here, and nothing collides. -/
theorem no_collision_without_agreement (s : Claim) (h : ¬ sameRight.Holds s) : ¬ Collide foreignersRight cantonalConditions s :=
  fun ⟨ha, _⟩ => h ha.1.2.2.2.2.2

/-- If OD čl. 3 governed only a further right of the canton, nothing would collide (as in BIH-4435). -/
theorem no_collision_if_additional (s : Claim) :
    ¬ Collide foreignersRight (cantonalConditionsWith fun r => r.additional = true) s :=
  fun ⟨_, _, h⟩ => h { federalAid := true, additional := false } ⟨rfl, fun h => absurd h Bool.false_ne_true⟩

/-- OD čl. 3 with the equal treatment of the agreement read into it: an agreement on the same right stands for citizenship. -/
def conditionsWithTreaty : Norm Claim Ruling :=
  { cantonalConditions with
    deontic := .duty fun s r => r.federalAid = true → meetsCantonal s ∨ (sameRight.Holds s ∧ 36 ≤ s.motherMonths) }

/-- On that reading nothing collides for a foreign mother who has lived in the canton for three years. -/
theorem no_collision_if_treaty_read_in (s : Claim) (hm : 36 ≤ s.motherMonths) : ¬ Collide foreignersRight conditionsWithTreaty s :=
  fun ⟨ha, _, h⟩ => h { federalAid := true, additional := false } ⟨rfl, fun _ => Or.inr ⟨ha.1.2.2.2.2.2, hm⟩⟩

/-- A mother under international protection: what is granted under the state rulebook 43/17, and under OD. -/
structure ProtectedRuling where
  underRulebook : Bool
  underDecision : Bool

/-- Granting the rulebook's aid and refusing the decision's honours both, for any conditions OD sets. -/
theorem no_collision_under_protection (meetsDecision : Prop) :
    ∃ r : ProtectedRuling, r.underRulebook = true ∧ (r.underDecision = true → meetsDecision) :=
  ⟨{ underRulebook := true, underDecision := false }, rfl, fun h => absurd h Bool.false_ne_true⟩

end BihLaw.Findings.Bih4436
