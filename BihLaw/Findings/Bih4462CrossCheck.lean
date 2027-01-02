import BihLaw.Defeasible

/-!
# BIH-4462, cross-check (MH-3968)

Second formalization, written without reading `BihLaw.Findings.Bih4462` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-3968 and the texts in `corpus/`.

**Canton, čl. 132.** St. 1: "Prava utvrđena ovim zakonom, ostvaruju i koriste državljani Bosne i Hercegovine sa prebivalištem u
Županiji …, ako ovim Zakonom nije drukčije uređeno." St. 2: "Državljani Bosne i Hercegovine koji nisi [nisu] državljani
Federacije, ostvaruju prava utvrđena ovim Zakonom, ako po istom osnovu ne ostvaruje prava u drugom entitetu čiji su državljani i
ako taj entitet, ta prava osigurava i za državljane Federacije Bosne i Hercegovine."

**Federation, čl. 12 st. 1.** "Prava utvrđena ovim zakonom ostvaruju i koriste državljani Bosne i Hercegovine, sa prebivalištem na
području Federacije." St. 2: the request after six months of residence. Entity citizenship is no condition.

**Such a person exists.** Moving to the other entity changes entity citizenship only "ako to lice želi" (state law on citizenship
čl. 29). Whether Republika Srpska gives citizens of the Federation the same rights is a fact of the situation here; its law on civilian
victims of war (čl. 1 st. 2) speaks of "држављани Републике Српске".

**St. 2 as a condition.** St. 1 reserves what the law regulates otherwise, and st. 2 is that rule for citizens of BiH who are not
citizens of the Federation. It names no residence, so it could also be read as a further right for those st. 1 leaves out:
`none_if_further_right`.

**The same rights.** Canton čl. 135 and federal čl. 11 name the same benefits, and the canton regulates them beside the Federation and may
widen them (federal čl. 3, 4, 11 st. 2, 56). `conflict` reads them as one right; no clause says so, and
`none_if_separate_rights` is the other reading.
-/

namespace BihLaw.Findings.Bih4462CrossCheck

open BihLaw

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26",
    article := article }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- A civilian wounded in the war who claims personal disability allowance. -/
structure Situation where
  citizenOfBiH : Bool
  citizenOfFederation : Bool
  residesInCanton : Bool
  /-- full months of residence in the Federation before the request (federal čl. 12 st. 2) -/
  monthsInFederation : Nat
  /-- civilian wounded between 30. 4. 1991 and 14. 2. 1996 (federal čl. 8 st. 1, 10 st. 1 a) -/
  woundedCivilian : Bool
  /-- percentage of damage to the organism -/
  damage : Nat
  /-- day of the request, `YYYYMMDD` -/
  filed : Nat
  /-- rights on the same ground in the other entity (canton čl. 132 st. 2), or the same right under other rules (federal čl. 6) -/
  rightsElsewhere : Bool
  /-- the other entity gives these rights to citizens of the Federation too (canton čl. 132 st. 2) -/
  reciprocity : Bool
  /-- finally convicted of an offence of federal čl. 13 st. 1 -/
  convicted : Bool

/-- What the decision grants: a right under the federal law, a right under the cantonal law, or neither. -/
structure Grant where
  federal : Bool
  cantonal : Bool

/-- Whether the cantonal law's "prava utvrđena ovim Zakonom" are granted. If its chapter III regulates the federal rights
(`same`), a grant of these counts too; if its rights are separate ones, only its own do. -/
def GrantsCantonal (same : Bool) (c : Grant) : Prop := c.cantonal = true ∨ (same = true ∧ c.federal = true)

/-- Federal čl. 12 st. 1 and 2, with the conditions of the allowance (čl. 6, 8, 10, 13, 18, 20 st. 1, 58). It allows the
federal right to be granted and says nothing of a cantonal one. -/
def everyCitizen : Norm Situation Grant :=
  { source := federalSource "čl. 12 st. 1, 2", enacted := 20230817,
    scope := fun s => s.citizenOfBiH = true ∧ s.residesInCanton = true ∧ 6 ≤ s.monthsInFederation ∧ s.woundedCivilian = true ∧
      60 ≤ s.damage ∧ 20240101 ≤ s.filed ∧ s.filed ≤ 20240217 ∧ s.rightsElsewhere = false ∧ s.convicted = false,
    deontic := .permission fun _ c => c.federal = true ∧ c.cantonal = false }

/-- Canton čl. 132 st. 2, the two conditions for a citizen of BiH who is not a citizen of the Federation. -/
def reciprocityRule (same : Bool) : Norm Situation Grant :=
  { source := cantonSource "čl. 132 st. 2", enacted := 20020105,
    scope := fun s => s.citizenOfBiH = true ∧ s.citizenOfFederation = false,
    deontic := .duty fun s c => GrantsCantonal same c → s.rightsElsewhere = false ∧ s.reciprocity = true }

/-- A citizen of BiH and of Republika Srpska wounded as a civilian in 1993, 70 % damage, resident in Ljubuški for ten years, without
rights in Republika Srpska, which does not give them to citizens of the Federation. They file on 15. 1. 2024. -/
def witness : Situation := ⟨true, false, true, 120, true, 70, 20240115, false, false, false⟩

theorem conflict : GenuineConflict everyCitizen (reciprocityRule true) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ⟨true, false⟩, ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne ?_ (fun h => h) (fun h => h)⟩
  · simp [everyCitizen, witness]
  · simp [reciprocityRule, witness]
  · intro h
    have := (h (Or.inr ⟨rfl, rfl⟩)).2
    simp [witness] at this
  · simp [everyCitizen, reciprocityRule, cantonSource, federalSource]

/-! ## Controls -/

/-- Where the other entity gives the same to citizens of the Federation, nothing collides. -/
theorem none_with_reciprocity (s : Situation) (h : s.reciprocity = true) :
    ¬ Collide everyCitizen (reciprocityRule true) s := by
  intro ⟨ha, _, c, _, hn⟩
  exact hn fun _ => ⟨ha.1.2.2.2.2.2.2.2.1, h⟩

/-- A reading not taken: st. 2 only adds a right for those whom st. 1 leaves out, and a resident citizen of BiH has the rights by
st. 1 whatever the entity citizenship. -/
theorem none_if_further_right :
    ¬ GenuineConflict everyCitizen
      { reciprocityRule true with deontic := .duty fun s c => GrantsCantonal true c →
          (s.citizenOfBiH = true ∧ s.residesInCanton = true) ∨ (s.rightsElsewhere = false ∧ s.reciprocity = true) } := by
  intro ⟨s, h⟩
  obtain ⟨c, _, hn⟩ := h.1.2.2
  exact hn fun _ => Or.inl ⟨h.1.1.1.1, h.1.1.1.2.1⟩

/-- The other reading: the cantonal law limits only its own rights, and the federal right is granted beside them. -/
theorem none_if_separate_rights :
    ¬ GenuineConflict everyCitizen (reciprocityRule false) := by
  intro ⟨s, h⟩
  obtain ⟨c, hp, hn⟩ := h.1.2.2
  apply hn
  intro hg
  rcases hg with hg | hg
  · rw [hp.2] at hg
    cases hg
  · cases hg.1

end BihLaw.Findings.Bih4462CrossCheck
