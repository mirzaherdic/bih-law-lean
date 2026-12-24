import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1039, cross-check (MH-1214)

Second formalization, written without reading `BihLaw.Findings.Bih1039` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1214 and the text in `corpus/`.

**Does the framework law reach non-formal courses?** Its čl. 21 st. 1 says 'obrazovanje i obuku odraslih' without
limiting it to formal education, čl. 2 tač. a) counts 'osposobljavanja i usavršavanja' and 'stručnu obuku … odraslih'
as secondary vocational education and training, and čl. 4 st. 3 adds 'druge aktivnosti koje obezbjeđuju
kontinuirano/cjeloživotno učenje'. The cantonal čl. 32 lists the same training (tač. а, б, г) as non-formal programmes.
A course that is not vocational (a hobby course) is left out of the framework norm's scope.

**Does the school's autonomy cover it?** Framework čl. 12 gives schools freedom to shape content 'u skladu sa … ovim
zakonom', so within čl. 21; čl. 9 st. 3 leaves even the school's own part of a curriculum to the minister's approval.

**Different documents?** No: the cantonal 'програм' fixes the teaching content, form, duration and conditions (čl. 25,
27), which is what the framework law's 'nastavni plan i program' fixes (čl. 8 st. 4).
-/

namespace BihLaw.Findings.Bih1039CrossCheck

open BihLaw

/-- An adult education course and the organiser that runs it. -/
structure Situation where
  /-- the organiser is a secondary vocational school (framework law čl. 2 tač. b) -/
  vocationalSchool : Bool
  /-- the organiser is in Bosansko-podrinjski kanton Goražde -/
  inCanton : Bool
  /-- the participants are adults -/
  adults : Bool
  /-- the course is vocational education or training (framework law čl. 2 tač. a) -/
  vocational : Bool
  /-- it is within the school's registered activities (framework law čl. 21 st. 1) -/
  registeredActivity : Bool
  /-- the competent education authorities consented to it (framework law čl. 21 st. 1) -/
  consent : Bool
  /-- it is non-formal education (cantonal law čl. 9, 32) -/
  nonFormal : Bool
  /-- it is quick training for urgent labour market needs (cantonal law, part seven) -/
  urgent : Bool
  deriving DecidableEq, Repr

/-- Who adopts the course's curriculum. -/
inductive Adopter where
  | organiser
  | minister
  deriving DecidableEq, Repr

def zoo (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Закон о образовању одраслих Босанско-подрињског кантона Горажде"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/15, 12/19, 7/26", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o srednjem stručnom obrazovanju i obuci u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 63/08", article }

/-- Cantonal čl. 56 st. 1 tač. б: for quick training the Ministry adopts the 'наставни план и програм'. -/
def urgentTraining : Exception Situation :=
  { source := zoo "čl. 56 st. 1 tač. б", holds := fun s => s.urgent = true }

/-- Cantonal čl. 25 st. 1 (as amended by 12/19): the programme is adopted by the Ministry "ако је ријеч о формалном
образовању, док програме неформалног образовања доноси организатор образовања одраслих који организује такав вид
образовања". Čl. 13 st. 1 tač. а: a secondary school is an organiser; it is not the only kind, so the scope asks for no
school. Čl. 32: non-formal programmes include 'оспособљавања', 'усавршавања' and 'рада у струци'. -/
def organiserAdopts : Norm Situation Adopter :=
  { source := zoo "čl. 25 st. 1"
    scope := fun s => s.inCanton = true ∧ s.adults = true ∧ s.nonFormal = true
    exceptions := [urgentTraining]
    deontic := .duty fun _ c => c = .organiser }

/-- Framework law čl. 21 st. 1: "Škole mogu organizirati obuku odraslih u okviru svojih registriranih djelatnosti, uz
saglasnost nadležnih obrazovnih vlasti. Nadležni ministar donosi nastavni plan i program za obrazovanje i obuku
odraslih." It binds the canton's schools: čl. 2 tač. d) and čl. 24 (cantonal laws to be aligned within six months). -/
def ministerAdopts : Norm Situation Adopter :=
  { source := okvirni "čl. 21 st. 1"
    scope := fun s => s.vocationalSchool = true ∧ s.adults = true ∧ s.vocational = true ∧
      s.registeredActivity = true ∧ s.consent = true
    deontic := .duty fun _ c => c = .minister }

/-- Wherever both govern, they collide. -/
theorem collide_everywhere (s : Situation) (ho : organiserAdopts.applies s) (hm : ministerAdopts.applies s) :
    GenuineConflictAt organiserAdopts ministerAdopts s :=
  ⟨⟨ho, hm, fun _ ⟨h₁, h₂⟩ => by cases h₁; cases h₂⟩,
    unsettled_of_order_ne (by simp [organiserAdopts, ministerAdopts, zoo, okvirni]) id id⟩

/-- A non-formal training course at a vocational school in Goražde. -/
def witness : Situation :=
  { vocationalSchool := true, inCanton := true, adults := true, vocational := true, registeredActivity := true
    consent := true, nonFormal := true, urgent := false }

/-- Witness: a secondary vocational school in Goražde runs, within its registered activities and with the authorities'
consent, a non-formal vocational training course for adults. The cantonal law has the school, as organiser, adopt the
programme; the framework law has the competent minister adopt it. Different legal orders, and neither law yields. -/
theorem conflict : GenuineConflict organiserAdopts ministerAdopts := by
  refine ⟨witness, collide_everywhere _ ⟨by simp [organiserAdopts, witness], ?_⟩
    (Norm.applies_of_no_exceptions rfl (by simp [ministerAdopts, witness]))⟩
  intro e he
  simp [organiserAdopts] at he
  subst he
  simp [urgentTraining, witness]

end BihLaw.Findings.Bih1039CrossCheck
