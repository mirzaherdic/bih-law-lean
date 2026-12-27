import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3871 (rejected): protective measure in a conditional sentence: not carried out (Brčko čl. 15 st. 1) vs carried out (st. 3)

Formalized in MH-103. Act: Zakon o prekršajima Brčko distrikta BiH (Službeni glasnik Brčko distrikta BiH 24/07, 6/12, 11/12, 29/16, 6/22; the corpus's
consolidation, not an official one). The same text in the RS law: BIH-3870.

* Čl. 15 st. 1: 'Uslovnom osudom sud okrivljenom utvrđuje novčanu kaznu, odnosno zaštitnu mjeru i istovremeno određuje da se te sankcije neće izvršiti …'
* St. 3: 'Zaštitne mjere izrečene uz uslovnu osudu izvršavaju se.'
* Čl. 16 st. 1 speaks of the time 'za koji je odloženo izvršenje kazne, odnosno zaštitne mjere'; st. 2: the court will 'izreći … kaznu odnosno zaštitnu mjeru za
  ranije izvršeni i za novi prekršaj, uzimajući kaznu, odnosno zaštitnu mjeru iz opozvane odluke kao već utvrđenu'.
* Čl. 19 st. 1: 'Sud može rješenjem o prekršaju okrivljenom izreći jednu ili više zaštitnih mjera.'

**Reading taken.** The two paragraphs are about two ways a measure can stand in the ruling. St. 1 has the court only *determine* ('utvrđuje') a penalty or a
measure and suspend it; after a revocation it is taken as 'već utvrđenu' and only then imposed ('izreći'). St. 3 is about a measure *imposed* ('izrečene')
beside the conditional sentence, which the court may do under čl. 19 st. 1. The first is not carried out while the
condition is kept, the second is. So every provision keeps a use. This is an inference from the verbs: the act does not say when the court is to take
which way (a choice left to it), nor that the ruling must name it.

**Readings not taken.**
* Every measure in a conditional sentence is one 'izrečena uz' it, and st. 1 is taken for measures by itself: the collision is genuine
  (`conflict_if_same_measure`). Then st. 1 or st. 3 is broken for every such measure, and the difference in the verbs means nothing.
* St. 3 is an exception of st. 1 as a whole, which keeps the penalties: it is narrower and prevails (`settled_if_exception`). The words of st. 1 on
  measures would then have no use.

Treatment for addiction (čl. 23) is a condition of the conditional sanction with its own rule, and is outside the situations.
-/

namespace BihLaw.Findings.Bih3871

open BihLaw

inductive Kind where
  | penalty
  | measure
  deriving DecidableEq, Repr

/-- How the ruling with the conditional sentence deals with the sanction. -/
inductive Mode where
  /-- 'utvrđuje': determined and suspended (st. 1) -/
  | determined
  /-- 'izrečena uz': imposed beside the conditional sentence (st. 3) -/
  | imposedBeside
  deriving DecidableEq, Repr

/-- A sanction in a ruling with a conditional sentence, during the probation period, the condition being kept. -/
structure Sanction where
  kind : Kind
  mode : Mode
  deriving DecidableEq, Repr

inductive Conduct where
  | carriedOut
  | notCarriedOut
  deriving DecidableEq, Repr

def zp (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o prekršajima Brčko distrikta BiH",
    gazette := "Službeni glasnik Brčko distrikta BiH 24/07, 6/12, 11/12, 29/16, 6/22", article }

/-- Čl. 15 st. 1 (quoted above). Conditions encoded: a penalty or a measure determined by the conditional sentence; the period runs and the condition is
kept (the type). Compliant: it is not carried out. -/
def suspended : Norm Sanction Conduct :=
  { source := zp "čl. 15 st. 1", scope := fun x => x.mode = .determined, deontic := .duty fun _ c => c = .notCarriedOut }

/-- Čl. 15 st. 3 (quoted above). Conditions encoded: a protective measure; imposed beside the conditional sentence. Compliant: it is carried out. -/
def carriedOut : Norm Sanction Conduct :=
  { source := zp "čl. 15 st. 3", scope := fun x => x.kind = .measure ∧ x.mode = .imposedBeside, deontic := .duty fun _ c => c = .carriedOut }

/-- No measure is under both paragraphs. -/
theorem not_genuine : ¬ GenuineConflict suspended carriedOut := by
  rintro ⟨x, hg⟩
  have h₁ : x.mode = .determined := hg.1.1.1
  have h₂ : x.mode = .imposedBeside := hg.1.2.1.1.2
  exact Mode.noConfusion (h₁.symm.trans h₂)

/-- Both paragraphs keep a use for measures. -/
theorem both_used : suspended.applies ⟨.measure, .determined⟩ ∧ carriedOut.applies ⟨.measure, .imposedBeside⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩⟩

/-- St. 3 for every measure in a conditional sentence. -/
def carriedOutAny : Norm Sanction Conduct := { carriedOut with scope := fun x => x.kind = .measure }

/-- St. 1 for measures alone, every one in a conditional sentence. -/
def suspendedMeasure : Norm Sanction Conduct := { suspended with scope := fun x => x.kind = .measure }

/-- St. 1 as a whole, for everything in a conditional sentence. -/
def suspendedAny : Norm Sanction Conduct := { suspended with scope := fun _ => True }

/-- Control: a driving ban of three months in a conditional sentence, if both paragraphs reach every such measure. -/
theorem conflict_if_same_measure : GenuineConflict suspendedMeasure carriedOutAny :=
  ⟨⟨.measure, .determined⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => Conduct.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: st. 3 as an exception of st. 1 as a whole. -/
theorem settled_if_exception : Settled carriedOutAny suspendedAny :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨.penalty, .determined⟩, trivial, fun e => Kind.noConfusion e⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3871
