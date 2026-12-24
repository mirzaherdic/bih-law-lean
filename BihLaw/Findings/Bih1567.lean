import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1567: councillors of a city made up of several municipalities in Zapadnohercegovački kanton: elected by the majority of each municipal council (Ustav ŽZH čl. 62 st. 2) vs seats allotted to lists by proportional representation (Izborni zakon BiH čl. 13.10 st. 2)

Formalized in MH-1084.

Ustav Županije Zapadnohercegovačke, čl. 62 st. 2 (Amendment XI, 2/99): 'Vijećnike u gradsko vijeće biraju vijećnici općinskog vijeća svake
općine koja čini grad, većinom glasova vijećnika u općinskom vijeću.'

Izborni zakon Bosne i Hercegovine:
* čl. 13.10 st. 1: 'Članove gradskog vijeća, odnosno skupštine grada biraju općinska vijeća, odnosno skupštine općina koje sačinjavaju
  taj grad.'
* čl. 13.10 st. 2: 'Mandati za gradsko vijeće, odnosno skupštinu grada dodjeljuju se kandidatskim listama po sistemu proporcionalne
  zastupljenosti političkih stranaka, koalicija, listi nezavisnih kandidata ili grupa članova, kao što je utvrđeno u članu 13.5 ovog
  zakona.'
* čl. 13.5 st. 1 sends to čl. 9.5: each list's votes are divided 'sa 1, 3, 5, 7, 9, 11, i tako redom' (st. 1), 'Mandati se dijele po redu,
  počev od najvećeg količnika' (st. 2); a list needs more than 3 % of the valid ballots (st. 3).

Text of the cantonal Constitution: that of 1996 with its 52 amendments applied in the corpus (no official consolidated text).

Modelling choices.
* Situation: the council of a municipality that forms a city with others, its members, the seats of the city council it fills, and the
  councillors' votes for each of two lists. Conduct: the seats each list gets.
* **Čl. 62 st. 2**: every city councillor needs the votes of a majority of the councillors, so a list without that majority gets no seat.
  Read as a vote that only confirms the proportional result, it can be met with the law (`no_collision_if_confirmation`).
* **Čl. 9.5 for two lists**: a division `a + b` of the seats follows the quotients when the last seat of each list has a quotient at least
  as large as the next one of the other (the `k`-th quotient of `v` votes is `v / (2k − 1)`, compared by cross-multiplying). Ties go by lot
  (čl. 13.5 st. 3), so both divisions then comply.
* **Whether the case exists today.** A city can be formed by two or more municipalities (Zakon o lokalnoj samoupravi ŽZH čl. 7 st. 2; Ustav
  FBiH čl. VI.A st. 1); no act in the corpus shows such a city in this canton. Both texts speak of that case only, and a city of one
  municipality is outside both. The clash is one of the texts, dormant until such a city is formed.
* Two legal orders, neither text yields (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1567

/-- A municipal council electing its councillors of the city council. -/
structure Ballot where
  /-- The municipality forms a city with at least one other. -/
  cityOfSeveral : Bool
  /-- Members of the municipal council. -/
  members : Nat
  /-- City councillors it elects. -/
  seats : Nat
  /-- Councillors voting for list A and for list B. -/
  votesA : Nat
  votesB : Nat
  deriving Repr, DecidableEq

/-- The seats each list gets. -/
structure Seats where
  a : Nat
  b : Nat
  deriving Repr, DecidableEq

/-- Čl. 9.5 st. 3: more than 3 % of the valid ballots. -/
def OverThreshold (v total : Nat) : Prop := 3 * total < 100 * v

/-- The quotients of čl. 9.5 st. 1, 2: each seat given has a quotient at least as large as the other list's next one. -/
def ByQuotients (va vb : Nat) (c : Seats) : Prop :=
  (0 < c.a → vb * (2 * c.a - 1) ≤ va * (2 * c.b + 1)) ∧ (0 < c.b → va * (2 * c.b - 1) ≤ vb * (2 * c.a + 1))

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution,
    act := "Ustav Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11",
    article }

/-- A provision of the state election law. -/
def election (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

/-- Ustav ŽZH čl. 62 st. 2 (quoted above). Condition encoded: the municipality forms a city with others. Compliant: all seats are filled,
and a list gets seats only with the votes of a majority of the council's members. -/
def byMajority : Norm Ballot Seats :=
  { source := cantonal "čl. 62 st. 2"
    scope := fun s => s.cityOfSeveral = true
    deontic := .duty fun s c => c.a + c.b = s.seats ∧ (0 < c.a → s.members < 2 * s.votesA) ∧ (0 < c.b → s.members < 2 * s.votesB) }

/-- Izborni zakon čl. 13.10 st. 2 with st. 1, 13.5 st. 1 and 9.5 (quoted above). Conditions encoded: the municipality forms a city with
others; both lists are over the threshold. Compliant: all seats are filled in the order of the quotients. -/
def proportional : Norm Ballot Seats :=
  { source := election "čl. 13.10 st. 2"
    scope := fun s => s.cityOfSeveral = true ∧ OverThreshold s.votesA (s.votesA + s.votesB) ∧
      OverThreshold s.votesB (s.votesA + s.votesB)
    deontic := .duty fun s c => c.a + c.b = s.seats ∧ ByQuotients s.votesA s.votesB c }

/-- Witness: a council of 25 fills five seats; 15 members vote for list A and 10 for list B. -/
def fifteenTen : Ballot := { cityOfSeveral := true, members := 25, seats := 5, votesA := 15, votesB := 10 }

/-- The quotients give list A three seats and list B two; list B has no majority, so čl. 62 st. 2 gives it none. -/
theorem conflict : GenuineConflict byMajority proportional := by
  refine ⟨fifteenTen, ⟨Norm.applies_of_no_exceptions rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by unfold OverThreshold fifteenTen; decide, by unfold OverThreshold fifteenTen; decide⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨hs, _, hb⟩, ⟨_, hq, _⟩⟩
  have hs : c.a + c.b = 5 := hs
  have hb : 0 < c.b → 25 < 2 * 10 := hb
  have hq : 0 < c.a → 10 * (2 * c.a - 1) ≤ 15 * (2 * c.b + 1) := hq
  omega

/-- What the law gives in the witness: three seats and two. -/
theorem three_two : ByQuotients 15 10 { a := 3, b := 2 } := by unfold ByQuotients; decide

/-- Čl. 62 st. 2 read as a vote that confirms the result of the lists. -/
def confirmationOnly : Norm Ballot Seats :=
  { byMajority with deontic := .duty fun s c => c.a + c.b = s.seats }

/-- Control: on that reading the witness is no collision. -/
theorem no_collision_if_confirmation : ¬ Collide confirmationOnly proportional fifteenTen :=
  fun ⟨_, _, h⟩ => h { a := 3, b := 2 } ⟨rfl, rfl, three_two⟩

end BihLaw.Findings.Bih1567
