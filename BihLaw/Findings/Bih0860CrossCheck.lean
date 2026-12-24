import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0860, cross-check (MH-1157)

Second formalization, written without reading `BihLaw.Findings.Bih0860` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1157, the text in
`corpus/canton-sarajevo/zakon-o-policijskim-sluzbenicima-kantona-sarajevo/` (38/18 with 26/19, 39/20 and 18/26
applied by the project, not an official consolidation), its `meta.json` and its amendment file.

**The texts** (Zakon o policijskim službenicima Kantona Sarajevo):

* čl. 129 st. 2 (written by 26/19 čl. 20): "U roku od tri mjeseca od dana stupanja na snagu ovog zakona, Vlada
  Kantona će imenovati Policijski odbor u skladu sa uvjetima propisanim ovim zakonom."
* čl. 121 st. 1 (written by 26/19 čl. 17): "Policijski odbor se osniva kao nezavisno tijelo koje čini pet članova,
  od kojih jedan član ima saglasnost Sindikata policije, jedan član iz reda aktivnih policijskih službenika pri
  Upravi policije Kantona Sarajevo, jedan član u statusu penzionisanog policijskog službenika, te dva člana iz
  reda građana."
* čl. 121 st. 2 (the same): "Članove Policijskog odbora imenuje Vlada Kantona Sarajevo, a biraju se putem javnog
  konkursa koji raspisuje Vlada Kantona Sarajevo. Komisiju za izbor članova Policijskog odbora imenuje Vlada
  Kantona Sarajevo."
* čl. 134: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u "Službenim novinama Kantona Sarajevo"."

**Dates** (`meta.json`). 38/18 was published on 13 September 2018: in force on 21 September 2018, and three months
from then end on 21 December 2018. 26/19 was adopted on 19 June 2019, published on 27 June 2019 and in force on
the eighth day, 5 July 2019.

**What complying means.** The Government appoints, within the period, a board that meets the conditions of
čl. 121. Those conditions are the law's only from 26/19, so an appointment made 'u skladu sa' them is made no
earlier. The proof needs only that they came after 21 December 2018 (`impossible_of_conditions`), so it holds as
well from the Assembly's vote (`defect_from_adoption`). Čl. 121 st. 3 and 4 (who may be a member) are one field;
st. 5 to 9 (term, re-election, timing, the federal law on appointments, national composition) are left out: they
could only add requirements.

**Reading.** The period is written in an article *of the law* (26/19 replaced the paragraph's text), where 'ovaj
zakon' is the law itself: as in čl. 134, in st. 1 of the same article (the mandates of the boards of the earlier
law ended 'sa danom stupanja na snagu ovog zakona'), and in this paragraph's own 'uvjetima propisanim ovim
zakonom', which are in čl. 121. Read instead as 26/19's entry into force the duty can be met
(`amending_law_reading_meetable`); that is very likely what the Assembly meant. The finding rests on the text as
written.
-/

namespace BihLaw.Findings.Bih0860CrossCheck

open BihLaw

/-- 38/18: published on 13 September 2018 (the issue's masthead). -/
def published38_18 : Date := ⟨2018, 9, 13⟩

/-- čl. 134: "osmog dana od dana objavljivanja". -/
def lawInForce : Date := published38_18.addDays 8

theorem lawInForce_eq : lawInForce = ⟨2018, 9, 21⟩ := by decide

/-- Three calendar months later, the same day of the month (for days that exist in every month). -/
def addThreeMonths (d : Date) : Date :=
  if d.month ≤ 9 then { d with month := d.month + 3 }
  else { d with year := d.year + 1, month := d.month - 9 }

/-- "U roku od tri mjeseca od dana stupanja na snagu ovog zakona". -/
def periodEnd : Date := addThreeMonths lawInForce

theorem periodEnd_eq : periodEnd = ⟨2018, 12, 21⟩ := by decide

/-- 26/19: published on 27 June 2019, in force on the eighth day. -/
def conditionsInForce : Date := (⟨2019, 6, 27⟩ : Date).addDays 8

theorem conditionsInForce_eq : conditionsInForce = ⟨2019, 7, 5⟩ := by decide

/-- The addressee, on the day čl. 129 st. 2 in its present wording joins the law. -/
structure Situation where
  /-- "Vlada Kantona će imenovati" -/
  cantonGovernment : Bool
  /-- a board that meets the conditions of čl. 121 as 26/19 wrote it is already in office -/
  boardUnderConditions : Bool

/-- The board the Government appoints and how. -/
structure Conduct where
  appointsBoard : Bool
  day : Date
  /-- "pet članova" -/
  members : Nat
  /-- "jedan član ima saglasnost Sindikata policije" -/
  withUnionConsent : Nat
  /-- "jedan član iz reda aktivnih policijskih službenika pri Upravi policije" -/
  activeOfficers : Nat
  /-- "jedan član u statusu penzionisanog policijskog službenika" -/
  retiredOfficers : Nat
  /-- "dva člana iz reda građana" -/
  citizens : Nat
  /-- st. 2: "putem javnog konkursa koji raspisuje Vlada Kantona Sarajevo" -/
  publicCompetition : Bool
  /-- st. 2: "Komisiju za izbor članova Policijskog odbora imenuje Vlada" -/
  selectionCommission : Bool
  /-- st. 3 and 4: every member may be one -/
  membersEligible : Bool

/-- The conditions of čl. 121 st. 1 to 4 as 26/19 čl. 17 wrote them. -/
def MeetsConditions (c : Conduct) : Prop :=
  c.members = 5 ∧ c.withUnionConsent = 1 ∧ c.activeOfficers = 1 ∧ c.retiredOfficers = 1 ∧
    c.citizens = 2 ∧ c.publicCompetition = true ∧ c.selectionCommission = true ∧ c.membersEligible = true

/-- Such a board is in office, or is appointed under the conditions (part of the law from `basis`) by `p`. -/
def AppointsBy (basis p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.boardUnderConditions = true ∨
    (c.appointsBoard = true ∧ MeetsConditions c ∧ basis ≤ c.day ∧ c.day ≤ p)

/-- čl. 129 st. 2, for conditions that are law from `basis` and a period ending on `p`. Its one condition is the
addressee, the Government of the Canton; no exception is written. -/
def dutyBy (basis p : Date) : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law
        act := "Zakon o policijskim službenicima Kantona Sarajevo"
        gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26"
        article := "čl. 129 st. 2" }
    enacted := 20190705
    scope := fun s => s.cantonGovernment = true
    deontic := .duty (AppointsBy basis p) }

/-- čl. 129 st. 2 as written: the conditions from 5 July 2019, the period until 21 December 2018. -/
def duty : Norm Situation Conduct := dutyBy conditionsInForce periodEnd

/-- The Government on 5 July 2019, with the board of the 2018 composition in office. -/
def witness : Situation := { cantonGovernment := true, boardUnderConditions := false }

/-- Every Government without such a board is a case, whenever the conditions came after the period ended. -/
theorem impossibleAt {basis p : Date} (h : p < basis) (s : Situation) (hg : s.cantonGovernment = true)
    (hb : s.boardUnderConditions = false) : ImpossibleDutyAt (dutyBy basis p) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hg, fun c hc => ?_⟩
  rcases hc with h' | ⟨_, _, h1, h2⟩
  · rw [hb] at h'; cases h'
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at h
    omega

theorem impossible_of_conditions {basis p : Date} (h : p < basis) : ImpossibleDuty (dutyBy basis p) :=
  ⟨witness, impossibleAt h witness rfl rfl⟩

/-- The Government on 5 July 2019, with a board of the 2018 composition, has to appoint by 21 December 2018 a
board under conditions that joined the law on 5 July 2019: no conduct complies. -/
theorem defect : ImpossibleDuty duty := impossible_of_conditions (by decide)

/-- The same, counting the conditions from the Assembly's vote on 26/19, 19 June 2019. -/
theorem defect_from_adoption : ImpossibleDuty (dutyBy ⟨2019, 6, 19⟩ periodEnd) :=
  impossible_of_conditions (by decide)

/-- The reading not taken: three months from 26/19's entry into force, 5 October 2019. Read so, the Government
complies by appointing such a board on that day. -/
theorem amending_law_reading_meetable :
    ¬ ImpossibleDuty (dutyBy conditionsInForce (addThreeMonths conditionsInForce)) :=
  not_impossibleDuty_of_meetable rfl fun _ _ =>
    ⟨⟨true, addThreeMonths conditionsInForce, 5, 1, 1, 1, 2, true, true, true⟩,
      Or.inr ⟨rfl, ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, by decide, by decide⟩⟩

theorem amending_law_periodEnd_eq : addThreeMonths conditionsInForce = ⟨2019, 10, 5⟩ := by decide

end BihLaw.Findings.Bih0860CrossCheck
