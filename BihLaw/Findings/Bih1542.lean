import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1542: seniority increase of a Kanton Sarajevo police officer: 0,6 % for each started year, at most 24 % (KU čl. 27 st. 3) vs the federal 0,5 % for each full year, at most 20 %, with which the cantonal rule must be aligned (FBiH čl. 31 st. 1, 7 st. 3)

Formalized in MH-1070. The agreement's twin of BIH-1410. It rests on that finding's open term ('usklađen') and on one more ('kantonalni propis').

Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo (Službene novine Kantona Sarajevo 13/26; "KU"):
* čl. 27 st. 3: 'Plata iz stava (2) ovog člana se povećava za 0,6% (minuli rad) za svaku započetu godinu staža osiguranja, s tim da ukupno
  povećanje ne može biti veće od 24%.'
* čl. 3 st. 3: where 'drugi propisi koji definišu radnopravne odnose' regulate a right differently, 'primjenjuje se najpovoljnije pravo'.
* čl. 81: applied from 1. 1. 2026 to 31. 12. 2027; in force from the signing (25. 3. 2026).

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 31 st. 1: 'Visina i način ostvarivanja plaća, … policijskih službenika u kantonalnim ministarstvima unutrašnjih poslova …, utvrdit će se
  kantonalnim propisom koji će sadržavati načela iz člana 4. ovog zakona i biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona.'
* čl. 7 st. 3: 'Plaća iz stava 2. ovog člana se povećava za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno povećanje ne može biti veće
  od 20 %.'

**Two open terms.**
* 'usklađen', as in BIH-1410: whether the alignment covers the figures of čl. 7 st. 3 (rate and ceiling) or only its elements. If only the elements,
  nothing collides (`compatible_if_elements_only`).
* 'kantonalnim propisom': whether an agreement the cantonal Government signs as employer is such a rule. For it: the Government concludes it, it is
  published in the canton's gazette and fixes the pay of every officer. Against it: it is a contract, and the canton's rule on pay is then still
  25/06 čl. 86 (BIH-1410, BIH-1543). If it is none, čl. 31 st. 1 does not bind it (`compatible_if_not_cantonal_rule`).

**The most favourable right** (KU čl. 3 st. 3) does not settle the pair: it stands in the lower act, and a clause of a cantonal act cannot displace what
a federal law asks of the canton's rules. It is encoded as `overrides`, which has no effect across legal orders.

Modelling choices.
* Situation: a police officer of the canton and a salary for work between 1. 1. 2026 and 31. 12. 2027. Started years of insurance and full years of
  service are two measures and stay two fields.
* Conduct: the seniority increase set and paid, in basis points of the salary it is counted on.
-/

namespace BihLaw.Findings.Bih1542

open BihLaw BihLaw.Patterns

/-- A police officer of Kanton Sarajevo, employed in the police body of its Ministry, paid for work in the period of KU čl. 81. -/
structure Officer where
  /-- 'započeta godina staža osiguranja' -/
  startedInsuranceYears : Nat
  /-- 'puna godina radnog staža' -/
  fullServiceYears : Nat
  deriving Repr

def federalAct : String := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := federalAct, gazette := "Službene novine Federacije BiH 45/10", article := "čl. 31 st. 1" }

/-- FBiH čl. 31 st. 1. Held to be met when the agreement of 13/26 is a 'kantonalni propis' that sets the officers' pay. -/
def cantonalRule : OpenTerm Officer :=
  { term := "utvrdit će se kantonalnim propisom"
    source := federalSource
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether a collective agreement the cantonal Government concludes as employer is a cantonal regulation" }

/-- FBiH čl. 31 st. 1. Held to be met when the alignment with čl. 7 st. 3 covers its figures (0,5 % for each full year, at most 20 %), not only its
elements (an increase by years, a ceiling). -/
def alignedInFigures : OpenTerm Officer :=
  { term := "biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona"
    source := federalSource
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether a cantonal rule is aligned only with the same figures, or also with the same elements and other figures" }

/-- KU čl. 27 st. 3 (quoted above): 0,6 % for each started year, at most 24 %.

Conditions: a police officer of the canton in the period of application (the situation type). -/
def agreement : Norm Officer (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .bylaw,
                act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo",
                gazette := "Službene novine Kantona Sarajevo 13/26", article := "čl. 27 st. 3" }
    enacted := 20260325
    scope := fun _ => True
    overrides := fun src => src.act = federalAct
    deontic := exactly fun o => ⟨min (60 * o.startedInsuranceYears) 2400⟩ }

/-- FBiH čl. 31 st. 1 with čl. 7 st. 3 (quoted above): the increase in the canton's rule is the federal one.

Conditions encoded: the agreement is a cantonal rule, and 'usklađen' covers the figures (both open terms). -/
def federal : Norm Officer (Qty .basisPoint) :=
  { source := federalSource
    enacted := 20100730
    scope := fun o => cantonalRule.Holds o ∧ alignedInFigures.Holds o
    deontic := exactly fun o => ⟨min (50 * o.fullServiceYears) 2000⟩ }

/-- 39 full years, the 40th begun, all of them in the service. -/
def witness : Officer := { startedInsuranceYears := 40, fullServiceYears := 39 }

/-- On both readings the two collide for every officer who has started at least as many years as are full, and at least one. -/
theorem collide_of_years (o : Officer) (h : Determined [cantonalRule, alignedInFigures] o) (h₁ : 1 ≤ o.startedInsuranceYears)
    (h₂ : o.fullServiceYears ≤ o.startedInsuranceYears) : Collide agreement federal o := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl ⟨h cantonalRule (by simp), h alignedInFigures (by simp)⟩, clash_exactly (Qty.ne_of_val_ne ?_)⟩
  show min (60 * o.startedInsuranceYears) 2400 ≠ min (50 * o.fullServiceYears) 2000
  omega

/-- An officer with 39 full years and the 40th begun: the agreement orders an increase of 24 %; the federal law, **if** the agreement is a cantonal rule
and 'usklađen' covers the figures, one of 19,5 %, and never above 20 %. No rule of either legal order makes one give way. -/
theorem conflict (h : Determined [cantonalRule, alignedInFigures] witness) : GenuineConflict agreement federal :=
  ⟨witness, collide_of_years witness h (by decide) (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The federal rate read as a minimum, with the federal ceiling. -/
def federalMinimum : Norm Officer (Qty .basisPoint) :=
  { federal with deontic := within (fun o => ⟨min (50 * o.fullServiceYears) 2000⟩) (fun _ => ⟨2000⟩) }

/-- Unlike in BIH-1410, a minimum rate does not remove the conflict: from the 34th started year the agreement passes the federal ceiling. -/
theorem collide_if_minimum (o : Officer) (h : Determined [cantonalRule, alignedInFigures] o) (h₁ : 34 ≤ o.startedInsuranceYears) :
    Collide agreement federalMinimum o := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl ⟨h cantonalRule (by simp), h alignedInFigures (by simp)⟩, ?_⟩
  intro c ⟨hc, _, h₂⟩
  have h₂' : c.val ≤ 2000 := h₂
  rw [show c = ⟨min (60 * o.startedInsuranceYears) 2400⟩ from hc] at h₂'
  have h₃ : min (60 * o.startedInsuranceYears) 2400 ≤ 2000 := h₂'
  omega

/-- Control: if 'usklađen' covers only the elements, nothing collides. -/
theorem compatible_if_elements_only (o : Officer) (h : ¬ alignedInFigures.Holds o) : ¬ Collide agreement federal o :=
  fun hc => h hc.2.1.1.2

/-- Control: if the agreement is no 'kantonalni propis', nothing collides. -/
theorem compatible_if_not_cantonal_rule (o : Officer) (h : ¬ cantonalRule.Holds o) : ¬ Collide agreement federal o :=
  fun hc => h hc.2.1.1.1

end BihLaw.Findings.Bih1542
