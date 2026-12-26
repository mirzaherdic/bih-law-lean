import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2420: seniority increase of a Bosansko-podrinjski police officer: 0,6 % for each completed year (decree čl. 13 st. 4) vs the federal 0,5 % with which the cantonal rule must be aligned (FBiH čl. 31 st. 1, 7 st. 3)

Formalized in MH-1833. The conflict rests on the open term of its twins BIH-1310 and BIH-1410: what 'usklađen' asks of the rate.

Uredba o plaćama, naknadama i platnoj listi policijskih službenika (Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23; "decree"),
čl. 13 st. 4: 'Plaća policijskog službenika iz stava (1) ovog člana uvećava se za 0,6% za svaku navršenu godinu radnog staža, s tim da ukupno
povećanje ne može biti veće od 20%.'

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 31 st. 1: 'Visina i način ostvarivanja plaća, … koeficijenti i platni razredi policijskih službenika u kantonalnim ministarstvima unutrašnjih
  poslova …, utvrdit će se kantonalnim propisom koji će sadržavati načela iz člana 4. ovog zakona i biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9.
  ovog zakona.'
* čl. 7 st. 3: 'Plaća iz stava 2. ovog člana se povećava za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno povećanje ne može biti veće od 20 %.'

**'Kantonalni propis'** is not in doubt here, unlike for a collective agreement (BIH-1542): a decree of the cantonal Government is one.

**Why an open term.** The text supports two readings of 'usklađen' and does not choose; U-36/11, read in full in MH-1577, does not settle it.
* The rate binds: čl. 31 st. 1 separates the principles (čl. 4), which the rule must 'sadržavati', from the articles with which it must be 'usklađen';
  čl. 7 st. 3 states one rate; where the canton may depart from the law's figures the law says so (čl. 33, 34).
* Only the elements bind: čl. 31 st. 1 leaves the 'visina' of the pay to the canton; 'usklađen' with čl. 9 cannot mean equal figures, since čl. 33 lets
  the canton prescribe its own coefficients; the Court upheld čl. 31 to 35 as a frame of principles. On this reading, or if 0,5 % is a minimum, nothing
  collides (`compatible_if_elements_only`, `compatible_if_minimum`).

Modelling choices.
* Situation: a police officer of the canton whose salary is the basic salary alone, by years of service: 'navršena' (decree) and 'puna godina radnog
  staža' (FBiH) are the same measure.
* Conduct: the increase the canton's rule sets and the canton pays, in basis points of that salary.
-/

namespace BihLaw.Findings.Bih2420

open BihLaw BihLaw.Patterns

/-- A police officer of the canton's Uprava policije, paid the basic salary with no supplement. -/
structure Officer where
  /-- 'navršena' or 'puna godina radnog staža' -/
  completedYears : Nat
  deriving Repr

/-- The total increase in basis points at `rate` for each completed year, at most 20 %. -/
def increase (rate : Nat) (o : Officer) : Nat := min (rate * o.completedYears) 2000

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10", article }

/-- FBiH čl. 31 st. 1: the cantonal rule is to be 'usklađen sa … čl. 6., 7. i 9.'. Held to be met when the alignment with čl. 7 st. 3 covers its rate of
0,5 % as a fixed figure, not only its elements (an increase for each full year, a ceiling). -/
def alignedInRate : OpenTerm Officer :=
  { term := "biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona"
    source := fbihSource "čl. 31 st. 1"
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether a cantonal rule is aligned only with the same rate, or also with the same elements and another rate" }

/-- Decree čl. 13 st. 4 (quoted above).

Conditions: a police officer of the canton (the situation type). -/
def cantonalIncrease : Norm Officer (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw,
                act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika",
                gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23", article := "čl. 13 st. 4" }
    enacted := 20220716
    scope := fun _ => True
    deontic := exactly fun o => ⟨increase 60 o⟩ }

/-- FBiH čl. 31 st. 1 with čl. 7 st. 3 (quoted above): the canton's increase is the federal one.

Condition encoded: 'usklađen' covers the rate (open term). -/
def federalIncrease : Norm Officer (Qty .basisPoint) :=
  { source := fbihSource "čl. 31 st. 1"
    enacted := 20100730
    scope := fun o => alignedInRate.Holds o
    deontic := exactly fun o => ⟨increase 50 o⟩ }

/-- An officer with exactly 10 completed years. -/
def witness : Officer := { completedYears := 10 }

/-- If the alignment covers the rate, the two collide for every officer with 1 to 39 completed years. -/
theorem collide_of_years (o : Officer) (h : Determined [alignedInRate] o) (h₁ : 1 ≤ o.completedYears) (h₂ : o.completedYears ≤ 39) :
    Collide cantonalIncrease federalIncrease o := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl (h alignedInRate (List.mem_singleton.2 rfl)), clash_exactly (Qty.ne_of_val_ne ?_)⟩
  show min (60 * o.completedYears) 2000 ≠ min (50 * o.completedYears) 2000
  omega

/-- An officer with 10 completed years: the decree orders an increase of 6 %, the federal law, **if** 'usklađen' covers the rate, one of 5 %. One
increase is paid, and no rule of either legal order makes one figure give way. -/
theorem conflict (h : Determined [alignedInRate] witness) : GenuineConflict cantonalIncrease federalIncrease :=
  ⟨witness, collide_of_years witness h (by decide) (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: from 40 completed years both increases are 20 %. -/
theorem no_collision_forty (o : Officer) (h : 40 ≤ o.completedYears) : ¬ Collide cantonalIncrease federalIncrease o := by
  intro ⟨_, _, hc⟩
  refine hc ⟨2000⟩ ⟨?_, ?_⟩
  · show (⟨2000⟩ : Qty .basisPoint) = ⟨min (60 * o.completedYears) 2000⟩
    rw [Qty.ext_iff']; show 2000 = min (60 * o.completedYears) 2000; omega
  · show (⟨2000⟩ : Qty .basisPoint) = ⟨min (50 * o.completedYears) 2000⟩
    rw [Qty.ext_iff']; show 2000 = min (50 * o.completedYears) 2000; omega

/-- Control, the other reading: where 'usklađen' does not cover the rate, the federal norm sets none and nothing collides. -/
theorem compatible_if_elements_only (o : Officer) (h : ¬ alignedInRate.Holds o) : ¬ Collide cantonalIncrease federalIncrease o :=
  fun hc => h hc.2.1.1

/-- The federal rate read as a minimum. -/
def federalMinimum : Norm Officer (Qty .basisPoint) :=
  { federalIncrease with deontic := atLeast fun o => ⟨increase 50 o⟩ }

/-- Control: against a minimum of 0,5 % the decree's 0,6 % never collides. -/
theorem compatible_if_minimum (o : Officer) : ¬ Collide cantonalIncrease federalMinimum o := by
  intro ⟨_, _, hc⟩
  refine hc ⟨increase 60 o⟩ ⟨rfl, ?_⟩
  show min (50 * o.completedYears) 2000 ≤ min (60 * o.completedYears) 2000
  omega

end BihLaw.Findings.Bih2420
