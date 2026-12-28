import BihLaw.Findings.Bih2396CrossCheck

/-!
# BIH-2399, cross-check (MH-2199)

Second formalization, written from the articles before the first one was opened.

* Zakon o zaštiti i dobrobiti životinja (25/09, 9/18), čl. 42 st. 1: a legal person is fined 200 to 200.000 KM; čl. 41: the
  keeper of an animal, by čl. 2 tač. e a natural or a legal person, is fined 30 to 10.000 KM.
* State Zakon o prekršajima, čl. 19 st. 2, as replaced by 36/14: at least 500 KM for a legal person
  (`Bih2396CrossCheck.minFine`, with the reading of čl. 19 explained there).

9/18 changed only čl. 9 and 43, so both fines keep the date of 25/09 and are older than the limit.

**Čl. 41 and specialis.** Čl. 41 covers natural persons too. It is narrower than čl. 19 st. 2 when that paragraph is taken
whole, as one rule with an amount for each kind of offender (`conflict_keeper`). If only its amount for legal persons were
compared, the conditions would cross and the later limit would prevail (`keeper_settled_if_split`). Čl. 42 st. 1 speaks only
of legal persons and is narrower either way (`conflict`, `conflict_if_split`): the finding rests on it.
-/

namespace BihLaw.Findings.Bih2399CrossCheck

open BihLaw.Patterns BihLaw.Findings.Bih2396CrossCheck

/-- The facts čl. 41 and 42 ask for. -/
structure Animal where
  /-- The offender keeps the animal ('imalac životinje', čl. 2 tač. e). -/
  keeper : Bool
  /-- An act listed in čl. 41. -/
  act41 : Bool
  /-- An act listed in čl. 42 st. 1. -/
  act42 : Bool

def animalSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o zaštiti i dobrobiti životinja"
    gazette := "Službeni glasnik BiH 25/09, 9/18"
    article := article }

/-- čl. 42 st. 1: 'Novčanom kaznom u iznosu od 200,00 KM do 200.000,00 KM kaznit će se za prekršaj pravno lice ako: …'.
Conditions: a legal person; an act of the list; it stands in a law; a fine is imposed. 25/09 was published on 31 March 2009
and came into force on the eighth day (čl. 44). -/
def legalPersonFine : Norm (Case Animal) Fine :=
  { source := animalSource "čl. 42 st. 1"
    enacted := 20090408
    scope := fun s => s.offender = .pravnoLice ∧ s.byLaw = true ∧ s.imposing = true ∧ s.facts.act42 = true
    deontic := .permission fun _ c => km 200 ≤ c ∧ c ≤ km 200000 }

/-- For a legal person, čl. 42 st. 1 has the range for the acts that both lists name (čl. 3, 4, 7 …). -/
def legalPersonsOwnRange : Exception (Case Animal) :=
  { source := animalSource "čl. 42 st. 1", holds := fun s => s.offender = .pravnoLice ∧ s.facts.act42 = true }

/-- čl. 41: 'Novčanom kaznom u iznosu od 30,00 KM do 10.000,00 KM kaznit će se za prekršaj imalac životinje ako: …', read
with čl. 2 tač. e: 'imalac ili vlasnik životinje je fizičko ili pravno lice koje je vlasnik životinje, ili bilo koje drugo
lice …'. -/
def keeperFine : Norm (Case Animal) Fine :=
  { source := animalSource "čl. 41"
    enacted := 20090408
    scope := fun s => s.facts.keeper = true ∧ s.byLaw = true ∧ s.imposing = true ∧ s.facts.act41 = true
    exceptions := [legalPersonsOwnRange]
    deontic := .permission fun _ c => km 30 ≤ c ∧ c ≤ km 10000 }

/-- A company that sells pets contrary to čl. 9 (čl. 42 st. 1 tač. d). -/
def witness : Case Animal :=
  { offender := .pravnoLice, byLaw := true, taxOrCustoms := false, imposing := true, facts := ⟨true, false, true⟩ }

/-- A company that keeps an animal and does not feed it as čl. 5 asks (čl. 41 tač. c, an act čl. 42 does not list). -/
def keeperWitness : Case Animal :=
  { offender := .pravnoLice, byLaw := true, taxOrCustoms := false, imposing := true, facts := ⟨true, true, false⟩ }

theorem collide : Collide legalPersonFine minFine witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl⟩, by simp [legalPersonFine]⟩, ⟨trivial, by simp [minFine, taxFines, witness]⟩, ?_⟩
  exact ⟨km 200, by decide, by show ¬ (lowest .pravnoLice ≤ km 200); decide⟩

/-- **The conflict.** A company sells pets contrary to čl. 9. Čl. 42 st. 1 allows a fine of 200 KM; the misdemeanour law
allows none under 500 KM for a legal person. The animal welfare law is special and earlier, the limit of 36/14 general and
later, and neither says which prevails. -/
theorem conflict : GenuineConflict legalPersonFine minFine := by
  refine genuine_of_special_earlier witness collide rfl rfl (by decide) ⟨fun _ _ => trivial, ?_⟩ (by decide) (by decide)
  exact ⟨keeperWitness, trivial, fun h => absurd h.2.2.2 (by decide)⟩

/-- The same for čl. 41: a company keeps an animal and does not feed it. 30 KM is allowed there, 500 KM the least here. -/
theorem conflict_keeper : GenuineConflict keeperFine minFine := by
  refine genuine_of_special_earlier keeperWitness ?_ rfl rfl (by decide) ⟨fun _ _ => trivial, ?_⟩ (by decide) (by decide)
  · refine ⟨⟨⟨rfl, rfl, rfl, rfl⟩, by simp [keeperFine, legalPersonsOwnRange, keeperWitness]⟩,
      ⟨trivial, by simp [minFine, taxFines, keeperWitness]⟩, ?_⟩
    exact ⟨km 30, by decide, by show ¬ (lowest .pravnoLice ≤ km 30); decide⟩
  · exact ⟨witness, trivial, fun h => absurd h.2.2.2 (by decide)⟩

/-- Control: if čl. 19 speaks only to whoever lays a fine down, nothing collides. -/
theorem no_conflict_if_legislator_only :
    ¬ GenuineConflict legalPersonFine (legislatorOnly minFine) ∧ ¬ GenuineConflict keeperFine (legislatorOnly minFine) :=
  ⟨not_genuine_legislatorOnly fun _ h => h.2.2.1, not_genuine_legislatorOnly fun _ h => h.2.2.1⟩

/-- Čl. 19 st. 2 cut to its amount for legal persons. -/
def minFineLegalPersons : Norm (Case Animal) Fine :=
  { minFine with scope := fun s => s.offender = .pravnoLice }

/-- Čl. 42 st. 1 is still the narrower rule then. -/
theorem conflict_if_split : GenuineConflict legalPersonFine minFineLegalPersons := by
  refine genuine_of_special_earlier witness ⟨collide.1, ⟨rfl, collide.2.1.2⟩, collide.2.2⟩ rfl rfl (by decide)
    ⟨fun _ h => h.1, ?_⟩ (by decide) (by decide)
  exact ⟨keeperWitness, rfl, fun h => absurd h.2.2.2 (by decide)⟩

/-- Control: čl. 41 then crosses with it (a natural person who keeps an animal), and the later limit prevails. -/
theorem keeper_settled_if_split : Settled minFineLegalPersons keeperFine := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    exact absurd (h.2.2.1 { keeperWitness with offender := .fizickoLice } ⟨rfl, rfl, rfl, rfl⟩) (by
      show ¬ (Offender.fizickoLice = Offender.pravnoLice); decide)
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.2.1 (by decide)
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih2399CrossCheck
