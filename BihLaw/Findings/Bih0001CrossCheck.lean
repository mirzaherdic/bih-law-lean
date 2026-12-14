import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0001, cross-check (MH-265)

Second formalization, written without reading `BihLaw.Findings.Bih0001` or the finding's
explanation (docs/method.md, "Cross-check").

Zakon o upravnom postupku (Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16),
čl. 259 st. 5, for a decision that orders an action and sets no time limit for it:

* sentence 2: "Ako rješenjem nije određen rok za izvršenje radnje, rješenje postaje izvršno u roku
  od 15 dana od dana donošenja rješenja." The 15 days run from the day the decision is issued.
* sentence 3: "Rješenjem ostavljeni rok za izvršenje rješenja, odnosno propisani rok od 15 dana za
  izvršenje počinje teći od dana kad rješenje, u smislu st. 3. i 4. ovog člana, postane izvršno."
  The same prescribed 15 days run from the day the decision becomes enforceable under st. 3
  (first-instance decisions) or st. 4.

The conduct is the last day of that 15-day period, after which the decision is enforced
(st. 2: "Rješenje doneseno u upravnom postupku izvršava se pošto postane izvršno."). Day counts
follow čl. 91 st. 2: the day of the event is not counted, so a period of `n` days from day `d`
ends on day `d + n`.

The two collide exactly where the day the decision becomes enforceable under st. 3 is not the day
it was issued (`collide_iff`). Under st. 3 that day is never before service, so they
collide for every decision served after the day it was issued, whatever st. 3 point applies and
whether or not the appeal suspends execution (`collide_of_served_after`); and, when the appeal
suspends execution (čl. 219 st. 1), also for a decision served the day it was issued.
-/

namespace BihLaw.Findings.Bih0001CrossCheck

open BihLaw

/-- A first-instance decision (rješenje) of a body bound by the act (čl. 1 st. 1 and 2: organs of
administration of BiH and legal persons with public authority, deciding administrative matters)
that has not been changed or annulled on appeal. Decisions of the second instance (st. 4) and
first-instance decisions changed or annulled on appeal are left out of the model.

* `ordersAction`: the decision orders an action that is the subject of execution ("radnja, koja je
  predmet izvršenja", st. 5).
* `timeLimitSet`: the decision sets a time limit for the action ("u rješenju određeno da se radnja
  … može izvršiti u ostavljenom roku", st. 5 sentence 1; čl. 199 st. 4 requires one, but st. 5
  sentence 2 governs the decision that has none).
* `issuedDay`, `servedDay`: the days the decision is issued (donošenje) and served on the party
  (dostavljanje).
* `appealAllowed`: an appeal lies against it (čl. 213; st. 3 tač. 2 is the case where it does not).
* `lawExecutesPendingAppeal`: a law provides that it may be executed during the appeal period or
  after an appeal is filed (čl. 219 st. 2, first ground).
* `orderedPendingAppeal`: the authority ordered execution pending appeal because delay would cause
  a party irreparable damage (čl. 219 st. 2, second ground; čl. 199 st. 5 and čl. 200 have the
  dispositive and the reasoning say so). This records what the decision says, not whether the
  damage is real.
* `appealFiled`: an appeal was filed (and, in this model, dismissed or rejected: st. 3 tač. 4).
* `appealPeriod`: the appeal period in days, counted from service (čl. 218: 15 days "ako zakonom
  nije drugačije određeno").
* `appealRejectedServedDay`: the day the decision dismissing or rejecting the appeal is served. -/
structure Decision where
  ordersAction : Bool
  timeLimitSet : Bool
  issuedDay : Nat
  servedDay : Nat
  appealAllowed : Bool
  lawExecutesPendingAppeal : Bool
  orderedPendingAppeal : Bool
  appealFiled : Bool
  appealPeriod : Nat
  appealRejectedServedDay : Nat
  deriving Repr, DecidableEq

/-- čl. 219: "U toku roka za žalbu rješenje se ne može izvršiti" (st. 1) unless "to zakonom
predviđeno ili ako bi usljed odgađanja izvršenja bila nanesena kojoj stranci šteta koja se ne bi
mogla popraviti" (st. 2). -/
def Decision.appealSuspends (d : Decision) : Bool :=
  !d.lawExecutesPendingAppeal && !d.orderedPendingAppeal

/-- čl. 259 st. 3: "Prvostepeno rješenje postaje izvršno: 1) istekom roka za žalbu, ako žalba nije
izjavljena; 2) dostavom stranci, ako žalba nije dopuštena; 3) dostavom stranci, ako žalba ne
odgađa izvršenje; 4) dostavom stranci rješenja kojim se žalba odbacuje ili odbija."
Where the appeal does not suspend execution and none is filed, tač. 3 is read over tač. 1 (čl. 219
st. 2 lets such a decision be executed during the appeal period); `collide_of_served_after` holds
on either reading, since both days are on or after service. -/
def Decision.enforceableDay (d : Decision) : Nat :=
  if d.appealAllowed = false then d.servedDay
  else if d.appealSuspends = false then d.servedDay
  else if d.appealFiled = true then d.appealRejectedServedDay
  else d.servedDay + d.appealPeriod

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article }

/-- The conditions both sentences share: "radnja, koja je predmet izvršenja" (st. 5 sentence 1)
and "Ako rješenjem nije određen rok za izvršenje radnje" (sentence 2); sentence 3's "propisani rok
od 15 dana" is the period of sentence 2, so it governs the same decisions. -/
def Scope (d : Decision) : Prop := d.ordersAction = true ∧ d.timeLimitSet = false

/-- čl. 259 st. 5 sentence 2: "Ako rješenjem nije određen rok za izvršenje radnje, rješenje postaje
izvršno u roku od 15 dana od dana donošenja rješenja." The 15-day period ends on the 15th day
after issue. -/
def fromIssue : Norm Decision Nat :=
  { source := src "čl. 259 st. 5 (sentence 2)", scope := Scope,
    deontic := .duty fun d c => c = d.issuedDay + 15 }

/-- čl. 259 st. 5 sentence 3: "… propisani rok od 15 dana za izvršenje počinje teći od dana kad
rješenje, u smislu st. 3. i 4. ovog člana, postane izvršno." The 15-day period ends on the 15th
day after the day fixed by st. 3. -/
def fromEnforceability : Norm Decision Nat :=
  { source := src "čl. 259 st. 5 (sentence 3)", scope := Scope,
    deontic := .duty fun d c => c = d.enforceableDay + 15 }

/-- The two sentences collide in a decision exactly when it falls under st. 5 sentence 2 and st. 3
makes it enforceable on another day than the day it was issued. -/
theorem collide_iff (d : Decision) :
    Collide fromIssue fromEnforceability d ↔ Scope d ∧ d.enforceableDay ≠ d.issuedDay := by
  constructor
  · intro ⟨ha, _, hc⟩
    refine ⟨ha.1, fun he => hc (d.issuedDay + 15) ⟨rfl, ?_⟩⟩
    show d.issuedDay + 15 = d.enforceableDay + 15
    omega
  · intro ⟨hs, hne⟩
    refine ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hs, ?_⟩
    intro c h
    have h₁ : c = d.issuedDay + 15 := h.1
    have h₂ : c = d.enforceableDay + 15 := h.2
    omega

/-- Under st. 3 a decision never becomes enforceable before it is served (a rejected appeal is
decided, and its decision served, after the first-instance decision is served). -/
theorem served_le_enforceableDay (d : Decision)
    (hrej : d.appealFiled = true → d.servedDay ≤ d.appealRejectedServedDay) :
    d.servedDay ≤ d.enforceableDay := by
  unfold Decision.enforceableDay
  split
  · exact Nat.le_refl _
  · split
    · exact Nat.le_refl _
    · split
      · rename_i h; exact hrej h
      · exact Nat.le_add_right _ _

/-- Every decision under st. 5 sentence 2 served after the day it was issued is governed by both
sentences in incompatible ways, whichever point of st. 3 applies and whatever čl. 219 st. 2 says
about it. -/
theorem collide_of_served_after (d : Decision) (hs : Scope d)
    (hserved : d.issuedDay < d.servedDay)
    (hrej : d.appealFiled = true → d.servedDay ≤ d.appealRejectedServedDay) :
    Collide fromIssue fromEnforceability d := by
  have := served_le_enforceableDay d hrej
  exact (collide_iff d).2 ⟨hs, by omega⟩

/-- The witness: a decision ordering an action with no time limit, issued on day 1 and served on
day 3; an appeal lies, no law and no order lets it be executed pending appeal, and none is filed.
By st. 3 tač. 1 it becomes enforceable when the 15-day appeal period (čl. 218) ends, on day 18.
Sentence 2 ends the 15 days for performance on day 16 (15 days from issue); sentence 3 starts them
on day 18 and ends them on day 33. -/
def witness : Decision :=
  { ordersAction := true, timeLimitSet := false, issuedDay := 1, servedDay := 3,
    appealAllowed := true, lawExecutesPendingAppeal := false, orderedPendingAppeal := false,
    appealFiled := false, appealPeriod := 15, appealRejectedServedDay := 0 }

example : witness.enforceableDay = 18 := rfl

/-- The witness decision falls under both sentences (it orders an action and sets no time limit),
and no day can end the 15-day period both 15 days after issue (day 16) and 15 days after
enforceability under st. 3 (day 33). Both sentences are in one article of one act with the same
conditions and neither gives way to the other, so no priority rule settles the collision. -/
theorem conflict : GenuineConflict fromIssue fromEnforceability :=
  ⟨witness, (collide_iff witness).2 ⟨⟨rfl, rfl⟩, by decide⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Served the day it is issued, a decision whose appeal suspends execution and is not appealed
still falls under both: st. 3 tač. 1 makes it enforceable 15 days after service. -/
theorem collide_same_day_suspensive :
    Collide fromIssue fromEnforceability { witness with servedDay := 1 } :=
  (collide_iff _).2 ⟨⟨rfl, rfl⟩, by decide⟩

/-- The boundary: served the day it is issued, a decision whose appeal does not suspend execution
becomes enforceable on service (st. 3 tač. 3), and the two sentences agree. -/
theorem no_collision_same_day_nonsuspensive :
    ¬ Collide fromIssue fromEnforceability
      { witness with servedDay := 1, orderedPendingAppeal := true } :=
  fun h => ((collide_iff _).1 h).2 (by decide)

end BihLaw.Findings.Bih0001CrossCheck
