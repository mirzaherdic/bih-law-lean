import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0555, cross-check (MH-606)

Second formalization, written without reading `BihLaw.Findings.Bih0555` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH
18/03):

* čl. 9 st. 2: "Imajući na umu različitost ubjeđenja/vjerovanja u BiH, učenici će pohađati časove
  vjeronauke samo ako su u skladu s njihovim ubjeđenjem ili ubjeđenjima njihovih roditelja." Read: a pupil
  whose religious classes do not accord with the pupil's or the parents' convictions may not attend them
  (a permission not to attend), at any time; the article names no point of the school year.
* čl. 9 st. 4: "Učenici koji ne žele pohađati vjeronauku neće ni na koji način biti dovedeni u nepovoljan
  položaj …" confirms that not attending is lawful.
* čl. 1 st. 16: schools ("ustanove koje se … registriraju za pružanje usluga u oblasti … osnovnog …
  obrazovanja") "obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom".

**Cantonal law.** Zakon o osnovnom školstvu (Narodne novine Županije Posavske 12/19 – prečišćeni tekst,
18/21, 11/22, 14/22, 7/23, 7/24):

* čl. 24 st. 1: at enrolment the parent or guardian "izjašnjava se hoće li učenik pohađati nastavu
  vjeronauka i pri tomu bira neku od vjera …".
* čl. 24 st. 2: "Za učenike čiji su roditelji, odnosno staratelji izabrali određeni vjeronauk, nastava tog
  vjeronauka postaje obvezan predmet do kraja osnovnog obrazovanja, osim ako roditelj ili staratelj na
  početku neke školske godine zatraži promjenu vrste vjeronauka ili prestanak pohađanja nastave
  vjeronauka." A duty to attend, with an exception: a request made at the start of a school year.
* čl. 38 st. 1: "Školska godina počinje 01. rujna …".

**Convictions.** Whether the classes accord with the pupil's or the parents' convictions is their own
declaration, not a matter a body determines; it is a plain field (`notInAccord`), set in the witness by the
parents' declaration.

**The conduct.** Whether the pupil goes on attending the chosen religious classes for the rest of the
school year.
-/

namespace BihLaw.Findings.Bih0555CrossCheck

open BihLaw

/-- A primary-school pupil enrolled in religious classes. -/
structure Situation where
  /-- a pupil of a school in BiH, bound by the Okvirni zakon (čl. 1 st. 16) -/
  inBiH : Bool
  /-- a pupil of a primary school of Županija Posavska (ŽP čl. 1 st. 1) -/
  posavina : Bool
  /-- the parents chose a given religious education at enrolment (ŽP čl. 24 st. 1, 2) -/
  parentsChoseReligiousEducation : Bool
  /-- the religious classes no longer accord with the pupil's or the parents' convictions, as the parents
  declare (Okvirni zakon čl. 9 st. 2) -/
  notInAccord : Bool
  /-- the parents asked for the change or the end of attendance at the start of a school year (ŽP čl. 24
  st. 2) -/
  requestAtStartOfYear : Bool
  deriving Repr, DecidableEq

/-- Whether the pupil attends the religious classes. -/
structure Conduct where
  attends : Bool
  deriving Repr, DecidableEq

def ozoso (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

def zos (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24",
    article }

/-- Okvirni zakon čl. 9 st. 2: "učenici će pohađati časove vjeronauke samo ako su u skladu s njihovim
ubjeđenjem ili ubjeđenjima njihovih roditelja". Conditions: a pupil in BiH whose religious classes do not
accord with the pupil's or the parents' convictions. Allows: not attending. -/
def mayStopAttending : Norm Situation Conduct :=
  { source := ozoso "čl. 9 st. 2",
    enacted := 20030701,
    scope := fun s => s.inBiH = true ∧ s.notInAccord = true,
    deontic := .permission fun _ c => c.attends = false }

/-- ŽP čl. 24 st. 2, its 'osim ako': a request at the start of a school year. -/
def startOfYearRequest : Exception Situation :=
  { source := zos "čl. 24 st. 2", holds := fun s => s.requestAtStartOfYear = true }

/-- ŽP čl. 24 st. 2: "nastava tog vjeronauka postaje obvezan predmet do kraja osnovnog obrazovanja, osim
ako roditelj ili staratelj na početku neke školske godine zatraži … prestanak pohađanja nastave
vjeronauka". Conditions: a pupil of Županija Posavska whose parents chose a religious education.
Exception: the request at the start of a school year. Compliant: attending. -/
def mustAttend : Norm Situation Conduct :=
  { source := zos "čl. 24 st. 2",
    scope := fun s => s.posavina = true ∧ s.parentsChoseReligiousEducation = true,
    exceptions := [startOfYearRequest],
    deontic := .duty fun _ c => c.attends = true }

/-- The witness: a pupil of a primary school in Domaljevac enrolled in religious classes the parents chose;
in January 2027 the parents declare that the classes no longer accord with their convictions and ask that
the pupil stop attending. Their request is not one made at the start of a school year (1 September). -/
def witness : Situation :=
  { inBiH := true, posavina := true, parentsChoseReligiousEducation := true, notInAccord := true,
    requestAtStartOfYear := false }

theorem state_applies : mayStopAttending.applies witness :=
  ⟨⟨rfl, rfl⟩, by intro e he; cases he⟩

theorem canton_applies : mustAttend.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [mustAttend, List.mem_singleton] at he
  subst he
  simp [startOfYearRequest, witness]

theorem clash : Deontic.Clash mayStopAttending.deontic mustAttend.deontic witness :=
  ⟨⟨false⟩, rfl, by decide⟩

/-- A pupil of Županija Posavska whose parents, in the middle of the school year, declare that the chosen
religious classes no longer accord with their convictions: the Okvirni zakon lets the pupil stop attending
(pupils attend religious classes only if they accord with their or their parents' convictions); the
cantonal law keeps the classes a compulsory subject until a request at the start of a school year.
Different legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict mayStopAttending mustAttend :=
  ⟨witness, ⟨state_applies, canton_applies, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0555CrossCheck
