import BihLaw.Defeasible

/-!
# BIH-4191, second formalization (MH-3940)

Written from the claim and the articles alone: the RS pardon law (31/25) and the Constitution of Republika Srpska.

The Constitution says the President of the Republic "daje pomilovanja", without a limit and without a reference to a law. The pardon
law says for which offences, measures, convictions and times a pardon may not be given. The result rests on one reading: that the
item gives the President the decision in every case, and does not only name the organ that decides within the law. Signs for it:
the next item speaks of decorations "utvrđena zakonom", čl. 80 st. 3 tač. 1 of "u skladu sa … zakonom", and this item of neither. A sign
against it: čl. 68 tač. 10 has the Republic regulate "organizaciju, nadležnosti i rad državnih organa". Both readings are proved.
-/

namespace BihLaw.Findings.Bih4191CrossCheck

inductive Offence where
  /-- "геноцид, ратни злочин, злочин против човјечности" -/
  | genocideOrWarCrimeOrCrimeAgainstHumanity
  /-- Krivični zakonik čl. 172, 175, 180 -/
  | childIntercourseOrPornographyOrProstitution
  /-- Krivični zakonik, chapter XXIII -/
  | terrorism
  /-- another offence against the sexual integrity of a child (čl. 6 st. 2 only) -/
  | otherAgainstChildsSexualIntegrity
  | other
  deriving Repr, DecidableEq

/-- What the person was sentenced to and what the President is asked to do. -/
structure Situation where
  offence : Offence
  /-- finally sentenced by a court in RS (čl. 2 st. 2 tač. 1, čl. 8 st. 1) -/
  finalRsSentence : Bool
  /-- "казна доживотног затвора" -/
  lifeSentence : Bool
  yearsServed : Nat
  /-- one of the security measures named in čl. 4 st. 2 was ordered (treatment, ban on approaching, removal from the home …) -/
  protectedMeasure : Bool
  deriving Repr, DecidableEq

/-- The forms of čl. 3 st. 1, or no pardon. -/
inductive Decision where
  | none
  /-- tač. 1: full or partial release from serving the sentence -/
  | remit
  /-- tač. 2: a milder sentence or a suspended one -/
  | commute
  /-- tač. 3: "одређује брисање осуде" -/
  | deleteConviction
  /-- tač. 4: a legal consequence of the conviction ended or shortened -/
  | endLegalConsequence
  /-- tač. 4: a security measure named in čl. 4 st. 2 ended or shortened -/
  | endProtectedMeasure
  /-- tač. 4: another security measure ended or shortened -/
  | endOtherMeasure
  deriving Repr, DecidableEq

def pardonLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o pomilovanju"
    gazette := "Službeni glasnik Republike Srpske 31/25", article }

def rsConstitution (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, \
26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05, 48/11"
    article }

/-- Čl. 80 st. 1: "Predsjednik Republike: … 5) daje pomilovanja;". Čl. 80 lists the President's powers as their own acts; the item has
no condition and does not send to a law. What a pardon is, is taken from čl. 3 st. 1 of the pardon law, which the Krivični zakonik
čl. 101 st. 1 has in the same words; `Decision.none` is no pardon. The situation is a final sentence of a court in RS: without one
there is nothing for this President to pardon. -/
def president : Norm Situation Decision :=
  { source := rsConstitution "čl. 80 st. 1 tač. 5"
    scope := fun s => s.finalRsSentence = true
    deontic := .permission fun s d => d ≠ .none ∧ (d = .endProtectedMeasure → s.protectedMeasure = true) }

/-- Čl. 4 st. 1: "Помиловање се не може дати за кривична дјела геноцида, ратног злочина, злочина против човјечности, нити за … обљуба са
дјететом млађим од петнаест година (члан 172), искориштавање дјеце за порнографију (члан 175), навођење дјетета на проституцију (члан
180), као и за кривична дјела из Главе XXIII". Every form of čl. 3 is a pardon. -/
def excludedOffence : Norm Situation Decision :=
  { source := pardonLaw "čl. 4 st. 1"
    scope := fun s => s.finalRsSentence = true ∧
      (s.offence = .genocideOrWarCrimeOrCrimeAgainstHumanity ∨
        s.offence = .childIntercourseOrPornographyOrProstitution ∨ s.offence = .terrorism)
    deontic := .duty fun _ d => d = .none }

/-- Čl. 4 st. 2: "Помиловањем се не може укинути нити изрећи краће трајање мјере безбједности обавезно психијатријско лијечење и чување
у здравственој установи, … као и удаљење из заједничког домаћинства." Whatever the offence. -/
def excludedMeasure : Norm Situation Decision :=
  { source := pardonLaw "čl. 4 st. 2"
    scope := fun s => s.finalRsSentence = true ∧ s.protectedMeasure = true
    deontic := .duty fun _ d => d ≠ .endProtectedMeasure }

/-- Čl. 6 st. 2: "Помиловањем се не може брисати осуда на казну доживотног затвора и осуда за кривично дјело учињено на штету полног
интегритета дјетета." Two kinds of conviction, each protected. -/
def protectedConviction : Norm Situation Decision :=
  { source := pardonLaw "čl. 6 st. 2"
    scope := fun s => s.finalRsSentence = true ∧
      (s.lifeSentence = true ∨ s.offence = .childIntercourseOrPornographyOrProstitution ∨
        s.offence = .otherAgainstChildsSexualIntegrity)
    deontic := .duty fun _ d => d ≠ .deleteConviction }

/-- Čl. 8 st. 2: "Лицу које је осуђено на казну доживотног затвора помиловање се не може дати прије него што је издржало двадесет пет
година затвора." -/
def lifeBefore25 : Norm Situation Decision :=
  { source := pardonLaw "čl. 8 st. 2"
    scope := fun s => s.finalRsSentence = true ∧ s.lifeSentence = true ∧ s.yearsServed < 25
    deontic := .duty fun _ d => d = .none }

/-- Neither text gives way to the other: the law and the Constitution have different ranks, and neither has a clause. -/
theorem unsettled {d : Norm Situation Decision} (hr : d.source.rank = .law) (hy : ∀ src, ¬ d.yields src) :
    ¬ Settled president d ∧ ¬ Settled d president :=
  unsettled_of_rank_ne (by rw [hr]; decide) (fun h => h) (hy _)

/-- A court in RS has finally sentenced someone to three years for an offence of čl. 175. After two years the person is dying, and
the President wants to remit the rest. -/
def witness : Situation :=
  { offence := .childIntercourseOrPornographyOrProstitution, finalRsSentence := true, lifeSentence := false
    yearsServed := 2, protectedMeasure := false }

/-- **BIH-4191.** The Constitution lets the President remit the rest of the sentence, čl. 4 st. 1 of the law forbids every pardon. -/
theorem conflict : GenuineConflict president excludedOffence :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inl rfl)⟩,
      .remit, ⟨by decide, by decide⟩, by intro h; cases h⟩,
    unsettled rfl (fun _ h => h)⟩

/-- Čl. 6 st. 2: the same person's conviction is to be deleted. -/
theorem conflict_deletion : GenuineConflict president protectedConviction :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inl rfl)⟩,
      .deleteConviction, ⟨by decide, by decide⟩, fun h => h rfl⟩,
    unsettled rfl (fun _ h => h)⟩

/-- Čl. 4 st. 2: a theft by a person ordered to be treated for addiction; the treatment is to be ended. -/
theorem conflict_measure : GenuineConflict president excludedMeasure :=
  ⟨{ witness with offence := .other, protectedMeasure := true },
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      .endProtectedMeasure, ⟨by decide, by intro _; rfl⟩, fun h => h rfl⟩,
    unsettled rfl (fun _ h => h)⟩

/-- Čl. 8 st. 2: a life sentence for another offence, twenty years of it served; it is to be commuted. -/
theorem conflict_life : GenuineConflict president lifeBefore25 :=
  ⟨{ witness with offence := .other, lifeSentence := true, yearsServed := 20 },
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
      .commute, ⟨by decide, by decide⟩, by intro h; cases h⟩,
    unsettled rfl (fun _ h => h)⟩

/-- The Constitution is the norm to apply (čl. 108 st. 1). -/
theorem constitution_first : PrevailsBy .superior president excludedOffence :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- What the pardon law leaves to the President. -/
def Lawful (s : Situation) (d : Decision) : Prop :=
  (excludedOffence.scope s → d = .none) ∧ (excludedMeasure.scope s → d ≠ .endProtectedMeasure) ∧
    (protectedConviction.scope s → d ≠ .deleteConviction) ∧ (lifeBefore25.scope s → d = .none)

/-- The reading not taken: the item only names the organ, which gives pardons within the law (čl. 68 tač. 10). -/
def presidentWithinLaw : Norm Situation Decision := { president with deontic := .permission Lawful }

/-- Control: on that reading no provision of the law collides with the Constitution. -/
theorem no_conflict_within_law :
    ¬ GenuineConflict presidentWithinLaw excludedOffence ∧ ¬ GenuineConflict presidentWithinLaw excludedMeasure ∧
      ¬ GenuineConflict presidentWithinLaw protectedConviction ∧ ¬ GenuineConflict presidentWithinLaw lifeBefore25 :=
  ⟨fun ⟨_, ⟨_, hd, _, ha, hn⟩, _⟩ => hn (ha.1 hd.1), fun ⟨_, ⟨_, hd, _, ha, hn⟩, _⟩ => hn (ha.2.1 hd.1),
    fun ⟨_, ⟨_, hd, _, ha, hn⟩, _⟩ => hn (ha.2.2.1 hd.1), fun ⟨_, ⟨_, hd, _, ha, hn⟩, _⟩ => hn (ha.2.2.2 hd.1)⟩

/-- Control: an offence, measure, conviction and time the law does not except. -/
theorem no_conflict_for_others (s : Situation) (h : s.offence = .other) : ¬ GenuineConflictAt president excludedOffence s := by
  intro hg
  have h' := hg.1.2.1.1.2
  rw [h] at h'
  rcases h' with h' | h' | h' <;> cases h'

end BihLaw.Findings.Bih4191CrossCheck
