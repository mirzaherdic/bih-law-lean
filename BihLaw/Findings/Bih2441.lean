import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2441: seniority increase of a Bosansko-podrinjski police officer: 0,6 % for each started year of insurance (KU čl. 36) vs 0,5 % for each completed year of service (ZPS čl. 98 st. 3)

Formalized in MH-1838. Twin of BIH-1543 (Kanton Sarajevo); the canton's decree against the same article is BIH-2419.

Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona
Goražde 2/26; "KU"):
* čl. 36: 'Plaća policijskog službenika uvećava se za 0,6% (minuli rad) za svaku započetu godinu staža osiguranja, s tim da ukupno povećanje ne može biti veće
  od 20%.'
* čl. 11 st. 1: 'svakih efektivno provedenih 12 mjeseci na poslovima i zadacima policijskog službenika računa kao 16 mjeseci staža osiguranja.'
* čl. 3 st. 2: 'Ako je neko pravo iz radnog odnosa različito uređeno drugim propisima i drugim aktima koji regulišu radno-pravne odnose za uposlenike se
  primjenjuje najpovoljnije pravo.'
* čl. 71 st. 1 and 3, 73: applied from 1. 2. 2026 to 31. 12. 2026 and, without a new agreement, at most 90 days more.

Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21; "ZPS"):
* čl. 98 st. 3: 'Plaća policijskog službenika iz stava (2) ovog člana uvećava se za 0,5% za svaku navršenu godinu radnog staža, s tim da ukupno povećanje ne
  može biti veće od 20%.'
* čl. 108: 'Zakon o radu Federacije, ostali zakoni, drug propisi i kolektivni ugovori kojima se uređuju prava i obaveze iz radnih odnosa primjenjuju se na
  policijskog službenika ukoliko nije drugačije određeno ovim Zakonom.'

**The two clauses**, decided as in MH-1070 (`docs/method/conflicts.md`, "A collective agreement against a law").
* KU čl. 3 st. 2 stands in the lower act (FBiH Zakon o radu čl. 141 st. 1: 'u skladu sa zakonom i drugim propisima'), so it cannot put the agreement before a law
  that gives less: encoded as `overrides`, without effect across ranks. Where the law gives more, the agreement itself gives way: encoded as an exception.
* ZPS čl. 108 names the law as the norm to apply, as the hierarchy does (`law_prevails`), and does not cure the lower rule. Read instead as an exception that takes
  such cases out of the agreement, nothing collides (`not_genuine_if_excluded`).

**Rate or minimum.** Čl. 98 st. 3 says by how much the salary 'uvećava se' and has no 'najmanje', a word the act uses for a minimum (čl. 104 st. 2). Read as a minimum,
nothing collides (`compatible_if_minimum`).

**'Radni staž'** is read as time in employment. The conflict does not rest on it: with the increased duration counted in the law too, the rates still differ
(`collide_if_same_months`).

Modelling choices.
* Situation: an officer's service in months, police work and other work. Conduct: the increase paid, in basis points of the salary it is counted on. The witness has
  the basic salary alone, so both raise the same sum.
* `enacted`: the day each act entered into force; across ranks dates decide nothing.
-/

namespace BihLaw.Findings.Bih2441

open BihLaw BihLaw.Patterns

/-- A police officer of the canton, paid for a month in which the agreement applies (from 1. 2. 2026). -/
structure Officer where
  /-- months effectively spent on police work (KU čl. 11 st. 1) -/
  policeMonths : Nat
  /-- months of other work under insurance -/
  otherMonths : Nat
  deriving Repr

/-- Months of 'staž osiguranja': every 12 months of police work count as 16. A begun block of 12 is counted singly, the lower count. -/
def insuranceMonths (o : Officer) : Nat := o.policeMonths + 4 * (o.policeMonths / 12) + o.otherMonths

/-- 'Započeta godina staža osiguranja'. -/
def startedInsuranceYears (o : Officer) : Nat := (insuranceMonths o + 11) / 12

/-- A full year of 'radni staž' as time spent in employment. -/
def fullServiceYears (o : Officer) : Nat := (o.policeMonths + o.otherMonths) / 12

def agreementAct : String := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde"

def agreementSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw, act := agreementAct,
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26", article }

def lawAct : String := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde"

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := lawAct,
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21", article }

/-- KU čl. 36 (quoted above): 0,6 % for each started year of insurance, at most 20 %.

Conditions: a police officer of the canton while the agreement applies (the situation type); čl. 3 st. 2 as an exception where the other act gives more. -/
def agreement : Norm Officer (Qty .basisPoint) :=
  { source := agreementSource "čl. 36"
    enacted := 20260204
    scope := fun _ => True
    exceptions := [{ source := agreementSource "čl. 3 st. 2",
                     holds := fun o => min (60 * startedInsuranceYears o) 2000 < min (50 * fullServiceYears o) 2000 }]
    overrides := fun src => src.act = lawAct
    deontic := exactly fun o => ⟨min (60 * startedInsuranceYears o) 2000⟩ }

/-- A started year of insurance is never missing where a year of service is full, so the exception of čl. 3 st. 2 is never reached here. -/
theorem full_le_started (o : Officer) : fullServiceYears o ≤ startedInsuranceYears o := by
  unfold fullServiceYears startedInsuranceYears insuranceMonths
  omega

theorem agreement_applies (o : Officer) : agreement.applies o := by
  refine ⟨trivial, ?_⟩
  intro e he hh
  have e' := List.mem_singleton.1 he
  subst e'
  have h : min (60 * startedInsuranceYears o) 2000 < min (50 * fullServiceYears o) 2000 := hh
  have := full_le_started o
  omega

/-- ZPS čl. 98 st. 3 (quoted above): 0,5 % for each completed year of service, at most 20 %.

Conditions: a police officer of the canton (the situation type). -/
def law : Norm Officer (Qty .basisPoint) :=
  { source := lawSource "čl. 98 st. 3"
    enacted := 20191113
    scope := fun _ => True
    deontic := exactly fun o => ⟨min (50 * fullServiceYears o) 2000⟩ }

/-- Nine and a half years, all of them on police work: 9 full years of service, 150 months of insurance, so the 13th year is begun. -/
def witness : Officer := { policeMonths := 114, otherMonths := 0 }

/-- The two collide for every officer who has begun to work and has under 40 completed years of service. -/
theorem collide_of_years (o : Officer) (h₁ : 1 ≤ startedInsuranceYears o) (h₂ : fullServiceYears o < 40) : Collide agreement law o := by
  refine ⟨agreement_applies o, Norm.applies_of_no_exceptions rfl trivial, clash_exactly (Qty.ne_of_val_ne ?_)⟩
  show min (60 * startedInsuranceYears o) 2000 ≠ min (50 * fullServiceYears o) 2000
  have := full_le_started o
  omega

theorem conflict_at_witness : Collide agreement law witness := collide_of_years witness (by decide) (by decide)

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- An officer with nine and a half years of police work: the agreement orders an increase of 7,8 %, the law one of 4,5 %, of the same salary. One is paid. The
agreement stands below the law, so no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law := ⟨witness, conflict_at_witness, unsettled⟩

theorem amounts : min (60 * startedInsuranceYears witness) 2000 = 780 ∧ min (50 * fullServiceYears witness) 2000 = 450 := by decide

/-- The increased duration is not needed: nine and a half years of other work give 6 % against 4,5 %. -/
theorem collide_without_increased_duration : Collide agreement law { policeMonths := 0, otherMonths := 114 } :=
  collide_of_years _ (by decide) (by decide)

/-- The law with 'radni staž' read as the same months as the agreement's insurance service. -/
def lawSameMonths : Norm Officer (Qty .basisPoint) :=
  { law with deontic := exactly fun o => ⟨min (50 * (insuranceMonths o / 12)) 2000⟩ }

/-- On that reading too the two collide, under 40 completed years. -/
theorem collide_if_same_months (o : Officer) (h₁ : 1 ≤ startedInsuranceYears o) (h₂ : insuranceMonths o / 12 < 40) :
    Collide agreement lawSameMonths o := by
  refine ⟨agreement_applies o, Norm.applies_of_no_exceptions rfl trivial, clash_exactly (Qty.ne_of_val_ne ?_)⟩
  show min (60 * startedInsuranceYears o) 2000 ≠ min (50 * (insuranceMonths o / 12)) 2000
  unfold startedInsuranceYears at *
  omega

/-- *Lex superior*: where they collide the law is the norm to apply. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) rfl (by decide) (fun h => h) (fun h => h)
    conflict_at_witness.2.1 conflict_at_witness.1).2

/-- Control, the other reading of ZPS čl. 108: it takes what the police law regulates out of the agreement. -/
def agreementExcluded : Norm Officer (Qty .basisPoint) :=
  { agreement with exceptions := [{ source := lawSource "čl. 108", holds := fun _ => True }] }

theorem not_genuine_if_excluded : ¬ GenuineConflict agreementExcluded law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, trivial⟩) h

/-- Control: from 40 completed years both reach 20 %. -/
theorem no_collision_forty (o : Officer) (h : 40 ≤ fullServiceYears o) : ¬ Collide agreement law o := by
  intro ⟨_, _, hc⟩
  have := full_le_started o
  refine hc ⟨2000⟩ ⟨?_, ?_⟩
  · show (⟨2000⟩ : Qty .basisPoint) = ⟨min (60 * startedInsuranceYears o) 2000⟩
    rw [Qty.ext_iff']; show 2000 = min (60 * startedInsuranceYears o) 2000; omega
  · show (⟨2000⟩ : Qty .basisPoint) = ⟨min (50 * fullServiceYears o) 2000⟩
    rw [Qty.ext_iff']; show 2000 = min (50 * fullServiceYears o) 2000; omega

/-- The law's rate read as a minimum, with its ceiling. -/
def lawMinimum : Norm Officer (Qty .basisPoint) :=
  { law with deontic := within (fun o => ⟨min (50 * fullServiceYears o) 2000⟩) (fun _ => ⟨2000⟩) }

/-- Control: on that reading the agreement's increase honours both. -/
theorem compatible_if_minimum (o : Officer) : ¬ Collide agreement lawMinimum o := by
  intro ⟨_, _, hc⟩
  have := full_le_started o
  refine hc ⟨min (60 * startedInsuranceYears o) 2000⟩ ⟨rfl, ?_, ?_⟩
  · show min (50 * fullServiceYears o) 2000 ≤ min (60 * startedInsuranceYears o) 2000
    omega
  · show min (60 * startedInsuranceYears o) 2000 ≤ 2000
    omega

end BihLaw.Findings.Bih2441
