import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Findings.Bih1565
import BihLaw.Findings.Bih1826

/-!
# BIH-3502: which candidates of a list get its seats in the Assembly of Zeničko-dobojski kanton: those at the top of the list (Ustav ZDK čl. 29 st. 2, 3) vs first those with at least 20 % of the list's votes, by number of votes (Izborni zakon BiH čl. 13.5 st. 4, 13.6 st. 1)

Formalized in MH-2426. The twin of BIH-1565 and BIH-1826: the list, the order of the election law and its norms are those modules'
(`Bih1565.ListResult`, `lawOrder`, `overTwentyFirst`; `Bih1826.Vacancy`, `nextByLaw`); the cantonal norms are written here.

* Ustav Zeničko-dobojskog kantona, čl. 29 st. 1: 'Prije svakih izbora, svaka registrirana stranka objavljuje izbornu listu kandidata.' St. 2:
  'Poslanici u Skupštini biće birani sa vrha liste te stranke prema broju dobivenih glasova.' St. 3: 'Zamjene za poslanike vrše se od osoba koje
  slijede na ostatku liste.'
* Izborni zakon Bosne i Hercegovine, čl. 13.5 st. 4: 'Mandati za kantonalnu skupštinu koje je osvojila lista raspodjeljuju se najprije među
  kandidatima sa te liste, od kojih je svaki dobio najmanje dvadeset procenata (20%) od ukupnog broja važećih glasova koje je ta lista dobila, i to
  dodjelom mandata prema redoslijedu od najvećeg do najmanjeg broja glasova. Ako je pri tome ostalo još mandata … raspodjela mandata među preostalim
  kandidatima sa liste vrši se prema njihovom redoslijedu na listi.' Čl. 13.6 st. 1: a mandate that ended under čl. 1.10 'se dodjeljuje sljedećem
  kandidatu, u skladu sa članom 13.5 stav (4) ovog zakona'.

Text of the cantonal Constitution: no official consolidated text; the Assembly's own web copy of the text of 1995 with the amendments of the gazette
applied in the corpus.

Modelling choices, as in the twins.
* 'Prema broju dobivenih glasova' has two readings, and the pair collides on both: the party's votes, which fix how many are taken from the top
  (`topOfList`, `conflict`); or the candidates' own votes (`mostVotes`, `conflict_votes_reading`), which agrees with the law among those over 20 % but
  not for the seats left.
* Replacements are a second pair (`replacement_conflict`).
* Čl. 28 has the deputies elected by the voters 'na demokratskim i neposrednim izborima, tajnim glasanjem na cijeloj teritoriji Kantona, u skladu sa
  Ustavom Federacije i Zakonom'. It speaks of the voters' election, and the Constitution of the Federation it names first has the rule of čl. 29
  itself (čl. V.5 st. 4); it is no clause by which čl. 29 gives way, so no `yields`.
* Situation type: the list of a registered party (čl. 29 st. 1); the law governs coalitions and lists of independent candidates too.
* Two legal orders, neither text yields (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih3502

open Bih1565 (ListResult byVotes lawOrder overTwentyFirst)
open Bih1826 (Vacancy nextByLaw)

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .constitution,
    act := "Ustav Zeničko-dobojskog kantona",
    gazette := "Službene novine Federacije BiH 7/96; Službene novine Zeničko-dobojskog kantona 1/96, 10/00, 8/04, 10/04 (amandmani i ispravka)",
    article }

/-- Ustav ZDK čl. 29 st. 2 (quoted above), 'glasova' read as the party's votes. Condition encoded: the list won seats. Compliant: seated are the
first positions of the list, as many as it won seats. -/
def topOfList : Norm ListResult (Nat → Bool) :=
  { source := cantonal "čl. 29 st. 2"
    scope := fun r => 0 < r.seats
    deontic := .duty fun r seated => ∀ p, seated p = (r.positions.take r.seats).contains p }

/-- The same provision, 'glasova' read as the candidates' own votes. Compliant: seated are those with the most votes. -/
def mostVotes : Norm ListResult (Nat → Bool) :=
  { topOfList with deontic := .duty fun r seated => ∀ p, seated p = ((byVotes r r.positions).take r.seats).contains p }

/-- Witness: a list of ten candidates with 1,000 votes and two seats. The tenth has 250 votes, nobody else 200. -/
def twoSeats : ListResult :=
  { votes := [110, 90, 70, 60, 120, 80, 100, 50, 70, 250], total := 1000, seats := 2 }

theorem law_seats : (lawOrder twoSeats).take 2 = [10, 1] := by decide

/-- Position 2 is seated under čl. 29 st. 2 and not under čl. 13.5 st. 4, which seats positions 10 and 1. -/
theorem conflict : GenuineConflict topOfList overTwentyFirst :=
  ⟨twoSeats, ⟨Norm.applies_of_no_exceptions rfl (Nat.succ_pos _), Norm.applies_of_no_exceptions rfl (Nat.succ_pos _),
    fun _ ⟨ha, hb⟩ => absurd ((ha 2).symm.trans (hb 2)) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Read as the candidates' own votes, čl. 29 st. 2 seats positions 10 and 5 of the same list, čl. 13.5 st. 4 positions 10 and 1. -/
theorem conflict_votes_reading : GenuineConflict mostVotes overTwentyFirst :=
  ⟨twoSeats, ⟨Norm.applies_of_no_exceptions rfl (Nat.succ_pos _), Norm.applies_of_no_exceptions rfl (Nat.succ_pos _),
    fun _ ⟨ha, hb⟩ => absurd ((ha 1).symm.trans (hb 1)) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Ustav ZDK čl. 29 st. 3 (quoted above). Condition encoded: a deputy's mandate ended. Compliant: the first position of the list not seated yet. -/
def nextOnList : Norm Vacancy (Option Nat) :=
  { source := cantonal "čl. 29 st. 3"
    scope := fun v => v.ended = true
    deontic := .duty fun v next => next = v.list.positions.find? fun p => !v.seated.contains p }

/-- A list with one seat and 1,000 votes; positions 3 (300) and 2 (250) are over 20 %. Position 3 was seated and left: čl. 29 st. 3 gives the vacant
seat to position 1, čl. 13.6 st. 1 to position 2. -/
theorem replacement_conflict : GenuineConflict nextOnList nextByLaw :=
  ⟨Bih1826.vacancy, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => absurd (Eq.trans (Eq.symm ha) hb) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3502
