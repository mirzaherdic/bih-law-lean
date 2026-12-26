import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2413: seniority increase of a USK police officer: at least 0,5 % for each full year of insurance service, increased duration included (KU čl. 28 st. 3, 9 n, 12 st. 3) vs 0,5 % for each full year of service, with which the cantonal rule must be aligned (FBiH čl. 31 st. 1, 7 st. 3)

Formalized in MH-1826. The twin of BIH-1542 (an agreement) and BIH-1619 (years of insurance).

Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije … i Sindikata policijskih službenika … (Službeni glasnik Unsko-sanskog
kantona 13/24; "KU"):
* čl. 28 st. 3: 'Plaća iz stava (2) ovog člana se uvećava za najmanje 0,5% za svaku punu godinu staža osiguranja (minuli rad), s tim da ukupno
  povećanje ne može biti veće od 20%.'
* čl. 9 tač. n: '… staž osiguranja obuhvata staž u efektivnom trajanju i staž osiguranja sa uvećanim trajanjem (beneficirani staž).'
* čl. 12 st. 3: '… svakih efektivno provedenih 12 mjeseci na poslovima i zadacima računa kao 16 mjeseci staža osiguranja.'

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 31 st. 1: 'Visina i način ostvarivanja plaća, … policijskih službenika u kantonalnim ministarstvima unutrašnjih poslova …, utvrdit će se
  kantonalnim propisom koji će sadržavati načela iz člana 4. ovog zakona i biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona.'
* čl. 7 st. 3: 'Plaća iz stava 2. ovog člana se povećava za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno povećanje ne može biti veće
  od 20 %.'

**Three open terms**, all of the federal law; `conflict` needs all three, and each has its control.
* 'kantonalnim propisom' (as BIH-1542): whether an agreement the Government signs as employer is such a rule.
* 'usklađen' (as BIH-1310, 1410, 1542): whether the alignment covers the figures of čl. 7 st. 3 or only its elements. U-36/11 does not settle it (MH-1577).
* 'radnog staža': the law does not define it. In its ordinary sense it is time spent in employment; if it means service as entered for the pension,
  increased duration included, the two measures are the same and nothing collides.

Modelling choices.
* Situation: a police officer of the canton while KU applies (from 2. 4. 2024). Service in months: police work, and other effective service.
* KU čl. 12 st. 3 counts whole blocks of 12 months; how a part of a block counts is not needed, the witness has none.
* 'Najmanje 0,5%' is a floor, with the ceiling of 20 %. The federal 'povećava za 0,5 %' is one figure. Read as a minimum it would leave room for the
  agreement (`no_collision_if_minimum`), unlike in BIH-1542, where the agreement passes the federal ceiling.
* The canton's Zakon o policijskim službenicima (čl. 86 tač. b, 'najmanje 0,5%' per year of 'radnog iskustva') leaves room for more. Its clause for the most
  favourable right (čl. 97 st. 2) does not name the federal pay law, and a cantonal clause cannot displace what a federal law asks of the canton: not encoded.
-/

namespace BihLaw.Findings.Bih2413

open BihLaw BihLaw.Patterns

/-- A police officer of Unsko-sanski kanton while the agreement applies. -/
structure Officer where
  /-- months effectively spent on police work (KU čl. 12 st. 3) -/
  policeMonths : Nat
  /-- months of other effective service -/
  otherMonths : Nat
  deriving Repr

/-- 'Puna godina staža osiguranja': 12 months of police work count as 16 (KU čl. 9 n, 12 st. 3). -/
def insuranceYears (o : Officer) : Nat := (o.policeMonths + 4 * (o.policeMonths / 12) + o.otherMonths) / 12

/-- 'Puna godina radnog staža' as time spent in employment. -/
def serviceYears (o : Officer) : Nat := (o.policeMonths + o.otherMonths) / 12

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10", article }

/-- FBiH čl. 31 st. 1. Held to be met when the agreement of 13/24 is a 'kantonalni propis' that sets the officers' pay. -/
def cantonalRule : OpenTerm Officer :=
  { term := "utvrdit će se kantonalnim propisom"
    source := federalSource "čl. 31 st. 1"
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether a collective agreement the cantonal Government concludes as employer is a cantonal regulation" }

/-- FBiH čl. 31 st. 1. Held to be met when the alignment with čl. 7 st. 3 covers its figures, not only its elements. -/
def alignedInFigures : OpenTerm Officer :=
  { term := "biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona"
    source := federalSource "čl. 31 st. 1"
    decidedBy := "the Constitutional Court of FBiH or the court deciding a dispute on the officer's salary"
    why := "the law does not say whether a cantonal rule is aligned only with the same figures, or also with the same elements and other figures" }

/-- FBiH čl. 7 st. 3. Held to be met when 'radni staž' is time spent in employment, without the increased duration of insurance service. -/
def effectiveServiceOnly : OpenTerm Officer :=
  { term := "za svaku punu godinu radnog staža"
    source := federalSource "čl. 7 st. 3"
    decidedBy := "the court deciding a dispute on the officer's salary"
    why := "the law does not define 'radni staž' nor say whether insurance service of increased duration belongs to it" }

/-- KU čl. 28 st. 3 with čl. 9 n and 12 st. 3 (quoted above). Conditions: a police officer of the canton (the situation type). -/
def agreement : Norm Officer (Qty .basisPoint) :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
                act := "Kolektivni ugovor između Vlade Unsko-sanskog kantona, Sindikata policije Unsko-sanskog kantona i Sindikata policijskih službenika Ministarstva unutrašnjih poslova Unsko-sanskog kantona",
                gazette := "Službeni glasnik Unsko-sanskog kantona 13/24", article := "čl. 28 st. 3" }
    enacted := 20240402
    scope := fun _ => True
    deontic := within (fun o => ⟨min (50 * insuranceYears o) 2000⟩) (fun _ => ⟨2000⟩) }

/-- FBiH čl. 31 st. 1 with čl. 7 st. 3 (quoted above), 'radni staž' as time in employment.

Conditions encoded: the three open terms. -/
def federal : Norm Officer (Qty .basisPoint) :=
  { source := federalSource "čl. 31 st. 1"
    enacted := 20100730
    scope := fun o => cantonalRule.Holds o ∧ alignedInFigures.Holds o ∧ effectiveServiceOnly.Holds o
    deontic := exactly fun o => ⟨min (50 * serviceYears o) 2000⟩ }

/-- Exactly 12 years of police work and no other service: 16 years of insurance. -/
def witness : Officer := { policeMonths := 144, otherMonths := 0 }

/-- If the three terms are determined so, the two collide for every officer who has more full years of insurance than of service and is below the
federal ceiling (under 40 years of service). -/
theorem collide_of_years (o : Officer) (h : Determined [cantonalRule, alignedInFigures, effectiveServiceOnly] o)
    (h₁ : serviceYears o < insuranceYears o) (h₂ : serviceYears o < 40) : Collide agreement federal o := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl
    ⟨h cantonalRule (by simp), h alignedInFigures (by simp), h effectiveServiceOnly (by simp)⟩, ?_⟩
  intro c ⟨⟨hlo, _⟩, hc⟩
  have hc' : c = ⟨min (50 * serviceYears o) 2000⟩ := hc
  subst hc'
  have hlo' : min (50 * insuranceYears o) 2000 ≤ min (50 * serviceYears o) 2000 := hlo
  omega

/-- An officer with exactly 12 years of police work: the agreement orders an increase of at least 8 % (16 years of insurance); the federal law, **if** the
agreement is a cantonal rule, 'usklađen' covers the figures and 'radni staž' is time in employment, one of 6 %. No rule makes one give way. -/
theorem conflict (h : Determined [cantonalRule, alignedInFigures, effectiveServiceOnly] witness) : GenuineConflict agreement federal :=
  ⟨witness, collide_of_years witness h (by decide) (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if any of the three terms is determined the other way, nothing collides. -/
theorem no_collision_if_any_fails (o : Officer)
    (h : ¬ cantonalRule.Holds o ∨ ¬ alignedInFigures.Holds o ∨ ¬ effectiveServiceOnly.Holds o) : ¬ Collide agreement federal o := by
  intro hc
  obtain ⟨h₁, h₂, h₃⟩ := hc.2.1.1
  rcases h with h | h | h
  · exact h h₁
  · exact h h₂
  · exact h h₃

/-- The federal rule with 'radni staž' as service entered for the pension, increased duration included. -/
def federalPensionService : Norm Officer (Qty .basisPoint) :=
  { federal with
    scope := fun o => cantonalRule.Holds o ∧ alignedInFigures.Holds o
    deontic := exactly fun o => ⟨min (50 * insuranceYears o) 2000⟩ }

/-- Control: on that reading the federal increase meets the agreement. -/
theorem no_collision_if_same_years (o : Officer) : ¬ Collide agreement federalPensionService o :=
  fun hc => hc.2.2 ⟨min (50 * insuranceYears o) 2000⟩ ⟨⟨Nat.le_refl _, Nat.min_le_right _ _⟩, rfl⟩

/-- The federal rate read as a minimum, with the federal ceiling. -/
def federalMinimum : Norm Officer (Qty .basisPoint) :=
  { federal with deontic := within (fun o => ⟨min (50 * serviceYears o) 2000⟩) (fun _ => ⟨2000⟩) }

/-- Control: on that reading 20 % honours both, and so does the agreement's lowest amount wherever it is not below the federal one. -/
theorem no_collision_if_minimum (o : Officer) : ¬ Collide agreement federalMinimum o :=
  fun hc => hc.2.2 ⟨2000⟩ ⟨⟨Nat.min_le_right _ _, Nat.le_refl _⟩, ⟨Nat.min_le_right _ _, Nat.le_refl _⟩⟩

/-- Control: a new officer with one year of police work has one full year on both measures (16 months). -/
theorem no_collision_first_year : ¬ Collide agreement federal { policeMonths := 12, otherMonths := 0 } :=
  fun hc => hc.2.2 ⟨50⟩ ⟨⟨by decide, by decide⟩, rfl⟩

end BihLaw.Findings.Bih2413
