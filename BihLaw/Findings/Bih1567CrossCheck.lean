import BihLaw.Defeasible

/-!
# BIH-1567, second formalization (cross-check, MH-1432)

The conduct is how the seats of the city council that one municipal council fills are shared between two lists of candidates.

* Canton, čl. 62 st. 2: "Vijećnike u gradsko vijeće biraju vijećnici općinskog vijeća svake općine koja čini grad, većinom glasova
  vijećnika u općinskom vijeću." Each city councillor is elected by a majority. The word 'Zakonom', which st. 1 and 3 use for the
  municipal councillors, is not in st. 2.
* Election law, čl. 13.10 st. 2: "Mandati za gradsko vijeće, odnosno skupštinu grada dodjeljuju se kandidatskim listama po
  sistemu proporcionalne zastupljenosti …, kao što je utvrđeno u članu 13.5 ovog zakona." Čl. 13.5 st. 1 leads to čl. 9.5: the
  votes of a list are divided by 1, 3, 5 and so on, and the seats go to the highest quotients; a list with no more than 3 % of the
  votes takes no part. St. 1: the municipal councils that make up the city elect.

Both speak of a city made up of municipalities whose councils elect the city council. A majority is taken in its weaker sense, more
than half of the votes cast; a majority of all councillors asks for more and collides wherever this does.

Written from the articles in `corpus/`, without sight of the first module or the finding's explanation. The two norms are of
different legal orders, so no date is given: *lex posterior* does not reach across them.
-/

namespace BihLaw.Findings.Bih1567CrossCheck

open BihLaw

/-- The vote of one municipal council on the city councillors it elects, with two lists of candidates. -/
structure Situation where
  /-- the city is made up of municipalities, and this council is of one of them -/
  councilOfCityMunicipality : Bool
  /-- votes of the councillors for the first and the second list -/
  votesA : Nat
  votesB : Nat
  /-- seats to be filled -/
  seats : Nat
  deriving DecidableEq, Repr

/-- The seats each list gets. -/
structure Conduct where
  seatsA : Nat
  seatsB : Nat
  deriving DecidableEq, Repr

/-- More than 3 % of the votes (čl. 9.5 st. 3). -/
def Over3 (v total : Nat) : Prop := 3 * total < 100 * v

/-- The last quotient that gave the list a seat, `v / (2 m - 1)`, is not below the first quotient of the other list that gave
none, `w / (2 n + 1)`; multiplied out. -/
def QuotientsInOrder (v m w n : Nat) : Prop := 0 < m → w * (2 * m - 1) ≤ v * (2 * n + 1)

/-- Čl. 9.5: all seats go to the highest quotients of the lists over 3 %. -/
def Proportional (s : Situation) (c : Conduct) : Prop :=
  c.seatsA + c.seatsB = s.seats ∧
  (¬ Over3 s.votesA (s.votesA + s.votesB) → c.seatsA = 0) ∧
  (¬ Over3 s.votesB (s.votesA + s.votesB) → c.seatsB = 0) ∧
  (Over3 s.votesA (s.votesA + s.votesB) → Over3 s.votesB (s.votesA + s.votesB) →
    QuotientsInOrder s.votesA c.seatsA s.votesB c.seatsB ∧ QuotientsInOrder s.votesB c.seatsB s.votesA c.seatsA)

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution, act := "Ustav Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11"
    article }

def izborni (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article }

/-- Čl. 62 st. 2. Conditions: a municipal council of a city elects city councillors. Duty: nobody is elected without the votes of
the majority. -/
def byMajority : Norm Situation Conduct where
  source := zzh "čl. 62 st. 2"
  scope s := s.councilOfCityMunicipality = true ∧ 0 < s.seats
  deontic := .duty fun s c =>
    c.seatsA + c.seatsB = s.seats ∧
    (0 < c.seatsA → s.votesA + s.votesB < 2 * s.votesA) ∧ (0 < c.seatsB → s.votesA + s.votesB < 2 * s.votesB)

/-- Čl. 13.10 st. 2 with čl. 13.5 st. 1 and 9.5. Conditions: the same election. Duty: the seats go to the lists in proportion. -/
def byProportion : Norm Situation Conduct where
  source := izborni "čl. 13.10 st. 2"
  scope s := s.councilOfCityMunicipality = true ∧ 0 < s.seats
  deontic := .duty Proportional

theorem unsettled : ¬ Settled byMajority byProportion ∧ ¬ Settled byProportion byMajority :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Witness: 25 councillors elect five city councillors; 15 vote for the first list, 10 for the second. In proportion the second
list gets two seats (quotients 15, 10, 5, 3.33, 3); its candidates have 10 votes of 25, no majority. -/
theorem conflict : GenuineConflict byMajority byProportion := by
  refine ⟨⟨true, 15, 10, 5⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ?_⟩, unsettled⟩
  rintro ⟨a, b⟩ ⟨⟨hs, _, hb⟩, _, _, _, hq⟩
  have q := (hq (by unfold Over3; decide) (by unfold Over3; decide)).1
  simp only [QuotientsInOrder] at hs hb q
  have b0 : b = 0 := by
    by_cases h : 0 < b
    · have := hb h
      omega
    · omega
  subst b0
  have a5 : a = 5 := by omega
  subst a5
  exact absurd (q (by decide)) (by decide)

/-- The allocation the witness gives under the election law, so that the duty can be met: three seats and two. -/
theorem proportional_witness : Proportional ⟨true, 15, 10, 5⟩ ⟨3, 2⟩ := by
  unfold Proportional Over3 QuotientsInOrder
  decide

/-- Control: where all vote for one list, its candidates have the majority and the whole proportion. -/
theorem no_conflict_unanimous (n k : Nat) (hn : 0 < n) :
    ¬ GenuineConflictAt byMajority byProportion ⟨true, n, 0, k⟩ := by
  intro h
  refine h.1.2.2 ⟨k, 0⟩ ⟨⟨rfl, fun _ => ?_, fun h => absurd h (Nat.lt_irrefl _)⟩, rfl, fun h => ?_, fun _ => rfl, fun _ h => ?_⟩
  · show n + 0 < 2 * n
    omega
  · exact absurd (show 3 * (n + 0) < 100 * n by omega) h
  · exact absurd (show 3 * (n + 0) < 100 * 0 from h) (by omega)

end BihLaw.Findings.Bih1567CrossCheck
