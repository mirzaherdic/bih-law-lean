import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3767: term of deputies of the National Assembly of Republika Srpska elected at early elections: four years (Ustav Republike Srpske čl. 72 st. 1) vs only the rest of the current term (Izborni zakon BiH čl. 14.3 st. 4)

Formalized in MH-2480.

* Ustav RS čl. 72 st. 1: 'Narodni poslanici se biraju na četiri godine.' St. 5 has elections 'za novu Narodnu skupštinu' after a shortened term or a dissolution, and says nothing else about their term.
* Izborni zakon čl. 14.3 st. 4: 'Mandat članova organa izabranih na prijevremenim izborima traje do isteka tekućeg mandata organa izabranih na redovnim izborima.' St. 1: early elections are held 'ako je
  neki izabrani organ raspušten, odnosno ako mu prestane mandat u skladu s ustavom i zakonom'. Čl. 11.1 st. 4 of the same law gives the deputies four years too; čl. 14.3 st. 4 is its special rule for early elections.

**The four years belong to the deputies elected.** 'Poslanici se biraju na četiri godine' says for how long a deputy is elected, whatever the election, and st. 5 calls the body chosen early 'nova Narodna skupština'. The reading not
taken: the four years are the period of the Assembly as an institution, which the new members complete (`apart_if_institutional_term`). An inference: no sentence excludes it.

Čl. 71 st. 4 leaves 'izbor i prestanak mandata narodnih poslanika' to a law. That lets a law say how a mandate ends; it does not say that a law may give another length than čl. 72 st. 1. Read so,
nothing would collide (`apart_if_left_to_law`).

Modelling choices.
* **A term is read both ways**: the seat is held while it runs and no longer by it once it has run out (as BIH-1809).
* **Start.** Both terms are counted from the publication of the results, which only the state law names (čl. 1.3a st. 2). Another start moves the end by days or weeks, not by the months between the two ends.
* The grounds that end one mandate are an exception to both norms; the extension in war is one to the Constitution's norm only (its text has it, the state law does not). The witness has neither.

**Priority.** Two legal orders; neither text gives way to the other (`unsettled_of_order_ne`). The Constitution of BiH, čl. III st. 3 tač. b, has the
entities comply with it 'kao i odluka institucija Bosne i Hercegovine'. If a state law is such a decision, that names the norm to apply; it does not remove
the collision.
-/

namespace BihLaw.Findings.Bih3767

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

/-- A deputy of the National Assembly on a given day. -/
structure Seat where
  /-- elected at an early election -/
  early : Bool
  /-- whole months of the current term that had run when that election's results were published (0 for a regular election) -/
  before : Nat
  /-- whole months since the results were published -/
  since : Nat
  /-- a ground that ends the mandate itself has occurred (Izborni zakon čl. 1.10; another shortened term or dissolution, Ustav RS čl. 72 st. 2, 7) -/
  endedEarly : Bool
  /-- a state of war or an immediate danger of war lasts, so the Constitution extends the mandate -/
  war : Bool
  deriving Repr, DecidableEq

def earlyEnd : Exception Seat := { source := election "čl. 1.10 st. 1", holds := fun s => s.endedEarly = true }

def extension : Exception Seat := { source := constitution "čl. 72 st. 3", holds := fun s => s.war = true }

/-- Ustav RS čl. 72 st. 1 (quoted above). No condition; compliant: the seat is held for 48 months from the election, and no longer. -/
def fourYears : Norm Seat Bool :=
  { source := constitution "čl. 72 st. 1"
    scope := fun _ => True
    exceptions := [earlyEnd, extension]
    deontic := .duty fun s sits => (sits = true ↔ s.since < 48) }

/-- Izborni zakon čl. 14.3 st. 4 (quoted above). Condition: elected at an early election. Compliant: the seat is held until the 48 months that began with the last regular election are
over, and no longer. -/
def restOfTerm : Norm Seat Bool :=
  { source := election "čl. 14.3 st. 4"
    scope := fun s => s.early = true
    exceptions := [earlyEnd]
    deontic := .duty fun s sits => (sits = true ↔ s.before + s.since < 48) }

/-- The Assembly shortened its term after a year and a half; three years after the early election. -/
def witness : Seat := { early := true, before := 18, since := 36, endedEarly := false, war := false }

theorem fourYears_applies : fourYears.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he h
  simp only [fourYears, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl <;> exact Bool.noConfusion h

theorem restOfTerm_applies : restOfTerm.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he h
  simp only [restOfTerm, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion h

/-- In the witness the old term has run out (18 + 36 months), the four years since the election have not (36 months): the state law has the seat vacated, the Constitution has it kept. -/
theorem conflict : GenuineConflict fourYears restOfTerm := by
  refine ⟨witness, ⟨fourYears_applies, restOfTerm_applies, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h1 : c = true ↔ 36 < 48 := h1
  have h2 : c = true ↔ 18 + 36 < 48 := h2
  exact absurd (h2.1 (h1.2 (by decide))) (by decide)

/-- Control: while the old term still runs, both keep the seat. -/
theorem apart_while_term_runs (s : Seat) (h : s.before + s.since < 48) : ¬ Collide fourYears restOfTerm s :=
  fun hc => hc.2.2 true ⟨⟨fun _ => by omega, fun _ => rfl⟩, ⟨fun _ => h, fun _ => rfl⟩⟩

/-- The reading not taken: the four years are the period of the Assembly, counted from the last regular election. -/
def assemblyTerm : Norm Seat Bool :=
  { fourYears with deontic := .duty fun s sits => (sits = true ↔ s.before + s.since < 48) }

/-- Control: on that reading nothing collides. -/
theorem apart_if_institutional_term (s : Seat) : ¬ Collide assemblyTerm restOfTerm s :=
  fun hc => hc.2.2 (decide (s.before + s.since < 48)) ⟨decide_eq_true_iff, decide_eq_true_iff⟩

/-- The other reading not taken: čl. 71 st. 4 lets the law fix another term for deputies elected early. -/
def leftToLaw : Norm Seat Bool :=
  { fourYears with exceptions := [⟨constitution "čl. 71 st. 4", restOfTerm.scope⟩] }

/-- Control: on that reading nothing collides either. -/
theorem apart_if_left_to_law (s : Seat) : ¬ Collide leftToLaw restOfTerm s :=
  fun hc => hc.1.2 _ (List.mem_singleton.2 rfl) hc.2.1.1

end BihLaw.Findings.Bih3767
