import BihLaw.Defeasible

/-!
# BIH-3050: a foreigner with temporary residence who has applied in BiH for residence on another ground: may stay until the final decision (state Zakon o strancima čl. 82 st. 7) vs must leave when the residence expires (rulebook čl. 25 st. 4)

Formalized in MH-2119.

**The law**, čl. 82 st. 7: 'Stranac koji je podnio zahtjev za odobrenje ili produženje privremenog boravka na teritoriji BiH može ostati u BiH do donošenja konačne odluke o njegovom zahtjevu.' Čl. 83 st. 2 says the same of the certificate of the application, 'koja mu omogućava boravak u BiH do donošenja
konačne odluke'. Neither makes a difference by ground, and an extension is possible only on the same ground (čl. 48 st. 5), so an application on another ground is one 'za odobrenje'.

**The rulebook**, čl. 25 st. 4: 'U slučaju da stranac traži odobrenje privremenog boravka po nekom drugom osnovu istekom važnosti privremenog boravka dužan je napustiti teritoriju BiH, a zahtjev za odobrenje boravka podnijeti u skladu sa st. (1) i (2) ovog člana.' St. 1 is filing at the Service, st. 2 abroad.

**Doubt 1: only a foreigner who has not applied yet?** The words 'a zahtjev … podnijeti' could mean that the application comes after the departure. Not taken: 'traži odobrenje' is how both acts speak of someone who has applied (law čl. 49 st. 1 tač. b, 'perioda na koji traži odobrenje'; rulebook čl. 32 st. 1);
st. 4 makes no exception for a pending application and sends to st. 1 too, filing inside BiH; and whoever has no application pending must leave at the expiry anyway, so for that person st. 4 would order nothing new. An inference; no clause decides it. `no_collision_if_not_yet_applied` is the control.

**Doubt 2: may the application be filed in BiH?** Čl. 82 st. 3 limits filing inside BiH only for the first residence, to holders of a Visa D and nationals of visa-free states. Čl. 50 st. 7 lets an adult with three years on family reunification file a separate application on another ground. The witness is moreover
a national of a visa-free state, who may file in BiH even if the application counted as a first one. Čl. 82 st. 7 itself asks only that the application was filed on the territory of BiH.

**Priority.** A bylaw against its law: neither *specialis* nor *posterior* reaches across ranks; the law is the norm to apply (`law_prevails`).
-/

namespace BihLaw.Findings.Bih3050

open BihLaw

/-- A foreigner in BiH whose temporary residence is approved on some ground. -/
structure Foreigner where
  /-- temporary residence was approved ('privremeni boravak') -/
  hadResidence : Bool
  /-- its period has expired ('istekom važnosti privremenog boravka') -/
  expired : Bool
  /-- the foreigner wants residence on another ground -/
  otherGround : Bool
  /-- an application for approval or extension has been filed on the territory of BiH -/
  appliedInBiH : Bool
  /-- the decision on it is final ('konačna') -/
  finalDecision : Bool
  /-- national of a visa-free state (čl. 82 st. 3 tač. b) -/
  visaFree : Bool
  /-- adult, three years without a break on family reunification (čl. 50 st. 7) -/
  threeYearsFamily : Bool
  deriving Repr

inductive Conduct where
  | stays
  | leaves
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

def rulebook : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
    gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article := "čl. 25 st. 4" }

/-- Law čl. 82 st. 7 (quoted above): who has applied on the territory of BiH may stay until the final decision. -/
def mayStay : Norm Foreigner Conduct :=
  { source := law "čl. 82 st. 7"
    scope := fun s => s.appliedInBiH = true ∧ s.finalDecision = false
    deontic := .permission fun _ c => c = .stays }

/-- Rulebook čl. 25 st. 4 (quoted above): who seeks residence on another ground leaves BiH when the temporary residence expires. -/
def mustLeave : Norm Foreigner Conduct :=
  { source := rulebook
    scope := fun s => s.hadResidence = true ∧ s.otherGround = true ∧ s.expired = true
    deontic := .duty fun _ c => c = .leaves }

/-- Law čl. 50 st. 7 and čl. 82 st. 3 tač. b: filing in BiH on another ground is open to this foreigner, on either reading of 'prvi privremeni boravak'. -/
def MayFileInBiH (s : Foreigner) : Prop := s.threeYearsFamily = true ∧ s.visaFree = true

/-- Witness: an adult national of a visa-free state, three years in BiH on family reunification, applied at the Service's unit for residence for studies while that residence ran. It has expired; the application is not decided. -/
def witness : Foreigner :=
  { hadResidence := true, expired := true, otherGround := true, appliedInBiH := true, finalDecision := false,
    visaFree := true, threeYearsFamily := true }

theorem witness_may_file : MayFileInBiH witness := ⟨rfl, rfl⟩

theorem collide : Collide mayStay mustLeave witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    .stays, rfl, Conduct.noConfusion⟩

/-- The foreigner of the witness has applied in BiH and waits for the final decision, so the law lets them stay; they seek residence on another ground and the old one has expired, so the rulebook orders them to leave. -/
theorem conflict : GenuineConflict mayStay mustLeave :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails mayStay mustLeave witness :=
  (superior_beats_posterior (a := mayStay) (b := mustLeave) rfl (by decide) (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- The reading not taken: st. 4 speaks only of a foreigner who has not applied in BiH yet. -/
def mustLeaveIfNotApplied : Norm Foreigner Conduct :=
  { mustLeave with
    scope := fun s => s.hadResidence = true ∧ s.otherGround = true ∧ s.expired = true ∧ s.appliedInBiH = false }

/-- Control: on that reading the two rules never meet. -/
theorem no_collision_if_not_yet_applied : ¬ GenuineConflict mayStay mustLeaveIfNotApplied :=
  fun ⟨_, h⟩ => Bool.noConfusion (h.1.1.1.1.symm.trans h.1.2.1.1.2.2.2)

end BihLaw.Findings.Bih3050
