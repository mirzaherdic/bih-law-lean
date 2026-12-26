import BihLaw.Findings.Bih2378

/-!
# BIH-3402: a worker registered for insurance through employment in Republika Srpska may not do the licensed work (FBiH rulebooks 23/21 čl. 12 st. 2, 24/21 čl. 9) vs no different treatment in access to an occupation (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-2188. The rulebook side, its readings and the situation are those of BIH-2378 (`BihLaw/Findings/Bih2378.lean`), which sets it against the
Constitution of BiH.

**Modelling choices.**
* Who acts: the federal minister on an application that names the specialist. Refusing it for the specialist's insurance shuts the specialist out of the work.
* The place of insurance is no listed ground. It counts only as 'svaka druga okolnost koja ima za svrhu ili posljedicu …', an open term (`otherCircumstance`).
  Indirect discrimination by ethnic or national origin (čl. 3 st. 2) would need facts no text here gives, and is not used.
* The state law binds public bodies of the entities and private persons alike (čl. 2 st. 2, čl. 6).
* Čl. 5 excepts a difference with an objective and reasonable justification: an open term, so `conflict` assumes that it does **not** hold.
* Priority: two legal orders, the state law no constitution, and neither act has a clause that gives way. Čl. 24 st. 1 of the state law puts it before 'drugih
  zakona', in proceedings under it only; the rulebooks are no laws and the decision here is no such proceeding. So nothing settles the pair.
* Čl. 5 tač. b (a determining requirement of the occupation) is a second exception and open term. The other items do not touch the place of insurance.
-/

namespace BihLaw.Findings.Bih3402

open BihLaw BihLaw.Findings.Bih2378

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije", gazette := "Službeni glasnik BiH 59/09, 66/16", article := article }

/-- Čl. 2 st. 1. `Holds`: insurance through employment in Republika Srpska is such a circumstance for this specialist. -/
def otherCircumstance : OpenTerm Application :=
  { term := "svaka druga okolnost koja ima za svrhu ili posljedicu da bilo kojem licu onemogući ili ugrožava"
    source := stateSource "čl. 2 st. 1"
    decidedBy := "the court in the suit of čl. 12, or the court reviewing the refusal"
    why := "the list of grounds is open and the law does not say which circumstances, the entity of insurance among them, belong to it" }

/-- Čl. 5, first sentence. `Holds`: the refusal rests on an objective and reasonable justification. -/
def justified : OpenTerm Application :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := stateSource "čl. 5"
    decidedBy := "the court in the suit of čl. 12, or the court reviewing the decision"
    why := "the law gives no measure of what is objective and reasonable, and the rulebooks state no reason for the condition" }

/-- Čl. 5 tač. b, with the legitimate aim and the proportion its second sentence asks for. `Holds`: all of these are met. -/
def determiningRequirement : OpenTerm Application :=
  { term := "takvo obilježje predstavlja stvarni i određujući uslov u pogledu izbora zvanja"
    source := stateSource "čl. 5 tač. b"
    decidedBy := "the court in the suit of čl. 12, or the court reviewing the decision"
    why := "whether the nature of the work makes the characteristic decisive, for a legitimate aim and in proportion to it, is a judgment" }

/-- Čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje, ograničavanje …'; čl. 6 tač. a: 'pristup zaposlenju, zanimanju i
samozapošljavanju'. Conditions encoded: only the insurance in Republika Srpska stands against the application, and it is a circumstance of čl. 2 (open term).
Exceptions: čl. 5. Then the minister may not refuse. -/
def equalTreatment : Norm Application Bool :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 6 tač. a"
    enacted := 20090805
    scope := fun s => s.registration.republikaSrpska = true ∧ s.otherwiseBarred = false ∧ s.specialistQualified = true ∧
      s.otherConditionsMet = true ∧ otherCircumstance.Holds s
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => justified.Holds s },
      { source := stateSource "čl. 5 tač. b", holds := fun s => determiningRequirement.Holds s }]
    deontic := .duty fun _ issued => issued = true }

theorem genuine_of_insuranceRule (src : Source) (d : Nat) (ho : src.jurisdiction = .fbih) (hg : Determined [otherCircumstance] specialist)
    (hj : ¬ justified.Holds specialist) (hr : ¬ determiningRequirement.Holds specialist) :
    GenuineConflict (insuranceRule src d) equalTreatment := by
  refine ⟨specialist, ⟨Norm.applies_of_no_exceptions rfl trivial,
    ⟨⟨rfl, rfl, rfl, rfl, hg _ (List.mem_singleton.mpr rfl)⟩, ?_⟩, fun _ hc => (hc.1 hc.2).1 (Or.inr rfl)⟩, ?_⟩
  · intro e he hh
    simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact hj hh
    · exact hr hh
  · exact unsettled_of_order_ne (by simp [insuranceRule, equalTreatment, stateSource, ho]) (fun h => h) (fun h => h)

/-- An organisation names a specialist in occupational medicine who has a part-time job in each entity. The rulebook has the minister refuse the licence because
of the job in Republika Srpska; the state law forbids it, if that is a circumstance of čl. 2 and čl. 5 excepts nothing. -/
theorem conflict (hg : Determined [otherCircumstance] specialist) (hj : ¬ justified.Holds specialist)
    (hr : ¬ determiningRequirement.Holds specialist) : GenuineConflict organisations equalTreatment :=
  genuine_of_insuranceRule _ _ rfl hg hj hr

/-- The same for the licence for expert findings on shorter hours (24/21). -/
theorem conflict_shorter_hours (hg : Determined [otherCircumstance] specialist) (hj : ¬ justified.Holds specialist)
    (hr : ¬ determiningRequirement.Holds specialist) : GenuineConflict shorterHours equalTreatment :=
  genuine_of_insuranceRule _ _ rfl hg hj hr

/-- Where čl. 5 excepts the refusal, on either ground, nothing collides. -/
theorem no_collision_if_excepted (s : Application) (h : justified.Holds s ∨ determiningRequirement.Holds s) :
    ¬ Collide organisations equalTreatment s := by
  rcases h with h | h
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_self .., h⟩
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), h⟩

/-- Where the place of insurance is no circumstance of čl. 2, the state law does not apply. -/
theorem no_collision_if_no_ground (s : Application) (h : ¬ otherCircumstance.Holds s) : ¬ Collide organisations equalTreatment s :=
  fun hc => h hc.2.1.1.2.2.2.2

end BihLaw.Findings.Bih3402
