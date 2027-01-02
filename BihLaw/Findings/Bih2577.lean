import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2577: reward fund: 2,50 % of the institution's net pay (rewards decision čl. 4 st. 1) vs at most 2,50 % of the net pay of those entitled to a reward (pay law čl. 27 st. 2)

Formalized in MH-1903.

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (Službeni glasnik BiH 50/08 to 41/26; "PL"), čl. 27:
* st. 2: 'Fond za nagrade može iznositi maksimalno do 2,50% od ukupnih godišnjih netoplaća zaposlenih koji imaju pravo na isplatu stimulacije u instituciji Bosne i Hercegovine.'
* st. 4: 'Fond za nagrade iskazuje se kao posebna budžetska stavka.'

Odluka o okvirnim kriterijima za dodjelu novčane nagrade zaposlenim u institucijama Bosne i Hercegovine (31/10, 4/23, 32/23):
* čl. 4 st. 1: 'Ukupan fond za isplatu novčane nagrade, propisan članom 27. stav (2) Zakona, planira se u procentu od 2,50% od iznosa neto plate institicije Bosne i Hercegovine utvrđene
  godišnjim budžetom.'
* čl. 6 st. 2: 'Pravo na novčanu nagradu iz stava (1) ovog člana ne pripada rukovodiocu i zamjeniku rukovodioca institucije.'

**One fund, two bases.** Both rules are about the fund as planned in the budget. The decision counts the net pay of the whole institution, the law only that of the employees with a right to a
reward, and by čl. 6 st. 2 the head and the deputy have none. Read as meaning the same base as the law it refers to, the decision leaves no collision (`no_collision_if_same_base`); its words
name the institution.

**'Planira se u procentu od 2,50%'** fixes the share. Read as a ceiling, like čl. 4 st. 3 ('Maksimalan iznos'), it leaves no collision, since a smaller fund meets both
(`no_collision_if_ceiling`). St. 3 is about the rewards paid out in the year, not the fund planned, and is not used.
-/

namespace BihLaw.Findings.Bih2577

open BihLaw

/-- The yearly net pay that an institution of BiH financed from the budget (PL čl. 2 a) plans for the year, in fening. -/
structure Payroll where
  /-- of the employees with a right to a reward -/
  entitled : Nat
  /-- of the head and the deputy head (decision čl. 6 st. 2) -/
  heads : Nat
  deriving Repr

/-- PL čl. 27 st. 2 (quoted above): the fund is at most 2,50 % of the net pay of those entitled. The conduct is the fund planned, in fening. -/
def law : Norm Payroll Nat :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, 72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26",
                article := "čl. 27 st. 2" }
    enacted := 20080701
    scope := fun _ => True
    deontic := .duty fun p fund => 10000 * fund ≤ 250 * p.entitled }

/-- Rewards decision čl. 4 st. 1 (quoted above): the fund is 2,50 % of the net pay of the institution, the head and the deputy included. -/
def decision : Norm Payroll Nat :=
  { source := { jurisdiction := .state, rank := .bylaw,
                act := "Odluka o okvirnim kriterijima za dodjelu novčane nagrade zaposlenim u institucijama Bosne i Hercegovine",
                gazette := "Službeni glasnik BiH 31/10, 4/23, 32/23", article := "čl. 4 st. 1" }
    enacted := 20100325
    scope := fun _ => True
    deontic := .duty fun p fund => 10000 * fund = 250 * (p.entitled + p.heads) }

/-- Every institution that plans some pay for a head or a deputy is a case of the collision. -/
theorem collide_of_rule (p : Payroll) (hh : 0 < p.heads) : Collide decision law p := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro fund ⟨h1, h2⟩
  have h1' : 10000 * fund = 250 * (p.entitled + p.heads) := h1
  have h2' : 10000 * fund ≤ 250 * p.entitled := h2
  omega

/-- An institution plans 1.000.000 KM of net pay for the year, 80.000 KM of it for the head and the deputy. -/
def witness : Payroll := { entitled := 92000000, heads := 8000000 }

theorem unsettled : ¬ Settled decision law ∧ ¬ Settled law decision :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The decision orders a fund of 25.000 KM; the law allows at most 23.000 KM. The decision stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict decision law :=
  ⟨witness, collide_of_rule witness (by decide), unsettled⟩

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law decision witness := by
  have hc := collide_of_rule witness (by decide)
  exact (superior_beats_posterior (a := law) (b := decision) rfl (by decide) (fun h => h) (fun h => h) hc.2.1 hc.1).2

/-! ## Controls -/

/-- Without pay of a head or a deputy, where 2,50 % is a whole sum, the decision's fund is the law's maximum. -/
theorem no_collision_without_heads (p : Payroll) (k : Nat) (hh : p.heads = 0) (hk : p.entitled = 40 * k) : ¬ Collide decision law p := by
  intro hc
  apply hc.2.2 k
  constructor
  · show 10000 * k = 250 * (p.entitled + p.heads)
    omega
  · show 10000 * k ≤ 250 * p.entitled
    omega

/-- The reading not taken: 'neto plata institucije' means the base of the law's čl. 27 st. 2. -/
def decisionSameBase : Norm Payroll Nat := { decision with deontic := .duty fun p fund => 10000 * fund = 250 * p.entitled }

theorem no_collision_if_same_base : ¬ Collide decisionSameBase law witness :=
  fun hc => hc.2.2 2300000 ⟨by show 10000 * 2300000 = 250 * 92000000; decide, by show 10000 * 2300000 ≤ 250 * 92000000; decide⟩

/-- The reading not taken: the decision's 2,50 % is a maximum. -/
def decisionCeiling : Norm Payroll Nat := { decision with deontic := .duty fun p fund => 10000 * fund ≤ 250 * (p.entitled + p.heads) }

theorem no_collision_if_ceiling (p : Payroll) : ¬ Collide decisionCeiling law p :=
  fun hc => hc.2.2 0 ⟨Nat.zero_le _, Nat.zero_le _⟩

end BihLaw.Findings.Bih2577
