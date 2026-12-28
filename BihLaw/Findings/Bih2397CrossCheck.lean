import BihLaw.Findings.Bih2396CrossCheck

/-!
# BIH-2397, cross-check (MH-2199)

Second formalization, written from the articles before the first one was opened.

* Zakon o zaštiti zdravlja bilja (23/03), čl. 84 st. 2: the responsible person of a legal person is fined 1.500 to
  40.000 KM for a misdemeanour of st. 1.
* State Zakon o prekršajima, čl. 19 st. 3: a law may lay down at most 20.000 KM for a responsible person
  (`Bih2396CrossCheck.maxFine`, with the reading of čl. 19 explained there).
-/

namespace BihLaw.Findings.Bih2397CrossCheck

open BihLaw.Patterns BihLaw.Findings.Bih2396CrossCheck

/-- The fact čl. 84 st. 2 asks for. -/
structure Plant where
  /-- The legal person committed a misdemeanour of čl. 84 st. 1 ('za prekršaj iz stava 1.'). -/
  misdemeanour84 : Bool

/-- čl. 84 st. 2: 'Odgovornom licu pravnog lica izriče se novčana kazna od 1.500 KM do 40.000 KM za prekršaj iz stava 1.'
Conditions: a responsible person of a legal person; a misdemeanour of st. 1; it stands in a law; a fine is imposed
('izriče se'). 23/03 was published on 7 August 2003 and came into force on the eighth day (čl. 94). -/
def plantFine : Norm (Case Plant) Fine :=
  { source :=
      { jurisdiction := .state, rank := .law
        act := "Zakon o zaštiti zdravlja bilja"
        gazette := "Službeni glasnik BiH 23/03"
        article := "čl. 84 st. 2" }
    enacted := 20030815
    scope := fun s => s.offender = .odgovornoLice ∧ s.byLaw = true ∧ s.imposing = true ∧ s.facts.misdemeanour84 = true
    deontic := .permission fun _ c => km 1500 ≤ c ∧ c ≤ km 40000 }

/-- The director of a company that brought plants in without reporting the consignment (čl. 84 st. 1 tač. l). -/
def witness : Case Plant :=
  { offender := .odgovornoLice, byLaw := true, taxOrCustoms := false, imposing := true, facts := ⟨true⟩ }

theorem collide : Collide plantFine maxFine witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl⟩, by simp [plantFine]⟩, ⟨⟨rfl, by decide⟩, by simp [maxFine, taxFines, witness]⟩, ?_⟩
  exact ⟨km 40000, by decide, by show ¬ (km 40000 ≤ highest .odgovornoLice); decide⟩

theorem plant_narrower : MoreSpecific plantFine maxFine := by
  refine ⟨fun t h => ⟨h.2.1, by rw [h.1]; decide⟩, ⟨{ witness with offender := .pravnoLice }, ⟨rfl, by decide⟩, ?_⟩⟩
  intro h
  exact absurd h.1 (by decide)

/-- **The conflict.** The director of a company that did not report a consignment of plants is fined for a misdemeanour of
čl. 84 st. 1. St. 2 allows 40.000 KM; the misdemeanour law stops at 20.000 KM. The plant health law is special and earlier,
the misdemeanour law general and later, and neither says which prevails. -/
theorem conflict : GenuineConflict plantFine maxFine :=
  genuine_of_special_earlier witness collide rfl rfl (by decide) plant_narrower (by decide) (by decide)

/-- Control: if čl. 19 speaks only to whoever lays a fine down, nothing collides. -/
theorem no_conflict_if_legislator_only : ¬ GenuineConflict plantFine (legislatorOnly maxFine) :=
  not_genuine_legislatorOnly fun _ h => h.2.2.1

end BihLaw.Findings.Bih2397CrossCheck
