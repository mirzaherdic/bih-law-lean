import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2522: seniority increase of a ŽZH police officer: each started year, increased duration counted (KU čl. 30) vs the federal figure, each full year, with which the cantonal rule must be aligned (FBiH čl. 31 st. 1, 7 st. 3)

Formalized in MH-1885.

Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke (Narodne novine ŽZH 20/24; "KU"):
* čl. 1 st. (1): it covers 'policijskih službenika, državnih službenika i namještenika', together 'djelatnici'.
* čl. 30: '(1) Obvezni sastavni dio plaće čini uvećanje iznosa iz članka 28. ovog Kolektivnog ugovora za 0,5% za svaku započetu godinu radnog staža djelatnika, do maksimalno 20%.
  (2) Djelatnicima ministarstva u minuli rad uračunava se i ostvareni beneficirani radni staž.'
* čl. 62 st. (1), 67: in force from 11. 9. 2024 for 24 months. The extension of 2026 (16/26, known from the press only) is not modelled.

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 31 st. 1: 'Visina i način ostvarivanja plaća, … policijskih službenika u kantonalnim ministarstvima unutrašnjih poslova …, utvrdit će se kantonalnim propisom koji će sadržavati
  načela iz člana 4. ovog zakona i biti usklađen sa članom 3. stav 2. i čl. 6., 7. i 9. ovog zakona.'
* čl. 7 st. 3: 'Plaća iz stava 2. ovog člana se povećava za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno povećanje ne može biti veće od 20 %.'

**Two open terms**, those of BIH-1542: whether an agreement the Government concludes as employer is a 'kantonalni propis', and whether 'usklađen' covers the figure of čl. 7 st. 3 or only its elements.
U-36/11 settles neither. The conflict stands only if both are determined so; if either is not, nothing collides (`no_collision_if_any_fails`).

**Other readings.** With 0,5 % as a minimum nothing collides (`compatible_if_minimum`): the ceiling is the federal one. 'Radni staž' is read as calendar service; the witness collides also if it takes in increased
duration (`collide_if_federal_counts_increase`). KU čl. 3 st. (3) (the most favourable right) is encoded as `overrides`, without effect across legal orders.

Conduct: the seniority increase set and paid, in basis points.
-/

namespace BihLaw.Findings.Bih2522

open BihLaw BihLaw.Patterns

def agreementAct : String := "Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke"

def agreementSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw, act := agreementAct,
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/24", article }

def federalAct : String := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := federalAct, gazette := "Službene novine Federacije BiH 45/10", article }

/-- A police officer of the canton and a month's salary for work on `date`. -/
structure Officer where
  /-- completed months on police duty ('mjeseci provedenih na dužnosti', ZPS čl. 104) -/
  policeMonths : Nat
  /-- completed months of other service, counted as they are -/
  otherMonths : Nat
  /-- the day of the work paid for, as `YYYYMMDD` -/
  date : Nat
  deriving Repr

/-- 'puna godina radnoga staža': calendar service. -/
def fullYears (o : Officer) : Nat := (o.policeMonths + o.otherMonths) / 12

/-- Service with increased duration, in thirds of a month: 12 months on duty count as 16 (ZPS čl. 104), so one counts as 4/3. -/
def increasedThirds (o : Officer) : Nat := 4 * o.policeMonths + 3 * o.otherMonths

/-- KU čl. 30: 'započeta godina', with 'beneficirani radni staž' counted in (st. (2)). A year has 36 thirds of a month. -/
def startedYears (o : Officer) : Nat := (increasedThirds o + 35) / 36

/-- Whoever has been on duty has always started more years than are full. -/
theorem full_lt_started (o : Officer) (h : 1 ≤ o.policeMonths) : fullYears o < startedYears o := by
  unfold fullYears startedYears increasedThirds
  omega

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

/-- KU čl. 30 (quoted above): 0,5 % for each started year, increased duration counted, at most 20 %.

Conditions: a police officer of the canton (the situation type; čl. 1), work in the 24 months of čl. 62 st. (1). -/
def agreement : Norm Officer (Qty .basisPoint) :=
  { source := agreementSource "čl. 30 st. 1–2"
    enacted := 20240911
    scope := fun o => 20240911 ≤ o.date ∧ o.date < 20260911
    overrides := fun src => src.act = federalAct
    deontic := exactly fun o => ⟨min (50 * startedYears o) 2000⟩ }

theorem agreement_applies (o : Officer) (h : 20240911 ≤ o.date ∧ o.date < 20260911) : agreement.applies o :=
  Norm.applies_of_no_exceptions rfl h

/-- FBiH čl. 31 st. 1 with čl. 7 st. 3 (quoted above): the increase in the canton's rule is the federal one.

Conditions encoded: the agreement is a cantonal rule, and 'usklađen' covers the figures (both open terms). -/
def federal : Norm Officer (Qty .basisPoint) :=
  { source := federalSource "čl. 31 st. 1"
    enacted := 20100730
    scope := fun o => cantonalRule.Holds o ∧ alignedInFigures.Holds o
    deontic := exactly fun o => ⟨min (50 * fullYears o) 2000⟩ }

/-- Nine and a half years, all of them on duty, paid for October 2025: 9 full years; 152 months with increased duration, so the 13th year is begun. -/
def witness : Officer := { policeMonths := 114, otherMonths := 0, date := 20251015 }

/-- If both terms are determined so, every officer who has been on duty and has under 40 full years is a case. -/
theorem collide_of_duty (o : Officer) (h : Determined [cantonalRule, alignedInFigures] o) (h₁ : 1 ≤ o.policeMonths) (h₂ : fullYears o < 40)
    (h₃ : 20240911 ≤ o.date ∧ o.date < 20260911) : Collide agreement federal o := by
  refine ⟨agreement_applies o h₃, Norm.applies_of_no_exceptions rfl ⟨h cantonalRule (by simp), h alignedInFigures (by simp)⟩,
    clash_exactly (Qty.ne_of_val_ne ?_)⟩
  show min (50 * startedYears o) 2000 ≠ min (50 * fullYears o) 2000
  have := full_lt_started o h₁
  omega

/-- An officer with nine and a half years on duty: the agreement orders 6,5 %; the federal law, **if** the agreement is a cantonal rule and 'usklađen' covers the figures, 4,5 %. No rule of either
legal order makes one give way. -/
theorem conflict (h : Determined [cantonalRule, alignedInFigures] witness) : GenuineConflict agreement federal :=
  ⟨witness, collide_of_duty witness h (by decide) (by decide) (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The federal rule with increased duration counted in 'radni staž'. -/
def federalIncreased : Norm Officer (Qty .basisPoint) :=
  { federal with deontic := exactly fun o => ⟨min (50 * (increasedThirds o / 36)) 2000⟩ }

theorem collide_if_federal_counts_increase (h : Determined [cantonalRule, alignedInFigures] witness) : Collide agreement federalIncreased witness :=
  ⟨agreement_applies witness (by decide), Norm.applies_of_no_exceptions rfl ⟨h cantonalRule (by simp), h alignedInFigures (by simp)⟩, clash_exactly (by decide)⟩

/-- Control: if either term is determined the other way, nothing collides. -/
theorem no_collision_if_any_fails (o : Officer) (h : ¬ cantonalRule.Holds o ∨ ¬ alignedInFigures.Holds o) : ¬ Collide agreement federal o :=
  fun hc => h.elim (fun h => h hc.2.1.1.1) (fun h => h hc.2.1.1.2)

/-- The federal rate read as a minimum, with the federal ceiling. -/
def federalMinimum : Norm Officer (Qty .basisPoint) :=
  { federal with deontic := within (fun o => ⟨min (50 * fullYears o) 2000⟩) (fun _ => ⟨2000⟩) }

/-- Control: on that reading the agreement's increase honours both. -/
theorem compatible_if_minimum (o : Officer) : ¬ Collide agreement federalMinimum o := by
  intro ⟨_, _, hc⟩
  refine hc ⟨min (50 * startedYears o) 2000⟩ ⟨rfl, ?_, ?_⟩
  · show min (50 * fullYears o) 2000 ≤ min (50 * startedYears o) 2000
    unfold fullYears startedYears increasedThirds
    omega
  · show min (50 * startedYears o) 2000 ≤ 2000
    omega

end BihLaw.Findings.Bih2522
