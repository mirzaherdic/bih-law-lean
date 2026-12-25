import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1351, cross-check (MH-1338)

Second formalization, written without reading `BihLaw.Findings.Bih1351` or the finding's explanation
(`docs/method/cross-check.md`).

* ŽZH čl. 30 st. 2: fixed-term admission follows čl. 23 to 26. st. 3: "Izuzetno, prijem namještenika na određeno vrijeme
  do tri mjeseca, može se izvršiti bez javnog natječaja, zbog potrebe žurnog i neodložnog vršenja određenih poslova, uz
  obvezu istovremenog pokretanja postupka javnog natječaja sukladno sa stavkom (2) ovog članka."
* FBiH čl. 30 st. 7: "Postupak prijema namještenika u radni odnos na određeno vrijeme provodi se prema odredbama čl. od
  23. do 26. ovog Zakona." čl. 23 st. 1 and 2: the post is filled by a public advertisement in at least three dailies
  where an internal one cannot fill it; čl. 25 st. 1: the head chooses "sa liste kandidata koji ispunjavaju sve uvjete
  javnog oglasa". čl. 74 st. 1 tač. 8 fines the head who employs for a fixed term contrary to čl. 30.

**Reading.** The FBiH procedure precedes the admission: the person comes from the list of candidates. Starting a
competition at the same time as the admission (ŽZH st. 3) does not make the admission one under čl. 23 to 26. The FBiH
law has no exception for urgent work. Its norm is applied only to a ground for a fixed term it allows (čl. 30 st. 1, 6),
so the conflict does not rest on an employment it forbids anyway.


**Priority.** Two legal orders (canton and Federation) of one rank: *specialis* and *posterior* do not reach across them.
ŽZH čl. 62: with the 2008 law's entry into force "na teritoriju Županije se prestaje primjenjivati Zakon o namještenicima
u organima državne službe u Federaciji". A canton cannot end a federal law's validity; the clause is encoded as
`overrides`, which has no effect across legal orders. FBiH čl. 79 had told the cantons to repeal their own laws on
employees within three months ("staviti van snage svoje zakone"). Neither law yields to the other. `enacted` is the
entry into force of each law as first published (18. 11. 2008, 16. 8. 2005); nothing here rests on it.
-/

namespace BihLaw.Findings.Bih1351CrossCheck

open BihLaw

def cantonSrc (art : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)",
    article := art }

def fbihSrc (art : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article := art }

/-- Whose administrative body it is. ŽZH čl. 1: "u tijelima državne uprave Županije Zapadnohercegovačke …, grada i
općina". FBiH čl. 1: "u organima državne uprave Federacije Bosne i Hercegovine …, kantona, grada i općina". Bodies to
which each law applies only correspondingly and unless a special law provides otherwise (ŽZH čl. 56, FBiH čl. 73:
services of the legislature, courts, prosecutors, prisons) are outside the type, so outside both norms alike. -/
inductive Body where
  | zzhCanton | zzhLocal | elsewhereInFederation
  deriving Repr, DecidableEq

/-- An administrative body of the canton or of a city or municipality in it (ŽZH čl. 1). -/
def Body.inZzh (b : Body) : Prop := b = .zzhCanton ∨ b = .zzhLocal

/-- The ground of the fixed term. `replacement`: until an absent employee returns (ŽZH čl. 30 st. 1, FBiH čl. 30
st. 6); `temporaryWork`: FBiH čl. 30 st. 1 to 4 (work not of a lasting nature, the union's opinion obtained, no vacant
post covering it); `other`: none of them. -/
inductive Ground where
  | replacement | temporaryWork | other
  deriving Repr, DecidableEq

/-- Taking a person into fixed-term employment. `employeePost`: the post is one of an employee (namještenik; ŽZH čl. 3
and 6, FBiH čl. 3 and 6), not of a civil servant. `trainee`: the person is employed for the first time after school, as a
trainee (ŽZH čl. 37 st. 2 and FBiH čl. 37 st. 2 both ask for a public advertisement). `fromReserveList`: the next
candidate of the reserve list after an unsatisfactory probation (both laws, čl. 29 st. 1). `examinedTrainee`: a trainee
who passed the exam (FBiH čl. 38). -/
structure Hiring where
  body : Body
  employeePost : Bool
  ground : Ground
  trainee : Bool
  fromReserveList : Bool
  examinedTrainee : Bool
  deriving Repr, DecidableEq

/-- When the advertisement procedure is held. `before`: the person is chosen from its candidates; `startedWithAdmission`:
it is only started when the person is admitted; `none`: not at all. -/
inductive Advertisement where
  | before | startedWithAdmission | none
  deriving Repr, DecidableEq

/-- How the head admits the person: the advertisement and the term in months. -/
structure Admission where
  ad : Advertisement
  months : Nat
  deriving Repr, DecidableEq

/-- "zbog potrebe žurnog i neodložnog vršenja određenih poslova" (ŽZH čl. 30 st. 3). -/
def urgent : OpenTerm Hiring :=
  { term := "zbog potrebe žurnog i neodložnog vršenja određenih poslova",
    source := cantonSrc "čl. 30 st. 3",
    decidedBy := "the head of the body (rukovoditelj tijela državne službe), and the body or court reviewing it",
    why := "the law does not say which work is urgent and cannot be put off" }

/-- ŽZH čl. 30 st. 3 with čl. 1 and 3: a fixed-term admission of an employee in a body of the canton, a city or a
municipality, needed for urgent work; not of a trainee (čl. 37 st. 2). Allowed: up to three months without a prior
public competition, if one is started at the same time. -/
def canton : Norm Hiring Admission :=
  { source := cantonSrc "čl. 30 st. 3", enacted := 20081118,
    scope := fun s => s.body.inZzh ∧ s.employeePost = true ∧ s.trainee = false ∧ urgent.Holds s,
    overrides := fun src => src.act = (fbihSrc "").act,
    deontic := .permission fun _ c => c.ad = .startedWithAdmission ∧ 0 < c.months ∧ c.months ≤ 3 }

/-- FBiH čl. 30 st. 7 with čl. 1 and 3: a fixed-term admission of an employee in a body of any level of the Federation, on
a ground of čl. 30 st. 1 or 6. Required: the procedure of čl. 23 to 26 before the admission. Exceptions: čl. 29 st. 1
(reserve list) and čl. 38 ("postavlja se bez javnog oglasa"). -/
def federal : Norm Hiring Admission :=
  { source := fbihSrc "čl. 30 st. 7", enacted := 20050816,
    scope := fun s => s.employeePost = true ∧ s.ground ≠ .other,
    exceptions :=
      [{ source := fbihSrc "čl. 29 st. 1", holds := fun s => s.fromReserveList = true },
       { source := fbihSrc "čl. 38", holds := fun s => s.examinedTrainee = true }],
    deontic := .duty fun _ c => c.ad = .before }

/-- A cantonal ministry replaces an employee on sick leave; the person is no trainee and on no reserve list. -/
def witness : Hiring :=
  { body := .zzhCanton, employeePost := true, ground := .replacement, trainee := false,
    fromReserveList := false, examinedTrainee := false }

/-- If the work is determined to be urgent, ŽZH čl. 30 st. 3 lets the ministry admit the replacement for two months and
only start the public competition; FBiH čl. 30 st. 7 lets it admit only a person chosen in the completed procedure. Both
laws govern an employee of a cantonal body and a replacement for an absent one. -/
theorem conflict (h : Determined [urgent] witness) : GenuineConflict canton federal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, ⟨?_, ?_⟩, ⟨.startedWithAdmission, 2⟩, ?_, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact ⟨Or.inl rfl, rfl, rfl, h urgent (by simp)⟩
  · simp [federal, witness]
  · simp [federal, witness]
  · simp
  · simp

end BihLaw.Findings.Bih1351CrossCheck
