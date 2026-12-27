import BihLaw.Defeasible

/-!
# BIH-3720 (rejected): the list for the conciliation council of Kanton Sarajevo: the cantonal minister's (Zakon o radu u Kantonu Sarajevo čl. 11) or the federal minister's (FBiH Zakon o mirnom rješavanju radnih sporova čl. 9, 33)

Formalized in MH-2460.

* KS čl. 10: in a collective dispute, 'ako strane nisu dogovorile način mirnog rješavanja spora imenuje se' a council. Čl. 11 st. 1: its third member is chosen 'sa liste
  koju utvrđuje ministar Kantonalnog ministarstva'.
* FBiH law 49/21 čl. 9 st. 1: the third member 'sa Liste koju utvrđuje … federalni ministar', for the council of the Federation. Čl. 10: 'Formiranje mirovnog vijeća za
  područje kantona, njegov sastav, način rada i druga pitanja koja se odnose na rad tog vijeća uređuju se propisom kantona.' Čl. 33: 'Do donošenja propisa iz člana 10. …
  ovog zakona na formiranje mirovnog i arbitražnog vijeća za područje kantona, njegov sastav, … primjenjuju se odredbe ovog zakona.'
* FBiH Zakon o radu (26/16) čl. 152, which 49/21 čl. 32 ended with čl. 150 to 155, had said the same as čl. 10: 'uređuju se propisom kantona.'

**The reading taken.** Čl. 33 fills a gap: it reaches the canton's council only where no cantonal regulation on it exists. It is written as the exception of the
federal rule. The law of 2000 regulates just what čl. 10 names, the forming and composition of the council; čl. 10 repeats the clause of 26/16 čl. 152 under which such
regulations already stood, and 49/21 ends articles of the federal labour law only. So where the cantonal article applies, the gap is filled, and nothing collides (`not_genuine`).
If the cantonal law no longer governs, the federal rule applies alone. The doubt whether it governs therefore changes nothing here.

**This is an inference, not a clause.** 'Do donošenja propisa iz člana 10. … ovog zakona' can also mean only a regulation adopted after 49/21. Then the federal list
applies beside the cantonal one until such a regulation comes, and the two collide where nobody is on both lists (`conflict_if_only_later_regulation`).
-/

namespace BihLaw.Findings.Bih3720

open BihLaw

/-- A dispute for which a council of Kanton Sarajevo is formed after 1. 7. 2021. People are numbered. -/
structure Case where
  collective : Bool
  /-- The parties agreed on another peaceful way (KS čl. 10). -/
  otherWayAgreed : Bool
  /-- The cantonal labour law of 2000 governs. -/
  law2000Governs : Bool
  /-- The canton adopted a regulation on the council after the federal law 49/21. -/
  laterRegulation : Bool
  onCantonalList : Nat → Bool
  onFederalList : Nat → Bool

def cantonal : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o radu u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 19/00", article := "čl. 11 st. 1" }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o mirnom rješavanju radnih sporova",
    gazette := "Službene novine Federacije BiH 49/21", article := article }

/-- KS čl. 11 st. 1 with čl. 10. Conditions: the law governs and no later regulation took its place, a collective dispute, no other way agreed. Compliant: a third member
from the cantonal list. -/
def cantonalList : Norm Case Nat :=
  { source := cantonal
    enacted := 20000922
    scope := fun s => s.law2000Governs = true ∧ s.laterRegulation = false ∧ s.collective = true ∧ s.otherWayAgreed = false
    deontic := .duty fun s p => s.onCantonalList p = true }

/-- 49/21 čl. 33 with čl. 9 st. 1. Compliant: a third member from the federal list. Exception ('Do donošenja propisa iz člana 10.'): a cantonal regulation on the
council exists, the law of 2000 or a later one. -/
def federalList : Norm Case Nat :=
  { source := federal "čl. 9 st. 1, čl. 33"
    enacted := 20210701
    scope := fun _ => True
    exceptions := [{ source := federal "čl. 33", holds := fun s => s.law2000Governs = true ∨ s.laterRegulation = true }]
    deontic := .duty fun s p => s.onFederalList p = true }

/-- Wherever the cantonal article applies, the canton has a regulation on the council, and the federal rules stand back. -/
theorem no_collision (s : Case) : ¬ Collide cantonalList federalList s :=
  fun h => not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, Or.inl h.1.1.1⟩ h

theorem not_genuine : ¬ GenuineConflict cantonalList federalList :=
  fun ⟨s, h, _⟩ => no_collision s h

/-- Reading not taken: only a regulation adopted after 49/21 ends the interim rule. -/
def federalListUntilNew : Norm Case Nat :=
  { federalList with exceptions := [{ source := federal "čl. 33", holds := fun s => s.laterRegulation = true }] }

/-- A dispute over a branch agreement for the canton; person 1 is on the cantonal list only, person 2 on the federal list only. -/
def dispute : Case :=
  { collective := true, otherWayAgreed := false, law2000Governs := true, laterRegulation := false
    onCantonalList := fun p => p == 1, onFederalList := fun p => p == 2 }

/-- On that reading the lists collide where nobody is on both. -/
theorem conflict_if_only_later_regulation : GenuineConflict cantonalList federalListUntilNew := by
  refine ⟨dispute, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ⟨trivial, by simp [federalListUntilNew, dispute]⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩
  rintro p ⟨h1, h2⟩
  have h1' : p = 1 := by simpa [dispute] using h1
  have h2' : p = 2 := by simpa [dispute] using h2
  omega

end BihLaw.Findings.Bih3720
