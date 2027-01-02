import BihLaw.Defeasible

/-!
# BIH-0874, cross-check (MH-3694)

Written from the claim and the articles' text alone, before the first module was opened; what was added
after the comparison is marked.
Who adopts the teaching plans and programmes: the senate (framework law) or the councils of the units (canton).
Framework čl. 63 st. 1 binds the cantonal laws to the framework law.
-/

namespace BihLaw.Findings.Bih0874CrossCheck

open BihLaw

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def kanton10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o visokom obrazovanju"
    gazette := "Narodne novine Hercegbosanske županije 9/09", article }

/-- čl. 65: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def theologicalExcluded {S : Type} (theological : S → Prop) : Exception S :=
  { source := okvirni "čl. 65 st. 1", holds := theological }

/-- Canton čl. 163: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke akademije.'
Missed in the blind version and added after the comparison; the witness is no such institution. -/
def cantonTheological {S : Type} (theological : S → Prop) : Exception S :=
  { source := kanton10 "čl. 163", holds := theological }

/-- The adoption of a teaching plan or programme. -/
structure Adoption where
  /-- a theological faculty, college or academy (framework law čl. 65) -/
  theological : Bool
  /-- the law of Kanton 10 governs the institution: čl. 1 'na području Hercegbosanske županije', čl. 2 st. 1, and no
  founders' agreement under čl. 15 st. 5 or 157 st. 6 chooses another law -/
  underCantonalLaw : Bool
  /-- a study of one of the three cycles ('dodiplomskog, postdiplomskog i doktorskog studija'; 'svih ciklusa') -/
  ofACycle : Bool
  /-- carried out by an organisational unit with a scientific-teaching or art-teaching council (canton čl. 141 st. 1, 69) -/
  unitWithCouncil : Bool
  /-- the 'integralni nastavni plan i program' of the whole institution, whose adopter the canton does not name (čl. 70 st. 2
  tač. a); added after the comparison -/
  integralPlan : Bool
  /-- adopted at the founding of the institution (canton čl. 22 st. 2 tač. d); added after the comparison -/
  atFounding : Bool

/-- The body whose act the plan is. -/
inductive Body where
  | senate
  | unitCouncil
  | other
  deriving DecidableEq

/-- One plan is adopted ('donosi') by the act of one body; others may propose it or consent to it. -/
structure Procedure where
  adoptedBy : Body
  senateConsents : Bool
  ministryConsents : Bool

/-- Framework čl. 16 st. 2: 'Senat visokoškolske ustanove odlučuje o svim akademskim pitanjima, a posebno: … – donosi
nastavne planove i nastavne programe dodiplomskog, postdiplomskog i doktorskog studija'. St. 3: it decides 'na prijedlog
stručnih tijela organizacionih jedinica', so the units' bodies propose. -/
def senateAdopts : Norm Adoption Procedure where
  source := okvirni "čl. 16 st. 2"
  scope s := s.ofACycle = true
  exceptions := [theologicalExcluded fun s => s.theological = true]
  deontic := .duty fun _ c => c.adoptedBy = .senate

/-- Canton čl. 22 st. 2 tač. d: at the founding the 'povjerenstvo matičara' adopts the plan. Missed in the blind version and
added after the comparison. -/
def foundingPlan : Exception Adoption :=
  { source := kanton10 "čl. 22 st. 2 tač. d", holds := fun s => s.atFounding = true }

/-- Canton čl. 141 st. 1: 'Nastavne planove i nastavne programe svih ciklusa donose znanstveno-nastavna (fakultetska)
vijeća, odnosno umjetničko-nastavna vijeća ustrojbenih jedinica na koje suglasnost daje senat i nadležno ministarstvo.'
Čl. 62 st. 1 tač. e: the senate 'daje suglasnost na nastavne planove i nastavne programe'. -/
def councilAdopts : Norm Adoption Procedure where
  source := kanton10 "čl. 141 st. 1"
  scope s := s.underCantonalLaw = true ∧ s.ofACycle = true ∧ s.unitWithCouncil = true ∧ s.integralPlan = false
  exceptions := [cantonTheological fun s => s.theological = true, foundingPlan]
  deontic := .duty fun _ c => c.adoptedBy = .unitCouncil ∧ c.senateConsents = true ∧ c.ministryConsents = true

/-- A plan of a first-cycle study at a faculty of a university under the cantonal law. -/
def witness : Adoption :=
  { theological := false, underCantonalLaw := true, ofACycle := true, unitWithCouncil := true
    integralPlan := false, atFounding := false }

theorem left_applies : senateAdopts.applies witness := by
  refine ⟨by simp [senateAdopts, witness], ?_⟩
  simp [senateAdopts, theologicalExcluded, witness]

theorem right_applies : councilAdopts.applies witness := by
  refine ⟨by simp [councilAdopts, witness], ?_⟩
  simp [councilAdopts, cantonTheological, foundingPlan, witness]

/-- The witness: the plan of a first-cycle study at a non-theological faculty of a university under the cantonal law.
Framework čl. 16 st. 2 makes it the senate's act, canton čl. 141 st. 1 the act of the faculty's council. Different legal
orders, no clause giving way. -/
theorem conflict : GenuineConflict senateAdopts councilAdopts := by
  refine ⟨witness, ⟨left_applies, right_applies, ?_⟩, ?_⟩
  · rintro c ⟨h, h', _⟩
    have h1 : c.adoptedBy = .senate := h
    rw [h1] at h'
    cases h'
  · exact unsettled_of_order_ne (by simp [senateAdopts, councilAdopts, okvirni, kanton10])
      (fun h => h) (fun h => h)

/-- The framework norm if the senate's consent were enough for its 'donosi'. -/
def senateDecidesInAnyForm : Norm Adoption Procedure :=
  { senateAdopts with deontic := .duty fun _ c => c.adoptedBy = .senate ∨ c.senateConsents = true }

/-- Control for the reading not taken: then a plan the council adopts with the senate's and the Ministry's consent keeps
both. Against it: both laws use 'donosi' and the consent or opinion of another body as different things (framework
čl. 12 st. 2, 16 st. 2; canton čl. 62 st. 1 tač. b, d against e), and framework čl. 16 st. 3 has the units propose. -/
theorem no_collision_if_consent_suffices (s : Adoption) : ¬ Collide senateDecidesInAnyForm councilAdopts s := by
  rintro ⟨_, _, h⟩
  exact h ⟨.unitCouncil, true, true⟩ ⟨Or.inr rfl, rfl, rfl, rfl⟩

end BihLaw.Findings.Bih0874CrossCheck
