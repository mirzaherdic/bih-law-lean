import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Findings.Bih3472

/-!
# BIH-3473: term of municipal councillors in Tuzlanski kanton when a state of war or an emergency lasts beyond the fourth year: extended (Ustav TK čl. 75 st. 3) vs four years (Ustav Federacije BiH čl. VI.3 st. 2; Izborni zakon BiH čl. 1.3a st. 2, 13.11)

Formalized in MH-2504: the rule of BIH-3472 for the councils, with the terms, circumstances and choices of `Bih3472.lean`.

* Ustav Tuzlanskog kantona čl. 75 st. 1: 'Mandat članova općinskog vijeća traje četiri godine.' St. 2: 'Mandat članova gradskog vijeća utvrđuje se statutom općine i grada na identičan način.'
  St. 3: 'U slučaju ratnog stanja, neposredne ratne opasnosti i vanrednih prilika, mandat članova općinskog i gradskog vijeća izabranih na posljednim izborima se produžava za vrijeme trajanja tog
  stanja, a najduže šest mjeseci po prestanku tih okolnosti.'
* Ustav Federacije Bosne i Hercegovine čl. VI.3 st. 2: 'Mandat članova općinskog vijeća i općinskog načelnika je četiri godine.'
* Izborni zakon Bosne i Hercegovine čl. 1.3a st. 2 (in `Bih3472.lean`); čl. 13.11: 'Mandat općinskog vijeća, … gradskog vijeća, … traje četiri (4) godine.'

**City councils.** The federal Constitution leaves the length of their term to the city's statute (čl. VI.A st. 4), so čl. VI.3 st. 2 is limited to municipal councils
(`no_collision_city_federal`). Against the state law the pair holds for them too (`conflict_city`); whether the state law may fix that term at all is BIH-3748.
-/

namespace BihLaw.Findings.Bih3473

open Bih3470 (federal election)
open Bih3471 (cantonal)
open Bih3472 (Phase Seat Extends)

/-- A member of a council in the canton on a given day. -/
structure Councillor where
  /-- The council is a city's ('gradsko vijeće'); otherwise a municipality's. -/
  city : Bool
  seat : Seat
  deriving Repr, DecidableEq

def earlyEnd : Exception Councillor := { source := election "čl. 1.10 st. 1", holds := fun s => s.seat.endedEarly = true }

/-- Ustav TK čl. 75 st. 3 (quoted above). Condition encoded: the circumstances arose while the mandate ran. Municipal and city councils alike. -/
def extended : Norm Councillor Bool :=
  { source := cantonal "čl. 75 st. 3"
    scope := fun s => s.seat.phase ≠ .none
    exceptions := [earlyEnd]
    deontic := .duty fun s sits => Extends s.seat sits }

/-- The seat is held for 48 months, and no longer. -/
def term : Deontic Councillor Bool := .duty fun s sits => (sits = true ↔ s.seat.months < 48)

/-- Ustav FBiH čl. VI.3 st. 2 (quoted above). Condition encoded: a municipal council. Čl. V.4 is `outranks`. -/
def fourYears : Norm Councillor Bool :=
  { source := federal "čl. VI.3 st. 2"
    scope := fun s => s.city = false
    exceptions := [earlyEnd]
    outranks := fun src => (∃ n, src.jurisdiction = .canton n) ∧ src.rank = .constitution
    deontic := term }

/-- Izborni zakon čl. 1.3a st. 2 with čl. 13.11. Condition encoded: elected at regular elections. -/
def fourYearsState : Norm Councillor Bool :=
  { source := election "čl. 1.3a st. 2, čl. 13.11"
    scope := fun s => s.seat.regular = true
    exceptions := [earlyEnd]
    deontic := term }

/-- Ustav TK čl. 75 st. 1 (quoted above), with st. 3 as its exception. -/
def fourYearsCanton : Norm Councillor Bool :=
  { source := cantonal "čl. 75 st. 1"
    scope := fun s => s.city = false
    exceptions := [{ source := cantonal "čl. 75 st. 3", holds := extended.scope }, earlyEnd]
    deontic := term }

theorem applies_of {n : Norm Councillor Bool} {s : Councillor} (hx : n.exceptions = [earlyEnd]) (h : n.scope s) (he : s.seat.endedEarly = false) :
    n.applies s := by
  refine ⟨h, ?_⟩
  rw [hx]
  intro e hm hh
  simp only [List.mem_singleton] at hm
  subst hm
  have hh : s.seat.endedEarly = true := hh
  rw [he] at hh
  exact Bool.noConfusion hh

/-- Witness: a municipal councillor in the 53rd month; a state of war arose in the last month of the fourth year and still lasts. -/
def witness : Councillor := { city := false, seat := Bih3472.witness }

/-- A city councillor on the same day. -/
def cityWitness : Councillor := { witness with city := true }

/-- The canton's Constitution keeps the mandate running; by the federal one it ended five months ago. -/
theorem conflict : GenuineConflict extended fourYears :=
  ⟨witness, ⟨applies_of rfl (fun h => nomatch h) rfl, applies_of rfl rfl rfl, Bih3472.terms_clash Bih3472.witness rfl (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same councillor under the state election law. -/
theorem conflict_state : GenuineConflict extended fourYearsState :=
  ⟨witness, ⟨applies_of rfl (fun h => nomatch h) rfl, applies_of rfl rfl rfl, Bih3472.terms_clash Bih3472.witness rfl (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A city councillor under the state election law. -/
theorem conflict_city : GenuineConflictAt extended fourYearsState cityWitness :=
  ⟨⟨applies_of rfl (fun h => nomatch h) rfl, applies_of rfl rfl rfl, Bih3472.terms_clash Bih3472.witness rfl (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: the federal Constitution sets no term for a city council. -/
theorem no_collision_city_federal (s : Councillor) (h : s.city = true) : ¬ Collide extended fourYears s := by
  intro hc
  have h2 : s.city = false := hc.2.1.1
  rw [h] at h2
  exact Bool.noConfusion h2

/-- Control: within the canton's Constitution st. 3 takes its cases out of st. 1. -/
theorem no_collision_within_article (s : Councillor) : ¬ Collide extended fourYearsCanton s :=
  fun hc => hc.2.1.2 _ (.head _) hc.1.1

/-- The reading not taken: the four-year rule secures the seat for four years and does not say what holds afterwards when no election can be held. -/
def fourYearsAtLeast : Norm Councillor Bool :=
  { fourYears with deontic := .duty fun s sits => s.seat.months < 48 → sits = true }

/-- Control: on that reading nothing collides while the circumstances last. -/
theorem apart_if_silent_afterwards (s : Councillor) (h : s.seat.phase = .lasting) : ¬ Collide extended fourYearsAtLeast s := by
  intro hc
  refine hc.2.2 true ⟨?_, fun _ => rfl⟩
  show Extends s.seat true
  simp [Extends, h]

end BihLaw.Findings.Bih3473
