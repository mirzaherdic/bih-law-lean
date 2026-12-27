import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3770: term of the President of Republika Srpska when war or an immediate danger of war lasts beyond the fourth year: extended (Ustav Republike Srpske čl. 85 st. 1) vs four years (Izborni zakon BiH čl. 12.4)

Formalized in MH-2480. The twin of BIH-3769 (the National Assembly).

* Ustav RS čl. 85 st. 1: 'U slučaju neposredne ratne opasnosti ili ratnog stanja, mandat predsjednika Republike produžava se dok takvo stanje traje, odnosno dok se ne stvore uslovi za izbor predsjednika Republike.' St. 2: the same for a
  Vice-President.
* Izborni zakon čl. 12.4: 'Mandat predsjednika i potpredsjednika Republike Srpske traje četiri (4) godine.'

**The state law has no exception for war.** A search of its text for war, danger of war and emergencies found none (MH-2358). It has its own answer when an election cannot be held: it is postponed by at most thirty days (čl. 14.2 st. 1, 4). An
inference: that answer shows that the law did not leave the time after the four years open. The reading not taken: `apart_if_state_law_silent_afterwards`.

Modelling choices.
* **A term is read both ways**: the seat is held while it runs and no longer by it once it has run out (as BIH-1809).
* The extension presupposes a mandate that still runs when the state of war or danger arises; one already over is not revived. This is part of the field `war`.
* That institutions of BiH proclaim a state of war (Ustav RS čl. 68 tač. 3, 81 st. 1) does not matter: the Constitution asks only that it exists.
* The start of the term is the publication of the results (state law, čl. 1.3a st. 2); the witness is five months past the end, so another start changes nothing.
* **'Odnosno dok se ne stvore uslovi za izbor'** is read as carrying the extension on after the state of war or danger. Only the first half is encoded, and the witness lies in it. If the words could also end the extension
  earlier, while the danger lasts, the witness is one in which no election can be held yet.

**Priority.** Two legal orders; neither text gives way to the other (`unsettled_of_order_ne`). The Constitution of BiH, čl. III st. 3 tač. b, has the
entities comply with it 'kao i odluka institucija Bosne i Hercegovine'. If a state law is such a decision, that names the norm to apply; it does not remove
the collision.
-/

namespace BihLaw.Findings.Bih3770

/-- A provision of the Constitution of Republika Srpska. -/
def constitution (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05",
    article }

/-- A provision of the state election law. -/
def election (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

/-- The President or a Vice-President of the Republic on a given day. -/
structure Seat where
  /-- elected at a regular election -/
  regular : Bool
  /-- whole months since the results were published -/
  months : Nat
  /-- a state of war or an immediate danger of war arose before the four years had run out and still lasts -/
  war : Bool
  /-- a ground that ends the mandate itself has occurred (Izborni zakon čl. 1.10; resignation or recall, Ustav RS čl. 87) -/
  endedEarly : Bool
  deriving Repr, DecidableEq

def earlyEnd : Exception Seat := { source := election "čl. 1.10 st. 1", holds := fun s => s.endedEarly = true }

/-- Ustav RS čl. 85 st. 1, first half (quoted above). Condition: the state of war or danger lasts. Compliant: the seat is held. -/
def extended : Norm Seat Bool :=
  { source := constitution "čl. 85 st. 1"
    scope := fun s => s.war = true
    exceptions := [earlyEnd]
    deontic := .duty fun _ sits => sits = true }

/-- Izborni zakon čl. 12.4 (quoted above). Condition: elected at a regular election (early ones: čl. 14.3 st. 4). Compliant: the seat is held for 48 months, and no longer. -/
def fourYears : Norm Seat Bool :=
  { source := election "čl. 12.4"
    scope := fun s => s.regular = true
    exceptions := [earlyEnd]
    deontic := .duty fun s sits => (sits = true ↔ s.months < 48) }

/-- The danger of war was declared in the last month of the fourth year and has lasted for half a year. -/
def witness : Seat := { regular := true, months := 53, war := true, endedEarly := false }

theorem extended_applies : extended.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he h
  simp only [extended, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion h

theorem fourYears_applies : fourYears.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he h
  simp only [fourYears, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion h

/-- In the 53rd month the Constitution keeps the mandate running and the state law has ended it, five months ago. -/
theorem conflict : GenuineConflict extended fourYears := by
  refine ⟨witness, ⟨extended_applies, fourYears_applies, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h1 : c = true := h1
  have h2 : c = true ↔ 53 < 48 := h2
  exact absurd (h2.1 h1) (by decide)

/-- Control: within the four years nothing collides. -/
theorem apart_within_four_years (s : Seat) (h : s.months < 48) : ¬ Collide extended fourYears s :=
  fun hc => hc.2.2 true ⟨rfl, ⟨fun _ => h, fun _ => rfl⟩⟩

/-- The reading not taken: the state law secures the seat for four years and does not say what holds afterwards when no election can be held. -/
def fourYearsAtLeast : Norm Seat Bool :=
  { fourYears with deontic := .duty fun s sits => s.months < 48 → sits = true }

/-- Control: on that reading the Constitution fills a gap and nothing collides. -/
theorem apart_if_state_law_silent_afterwards (s : Seat) : ¬ Collide extended fourYearsAtLeast s :=
  fun hc => hc.2.2 true ⟨rfl, fun _ => rfl⟩

end BihLaw.Findings.Bih3770
