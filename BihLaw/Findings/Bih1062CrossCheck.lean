import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1062, cross-check (MH-1219)

Second formalization, written without reading `BihLaw.Findings.Bih1062` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1219 and the text in `corpus/`.

**The measure moves the pupil without the parents.** Čl. 55 st. 2, last item, is a transfer "u drugu najbližu osnovnu školu
na području iste općine", imposed for conduct. The framework law knows one way out of the catchment-area school: the
ministry's exemption, at the parents' request, to protect the child's rights. It has no rule on disciplinary measures
against pupils (čl. 58 is on persons who act against the law and names no measure).

**The behaviour** ("neprimjereno odnosi") is for the school to judge: an open term.

**Cantonal čl. 10a st. 5** lets a pupil off "kao što je to predviđeno ovim zakonom", the cantonal law; it does not widen the
framework law's own list.

**Changed after the comparison** (the blind version is in the branch's first commit): the measure's finality and the school's
rules (čl. 55 st. 4, 5), and that the receiving school's area is not the pupil's, are now conditions; the open term names the
teachers' council (čl. 83 st. 2).
-/

namespace BihLaw.Findings.Bih1062CrossCheck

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
  attendsPrivate : Bool
  /-- the ministry exempted the pupil from the catchment-area school -/
  ministryExempted : Bool
  /-- the teachers' council imposed the transfer (čl. 83 st. 2), no appeal is open (čl. 55 st. 4) and the school's rules on
  breaches and procedure are met (čl. 55 st. 5; the rules are not in `corpus/`) -/
  imposedFinallyByRules : Bool
  /-- the receiving school is the nearest other one in the same municipality -/
  nearestInMunicipality : Bool
  /-- the canton founded the receiving school ("izuzev škola čiji osnivač nije Kanton") -/
  receivingFoundedByCanton : Bool
  /-- the receiving school does not serve the area where the pupil lives -/
  receivingOutsideArea : Bool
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
      c = .catchmentSchool ∨ (c = .otherPublicSchool ∧ s.receivingOutsideArea = false) }

theorem duty_applies (s : Situation) (hc : s.inCanton = true) (ha : s.compulsoryAge = true)
    (hp : s.attendsPrivate = false) (hm : s.ministryExempted = false) : catchmentDuty.applies s := by
  refine ⟨⟨hc, ha⟩, ?_⟩
  intro e he
  simp [catchmentDuty] at he
  rcases he with rfl | rfl <;> simp [privatePupil, ministryExemption, hp, hm]

/-- Cantonal čl. 55 st. 1: the ground for a measure. -/
def improperConduct : OpenTerm Situation :=
  { term := "neprimjereno odnosi prema učenju, nastavnicima, drugim učenicima, slobodnim aktivnostima te školskoj imovini"
    source := sbk "čl. 55 st. 1"
    decidedBy := "the teachers' council of the school (čl. 83 st. 2), on appeal the body the school's general act names"
    why := "the law does not say which conduct is improper or how grave it must be for a transfer" }

/-- Cantonal čl. 55 st. 1, 2: such a pupil may be given a measure, the last of them "premještaj u drugu najbližu osnovnu
školu na području iste općine, koja je obavezna primiti takvog učenika, izuzev škola čiji osnivač nije Kanton". The
law of 11/01, in force since 1 September 2001. -/
def disciplinaryTransfer : Norm Situation Attendance :=
  { source := sbk "čl. 55 st. 1, 2"
    enacted := 20010901
    scope := fun s => s.inCanton = true ∧ improperConduct.Holds s ∧ s.imposedFinallyByRules = true ∧
      s.nearestInMunicipality = true ∧ s.receivingFoundedByCanton = true
    deontic := .permission fun _ c => c = .otherPublicSchool }

theorem unsettled : ¬ Settled disciplinaryTransfer catchmentDuty ∧ ¬ Settled catchmentDuty disciplinaryTransfer :=
  unsettled_of_order_ne (by simp [disciplinaryTransfer, catchmentDuty, okvirni, sbk]) id id

/-- A twelve-year-old pupil of a public school in Vitez, transferred for misconduct to the nearest other public school of the
municipality. The parents asked for nothing and the ministry decided nothing. -/
def witness : Situation :=
  { inCanton := true, compulsoryAge := true, attendsPrivate := false, ministryExempted := false
    nearestInMunicipality := true, receivingFoundedByCanton := true, imposedFinallyByRules := true
    receivingOutsideArea := true }

/-- If the school judges the conduct improper, čl. 55 lets it move the witness to another school; the framework law makes the
catchment-area school compulsory for the same pupil. Different legal orders, neither yields. -/
theorem conflict (h : improperConduct.Holds witness) : GenuineConflict disciplinaryTransfer catchmentDuty :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h, rfl, rfl, rfl⟩, duty_applies _ rfl rfl rfl rfl,
    .otherPublicSchool, rfl, fun h => by simp [witness] at h⟩, unsettled⟩

/-- Control: with the ministry's exemption nothing collides. -/
theorem no_collision_if_exempted (s : Situation) (h : s.ministryExempted = true) :
    ¬ GenuineConflictAt disciplinaryTransfer catchmentDuty s :=
  not_genuine_of_defeated (Or.inr ⟨ministryExemption, by simp [catchmentDuty], h⟩)

end BihLaw.Findings.Bih1062CrossCheck
