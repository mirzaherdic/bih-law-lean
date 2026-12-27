import BihLaw.Defeasible

/-!
# BIH-3751 (rejected): no budget of the Federation on 1 January: dissolution of both houses (Ustav Federacije BiH čl. IV.A.16 st. 2) and adoption by 31 March (Zakon o budžetima u FBiH čl. 35)

Formalized in MH-2475.

* Constitution čl. IV.A.16 st. 2: 'Predsjednik Federacije raspušta oba doma kad oni ne uspiju donijeti budžet Federacije prije početka budžetske godine.'
* Budget law čl. 35 st. 1: 'Ukoliko Parlament ne donese budžet prije početka fiskalne godine privremeno se, na osnovu odluke o privremenom finansiranju, nastavlja finansiranje …'; st. 2: the
  Government takes that decision; st. 10: 'Budžet se mora donijeti najkasnije do 31. marta tekuće godine.'
* Izborni zakon BiH čl. 14.3 st. 2, 3: early elections within 90 days of the dissolution, and not less than 30 days after they are called. Čl. 5.32 st. 1: the results are confirmed, as a rule, within
  30 days of the elections.

**The duties can all be met.** The President dissolves, the Government pays under temporary financing, and the budget must be adopted by 31 March by whichever houses then sit: st. 10
names no particular ones. This holds on both readings of when the houses must be dissolved: the Constitution sets no time, so the dissolution can follow the adoption (`later_dissolution`); and
if 'kad' means at once, new houses elected in early February can still adopt in March (`dissolution_at_once`). That is tight, and nothing collides only because it is possible.

**What would collide**: a dissolution at once with elections on the last day the election law allows (`collide_if_elections_on_last_day`), or a duty of the very houses that failed
(`conflict_if_same_houses`). The first is a choice of the date by the election commission; the second is not in the text. Čl. 35 lets the year go on without a budget, but does not say that the houses stay.

Days are counted from 1 January = 0; 31 March is day 89 (90 in a leap year, which only gives more time).
-/

namespace BihLaw.Findings.Bih3751

open BihLaw

/-- A budget year of the Federation. -/
structure Year where
  /-- the houses had adopted the budget before 1 January -/
  adoptedInTime : Bool
  deriving Repr

/-- What the President, the Government, the election commission and the houses do, by day. -/
structure Course where
  financing : Bool
  dissolved : Nat
  called : Nat
  elected : Nat
  /-- the results are confirmed and the new houses sit -/
  sitting : Nat
  adopted : Nat
  deriving Repr

def constitution : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08", article := "čl. IV.A.16 st. 2" }

def budgetLaw : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26", article := "čl. 35 st. 1, 2, 10" }

/-- The times of the election law; thirty days for the confirmation of the results are taken in full. -/
def electionTimes (c : Course) : Prop :=
  c.dissolved ≤ c.called ∧ c.called + 30 ≤ c.elected ∧ c.elected ≤ c.dissolved + 90 ∧ c.elected + 30 ≤ c.sitting

/-- The budget is adopted by houses that sit: the old ones before the dissolution, or the new ones. -/
def byHousesInOffice (c : Course) : Prop := c.adopted < c.dissolved ∨ c.sitting ≤ c.adopted

/-- Constitution čl. IV.A.16 st. 2: without a budget on 1 January the houses are dissolved. `inTime` says what the reader takes as the time for it. -/
def dissolve (inTime : Nat → Prop) : Norm Year Course :=
  { source := constitution
    scope := fun s => s.adoptedInTime = false
    deontic := .duty fun _ c => inTime c.dissolved ∧ electionTimes c }

/-- Budget law čl. 35: temporary financing, and the budget adopted by 31 March. -/
def adoptByMarch : Norm Year Course :=
  { source := budgetLaw
    scope := fun s => s.adoptedInTime = false
    deontic := .duty fun _ c => c.financing = true ∧ byHousesInOffice c ∧ c.adopted ≤ 89 }

/-- Dissolved on 1 January, elections called the next day and held on day 31, the new houses sit on day 61 and adopt on day 80. -/
def atOnce : Course := { financing := true, dissolved := 0, called := 1, elected := 31, sitting := 61, adopted := 80 }

/-- Adopted on day 40 by the old houses, dissolved after that. -/
def afterwards : Course := { financing := true, dissolved := 41, called := 42, elected := 100, sitting := 130, adopted := 40 }

theorem dissolution_at_once : ¬ GenuineConflict (dissolve (· = 0)) adoptByMarch :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h atOnce
    ⟨⟨rfl, by decide, by decide, by decide, by decide⟩, rfl, .inr (by decide), by decide⟩

theorem later_dissolution : ∃ c, electionTimes c ∧ c.adopted < c.dissolved ∧ c.adopted ≤ 89 :=
  ⟨afterwards, ⟨by decide, by decide, by decide, by decide⟩, by decide, by decide⟩

/-- The rejection: with no time set for the dissolution, as the Constitution is written. -/
theorem not_genuine : ¬ GenuineConflict (dissolve fun _ => True) adoptByMarch :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h atOnce
    ⟨⟨trivial, by decide, by decide, by decide, by decide⟩, rfl, .inr (by decide), by decide⟩

/-! ## What would collide -/

/-- If the houses must be dissolved at once and the elections are held on the 90th day, no course meets 31 March. -/
theorem collide_if_elections_on_last_day (c : Course) (h0 : c.dissolved = 0) (ht : electionTimes c) (h90 : c.elected = c.dissolved + 90)
    (hb : byHousesInOffice c) : ¬ c.adopted ≤ 89 := by
  obtain ⟨_, _, _, h4⟩ := ht
  rcases hb with hb | hb <;> omega

/-- Čl. 35 st. 10 read as a duty of the houses that failed. -/
def sameHousesAdopt : Norm Year Course :=
  { adoptByMarch with deontic := .duty fun _ c => c.financing = true ∧ c.adopted < c.dissolved ∧ c.adopted ≤ 89 }

/-- On that reading, with a dissolution at once, the two collide. -/
theorem conflict_if_same_houses : GenuineConflict (dissolve (· = 0)) sameHousesAdopt :=
  ⟨⟨false⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, by
      rintro c ⟨⟨h0, _⟩, _, h1, _⟩
      have h0 : c.dissolved = 0 := h0
      omega⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩

end BihLaw.Findings.Bih3751
