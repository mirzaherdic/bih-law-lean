import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1410: seniority increase of a Kanton Sarajevo police officer's salary: 0,6 % for each full year (KS 25/06 čl. 86 tač. b) vs the federal 0,5 % with which the cantonal rule must be aligned (FBiH čl. 31 st. 1, 7 st. 3)

Formalized in MH-1027. The conflict rests on the open term of its twin BIH-1310 (Zeničko-dobojski kanton, MH-991): what 'usklađen' asks
of the rate.

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 25/06, 4/08; "25/06"):
* čl. 86 tač. b (0,5 % replaced by 0,6 % by 4/08): 'radni staž: plaća se uvećava za 0,6% za svaku punu godinu radnog staža, s tim da
  ukupno povećanje ne može biti veće od 20%.'

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26; "38/18"):
* čl. 133 st. 2: 'Izuzetno od stava (1) ovog člana, odredbe Poglavlja VI …, od člana 84. do člana 96. Zakona o policijskim službenicima
  Kantona Sarajevo (…, br. 25/06 i 4/08), će se nastaviti primjenjivati do donošenja Zakona o platama i naknadama policijskih
  službenika Kantona Sarajevo, …'. No such law is in the act lists the corpus notes report.
* čl. 92: pay is realised under that law 'kao i drugim propisima kojima je regulisana navedena oblast'.

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 31 st. 1: 'Visina i način ostvarivanja plaća, … koeficijenti i platni razredi policijskih službenika u kantonalnim
  ministarstvima unutrašnjih poslova …, utvrdit će se kantonalnim propisom koji će sadržavati načela iz člana 4. ovog zakona i biti
  usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona.'
* čl. 7 st. 3: 'Plaća iz stava 2. ovog člana se povećava za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno povećanje ne
  može biti veće od 20 %.'

**Why an open term.** The text supports two readings of 'usklađen' and does not choose.
* The rate binds: čl. 31 st. 1 separates the principles (čl. 4), which the rule must 'sadržavati', from the articles with which it
  must be 'usklađen'; čl. 7 st. 3 states one rate; and where the law lets the canton depart from its figures it says so (čl. 33, 34).
* Only the elements bind: čl. 31 st. 1 leaves the 'visina' of the pay to the canton; 'usklađen' with čl. 9 cannot mean equal
  figures, since čl. 33 lets the canton prescribe its own coefficients; and the Constitutional Court of FBiH upheld čl. 31 to 35 as
  a frame of principles (U-36/11, as `corpus/` reports it). On this reading, or if 0,5 % is a minimum, nothing collides
  (`compatible_if_elements_only`, `compatible_if_minimum`).

Modelling choices.
* Situation: a police officer of the canton, by full years of service ('puna godina radnog staža', the same words in both laws).
* Conduct: the increase the canton's law sets and the canton pays, in basis points of the salary it is counted on.
* `enacted` of the cantonal norm is the day 38/18 entered into force, whose čl. 133 st. 2 keeps the chapter applied. Dating it by 4/08
  changes nothing: the priority of dates does not reach across legal orders (`unsettled_of_order_ne`).
* 38/18 čl. 92 lets other pay rules in beside the kept chapter; it gives none of them priority over a rate the chapter itself
  states, so it is no `yields` clause.
* The collective agreement 13/26 is another norm (BIH-1542, BIH-1543) and is left out.
-/

namespace BihLaw.Findings.Bih1410

open BihLaw BihLaw.Patterns

/-- A police officer of Kanton Sarajevo, employed in the police body of its Ministry (38/18 čl. 2 st. 1). -/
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

/-- 25/06 čl. 86 tač. b, kept applied by 38/18 čl. 133 st. 2 (both quoted above).

Conditions: a police officer of the canton (the situation type). -/
def cantonalIncrease : Norm Officer (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law,
                act := "Zakon o policijskim službenicima Kantona Sarajevo (25/06)",
                gazette := "Službene novine Kantona Sarajevo 25/06, 4/08", article := "čl. 86 st. 1 tač. b" }
    enacted := 20180921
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

end BihLaw.Findings.Bih1410
