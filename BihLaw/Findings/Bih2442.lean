import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2442: seniority increase of a Bosansko-podrinjski police officer: 0,6 % for each started year of insurance (KU čl. 36) vs the federal 0,5 % for each full year of service, with which the cantonal rule must be aligned (FBiH čl. 31 st. 1, 7 st. 3)

Formalized in MH-1838. Twin of BIH-1542 (Kanton Sarajevo) and BIH-2413 (Unsko-sanski kanton); the canton's decree against the same rule is BIH-2420.

Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona
Goražde 2/26; "KU"):
* čl. 36: 'Plaća policijskog službenika uvećava se za 0,6% (minuli rad) za svaku započetu godinu staža osiguranja, s tim da ukupno povećanje ne može biti veće
  od 20%.'
* čl. 11 st. 1: 'svakih efektivno provedenih 12 mjeseci na poslovima i zadacima policijskog službenika računa kao 16 mjeseci staža osiguranja.'
* čl. 3 st. 2: 'Ako je neko pravo iz radnog odnosa različito uređeno drugim propisima i drugim aktima koji regulišu radno-pravne odnose za uposlenike se
  primjenjuje najpovoljnije pravo.'
* čl. 71 st. 1 and 3, 73: applied from 1. 2. 2026 to 31. 12. 2026 and, without a new agreement, at most 90 days more.

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 31 st. 1: the pay of cantonal police officers 'utvrdit će se kantonalnim propisom koji će sadržavati načela iz člana 4. ovog zakona i biti usklađen sa
  članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona.'
* čl. 7 st. 3: 'Plaća iz stava 2. ovog člana se povećava za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno povećanje ne može biti veće od 20 %.'

**Two open terms**, those of BIH-1542; `conflict` needs both.
* 'kantonalnim propisom': whether an agreement the Government signs as employer is such a rule. For it: the Government concludes it, the gazette publishes it, and it
  fixes the pay of every officer. Against it: it is a contract, and the canton's rule on pay is then its law (ZPS čl. 98 st. 3, with the federal rate) and its decree.
* 'usklađen': whether the alignment covers the figures of čl. 7 st. 3 or only its elements. U-36/11 does not settle it (MH-1577).

BIH-2413 needed a third, 'radnog staža'. Here the rates and the kind of year differ too, so the conflict does not rest on it (`collide_if_same_months`).

**The most favourable right** (KU čl. 3 st. 2): a clause of a cantonal act cannot displace what a federal law asks of the canton's rules: `overrides`, without effect
across legal orders. Where the federal law gives more, the agreement gives way (an exception); that never happens here (`full_le_started`).

Modelling choices: as in BIH-2441. Unlike BIH-1542, whose agreement goes to 24 %, the ceilings are equal, so with 0,5 % as a minimum nothing collides
(`compatible_if_minimum`).
-/

namespace BihLaw.Findings.Bih2442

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

def federalAct : String := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := federalAct, gazette := "Službene novine Federacije BiH 45/10", article }

/-- FBiH čl. 31 st. 1. Held to be met when the agreement is a 'kantonalni propis' that sets the officers' pay. -/
def cantonalRule : OpenTerm Officer :=
  { term := "utvrdit će se kantonalnim propisom"
    source := federalSource "čl. 31 st. 1"
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether a collective agreement the cantonal Government concludes as employer is a cantonal regulation" }

/-- FBiH čl. 31 st. 1. Held to be met when the alignment covers the figure (0,5 % for each full year), not only the elements. -/
def alignedInFigures : OpenTerm Officer :=
  { term := "biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona"
    source := federalSource "čl. 31 st. 1"
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether a cantonal rule is aligned only with the same figures, or also with the same elements and other figures" }

/-- KU čl. 36 (quoted above): 0,6 % for each started year of insurance, at most 20 %.

Conditions: a police officer of the canton while the agreement applies (the situation type); čl. 3 st. 2 as an exception where the other act gives more. -/
def agreement : Norm Officer (Qty .basisPoint) :=
  { source := agreementSource "čl. 36"
    enacted := 20260204
    scope := fun _ => True
    exceptions := [{ source := agreementSource "čl. 3 st. 2",
                     holds := fun o => min (60 * startedInsuranceYears o) 2000 < min (50 * fullServiceYears o) 2000 }]
    overrides := fun src => src.act = federalAct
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

/-- FBiH čl. 31 st. 1 with čl. 7 st. 3 (quoted above): the increase in the canton's rule is the federal one.

Conditions encoded: the agreement is a cantonal rule, and 'usklađen' covers the figures (both open terms). -/
def federal : Norm Officer (Qty .basisPoint) :=
  { source := federalSource "čl. 31 st. 1"
    enacted := 20100730
    scope := fun o => cantonalRule.Holds o ∧ alignedInFigures.Holds o
    deontic := exactly fun o => ⟨min (50 * fullServiceYears o) 2000⟩ }

/-- Nine and a half years, all of them on police work: 9 full years of service, 150 months of insurance, so the 13th year is begun. -/
def witness : Officer := { policeMonths := 114, otherMonths := 0 }

/-- If both terms are determined so, the two collide for every officer who has begun to work and has under 40 full years of service. -/
theorem collide_of_years (o : Officer) (h : Determined [cantonalRule, alignedInFigures] o) (h₁ : 1 ≤ startedInsuranceYears o)
    (h₂ : fullServiceYears o < 40) : Collide agreement federal o := by
  refine ⟨agreement_applies o, Norm.applies_of_no_exceptions rfl ⟨h cantonalRule (by simp), h alignedInFigures (by simp)⟩,
    clash_exactly (Qty.ne_of_val_ne ?_)⟩
  show min (60 * startedInsuranceYears o) 2000 ≠ min (50 * fullServiceYears o) 2000
  have := full_le_started o
  omega

/-- An officer with nine and a half years of police work: the agreement orders an increase of 7,8 %; the federal law, **if** the agreement is a cantonal rule and
'usklađen' covers the figures, one of 4,5 %. No rule of either legal order makes one give way. -/
theorem conflict (h : Determined [cantonalRule, alignedInFigures] witness) : GenuineConflict agreement federal :=
  ⟨witness, collide_of_years witness h (by decide) (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The federal rule with 'radni staž' read as the same months as the agreement's insurance service. -/
def federalSameMonths : Norm Officer (Qty .basisPoint) :=
  { federal with deontic := exactly fun o => ⟨min (50 * (insuranceMonths o / 12)) 2000⟩ }

theorem collide_if_same_months (o : Officer) (h : Determined [cantonalRule, alignedInFigures] o) (h₁ : 1 ≤ startedInsuranceYears o)
    (h₂ : insuranceMonths o / 12 < 40) : Collide agreement federalSameMonths o := by
  refine ⟨agreement_applies o, Norm.applies_of_no_exceptions rfl ⟨h cantonalRule (by simp), h alignedInFigures (by simp)⟩,
    clash_exactly (Qty.ne_of_val_ne ?_)⟩
  show min (60 * startedInsuranceYears o) 2000 ≠ min (50 * (insuranceMonths o / 12)) 2000
  unfold startedInsuranceYears at *
  omega

/-- Control: if either term is determined the other way, nothing collides. -/
theorem no_collision_if_any_fails (o : Officer) (h : ¬ cantonalRule.Holds o ∨ ¬ alignedInFigures.Holds o) : ¬ Collide agreement federal o :=
  fun hc => h.elim (fun h => h hc.2.1.1.1) (fun h => h hc.2.1.1.2)

/-- The federal rate read as a minimum, with the federal ceiling. -/
def federalMinimum : Norm Officer (Qty .basisPoint) :=
  { federal with deontic := within (fun o => ⟨min (50 * fullServiceYears o) 2000⟩) (fun _ => ⟨2000⟩) }

/-- Control: on that reading the agreement's increase honours both. -/
theorem compatible_if_minimum (o : Officer) : ¬ Collide agreement federalMinimum o := by
  intro ⟨_, _, hc⟩
  have := full_le_started o
  refine hc ⟨min (60 * startedInsuranceYears o) 2000⟩ ⟨rfl, ?_, ?_⟩
  · show min (50 * fullServiceYears o) 2000 ≤ min (60 * startedInsuranceYears o) 2000
    omega
  · show min (60 * startedInsuranceYears o) 2000 ≤ 2000
    omega

end BihLaw.Findings.Bih2442
