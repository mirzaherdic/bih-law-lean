import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0331: secondary school completed in Serbia: the certificate goes to the competent institution for evaluation (Okvirni zakon o visokom obrazovanju čl. 8 st. 1, čl. 7 st. 1) vs no recognition procedure is conducted (RS Zakon o visokom obrazovanju čl. 8 st. 4)

Formalized in MH-562.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), part II, section
'1. Pristup visokom obrazovanju':
* čl. 7 st. 1: 'Pristup visokom obrazovanju imaju svi oni koji su završili četverogodišnju srednju školu u Bosni i
  Hercegovini.'
* čl. 8 st. 1: 'Učenici koji su srednju školu završili u inozemstvu dokaz o završenoj školi, svjedočanstvo ili
  diplomu, podnose na ocjenu nadležnoj instituciji koja uzima u obzir kriterije i procedure za priznavanje stranih
  kvalifikacija, ustanovljene u skladu s principima Konvencije o priznavanju kvalifikacija u visokom obrazovanju u
  evropskoj regiji.' st. 2: 'Priznat će se, u pravilu, svjedočanstvo ili diploma koji pokazuju nivo obrazovanja koji se
  suštinski ne razlikuje od obrazovanja u Bosni i Hercegovini …'.
Text: 59/07 with 59/09 applied by hand (59/09 changed only čl. 6 and čl. 61).

Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24), čl. 8:
* st. 1: 'Pristup visokom obrazovanju imaju sva lica koja su završila četvorogodišnju srednju školu u Republici i BiH,
  kao i lica koja su završila odgovarajuću školu u inostranstvu.'
* st. 3: 'Za lice koje je školu završilo u inostranstvu nadležni organ sprovodi postupak priznavanja javne isprave o
  stečenom nivou obrazovanja.'
* st. 4: 'Izuzetno od stava 3. ovog člana, za lice koje je završilo srednju školu u Republici Srbiji ne sprovodi se
  postupak priznavanja isprave o stečenom nivou obrazovanja.'
107/24 did not change čl. 8.

Modelling choices.
* Situation: a person applying for access to higher education in Republika Srpska: where she finished secondary
  school (`Country`).
* Conduct: whether her secondary-school certificate goes through the competent institution's evaluation (recognition)
  before she is admitted (`Bool`).
* Reading of the framework: čl. 8 st. 1 is worded as the pupil's duty to submit the certificate for evaluation, read
  in its section on access with čl. 7 st. 1 (access for those who finished school in BiH) and st. 2 (recognition as a
  rule where the level is not substantially different): a person who finished secondary school abroad reaches higher
  education through that evaluation. So the framework requires the evaluation for every school abroad, and names no
  country excepted.
* Reading of RS čl. 8 st. 4: 'ne sprovodi se postupak priznavanja' is read at least as an exception from the duty of
  st. 3 that allows admission without recognition (a permission); the stronger reading, a prohibition of the
  procedure, makes the collision only sharper. 'ocjena' of the framework and 'postupak priznavanja' of the RS law are
  read as the same evaluation: the framework's evaluation applies the 'kriterije i procedure za priznavanje stranih
  kvalifikacija'.
* Not modelled: the Sporazum o uzajamnom priznavanju dokumenata u obrazovanju (Službeni glasnik Republike Srpske
  79/05), cited in RS čl. 68 st. 4 and not in corpus. Whether automatic recognition by such an agreement counts as the
  framework's evaluation, and whether the entity could conclude it, are not decided here.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the entities in higher education at all is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0331

/-- Where the applicant finished her secondary school. -/
inductive Country where
  | bih
  | serbia
  | otherForeign
  deriving Repr, DecidableEq

/-- A person applying for access to higher education in Republika Srpska. -/
structure Applicant where
  /-- Where she finished secondary school. -/
  school : Country
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24",
    article := article }

/-- Framework čl. 8 st. 1 (read with čl. 7 st. 1 and čl. 8 st. 2): 'Učenici koji su srednju školu završili u
inozemstvu … podnose na ocjenu nadležnoj instituciji …'.

Conditions encoded: secondary school finished outside BiH. Compliant: the certificate is evaluated. -/
def frameworkEvaluation : Norm Applicant Bool :=
  (fixes (frameworkSource "čl. 8 st. 1") (fun s => s.school ≠ .bih) true).toNorm

/-- RS čl. 8 st. 4 (read with st. 1 and st. 3): 'za lice koje je završilo srednju školu u Republici Srbiji ne sprovodi
se postupak priznavanja isprave o stečenom nivou obrazovanja.'

Conditions encoded: secondary school finished in Serbia. Allowed: admission without the recognition procedure. -/
def rsNoRecognition : Norm Applicant Bool :=
  ({ source := rsSource "čl. 8 st. 4"
     applies := fun s => s.school = .serbia
     allows := fun _ c => c = false } : Permission Applicant Bool).toNorm

/-- Witness: an applicant with the certificate of a four-year gymnasium in Novi Sad applies to enrol at the University
of East Sarajevo. -/
def witness : Applicant := { school := .serbia }

/-- The witness in words: she finished secondary school abroad, so framework čl. 8 st. 1 requires her certificate to
be evaluated by the competent institution under the recognition criteria; she finished it in Serbia, so RS čl. 8
st. 4 allows her admission with no recognition procedure. Admission without evaluation is allowed by one and unlawful
under the other. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkEvaluation rsNoRecognition :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (show Country.serbia ≠ Country.bih by decide), Norm.applies_of_no_exceptions rfl rfl,
    ⟨false, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for a school in another foreign country RS čl. 8 st. 4 does not apply (st. 3 requires recognition, as
the framework does): no collision. -/
theorem no_collision_other_foreign :
    ¬ Collide frameworkEvaluation rsNoRecognition { school := .otherForeign } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  cases h

/-- Control: for a school in BiH neither norm governs. -/
theorem no_collision_bih : ¬ Collide frameworkEvaluation rsNoRecognition { school := .bih } := by
  intro ⟨⟨h, _⟩, _⟩
  exact h rfl

end BihLaw.Findings.Bih0331
