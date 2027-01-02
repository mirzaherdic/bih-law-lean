import BihLaw.Defeasible

/-!
# BIH-2304, cross-check (MH-2146): column 6 for acts received later, Zapadnohercegovački kanton

Second formalization, written from the claim and the articles in `corpus/` alone.

The article on the journal (djelovodnik) has an act that comes later on a case already entered recorded by filling in only
columns 3, 4 and 5. Instruction 6 on the journal's own form has the number and date from the heading of a received act written in column 6.
Column 5 ('Ime i sjedište') and column 6 ('Broj i …') are two numbered columns under the common heading of the sender.
-/

namespace BihLaw.Findings.Bih2304CrossCheck

open BihLaw

/-- An act being entered. -/
structure Entry where
  /-- It is entered in the journal of cases and acts kept on form 3. -/
  inJournal : Bool
  /-- It was received from outside (not the body's own act). -/
  received : Bool
  /-- It concerns a case already entered and came later. -/
  laterOnCase : Bool
  /-- Its heading bears a number. -/
  hasNumber : Bool
  deriving Repr

/-- Which of the numbered columns are filled in for the act. -/
abbrev Filled := Nat → Bool

/-- The rulebook; 1/21 was published on 15 January 2021 and the act is in force from the thirtieth day after that (čl. 109). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački"
    rank := .bylaw
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21"
    article := article }

/-- Čl. 13 st. 7: 'Sva naknadno primljena pismena koji se odnose na iste predmete zavode se na taj način što se popunjavaju samo kolone 3, 4, 5, u okviru istog osnovnog broja, i to redom kojim su pismena primljena.' -/
def onlyThree : Norm Entry Filled :=
  { source := src "čl. 13 st. 7"
    enacted := 20210214
    scope := fun s => s.inJournal = true ∧ s.received = true ∧ s.laterOnCase = true
    deontic := .duty fun _ c => c 3 = true ∧ c 4 = true ∧ c 5 = true ∧ ∀ k, c k = true → k = 3 ∨ k = 4 ∨ k = 5 }

/-- Obrazac broj 3, uputa 6: 'U kolonu broj 6 upisuje se broj i nadnevak iz zaglavlja primljenog akta, ako taj broj postoji.' It binds through čl. 13 st. 11 ('Djelovodnik predmeta i akata vodi se na obrascu broj 3') and čl. 100 (the forms are 'sastavni dio' of the rulebook).
The condition is the instruction's own: an act received whose number exists. It does not limit itself to the first act of a case. Uputa 3 on the same form deals with acts that come later. -/
def columnSix : Norm Entry Filled :=
  { source := src "Obrazac broj 3, uputa 6"
    enacted := 20210214
    scope := fun s => s.inJournal = true ∧ s.received = true ∧ s.hasNumber = true
    deontic := .duty fun _ c => c 6 = true }

/-- A numbered act received later on a case already in the journal on form 3. -/
def witness : Entry := { inJournal := true, received := true, laterOnCase := true, hasNumber := true }

theorem collide : Collide onlyThree columnSix witness := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, by intro e he; cases he⟩, ⟨⟨rfl, rfl, rfl⟩, by intro e he; cases he⟩, ?_⟩
  intro c ⟨h, h6⟩
  have := h.2.2.2 6 h6
  omega

/-- The conditions cross: a later act without a number falls only under the article, a first act with one only under the
instruction. -/
theorem crossing : ¬ MoreSpecific onlyThree columnSix ∧ ¬ MoreSpecific columnSix onlyThree := by
  constructor
  · intro h
    have := (h.1 ⟨true, true, true, false⟩ ⟨rfl, rfl, rfl⟩).2.2
    cases this
  · intro h
    have := (h.1 ⟨true, true, false, true⟩ ⟨rfl, rfl, rfl⟩).2.2
    cases this

/-- **Conflict.** A letter with its own number comes in on a case already in the journal. The article allows only columns 3, 4 and 5 to
be filled in; the instruction asks for its number and date in column 6. The conditions cross and no clause orders them. -/
theorem conflict : GenuineConflict onlyThree columnSix :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl crossing.1 crossing.2
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Control: 'ako taj broj postoji' moved into the conduct -/

/-- The instruction as a rule on every received act, met without an entry when there is no number. -/
def columnSixAll : Norm Entry Filled :=
  { columnSix with
    scope := fun s => s.inJournal = true ∧ s.received = true
    deontic := .duty fun s c => s.hasNumber = true → c 6 = true }

/-- On that reading the article on later acts is the narrower rule and prevails. Not the reading taken: 'ako taj broj postoji' is
worded as a condition. -/
theorem settled_if_every_received_act : Settled onlyThree columnSixAll :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1⟩, ⟨⟨true, true, false, true⟩, ⟨rfl, rfl⟩, fun h => by cases h.2.2⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Control: 'samo' aimed at columns 1 and 2 -/

/-- 'Samo' read as saying only that the basic number and the name of the case are not written again. -/
def notAgain : Norm Entry Filled :=
  { onlyThree with
    deontic := .duty fun _ c => c 3 = true ∧ c 4 = true ∧ c 5 = true ∧ c 1 = false ∧ c 2 = false }

/-- On that reading nothing collides. Not the reading taken: the article names the three columns that are filled in. -/
theorem no_collision_if_not_again : ∀ s, ¬ Collide notAgain columnSix s :=
  fun _ h => h.2.2 (fun k => decide (3 ≤ k)) ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, rfl⟩

end BihLaw.Findings.Bih2304CrossCheck
