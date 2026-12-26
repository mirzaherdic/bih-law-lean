import BihLaw.Findings.Bih2381

/-!
# BIH-3404: persons with changed working capacity who can do the work may not do the licensed work (FBiH rulebooks 23/21 čl. 12 st. 2, 24/21 čl. 9) vs no different treatment by disability in access to employment (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-2188. The rulebook side and the situation are those of BIH-2381 (`BihLaw/Findings/Bih2381.lean`), which sets it against the FBiH Zakon o
radu. The conflict rests on the same open reading of the rulebooks (`anyRight`): that 'uvjete za sticanje prava iz penzijsko-invalidskog osiguranja' covers
every right of the insurance. On the narrow reading nothing collides (`no_collision_narrow`).

**Modelling choices.**
* Who acts: an authorised organisation, as employer, choosing a person for the licensed work. The conduct is whether the person is given it.
* 'invaliditet' is a listed ground (čl. 2 st. 1), but the state law does not define it and does not list the state of health. So only changed working capacity is
  used: the pension law counts it as 'invalidnost' (čl. 48 st. 1). A physical impairment that caused no 'invalidnost' (čl. 67 st. 1), the witness of
  BIH-2381, is left out.
* Such a person can work full time at another job that suits them (pension law čl. 48 st. 2). `chosenButForBar` includes that the licensed work is such a job
  and does not endanger the capacity left (FBiH Zakon o zaštiti na radu čl. 70 st. 3).
* The state law binds public bodies of the entities and private persons alike (čl. 2 st. 2, čl. 6).
* Čl. 5 excepts a difference with an objective and reasonable justification: an open term, so `conflict` assumes that it does **not** hold.
* Priority: two legal orders, the state law no constitution, and neither act has a clause that gives way. Čl. 24 st. 1 of the state law puts it before 'drugih
  zakona', in proceedings under it only; the rulebooks are no laws and the decision here is no such proceeding. So nothing settles the pair.
* Čl. 5 tač. b (a determining requirement of the occupation) is a second exception and open term. Tač. f does not except the refusal: it covers adaptations in
  favour of persons with a disability, and orders employers to make them.
-/

namespace BihLaw.Findings.Bih3404

open BihLaw BihLaw.Findings.Bih2381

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

/-- Čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje, ograničavanje … invaliditet'; čl. 6 tač. a: 'pristup zaposlenju, zanimanju i
samozapošljavanju'. Conditions encoded: the person would be chosen but for the bar, and nothing but a right that rests on changed working capacity brings the
person under it. Exceptions: čl. 5. Then the work may not be refused. -/
def equalTreatment : Norm Person Bool :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 6 tač. a"
    enacted := 20090805
    scope := fun p => p.chosenButForBar = true ∧ p.changedCapacity = true ∧ p.pensionOrEndOfWork = false ∧ p.familyPension = false ∧
      p.otherwiseBarred = false
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => justified.Holds s },
      { source := stateSource "čl. 5 tač. b", holds := fun s => determiningRequirement.Holds s }]
    deontic := .duty fun _ given => given = true }

/-- A chemist who, after an illness, may no longer work in production but can do the licensed testing full time, and would be chosen but for the bar. -/
def tester : Person :=
  { pensionOrEndOfWork := false, impairmentPercent := 0, causedByWork := false, changedCapacity := true, familyPension := false
    otherwiseBarred := false, chosenButForBar := true }

theorem genuine_of_workBar (src : Source) (d : Nat) (ho : src.jurisdiction = .fbih) (hw : Determined [anyRight] tester)
    (hj : ¬ justified.Holds tester) (hr : ¬ determiningRequirement.Holds tester) : GenuineConflict (workBar src d) equalTreatment := by
  refine ⟨tester, ⟨Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl ⟨hw _ (List.mem_singleton.mpr rfl), Or.inl (Or.inr rfl)⟩)),
    ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, ?_⟩, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩, ?_⟩
  · intro e he hh
    simp only [equalTreatment, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact hj hh
    · exact hr hh
  · exact unsettled_of_order_ne (by simp [workBar, equalTreatment, stateSource, ho]) (fun h => h) (fun h => h)

/-- If the bar covers every right of the insurance, the rulebook has the organisation refuse the chemist because of the changed working capacity; the state law
forbids it, unless čl. 5 excepts it. -/
theorem conflict (hw : Determined [anyRight] tester) (hj : ¬ justified.Holds tester) (hr : ¬ determiningRequirement.Holds tester) :
    GenuineConflict organisations equalTreatment :=
  genuine_of_workBar _ _ rfl hw hj hr

/-- The same for expert findings on shorter hours (24/21). -/
theorem conflict_shorter_hours (hw : Determined [anyRight] tester) (hj : ¬ justified.Holds tester)
    (hr : ¬ determiningRequirement.Holds tester) : GenuineConflict shorterHours equalTreatment :=
  genuine_of_workBar _ _ rfl hw hj hr

/-- On the narrow reading nothing collides: whoever the state law protects here is not barred. -/
theorem no_collision_narrow (src : Source) (d : Nat) (p : Person) (hn : ¬ anyRight.Holds p) : ¬ Collide (workBar src d) equalTreatment p := by
  intro ⟨hb, hd, _⟩
  obtain ⟨_, _, h1, _, h3⟩ := hd.1
  rcases hb.1 with h | h | h
  · exact Bool.noConfusion (h.symm.trans h1)
  · exact hn h.1
  · exact Bool.noConfusion (h.symm.trans h3)

/-- Where čl. 5 excepts the refusal, on either ground, nothing collides. -/
theorem no_collision_if_excepted (p : Person) (h : justified.Holds p ∨ determiningRequirement.Holds p) :
    ¬ Collide organisations equalTreatment p := by
  rcases h with h | h
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_self .., h⟩
  · exact not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), h⟩

end BihLaw.Findings.Bih3404
