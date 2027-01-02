import BihLaw.Defects
import BihLaw.Findings.Bih4104

/-!
# BIH-4111 (rejected): review (recenzija) of a study programme outside the accreditation of an institution in Kanton Sarajevo: its steps are laid down (accreditation rulebook 48/23 čl. 22 st. 7), although review is carried out only within that accreditation (čl. 2 tač. d, čl. 22 st. 1)

Formalized in MH-3650. Act: Pravilnik o akreditaciji visokoškolskih ustanova i studijskih programa (Službene novine Kantona Sarajevo 48/23).

* čl. 2 tač. d: a review 'predstavlja instrument vanjskog vrednovanja studijskih programa koji se provodi samo za pojedinačne studijske programe u sklopu akreditacije visokoškolske ustanove, kao postupak koji
  prethodi posjeti Komisije stručnjaka'; čl. 22 st. 1 repeats it.
* čl. 22 st. 2: 'Proces recenzije u sklopu akreditacije visokoškolske ustanove … sastoji se iz sljedećih koraka', among them the request for accreditation and the appointment of the commission.
* čl. 22 st. 7: 'Proces recenzije koji nije u sklopu akreditacije visokoškolske ustanove ne obuhvata posjetu recenzenata i sastoji se iz sljedećih koraka': self-evaluation report, review by independent
  reviewers, plan for improvement. No request, no commission, no accreditation.
* čl. 16 st. 1: programmes are accredited as a cluster, singly, or singly within the accreditation of the institution 'sa ili bez instrumenta recenzije'. Čl. 20 st. 1 tač. f: the first two models include a visit.

**The reading taken.** 'Samo' says in which accreditation the instrument is used: that of a single programme within the accreditation of the institution, not a cluster and not a separate accreditation. St. 7 is
about a review that is part of no accreditation. Then st. 7 has its cases (`not_dead`) and 'samo' keeps its own (`samo_bars_cluster`).

**Why.** St. 2 and st. 7 are written as a pair, 'u sklopu' and 'koji nije u sklopu', with different steps: the act knows both processes. Read to the letter, 'samo' would leave the whole of st. 7 without a case
(`dead_if_literal`). This is an inference from the act's structure, not a clause.
-/

namespace BihLaw.Findings.Bih4111

open BihLaw

/-- The accreditation an assessment of a study programme is part of, if any (čl. 16 st. 1). -/
inductive Setting where
  | cluster
  | separateSingle
  | withinInstitution
  /-- No accreditation at all: the institution has its programme reviewed to improve it. -/
  | noAccreditation
  deriving DecidableEq

/-- An assessment of study programmes from outside. -/
structure Process where
  /-- Reviewers assess the self-evaluation report and write reports with recommendations (čl. 22 st. 2 tač. f, st. 7 tač. b). -/
  reviewReports : Bool
  /-- It is about a single programme ('pojedinačne studijske programe'). -/
  singleProgramme : Bool
  setting : Setting

/-- The steps of čl. 22 st. 7. -/
structure Steps where
  selfEvaluation : Bool
  independentReview : Bool
  improvementPlan : Bool
  visit : Bool

/-- What 'recenzija' is, on the reading taken: as part of an accreditation it is used only for a single programme within that of the institution. -/
def IsReview (p : Process) : Prop :=
  p.reviewReports = true ∧ (p.setting ≠ .noAccreditation → p.singleProgramme = true ∧ p.setting = .withinInstitution)

/-- Čl. 22 st. 7, quoted above. Conditions: a review, not within the accreditation of an institution. Compliant: its three steps and no visit. -/
def reviewOutside : Norm Process Steps :=
  { source := Bih4104.rulebookSource "čl. 22 st. 7"
    enacted := 20231117
    scope := fun p => IsReview p ∧ p.setting ≠ .withinInstitution
    deontic := .duty fun _ c => c.selfEvaluation = true ∧ c.independentReview = true ∧ c.improvementPlan = true ∧ c.visit = false }

/-- An institution has one programme reviewed by independent reviewers between two accreditations, to improve it. -/
def voluntary : Process := { reviewReports := true, singleProgramme := true, setting := .noAccreditation }

/-- St. 7 has a case. -/
theorem not_dead : ¬ DeadRule reviewOutside :=
  not_deadRule_of_scope (s := voluntary) ⟨⟨rfl, fun h => absurd rfl h⟩, fun h => Setting.noConfusion h⟩

/-- 'Samo' keeps its effect: in a cluster or a separate accreditation the instrument is not used. -/
theorem samo_bars_cluster {p : Process} (h : p.setting = .cluster ∨ p.setting = .separateSingle) : ¬ IsReview p := by
  intro hr
  cases h with
  | inl h => have := (hr.2 (by rw [h]; exact fun e => Setting.noConfusion e)).2; rw [h] at this; exact Setting.noConfusion this
  | inr h => have := (hr.2 (by rw [h]; exact fun e => Setting.noConfusion e)).2; rw [h] at this; exact Setting.noConfusion this

/-- So every case of st. 7 is a review that is part of no accreditation. -/
theorem outside_is_no_accreditation {p : Process} (h : reviewOutside.scope p) : p.setting = .noAccreditation :=
  Decidable.byContradiction fun hn => h.2 (h.1.2 hn).2

/-! ## The reading not taken -/

/-- The definition to the letter: whatever is not within the accreditation of the institution is no review. -/
def IsReviewLiteral (p : Process) : Prop :=
  p.reviewReports = true ∧ p.singleProgramme = true ∧ p.setting = .withinInstitution

def reviewOutsideLiteral : Norm Process Steps :=
  { reviewOutside with scope := fun p => IsReviewLiteral p ∧ p.setting ≠ .withinInstitution }

theorem dead_if_literal : DeadRule reviewOutsideLiteral := fun _ h => h.2 h.1.2.2

end BihLaw.Findings.Bih4111
