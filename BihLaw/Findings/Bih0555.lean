import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0555: Leaving religious education during the school year: pupils attend religious classes only if they accord with their or their parents' convictions (Okvirni zakon o osnovnom i srednjem obrazovanju čl. 9 st. 2) vs in Županija Posavska a chosen religious education is compulsory until the end of primary school, a change or withdrawal only at the start of a school year (Zakon o osnovnom školstvu čl. 24 st. 2)

Formalized in MH-600.

Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 18/03), čl. 9 st. 2:
'Imajući na umu različitost ubjeđenja/vjerovanja u BiH, učenici će pohađati časove vjeronauke samo ako su u skladu s
njihovim ubjeđenjem ili ubjeđenjima njihovih roditelja.' st. 4: 'Učenici koji ne žele pohađati vjeronauku neće ni na
koji način biti dovedeni u nepovoljan položaj u odnosu na druge učenike.' čl. 1 st. 16 binds the cantonal education
authorities and the schools; čl. 59 st. 3: harmonisation of cantonal laws.

Zakon o osnovnom školstvu (Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24;
čl. 24 not amended), čl. 24 st. 1: at enrolment the parent 'izjašnjava se hoće li učenik pohađati nastavu vjeronauka i
pri tomu bira neku od vjera'. st. 2: 'Za učenike čiji su roditelji, odnosno staratelji izabrali određeni vjeronauk,
nastava tog vjeronauka postaje obvezan predmet do kraja osnovnog obrazovanja, osim ako roditelj ili staratelj na
početku neke školske godine zatraži promjenu vrste vjeronauka ili prestanak pohađanja nastave vjeronauka.' čl. 38 st. 1:
the school year begins on 1 September. čl. 41 st. 1: parents must see that the child 'redovno pohađa nastavu'.

Modelling choices.
* Situation: a pupil of a primary school of the canton on a day in the course of a school year: whether the pupil is
  still in primary education, whether the parents chose a religious education at enrolment (čl. 24 st. 1), and whether
  they asked for a change or a withdrawal at the start of the current school year (`requestedAtYearStart`).
* Conduct: whether the pupil attends the classes of the chosen religious education for the rest of the current school
  year (`Bool`).
* The parents' and pupil's conviction: 'u skladu s njihovim ubjeđenjem ili ubjeđenjima njihovih roditelja' is an
  `OpenTerm`, determined by the pupil and the parents themselves (a matter of conscience the school can only take from
  their declaration). The theorem takes as its hypothesis that, in the witness, the classes do not accord with the
  pupil's conviction nor with the parents' (`¬ accords.Holds witness`), so the 'ili' of the article (whose conviction
  counts) does not matter.
* The framework norm: čl. 9 st. 2 is read as a permission (a right) not to attend religious classes that do not accord
  with those convictions; st. 4 confirms that a pupil who does not wish to attend may stay away without disadvantage.
  The literal 'će pohađati … samo ako' could be read as a duty not to attend; that stronger reading collides in the same
  witness, so the weaker one is used.
* The cantonal norm: čl. 24 st. 2 is a duty to attend the chosen religious education, a compulsory subject until the
  end of primary education. Its 'osim ako … na početku neke školske godine zatraži …' is its `Exception`: a request at
  the start of the current school year. A request in the course of the year is not one.
* Binding force: framework čl. 1 st. 16 and čl. 59 st. 3. Whether the State could bind the cantons in education is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0555

/-- A pupil of a primary school of Županija Posavska on a day in the course of a school year. -/
structure Pupil where
  /-- The pupil has not yet completed primary education ('do kraja osnovnog obrazovanja'). -/
  inPrimary : Bool
  /-- The parents chose a religious education at enrolment (ZP čl. 24 st. 1). -/
  parentsChose : Bool
  /-- At the start of the current school year the parents asked for a change of the religious education or for the
  pupil to stop attending it (ZP čl. 24 st. 2, 'na početku neke školske godine'). -/
  requestedAtYearStart : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03",
    article := article }

def zpSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24",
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
  ({ source := frameworkSource "čl. 9 st. 2"
     applies := fun p => ¬ accords.Holds p
     allows := fun _ attends => attends = false } : Permission Pupil Bool).toNorm

/-- ZP čl. 24 st. 2: '… osim ako roditelj ili staratelj na početku neke školske godine zatraži promjenu vrste
vjeronauka ili prestanak pohađanja nastave vjeronauka.' -/
def requestAtYearStart : Exception Pupil :=
  { source := zpSource "čl. 24 st. 2"
    holds := fun p => p.requestedAtYearStart = true }

/-- ZP čl. 24 st. 2: 'Za učenike čiji su roditelji, odnosno staratelji izabrali određeni vjeronauk, nastava tog
vjeronauka postaje obvezan predmet do kraja osnovnog obrazovanja'.

Conditions encoded: the parents chose a religious education; the pupil is still in primary education. Exception: a
request for a change or a withdrawal at the start of the current school year. Compliant: the pupil attends. -/
def zpCompulsory : Norm Pupil Bool :=
  { source := zpSource "čl. 24 st. 2"
    scope := fun p => p.parentsChose = true ∧ p.inPrimary = true
    exceptions := [requestAtYearStart]
    deontic := .duty fun _ attends => attends = true }

/-- Witness: the parents chose Catholic religious education when their child enrolled. In November of the third
grade the parents and the child tell the school that attending no longer accords with their convictions and ask that
the child stop; they made no request at the start of the school year in September. -/
def witness : Pupil := { inPrimary := true, parentsChose := true, requestedAtYearStart := false }

theorem zp_applies : zpCompulsory.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [zpCompulsory, List.mem_singleton] at he
  subst he
  simp [requestAtYearStart, witness]

/-- In the witness both norms govern, once the pupil and the parents have declared that the classes no longer accord
with their convictions. Under the framework law the pupil may then stop attending (čl. 9 st. 2, 4). Under the cantonal
law the chosen religious education stays a compulsory subject until the start of the next school year, as the request
was not made at the start of this one (čl. 24 st. 2). The permission allows what the duty forbids. Different legal
orders and no deferring clause: genuine. -/
theorem conflict (h : ¬ accords.Holds witness) : GenuineConflict frameworkConviction zpCompulsory :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl h, zp_applies, ⟨false, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the parents asked for the withdrawal at the start of the school year, the cantonal duty does not
govern and both norms are met by not attending. -/
theorem no_collision_at_year_start (p : Pupil) (hp : p.requestedAtYearStart = true) :
    ¬ Collide frameworkConviction zpCompulsory p := by
  intro ⟨_, ⟨_, hall⟩, _⟩
  exact hall requestAtYearStart (List.mem_singleton.mpr rfl) hp

/-- Control: where the classes accord with the pupil's or the parents' conviction, the framework permission does not
govern. -/
theorem no_collision_if_accords (p : Pupil) (h : accords.Holds p) :
    ¬ Collide frameworkConviction zpCompulsory p := by
  intro ⟨⟨hn, _⟩, _⟩
  exact hn h

end BihLaw.Findings.Bih0555
