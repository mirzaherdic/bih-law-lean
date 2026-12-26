import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2432: severance of a Bosansko-podrinjski police officer declared surplus with exactly 15 years of service: six net salaries ('do 15 godina') vs 12 ('15 i više godina') (decree čl. 28 st. 2)

Formalized in MH-1833. The boundary shape of BIH-0075 ('do' beside 'jednaka ili veća od') and BIH-1663 ('do 15' beside 'najmanje 15'), both certified.

Uredba o plaćama, naknadama i platnoj listi policijskih službenika (Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23; "decree"), čl. 28:
* st. 1: an officer whose employment ends because of surplus has a right to a severance of 'najmanje šest' monthly net salaries.
* st. 2: 'Policijski službenik koji ima do 15 godina radnog staža ima pravo na otpremninu koja odgovara iznosu šest – mjesečnih neto plaća policijskog službenika
  u vrijeme kada je proglašen prekobrojnim, a policijski službenik koji ima 15 i više godina radnog staža ima pravo na otpremninu koja odgovara iznosu od 12
  njegovih plaća u vrijeme kada je proglašen prekobrojnim.'

**'Do 15 godina' is read as including 15.** The decree uses 'do' so where it can be checked: čl. 14 st. 1 pays an absence 'do 42 kalendarska dana' and st. 2 one 'preko
42 kalendarska dana', so day 42 belongs to 'do'. Its other neighbour here, '15 i više', speaks for the opposite: read as below 15 the two halves never meet
(`apart_if_exclusive`). The finding rests on this reading.

**The higher act** gives 12 salaries to an officer with 'najmanje 15 godina radnog staža' (Zakon o policijskim službenicima čl. 104 st. 2). It shows which half ought to
apply at 15 years, not that the first half says something else; it is another norm and is left out.

Modelling choices.
* Situation: a police officer of the canton whose employment ends because of surplus, by completed years of 'radni staž'.
* Conduct: the severance, as a number of the officer's monthly salaries at the time of the declaration. '12 njegovih plaća' is read as net salaries, as in the first half.
* St. 1 is a minimum both amounts meet (`minimum_met`), so it is no third rule.
-/

namespace BihLaw.Findings.Bih2432

open BihLaw BihLaw.Patterns

/-- A police officer of the canton whose employment ends. -/
structure Officer where
  /-- 'prestane radni odnos zbog prekobrojnosti' -/
  surplus : Bool
  /-- completed years of 'radni staž' when declared surplus -/
  years : Nat
  deriving Repr

def decreeSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw,
    act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23", article }

/-- Decree čl. 28 st. 2, first half (quoted above). Conditions: surplus; 'do 15 godina', read inclusive. -/
def sixRule : ClassRule Officer .year .count :=
  { source := decreeSource "čl. 28 st. 2"
    enacted := 20220716
    conditions := fun o => o.surplus = true
    measure := fun o => ⟨o.years⟩
    band := { upper := .atMost ⟨15⟩ }
    outcome := ⟨6⟩ }

/-- Decree čl. 28 st. 2, second half (quoted above). Conditions: surplus; '15 i više godina'. -/
def twelveRule : ClassRule Officer .year .count :=
  { source := decreeSource "čl. 28 st. 2"
    enacted := 20220716
    conditions := fun o => o.surplus = true
    measure := fun o => ⟨o.years⟩
    band := { lower := .atLeast ⟨15⟩ }
    outcome := ⟨12⟩ }

def six : Norm Officer (Qty .count) := sixRule.toNorm
def twelve : Norm Officer (Qty .count) := twelveRule.toNorm

/-- An officer declared surplus with `n` years of service. -/
def officer (n : Nat) : Officer := { surplus := true, years := n }

theorem collide : Collide six twelve (officer 15) :=
  ClassRule.collide (a := sixRule) (b := twelveRule)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, trivial, Nat.le_refl 15⟩)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl 15, trivial⟩)
    (by decide)

/-- An officer declared surplus with exactly 15 years of service: 'do 15 godina' gives six salaries, '15 i više godina' 12, and one severance is paid. One act, neither
half narrower (10 years only in the first, 20 only in the second), no clause on priority. -/
theorem conflict : GenuineConflict six twelve :=
  genuine_of_one_act collide rfl (t₁ := officer 10) (t₂ := officer 20)
    ⟨rfl, trivial, (by decide : 10 ≤ 15)⟩ (fun h => absurd (show 15 ≤ 10 from h.2.1) (by decide))
    ⟨rfl, (by decide : 15 ≤ 20), trivial⟩ (fun h => absurd (show 20 ≤ 15 from h.2.2) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The collision is at exactly 15 years and nowhere else. -/
theorem only_at_fifteen (o : Officer) (h : Collide six twelve o) : o.years = 15 := by
  have h₁ : o.years ≤ 15 := h.1.1.2.2
  have h₂ : 15 ≤ o.years := h.2.1.1.2.1
  omega

/-- Control, the other reading: with 'do 15 godina' read as below 15 no officer is under both halves. -/
theorem apart_if_exclusive (o : Officer) : ¬ (o.years < 15 ∧ 15 ≤ o.years) := by
  omega

/-- St. 1 ('najmanje šest') is met by both amounts. -/
theorem minimum_met : 6 ≤ sixRule.outcome.val ∧ 6 ≤ twelveRule.outcome.val := by decide

end BihLaw.Findings.Bih2432
