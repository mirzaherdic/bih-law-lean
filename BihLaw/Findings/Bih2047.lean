import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2047: seniority increase of a Tuzlanski police officer's salary: 0,5 % for each full year of insurance service (TK čl. 9 st. 3) vs 0,5 % for each full year of service, with which the cantonal rule must be aligned (FBiH čl. 31 st. 1, 7 st. 3)

Formalized in MH-1484, in line with BIH-1310 and BIH-1432. The conflict rests on two open terms: what 'usklađen' asks and what 'radni staž' is.

Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona (Službene novine Tuzlanskog kantona 16/22, 7/24, 8/26; "TK"):
* čl. 9 st. 2: the salary is made of the basic salary, the special supplement (čl. 11) and the compensation of čl. 18.
* čl. 9 st. 3: 'Plaća iz stava (2) ovog člana povećava se za 0,5% za svaku punu godinu staža osiguranja, s tim da ukupno povećanje po ovom
  osnovu ne može biti veće od 20%.'
* čl. 36 tač. a) ended the older rule of the police officials law (čl. 92 tač. 2, 'radnog iskustva'), regulated differently here.

Zakon o policijskim službenicima Tuzlanskog kantona (7/22 – prečišćeni tekst, 17/23, 10/26), čl. 110: 'Policijskim službenicima svakih
efektivno provedenih 12 mjeseci na poslovima i zadacima računa se kao 16 mjeseci staža osiguranja.'

Zakon o penzijskom i invalidskom osiguranju (FBiH, 13/18 … 6/26), čl. 23: 'Pod stažom osiguranja podrazumijeva se staž osiguranja sa
efektivnim trajanjem i staž osiguranja sa uvećanim trajanjem.' Čl. 30 st. 1: service of increased duration counts where, beside the ordinary
contribution, one is paid in proportion to the increase. Čl. 34: a cantonal law may set the posts and the degree.

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 31 st. 1: 'Visina i način ostvarivanja plaća, … utvrdit će se kantonalnim propisom koji će sadržavati načela iz člana 4. ovog
  zakona i biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona.'
* čl. 7 st. 3: 'Plaća iz stava 2. ovog člana se povećava za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno povećanje ne
  može biti veće od 20 %.'

**Open terms.** (1) 'usklađen', as in BIH-1310 and BIH-1432: the figures and the counting of čl. 7 st. 3, or only its elements. (2) 'radni
staž': the federal law does not define it. Its ordinary sense is time in employment; read as the service entered for pension purposes,
increased duration included, it is what the canton counts and nothing collides (`compatible_if_increased_counted`). Unlike BIH-1432, where
started and full years differ on either reading, here the conflict stands or falls with it.

'Staž osiguranja' is no open term: čl. 110 and the pension law čl. 23 say what it covers, and čl. 9 st. 3 sets no limit to effective duration.

Modelling choices.
* Situation: an officer by months of police work and of other insured work, and whether the contribution for increased duration was paid.
* Conduct: the rate of the increase in basis points. Both laws raise the same sum (salary, supplement, compensation), so the rate decides.
* Two legal orders, neither law yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih2047

open BihLaw BihLaw.Patterns

/-- A police officer of Tuzlanski kanton whose salary for one month is set. -/
structure Officer where
  /-- months effectively spent on police work -/
  policeMonths : Nat
  /-- months of other work, insured month for month -/
  otherMonths : Nat
  /-- the contribution for increased duration was paid (FBiH pension law čl. 30 st. 1) -/
  increasePaid : Bool

/-- 'radni staž' as time in employment. -/
def Officer.workedMonths (o : Officer) : Nat := o.policeMonths + o.otherMonths

/-- 'staž osiguranja': 12 months of police work count as 16 (ZPS čl. 110; FBiH pension law čl. 23, 30). -/
def Officer.insuredMonths (o : Officer) : Nat :=
  o.workedMonths + if o.increasePaid then o.policeMonths / 3 else 0

/-- 'puna godina' -/
def fullYears (months : Nat) : Nat := months / 12

/-- 0,5 % for each year, at most 20 % (the same in both laws). -/
def rate (years : Nat) : Qty .basisPoint := ⟨min (50 * years) 2000⟩

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10", article }

/-- FBiH čl. 31 st. 1. Held to be met when the alignment covers čl. 7 st. 3 as it stands, the years it counts included. -/
def alignedInCounting : OpenTerm Officer :=
  { term := "biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona"
    source := fbihSource "čl. 31 st. 1"
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether a cantonal rule is aligned only when it counts the same years, or also with the same elements and another way of counting" }

/-- FBiH čl. 7 st. 3. Held to be met when 'radni staž' is the time in employment, without the increase of police work. -/
def serviceIsTimeWorked : OpenTerm Officer :=
  { term := "radnog staža"
    source := fbihSource "čl. 7 st. 3"
    decidedBy := "the court deciding a dispute on the officer's salary"
    why := "the law does not define the term nor say whether insurance service of increased duration counts" }

/-- TK čl. 9 st. 3 (quoted above). Conditions: a police officer of the canton (the situation type). -/
def cantonalIncrease : Norm Officer (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Tuzlanski", rank := .law,
                act := "Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona",
                gazette := "Službene novine Tuzlanskog kantona 16/22, 7/24 – autentično tumačenje, 8/26", article := "čl. 9 st. 3" }
    enacted := 20220916
    scope := fun _ => True
    deontic := exactly fun o => rate (fullYears o.insuredMonths) }

/-- FBiH čl. 31 st. 1 with čl. 7 st. 3 (quoted above). Conditions encoded: 'usklađen' covers the counting, and 'radni staž' is time worked
(open terms). -/
def federalIncrease : Norm Officer (Qty .basisPoint) :=
  { source := fbihSource "čl. 31 st. 1"
    enacted := 20100730
    scope := fun o => alignedInCounting.Holds o ∧ serviceIsTimeWorked.Holds o
    deontic := exactly fun o => rate (fullYears o.workedMonths) }

/-- Exactly 12 years of police work, contributions paid, no other service. -/
def witness : Officer := { policeMonths := 144, otherMonths := 0, increasePaid := true }

theorem unsettled : ¬ Settled cantonalIncrease federalIncrease ∧ ¬ Settled federalIncrease cantonalIncrease :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- On the two readings the laws collide for every officer with fewer than 40 full years of work whose insurance service has more. -/
theorem collide_of_years (o : Officer) (h : Determined [alignedInCounting, serviceIsTimeWorked] o)
    (hy : fullYears o.workedMonths < fullYears o.insuredMonths) (h40 : fullYears o.workedMonths < 40) :
    Collide cantonalIncrease federalIncrease o := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl ⟨h _ (by simp), h _ (by simp)⟩, clash_exactly (Qty.ne_of_val_ne ?_)⟩
  show min (50 * fullYears o.insuredMonths) 2000 ≠ min (50 * fullYears o.workedMonths) 2000
  omega

/-- The officer with 12 years of police work has 16 years of insurance: 8 % under the cantonal law, 6 % under the federal rule. One
salary is paid. A conflict **if** 'usklađen' covers the counting and 'radni staž' is time worked. -/
theorem conflict (h : Determined [alignedInCounting, serviceIsTimeWorked] witness) :
    GenuineConflict cantonalIncrease federalIncrease :=
  ⟨witness, collide_of_years witness h (by decide) (by decide), unsettled⟩

/-- Control: without police work, or without the contribution for it, both count the same years. -/
theorem no_collision_same_years (o : Officer) (h : fullYears o.insuredMonths = fullYears o.workedMonths) :
    ¬ Collide cantonalIncrease federalIncrease o := by
  intro ⟨_, _, hc⟩
  refine hc (rate (fullYears o.workedMonths)) ⟨?_, rfl⟩
  show rate (fullYears o.workedMonths) = rate (fullYears o.insuredMonths)
  rw [h]

/-- Control: from 40 full years of work both increases are 20 %. -/
theorem no_collision_forty (o : Officer) (h : 480 ≤ o.workedMonths) : ¬ Collide cantonalIncrease federalIncrease o := by
  intro ⟨_, _, hc⟩
  refine hc (rate (fullYears o.workedMonths)) ⟨?_, rfl⟩
  apply Qty.ext_iff'.2
  have hi : o.workedMonths ≤ o.insuredMonths := Nat.le_add_right _ _
  show min (50 * (o.workedMonths / 12)) 2000 = min (50 * (o.insuredMonths / 12)) 2000
  omega

/-- Control: where 'usklađen' does not cover the counting, the federal norm sets no rate and nothing collides. -/
theorem compatible_if_elements_only (o : Officer) (h : ¬ alignedInCounting.Holds o) :
    ¬ Collide cantonalIncrease federalIncrease o :=
  fun hc => h hc.2.1.1.1

/-- The federal rule with 'radni staž' read as service for pension purposes, increased duration included. -/
def federalIncreasedCounted : Norm Officer (Qty .basisPoint) :=
  { federalIncrease with
    scope := fun o => alignedInCounting.Holds o
    deontic := exactly fun o => rate (fullYears o.insuredMonths) }

/-- Control: on that reading both laws count the same years. -/
theorem compatible_if_increased_counted (o : Officer) : ¬ Collide cantonalIncrease federalIncreasedCounted o := by
  intro ⟨_, _, hc⟩
  exact hc (rate (fullYears o.insuredMonths)) ⟨rfl, rfl⟩

/-- The federal increase read as a minimum. -/
def federalMinimum : Norm Officer (Qty .basisPoint) :=
  { federalIncrease with deontic := atLeast fun o => rate (fullYears o.workedMonths) }

/-- Control: the cantonal increase is never below the federal one, so against a minimum nothing collides. -/
theorem compatible_if_minimum (o : Officer) : ¬ Collide cantonalIncrease federalMinimum o := by
  intro ⟨_, _, hc⟩
  refine hc (rate (fullYears o.insuredMonths)) ⟨rfl, ?_⟩
  have hi : o.workedMonths ≤ o.insuredMonths := Nat.le_add_right _ _
  show min (50 * (o.workedMonths / 12)) 2000 ≤ min (50 * (o.insuredMonths / 12)) 2000
  omega

end BihLaw.Findings.Bih2047
