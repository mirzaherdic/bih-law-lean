import BihLaw.Defeasible

/-!
# BIH-3171: secretary with a special task who because of a disability can work only part of the day: no shorter hours (state Zakon o državnoj službi čl. 48) vs the measures the person needs (state Zakon o zabrani diskriminacije čl. 5 tač. f)

Formalized in MH-2190. Result: settled for the discrimination law.

**The civil service law** ("ZDS"), čl. 48: 'Sekretaru s posebnim zadatkom ne dozvoljava se rad sa skraćenim radnim vremenom.' The law was adopted in 19/02 (published 25. 7.
2002); no amendment after 2009 touched čl. 48. For other civil servants a bylaw says when they may work shorter hours (čl. 47).

**The discrimination law** ("ZZD", 59/09, published 28. 7. 2009; čl. 5 not touched by 66/16), čl. 5 tač. f: 'Poslodavci su zato prema potrebi u konkretnom slučaju dužni
preduzeti odgovarajuće mjere, radi omogućavanja da invalidno lice ostvari pristup, učestvuje ili napreduje u zaposlenju, … ako takve mjere ne nameću nesrazmjeran teret
poslodavcu'. It stands in a list of exceptions but is worded as a duty ('dužni preduzeti') and is read as one.

**Two open terms** decide whether the articles collide at all: whether shorter hours are an 'odgovarajuća mjera' for this post, and whether they are a 'nesrazmjeran teret'.
Even where both answers favour the employee (`collide`), the pair is settled, so the rejection rests on neither.

**Priority.** One legal order, one rank. The ZZD is later. The conditions cross: čl. 48 is about every secretary with a special task, disabled or not; tač. f is about every
disabled employee who needs a measure, whatever the post. So *specialis* points to neither, and *posterior* decides for the ZZD. The clause of ZZD čl. 24 st. 1 ('u postupcima po
ovom zakonu') points the same way in a lawsuit under that law and is not needed.

**The reading not taken**: tač. f as a duty of all employers towards all employees, its conditions being part of what it asks. Čl. 48 would then be strictly narrower, and the
rules would disagree (`genuine_if_duty_general`). The words are against it: the duty arises 'prema potrebi u konkretnom slučaju', for an 'invalidno lice', 'ako' the burden is not
undue. These are conditions of the duty. (The ban on discrimination of čl. 2 st. 2 is different: it is said to apply to all persons, BIH-3167.)
-/

namespace BihLaw.Findings.Bih3171

/-- An employee of an institution of BiH. -/
structure Employee where
  /-- 'sekretar s posebnim zadatkom' (ZDS čl. 7 st. 1, čl. 34) -/
  specialSecretary : Bool
  /-- 'invalidno lice' -/
  disabled : Bool
  /-- can stay in the post only with shorter hours ('prema potrebi u konkretnom slučaju') -/
  needsShorterHours : Bool
  deriving Repr

/-- Whether the employee works shorter hours. -/
abbrev Shorter := Bool

def zdsSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24", article := "čl. 48" }

def zzdSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije", gazette := "Službeni glasnik BiH 59/09, 66/16", article := "čl. 5 st. 1 tač. f" }

def fittingMeasure : OpenTerm Employee :=
  { term := "odgovarajuće mjere", source := zzdSource, decidedBy := "the employer, under review by the court"
    why := "the law does not say which measures fit which post" }

def undueBurden : OpenTerm Employee :=
  { term := "nesrazmjeran teret", source := zzdSource, decidedBy := "the employer, under review by the court"
    why := "the law gives no measure of the burden" }

/-- ZDS čl. 48 (quoted above). Condition: the post. Compliant: no shorter hours. Dated by 19/02; any date before August 2009 gives the same result. -/
def noShorterHours : Norm Employee Shorter :=
  { source := zdsSource
    enacted := 20020802
    scope := fun s => s.specialSecretary = true
    deontic := .duty fun _ c => c = false }

/-- ZZD čl. 5 tač. f (quoted above). Conditions: a disabled person, a need in the case at hand, shorter hours as the fitting measure. Exception: an undue burden. -/
def accommodation : Norm Employee Shorter :=
  { source := zzdSource
    enacted := 20090805
    scope := fun s => s.disabled = true ∧ s.needsShorterHours = true ∧ fittingMeasure.Holds s
    exceptions := [{ source := zzdSource, holds := fun s => undueBurden.Holds s }]
    deontic := .duty fun _ c => c = true }

/-- A secretary with a special task who, by the doctor's finding, can go on working six hours a day. -/
def witness : Employee := ⟨true, true, true⟩

/-- If shorter hours are the fitting measure and no undue burden, the two duties collide. -/
theorem collide (hf : Determined [fittingMeasure] witness) (hb : ¬ undueBurden.Holds witness) : Collide noShorterHours accommodation witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨⟨rfl, rfl, hf _ (List.mem_singleton.2 rfl)⟩, ?_⟩, ?_⟩
  · intro e he
    rw [List.mem_singleton.1 he]
    exact hb
  · intro c h
    exact Bool.noConfusion (h.1.symm.trans h.2)

/-- A secretary with a special task without a disability: under čl. 48 only. -/
theorem not_narrower : ¬ MoreSpecific noShorterHours accommodation :=
  not_moreSpecific_of (t := ⟨true, false, false⟩) rfl (fun h => Bool.noConfusion h.1)

/-- The later duty prevails, whatever the open terms. -/
theorem settled : Settled accommodation noShorterHours := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact not_narrower h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Rank.noConfusion h.2.1
    · exact h

theorem not_genuine : ¬ GenuineConflict noShorterHours accommodation :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-! ## The reading not taken -/

/-- Tač. f as a duty towards every employee, with its conditions in what it asks. -/
def generalDuty : Norm Employee Shorter :=
  { source := zzdSource
    enacted := 20090805
    scope := fun _ => True
    deontic := .duty fun s c => s.disabled = true → s.needsShorterHours = true → fittingMeasure.Holds s → ¬ undueBurden.Holds s → c = true }

theorem genuine_if_duty_general (hf : Determined [fittingMeasure] witness) (hb : ¬ undueBurden.Holds witness) :
    GenuineConflict noShorterHours generalDuty := by
  have hs : PrevailsBy .specialis noShorterHours generalDuty :=
    ⟨rfl, rfl, fun _ _ => trivial, ⟨false, false, false⟩, trivial, fun h => Bool.noConfusion h⟩
  have hp : PrevailsBy .posterior generalDuty noShorterHours := ⟨rfl, rfl, by decide, by decide, by decide⟩
  have hu := unsettled_specialis_posterior hs hp
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩, hu.1, hu.2⟩
  intro c h
  exact Bool.noConfusion (h.1.symm.trans (h.2 rfl rfl (hf _ (List.mem_singleton.2 rfl)) hb))

end BihLaw.Findings.Bih3171
