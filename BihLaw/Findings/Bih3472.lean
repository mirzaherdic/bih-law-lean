import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Findings.Bih3471

/-!
# BIH-3472: term of the deputies of the Assembly of Tuzlanski kanton when a state of war or an emergency lasts beyond the fourth year: extended (Ustav TK čl. 17 st. 2) vs four years (Ustav Federacije BiH čl. V.5 st. 2; Izborni zakon BiH čl. 1.3a st. 2, 13.11)

Formalized in MH-2504. The same question as BIH-3769 (Republika Srpska), decided alike.

* Ustav Tuzlanskog kantona čl. 17 st. 1: 'Poslanicima Skupštine Kantona mandat traje četiri godine.' St. 2: 'U slučaju ratnog stanja, neposredne ratne opasnosti i vanrednih prilika, mandat
  poslanika izabranih na posljednim izborima produžava se za vrijeme trajanja tog stanja, a najduže šest mjeseci po prestanku tih okolnosti.'
* Ustav Federacije Bosne i Hercegovine čl. V.5 st. 2: 'Poslanici u zakonodavnom tijelu kantona imaju mandat četiri godine.'
* Izborni zakon Bosne i Hercegovine čl. 1.3a st. 2: 'Mandat članova predstavničkih tijela izabranih na redovnim izborima traje četiri godine i teče od dana objavljivanja rezultata izbora
  u Službenom glasniku BiH.' Čl. 13.11: 'Mandat … kantonalne skupštine traje četiri (4) godine.'

**St. 1 and 2 of čl. 17 agree with each other**: st. 2 is the exception of st. 1 (`no_collision_within_article`). Neither the federal Constitution nor the state law has that exception: a search of
both for war, danger of war, emergencies and 'produž' found none for deputies. The state law has its own answer when an election cannot be held: it is postponed by at most thirty days
(čl. 14.2 st. 1, 4). An inference: that answer shows that the law did not leave the time after the four years open. The reading not taken: `apart_if_silent_afterwards`.

Modelling choices.
* **A term is read both ways**: the seat is held while it runs and no longer by it once it has run out (as BIH-1809).
* The extension presupposes a mandate that still runs when the circumstances arise; part of the field `phase`.
* After the circumstances have ended st. 2 gives at most six months more. How many, it does not say; the norm forbids only what goes beyond them. The witness lies in the state of war itself.
* The witness is a state of war, so nothing turns on what 'vanredne prilike' are.
* Only the state law names the start of the term (publication of the results). The witness is five months past the end, so another start changes nothing.
* **Early end** (Izborni zakon čl. 1.10) is an exception to all the norms.
* Different legal orders, no text yields. That cantonal constitutions must accord with the federal one (čl. V.4, `outranks`) names the norm to apply; the defect stays.
-/

namespace BihLaw.Findings.Bih3472

open Bih3470 (federal election)
open Bih3471 (cantonal)

/-- The circumstances of čl. 17 st. 2: a state of war, an immediate danger of war or an emergency that arose before the mandate ran out. -/
inductive Phase where
  | none
  | lasting
  /-- ended this many whole months ago -/
  | ended (months : Nat)
  deriving Repr, DecidableEq

/-- A deputy of the canton's Assembly on a given day. -/
structure Seat where
  /-- Elected at regular elections. -/
  regular : Bool
  /-- Whole months since the results were published. -/
  months : Nat
  phase : Phase
  /-- One of the grounds of Izborni zakon čl. 1.10 has ended the mandate. -/
  endedEarly : Bool
  deriving Repr, DecidableEq

def earlyEnd : Exception Seat := { source := election "čl. 1.10 st. 1", holds := fun s => s.endedEarly = true }

/-- What čl. 17 st. 2 asks: the seat is held while the circumstances last; once they have been over for six months it is no longer held beyond the four years. -/
def Extends (s : Seat) (sits : Bool) : Prop :=
  match s.phase with
  | .none => True
  | .lasting => sits = true
  | .ended k => 6 ≤ k → 48 ≤ s.months → sits = false

/-- Ustav TK čl. 17 st. 2 (quoted above). Condition encoded: the circumstances have arisen. -/
def extended : Norm Seat Bool :=
  { source := cantonal "čl. 17 st. 2"
    scope := fun s => s.phase ≠ .none
    exceptions := [earlyEnd]
    deontic := .duty Extends }

/-- The seat is held for 48 months, and no longer. -/
def term : Deontic Seat Bool := .duty fun s sits => (sits = true ↔ s.months < 48)

/-- Ustav FBiH čl. V.5 st. 2 (quoted above). No condition beyond being a deputy of a canton's legislature. -/
def fourYears : Norm Seat Bool :=
  { source := federal "čl. V.5 st. 2"
    scope := fun _ => True
    exceptions := [earlyEnd]
    outranks := fun src => (∃ n, src.jurisdiction = .canton n) ∧ src.rank = .constitution
    deontic := term }

/-- Izborni zakon čl. 1.3a st. 2 with čl. 13.11 (quoted above). Condition encoded: elected at regular elections (early ones: čl. 14.3 st. 4). -/
def fourYearsState : Norm Seat Bool :=
  { source := election "čl. 1.3a st. 2, čl. 13.11"
    scope := fun s => s.regular = true
    exceptions := [earlyEnd]
    deontic := term }

/-- Ustav TK čl. 17 st. 1 (quoted above), with st. 2 as its exception. -/
def fourYearsCanton : Norm Seat Bool :=
  { source := cantonal "čl. 17 st. 1"
    scope := fun _ => True
    exceptions := [{ source := cantonal "čl. 17 st. 2", holds := extended.scope }, earlyEnd]
    deontic := term }

theorem applies_of {n : Norm Seat Bool} {s : Seat} (hx : n.exceptions = [earlyEnd]) (h : n.scope s) (he : s.endedEarly = false) : n.applies s := by
  refine ⟨h, ?_⟩
  rw [hx]
  intro e hm hh
  simp only [List.mem_singleton] at hm
  subst hm
  have hh : s.endedEarly = true := hh
  rw [he] at hh
  exact Bool.noConfusion hh

/-- While the circumstances last, the two terms clash from the end of the fourth year on. -/
theorem terms_clash (s : Seat) (h1 : s.phase = .lasting) (h2 : 48 ≤ s.months) : Deontic.Clash (.duty Extends) term s := by
  intro c ⟨ha, hb⟩
  have ha : Extends s c := ha
  simp only [Extends, h1] at ha
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (hb.1 ha) h2)

/-- Witness: a state of war arose in the last month of the fourth year and still lasts in the 53rd month. -/
def witness : Seat := { regular := true, months := 53, phase := .lasting, endedEarly := false }

/-- The canton's Constitution keeps the mandate running; by the federal one it ended five months ago. -/
theorem conflict : GenuineConflict extended fourYears :=
  ⟨witness, ⟨applies_of rfl (fun h => nomatch h) rfl, applies_of rfl trivial rfl, terms_clash _ rfl (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same deputy under the state election law. -/
theorem conflict_state : GenuineConflict extended fourYearsState :=
  ⟨witness, ⟨applies_of rfl (fun h => nomatch h) rfl, applies_of rfl rfl rfl, terms_clash _ rfl (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: within the canton's Constitution st. 2 takes its cases out of st. 1. -/
theorem no_collision_within_article (s : Seat) : ¬ Collide extended fourYearsCanton s :=
  fun hc => hc.2.1.2 _ (.head _) hc.1.1

/-- Control: within the four years nothing collides. -/
theorem apart_within_four_years (s : Seat) (h : s.months < 48) : ¬ Collide extended fourYears s := by
  intro hc
  refine hc.2.2 true ⟨?_, fun _ => h, fun _ => rfl⟩
  show Extends s true
  unfold Extends
  split
  · trivial
  · rfl
  · intro _ h2
    exact absurd h (Nat.not_lt.mpr h2)

/-- The reading not taken: the four-year rule secures the seat for four years and does not say what holds afterwards when no election can be held. -/
def fourYearsAtLeast : Norm Seat Bool :=
  { fourYears with deontic := .duty fun s sits => s.months < 48 → sits = true }

/-- Control: on that reading the canton's Constitution fills a gap and nothing collides. -/
theorem apart_if_silent_afterwards (s : Seat) : ¬ Collide extended fourYearsAtLeast s := by
  intro hc
  by_cases h : s.months < 48
  · refine hc.2.2 true ⟨?_, fun _ => rfl⟩
    show Extends s true
    unfold Extends
    split
    · trivial
    · rfl
    · intro _ h2
      exact absurd h (Nat.not_lt.mpr h2)
  · cases hp : s.phase with
    | none => exact hc.1.1 hp
    | lasting =>
      refine hc.2.2 true ⟨?_, fun _ => rfl⟩
      show Extends s true
      simp [Extends, hp]
    | ended k =>
      refine hc.2.2 false ⟨?_, fun h2 => absurd h2 h⟩
      show Extends s false
      simp [Extends, hp]

end BihLaw.Findings.Bih3472
