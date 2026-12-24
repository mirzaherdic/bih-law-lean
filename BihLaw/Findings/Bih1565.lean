import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1565: which candidates of a list get its seats in the Assembly of Zapadnohercegovački kanton: those at the top of the list (Ustav ŽZH čl. 21 st. 4) vs first those with at least 20 % of the list's votes, by number of votes (Izborni zakon BiH čl. 13.5 st. 4)

Formalized in MH-1084.

Ustav Županije Zapadnohercegovačke, čl. 21 st. 4: 'Izabrani zastupnici Skupštine iz svake stranke su osobe s vrha liste te stranke, prema
broju dobijenih glasova.'

Izborni zakon Bosne i Hercegovine, čl. 13.5 st. 4: 'Mandati za kantonalnu skupštinu koje je osvojila lista raspodjeljuju se najprije među
kandidatima sa te liste, od kojih je svaki dobio najmanje dvadeset procenata (20%) od ukupnog broja važećih glasova koje je ta lista
dobila, i to dodjelom mandata prema redoslijedu od najvećeg do najmanjeg broja glasova. Ako je pri tome ostalo još mandata … raspodjela
mandata među preostalim kandidatima sa liste vrši se prema njihovom redoslijedu na listi.'

Text of the cantonal Constitution: that of 1996 with its 52 amendments applied in the corpus (no official consolidated text).

Modelling choices.
* Situation: a party's list (each candidate's votes, in the order of the list), the list's valid votes and the seats it won. Conduct: which
  positions of the list are seated.
* **'Prema broju dobijenih glasova'** has two readings, and the pair collides on both.
  - The party's votes, which fix how many are taken from the top (`topOfList`, `conflict`). 'Osobe s vrha liste' then keeps its meaning,
    and st. 5 ('osoba koje slijede na vrhu ostatka liste') fits.
  - The candidates' own votes, which put the list in order (`mostVotes`): it then agrees with the law among those over 20 %, but not for
    the seats left, which the law gives by the order of the list (`conflict_votes_reading`).
* **Witness**: a real list of the general elections of 2022 (results service of the Central Election Commission, www.izbori.ba/api_2018,
  canton 8): 3,068 votes, two seats; positions 20, 10 and 6 were over 20 %. The law seats 20 and 10, čl. 21 st. 4 positions 1 and 2.
* Čl. 21 st. 1 has the deputies elected 'sukladno Ustavu Federacije i zakonu': it speaks of the voters' election, not of st. 4, and is no
  clause by which st. 4 gives way, so no `yields`. The federal Constitution has the same rule as st. 4 (čl. V.5 st. 4).
* Two legal orders, neither text yields (`unsettled_of_order_ne`). The election law sets the 'principi' for elections at all levels (čl. 1.1)
  and rules on cantonal assemblies in its chapter 13; that names the norm to apply, the defect stays.
-/

namespace BihLaw.Findings.Bih1565

/-- A list and its result. -/
structure ListResult where
  /-- Votes of each candidate, in the order of the list. -/
  votes : List Nat
  /-- Valid votes of the list. -/
  total : Nat
  /-- Seats the list won. -/
  seats : Nat
  deriving Repr, DecidableEq

/-- Votes of the candidate at position `p` (from 1). -/
def ListResult.votesOf (r : ListResult) (p : Nat) : Nat := r.votes.getD (p - 1) 0

/-- The positions of the list, from 1. -/
def ListResult.positions (r : ListResult) : List Nat := (List.range r.votes.length).map (· + 1)

/-- Inserts position `p` before the first position with fewer votes. -/
def insertByVotes (r : ListResult) (p : Nat) : List Nat → List Nat
  | [] => [p]
  | q :: qs => if r.votesOf q < r.votesOf p then p :: q :: qs else q :: insertByVotes r p qs

/-- Positions from the most votes to the fewest; equal votes keep the order of the list. -/
def byVotes (r : ListResult) (ps : List Nat) : List Nat := ps.foldl (fun acc p => insertByVotes r p acc) []

/-- At least 20 % of the list's valid votes. -/
def ListResult.overFifth (r : ListResult) (p : Nat) : Bool := decide (r.total ≤ 5 * r.votesOf p)

/-- The order of čl. 13.5 st. 4: those over 20 % by votes, then the others by the order of the list. -/
def lawOrder (r : ListResult) : List Nat :=
  byVotes r (r.positions.filter r.overFifth) ++ r.positions.filter fun p => !r.overFifth p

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

/-- Ustav ŽZH čl. 21 st. 4 (quoted above), 'glasova' read as the party's votes. Condition encoded: the list won seats. Compliant: seated
are the first positions of the list, as many as it won seats. -/
def topOfList : Norm ListResult (Nat → Bool) :=
  { source := cantonal "čl. 21 st. 4"
    scope := fun r => 0 < r.seats
    deontic := .duty fun r seated => ∀ p, seated p = (r.positions.take r.seats).contains p }

/-- The same provision, 'glasova' read as the candidates' own votes. Compliant: seated are those with the most votes. -/
def mostVotes : Norm ListResult (Nat → Bool) :=
  { topOfList with deontic := .duty fun r seated => ∀ p, seated p = ((byVotes r r.positions).take r.seats).contains p }

/-- Izborni zakon čl. 13.5 st. 4 (quoted above). Condition encoded: the list won seats. Compliant: seated are the first in `lawOrder`. -/
def overTwentyFirst : Norm ListResult (Nat → Bool) :=
  { source := election "čl. 13.5 st. 4"
    scope := fun r => 0 < r.seats
    deontic := .duty fun r seated => ∀ p, seated p = ((lawOrder r).take r.seats).contains p }

/-- Witness: the list of 2022 described above. -/
def list2022 : ListResult :=
  { votes := [481, 154, 450, 52, 517, 681, 32, 142, 38, 951, 152, 40, 95, 85, 77, 96, 179, 56, 612, 1004]
    total := 3068
    seats := 2 }

theorem law_seats_2022 : (lawOrder list2022).take 2 = [20, 10] := by decide

/-- Position 1 is seated under čl. 21 st. 4 and not under čl. 13.5 st. 4, which seats positions 20 and 10. -/
theorem conflict : GenuineConflict topOfList overTwentyFirst :=
  ⟨list2022, ⟨Norm.applies_of_no_exceptions rfl (Nat.succ_pos _), Norm.applies_of_no_exceptions rfl (Nat.succ_pos _),
    fun _ ⟨ha, hb⟩ => absurd ((ha 1).symm.trans (hb 1)) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A list with one seat and 1,000 votes on which nobody has 20 %: position 1 has 50 votes, position 2 has 150. -/
def nobodyOver : ListResult := { votes := [50, 150], total := 1000, seats := 1 }

/-- Read as the candidates' own votes, čl. 21 st. 4 seats position 2, čl. 13.5 st. 4 position 1. -/
theorem conflict_votes_reading : GenuineConflict mostVotes overTwentyFirst :=
  ⟨nobodyOver, ⟨Norm.applies_of_no_exceptions rfl (Nat.succ_pos _), Norm.applies_of_no_exceptions rfl (Nat.succ_pos _),
    fun _ ⟨ha, hb⟩ => absurd ((ha 1).symm.trans (hb 1)) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1565
