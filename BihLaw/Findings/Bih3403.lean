import BihLaw.Findings.Bih2380

/-!
# BIH-3403: persons who meet the conditions for an old-age pension may not do the licensed work (FBiH rulebooks 23/21 čl. 12 st. 2, 24/21 čl. 9) vs no different treatment by age in access to employment (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-2188. The rulebook side, the situation and the meaning of 'due to age' (`DueToAge`) are those of BIH-2380
(`BihLaw/Findings/Bih2380.lean`), which sets it against the FBiH Zakon o radu.

**Modelling choices.**
* Who acts: an authorised organisation, as employer, choosing a person for the licensed work. The conduct is whether the person is given it.
* 'starosna dob' is a listed ground (čl. 2 st. 1) and access to employment and occupation a listed field (čl. 6 tač. a).
* The state law binds public bodies of the entities and private persons alike (čl. 2 st. 2, čl. 6).
* Čl. 5 excepts a difference with an objective and reasonable justification: an open term, so `conflict` assumes that it does **not** hold.
* Priority: two legal orders, the state law no constitution, and neither act has a clause that gives way. Čl. 24 st. 1 of the state law puts it before 'drugih
  zakona', in proceedings under it only; the rulebooks are no laws and the decision here is no such proceeding. So nothing settles the pair.
* Čl. 5 tač. b (a determining requirement of the occupation) is a second exception and open term.
* Čl. 5 tač. d excepts measures that 'određuju maksimalnu starosnu dob najprimjereniju za prekid radnog odnosa i određuju starosnu dob kao uslov za
  penzionisanje'. The rulebooks do neither: they end no contract and grant no pension, but borrow those ages to bar a person from a kind of work. The item is
  therefore not met by any case of the model. A court that read it as covering every measure tied to those ages, for a legitimate aim and in proportion,
  would find no discrimination (`no_collision_if_wide_retirement_item`).
-/

namespace BihLaw.Findings.Bih3403

open BihLaw BihLaw.Findings.Bih2380

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije", gazette := "Službeni glasnik BiH 59/09, 66/16", article := article }

/-- Čl. 5, first sentence. `Holds`: the refusal rests on an objective and reasonable justification. -/
def justified : OpenTerm Person :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := stateSource "čl. 5"
    decidedBy := "the court in the suit of čl. 12, or the court reviewing the decision"
    why := "the law gives no measure of what is objective and reasonable, and the rulebooks state no reason for the condition" }

/-- Čl. 5 tač. b, with the legitimate aim and the proportion its second sentence asks for. `Holds`: all of these are met. -/
def determiningRequirement : OpenTerm Person :=
  { term := "takvo obilježje predstavlja stvarni i određujući uslov u pogledu izbora zvanja"
    source := stateSource "čl. 5 tač. b"
    decidedBy := "the court in the suit of čl. 12, or the court reviewing the decision"
    why := "whether the nature of the work makes the characteristic decisive, for a legitimate aim and in proportion to it, is a judgment" }

/-- Čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje, ograničavanje … starosna dob'; čl. 6 tač. a: 'pristup zaposlenju, zanimanju i
samozapošljavanju'. Conditions encoded: the person would be chosen but for the bar, and is barred because of age. Exceptions: čl. 5. Then the work may not be
refused. -/
def equalTreatment : Norm Person Bool :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 6 tač. a"
    enacted := 20090805
    scope := fun p => p.chosenButForBar = true ∧ DueToAge p
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => justified.Holds s },
      { source := stateSource "čl. 5 tač. b", holds := fun s => determiningRequirement.Holds s }]
    deontic := .duty fun _ given => given = true }

theorem genuine_of_workBar (src : Source) (d : Nat) (ho : src.jurisdiction = .fbih) (hj : ¬ justified.Holds engineer)
    (hr : ¬ determiningRequirement.Holds engineer) : GenuineConflict (workBar src d) equalTreatment := by
  refine ⟨engineer, ⟨Norm.applies_of_no_exceptions rfl engineer_barred, ⟨⟨rfl, engineer_due_to_age⟩, ?_⟩,
    fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩, ?_⟩
  · intro e he hh
    simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact hj hh
    · exact hr hh
  · exact unsettled_of_order_ne (by simp [workBar, equalTreatment, stateSource, ho]) (fun h => h) (fun h => h)

/-- An engineer of 66 with 20 years of insurance seeks the licensed work and would have it at 50. The rulebook has the organisation refuse; the state law
forbids refusing for age, unless čl. 5 excepts it. -/
theorem conflict (hj : ¬ justified.Holds engineer) (hr : ¬ determiningRequirement.Holds engineer) :
    GenuineConflict organisations equalTreatment :=
  genuine_of_workBar _ _ rfl hj hr

/-- The same for expert findings on shorter hours (24/21). -/
theorem conflict_shorter_hours (hj : ¬ justified.Holds engineer) (hr : ¬ determiningRequirement.Holds engineer) :
    GenuineConflict shorterHours equalTreatment :=
  genuine_of_workBar _ _ rfl hj hr

/-- Where čl. 5 excepts the refusal, on either ground, nothing collides. -/
theorem no_collision_if_excepted (p : Person) (h : justified.Holds p ∨ determiningRequirement.Holds p) :
    ¬ Collide organisations equalTreatment p := by
  rcases h with h | h
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_self .., h⟩
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), h⟩

/-- The reading of čl. 5 tač. d not taken: it excepts every measure tied to the age for a pension. -/
def wideRetirementItem : Exception Person :=
  { source := stateSource "čl. 5 tač. d", holds := OldAgePension }

/-- On that reading nobody barred for the old-age pension is protected, and the refusal of the engineer collides with nothing. -/
theorem no_collision_if_wide_retirement_item (p : Person) (h : OldAgePension p) :
    ¬ Collide organisations { equalTreatment with exceptions := wideRetirementItem :: equalTreatment.exceptions } p :=
  not_collide_of_defeated_right ⟨wideRetirementItem, List.mem_cons_self .., h⟩

end BihLaw.Findings.Bih3403
