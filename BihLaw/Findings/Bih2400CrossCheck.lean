import BihLaw.Findings.Bih2396CrossCheck

/-!
# BIH-2400, cross-check (MH-2199)

Second formalization, written from the articles before the first one was opened.

* Zakon o koncesijama Bosne i Hercegovine (32/02, 56/04), čl. 33 st. 3 and 4: a concessionaire is fined 300 to 3.000 KM, and
  400 to 4.000 KM. A concessionaire is a legal person (čl. 28: 'Koncesionar je pravno lice osnovano u skladu sa zakonima
  Bosne i Hercegovine'; also čl. 1 st. 2 and čl. 3), and these are misdemeanours (čl. 33 st. 6, čl. 34).
* State Zakon o prekršajima, čl. 19 st. 2, as replaced by 36/14: at least 500 KM for a legal person
  (`Bih2396CrossCheck.minFine`, with the reading of čl. 19 explained there).

56/04 replaced only čl. 31 st. 2, so the fines keep the date of 32/02.
-/

namespace BihLaw.Findings.Bih2400CrossCheck

open BihLaw.Patterns BihLaw.Findings.Bih2396CrossCheck

/-- The facts čl. 33 st. 3 and 4 ask for. -/
structure Concession where
  /-- The offender is a concessionaire whose concession was given after this law came into force (čl. 3, čl. 32 st. 1). -/
  concessionaire : Bool
  /-- Acts of st. 2 were done on its order, request or instruction (st. 3). -/
  orderedActs : Bool
  /-- It did an act of st. 4, itself or, by st. 5, through someone who acts for it. -/
  act4 : Bool

def concessionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o koncesijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 32/02, 56/04"
    article := article }

/-- čl. 33 st. 3: 'Novčanom kaznom u iznosu od 300 KM do 3.000 KM kaznit će se koncesionar po čijem naređenju, zahtjevu ili
uputstvu su izvršene radnje iz stava 2.' Conditions: a concessionaire, so a legal person; the acts of st. 2 on its order; it
stands in a law; a fine is imposed. 32/02 was published on 7 November 2002 and came into force on the eighth day (čl. 36). -/
def orderFine : Norm (Case Concession) Fine :=
  { source := concessionSource "čl. 33 st. 3"
    enacted := 20021115
    scope := fun s => s.offender = .pravnoLice ∧ s.facts.concessionaire = true ∧ s.byLaw = true ∧ s.imposing = true ∧
      s.facts.orderedActs = true
    deontic := .permission fun _ c => km 300 ≤ c ∧ c ≤ km 3000 }

/-- čl. 33 st. 4: 'Novčanom kaznom u iznosu od 400 KM do 4.000 KM kaznit će se koncesionar, koji: a) prekrši neku odredbu
ovog zakona, b) ako počini neko djelo koje ovaj zakon zabranjuje, c) propusti ili odbije da obavi neku dužnost …, ili d)
propusti ili odbije da izvrši zahtjev ili nalog koji izda Komisija ili presudu nadležnog suda.' -/
def breachFine : Norm (Case Concession) Fine :=
  { source := concessionSource "čl. 33 st. 4"
    enacted := 20021115
    scope := fun s => s.offender = .pravnoLice ∧ s.facts.concessionaire = true ∧ s.byLaw = true ∧ s.imposing = true ∧
      s.facts.act4 = true
    deontic := .permission fun _ c => km 400 ≤ c ∧ c ≤ km 4000 }

/-- A concessionaire told its staff not to hand over a document this law requires (čl. 33 st. 2 tač. b, st. 3). -/
def witness : Case Concession :=
  { offender := .pravnoLice, byLaw := true, taxOrCustoms := false, imposing := true, facts := ⟨true, true, false⟩ }

/-- A concessionaire that carries on a business its contract does not name (čl. 30 st. 2, čl. 33 st. 4 tač. a). -/
def breachWitness : Case Concession :=
  { offender := .pravnoLice, byLaw := true, taxOrCustoms := false, imposing := true, facts := ⟨true, false, true⟩ }

theorem collide : Collide orderFine minFine witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl, rfl⟩, by simp [orderFine]⟩, ⟨trivial, by simp [minFine, taxFines, witness]⟩, ?_⟩
  exact ⟨km 300, by decide, by show ¬ (lowest .pravnoLice ≤ km 300); decide⟩

/-- **The conflict.** On a concessionaire's order its staff withhold a document. Čl. 33 st. 3 allows a fine of 300 KM; the
misdemeanour law allows none under 500 KM for a legal person. The concessions law is special and earlier, the limit of 36/14
general and later, and neither says which prevails. -/
theorem conflict : GenuineConflict orderFine minFine := by
  refine genuine_of_special_earlier witness collide rfl rfl (by decide) ⟨fun _ _ => trivial, ?_⟩ (by decide) (by decide)
  exact ⟨breachWitness, trivial, fun h => absurd h.2.2.2.2 (by decide)⟩

/-- The same for st. 4: a concessionaire carries on a business its contract does not name; 400 KM is allowed. -/
theorem conflict_breach : GenuineConflict breachFine minFine := by
  refine genuine_of_special_earlier breachWitness ?_ rfl rfl (by decide) ⟨fun _ _ => trivial, ?_⟩ (by decide) (by decide)
  · refine ⟨⟨⟨rfl, rfl, rfl, rfl, rfl⟩, by simp [breachFine]⟩,
      ⟨trivial, by simp [minFine, taxFines, breachWitness]⟩, ?_⟩
    exact ⟨km 400, by decide, by show ¬ (lowest .pravnoLice ≤ km 400); decide⟩
  · exact ⟨witness, trivial, fun h => absurd h.2.2.2.2 (by decide)⟩

/-- Control: if čl. 19 speaks only to whoever lays a fine down, nothing collides. -/
theorem no_conflict_if_legislator_only :
    ¬ GenuineConflict orderFine (legislatorOnly minFine) ∧ ¬ GenuineConflict breachFine (legislatorOnly minFine) :=
  ⟨not_genuine_legislatorOnly fun _ h => h.2.2.2.1, not_genuine_legislatorOnly fun _ h => h.2.2.2.1⟩

end BihLaw.Findings.Bih2400CrossCheck
