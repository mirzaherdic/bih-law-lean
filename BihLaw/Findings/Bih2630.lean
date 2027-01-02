import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2630: child born of wartime rape, abandoned after birth, with a final judgment: the file on the abandonment is enclosed (rulebook 5/24 čl. 6 st. 4) vs only the listed papers and the judgment are (st. 5)

Formalized in MH-3071.

Pravilnik o radu Komisije za davanje stručnog mišljenja … (Službene novine Federacije BiH 5/24), čl. 6, on what the municipal body sends the Commission with form Z1 for a child of the special category:
* st. 2: 'Minimum dokumentacije koja se prilaže uz Obrazac Z1 čine dokumenti navedeni u stavu (1) tač. a), b), c), d) i e) ovog člana.'
* st. 3: for a child 'koje je napušteno poslije rođenja, nadležni centar za socijalni rad ima obavezu da Komisiji ustupi dokumentaciju koja se odnosi na napuštanje djeteta i/ili činjenice o okolnostima rađanja djeteta …'
* st. 4: 'Minimum dokumentacije koja se prilaže uz Obrazac Z1 ukoliko je dijete napušteno poslije rođenja čine dokumenti navedeni u stavu (1) tač. a), b), c) i dokumentacija iz stava (3) ovog člana, koju nadležni
  općinski organ osigurava po službenoj dužnosti.'
* st. 5: 'Ukoliko postoji pravosnažna sudska presuda, uz Obrazac Z1 dostavljaju se samo dokumenti navedeni u tač. a), b), c) i d) stava (1) ovog člana i kopija pravosnažne sudske presude.'

Readings the proof rests on, each with the other one as a control.
* 'Samo' limits what is enclosed; it does not only free from further papers (`no_collision_if_samo_frees`).
* St. 4 and st. 5 are compared as they stand, each with its own condition. If st. 2 and 4 are one rule on the minimum, for children abandoned or not, st. 5 is the narrower rule and prevails (`settled_if_one_minimum`).

Modelling choices: the situation is a request for a child's status, in which the centre has papers on the abandonment if there was one. Of the papers only those in dispute are modelled: the file on the abandonment and the
judgment. Items a) to c) are in both lists, and st. 4 does not forbid item d).
-/

namespace BihLaw.Findings.Bih2630

open BihLaw

/-- A request for the status of a child of the special category. -/
structure Child where
  /-- 'napušteno poslije rođenja' -/
  abandoned : Bool
  /-- 'postoji pravosnažna sudska presuda' -/
  finalJudgment : Bool
  deriving DecidableEq, Repr

/-- What is enclosed with form Z1. -/
structure Enclosed where
  abandonmentFile : Bool
  judgment : Bool
  deriving DecidableEq, Repr

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o radu Komisije za davanje stručnog mišljenja radi utvrđivanja statusa posebne kategorije civilnih žrtava rata",
    gazette := "Službene novine Federacije BiH 5/24", article }

/-- Čl. 6 st. 4 with st. 3 (quoted above). Condition: the child was abandoned after birth. Compliant: the file on it is enclosed. -/
def minimumAbandoned : Norm Child Enclosed :=
  { source := source "čl. 6 st. 4"
    enacted := 20240127
    scope := fun s => s.abandoned = true
    deontic := .duty fun _ c => c.abandonmentFile = true }

/-- Čl. 6 st. 5 (quoted above). Condition: a final judgment exists. Compliant: the judgment is enclosed, the file on the abandonment is not. -/
def onlyJudgment : Norm Child Enclosed :=
  { source := source "čl. 6 st. 5"
    enacted := 20240127
    scope := fun s => s.finalJudgment = true
    deontic := .duty fun _ c => c.judgment = true ∧ c.abandonmentFile = false }

theorem clash (s : Child) : Deontic.Clash minimumAbandoned.deontic onlyJudgment.deontic s :=
  fun _ h => Bool.noConfusion (h.1.symm.trans h.2.2)

/-- The two conditions cross: a child may be abandoned without a judgment, and a judgment may exist for a child who was not. -/
theorem unsettled : ¬ Settled minimumAbandoned onlyJudgment ∧ ¬ Settled onlyJudgment minimumAbandoned :=
  unsettled_within_act_of_incomparable rfl
    (fun h => Bool.noConfusion (h.1 { abandoned := true, finalJudgment := false } rfl))
    (fun h => Bool.noConfusion (h.1 { abandoned := false, finalJudgment := true } rfl))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

def witness : Child := { abandoned := true, finalJudgment := true }

/-- A person was given up at birth in 1993, and a judgment of 2010 on the rape is final. By st. 4 the body encloses the file on the abandonment; by st. 5 it encloses only the listed papers and the judgment. Neither
paragraph is the narrower one and they are of one day, so no rule decides. -/
theorem conflict : GenuineConflict minimumAbandoned onlyJudgment :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, clash witness⟩, unsettled⟩

/-- Control, the other reading of 'samo': no further paper is needed, and more may be enclosed. -/
def judgmentSuffices : Norm Child Enclosed := { onlyJudgment with deontic := .duty fun _ c => c.judgment = true }

theorem no_collision_if_samo_frees (s : Child) : ¬ Collide minimumAbandoned judgmentSuffices s :=
  fun h => h.2.2 { abandonmentFile := true, judgment := true } ⟨rfl, rfl⟩

/-- Control, st. 2 and 4 read as one rule on the minimum: every request has one, and for an abandoned child it takes in the file on the abandonment. -/
def oneMinimum : Norm Child Enclosed :=
  { minimumAbandoned with
    scope := fun _ => True
    deontic := .duty fun s c => s.abandoned = true → c.abandonmentFile = true }

theorem settled_if_one_minimum : Settled onlyJudgment oneMinimum :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { abandoned := true, finalJudgment := false }, trivial, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2630
