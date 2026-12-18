import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0331, cross-check (MH-572)

Second formalization, written without reading `BihLaw.Findings.Bih0331` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07,
59/09), section "Pristup visokom obrazovanju":

* čl. 7 st. 1: "Pristup visokom obrazovanju imaju svi oni koji su završili četverogodišnju srednju školu u
  Bosni i Hercegovini."
* čl. 8 st. 1: "Učenici koji su srednju školu završili u inozemstvu dokaz o završenoj školi, svjedočanstvo
  ili diplomu, podnose na ocjenu nadležnoj instituciji koja uzima u obzir kriterije i procedure za
  priznavanje stranih kvalifikacija, ustanovljene u skladu s principima Konvencije o priznavanju kvalifikacija
  u visokom obrazovanju u evropskoj regiji."
* čl. 8 st. 2: "Priznat će se, u pravilu, svjedočanstvo ili diploma koji pokazuju nivo obrazovanja koji se
  suštinski ne razlikuje od obrazovanja u Bosni i Hercegovini …".
* čl. 63 st. 1 binds RS laws in the field to harmonize; čl. 65 st. 1 excludes theological institutions.

*Reading.* Access under čl. 7 st. 1 rests on a secondary school completed in BiH; for one completed abroad
čl. 8 st. 1 requires the certificate to be submitted to a competent institution for evaluation (recognition).
So a person who finished secondary school abroad enters higher education in BiH only with a certificate that
went through that evaluation: the duty is written as "admitted → evaluated". Serbia is abroad ('u
inozemstvu') for BiH. The criteria of čl. 8 st. 2 make recognition likely for a Serbian certificate, but
they do not dispense with the evaluation.

**RS law.** Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24):

* čl. 8 st. 1: "Pristup visokom obrazovanju imaju sva lica koja su završila četvorogodišnju srednju školu u
  Republici i BiH, kao i lica koja su završila odgovarajuću školu u inostranstvu."
* čl. 8 st. 3: "Za lice koje je školu završilo u inostranstvu nadležni organ sprovodi postupak priznavanja
  javne isprave o stečenom nivou obrazovanja."
* čl. 8 st. 4: "Izuzetno od stava 3. ovog člana, za lice koje je završilo srednju školu u Republici Srbiji
  ne sprovodi se postupak priznavanja isprave o stečenom nivou obrazovanja."
* čl. 150 st. 1 excludes theological institutions.

*Reading.* St. 1 gives access to a person who finished an appropriate school abroad; st. 4 takes the person
who finished secondary school in Serbia out of the recognition procedure of st. 3. Together: such a person is
admitted without any recognition (evaluation) of the certificate, a permission. The "postupak priznavanja
javne isprave o stečenom nivou obrazovanja" of the RS law and the "ocjena … za priznavanje stranih
kvalifikacija" of the Okvirni zakon are read as the same procedure: the recognition of a foreign secondary
certificate for access to higher education.

**Conduct.** Whether the person is admitted to a study programme, and whether the certificate was evaluated
(recognized) before.
-/

namespace BihLaw.Findings.Bih0331CrossCheck

open BihLaw

inductive SchoolCountry where
  | bih
  | serbia
  | otherForeign
  deriving Repr, DecidableEq

/-- A person seeking access to (enrolment in) higher education at an institution in BiH. -/
structure Situation where
  /-- the institution is a higher-education institution in BiH -/
  higherEducationInstitution : Bool
  /-- an institution under the RS law -/
  inRS : Bool
  /-- a theological faculty, school or academy (Okvirni zakon čl. 65, RS čl. 150) -/
  theological : Bool
  /-- the person seeks access to higher education -/
  seeksAccess : Bool
  /-- where the person finished secondary school -/
  schoolCountry : SchoolCountry
  /-- the secondary school was a four-year (or otherwise appropriate) school -/
  appropriateSchool : Bool
  deriving Repr, DecidableEq

structure Conduct where
  admitted : Bool
  certificateEvaluated : Bool
  deriving Repr, DecidableEq

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvoRS (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

def stateTheological : Exception Situation :=
  { source := ozvo "čl. 65 st. 1", holds := fun s => s.theological = true }

def rsTheological : Exception Situation :=
  { source := zvoRS "čl. 150 st. 1", holds := fun s => s.theological = true }

/-- Abroad: not BiH. -/
def SchoolCountry.abroad : SchoolCountry → Bool
  | .bih => false
  | _ => true

/-- Okvirni zakon čl. 8 st. 1 (with čl. 7 st. 1): "Učenici koji su srednju školu završili u inozemstvu
dokaz o završenoj školi … podnose na ocjenu nadležnoj instituciji …". Conditions: a person who finished
secondary school abroad seeking access to higher education at a BiH institution. Compliance: admitted only
with the certificate evaluated. Exception: čl. 65 st. 1. -/
def stateEvaluation : Norm Situation Conduct :=
  { source := ozvo "čl. 8 st. 1; čl. 7 st. 1",
    scope := fun s => s.higherEducationInstitution = true ∧ s.seeksAccess = true ∧
      s.schoolCountry.abroad = true,
    exceptions := [stateTheological],
    deontic := .duty fun _ c => c.admitted = true → c.certificateEvaluated = true }

/-- RS čl. 8 st. 1 and 4: access for "lica koja su završila odgovarajuću školu u inostranstvu", and "za lice
koje je završilo srednju školu u Republici Srbiji ne sprovodi se postupak priznavanja isprave". Conditions:
an RS institution, a person seeking access who finished an appropriate secondary school in Serbia. Allowed:
admission without recognition. Exception: čl. 150 st. 1. -/
def rsNoRecognition : Norm Situation Conduct :=
  { source := zvoRS "čl. 8 st. 1, 4",
    scope := fun s => s.inRS = true ∧ s.higherEducationInstitution = true ∧ s.seeksAccess = true ∧
      s.schoolCountry = .serbia ∧ s.appropriateSchool = true,
    exceptions := [rsTheological],
    deontic := .permission fun _ c => c.admitted = true ∧ c.certificateEvaluated = false }

/-- A person who finished a four-year secondary school in Serbia and applies to a faculty of an RS
university. -/
def witness : Situation :=
  { higherEducationInstitution := true, inRS := true, theological := false, seeksAccess := true,
    schoolCountry := .serbia, appropriateSchool := true }

theorem state_applies : stateEvaluation.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [stateEvaluation, List.mem_singleton] at he
  subst he
  simp [stateTheological, witness]

theorem rs_applies : rsNoRecognition.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [rsNoRecognition, List.mem_singleton] at he
  subst he
  simp [rsTheological, witness]

/-- Admission without evaluation: allowed by RS čl. 8 st. 4, unlawful under Okvirni zakon čl. 8 st. 1. -/
theorem clash : Deontic.Clash rsNoRecognition.deontic stateEvaluation.deontic witness :=
  ⟨⟨true, false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion (h rfl)⟩

theorem unsettled : ¬ Settled rsNoRecognition stateEvaluation ∧ ¬ Settled stateEvaluation rsNoRecognition :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a person with a four-year secondary school certificate from Serbia applying to an RS
university. RS čl. 8 st. 1 and 4 admit the person without any recognition procedure; Okvirni zakon čl. 8
st. 1 requires the certificate to be submitted for evaluation. Different legal orders, neither yielding (the
'Izuzetno od stava 3.' of RS čl. 8 st. 4 is an exception within the RS law only): genuine. -/
theorem conflict : GenuineConflict rsNoRecognition stateEvaluation :=
  ⟨witness, ⟨rs_applies, state_applies, clash⟩, unsettled⟩

/-- Control: for a school finished elsewhere abroad the RS law itself requires recognition (st. 3), and the
RS permission does not reach it. -/
theorem rs_not_other_foreign :
    ¬ rsNoRecognition.scope { witness with schoolCountry := .otherForeign } := by
  intro ⟨_, _, _, h, _⟩
  cases h

end BihLaw.Findings.Bih0331CrossCheck
