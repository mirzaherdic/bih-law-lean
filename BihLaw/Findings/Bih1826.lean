import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Findings.Bih1565

/-!
# BIH-1826: which candidates of a list get its seats in the Assembly of Hercegovačko-neretvanski kanton: those at the top of the list (Ustav HNK čl. 26 st. 2, 3) vs first those with at least 20 % of the list's votes, by number of votes (Izborni zakon BiH čl. 13.5 st. 4, 13.6 st. 1)

Formalized in MH-1332. The twin of BIH-1565 (Zapadnohercegovački kanton): the list, the order of the election law and its norm are that
module's (`Bih1565.ListResult`, `lawOrder`, `overTwentyFirst`); the cantonal norms are written here.

* Ustav Hercegovačko-neretvanskog kantona, čl. 26 st. 2: 'Poslanici u Skupštini Kantona bit će birani sa vrha liste te stranke prema broju
  dobivenih glasova.' St. 3: 'Zamjene za poslanike vrše se od osoba koje slijede sa ostatka vrha liste.'
* Izborni zakon Bosne i Hercegovine, čl. 13.5 st. 4: 'Mandati za kantonalnu skupštinu koje je osvojila lista raspodjeljuju se najprije među
  kandidatima sa te liste, od kojih je svaki dobio najmanje dvadeset procenata (20%) od ukupnog broja važećih glasova koje je ta lista
  dobila, i to dodjelom mandata prema redoslijedu od najvećeg do najmanjeg broja glasova. Ako je pri tome ostalo još mandata … raspodjela
  mandata među preostalim kandidatima sa liste vrši se prema njihovom redoslijedu na listi.'
* Čl. 13.6 st. 1: 'Ako mandat kandidata sa liste političke stranke, koalicije, ili nezavisnih kandidata prestane u skladu sa članom 1.10
  ovog zakona, mandat se dodjeljuje sljedećem kandidatu, u skladu sa članom 13.5 stav (4) ovog zakona.'

Text of the cantonal Constitution: the Assembly's retyped copy with its amendments applied in the corpus, not the gazette.

Modelling choices.
* 'Prema broju dobivenih glasova' has two readings, and the pair collides on both: the party's votes, which fix how many are taken from the
  top (`topOfList`, `conflict`; 'sa vrha liste' then keeps its meaning and st. 3 fits); or the candidates' own votes (`mostVotes`,
  `conflict_votes_reading`), which agrees with the law among those over 20 % but not for the seats left.
* Replacements (st. 3, čl. 13.6 st. 1) are a second pair (`replacement_conflict`): the next on the list against the next in the order of the
  election law.
* Čl. 25 has the deputies elected 'na demokratskim i neposrednim izborima, tajnim glasanjem na cijelom teritoriju Kantona u skladu sa Ustavom
  i Zakonom': it speaks of the voters' election, and of the Constitution beside the law; it is no clause by which čl. 26 gives way, so no
  `yields`. Čl. 23 names the election law only for the national structure of the deputies. The federal Constitution has the same rule as
  čl. 26 (čl. V.5 st. 4).
* Two legal orders, neither text yields (`unsettled_of_order_ne`). The state law rules on cantonal assemblies in its chapter 13; that names
  the norm to apply, the defect stays.
-/

namespace BihLaw.Findings.Bih1826

open Bih1565 (ListResult byVotes lawOrder overTwentyFirst election)

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04",
    article }

/-- Ustav HNK čl. 26 st. 2 (quoted above), 'glasova' read as the party's votes. Condition encoded: the list won seats. Compliant: seated are
the first positions of the list, as many as it won seats. -/
def topOfList : Norm ListResult (Nat → Bool) :=
  { source := cantonal "čl. 26 st. 2"
    scope := fun r => 0 < r.seats
    deontic := .duty fun r seated => ∀ p, seated p = (r.positions.take r.seats).contains p }

/-- The same provision, 'glasova' read as the candidates' own votes. Compliant: seated are those with the most votes. -/
def mostVotes : Norm ListResult (Nat → Bool) :=
  { topOfList with deontic := .duty fun r seated => ∀ p, seated p = ((byVotes r r.positions).take r.seats).contains p }

/-- Witness: a list of ten candidates with 1,000 votes and two seats. The tenth has 250 votes, nobody else 200. -/
def twoSeats : ListResult :=
  { votes := [120, 60, 100, 40, 90, 110, 80, 70, 80, 250], total := 1000, seats := 2 }

theorem law_seats : (lawOrder twoSeats).take 2 = [10, 1] := by decide

/-- Position 2 is seated under čl. 26 st. 2 and not under čl. 13.5 st. 4, which seats positions 10 and 1. -/
theorem conflict : GenuineConflict topOfList overTwentyFirst :=
  ⟨twoSeats, ⟨Norm.applies_of_no_exceptions rfl (Nat.succ_pos _), Norm.applies_of_no_exceptions rfl (Nat.succ_pos _),
    fun _ ⟨ha, hb⟩ => absurd ((ha 2).symm.trans (hb 2)) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A list with one seat and 1,000 votes on which nobody has 20 %: position 6 has 190 votes, position 1 has 50. -/
def nobodyOver : ListResult :=
  { votes := [50, 150, 100, 120, 130, 190, 140, 120], total := 1000, seats := 1 }

/-- Read as the candidates' own votes, čl. 26 st. 2 seats position 6, čl. 13.5 st. 4 position 1. -/
theorem conflict_votes_reading : GenuineConflict mostVotes overTwentyFirst :=
  ⟨nobodyOver, ⟨Norm.applies_of_no_exceptions rfl (Nat.succ_pos _), Norm.applies_of_no_exceptions rfl (Nat.succ_pos _),
    fun _ ⟨ha, hb⟩ => absurd ((ha 1).symm.trans (hb 1)) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A seat of a list that has become vacant. -/
structure Vacancy where
  list : ListResult
  /-- Positions seated so far, the one whose mandate ended included. -/
  seated : List Nat
  /-- The mandate ended in a way čl. 1.10 of the election law names. -/
  ended : Bool
  deriving Repr, DecidableEq

/-- Ustav HNK čl. 26 st. 3 (quoted above). Condition encoded: a deputy's mandate ended. Compliant: the first position of the list not
seated yet. -/
def nextOnList : Norm Vacancy (Option Nat) :=
  { source := cantonal "čl. 26 st. 3"
    scope := fun v => v.ended = true
    deontic := .duty fun v next => next = v.list.positions.find? fun p => !v.seated.contains p }

/-- Izborni zakon čl. 13.6 st. 1 (quoted above). Condition encoded: the mandate ended under čl. 1.10. Compliant: the next in the order of
čl. 13.5 st. 4. -/
def nextByLaw : Norm Vacancy (Option Nat) :=
  { source := election "čl. 13.6 st. 1"
    scope := fun v => v.ended = true
    deontic := .duty fun v next => next = (lawOrder v.list).find? fun p => !v.seated.contains p }

/-- Witness: a list with one seat and 1,000 votes; positions 3 (300) and 2 (250) are over 20 %. Position 3 was seated and left. -/
def vacancy : Vacancy :=
  { list := { votes := [150, 250, 300, 140, 160], total := 1000, seats := 1 }, seated := [3], ended := true }

/-- Čl. 26 st. 3 gives the vacant seat to position 1, čl. 13.6 st. 1 to position 2. -/
theorem replacement_conflict : GenuineConflict nextOnList nextByLaw :=
  ⟨vacancy, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => absurd (Eq.trans (Eq.symm ha) hb) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1826
