import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1960 (rejected): ceiling of a municipality's temporary financing in Zapadnohercegovački kanton: up to the three-month average of the previous year (ŽZH Zakon o lokalnoj samoupravi čl. 26a) vs not above last year's execution for the same period less capital investments (FBiH Zakon o principima lokalne samouprave čl. 18 st. 2)

Formalized in MH-1407.

**Why it is rejected.** The FBiH Zakon o budžetima applies its čl. 35 to municipalities 'shodno' (čl. 38). St. 4 has the words of the cantonal rule: "obavlja se srazmjerno
sredstvima utrošenim u istom periodu a najviše do tromjesečnog prosjeka za prethodnu fiskalnu godinu". The same words must be read alike in both.
* **As a permission** to spend up to that amount (which the finding needs): then the budget law allows what 49/06 čl. 18 st. 2 forbids. It is
  later than 49/06, of the same order and rank, and its čl. 105 says: "U slučaju da su odredbe drugih zakona i propisa u suprotnosti sa ovim
  zakonom, primjenjivat će se ovaj zakon." The federal pair is settled for the budget law (`federal_pair_settled`), and where the lower ceiling of
  49/06 would bite it is not applied (`not_genuine`).
* **As a ceiling**: two ceilings, and spending within the lower one keeps both (`no_collision_if_ceilings`).

Without the budget law, and read as a permission, there would be a conflict (`conflict_without_105`): that was the state of the law until 1. 1. 2014 at most.

Modelling choices.
* Conduct: what the unit spends in the first quarter, in fening. Debt, aid and earmarked revenue (budget law čl. 35 st. 5) are left out of all amounts.
* 'Srazmjerno sredstvima utrošenim u istom periodu a (odnosno) najviše do tromjesečnog prosjeka' joins two limits: the smaller one counts.
* 49/06: last year's execution for the same period less capital investments, but not less those whose carrying out continues this year.
-/

namespace BihLaw.Findings.Bih1960

open BihLaw BihLaw.Patterns

/-- A municipality or city in the canton financed without a budget, for the whole first quarter. -/
structure Unit where
  /-- last year's spending in the same period -/
  samePeriod : Nat
  /-- of that, capital investments that do not continue this year -/
  finishedCapital : Nat
  /-- a quarter of last year's whole spending -/
  quarterAverage : Nat
  /-- a new budget has been adopted -/
  adopted : Bool
  /-- day of the budget year -/
  day : Nat
  /-- the last day of March: 90, in a leap year 91 -/
  lastOfMarch : Nat
  deriving Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

def budget (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o lokalnoj samoupravi Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/09, 18/11, 11/17", article }

/-- The limit of čl. 35 st. 4 of the budget law and of the cantonal čl. 26a. -/
def averageLimit (u : Unit) : Qty .fening := ⟨min u.samePeriod u.quarterAverage⟩

/-- The limit of 49/06 čl. 18 st. 2. -/
def principlesLimit (u : Unit) : Qty .fening := ⟨u.samePeriod - u.finishedCapital⟩

/-- Cantonal čl. 26a, first and third paragraph, read as a permission: "financiranje se obavlja privremeno, a najduže za prva tri mjeseca fiskalne godine"; "obavlja se
razmjerno sredstvima utrošenim u istom razdoblju, odnosno najviše do tromjesečnog prosjeka za prethodnu fiskalnu godinu". -/
def cantonMay : Norm Unit (Qty .fening) :=
  { source := canton "čl. 26a"
    enacted := 20120106
    scope := fun u => u.adopted = false ∧ u.day ≤ u.lastOfMarch
    deontic := mayUpTo averageLimit }

/-- FBiH budget law čl. 35 st. 1, 3, 4 with čl. 38, read as a permission. `overrides`: čl. 105, quoted above. -/
def budgetMay : Norm Unit (Qty .fening) :=
  { source := budget "čl. 35 st. 4, čl. 38"
    enacted := 20140101
    scope := fun u => u.adopted = false ∧ u.day ≤ u.lastOfMarch
    overrides := fun src => src.act = (fbih "").act
    deontic := mayUpTo averageLimit }

/-- 49/06 čl. 18 st. 2 as written: "Do usvajanja novog budžeta, najduže 90 dana nakon početka budžetske godine, finansiranje jedinice lokalne samouprave ne može biti
veće od realizacije budžeta za isti period prethodne godine umanjenog za kapitalne investicije, izuzevši kapitalne investicije čija se realizacija
nastavlja u tekućoj godini." -/
def principlesAsWritten : Norm Unit (Qty .fening) :=
  { source := fbih "čl. 18 st. 2"
    enacted := 20060907
    scope := fun u => u.adopted = false ∧ u.day ≤ 90 ∧ u.day ≤ u.lastOfMarch
    deontic := atMost principlesLimit }

/-- A municipality that spent 2.000.000 KM in the first quarter of last year, 800.000 KM of it on capital works finished since, and
8.800.000 KM in the whole year; day 60 of the new year. -/
def witness : Unit :=
  { samePeriod := 200000000, finishedCapital := 80000000, quarterAverage := 220000000, adopted := false, day := 60, lastOfMarch := 90 }

/-- 2.000.000 KM is within the average limit and above the limit of 49/06, 1.200.000 KM. -/
theorem witness_clash : Deontic.Clash (mayUpTo averageLimit) (atMost principlesLimit) witness :=
  ⟨⟨200000000⟩, by show 200000000 ≤ min 200000000 220000000; decide,
    by show ¬ (200000000 ≤ 200000000 - 80000000); decide⟩

/-- Čl. 105 aims at the case where the two federal laws are contrary: the budget law allows more than 49/06. -/
def Contrary (u : Unit) : Prop := u.adopted = false ∧ u.day ≤ u.lastOfMarch ∧ principlesLimit u < averageLimit u

/-- 49/06 čl. 18 st. 2 with what čl. 105 of the budget law takes out of it. -/
def principlesApplied : Norm Unit (Qty .fening) :=
  { principlesAsWritten with exceptions := [{ source := budget "čl. 105", holds := Contrary }] }

/-- **The rejection**, read as a permission: where 49/06 still applies its limit is not below the cantonal one. -/
theorem not_genuine : ¬ GenuineConflict cantonMay principlesApplied := by
  intro ⟨u, ⟨hc, hp, c, hle, hgt⟩, _⟩
  have hnc := hp.2 _ (List.Mem.head _)
  have h1 : c.val ≤ (averageLimit u).val := hle
  have h2 : ¬ c.val ≤ (principlesLimit u).val := hgt
  exact hnc ⟨hc.1.1, hc.1.2, by show (principlesLimit u).val < (averageLimit u).val; omega⟩

/-- The two federal laws collide on the witness if the budget law gives a permission. -/
theorem federal_pair_collides : Collide budgetMay principlesAsWritten witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, witness_clash⟩

/-- Čl. 105 for the case it is written for, both laws covering it (the first 90 days): the conditions are then the same, and the later law with the
clause prevails. Only the 91st day of a leap year falls under the budget law alone; that accident of the calendar does not make 49/06 a special law. -/
def budgetMayNinety : Norm Unit (Qty .fening) := { budgetMay with scope := principlesAsWritten.scope }

theorem federal_pair_settled : Settled budgetMayNinety principlesAsWritten := by
  refine ⟨⟨.express, rfl, Or.inr ⟨rfl, rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨h1, h2⟩ => h2 h1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- The cantonal rule read as a ceiling. -/
def cantonCeiling : Norm Unit (Qty .fening) := { cantonMay with deontic := atMost averageLimit }

/-- **The rejection**, read as a ceiling: two ceilings never clash, even with 49/06 as written. -/
theorem no_collision_if_ceilings (u : Unit) : ¬ Collide cantonCeiling principlesAsWritten u :=
  fun hc => not_clash_atMost_atMost averageLimit principlesLimit u hc.2.2

/-- What the finding would be without the budget law. -/
theorem conflict_without_105 : GenuineConflict cantonMay principlesAsWritten :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, witness_clash⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1960
