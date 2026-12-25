import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2048: seniority increase of a Posavski police officer's basic salary: 0,5 % for each started year of insurance service (ZP čl. 94 st. 1 tač. b) vs 0,5 % for each full year of service, with which the cantonal rule must be aligned (FBiH čl. 31 st. 1, 7 st. 3)

Formalized in MH-1484, in line with its twin BIH-1432 (Kanton 10). The conflict rests on an open term: what 'usklađen' asks.

Zakon o policijskim službenicima Županije Posavske (Narodne novine Županije Posavske 17/25; "ZP"):
* čl. 94 st. 1 tač. a): 'temeljna plaća' is the base times the rank's coefficient; tač. b): 'staž osiguranja: temeljna plaća se uvećava za
  0,5% za svaku započetu godinu staža osiguranja policijskog službenika, s tim da ukupno uvećanje ne može biti veće od 20%.'
* čl. 95 st. 3: a permanent supplement of 30 % of the basic salary.
* čl. 111: 'Policijskim službenicima svakih efektivno provedenih 12 mjeseci na poslovima i zadacima računa se kao 16 mjeseci staža
  osiguranja sa uvećanim trajanjem.' Where the law wants effective duration only it says so (čl. 83 st. 5, 99 st. 2–3, 108 st. 2, 131 st. 1).

Zakon o penzijskom i invalidskom osiguranju (FBiH, 13/18 … 6/26), čl. 23: 'Pod stažom osiguranja podrazumijeva se staž osiguranja sa
efektivnim trajanjem i staž osiguranja sa uvećanim trajanjem.'

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 31 st. 1: 'Visina i način ostvarivanja plaća, … utvrdit će se kantonalnim propisom koji će sadržavati načela iz člana 4. ovog
  zakona i biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona.'
* čl. 7 st. 3: 'Plaća iz stava 2. ovog člana se povećava za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno povećanje ne
  može biti veće od 20 %.'
* čl. 6 st. 1: the basic salary is base times coefficient 'i iznos povećanja ostvaren po osnovu radnog staža iz člana 7. stav 3.'

**The open term.** As in BIH-1432, the text does not say whether a cantonal rule is aligned only when it takes over čl. 7 st. 3 with its full
years, or already when it has the same elements (0,5 % a year, a ceiling of 20 %). On the second reading, or if the federal increase is a
minimum, nothing collides (`compatible_if_elements_only`, `compatible_if_minimum`). What 'radni staž' means does not matter: read as
insurance service of increased duration it still counts full and not started years (`conflict_if_increased_counted`).

Modelling choices.
* Situation: an officer by months of work and of insurance service (never shorter, longer for police work: `insuredCovers`), with the
  monthly basic salary and supplements.
* Conduct: the monthly amount of the increase, in ten-thousandths of a fening, so that nothing is rounded.
* The federal increase is taken from the basic salary (čl. 6 st. 1; the sum ZP raises) in `conflict`, from the whole salary of čl. 7 st. 2 in
  `conflict_whole`.
* Two legal orders, neither law yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih2048

open BihLaw BihLaw.Patterns

/-- A police officer of Županija Posavska whose salary for one month is set. -/
structure Officer where
  /-- months of 'radni staž' as time worked -/
  workedMonths : Nat
  /-- months of 'staž osiguranja' -/
  insuredMonths : Nat
  /-- time worked is insured, police work for longer than it lasts (ZP čl. 111) -/
  insuredCovers : workedMonths ≤ insuredMonths
  /-- 'temeljna plaća' before the increase: base times coefficient, in fening -/
  basic : Nat
  /-- supplements that are part of the salary (ZP čl. 95; FBiH čl. 7 st. 2), in fening -/
  supplements : Nat

/-- 'započeta godina' -/
def startedYears (months : Nat) : Nat := (months + 11) / 12

/-- 'puna godina' -/
def fullYears (months : Nat) : Nat := months / 12

/-- The increase in basis points: 0,5 % for each year, at most 20 % (the same in both laws). -/
def rate (years : Nat) : Nat := min (50 * years) 2000

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10", article }

/-- FBiH čl. 31 st. 1. Held to be met when the alignment covers čl. 7 st. 3 as it stands, its counting by full years included. -/
def alignedInCounting : OpenTerm Officer :=
  { term := "biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona"
    source := fbihSource "čl. 31 st. 1"
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether a cantonal rule is aligned only when it counts the same years, or also with the same elements and another way of counting" }

/-- ZP čl. 94 st. 1 tač. b (quoted above). Conditions: a police officer of the canton (the situation type). -/
def cantonalIncrease : Norm Officer (Qty .fening) :=
  { source := { jurisdiction := .canton "Posavski", rank := .law,
                act := "Zakon o policijskim službenicima Županije Posavske",
                gazette := "Narodne novine Županije Posavske 17/25", article := "čl. 94 st. 1 tač. b" }
    enacted := 20251228
    scope := fun _ => True
    deontic := exactly fun o => ⟨o.basic * rate (startedYears o.insuredMonths)⟩ }

/-- FBiH čl. 31 st. 1 with čl. 7 st. 3 and 6 st. 1 (quoted above), the increase taken from the basic salary.
Condition encoded: 'usklađen' covers the counting (open term). -/
def federalIncrease : Norm Officer (Qty .fening) :=
  { source := fbihSource "čl. 31 st. 1"
    enacted := 20100730
    scope := fun o => alignedInCounting.Holds o
    deontic := exactly fun o => ⟨o.basic * rate (fullYears o.workedMonths)⟩ }

/-- The same norm with the increase taken from the whole salary of čl. 7 st. 2. -/
def federalIncreaseWhole : Norm Officer (Qty .fening) :=
  { federalIncrease with
    deontic := exactly fun o => ⟨(o.basic + o.supplements) * rate (fullYears o.workedMonths)⟩ }

/-- The same norm with 'radni staž' read as insurance service, increased duration included. -/
def federalIncreasedCounted : Norm Officer (Qty .fening) :=
  { federalIncrease with
    deontic := exactly fun o => ⟨o.basic * rate (fullYears o.insuredMonths)⟩ }

/-- 10 years and 3 months of service, all of it before joining the police, so insured month for month; basic salary 1.000 KM and the
supplement of 30 %. -/
def witness : Officer :=
  { workedMonths := 123, insuredMonths := 123, insuredCovers := Nat.le_refl _, basic := 100000, supplements := 30000 }

theorem unsettled : ¬ Settled cantonalIncrease federalIncrease ∧ ¬ Settled federalIncrease cantonalIncrease :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

theorem rate_lt {a b : Nat} (h : a < b) (ha : a < 40) : rate a < rate b := by
  unfold rate; omega

/-- If the alignment covers the counting, the two collide for every officer whose started years of insurance outnumber the full years of
service, below 40 full years. -/
theorem collide_of_years (o : Officer) (h : Determined [alignedInCounting] o) (hp : 0 < o.basic)
    (hy : fullYears o.workedMonths < startedYears o.insuredMonths) (h40 : fullYears o.workedMonths < 40) :
    Collide cantonalIncrease federalIncrease o := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl (h alignedInCounting (List.mem_singleton.2 rfl)), clash_exactly (Qty.ne_of_val_ne ?_)⟩
  exact Nat.ne_of_gt (Nat.mul_lt_mul_of_pos_left (rate_lt hy h40) hp)

/-- The officer with 10 years and 3 months: 11 started years give 5,5 % (55 KM), 10 full years 5 % (50 KM). One increase is paid, and no
rule of either legal order makes one figure give way. A conflict **if** 'usklađen' covers the counting. -/
theorem conflict (h : Determined [alignedInCounting] witness) : GenuineConflict cantonalIncrease federalIncrease :=
  ⟨witness, collide_of_years witness h (by decide) (by decide) (by decide), unsettled⟩

/-- The same officer with the federal increase taken from the whole salary of 1.300 KM: 65 KM against 55 KM. -/
theorem conflict_whole (h : Determined [alignedInCounting] witness) :
    GenuineConflict cantonalIncrease federalIncreaseWhole :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial,
      Norm.applies_of_no_exceptions rfl (h alignedInCounting (List.mem_singleton.2 rfl)),
      clash_exactly (Qty.ne_of_val_ne (by decide))⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Exactly 10 years of police work: 160 months of insurance (ZP čl. 111), 14 started years. -/
def policeOnly : Officer :=
  { workedMonths := 120, insuredMonths := 160, insuredCovers := by decide, basic := 100000, supplements := 30000 }

/-- For police work, with 'radni staž' as time worked, the two part even at exactly full years: 7 % against 5 %. -/
theorem collide_police_only (h : Determined [alignedInCounting] policeOnly) :
    Collide cantonalIncrease federalIncrease policeOnly :=
  collide_of_years policeOnly h (by decide) (by decide) (by decide)

/-- With increased duration counted on both sides the same officer has 14 started and 13 full years: 7 % against 6,5 %. The conflict does
not depend on what 'radni staž' means. -/
theorem conflict_if_increased_counted (h : Determined [alignedInCounting] policeOnly) :
    GenuineConflict cantonalIncrease federalIncreasedCounted :=
  ⟨policeOnly, ⟨Norm.applies_of_no_exceptions rfl trivial,
      Norm.applies_of_no_exceptions rfl (h alignedInCounting (List.mem_singleton.2 rfl)),
      clash_exactly (Qty.ne_of_val_ne (by decide))⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: the same number of years in both ways of counting gives one amount. -/
theorem no_collision_same_years (o : Officer) (h : startedYears o.insuredMonths = fullYears o.workedMonths) :
    ¬ Collide cantonalIncrease federalIncrease o := by
  intro ⟨_, _, hc⟩
  refine hc ⟨o.basic * rate (fullYears o.workedMonths)⟩ ⟨?_, rfl⟩
  show (⟨_⟩ : Qty .fening) = ⟨o.basic * rate (startedYears o.insuredMonths)⟩
  rw [h]

/-- Control: from 40 full years both increases are 20 %. -/
theorem no_collision_forty (o : Officer) (h : 480 ≤ o.workedMonths) : ¬ Collide cantonalIncrease federalIncrease o := by
  have hc := o.insuredCovers
  have e : rate (startedYears o.insuredMonths) = rate (fullYears o.workedMonths) := by
    unfold rate startedYears fullYears; omega
  intro ⟨_, _, hk⟩
  refine hk ⟨o.basic * rate (fullYears o.workedMonths)⟩ ⟨?_, rfl⟩
  show (⟨_⟩ : Qty .fening) = ⟨o.basic * rate (startedYears o.insuredMonths)⟩
  rw [e]

/-- Control: where 'usklađen' does not cover the counting, the federal norm sets no amount and nothing collides. -/
theorem compatible_if_elements_only (o : Officer) (h : ¬ alignedInCounting.Holds o) :
    ¬ Collide cantonalIncrease federalIncrease o :=
  fun hc => h hc.2.1.1

/-- The federal increase read as a minimum. -/
def federalMinimum : Norm Officer (Qty .fening) :=
  { federalIncrease with deontic := atLeast fun o => ⟨o.basic * rate (fullYears o.workedMonths)⟩ }

/-- Control: the cantonal increase is never below the federal one, so against a minimum nothing collides. -/
theorem compatible_if_minimum (o : Officer) : ¬ Collide cantonalIncrease federalMinimum o := by
  intro ⟨_, _, hc⟩
  refine hc ⟨o.basic * rate (startedYears o.insuredMonths)⟩ ⟨rfl, ?_⟩
  have hc := o.insuredCovers
  have e : rate (fullYears o.workedMonths) ≤ rate (startedYears o.insuredMonths) := by
    unfold rate startedYears fullYears; omega
  exact Nat.mul_le_mul_left _ e

end BihLaw.Findings.Bih2048
