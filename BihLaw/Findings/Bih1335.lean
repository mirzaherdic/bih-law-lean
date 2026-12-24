import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1335: the student member of the governing board of a public university in Kanton Sarajevo: elected by the assembly of the students' parliament (Zakon o studentskom organizovanju čl. 27 tač. a, 29 st. 4 tač. f) vs appointed by the senate (Zakon o visokom obrazovanju čl. 58 st. 2), under the state law after a public competition (Okvirni zakon o visokom obrazovanju čl. 15 st. 2): no collision

Formalized in MH-997, decided as BIH-0716 (a choice of candidates, then the appointment).

Modelling choices.
* Situation: a student seat on the board to be filled, with the students who answer a competition. Conduct: how it is filled
  (`Filling`): whether a competition was held, whom the parliament's assembly elected, whom the senate appointed.
* 'Bira' (student law) names who chooses the students' representative, 'imenuje' (framework and HE law) who makes the choice a
  membership. The student law does not say that its election needs no further act or that the candidates may not come from a
  competition; it leaves the manner to the parliament's statute (čl. 26 st. 3 tač. h). The HE law leaves the choice of the members
  the senate appoints to the university's statute (čl. 58 st. 5).
* The framework asks for a public and transparent procedure of open competition; it does not say who ranks the candidates or that
  the senate must take a first-ranked one.
* `collide_if_elected_outside`: what collides if the parliament's choice is taken as a fixed fact outside the competition. No
  provision fixes it so.
-/

namespace BihLaw.Findings.Bih1335

/-- A student seat to be filled. Students are numbered. -/
structure Seat where
  /-- The students who answer the competition for the seat. -/
  applicants : List Nat
  deriving Repr

/-- How the seat is filled. -/
structure Filling where
  competition : Bool
  elected : Option Nat
  appointed : Option Nat
  deriving Repr

/-- Student law čl. 29 st. 4 tač. f (čl. 27 tač. a the same): the parliament's assembly 'bira studentske predstavnike u Upravni odbor,
Senat i druge organe i tijela visokoškolske ustanove'.

Conditions encoded: a student seat with somebody to fill it. Compliant: the member is the student the assembly elected. -/
def parliamentElects : Norm Seat Filling :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law,
        act := "Zakon o studentskom organizovanju na području Kantona Sarajevo",
        gazette := "Službene novine Kantona Sarajevo 11/10", article := "čl. 29 st. 4 tač. f" }
    scope := fun s => s.applicants ≠ []
    deontic := .duty fun _ c => c.elected ≠ none ∧ c.appointed = c.elected }

/-- Framework čl. 15 st. 2: 'Senat univerziteta imenuje i razrješava članove upravnog odbora na mandat od četiri godine, u javnoj i
transparentnoj proceduri javnog konkursa.' (The term is BIH-0832.)

Conditions encoded: as above. Compliant: a competition, and the senate appoints one of its applicants. -/
def senateAfterCompetition : Norm Seat Filling :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 59/07, 59/09", article := "čl. 15 st. 2" }
    scope := fun s => s.applicants ≠ []
    deontic := .duty fun s c => c.competition = true ∧ ∃ n ∈ s.applicants, c.appointed = some n }

/-- HE law čl. 58 st. 2: 'a ostale članove imenuje senat univerziteta od kojih je jedan predstavnik redovnih studenta'.

Conditions encoded: as above. Compliant: the senate appoints a student. -/
def senateAppoints : Norm Seat Filling :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju",
        gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article := "čl. 58 st. 2" }
    scope := fun s => s.applicants ≠ []
    deontic := .duty fun _ c => c.appointed ≠ none }

/-- One conduct honours all three: the seat is advertised, the assembly elects one of the applicants, the senate appoints that
student. -/
theorem honours_all (s : Seat) (hs : s.applicants ≠ []) :
    ∃ c : Filling, (c.elected ≠ none ∧ c.appointed = c.elected) ∧
      (c.competition = true ∧ ∃ n ∈ s.applicants, c.appointed = some n) ∧ c.appointed ≠ none := by
  obtain ⟨n, hn⟩ := List.exists_mem_of_ne_nil _ hs
  exact ⟨{ competition := true, elected := some n, appointed := some n },
    ⟨fun h => Option.noConfusion h, rfl⟩, ⟨rfl, n, hn, rfl⟩, fun h => Option.noConfusion h⟩

theorem no_collision (s : Seat) :
    ¬ Collide parliamentElects senateAfterCompetition s ∧ ¬ Collide parliamentElects senateAppoints s := by
  constructor
  · intro ⟨h, _, hc⟩
    obtain ⟨c, h1, h2, _⟩ := honours_all s h.1
    exact hc c ⟨h1, h2⟩
  · intro ⟨h, _, hc⟩
    obtain ⟨c, h1, _, h3⟩ := honours_all s h.1
    exact hc c ⟨h1, h3⟩

/-- The rejection of BIH-1335. -/
theorem not_genuine :
    ¬ GenuineConflict parliamentElects senateAfterCompetition ∧ ¬ GenuineConflict parliamentElects senateAppoints :=
  ⟨fun ⟨s, h, _⟩ => (no_collision s).1 h, fun ⟨s, h, _⟩ => (no_collision s).2 h⟩

/-- The candidate's witness: if the assembly has elected a student who is no applicant, no appointment honours both. -/
theorem collide_if_elected_outside (s : Seat) (n : Nat) (hn : n ∉ s.applicants) (c : Filling) (he : c.elected = some n) :
    ¬ ((c.elected ≠ none ∧ c.appointed = c.elected) ∧ (c.competition = true ∧ ∃ m ∈ s.applicants, c.appointed = some m)) := by
  intro ⟨⟨_, h1⟩, _, m, hm, h2⟩
  rw [h1, he] at h2
  cases h2
  exact hn hm

end BihLaw.Findings.Bih1335
