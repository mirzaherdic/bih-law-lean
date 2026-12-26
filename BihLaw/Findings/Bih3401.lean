import BihLaw.Findings.Bih2377

/-!
# BIH-3401: licence of an authorised organisation only for a seat in the Federation (FBiH rulebooks 23/21 čl. 6, 24/21 čl. 6) vs no different treatment in economic activity (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-2188. The rulebook side, its readings and the situation are those of BIH-2377 (`BihLaw/Findings/Bih2377.lean`), which sets it against the
Constitution of BiH.

**Modelling choices.**
* Who acts: the federal minister on an application for the licence. The conduct is whether it is issued.
* The seat is no listed ground. It counts only as 'svaka druga okolnost koja ima za svrhu ili posljedicu …', an open term (`otherCircumstance`). Not every
  condition for a licence is such a circumstance; that this one is has to be decided by a court.
* 'bilo kojem licu' is read as covering legal persons: čl. 6 tač. k names the relations 'između preduzeća i države'.
* The state law binds public bodies of the entities and private persons alike (čl. 2 st. 2, čl. 6).
* Čl. 5 excepts a difference with an objective and reasonable justification: an open term, so `conflict` assumes that it does **not** hold.
* Priority: two legal orders, the state law no constitution, and neither act has a clause that gives way. Čl. 24 st. 1 of the state law puts it before 'drugih
  zakona', in proceedings under it only; the rulebooks are no laws and the decision here is no such proceeding. So nothing settles the pair.
* Čl. 5 tač. a to h: none is about the seat of a company; tač. b speaks of the choice of an occupation, tač. e of citizenship.
-/

namespace BihLaw.Findings.Bih3401

open BihLaw BihLaw.Findings.Bih2377

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije", gazette := "Službeni glasnik BiH 59/09, 66/16", article := article }

/-- Čl. 2 st. 1. `Holds`: the seat of this applicant is such a circumstance, so that refusing for it is different treatment in the sense of the law. -/
def otherCircumstance : OpenTerm Application :=
  { term := "svaka druga okolnost koja ima za svrhu ili posljedicu da bilo kojem licu onemogući ili ugrožava"
    source := stateSource "čl. 2 st. 1"
    decidedBy := "the court in the suit of čl. 12, or the court reviewing the refusal"
    why := "the list of grounds is open and the law does not say which circumstances, the seat of a company among them, belong to it" }

/-- Čl. 5, first sentence. `Holds`: the refusal rests on an objective and reasonable justification. -/
def justified : OpenTerm Application :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti"
    source := stateSource "čl. 5"
    decidedBy := "the court in the suit of čl. 12, or the court reviewing the decision"
    why := "the law gives no measure of what is objective and reasonable, and the rulebooks state no reason for the condition" }

/-- Čl. 2 st. 1: 'svako različito postupanje uključujući svako isključivanje, ograničavanje …'; st. 2 and čl. 6 tač. k: 'obavljanja privredne djelatnosti, …
odnose između preduzeća i države'. Conditions encoded: nothing but a seat outside the Federation stands against the applicant, and the seat is a circumstance
of čl. 2 (open term). Exception: čl. 5. Then the minister may not refuse. -/
def equalTreatment : Norm Application Bool :=
  { source := stateSource "čl. 2 st. 1 i 2, čl. 6 tač. k"
    enacted := 20090805
    scope := fun s => s.companyOrInstitution = true ∧ s.seat ≠ .federation ∧ s.otherConditionsMet = true ∧ otherCircumstance.Holds s
    exceptions := [{ source := stateSource "čl. 5", holds := fun s => justified.Holds s }]
    deontic := .duty fun _ issued => issued = true }

theorem genuine_of_seatRule (src : Source) (d : Nat) (hj : src.jurisdiction = .fbih) (hg : Determined [otherCircumstance] banjaLuka)
    (h : ¬ justified.Holds banjaLuka) : GenuineConflict (seatRule src d) equalTreatment := by
  refine ⟨banjaLuka, ⟨Norm.applies_of_no_exceptions rfl trivial,
    ⟨⟨rfl, by decide, rfl, hg _ (List.mem_singleton.mpr rfl)⟩, ?_⟩, fun _ hc => Seat.noConfusion (hc.1 hc.2).2⟩, ?_⟩
  · intro e he hh
    cases List.mem_singleton.mp he
    exact h hh
  · exact unsettled_of_order_ne (by simp [seatRule, equalTreatment, stateSource, hj]) (fun h => h) (fun h => h)

/-- A company from Banja Luka that meets every other condition applies for the licence for work on safety at work. Čl. 6 of 23/21 has the minister refuse for
the seat alone; the state law forbids it, if the seat is a circumstance of čl. 2 and the refusal has no justification of čl. 5. -/
theorem conflict (hg : Determined [otherCircumstance] banjaLuka) (h : ¬ justified.Holds banjaLuka) :
    GenuineConflict organisations equalTreatment :=
  genuine_of_seatRule _ _ rfl hg h

/-- The same for the licence for expert findings on shorter hours (24/21). -/
theorem conflict_shorter_hours (hg : Determined [otherCircumstance] banjaLuka) (h : ¬ justified.Holds banjaLuka) :
    GenuineConflict shorterHours equalTreatment :=
  genuine_of_seatRule _ _ rfl hg h

/-- Where the condition is justified, čl. 5 takes the case out of the ban and nothing collides. -/
theorem no_collision_if_justified (s : Application) (h : justified.Holds s) : ¬ Collide organisations equalTreatment s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

/-- Where the seat is no circumstance of čl. 2, the state law does not apply. -/
theorem no_collision_if_no_ground (s : Application) (h : ¬ otherCircumstance.Holds s) : ¬ Collide organisations equalTreatment s :=
  fun hc => h hc.2.1.1.2.2.2

/-- The reading of čl. 6 not taken, as in BIH-2377: a mere power towards companies of the Federation. -/
theorem no_collision_if_enabling (s : Application) : ¬ Collide enablingOnly equalTreatment s :=
  fun hc => hc.2.1.1.2.1 hc.1.1.2

end BihLaw.Findings.Bih3401
