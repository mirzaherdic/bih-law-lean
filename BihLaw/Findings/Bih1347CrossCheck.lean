import BihLaw.Defeasible

/-!
# BIH-1347, cross-check (MH-1339)

Second formalization, written without reading `BihLaw.Findings.Bih1347` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1339 and the texts in
`corpus/canton-zapadnohercegovacki/zakon-o-namjestenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-zapadnohercegovackoj/`
(the cantonal law, ŽZH) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (the federal law, FBiH).

**The texts.** ŽZH čl. 21 st. (2): "Pravo prijavljivanja na ovaj natječaj imaju namještenici iz tijela državne službe svih razina vlasti u Županiji."
Čl. 23 st. (1): only a post not filled by the internal competition is filled by a public one. FBiH čl. 21 st. 2: "Pravo prijavljivanja na ovaj oglas
imaju namještenici iz organa državne službe svih nivoa vlasti u Federaciji." Čl. 22 st. 2: the commission "razmatra sve prijave podnesene na interni oglas".

**The conduct** is what the body does with one application to its internal advertisement: it takes it into the procedure or rejects it.

**Why the cantonal rule excludes others.** It names those who have the right to apply. An internal competition is by nature closed, and those outside
the circle come in through the public competition (čl. 23), without which nobody may be employed from outside it (čl. 57 f). So an application
from outside the circle is not taken into the procedure. If the article is read as only guaranteeing a right to those it names, with the
others left to the body's discretion, no conduct is forbidden by it and the two could be met together (`no_clash_if_not_exclusive`).

**'Svih razina vlasti u Županiji'** are the levels of ŽZH čl. 1: canton, city, municipalities. An employee of a federal body seated in the canton
may be thought to be within the words; the witness is not such a case.

**Priority.** The norms belong to two legal orders, so *specialis* and *posterior* do not order them, and neither law has a clause
giving way to the other: FBiH čl. 79 orders the cantons to repeal their own laws on the employment of employees, ŽZH čl. 62 says
that the federal law stops applying on the canton's territory.
-/

namespace BihLaw.Findings.Bih1347CrossCheck

open BihLaw

/-- Where the applicant works as an employee (namještenik). -/
inductive Employer where
  /-- a body of the canton, or of a city or municipality in it -/
  | zzhBody
  /-- a federal body -/
  | federalBody
  /-- a body of another canton, or of a city or municipality in it -/
  | otherCantonBody
  /-- anywhere else, or nowhere -/
  | outsideCivilServiceOfFederation
  deriving DecidableEq, Repr

/-- An application to an internal advertisement for a vacant post of an employee. -/
structure Situation where
  /-- the post is in a body of the canton, or of a city or municipality in it (ŽZH čl. 1) -/
  postInZzh : Bool
  employer : Employer
  /-- the applicant is an employee (namještenik) there -/
  employee : Bool
  /-- a federal body seated in the canton -/
  seatedInZzh : Bool
  /-- sent while the advertisement is open, with the documents asked for -/
  timelyAndComplete : Bool
  deriving DecidableEq, Repr

inductive Handling where
  | takenIntoProcedure
  | rejected
  deriving DecidableEq, Repr

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- The circle of ŽZH čl. 21 st. (2). -/
def Situation.InCantonalCircle (s : Situation) : Prop := s.employee = true ∧ s.employer = .zzhBody

/-- The circle of FBiH čl. 21 st. 2 with čl. 1: employees of the federal, cantonal, city and municipal bodies. -/
def Situation.InFederalCircle (s : Situation) : Prop := s.employee = true ∧ s.employer ≠ .outsideCivilServiceOfFederation

/-- ŽZH čl. 21 st. (2), with čl. 1 and 23 st. (1): an application from outside the bodies of the canton is not taken into the internal
competition. Federal bodies seated in the canton are left out (see above). -/
def onlyFromTheCanton : Norm Situation Handling where
  source := zzh "čl. 21 st. 2"
  enacted := 20081118
  scope s := s.postInZzh = true ∧ ¬ s.InCantonalCircle ∧ ¬ (s.employer = .federalBody ∧ s.seatedInZzh = true)
  deontic := .duty fun _ c => c = .rejected

/-- FBiH čl. 21 st. 2 and čl. 22 st. 2: a timely and complete application by an employee of any level in the Federation is considered. -/
def fromAllOfTheFederation : Norm Situation Handling where
  source := fbih "čl. 21 st. 2, čl. 22 st. 2"
  enacted := 20050816
  scope s := s.InFederalCircle ∧ s.timelyAndComplete = true
  deontic := .duty fun _ c => c = .takenIntoProcedure

/-- Every timely and complete application by an employee of another canton's body is a case. -/
theorem conflict_at (s : Situation) (hp : s.postInZzh = true) (he : s.employee = true) (hb : s.employer = .otherCantonBody)
    (ht : s.timelyAndComplete = true) : GenuineConflictAt onlyFromTheCanton fromAllOfTheFederation s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hp, by simp [Situation.InCantonalCircle, hb], by simp [hb]⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨he, by simp [hb]⟩, ht⟩, ?_⟩,
    unsettled_of_order_ne (by simp [onlyFromTheCanton, fromAllOfTheFederation, zzh, fbih]) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h1 : c = .rejected := h1
  have h2 : c = .takenIntoProcedure := h2
  simp [h1] at h2

/-- An employee of a municipality in another canton applies in time to the internal advertisement of a cantonal ministry in Široki Brijeg. -/
def witness : Situation :=
  { postInZzh := true, employer := .otherCantonBody, employee := true, seatedInZzh := false, timelyAndComplete := true }

/-- The cantonal law gives the right to apply only to employees of the canton's bodies, so the application is rejected; the federal law gives it to
the applicant, and the commission must consider the application. -/
theorem conflict : GenuineConflict onlyFromTheCanton fromAllOfTheFederation :=
  ⟨witness, conflict_at witness rfl rfl rfl rfl⟩

/-- Control: an employee of a body of the canton is in both circles, and the two do not collide. -/
theorem no_collision_inside (s : Situation) (h : s.InCantonalCircle) : ¬ Collide onlyFromTheCanton fromAllOfTheFederation s :=
  fun hc => hc.1.1.2.1 h

/-- ŽZH čl. 21 st. (2) read as a guarantee to those it names and silent on others. -/
def guaranteeOnly : Norm Situation Handling :=
  { onlyFromTheCanton with
    scope := fun s => s.postInZzh = true ∧ s.InCantonalCircle
    deontic := .duty fun _ c => c = .takenIntoProcedure }

/-- On that reading the two never collide: the finding rests on the exclusive one. -/
theorem no_clash_if_not_exclusive (s : Situation) : ¬ Collide guaranteeOnly fromAllOfTheFederation s :=
  fun hc => hc.2.2 .takenIntoProcedure ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1347CrossCheck
