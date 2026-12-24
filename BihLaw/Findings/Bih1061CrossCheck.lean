import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1061, cross-check (MH-1219)

Second formalization, written without reading `BihLaw.Findings.Bih1061` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1219 and the text in `corpus/`.

**Čl. 39 st. 2 states no reason and no ministry.** "U toku školovanja učenik može, na zahtjev roditelja ili staratelja,
prelaziti iz jedne u drugu osnovnu školu." The transfer is made with a 'prijevodnica' the schools send each other. A change
of residence has its own paragraph (st. 3), so st. 2 is not only about pupils who move house.

**Čl. 10a st. 5, 6 of the same law** (17/04) repeats the framework rule. It lets a pupil off "kao što je to predviđeno ovim
zakonom", which does not say that only st. 6 counts, and 17/04 left čl. 39 st. 2 standing. A reader who took čl. 39 st. 2 as
silently subject to čl. 10a would see no collision (`no_collision_if_read_down`); the text of čl. 39 does not say so.

**Changed after the comparison** (the blind version is in the branch's first commit): that the other school lies
outside the pupil's area was only described; it is now a field, and a school that serves the area honours čl. 12.
-/

namespace BihLaw.Findings.Bih1061CrossCheck

open BihLaw

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def sbk (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o osnovnoj školi"
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article }

/-- Where the pupil goes to school. -/
inductive Attendance where
  /-- the public school of the catchment area where the pupil lives -/
  | catchmentSchool
  /-- another public primary school -/
  | otherPublicSchool
  deriving DecidableEq, Repr

structure Situation where
  /-- a public primary school in Srednjobosanski kanton -/
  inCanton : Bool
  /-- the pupil is "u dobi obaveznog pohađanja nastave" -/
  compulsoryAge : Bool
  /-- schooling is under way ("u toku školovanja") -/
  duringSchooling : Bool
  /-- the parents or guardian ask for the move to another public school -/
  parentsRequest : Bool
  /-- the other school does not serve the area where the pupil lives -/
  otherOutsideArea : Bool
  attendsPrivate : Bool
  /-- the ministry exempted the pupil from the catchment-area school -/
  ministryExempted : Bool
  deriving DecidableEq, Repr

/-- Framework čl. 12 st. 2: "osim ako učenik ne pohađa privatnu školu". -/
def privatePupil : Exception Situation :=
  { source := okvirni "čl. 12 st. 2", holds := fun s => s.attendsPrivate = true }

/-- Framework čl. 12 st. 2, 3: the pupil is "izuzet od pohađanja škole kao što je to predviđeno ovim zakonom", which is only
by the competent ministry, at the parents' request, in exceptional cases, to protect the child's rights and in its best
interest. The field records the ministry's decision, which contains those judgements. -/
def ministryExemption : Exception Situation :=
  { source := okvirni "čl. 12 st. 3", holds := fun s => s.ministryExempted = true }

/-- Framework čl. 12 st. 1, 2: "Svi učenici u dobi obaveznog pohađanja nastave upisuju se u školu u upisnom području u
kojem su nastanjeni." "Pohađanje određene škole je obavezno". Čl. 1 st. 16 binds the canton's authorities and schools.
In force since 1 July 2003 (čl. 61). -/
def catchmentDuty : Norm Situation Attendance :=
  { source := okvirni "čl. 12 st. 1, 2"
    enacted := 20030701
    scope := fun s => s.inCanton = true ∧ s.compulsoryAge = true
    exceptions := [privatePupil, ministryExemption]
    deontic := .duty fun s c =>
      c = .catchmentSchool ∨ (c = .otherPublicSchool ∧ s.otherOutsideArea = false) }

theorem duty_applies (s : Situation) (hc : s.inCanton = true) (ha : s.compulsoryAge = true)
    (hp : s.attendsPrivate = false) (hm : s.ministryExempted = false) : catchmentDuty.applies s := by
  refine ⟨⟨hc, ha⟩, ?_⟩
  intro e he
  simp [catchmentDuty] at he
  rcases he with rfl | rfl <;> simp [privatePupil, ministryExemption, hp, hm]

/-- Cantonal čl. 39 st. 2: "U toku školovanja učenik može, na zahtjev roditelja ili staratelja, prelaziti iz jedne u drugu
osnovnu školu." The law of 11/01, in force since 1 September 2001. -/
def transferOnRequest : Norm Situation Attendance :=
  { source := sbk "čl. 39 st. 2"
    enacted := 20010901
    scope := fun s => s.inCanton = true ∧ s.duringSchooling = true ∧ s.parentsRequest = true
    deontic := .permission fun _ c => c = .otherPublicSchool }

theorem unsettled : ¬ Settled transferOnRequest catchmentDuty ∧ ¬ Settled catchmentDuty transferOnRequest :=
  unsettled_of_order_ne (by simp [transferOnRequest, catchmentDuty, okvirni, sbk]) id id

/-- A fourth-grade pupil in Travnik who still lives in the catchment area of the first school; the parents prefer another
public school and ask for the transfer. The ministry has exempted nobody. -/
def witness : Situation :=
  { inCanton := true, compulsoryAge := true, duringSchooling := true, parentsRequest := true
    otherOutsideArea := true, attendsPrivate := false, ministryExempted := false }

/-- Čl. 39 st. 2 lets the witness move to the other school on the parents' request alone; the framework law keeps the pupil
in the catchment-area school without the ministry's exemption. Different legal orders, neither yields. -/
theorem conflict : GenuineConflict transferOnRequest catchmentDuty :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, duty_applies _ rfl rfl rfl rfl,
    .otherPublicSchool, rfl, fun h => by simp [witness] at h⟩, unsettled⟩

/-- Control: with the ministry's exemption nothing collides. -/
theorem no_collision_if_exempted (s : Situation) (h : s.ministryExempted = true) :
    ¬ GenuineConflictAt transferOnRequest catchmentDuty s :=
  not_genuine_of_defeated (Or.inr ⟨ministryExemption, by simp [catchmentDuty], h⟩)

/-- Čl. 39 st. 2 read down by čl. 10a st. 5, 6: only with the ministry's exemption. -/
def transferReadDown : Norm Situation Attendance :=
  { transferOnRequest with scope := fun s => transferOnRequest.scope s ∧ s.ministryExempted = true }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_read_down (s : Situation) : ¬ GenuineConflictAt transferReadDown catchmentDuty s := by
  intro h
  exact no_collision_if_exempted s h.1.1.1.2
    ⟨⟨Norm.applies_of_no_exceptions rfl h.1.1.1.1, h.1.2.1, h.1.2.2⟩, unsettled⟩

end BihLaw.Findings.Bih1061CrossCheck
