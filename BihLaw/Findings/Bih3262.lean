import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Findings.Bih1826

/-!
# BIH-3262: which candidates of a list get its seats in the Assembly of Kanton 10, also when one falls vacant: those next at the top of the list (Ustav HBŽ čl. 21 st. 4) vs first those with at least 20 % of the list's votes, by number of votes (Izborni zakon BiH čl. 13.5 st. 4, 13.6 st. 1)

Formalized in MH-2263. The twin of BIH-1565 (Zapadnohercegovački kanton) and BIH-1826 (Hercegovačko-neretvanski kanton): the list, the order
of the election law, its two norms and the vacancy are those modules' (`ListResult`, `lawOrder`, `overTwentyFirst`, `Vacancy`, `nextByLaw`);
the cantonal norms are written here.

* Ustav Hercegbosanske županije, čl. 21 st. 4: 'Izabrani zastupnici Skupštine iz svake stranke su osobe s vrha te stranke, prema broju
  dobijenih glasova. Zamjene za zastupnike vrši se od osoba koje slijede na vrhu ostatka liste.'
* Izborni zakon Bosne i Hercegovine, čl. 13.5 st. 4: 'Mandati za kantonalnu skupštinu koje je osvojila lista raspodjeljuju se najprije među
  kandidatima sa te liste, od kojih je svaki dobio najmanje dvadeset procenata (20%) od ukupnog broja važećih glasova koje je ta lista
  dobila, i to dodjelom mandata prema redoslijedu od najvećeg do najmanjeg broja glasova. Ako je pri tome ostalo još mandata … raspodjela
  mandata među preostalim kandidatima sa liste vrši se prema njihovom redoslijedu na listi.'
* Čl. 13.6 st. 1: 'Ako mandat kandidata sa liste političke stranke, koalicije, ili nezavisnih kandidata prestane u skladu sa članom 1.10
  ovog zakona, mandat se dodjeljuje sljedećem kandidatu, u skladu sa članom 13.5 stav (4) ovog zakona.'

Text of the cantonal Constitution: 3/96, transcribed from the gazette's scan, with the later amendments applied in the corpus (none touches
čl. 21 st. 4). The paragraph was looked up on the scan in MH-2263: it is printed as quoted.

Modelling choices.
* **The first sentence is misprinted**: 's vrha te stranke', where the parallel constitutions have 's vrha liste te stranke'. The main theorem
  (`conflict`) therefore rests on the second sentence alone, whose words are whole: a vacant seat goes to the next at the top of what is left
  of the list.
* The first sentence is a second pair (`seats_conflict`), on the reading that it means the top of the party's list: the second sentence
  speaks of the 'ostatak liste', the rest left when the top is taken, and st. 3 has each party publish the 'popis svojih kandidata'.
* 'Prema broju dobijenih glasova' has two readings: the party's votes, which fix how many are taken from the top; or the candidates' own
  votes, which put them in order. Both pairs collide on both (`conflict_votes_reading`, `seats_conflict_votes_reading`).
* The situation is a registered party's list (st. 2, 3), which both texts govern; the law also governs coalitions and lists of independents.
* Čl. 21 st. 1 has the deputies elected 'sukladno Ustavu Federacije i zakonu': it speaks of the election by the voters and is no clause by
  which st. 4 gives way, so no `yields`. The federal Constitution has the same rule as st. 4 (čl. V.5 st. 4).
* Two legal orders, neither text yields (`unsettled_of_order_ne`). The state law rules on cantonal assemblies in its chapter 13; that names
  the norm to apply, the defect stays.
-/

namespace BihLaw.Findings.Bih3262

open Bih1565 (ListResult byVotes lawOrder overTwentyFirst)
open Bih1826 (Vacancy nextByLaw twoSeats nobodyOver)

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .constitution,
    act := "Ustav Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)",
    article }

/-- Ustav HBŽ čl. 21 st. 4, second sentence (quoted above). Condition encoded: a deputy's mandate ended. Compliant: the first position of the list not seated yet. -/
def nextOnList : Norm Vacancy (Option Nat) :=
  { source := cantonal "čl. 21 st. 4"
    scope := fun v => v.ended = true
    deontic := .duty fun v next => next = v.list.positions.find? fun p => !v.seated.contains p }

/-- The same sentence, if the rest of the list is put in the order of the candidates' own votes. -/
def nextByVotes : Norm Vacancy (Option Nat) :=
  { nextOnList with deontic := .duty fun v next => next = (byVotes v.list v.list.positions).find? fun p => !v.seated.contains p }

/-- A list with one seat and 1,000 votes; positions 1 (300) and 3 (250) are over 20 %. Position 1 was seated and left. -/
def firstLeft : Vacancy :=
  { list := { votes := [300, 150, 250, 140, 160], total := 1000, seats := 1 }, seated := [1], ended := true }

/-- Position 1 had the seat under every rule: first of the list, most votes, first in the order of čl. 13.5 st. 4. So the vacancy does not
depend on how the seat was first given. -/
theorem firstLeft_seated_by_all : firstLeft.list.positions.take 1 = firstLeft.seated ∧
    (byVotes firstLeft.list firstLeft.list.positions).take 1 = firstLeft.seated ∧
    (lawOrder firstLeft.list).take 1 = firstLeft.seated := by decide

/-- The same with nobody left over 20 %: position 4 has 190 votes, position 2 has 50. -/
def firstLeftNobodyOver : Vacancy :=
  { list := { votes := [300, 50, 150, 190, 180, 130], total := 1000, seats := 1 }, seated := [1], ended := true }

/-- The first on the list leaves the seat: čl. 21 st. 4 gives it to position 2, the next on the list, čl. 13.6 st. 1 to position 3, the only
other candidate over 20 %. -/
theorem conflict : GenuineConflict nextOnList nextByLaw :=
  ⟨firstLeft, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => absurd (Eq.trans (Eq.symm ha) hb) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- With the rest of the list ordered by the candidates' own votes: position 4 (190 votes) against position 2, the next on the list, whom
čl. 13.5 st. 4 calls when nobody left is over 20 %. -/
theorem conflict_votes_reading : GenuineConflict nextByVotes nextByLaw :=
  ⟨firstLeftNobodyOver, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => absurd (Eq.trans (Eq.symm ha) hb) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Ustav HBŽ čl. 21 st. 4, first sentence (quoted above), 's vrha te stranke' read as the top of the party's list, 'glasova' read as the party's votes. Condition encoded: the list of a party won seats. Compliant: seated are
the first positions of the list, as many as it won seats. -/
def topOfList : Norm ListResult (Nat → Bool) :=
  { source := cantonal "čl. 21 st. 4"
    scope := fun r => 0 < r.seats
    deontic := .duty fun r seated => ∀ p, seated p = (r.positions.take r.seats).contains p }

/-- The same sentence, 'glasova' read as the candidates' own votes. Compliant: seated are those with the most votes. -/
def mostVotes : Norm ListResult (Nat → Bool) :=
  { topOfList with deontic := .duty fun r seated => ∀ p, seated p = ((byVotes r r.positions).take r.seats).contains p }

/-- A list of ten candidates with 1,000 votes and two seats (`Bih1826.twoSeats`); the tenth has 250 votes, nobody else 200. čl. 21 st. 4 seats
positions 1 and 2, čl. 13.5 st. 4 positions 10 and 1: position 2 is seated under one and not under the other. -/
theorem seats_conflict : GenuineConflict topOfList overTwentyFirst :=
  ⟨twoSeats, ⟨Norm.applies_of_no_exceptions rfl (Nat.succ_pos _), Norm.applies_of_no_exceptions rfl (Nat.succ_pos _),
    fun _ ⟨ha, hb⟩ => absurd ((ha 2).symm.trans (hb 2)) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A list with one seat on which nobody has 20 % (`Bih1826.nobodyOver`): read as the candidates' own votes, čl. 21 st. 4 seats position 6
(190 votes), čl. 13.5 st. 4 the first of the list. -/
theorem seats_conflict_votes_reading : GenuineConflict mostVotes overTwentyFirst :=
  ⟨nobodyOver, ⟨Norm.applies_of_no_exceptions rfl (Nat.succ_pos _), Norm.applies_of_no_exceptions rfl (Nat.succ_pos _),
    fun _ ⟨ha, hb⟩ => absurd ((ha 1).symm.trans (hb 1)) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3262
