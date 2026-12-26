import BihLaw.Defeasible

/-!
# BIH-3165 (rejected): a woman may not be employed underground in a mine (FBiH Zakon o radu čl. 59) vs no different treatment by sex in access to employment (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-2188. Rejected: the Zakon o radu gives way itself (`settled`, `not_genuine`).

**Čl. 1 of the Zakon o radu.** 'Ovim zakonom uređuje se … druga pitanja iz radnog odnosa, ako drugim zakonom ili međunarodnim ugovorom nije drugačije
određeno.' Read as giving way to the state law:
* The words name any other law, without the 'posebni' the act uses where it means a special law (čl. 68, 158), and set treaties beside it, which are general.
* The state law speaks of employment itself (čl. 6 tač. a), binds private employers (čl. 2 st. 2), and expects other laws to differ from it (čl. 24).
* Where the state law forbids the difference, it determines the matter 'drugačije'. Where its čl. 5 excepts the difference, it forbids nothing and nothing
  collides. Either way no genuine conflict is left.
* BIH-1320 (MH-1001) read the clause as not reaching a cantonal labour law, because the federal law names 'propisom kantona' where it gives way to a canton and
  the cantonal law copies the clause. Neither ground holds for a state law.
The clause is general and does not name the state law, so this is a reading; `genuine_if_not_yielding` shows what rests on it.

Modelling choice. Who acts: the employer that runs the mine, on an application for a job. The conduct is whether the person is employed on it.
-/

namespace BihLaw.Findings.Bih3165

open BihLaw

/-- The job applied for. -/
inductive Job where
  /-- 'na poslovima pod zemljom (u rudnicima)', none of the exceptions of čl. 59 -/
  | underground
  /-- 'na rukovodećem mjestu koje ne zahtijeva fizički rad ili u službama zdravstvene i socijalne zaštite', training, or occasional entry without physical work -/
  | exceptedUnderground
  | surface
  deriving Repr, DecidableEq

structure Application where
  woman : Bool
  job : Job
  /-- The person meets every condition of the job and would be chosen if sex did not count. -/
  chosenButForSex : Bool
  deriving Repr

def labourSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article := article }

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije", gazette := "Službeni glasnik BiH 59/09, 66/16", article := article }

/-- Čl. 5, first sentence. `Holds`: the refusal rests on an objective and reasonable justification. -/
def justified : OpenTerm Application :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := stateSource "čl. 5"
    decidedBy := "the court in the suit of čl. 12"
    why := "the law gives no measure of what is objective and reasonable" }

/-- Čl. 5 tač. b, with the legitimate aim and the proportion its second sentence asks for. `Holds`: all of these are met. -/
def determiningRequirement : OpenTerm Application :=
  { term := "takvo obilježje predstavlja stvarni i određujući uslov u pogledu izbora zvanja"
    source := stateSource "čl. 5 tač. b"
    decidedBy := "the court in the suit of čl. 12"
    why := "whether the nature of the work makes the characteristic decisive, for a legitimate aim and in proportion to it, is a judgment" }

/-- Čl. 59: 'Žena ne može biti zaposlena na poslovima pod zemljom (u rudnicima), osim u slučaju ako …'. The exceptions are the job `exceptedUnderground`, kept
in one article with the ban. Priority: čl. 1 gives way to another law. -/
def mineBan : Norm Application Bool :=
  { source := labourSource "čl. 59"
    enacted := 20160414
    scope := fun s => s.woman = true ∧ s.job = .underground
    yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o radu"
    deontic := .duty fun _ employed => employed = false }

/-- Čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje … spola'; čl. 6 tač. a: 'pristup zaposlenju'. Conditions encoded: a woman who would
be chosen if sex did not count. Exceptions: čl. 5, first sentence and tač. b. Tač. a covers 'privremene posebne mjere' only, and čl. 59 is not temporary. -/
def equalTreatment : Norm Application Bool :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 6 tač. a"
    enacted := 20090805
    scope := fun s => s.woman = true ∧ s.chosenButForSex = true
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => justified.Holds s },
      { source := stateSource "čl. 5 tač. b", holds := fun s => determiningRequirement.Holds s }]
    deontic := .duty fun _ employed => employed = true }

/-- The Zakon o radu gives way by its own clause, and no rule points the other way. -/
theorem settled : Settled equalTreatment mineBan := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, by decide⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; decide)
    · exact absurd h (by decide)
    · exact h

/-- The two norms are in no genuine conflict in any case. -/
theorem not_genuine : ¬ GenuineConflict mineBan equalTreatment :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- A trained miner, a woman, who applies for physical work at the coal face. -/
def miner : Application := { woman := true, job := .underground, chosenButForSex := true }

/-- Control: if čl. 1 did not give way to the state law, the pair would be a genuine conflict unless čl. 5 excepts the ban. The rejection rests on čl. 1. -/
theorem genuine_if_not_yielding (hj : ¬ justified.Holds miner) (hr : ¬ determiningRequirement.Holds miner) :
    GenuineConflict { mineBan with yields := fun _ => False } equalTreatment := by
  refine ⟨miner, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨rfl, rfl⟩, ?_⟩,
    fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro e he hh
  simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact hj hh
  · exact hr hh

end BihLaw.Findings.Bih3165
