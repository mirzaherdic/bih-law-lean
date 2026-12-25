import BihLaw.Findings.Bih1890

/-!
# BIH-1892: stateless person's travel document applied for in the last three months of the approved residence: a right (state Zakon o putnim ispravama čl. 3 st. 2) vs refused (rulebook 65/16 čl. 7 st. 1 tač. f)

Formalized in MH-1390. The right, its exceptions (every ground of refusal of the two laws) and their quotes: `Bih1890.lean`. Why aliens law
čl. 46 st. 2 does not let the bylaw add a ground of refusal: `Bih1891.lean`.

* Rulebook čl. 7 st. 1 tač. f: refusal 'ako je podnosilac zahtjeva, zahtjev za izdavanje putne isprave podnio tri mjeseca prije isteka važenja
  odobrenja boravka;'.
* The laws ask for approved residence, not for a length still to run. They foresee that the document outlives the residence: it is issued for two
  years (aliens law čl. 42 st. 3, travel law čl. 29 st. 5), while a stateless person's temporary residence is approved for up to one year (aliens
  law čl. 58 st. 7), and čl. 45 st. 2 has the document returned when the residence is cancelled.

**The reading.** 'Podnio tri mjeseca prije isteka' can mean in the last three months, on the very day three months before the end, or three months
before the end or earlier. The title takes the first. The conflict does not depend on the choice: `conflict` is proved for each reading, with a
witness for each. Time is kept as less than, exactly or more than three months, so no count of days is assumed.
-/

namespace BihLaw.Findings.Bih1892

open BihLaw.Findings.Bih1890

/-- What 'tri mjeseca prije isteka' means. -/
inductive Reading where
  /-- in the last three months (the claim of the finding) -/
  | withinLastThree
  /-- on the day three months before the end -/
  | onThatDay
  /-- three months before the end or earlier -/
  | threeOrEarlier
  deriving DecidableEq, Repr

/-- When the item refuses, by reading. Permanent residence has no end, so no reading reaches it. -/
def Reading.reaches : Reading → TimeLeft → Prop
  | .withinLastThree, t => t = .underThreeMonths ∨ t = .exactlyThreeMonths
  | .onThatDay, t => t = .exactlyThreeMonths
  | .threeOrEarlier, t => t = .exactlyThreeMonths ∨ t = .overThreeMonths

/-- Rulebook čl. 7 st. 1 tač. f (quoted above). Condition encoded: the time of the application, by reading. -/
def refuseByTime (r : Reading) : Norm Application Decision :=
  refusal "čl. 7 st. 1 tač. f" (fun a => r.reaches a.timeLeft)

/-- The time left in the witness of each reading. -/
def Reading.sample : Reading → TimeLeft
  | .withinLastThree => .underThreeMonths
  | .onThatDay => .exactlyThreeMonths
  | .threeOrEarlier => .overThreeMonths

/-- Witness: temporary residence, applied for at the time the reading reaches; on the first, with two months left. -/
def witness (r : Reading) : Application :=
  { stateless := true, residenceApproved := true, timeLeft := r.sample, conventionConditions := true, complete := true,
    proceedings := false, consent := false, procedureCodeBar := false, unservedPenalty := false, courtRequest := false,
    issueBanned := false, cancellationStarted := false }

theorem reached (r : Reading) : r.reaches (witness r).timeLeft := by
  cases r
  · exact Or.inl rfl
  · exact rfl
  · exact Or.inr rfl

/-- A stateless person whose temporary residence runs out in two months applies for the travel document. The residence is approved and no ground
of refusal of the laws is present, so the person has the right to it; the rulebook orders a refusal because of the time of the application. The
same holds on the other readings of the item, at the time each reaches. The Service has not found that public order requires a refusal, nor a
well-founded suspicion under travel law čl. 21 st. 2 (hypotheses). -/
theorem conflict (r : Reading) (ho : ¬ publicOrder.Holds (witness r)) (hs : ¬ smugglingSuspicion.Holds (witness r)) :
    GenuineConflict right (refuseByTime r) :=
  ⟨witness r,
    ⟨right_applies rfl rfl rfl rfl rfl rfl rfl (Or.inl rfl) rfl hs ho,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, reached r⟩, .issue, rfl, Decision.noConfusion⟩,
    unsettled _ rfl (fun _ h => h)⟩

/-- Control: permanent residence has no end, so the item never refuses its holder. -/
theorem no_collision_permanent (r : Reading) (a : Application) (h : a.timeLeft = .unlimited) : ¬ Collide right (refuseByTime r) a := by
  intro hc
  have h' : r.reaches a.timeLeft := hc.2.1.1.2.2
  rw [h] at h'
  cases r <;> simp [Reading.reaches] at h'

end BihLaw.Findings.Bih1892
