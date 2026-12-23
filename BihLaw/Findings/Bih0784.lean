import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0784: Leaving religious education during the school year: pupils attend religious classes only if they accord with their or their parents' convictions (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 9 st. 2) vs in Županija Zapadnohercegovačka a chosen religious education is a compulsory subject until the end of primary school, a change or withdrawal only on a request at the start of the school year (Zakon o odgoju i obrazovanju u osnovnoj školi čl. 11 st. 2)

Formalized in MH-798. The cantonal act is read in 20/17 with 11/24 applied (corpus `meta.json`).

Okvirni zakon čl. 9 st. 2: 'Imajući na umu različitost ubjeđenja/vjerovanja u BiH, učenici će pohađati časove vjeronauke
samo ako su u skladu s njihovim ubjeđenjem ili ubjeđenjima njihovih roditelja.' st. 4: 'Učenici koji ne žele pohađati
vjeronauku neće ni na koji način biti dovedeni u nepovoljan položaj u odnosu na druge učenike.'

Zakon o odgoju i obrazovanju u osnovnoj školi čl. 11 st. 1: at enrolment the parent 'pismeno se izjašnjava o pohađanju
nastave vjeronauka te bira neku od vrsta vjeronauka koje postoje u BiH'. st. 2: 'Za učenika čiji roditelj/skrbnik
izabere određeni vjeronauk nastava vjeronauka postaje obvezan predmet do kraja osnovnoškolskog obrazovanja, osim ako
roditelj/skrbnik na početku školske godine ne zatraži prekid pohađanja nastave vjeronauka ili promjenu vrste
vjeronauka.' čl. 30 st. 1: the school year begins on 1 September. čl. 47 st. 3 tač. a: pupils must attend the compulsory
part of the programme.

Modelling choices (as in BIH-0555, whose cantonal provision has nearly the same words).
* Situation: a pupil of a primary school of the canton on a day in the course of a school year. Conduct: whether the
  pupil attends the classes of the chosen religious education for the rest of that year (`Bool`).
* The conviction is an `OpenTerm` the pupil and the parents determine. The hypothesis is that in the witness the classes
  accord neither with the pupil's nor with the parents' conviction, so the article's 'ili' does not matter.
* The framework norm is read as a permission not to attend classes that do not accord with those convictions; st. 4
  confirms it. The literal 'samo ako' could be a duty not to attend; that stronger reading collides in the same witness,
  so the weaker one is used.
* The cantonal norm is a duty to attend. 'osim ako … ne zatraži' has a pleonastic 'ne': the exception is a request made
  at the start of the school year. A request in the course of the year is not one.
* A milder reading, that čl. 11 st. 2 only fixes when a withdrawal takes effect, does not remove the collision: until
  then the pupil must attend classes the framework lets the pupil leave.
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0784

/-- A pupil of a primary school of Županija Zapadnohercegovačka on a day in the course of a school year. -/
structure Pupil where
  /-- The pupil has not yet completed primary education ('do kraja osnovnoškolskog obrazovanja'). -/
  inPrimary : Bool
  /-- The parents chose a religious education (ŽZH čl. 11 st. 1, 2). -/
  parentsChose : Bool
  /-- At the start of the current school year the parents asked for the pupil to stop attending religious education or
  for another kind of it (ŽZH čl. 11 st. 2). -/
  requestedAtYearStart : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj školi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24",
    article := article }

/-- Framework čl. 9 st. 2: 'u skladu s njihovim ubjeđenjem ili ubjeđenjima njihovih roditelja'. -/
def accords : OpenTerm Pupil :=
  { term := "u skladu s njihovim ubjeđenjem ili ubjeđenjima njihovih roditelja"
    source := frameworkSource "čl. 9 st. 2"
    decidedBy := "the pupil and the parents, by their declaration to the school"
    why := "a matter of conviction and conscience; the law gives no criteria and the school cannot verify it" }

/-- Framework čl. 9 st. 2 (with st. 4): 'učenici će pohađati časove vjeronauke samo ako su u skladu s njihovim
ubjeđenjem ili ubjeđenjima njihovih roditelja.'

Conditions encoded: the classes accord with neither the pupil's nor the parents' conviction. Allowed: not attending. -/
def frameworkConviction : Norm Pupil Bool :=
  ({ source := frameworkSource "čl. 9 st. 2"
     applies := fun p => ¬ accords.Holds p
     allows := fun _ attends => attends = false } : Permission Pupil Bool).toNorm

/-- ŽZH čl. 11 st. 2: '… osim ako roditelj/skrbnik na početku školske godine ne zatraži prekid pohađanja nastave
vjeronauka ili promjenu vrste vjeronauka.' -/
def requestAtYearStart : Exception Pupil :=
  { source := zzhSource "čl. 11 st. 2"
    holds := fun p => p.requestedAtYearStart = true }

/-- ŽZH čl. 11 st. 2: 'Za učenika čiji roditelj/skrbnik izabere određeni vjeronauk nastava vjeronauka postaje obvezan
predmet do kraja osnovnoškolskog obrazovanja'.

Conditions encoded: the parents chose a religious education; the pupil is still in primary education. Exception: a
request at the start of the current school year. Compliant: the pupil attends. -/
def zzhCompulsory : Norm Pupil Bool :=
  { source := zzhSource "čl. 11 st. 2"
    scope := fun p => p.parentsChose = true ∧ p.inPrimary = true
    exceptions := [requestAtYearStart]
    deontic := .duty fun _ attends => attends = true }

/-- Witness: the parents chose Catholic religious education when their child enrolled. In November of the third grade
they and the child tell the school that the classes no longer accord with their convictions and ask that the child stop;
they made no request at the start of the school year. -/
def witness : Pupil := { inPrimary := true, parentsChose := true, requestedAtYearStart := false }

theorem zzh_applies : zzhCompulsory.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [zzhCompulsory, List.mem_singleton] at he
  subst he
  simp [requestAtYearStart, witness]

/-- In the witness both norms govern, once the pupil and the parents have declared that the classes accord with neither's
conviction (`h`). The framework law lets the pupil stop attending; under the cantonal law the subject stays compulsory,
as no request was made at the start of the year. The permission allows what the duty forbids. Different legal orders and
no deferring clause: genuine. -/
theorem conflict (h : ¬ accords.Holds witness) : GenuineConflict frameworkConviction zzhCompulsory :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl h, zzh_applies, ⟨false, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: after a request at the start of the school year the cantonal duty does not govern. -/
theorem no_collision_at_year_start (p : Pupil) (hp : p.requestedAtYearStart = true) :
    ¬ Collide frameworkConviction zzhCompulsory p :=
  not_collide_of_defeated_right ⟨requestAtYearStart, List.mem_singleton.mpr rfl, hp⟩

/-- Control: where the classes accord with a conviction of čl. 9 st. 2, the framework permission does not govern. -/
theorem no_collision_if_accords (p : Pupil) (h : accords.Holds p) :
    ¬ Collide frameworkConviction zzhCompulsory p := by
  intro ⟨⟨hn, _⟩, _⟩
  exact hn h

end BihLaw.Findings.Bih0784
