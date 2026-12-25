import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2279 (rejected): the mayor proclaims a budget the council has not adopted (FBiH 49/06 čl. 18 st. 3)

Rejected in MH-1704: the later budget law has displaced čl. 18 st. 3, so nothing is left to collide with the Constitution.

Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 49/06, 51/09; in force 7. 9. 2006):
* čl. 18 st. 3: 'Ukoliko vijeće ne usvoji budžet u roku od 90 dana od početka budžetske godine, načelnik/ca proglašava budžet.'

Zakon o budžetima u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 102/13 to 6/26; in force 2. 1. 2014, applied from
1. 1. 2014):
* čl. 7 st. 1: 'Budžete donose Parlament …, zakonodavna tijela kantona, odnosno gradska i općinska vijeća …'
* čl. 2 st. 1 tač. 1: an appropriation is the authorisation in the budget 'koje daje zakonodavno tijelo budžetskim korisnicima'.
* čl. 35 st. 11: 'Ukoliko se budžet ne donese do 31. marta, nakon toga neće se izvršavati rashodi u bilo koju svrhu osim otplate duga sve dok
  se budžet ne donese.' Čl. 38 applies čl. 35 'shodno' to cities and municipalities.
* čl. 105: 'U slučaju da su odredbe drugih zakona i propisa u suprotnosti sa ovim zakonom, primjenjivat će se ovaj zakon.'

Ustav Federacije Bosne i Hercegovine čl. VI.4 tač. b: 'Općinsko vijeće: … usvaja općinski budžet …'; čl. VI.A st. 5 tač. c for a city.

**Reading.** A budget is 'donesen' when the body of čl. 7 st. 1, the council, adopts it. A budget the mayor proclaims is not, so after
31 March čl. 35 st. 11 bars the spending under it. Čl. 18 st. 3 is contrary to that, and čl. 105 has the budget law applied. The budget law
is also the later act, and čl. 18 st. 3 is not narrower than čl. 35 st. 11: both govern a unit whose council has adopted no budget in the
first quarter (`settled`).

**The other reading**, that a proclaimed budget is 'donesen' too, leaves čl. 18 st. 3 standing (`no_collision_if_proclaimed_counts`), and
then it would collide with the Constitution (`conflict_if_not_displaced`). It is not taken: čl. 7 st. 1 names who 'donosi' the budget.
-/

namespace BihLaw.Findings.Bih2279

open BihLaw

/-- A day in a budget year of a municipality or city, since the budget law applies. -/
structure Day where
  year : Nat
  recent : 2014 ≤ year
  /-- 1 in a leap year, otherwise 0 -/
  leap : Nat
  /-- the number of the day in the year; 31 March is day 90 + leap -/
  day : Nat
  councilAdopted : Bool

inductive Conduct where
  /-- the mayor proclaims a budget and it is executed -/
  | proclaimedBudget
  /-- no budget yet; only debt is paid -/
  | debtOnly
  deriving Repr, DecidableEq

def srcBudgetLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
    article }

/-- 49/06 čl. 18 st. 3 as written (quoted above). Condition: 90 days have passed and the council has adopted no budget. -/
def mayorProclaims : Norm Day Conduct :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 49/06, 51/09", article := "čl. 18 st. 3" }
    enacted := 20060907
    scope := fun d => d.councilAdopted = false ∧ 90 < d.day
    deontic := .duty fun _ c => c = .proclaimedBudget }

/-- Budget law čl. 35 st. 11 with čl. 7 st. 1 and 38 (quoted above). Condition: after 31 March, no budget adopted by the council.
`overrides`: čl. 105. -/
def noSpending : Norm Day Conduct :=
  { source := srcBudgetLaw "čl. 35 st. 11"
    enacted := 20140102
    scope := fun d => d.councilAdopted = false ∧ 90 + d.leap < d.day
    overrides := fun _ => True
    deontic := .duty fun _ c => c = .debtOnly }

/-- 1 April 2026, no budget adopted. -/
def april : Day := { year := 2026, recent := by decide, leap := 0, day := 91, councilAdopted := false }

/-- The two federal laws do collide. -/
theorem collide_budget_law : Collide mayorProclaims noSpending april := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ?_⟩
  intro c ⟨h₁, h₂⟩
  have a : c = .proclaimedBudget := h₁
  have b : c = .debtOnly := h₂
  rw [a] at b
  cases b

/-- The budget law prevails: later, and by its čl. 105; no rule points to 49/06. -/
theorem settled : Settled noSpending mayorProclaims := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h : 90 + 1 < 91 :=
      (hp.2.2.1 { year := 2028, recent := by decide, leap := 1, day := 91, councilAdopted := false } ⟨rfl, by decide⟩).2
    omega
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · cases h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- Čl. 18 st. 3 as it stands beside the budget law: not applied since 1. 1. 2014 (čl. 105). -/
def mayorProclaimsToday : Norm Day Conduct :=
  { mayorProclaims with exceptions := [{ source := srcBudgetLaw "čl. 105", holds := fun d => 2014 ≤ d.year }] }

/-- Constitution čl. VI.4 tač. b, VI.A st. 5 tač. c (quoted above): the unit's budget is the one its council adopts. -/
def councilAdopts : Norm Day Conduct :=
  { source := { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
                article := "čl. VI.4 tač. b" }
    scope := fun _ => True
    deontic := .duty fun _ c => c ≠ .proclaimedBudget }

/-- Nothing is left of the pair with the Constitution. -/
theorem no_conflict : ¬ GenuineConflict mayorProclaimsToday councilAdopts := by
  intro ⟨d, hg⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, d.recent⟩) hg

/-- The reading not taken: a proclaimed budget is 'donesen', so čl. 35 st. 11 does not bar it. -/
def noSpendingUnlessProclaimed : Norm Day Conduct :=
  { noSpending with deontic := .duty fun _ c => c = .debtOnly ∨ c = .proclaimedBudget }

theorem no_collision_if_proclaimed_counts (d : Day) : ¬ Collide mayorProclaims noSpendingUnlessProclaimed d :=
  fun h => h.2.2 .proclaimedBudget ⟨rfl, Or.inr rfl⟩

/-- On that reading čl. 18 st. 3 stands and collides with the Constitution. -/
theorem conflict_if_not_displaced : GenuineConflict mayorProclaims councilAdopts :=
  ⟨april, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl trivial, fun _ h => h.2 h.1⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2279
