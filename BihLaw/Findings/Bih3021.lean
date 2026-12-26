import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Findings.Bih1826

/-!
# BIH-3021: which candidates of a list get its seats in the Assembly of Srednjobosanski kanton: those at the top of the list (Ustav SBK čl. 29 st. 2) vs first those with at least 20 % of the list's votes, by number of votes (Izborni zakon BiH čl. 13.5 st. 4, 13.6 st. 1)

Formalized in MH-2101. The twin of BIH-1565 (Zapadnohercegovački kanton) and BIH-1826 (Hercegovačko-neretvanski kanton): the list, the order of the
election law, its two norms and the vacancy are those modules' (`ListResult`, `lawOrder`, `overTwentyFirst`, `Vacancy`, `nextByLaw`); the cantonal
norms are written here.

* Ustav Srednjobosanskog kantona, čl. 29 st. 1: 'Prije svakih izbora, svaka registrovana stranka objavljuje izbornu listu kandidata.' St. 2:
  'Zastupnici u Skupštini Kantona bit će birani s vrha liste te stranke prema broju dobivenih glasova. Zamjene za zastupnike vrše se od osoba koje
  slijede na ostatku liste.'
* Izborni zakon Bosne i Hercegovine, čl. 13.5 st. 4: 'Mandati za kantonalnu skupštinu koje je osvojila lista raspodjeljuju se najprije među
  kandidatima sa te liste, od kojih je svaki dobio najmanje dvadeset procenata (20%) od ukupnog broja važećih glasova koje je ta lista dobila, i to
  dodjelom mandata prema redoslijedu od najvećeg do najmanjeg broja glasova. Ako je pri tome ostalo još mandata … raspodjela mandata među preostalim
  kandidatima sa liste vrši se prema njihovom redoslijedu na listi.'
* Čl. 13.6 st. 1: 'Ako mandat kandidata sa liste političke stranke, koalicije, ili nezavisnih kandidata prestane u skladu sa članom 1.10 ovog zakona,
  mandat se dodjeljuje sljedećem kandidatu, u skladu sa članom 13.5 stav (4) ovog zakona.'

Text of the cantonal Constitution: the Assembly's own edition of 2014, not the gazette.

Modelling choices.
* The situation is a registered party's list, which both texts govern; the law also governs coalitions and lists of independents.
* 'Prema broju dobivenih glasova' has two readings, and the pair collides on both: the party's votes, which fix how many are taken from the top
  (`topOfList`, `conflict`); or the candidates' own votes (`mostVotes`, `conflict_votes_reading`), which agrees with the law among those over 20 % but
  not for the seats left.
* Replacements (second sentence of st. 2, čl. 13.6 st. 1) are a second pair (`replacement_conflict`).
* Čl. 28 st. 1 has the deputies elected 'na demokratskim i neposrednim izborima, tajnim glasanjem …, u skladu s Ustavom i zakonom': it speaks of the
  voters' election, and of the Constitution beside the law; it is no clause by which čl. 29 gives way, so no `yields`.
* Two legal orders, neither text yields (`unsettled_of_order_ne`). The state law rules on cantonal assemblies in its chapter 13; that names the norm to
  apply, the defect stays.
-/

namespace BihLaw.Findings.Bih3021

open Bih1565 (ListResult byVotes lawOrder overTwentyFirst)
open Bih1826 (Vacancy nextByLaw twoSeats nobodyOver vacancy)

/-- Čl. 29 st. 2 of the canton's Constitution. -/
def article29 : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .constitution,
    act := "Ustav Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04",
    article := "čl. 29 st. 2" }

/-- Ustav SBK čl. 29 st. 2, first sentence (quoted above), 'glasova' read as the party's votes. Condition encoded: the list won seats. Compliant:
seated are the first positions of the list, as many as it won seats. -/
def topOfList : Norm ListResult (Nat → Bool) :=
  { source := article29
    scope := fun r => 0 < r.seats
    deontic := .duty fun r seated => ∀ p, seated p = (r.positions.take r.seats).contains p }

/-- The same sentence, 'glasova' read as the candidates' own votes. Compliant: seated are those with the most votes. -/
def mostVotes : Norm ListResult (Nat → Bool) :=
  { topOfList with deontic := .duty fun r seated => ∀ p, seated p = ((byVotes r r.positions).take r.seats).contains p }

/-- Witness: a list of ten candidates with 1,000 votes and two seats; the tenth has 250 votes, nobody else 200. Čl. 29 st. 2 seats positions 1 and 2,
čl. 13.5 st. 4 positions 10 and 1: position 2 is seated under one and not under the other. -/
theorem conflict : GenuineConflict topOfList overTwentyFirst :=
  ⟨twoSeats, ⟨Norm.applies_of_no_exceptions rfl (Nat.succ_pos _), Norm.applies_of_no_exceptions rfl (Nat.succ_pos _),
    fun _ ⟨ha, hb⟩ => absurd ((ha 2).symm.trans (hb 2)) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A list with one seat on which nobody has 20 %: read as the candidates' own votes, čl. 29 st. 2 seats position 6 (190 votes), čl. 13.5 st. 4 the
first of the list. -/
theorem conflict_votes_reading : GenuineConflict mostVotes overTwentyFirst :=
  ⟨nobodyOver, ⟨Norm.applies_of_no_exceptions rfl (Nat.succ_pos _), Norm.applies_of_no_exceptions rfl (Nat.succ_pos _),
    fun _ ⟨ha, hb⟩ => absurd ((ha 1).symm.trans (hb 1)) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Ustav SBK čl. 29 st. 2, second sentence (quoted above). Condition encoded: a deputy's mandate ended. Compliant: the first position of the list not
seated yet. -/
def nextOnList : Norm Vacancy (Option Nat) :=
  { source := article29
    scope := fun v => v.ended = true
    deontic := .duty fun v next => next = v.list.positions.find? fun p => !v.seated.contains p }

/-- A list with one seat and 1,000 votes; positions 3 (300) and 2 (250) are over 20 %; position 3 was seated and left. Čl. 29 st. 2 gives the seat to
position 1, čl. 13.6 st. 1 to position 2. -/
theorem replacement_conflict : GenuineConflict nextOnList nextByLaw :=
  ⟨vacancy, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => absurd (Eq.trans (Eq.symm ha) hb) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3021
