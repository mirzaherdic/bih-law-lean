import BihLaw.Defeasible

/-!
# BIH-3740: which candidates of a party's list get its seats in the House of Representatives of the Federation: those at the top of the list (Ustav Federacije BiH čl. IV.A.3 st. 2) vs first those with at least 20 % of the list's votes, by number of votes (Izborni zakon BiH čl. 10.7 st. 2, čl. 9.8 st. 2)

Formalized in MH-2474, after BIH-1565 (the same clash with the constitution of one canton).

**Ustav Federacije Bosne i Hercegovine, čl. IV.A.3 st. 2**: 'Prije svakih izbora, svaka registrirana stranka objavljuje izbornu listu kandidata. Izabrani poslanici u Predstavničkom domu iz svake stranke osobe su sa vrha liste te stranke, prema broju dobijenih glasova. Zamjene za poslanike vrše se od osoba koje slijede na ostatku liste.'

**Izborni zakon Bosne i Hercegovine**, čl. 10.7 st. 2: 'Mandati koje lista dobije raspodjeljuju se među kandidatima sa liste na način utvrđen u članu 9.8 stav (2) ovog zakona.' Čl. 9.8 st. 2: 'Mandati koje lista dobije raspodjeljuju se najprije među kandidatima sa liste, od kojih je svaki
dobio najmanje dvadeset procenata (20%) od ukupnog broja važećih glasova koje je dobila ta lista i to dodjelom mandata redoslijedom od najvećeg do najmanjeg broja glasova. Ako ima još mandata koje treba dodijeliti listi, a preostali kandidati su dobili manje od dvadeset procenata (20%) …, raspodjela mandata među preostalim kandidatima te liste vrši se prema njihovom redoslijedu na listi.' Replacements: čl. 10.8 st. 2, 9.10 st. 1.

Modelling choices.
* Situation: a list in one constituency (the votes of each candidate, in the order of the list), its valid votes and the seats it won. Conduct: which positions of the list are seated.
* **'Prema broju dobijenih glasova'** has two readings, and the pair collides on both: the party's votes, which fix how many persons are taken from the top (`topOfList`, `conflict`); the candidates' own votes, which put the list in order (`mostVotes`,
  `conflict_votes_reading`): it then agrees with the law among those over 20 %, not for the seats left, which the law gives by the order of the list.
* The Constitution speaks of the list of a registered party. Coalitions and independent candidates are outside its rule (`partyList`).
* Only the seats of a constituency. Compensatory seats go by the order of their own list (čl. 10.6 st. 1) and do not collide (`regular`). The Constitution speaks of one list of the party for the whole Federation (st. 1, 2); the law has one per constituency.
  The rule is applied to each list; nothing in the clash depends on their number.
* Both rules presuppose that the list has enough candidates; otherwise the law moves the seat elsewhere (čl. 10.7 st. 3). Equal votes keep the order of the list, which the law does not decide: no witness has equal votes at the point that matters.
* Two legal orders, and neither text yields (`unsettled_of_order_ne`). Čl. IX.4 st. 1 of the Constitution leaves later elections to election laws of the Federation's Parliament: it names no exception to čl. IV.A.3 st. 2 and does not speak of a state law.
-/

namespace BihLaw.Findings.Bih3740

/-- A list in one constituency and its result. -/
structure ListResult where
  /-- the list of a registered party, not of a coalition or of independent candidates -/
  partyList : Bool
  /-- the seats of a constituency, not compensatory seats -/
  regular : Bool
  /-- votes of each candidate, in the order of the list -/
  votes : List Nat
  /-- valid votes of the list -/
  total : Nat
  /-- seats the list won -/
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

/-- 'najmanje dvadeset procenata (20%) od ukupnog broja važećih glasova' of the list. -/
def ListResult.overFifth (r : ListResult) (p : Nat) : Bool := decide (r.total ≤ 5 * r.votesOf p)

/-- The order of the election law: those with at least 20 % by votes, then the others by the order of the list. -/
def lawOrder (r : ListResult) : List Nat :=
  byVotes r (r.positions.filter r.overFifth) ++ r.positions.filter fun p => !r.overFifth p

def federal : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08", article := "čl. IV.A.3 st. 2" }

def election (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24", article }

/-- Constitution čl. IV.A.3 st. 2, second sentence (quoted above), 'glasova' read as the party's votes. Conditions: a party's list, seats of a constituency, which won seats and has enough candidates. Compliant: seated are the first positions, as many as it won seats. -/
def topOfList : Norm ListResult (Nat → Bool) :=
  { source := federal
    scope := fun r => r.partyList = true ∧ r.regular = true ∧ 0 < r.seats ∧ r.seats ≤ r.votes.length
    deontic := .duty fun r seated => ∀ p, seated p = (r.positions.take r.seats).contains p }

/-- The same sentence, 'glasova' read as the candidates' own votes. Compliant: seated are those with the most votes. -/
def mostVotes : Norm ListResult (Nat → Bool) :=
  { topOfList with deontic := .duty fun r seated => ∀ p, seated p = ((byVotes r r.positions).take r.seats).contains p }

/-- Election law čl. 10.7 st. 2, čl. 9.8 st. 2 (quoted above). Conditions: a list, of whatever kind, seats of a constituency, which won seats and has enough candidates. Compliant: seated are the first in `lawOrder`. -/
def overTwentyFirst : Norm ListResult (Nat → Bool) :=
  { source := election "čl. 10.7 st. 2, čl. 9.8 st. 2"
    scope := fun r => r.regular = true ∧ 0 < r.seats ∧ r.seats ≤ r.votes.length
    deontic := .duty fun r seated => ∀ p, seated p = ((lawOrder r).take r.seats).contains p }

/-- A party's list with 1,000 valid votes and one seat: the first candidate has 150 votes, the second 250, the fifth 300. -/
def witness : ListResult := { partyList := true, regular := true, votes := [150, 250, 100, 90, 300], total := 1000, seats := 1 }

theorem law_order_witness : lawOrder witness = [5, 2, 1, 3, 4] := by decide

/-- The witness in words: the list won one seat. The Constitution seats its first candidate; the election law seats the fifth, who has 30 % of the list's votes, more than anybody else. -/
theorem conflict : GenuineConflict topOfList overTwentyFirst :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
    fun _ ⟨ha, hb⟩ => absurd ((ha 1).symm.trans (hb 1)) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A party's list with one seat on which nobody has 20 %: the first candidate has 50 of 1,000 votes, the second 150. -/
def nobodyOver : ListResult := { partyList := true, regular := true, votes := [50, 150], total := 1000, seats := 1 }

/-- Read as the candidates' own votes, the Constitution seats position 2 there and the election law position 1. -/
theorem conflict_votes_reading : GenuineConflict mostVotes overTwentyFirst :=
  ⟨nobodyOver, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
    fun _ ⟨ha, hb⟩ => absurd ((ha 1).symm.trans (hb 1)) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Replacements -/

/-- A seat of the list falls vacant; `seated` are the positions that have or had a seat. -/
structure Vacancy where
  list : ListResult
  seated : List Nat

/-- The first position in `order` that has not had a seat. -/
def Vacancy.next (v : Vacancy) (order : List Nat) : Option Nat := order.find? fun p => !v.seated.contains p

/-- Constitution čl. IV.A.3 st. 2, third sentence: 'Zamjene za poslanike vrše se od osoba koje slijede na ostatku liste.' Conditions: a party's list, seats of a constituency, somebody left on it. Conduct: the position that gets the seat. -/
def nextOnList : Norm Vacancy (Option Nat) :=
  { source := federal
    scope := fun v => v.list.partyList = true ∧ v.list.regular = true ∧ (v.next v.list.positions).isSome = true
    deontic := .duty fun v c => c = v.next v.list.positions }

/-- Election law čl. 10.8 st. 2, čl. 9.10 st. 1: 'mandat se dodjeljuje sljedećem kandidatu', in accordance with the paragraph on 20 %. -/
def nextByVotes : Norm Vacancy (Option Nat) :=
  { source := election "čl. 10.8 st. 2, čl. 9.10 st. 1"
    scope := fun v => v.list.regular = true ∧ (v.next v.list.positions).isSome = true
    deontic := .duty fun v c => c = v.next (lawOrder v.list) }

/-- The candidate at position 5 gives up the seat: the Constitution gives it to the first on the list, the law to the second, who has 25 % of the votes. -/
theorem conflict_replacement : GenuineConflict nextOnList nextByVotes :=
  ⟨⟨witness, [5]⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨ha, hb⟩ => absurd (ha.symm.trans hb) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Control -/

/-- A list on which the candidates with the most votes stand first. -/
def agreeing : ListResult := { partyList := true, regular := true, votes := [300, 250, 100], total := 1000, seats := 2 }

/-- There both rules seat the same persons: the clash depends on the order of the votes. -/
theorem no_collision_if_order_agrees : ¬ Collide topOfList overTwentyFirst agreeing := by
  intro h
  have e : agreeing.positions.take agreeing.seats = (lawOrder agreeing).take agreeing.seats := by decide
  exact h.2.2 (fun p => (agreeing.positions.take agreeing.seats).contains p) ⟨fun _ => rfl, fun p => by rw [e]⟩

end BihLaw.Findings.Bih3740
