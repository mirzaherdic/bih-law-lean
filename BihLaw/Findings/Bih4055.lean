import BihLaw.Findings.Bih4052

/-!
# BIH-4055: a confiscation hearing held in the absence of an accused too mentally ill to take part (RS Zakon o oduzimanju imovine čl. 32 st. 5, 33 st. 1) vs an accused may not be tried in their absence (Ustav Republike Srpske čl. 18 st. 3)

Formalized in MH-3546. The same question on compulsory psychiatric treatment is BIH-3761.

**The law** (65/18): čl. 30 st. 1 tač. 1: the special proceedings are possible 'ако лице против којег је покренут кривични поступак није способно да учествује у поступку због наступања душевне болести'. They start on the prosecutor's request (čl. 30 st. 2, 31).
Čl. 32 st. 5: 'Ако суд након испитивања вјештака утврди да је лице … неспособно да учествује у поступку, рочиште ће се одржати у његовом одсуству.' Čl. 33 st. 1: after the hearing the court finds 'да је лице … починило противправно дјело и да је тим дјелом
стекло имовину'; st. 2: it declares the property the Republic's and orders the person to hand it over. Counsel is mandatory (čl. 30 st. 4), which does not make the person present.

**The Constitution**, čl. 18: st. 3 'Optuženom licu ne može se suditi u njegovoj odsutnosti.' St. 4 'Optuženom koji nije dostupan sudu može se suditi u odsutnosti samo u zakonom određenim slučajevima.' St. 4 is an exception of st. 3, and the law provides for
the case, so what is left is whether the person is 'nije dostupan sudu'. Čl. 35 of the law, on a person who cannot be found, falls under st. 4 and is not claimed.

**Who is an accused**: a person with a confirmed charge (RS Zakon o krivičnom postupku čl. 20 tač. b). Čl. 30 also covers a suspect; the Constitution's words do not, so confirmation is a condition.

**An open term**: 'nije dostupan sudu', as in BIH-3761.

**Readings of 'suditi'** (`Reading`): `.finding`, the theorem's: proceedings in which a court establishes whether an accused did the act they are charged with. `.guilt`: only proceedings that can end in a conviction; then nothing collides
(`no_collision_if_guilt_only`). The second is stronger here than in BIH-3761: the criminal proceedings stand still, and this hearing ends in a ruling on property, not in a judgment.
-/

namespace BihLaw.Findings.Bih4055

open Bih3756 (unsettled prevails)
open Bih4051 (constSource)
open Bih4052 (lawSource)

/-- A hearing in which a court is to establish whether a person did an act defined as a criminal offence. -/
structure Case where
  /-- it is the confiscation hearing on the prosecutor's request of čl. 31 st. 1, not the main hearing of the criminal case -/
  confiscationHearing : Bool
  /-- a charge against the person has been confirmed -/
  accused : Bool
  /-- the court, after hearing the expert, found the person unable to take part because of a mental illness (čl. 30 st. 1 tač. 1, 32 st. 5) -/
  foundUnfit : Bool
  deriving Repr

inductive Conduct where
  | heldInAbsence
  | heldWithPerson
  | notHeld
  deriving Repr, DecidableEq

inductive Reading where
  | finding
  | guilt
  deriving Repr, DecidableEq

/-- 'nije dostupan sudu' (Constitution čl. 18 st. 4). -/
def unavailable : OpenTerm Case :=
  { term := "nije dostupan sudu", source := constSource "čl. 18 st. 4"
    decidedBy := "the court holding the hearing, and the Constitutional Court of Republika Srpska"
    why := "neither the Constitution nor the law says whether a person whose whereabouts are known but who is too ill to take part is available to the court" }

/-- Čl. 32 st. 5 with čl. 30 st. 1 tač. 1 and 33 st. 1 (quoted above): the hearing is held without the person. -/
def holdWithout : Norm Case Conduct :=
  { source := lawSource "čl. 32 st. 5"
    scope := fun s => s.confiscationHearing = true ∧ s.foundUnfit = true
    deontic := .duty fun _ c => c = .heldInAbsence }

/-- Constitution čl. 18 st. 3 (quoted above), with st. 4 as its exception. On the narrower reading a hearing that cannot end in a conviction is no trial. -/
def notInAbsence (r : Reading) : Norm Case Conduct :=
  { source := constSource "čl. 18 st. 3"
    scope := fun s => s.accused = true ∧ (r = .guilt → s.confiscationHearing = false)
    exceptions := [{ source := constSource "čl. 18 st. 4", holds := fun s => unavailable.Holds s }]
    deontic := .duty fun _ c => c ≠ .heldInAbsence }

def witness : Case := ⟨true, true, true⟩

theorem law_applies : holdWithout.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem const_applies (h : ¬ unavailable.Holds witness) : (notInAbsence .finding).applies witness := by
  refine ⟨⟨rfl, fun hr => Reading.noConfusion hr⟩, fun e he hh => ?_⟩
  cases he with
  | head => exact h hh
  | tail _ h => cases h

/-- The witness in words: after a charge of money laundering was confirmed the accused fell mentally ill and lies in a known clinic. The prosecutor asks for confiscation; the court finds the person unfit, must hold the hearing without them, and is to
establish there whether they did the act. If a person lying in a known clinic is not 'nije dostupan sudu', the Constitution forbids it. -/
theorem conflict (h : ¬ unavailable.Holds witness) : GenuineConflict holdWithout (notInAbsence .finding) :=
  ⟨witness, ⟨law_applies, const_applies h, fun _ hc => hc.2 hc.1⟩, unsettled rfl rfl id id⟩

theorem constitution_prevails (h : ¬ unavailable.Holds witness) : Prevails (notInAbsence .finding) holdWithout witness :=
  prevails rfl rfl rfl id id (const_applies h) law_applies

/-! ## Controls -/

/-- If the person is 'nije dostupan sudu', st. 4 lets the law provide for the case. -/
theorem no_collision_if_unavailable (r : Reading) (s : Case) (h : unavailable.Holds s) : ¬ Collide holdWithout (notInAbsence r) s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- If only proceedings that can end in a conviction are a trial, nothing collides. -/
theorem no_collision_if_guilt_only (s : Case) : ¬ Collide holdWithout (notInAbsence .guilt) s :=
  fun h => Bool.noConfusion ((h.2.1.1.2 rfl).symm.trans h.1.1.1)

/-- Before a charge is confirmed the person is a suspect, and čl. 18 st. 3 does not speak of them. -/
theorem no_collision_if_suspect (r : Reading) (s : Case) (h : s.accused = false) : ¬ Collide holdWithout (notInAbsence r) s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.1)

end BihLaw.Findings.Bih4055
