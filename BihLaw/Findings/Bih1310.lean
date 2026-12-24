import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1310: seniority increase of a ZDK police officer's salary: 0,6 % for each full year (ZDK čl. 7 st. 3) vs the federal 0,5 % with which the cantonal rule must be aligned (FBiH čl. 31 st. 1, 7 st. 3)

Formalized in MH-991. The conflict rests on an open term: what 'usklađen' asks of the rate.

Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona (Službene novine Zeničko-dobojskog kantona 13/17,
4/22, 4/24, 16/25; "ZDK"):
* čl. 7 st. 3 (0,5 replaced by 0,6 by 4/24): 'Plaća iz stava (2) ovog člana povećava se za 0,6% za svaku punu godinu radnog staža, s
  tim da ukupno povećanje po ovom osnovu ne može biti veće od 20%.'

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 31 st. 1: 'Visina i način ostvarivanja plaća, … koeficijenti i platni razredi policijskih službenika u kantonalnim
  ministarstvima unutrašnjih poslova …, utvrdit će se kantonalnim propisom koji će sadržavati načela iz člana 4. ovog zakona i biti
  usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona.'
* čl. 7 st. 3: 'Plaća iz stava 2. ovog člana se povećava za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno povećanje ne
  može biti veće od 20 %.'

**Why an open term.** The text supports two readings of 'usklađen' and does not choose.
* The rate binds: čl. 31 st. 1 separates the principles (čl. 4), which the rule must 'sadržavati', from the articles with which it
  must be 'usklađen'; čl. 7 st. 3 is one sentence with one rate and one ceiling; and where the law lets the canton depart from its
  figures it says so (čl. 33: coefficients from 80 %, basic salary to 90 %; čl. 34: supplements and allowances), not here.
* Only the elements bind: čl. 31 st. 1 leaves the 'visina' of the pay to the canton; 'usklađen' with čl. 9 cannot mean equal
  figures, since čl. 33 lets the canton prescribe its own coefficients; and the Constitutional Court of FBiH upheld čl. 31 to 35 as
  a frame of principles (U-36/11, as `corpus/` reports it). On this reading, or if 0,5 % is a minimum, nothing collides
  (`compatible_if_elements_only`, `compatible_if_minimum`).

Modelling choices.
* Situation: a cantonal police officer, by full years of service ('puna godina radnog staža', the same words in both laws).
* Conduct: the increase the canton sets and pays, in basis points of the salary of st. 2 (the same components in both laws).
* Čl. 34 (the cantonal government sets the supplements) does not reach the increase: it is neither a supplement of čl. 10 nor an
  allowance.
* Two legal orders, neither law yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1310

open BihLaw BihLaw.Patterns

/-- A police officer of the Zeničko-dobojski kanton. -/
structure Officer where
  /-- 'puna godina radnog staža' -/
  fullYears : Nat
  deriving Repr

/-- The total increase in basis points at `rate` for each full year, at most 20 %. -/
def increase (rate : Nat) (o : Officer) : Nat := min (rate * o.fullYears) 2000

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10", article }

/-- FBiH čl. 31 st. 1: the cantonal rule is to be 'usklađen sa … čl. 6., 7. i 9.'. Held to be met when the alignment with čl. 7
st. 3 covers its rate of 0,5 % as a fixed figure, not only its elements (an increase for each full year, a ceiling). -/
def alignedInRate : OpenTerm Officer :=
  { term := "biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona"
    source := fbihSource "čl. 31 st. 1"
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether a cantonal rule is aligned only with the same rate, or also with the same elements and another rate" }

/-- ZDK čl. 7 st. 3 (quoted above).

Conditions: a police officer of the canton (the situation type). -/
def cantonalIncrease : Norm Officer (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
                act := "Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona",
                gazette := "Službene novine Zeničko-dobojskog kantona 13/17, 4/22, 4/24, 16/25", article := "čl. 7 st. 3" }
    enacted := 20240224
    scope := fun _ => True
    deontic := exactly fun o => ⟨increase 60 o⟩ }

/-- FBiH čl. 31 st. 1 with čl. 7 st. 3 (quoted above): the canton's increase is the federal one.

Condition encoded: 'usklađen' covers the rate (open term). -/
def federalIncrease : Norm Officer (Qty .basisPoint) :=
  { source := fbihSource "čl. 31 st. 1"
    enacted := 20100730
    scope := fun o => alignedInRate.Holds o
    deontic := exactly fun o => ⟨increase 50 o⟩ }

/-- An officer with 10 full years of service. -/
def witness : Officer := { fullYears := 10 }

/-- If the alignment covers the rate, the two collide for every officer with 1 to 39 full years. -/
theorem collide_of_years (o : Officer) (h : Determined [alignedInRate] o) (h₁ : 1 ≤ o.fullYears) (h₂ : o.fullYears ≤ 39) :
    Collide cantonalIncrease federalIncrease o := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl (h alignedInRate (List.mem_singleton.2 rfl)), clash_exactly (Qty.ne_of_val_ne ?_)⟩
  show min (60 * o.fullYears) 2000 ≠ min (50 * o.fullYears) 2000
  omega

/-- An officer with 10 full years: the cantonal law orders an increase of 6 %, the federal law, **if** 'usklađen' covers the rate,
one of 5 %. One increase is paid, and no rule of either legal order makes one figure give way. -/
theorem conflict (h : Determined [alignedInRate] witness) : GenuineConflict cantonalIncrease federalIncrease :=
  ⟨witness, collide_of_years witness h (by decide) (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: from 40 full years both increases are 20 %. -/
theorem no_collision_forty (o : Officer) (h : 40 ≤ o.fullYears) : ¬ Collide cantonalIncrease federalIncrease o := by
  intro ⟨_, _, hc⟩
  refine hc ⟨2000⟩ ⟨?_, ?_⟩
  · show (⟨2000⟩ : Qty .basisPoint) = ⟨min (60 * o.fullYears) 2000⟩
    rw [Qty.ext_iff']; show 2000 = min (60 * o.fullYears) 2000; omega
  · show (⟨2000⟩ : Qty .basisPoint) = ⟨min (50 * o.fullYears) 2000⟩
    rw [Qty.ext_iff']; show 2000 = min (50 * o.fullYears) 2000; omega

/-- Control, the other reading: where 'usklađen' does not cover the rate, the federal norm sets none and nothing collides. -/
theorem compatible_if_elements_only (o : Officer) (h : ¬ alignedInRate.Holds o) :
    ¬ Collide cantonalIncrease federalIncrease o :=
  fun hc => h hc.2.1.1

/-- The federal rate read as a minimum. -/
def federalMinimum : Norm Officer (Qty .basisPoint) :=
  { federalIncrease with deontic := atLeast fun o => ⟨increase 50 o⟩ }

/-- Control: against a minimum of 0,5 % the cantonal 0,6 % never collides. -/
theorem compatible_if_minimum (o : Officer) : ¬ Collide cantonalIncrease federalMinimum o := by
  intro ⟨_, _, hc⟩
  refine hc ⟨increase 60 o⟩ ⟨rfl, ?_⟩
  show min (50 * o.fullYears) 2000 ≤ min (60 * o.fullYears) 2000
  omega

end BihLaw.Findings.Bih1310
