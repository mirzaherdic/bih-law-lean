import BihLaw.Defeasible

/-!
# BIH-1032, cross-check: when the professional examination may be passed (Goražde)

Second formalization, written from the claim and the articles only (MH-1212).
-/

namespace BihLaw.Findings.Bih1032CrossCheck

/-- Where the institution works. The state law binds every education authority and every registered
institution in BiH (čl. 3), the cantonal law the area of the canton (čl. 1 st. 1). -/
inductive Place where
  | bpkGorazde
  | elsewhereInBiH
  | abroad
  deriving DecidableEq

inductive Post where
  /-- 'odgajatelj' -/
  | educator
  /-- 'stručni saradnik' -/
  | professionalAssociate
  /-- 'saradnik' -/
  | associate
  | other
  deriving DecidableEq

structure Employee where
  place : Place
  post : Post
  /-- 'prvi put zasnivaju radni odnos u predškolskoj ustanovi' -/
  firstEmployment : Bool

/-- Passing the examination after so many completed months of 'neposredni odgojno-obrazovni rad'. -/
structure Exam where
  monthsWorked : Nat

/-- Cantonal law čl. 49 st. 1 (as 7/14 čl. 4 wrote it, in force 8. 5. 2014): 'Odgajatelji, stručni saradnici i
saradnici koji prvi put zasnivaju radni odnos u predškolskoj ustanovi, obvezni su nakon devet mjeseci, a prije isteka
druge godine neposrednog odgojno-obrazovnog rada, položiti stručni ispit.' The article sets the period in which the
examination is to be passed, so passing it in any part of that period is lawful under it: the permission. -/
def canton : Norm Employee Exam :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
        act := "Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde"
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 15/09, 7/14"
        article := "čl. 49 st. 1" }
    enacted := 20140508
    scope := fun s => s.place = .bpkGorazde ∧ s.post ≠ .other ∧ s.firstEmployment = true
    deontic := .permission fun _ c => 9 ≤ c.monthsWorked ∧ c.monthsWorked < 24 }

/-- State law čl. 31 st. 1: 'Odgajatelji, stručni saradnici i saradnici koji prvi put zasnivaju radni odnos u
predškolskoj ustanovi, obavezni su nakon jedne godine, a prije isteka druge godine neposrednog odgojno-obrazovnog
rada, položiti stručni ispit.' Both ends are read as ends of the period for passing: 'nakon jedne godine' asks for a
full year of direct work first. St. 2 leaves the authorities the regulation of the examination, not another period.
Čl. 3 binds the cantons' authorities and the institutions; čl. 51 had the cantons align their laws. -/
def state : Norm Employee Exam :=
  { source :=
      { jurisdiction := .state, rank := .law
        act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini"
        gazette := "Službeni glasnik BiH 88/07"
        article := "čl. 31 st. 1" }
    enacted := 20071121
    scope := fun s => s.place ≠ .abroad ∧ s.post ≠ .other ∧ s.firstEmployment = true
    deontic := .duty fun _ c => 12 ≤ c.monthsWorked ∧ c.monthsWorked < 24 }

/-- An educator in the canton, employed in a preschool institution for the first time, who passes the examination after ten
months: within the cantonal period, before the state one begins. -/
theorem conflict : GenuineConflict canton state :=
  ⟨⟨.bpkGorazde, .educator, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl⟩,
      ⟨10⟩, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_of_order_ne (by decide) id id⟩

/-- The limit of the conflict: as two obligations the articles can both be met, by passing in the second year. What
collides is only the leave to pass from the ninth to the twelfth month. -/
theorem both_met_in_second_year :
    ∃ c : Exam, (9 ≤ c.monthsWorked ∧ c.monthsWorked < 24) ∧ (12 ≤ c.monthsWorked ∧ c.monthsWorked < 24) :=
  ⟨⟨15⟩, by decide⟩

end BihLaw.Findings.Bih1032CrossCheck
