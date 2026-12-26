import BihLaw.Defeasible

/-!
# BIH-3112, second formalization (MH-2386)

Written from the claim and the articles alone. Zakon o državljanstvu Republike Srpske čl. 27 st. 1 ends the citizenship
on the day the ruling is served; čl. 33 st. 1 lets the same decision enter into force only 60 days after it is delivered
to the Ministry of Civil Affairs.
-/

namespace BihLaw.Findings.Bih3112CrossCheck

/-- What the decision is about. Čl. 33 st. 1 leaves out the decisions of čl. 6 to 10, 29, 30 and 37 to 39. -/
inductive Matter where
  /-- Acquisition under čl. 11 to 17 or 28. -/
  | naturalisation
  /-- Čl. 20 and 22. -/
  | release
  /-- Čl. 23 and 24. -/
  | renunciation
  /-- Čl. 26. -/
  | withdrawal
  /-- End of the citizenship by a change to that of the Federation (čl. 29 st. 3; the ruling: čl. 32 st. 4). -/
  | entityChange
  /-- Acquisition under the other articles čl. 33 st. 1 leaves out. -/
  | leftOutAcquisition
  deriving Repr, DecidableEq

def Matter.Ends : Matter → Prop
  | .release | .renunciation | .withdrawal | .entityChange => True
  | _ => False

def Matter.LeftOut : Matter → Prop
  | .entityChange | .leftOutAcquisition => True
  | _ => False

/-- One decision. Days are counted from one origin. -/
structure Situation where
  matter : Matter
  /-- The day of the proper request (čl. 32 st. 1). -/
  requested : Nat
  /-- The day the decision reached the Ministry of Civil Affairs. -/
  toMinistry : Nat
  /-- The day the ruling was served on the person. -/
  served : Nat
  /-- The person's residence is known (čl. 27 st. 2 has another day where it is not). -/
  residenceKnown : Bool
  /-- The Ministry found the decision contrary to the state law and returned it (čl. 33 st. 2). -/
  returned : Bool
  deriving Repr, DecidableEq

/-- The day from which the decision has its effect; for an end of citizenship, the day the citizenship ends. -/
structure Effect where
  day : Nat
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

/-- Čl. 27 st. 1: "Državljanstvo prestaje danom dostavljanja rješenja o prestanku državljanstva Republike Srpske licu na
koje se rješenje odnosi." St. 2 is for a person whose residence is not known. -/
def onService : Norm Situation Effect :=
  { source := src "čl. 27 st. 1"
    enacted := 20140719
    scope := fun s => s.matter.Ends ∧ s.residenceKnown = true
    deontic := .duty fun s c => c.day = s.served }

/-- Čl. 33 st. 2: a decision the Ministry finds contrary to the state law goes back and does not enter into force. -/
def returnedCase : Exception Situation :=
  { source := src "čl. 33 st. 2", holds := fun s => s.returned = true }

/-- Čl. 33 st. 1: "Sve odluke o sticanju, odnosno prestanku državljanstva Republike Srpske, osim odluka iz čl. 6, 7, 8,
9, 10, 29, 30, 37, 38. i 39. ovog zakona, obavezno se dostavljaju Ministarstvu civilnih poslova … i te odluke stupaju na
snagu 60 dana nakon dostavljanja Ministarstvu civilnih poslova Bosne i Hercegovine." Before that day the decision has no
effect, so it ends no citizenship. Only this lower bound is used. -/
def afterMinistry : Norm Situation Effect :=
  { source := src "čl. 33 st. 1"
    enacted := 20140719
    scope := fun s => ¬ s.matter.LeftOut
    exceptions := [returnedCase]
    deontic := .duty fun s c => s.toMinistry + 60 ≤ c.day }

/-- A release requested on day 0, sent to the Ministry on day 45 and served on day 50. -/
def witness : Situation :=
  { matter := .release, requested := 0, toMinistry := 45, served := 50, residenceKnown := true, returned := false }

theorem unsettled : ¬ Settled onService afterMinistry ∧ ¬ Settled afterMinistry onService :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with matter := .entityChange })
      (by simp [onService, Matter.Ends, witness]) (by simp [afterMinistry, Matter.LeftOut]))
    (not_moreSpecific_of (t := { witness with matter := .naturalisation })
      (by simp [afterMinistry, Matter.LeftOut]) (by simp [onService, Matter.Ends]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Every ruling on release, renunciation or withdrawal served before the 60 days are over collides. -/
theorem genuineAt (s : Situation) (he : s.matter.Ends) (hl : ¬ s.matter.LeftOut) (hk : s.residenceKnown = true)
    (hr : s.returned = false) (hs : s.served < s.toMinistry + 60) : GenuineConflictAt onService afterMinistry s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨he, hk⟩, ⟨hl, ?_⟩, ?_⟩, unsettled⟩
  · intro e he'
    simp only [afterMinistry, List.mem_singleton] at he'
    subst he'
    simp [returnedCase, hr]
  · intro c h
    have h1 : c.day = s.served := h.1
    have h2 : s.toMinistry + 60 ≤ c.day := h.2
    omega

/-- **BIH-3112.** The witness is a release sent to the Ministry on day 45 and served on day 50. Čl. 27 st. 1 ends the
citizenship on day 50; under čl. 33 st. 1 the ruling is not in force before day 105. -/
theorem conflict : GenuineConflict onService afterMinistry :=
  ⟨witness, genuineAt witness trivial (fun h => h) rfl rfl (by decide)⟩

/-- Could the authority keep to both by serving the ruling only once it is in force? Not on a request: Zakon o opštem
upravnom postupku čl. 206 st. 1 has the ruling made "и доставити га странци" within 30 days of the proper request "ако
посебним прописом није одређен други рок", and čl. 32 st. 1 of the citizenship law sets 60. The decision cannot reach
the Ministry before the request, so service in time comes before the 60 days are over, but for a decision made, sent and
received on the day of the request itself. -/
theorem timely_service_is_early (s : Situation) (hq : s.requested < s.toMinistry)
    (ht : s.served ≤ s.requested + 60) : s.served < s.toMinistry + 60 := by omega

/-- Control: a ruling served only after the 60 days meets both. -/
theorem no_collision_if_served_later (s : Situation) (h : s.toMinistry + 60 ≤ s.served) :
    ¬ Collide onService afterMinistry s := fun hc => hc.2.2 ⟨s.served⟩ ⟨rfl, h⟩

end BihLaw.Findings.Bih3112CrossCheck
