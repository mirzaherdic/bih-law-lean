import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0863: Leaving religious education during the school year: pupils attend religious classes only if they accord with their or their parents' convictions (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 9 st. 2) vs in Kanton 10 a chosen religious education is a compulsory subject until the end of primary school unless the parent asks at the start of the school year to stop (Zakon o osnovnom školstvu čl. 26 st. 4)

Formalized in MH-3027. The cantonal act is read in 12/04 with 12/08 applied (corpus `meta.json`).

Okvirni zakon čl. 9 st. 2: 'Imajući na umu različitost ubjeđenja/vjerovanja u BiH, učenici će pohađati časove vjeronauke
samo ako su u skladu s njihovim ubjeđenjem ili ubjeđenjima njihovih roditelja.' st. 4: 'Učenici koji ne žele pohađati
vjeronauku neće ni na koji način biti dovedeni u nepovoljan položaj u odnosu na druge učenike.'

Zakon o osnovnom školstvu čl. 26 st. 2: 'Učenici pohađaju nastavu vjeronauka u skladu sa svojim vjerskim uvjerenjem i
vjerskim uvjerenjem svojih roditelja ili skrbnika. Pri upisu učenika u osnovnu školu, roditelji ili skrbnici mogu svoje
dijete izuzeti od pohađanja vjeronauka, poštujući načelo slobode savjesti i vjere.' st. 4: 'Za učenike čiji su roditelji,
odnosno staratelji izabrali vjeronauk, nastava tog vjeronauka postaje obvezan predmet do kraja osnovnog. obrazovanja,
osim ako roditelj ili staratelj na početku školske godine zatraži prestanak pohađanja nastave vjeronauka.' čl. 21 st. 5:
'Izborni predmeti obvezni su za sve učenike koji se za njih opredijele.' čl. 42 st. 1: the parents see that the child
attends regularly.

Modelling choices (as in BIH-0555 and BIH-0784, whose cantonal provisions have nearly the same words as st. 4).
* Situation: a pupil of a primary school of the canton on a day in the course of a school year. Conduct: whether the
  pupil attends the classes of the chosen religious education for the rest of that year (`Bool`).
* The conviction is an `OpenTerm` the pupil and the parents determine. The hypothesis is that the classes accord neither
  with the pupil's nor with the parents' conviction, so the article's 'ili' does not matter.
* The framework norm is read as a permission not to attend classes that do not accord with those convictions; st. 4
  confirms it. The literal 'samo ako' could be a duty not to attend; that stronger reading collides in the same witness.
* The cantonal norm is a duty to attend, with the request at the start of a school year as its exception.
* **The first sentence of čl. 26 st. 2**, which the twins' laws do not have, restates the framework's principle. It is not
  taken as a second way out: st. 4 names one way out and its time, and if a changed conviction ended the duty on any day
  the words 'na početku školske godine' would say nothing. That is an inference from the article, not a clause. On the
  other reading the cantonal law agrees with the framework (`no_conflict_if_principle_governs`).
* That st. 4 only fixes when a withdrawal takes effect does not remove the collision: until then the pupil must attend.
* Binding force: framework čl. 1 st. 16 ('obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom')
  and čl. 59 st. 3. Whether the State could bind the cantons in education is a constitutional question this module does
  not decide; no clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0863

/-- A pupil of a primary school of Kanton 10 on a day in the course of a school year. -/
structure Pupil where
  /-- The pupil has not yet completed primary education ('do kraja osnovnog. obrazovanja'). -/
  inPrimary : Bool
  /-- The parents or guardians chose a religious education (čl. 26 st. 4). -/
  parentsChose : Bool
  /-- At the start of the current school year the parents asked that the pupil stop attending it (čl. 26 st. 4). -/
  requestedAtYearStart : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def k10Source (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08",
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

/-- Kanton 10 čl. 26 st. 4: 'osim ako roditelj ili staratelj na početku školske godine zatraži prestanak pohađanja
nastave vjeronauka.' -/
def requestAtYearStart : Exception Pupil :=
  { source := k10Source "čl. 26 st. 4"
    holds := fun p => p.requestedAtYearStart = true }

/-- Kanton 10 čl. 26 st. 4: 'Za učenike čiji su roditelji, odnosno staratelji izabrali vjeronauk, nastava tog vjeronauka
postaje obvezan predmet do kraja osnovnog. obrazovanja'.

Conditions encoded: the parents chose a religious education; the pupil is still in primary education. Exception: a
request at the start of the current school year. Compliant: the pupil attends. -/
def k10Compulsory : Norm Pupil Bool :=
  { source := k10Source "čl. 26 st. 4"
    scope := fun p => p.parentsChose = true ∧ p.inPrimary = true
    exceptions := [requestAtYearStart]
    deontic := .duty fun _ attends => attends = true }

/-- The reading not taken: čl. 26 st. 2, first sentence, as an exception of st. 4 on any day of the year. -/
def principle : Exception Pupil :=
  { source := k10Source "čl. 26 st. 2"
    holds := fun p => ¬ accords.Holds p }

/-- st. 4 with the first sentence of st. 2 as a second exception. -/
def k10WithPrinciple : Norm Pupil Bool :=
  { k10Compulsory with exceptions := [requestAtYearStart, principle] }

/-- Witness: the parents in Drvar chose religious education when their child enrolled. In November of the third grade
they and the child tell the school that the classes no longer accord with their convictions and ask that the child stop;
they made no request at the start of the school year. -/
def witness : Pupil := { inPrimary := true, parentsChose := true, requestedAtYearStart := false }

theorem k10_applies : k10Compulsory.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [k10Compulsory, List.mem_singleton] at he
  subst he
  simp [requestAtYearStart, witness]

/-- In the witness both norms govern, once the pupil and the parents have declared that the classes accord with neither's
conviction (`h`). The framework law lets the pupil stop attending; under the cantonal law the subject stays compulsory,
as no request was made at the start of the year. Different legal orders and no deferring clause: genuine. -/
theorem conflict (h : ¬ accords.Holds witness) : GenuineConflict frameworkConviction k10Compulsory :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl h, k10_applies, ⟨false, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: on the reading that the principle of čl. 26 st. 2 lifts the duty of st. 4 on any day, nothing collides. -/
theorem no_conflict_if_principle_governs : ¬ GenuineConflict frameworkConviction k10WithPrinciple := by
  intro ⟨_, hg⟩
  exact not_collide_of_defeated_right (b := k10WithPrinciple)
    ⟨principle, List.mem_cons_of_mem _ (List.mem_singleton.mpr rfl), hg.1.1.1⟩ hg.1

/-- Control: after a request at the start of the school year the cantonal duty does not govern. -/
theorem no_collision_at_year_start (p : Pupil) (hp : p.requestedAtYearStart = true) :
    ¬ Collide frameworkConviction k10Compulsory p :=
  not_collide_of_defeated_right ⟨requestAtYearStart, List.mem_singleton.mpr rfl, hp⟩

/-- Control: where the classes accord with a conviction of čl. 9 st. 2, the framework permission does not govern. -/
theorem no_collision_if_accords (p : Pupil) (h : accords.Holds p) :
    ¬ Collide frameworkConviction k10Compulsory p := by
  intro ⟨⟨hn, _⟩, _⟩
  exact hn h

end BihLaw.Findings.Bih0863
