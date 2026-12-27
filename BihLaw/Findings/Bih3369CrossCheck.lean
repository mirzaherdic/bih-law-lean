import BihLaw.Defeasible

/-!
# BIH-3369, second formalization (MH-2489)

Written from the claim and the articles alone. Čl. 235 st. 1 of the FBiH criminal procedure law lets an authorised officer hold
the people found at a crime scene there, for at most six hours, to collect statements. The European Convention čl. 5 st. 1 allows
a deprivation of liberty only on the six grounds it lists.

Whether holding a person at the scene is a 'lišenje slobode' and not only a limit on movement depends on how it is done; that is
left to a court and is a hypothesis of the theorem.
-/

namespace BihLaw.Findings.Bih3369CrossCheck

/-- The grounds of the Convention čl. 5 st. 1. -/
inductive Ground where
  /-- a: a sentence of a competent court. -/
  | sentence
  /-- b: failure to obey a court order, or to secure the fulfilment of an obligation prescribed by law. -/
  | orderOrObligation
  /-- c: to bring before a court a person reasonably suspected of a crime, or to stop them committing one or fleeing after it. -/
  | suspicion
  /-- d: a minor, for educational supervision or to be brought before the authority. -/
  | minor
  /-- e: infectious disease, mental illness, addiction, vagrancy. -/
  | health
  /-- f: illegal entry, deportation, extradition. -/
  | immigration
  deriving Repr, DecidableEq

/-- An authorised officer meets a person. -/
structure Situation where
  /-- The person was found at the place where a crime was committed. -/
  foundAtScene : Bool
  /-- "ako te osobe mogu dati obavještenja važna za krivični postupak". -/
  canGiveInformation : Bool
  /-- The ground of the Convention's list that is met for this person, if any. -/
  ground : Option Ground
  deriving Repr, DecidableEq

/-- What the officer does. -/
structure Conduct where
  /-- Hours the person is held at the scene; 0: free to leave. -/
  hoursHeld : Nat
  /-- The holding is for collecting statements. -/
  forStatements : Bool
  prosecutorInformed : Bool
  deriving Repr, DecidableEq

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, \
12/10, 8/13, 59/14, 74/20"
    article := "čl. 235 st. 1" }

def conventionSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda"
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe / European Court of Human Rights, Bosnian translation)"
    article := "čl. 5 st. 1" }

/-- Would holding this person at the scene deprive them of liberty? -/
def deprivation : OpenTerm Situation :=
  { term := "lišen slobode"
    source := conventionSource
    decidedBy := "the court reviewing the holding, the Constitutional Court of BiH, the European Court of Human Rights"
    why := "the Convention does not define the term; it depends on the length, the place, the force used and the effect" }

/-- Čl. 235 st. 1: "Ovlaštena službena osoba ima pravo da osobe zatečene na mjestu učinjenja krivičnog djela zadrži radi
prikupljanja izjava ako te osobe mogu dati obavještenja važna za krivični postupak i o tome je dužna obavjestiti tužitelja.
Zadržavanje tih osoba na mjestu učinjenja krivičnog djela ne može trajati duže od šest sati." In force 1. 8. 2003 (35/03,
čl. 459). -/
def mayHold : Norm Situation Conduct :=
  { source := lawSource
    enacted := 20030801
    scope := fun s => s.foundAtScene = true ∧ s.canGiveInformation = true
    deontic := .permission fun _ c => c.hoursHeld ≤ 6 ∧ c.forStatements = true ∧ c.prosecutorInformed = true }

/-- Convention čl. 5 st. 1: "Niko ne smije biti lišen slobode izuzev u niže navedenim slučajevima i u skladu sa zakonom propisanim
postupkom". In force for BiH 12. 7. 2002 (general knowledge, not read in corpus/; the proof does not use the date). BiH
Constitution čl. II st. 2: "Ovi akti imaju prioritet nad svim ostalim zakonima" (`outranks`). -/
def closedList : Norm Situation Conduct :=
  { source := conventionSource
    enacted := 20020712
    scope := deprivation.Holds
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun s c => 0 < c.hoursHeld → s.ground ≠ none }

/-- A passer-by saw a robbery, is not suspected of anything, has shown their papers and wants to leave. Tač. c does not cover
them. Nor does tač. b, 'obaveza propisana zakonom': čl. 234 st. 2 of the same law says "Osoba ne mora dati nikakvu izjavu ni
odgovarati na pitanja …, osim davanja osobnih podataka", so there is no duty to make a statement that the holding could secure. -/
def witness : Situation :=
  { foundAtScene := true, canGiveInformation := true, ground := none }

/-- **BIH-3369.** If keeping the passer-by at the scene is a deprivation of liberty, the officer may hold them six hours for a
statement (čl. 235 st. 1) and may not hold them at all (čl. 5 st. 1). -/
theorem conflict (h : deprivation.Holds witness) : GenuineConflict mayHold closedList :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl h,
      ⟨6, true, true⟩, ⟨Nat.le_refl 6, rfl, rfl⟩, fun hd => hd (show 0 < 6 by decide) rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Convention is the norm to apply. -/
theorem convention_first : PrevailsBy .superior closedList mayHold :=
  ⟨Or.inr (Or.inr (show Rank.law ≠ .constitution by decide)), fun h => h⟩

/-- Control: a person for whom a ground of the list is met (a suspect about to flee) may be held under both. -/
theorem no_conflict_with_ground (s : Situation) (h : s.ground ≠ none) : ¬ GenuineConflictAt mayHold closedList s := by
  intro hg
  obtain ⟨c, _, hn⟩ := hg.1.2.2
  exact hn fun _ => h

/-- Control: a holding that is no deprivation of liberty is outside čl. 5. -/
theorem no_conflict_if_no_deprivation (s : Situation) (h : ¬ deprivation.Holds s) :
    ¬ GenuineConflictAt mayHold closedList s :=
  fun hg => h hg.1.2.1.1

end BihLaw.Findings.Bih3369CrossCheck
