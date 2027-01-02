import BihLaw.Defeasible

/-!
# BIH-4081: who bears the salary compensation during an occupational cancer: the Health Insurance Fund from the first day (Brčko Zakon o zdravstvenom osiguranju čl. 48 st. 1, as amended by 14/24) vs the employer from its own funds (čl. 49)

Formalized in MH-3551.

* Čl. 37 st. 2 lists the cases of full compensation: 'a) za vrijeme privremene spriječenosti za rad zbog povrede na radu/profesionalnog oboljenja', 'c) u slučaju privremene spriječenosti za rad zbog transplantacije organa i živog tkiva u korist neke druge osobe',
  and since 14/24 'e) za vrijeme privremene spriječenosti za rad zbog malignog oboljenja, čije je liječenje u toku'. Nothing there makes a) and e) exclude each other.
* Čl. 48 st. 1: 'Naknada plate u vezi sa korištenjem zdravstvene zaštite iz člana 37, stav 2, tačka c) i tačka e) ovog zakona obračunava se i isplaćuje osiguraniku na teret sredstava Fonda zdravstvenog osiguranja, od prvog dana korištenja prava.' St. 2: the employer pays it
  out and the Fund 'obavezan' to refund it within 45 days.
* Čl. 49: 'Naknadu plate zbog povrede na radu ili profesionalnog oboljenja obračunava i isplaćuje … pravno/fizičko lice kod koga je osiguranik zaposlen, iz svojih sredstava … sve dok osiguranik ne postane radno sposoban, odnosno dok kompetentno tijelo ne utvrdi njegov
  invaliditet.' Čl. 38 st. 1 says the same: 'ucjelini iz vlastitih izvora'.

**Priority.** One act, no clause on priority. The conditions cross, compared whole and also ground by ground: most malignant diseases are not occupational, most occupational diseases are not malignant. Tač. e) was added in 2024, but provisions of one act are not ordered by
*posterior*; `settled_if_dated_apart` shows what that would change.

**Another reading**: čl. 38 and 49 are a closed regime for occupational risks, which the amendment did not touch (`no_collision_if_occupational_regime_closed`). No words of čl. 48 or 49 say so.
-/

namespace BihLaw.Findings.Bih4081

open BihLaw

/-- A day, in the first twelve months (čl. 33 st. 1), on which an insured person with a right to compensation (čl. 32) is temporarily unable to work. The grounds are not exclusive. -/
structure Absence where
  /-- 'kod koga je osiguranik zaposlen': the person has an employer -/
  employed : Bool
  injuryAtWork : Bool
  occupationalDisease : Bool
  malignantDisease : Bool
  /-- 'čije je liječenje u toku' -/
  treatmentUnderWay : Bool
  /-- čl. 37 st. 2 tač. c) -/
  transplantForAnother : Bool
  deriving Repr

/-- The conduct: from whose money the compensation for the day is finally paid. An employer that pays it out and is refunded (čl. 48 st. 2) does not bear it. -/
inductive Payer where
  | fund
  | employer
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zdravstvenom osiguranju Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 14/24", article := article }

/-- Čl. 48 st. 1 with čl. 37 st. 2 tač. c) and e) (quoted above). Condition: a transplantation for another, or a malignant disease under treatment. Compliant: the Fund's money. -/
def fromFund : Norm Absence Payer :=
  { source := src "čl. 48 st. 1"
    scope := fun s => s.transplantForAnother = true ∨ (s.malignantDisease = true ∧ s.treatmentUnderWay = true)
    deontic := .duty fun _ c => c = .fund }

/-- Čl. 49 with čl. 38 st. 1 (quoted above). Condition: an employed person, and an injury at work or an occupational disease. Compliant: the employer's own money. -/
def fromEmployer : Norm Absence Payer :=
  { source := src "čl. 49"
    scope := fun s => s.employed = true ∧ (s.injuryAtWork = true ∨ s.occupationalDisease = true)
    deontic := .duty fun _ c => c = .employer }

/-- An employee with a cancer recognised as an occupational disease, under treatment. -/
def witness : Absence :=
  { employed := true, injuryAtWork := false, occupationalDisease := true, malignantDisease := true, treatmentUnderWay := true, transplantForAnother := false }

theorem collide : Collide fromFund fromEmployer witness :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inr ⟨rfl, rfl⟩), Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩,
    fun _ h => Payer.noConfusion (h.1.symm.trans h.2)⟩

/-- A cancer that is not occupational. -/
def onlyMalignant : Absence := { witness with occupationalDisease := false }

/-- An occupational disease that is not malignant. -/
def onlyOccupational : Absence := { witness with malignantDisease := false }

theorem not_employer_onlyMalignant : ¬ fromEmployer.scope onlyMalignant :=
  fun h => h.2.elim Bool.noConfusion Bool.noConfusion

theorem not_fund_onlyOccupational : ¬ fromFund.scope onlyOccupational :=
  fun h => h.elim Bool.noConfusion fun h => Bool.noConfusion h.1

/-- The employee is on sick leave for treatment of an occupational cancer. Čl. 48 st. 1 charges the compensation to the Fund, because the disease is malignant and under treatment; čl. 49 charges it to the employer's own funds, because it is occupational. -/
theorem conflict : GenuineConflict fromFund fromEmployer :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := onlyMalignant) (Or.inr ⟨rfl, rfl⟩) not_employer_onlyMalignant)
    (not_moreSpecific_of (t := onlyOccupational) ⟨rfl, Or.inr rfl⟩ not_fund_onlyOccupational)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 48 st. 1 dated by the amendment that added tač. e), as if it were an act of its own. 14/24 was adopted on 14 March 2024; its day of entry into force is not in the corpus, and only the year matters. -/
def fromFundAsLaterAct : Norm Absence Payer :=
  { fromFund with source := { src "čl. 48 st. 1" with act := "Zakon o izmjenama i dopunama Zakona o zdravstvenom osiguranju (14/24)" }, enacted := 20241231 }

/-- Čl. 49 dated by the latest amendment before the consolidated text (1 January 2020, čl. 102). -/
def fromEmployerDated : Norm Absence Payer := { fromEmployer with enacted := 20200101 }

/-- Control: if the amendment could be dated apart from the rest of the act, the later rule would prevail and the Fund would pay. -/
theorem settled_if_dated_apart : Settled fromFundAsLaterAct fromEmployerDated := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact not_fund_onlyOccupational (h.2.2.1 onlyOccupational ⟨rfl, Or.inr rfl⟩)
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- Control: if čl. 38 and 49 took every occupational case out of čl. 48, nothing would collide. -/
theorem no_collision_if_occupational_regime_closed (s : Absence) :
    ¬ Collide { fromFund with exceptions := [{ source := src "čl. 49", holds := fromEmployer.scope }] } fromEmployer s :=
  fun h => h.1.2 _ (List.mem_singleton.mpr rfl) h.2.1.1

end BihLaw.Findings.Bih4081
