import BihLaw.Findings.Bih3262

/-!
# BIH-3464: which candidates of a list get its seats in the Assembly of Unsko-sanski kanton: those at the top of the party's list (Constitution of the canton čl. V.A.4 st. 2) vs first those with at least 20 % of the list's votes, by number of votes (Izborni zakon BiH čl. 13.5 st. 4, 13.6 st. 1)

Formalized in MH-2422. The twin of BIH-1565 (Zapadnohercegovački kanton), BIH-1826 (Hercegovačko-neretvanski kanton) and BIH-3273 (Posavina): the list, the
order of the election law, its two norms, the vacancy and the witnesses are those modules' and `BihLaw.Findings.Bih3262`'s; the cantonal norms are written here.

* Ustav Unsko-sanskog kantona čl. V.A.4 st. 2 (official consolidated text 1/04; not changed by 11/04): 'Prije svakih izbora svaka registrirana stranka
  objavljuje izbornu listu kandidata. Poslanici će biti birani s vrha liste stranke prema broju dobivenih glasova; zamjene za poslanike obavljaju se od osoba
  koje slijede na ostatku liste.'
* Izborni zakon Bosne i Hercegovine, čl. 13.5 st. 4: 'Mandati za kantonalnu skupštinu koje je osvojila lista raspodjeljuju se najprije među kandidatima sa te
  liste, od kojih je svaki dobio najmanje dvadeset procenata (20%) od ukupnog broja važećih glasova koje je ta lista dobila, i to dodjelom mandata prema
  redoslijedu od najvećeg do najmanjeg broja glasova. Ako je pri tome ostalo još mandata … raspodjela mandata među preostalim kandidatima sa liste vrši se
  prema njihovom redoslijedu na listi.'
* Čl. 13.6 st. 1: 'Ako mandat kandidata sa liste političke stranke, koalicije, ili nezavisnih kandidata prestane u skladu sa članom 1.10 ovog zakona, mandat se
  dodjeljuje sljedećem kandidatu, u skladu sa članom 13.5 stav (4) ovog zakona.'

Modelling choices.
* 'Prema broju dobivenih glasova' has two readings, and the pair collides on both: the party's votes, which fix how many are taken from the top (`conflict`); or
  the candidates' own votes (`conflict_votes_reading`), which agrees with the law among those over 20 % but not for the seats left.
* Replacements (the second half of the sentence, čl. 13.6 st. 1) are a second pair (`replacement_conflict`, `replacement_conflict_votes_reading`).
* The situation is a registered party's list, which both texts govern; the law also governs coalitions and lists of independents.
* No clause of čl. V.A.4 gives way to a law. The federal Constitution has the same rule (čl. V.5 st. 4).
* Two legal orders (`unsettled_of_order_ne`). The state law rules on cantonal assemblies in its chapter 13; that names the norm to apply, the defect stays.
-/

namespace BihLaw.Findings.Bih3464

open Bih1565 (ListResult byVotes overTwentyFirst)
open Bih1826 (Vacancy nextByLaw twoSeats nobodyOver)
open Bih3262 (firstLeft firstLeftNobodyOver)

/-- Čl. V.A.4 st. 2 of the canton's Constitution. -/
def cantonal : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .constitution,
    act := "Ustav Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst; Sl. list 1/95, 2/97, Sl. glasnik 9/99, 5/00, 3/03, 11/03), 11/04",
    article := "čl. V.A.4 st. 2" }

/-- 'Poslanici će biti birani s vrha liste stranke prema broju dobivenih glasova', 'glasova' read as the party's votes. Condition encoded: the list of a party
won seats. Compliant: seated are the first positions of the list, as many as it won seats. -/
def topOfList : Norm ListResult (Nat → Bool) :=
  { source := cantonal
    scope := fun r => 0 < r.seats
    deontic := .duty fun r seated => ∀ p, seated p = (r.positions.take r.seats).contains p }

/-- The same words, 'glasova' read as the candidates' own votes. Compliant: seated are those with the most votes. -/
def mostVotes : Norm ListResult (Nat → Bool) :=
  { topOfList with deontic := .duty fun r seated => ∀ p, seated p = ((byVotes r r.positions).take r.seats).contains p }

/-- A list of ten candidates with 1,000 votes and two seats (`Bih1826.twoSeats`); the tenth has 250 votes, nobody else 200. Čl. V.A.4 st. 2 seats positions 1
and 2, čl. 13.5 st. 4 positions 10 and 1: position 2 is seated under one and not under the other. -/
theorem conflict : GenuineConflict topOfList overTwentyFirst :=
  ⟨twoSeats, ⟨Norm.applies_of_no_exceptions rfl (Nat.succ_pos _), Norm.applies_of_no_exceptions rfl (Nat.succ_pos _),
    fun _ ⟨ha, hb⟩ => absurd ((ha 2).symm.trans (hb 2)) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A list with one seat on which nobody has 20 % (`Bih1826.nobodyOver`): read as the candidates' own votes, čl. V.A.4 st. 2 seats position 6 (190 votes),
čl. 13.5 st. 4 the first of the list. -/
theorem conflict_votes_reading : GenuineConflict mostVotes overTwentyFirst :=
  ⟨nobodyOver, ⟨Norm.applies_of_no_exceptions rfl (Nat.succ_pos _), Norm.applies_of_no_exceptions rfl (Nat.succ_pos _),
    fun _ ⟨ha, hb⟩ => absurd ((ha 1).symm.trans (hb 1)) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- 'Zamjene za poslanike obavljaju se od osoba koje slijede na ostatku liste.' Condition encoded: a deputy's mandate ended. Compliant: the first position of the
list not seated yet. -/
def nextOnList : Norm Vacancy (Option Nat) :=
  { source := cantonal
    scope := fun v => v.ended = true
    deontic := .duty fun v next => next = v.list.positions.find? fun p => !v.seated.contains p }

/-- The same words, if the rest of the list is put in the order of the candidates' own votes. -/
def nextByVotes : Norm Vacancy (Option Nat) :=
  { nextOnList with deontic := .duty fun v next => next = (byVotes v.list v.list.positions).find? fun p => !v.seated.contains p }

/-- The first on the list leaves the seat: the Constitution gives it to position 2, the next on the list, čl. 13.6 st. 1 to position 3, the only other
candidate over 20 %. -/
theorem replacement_conflict : GenuineConflict nextOnList nextByLaw :=
  ⟨firstLeft, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => absurd (Eq.trans (Eq.symm ha) hb) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- With the rest of the list ordered by the candidates' own votes: position 4 (190 votes) against position 2, the next on the list, whom čl. 13.5 st. 4 calls
when nobody left is over 20 %. -/
theorem replacement_conflict_votes_reading : GenuineConflict nextByVotes nextByLaw :=
  ⟨firstLeftNobodyOver, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => absurd (Eq.trans (Eq.symm ha) hb) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a list whose leading candidates are also the only ones over 20 %, in order: seating the first two honours both. -/
theorem no_collision_same_order :
    ¬ Collide topOfList overTwentyFirst { votes := [400, 300, 100, 100, 100], total := 1000, seats := 2 } :=
  fun ⟨_, _, h⟩ => h (fun p => [1, 2].contains p) ⟨fun _ => rfl, fun _ => rfl⟩

end BihLaw.Findings.Bih3464
