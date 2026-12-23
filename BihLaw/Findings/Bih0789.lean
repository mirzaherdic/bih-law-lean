import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0789: leaving religious education during the school year: only if it accords with the convictions (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 9 st. 2) vs a compulsory subject until the end of secondary education, withdrawal only at the start of a school year (Zapadnohercegovački kanton Zakon o odgoju i obrazovanju u srednjoj školi čl. 13 st. 2)

Formalized in MH-799. The secondary-school twin of BIH-0555, on the same readings.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 9 st. 2:
'Imajući na umu različitost ubjeđenja/vjerovanja u BiH, učenici će pohađati časove vjeronauke samo ako su u skladu s
njihovim ubjeđenjem ili ubjeđenjima njihovih roditelja.' st. 4: 'Učenici koji ne žele pohađati vjeronauku neće ni na
koji način biti dovedeni u nepovoljan položaj u odnosu na druge učenike.' čl. 1 st. 16 and čl. 59 st. 3 bind the
cantons.

Zakon o odgoju i obrazovanju u srednjoj školi (Narodne novine Županije Zapadnohercegovačke 20/17, 11/24; čl. 13 not
amended), čl. 13 st. 1: at enrolment the pupil or the parent declares in writing whether the pupil will attend religious
education and chooses its kind. st. 2: 'Za učenika koji izabere određeni vjeronauk nastava tog vjeronauka postaje obvezan
predmet do kraja srednjoškolskog obrazovanja, osim ako učenik, odnosno roditelj/ skrbnik na početku školske godine ne
zatraži prekid pohađanja nastave vjeronauka ili promjenu vrste vjeronauka.' čl. 39 st. 1: the school year begins on
1 September. čl. 55 st. 3 tač. a: the pupil must attend the compulsory part of the programme and what the pupil chose.

Modelling choices.
* Situation: a pupil of a secondary school of the canton on a day in the course of a school year.
* Conduct: whether the pupil attends the classes of the chosen religious education for the rest of the current school
  year (`Bool`).
* 'u skladu s njihovim ubjeđenjem ili ubjeđenjima njihovih roditelja' is an `OpenTerm`, determined by the pupil and the
  parents. The theorem takes as its hypothesis that in the witness the classes accord with neither's conviction, so the
  'ili' of the article (whose conviction counts) does not matter.
* Framework čl. 9 st. 2 with st. 4 is read as a permission not to attend. The literal 'će pohađati … samo ako' could be
  read as a duty not to attend, which collides in the same witness; the weaker reading is used.
* ŽZH čl. 13 st. 2 is a duty to attend, its 'osim ako … na početku školske godine … zatraži' an `Exception`: a request at
  the start of the current school year. A request in the course of the year is not one.
* The canton's vocational law (2/25) has no rule on religious education and sends what it does not regulate to this law
  (čl. 54 st. 1), so the kind of school does not matter.
* Whether the State may bind the cantons in education is not decided; no clause of either act orders the norms.
-/

namespace BihLaw.Findings.Bih0789

/-- A pupil of a secondary school of Županija Zapadnohercegovačka on a day in the course of a school year. -/
structure Pupil where
  /-- The pupil has not yet completed secondary education ('do kraja srednjoškolskog obrazovanja'). -/
  inSecondary : Bool
  /-- A religious education was chosen at enrolment (čl. 13 st. 1). -/
  choseReligious : Bool
  /-- At the start of the current school year the pupil or the parent asked to stop attending or to change the kind of
  religious education (čl. 13 st. 2). -/
  requestedAtYearStart : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o odgoju i obrazovanju u srednjoj školi",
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

Conditions encoded: the classes do not accord with the pupil's or the parents' conviction. Allowed: not attending. -/
def frameworkConviction : Norm Pupil Bool :=
  { source := frameworkSource "čl. 9 st. 2"
    scope := fun p => ¬ accords.Holds p
    deontic := .permission fun _ attends => attends = false }

/-- ŽZH čl. 13 st. 2: '… osim ako učenik, odnosno roditelj/ skrbnik na početku školske godine ne zatraži prekid
pohađanja nastave vjeronauka ili promjenu vrste vjeronauka.' -/
def requestAtYearStart : Exception Pupil :=
  { source := zzhSource "čl. 13 st. 2"
    holds := fun p => p.requestedAtYearStart = true }

/-- ŽZH čl. 13 st. 2: 'Za učenika koji izabere određeni vjeronauk nastava tog vjeronauka postaje obvezan predmet do kraja
srednjoškolskog obrazovanja'.

Conditions encoded: a religious education was chosen; the pupil is still in secondary education. Exception: a request at
the start of the current school year. Compliant: the pupil attends. -/
def zzhCompulsory : Norm Pupil Bool :=
  { source := zzhSource "čl. 13 st. 2"
    scope := fun p => p.choseReligious = true ∧ p.inSecondary = true
    exceptions := [requestAtYearStart]
    deontic := .duty fun _ attends => attends = true }

/-- Witness: a pupil chose Catholic religious education at enrolment. In November of the third grade the pupil and the
parents tell the school that attending no longer accords with their convictions and ask that the pupil stop; no request
was made at the start of the school year in September. -/
def witness : Pupil := { inSecondary := true, choseReligious := true, requestedAtYearStart := false }

theorem zzh_applies : zzhCompulsory.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [zzhCompulsory, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion

/-- In the witness both norms govern, once the pupil and the parents have declared that the classes no longer accord with
their convictions. Under the framework law the pupil may then stop attending (čl. 9 st. 2, 4). Under the cantonal law the
chosen religious education stays compulsory until the start of the next school year (čl. 13 st. 2). The permission
allows what the duty forbids. Different legal orders and no deferring clause: genuine. -/
theorem conflict (h : ¬ accords.Holds witness) : GenuineConflict frameworkConviction zzhCompulsory :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl h, zzh_applies, ⟨false, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: after a request at the start of the school year the cantonal duty does not govern. -/
theorem no_collision_at_year_start (p : Pupil) (hp : p.requestedAtYearStart = true) :
    ¬ Collide frameworkConviction zzhCompulsory p :=
  not_collide_of_defeated_right ⟨requestAtYearStart, List.mem_singleton.mpr rfl, hp⟩

/-- Control: where the classes accord with the pupil's or the parents' conviction, the framework permission does not
govern. -/
theorem no_collision_if_accords (p : Pupil) (h : accords.Holds p) :
    ¬ Collide frameworkConviction zzhCompulsory p :=
  fun hc => hc.1.1 h

end BihLaw.Findings.Bih0789
