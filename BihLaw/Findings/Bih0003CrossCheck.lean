import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0003, cross-check (MH-265)

Second formalization, written without reading `BihLaw.Findings.Bih0003` or the finding's
explanation (docs/method.md, "Cross-check").

Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH
3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18,
23/19), čl. 250 st. 4, for a decision that orders an action and sets no time limit for it:

* sentence 2: "Ako rješenjem nije određen rok za izvršenje radnje, rješenje postaje izvršno u roku
  od petnaest (15) dana od dana donošenja rješenja." The 15 days run from the day the decision is
  issued.
* sentence 3: "Rješenjem ostavljeni rok za izvršenje rješenja, odnosno propisani rok od petnaest
  (15) dana za izvršenje počinje da teče od dana kad rješenje, u smislu stavova 2 i 3 ovog člana
  postane izvršno." The same prescribed 15 days run from the day the decision becomes enforceable
  under st. 2 (first-instance decisions) or st. 3.

The conduct is the last day of that 15-day period, after which the decision is enforced
(st. 1: "Rješenje doneseno u upravnom postupku izvršava se pošto postane izvršno."). Day counts
follow čl. 85 st. 2: the day of the event is not counted, so a period of `n` days from day `d`
ends on day `d + n`.

The two collide exactly where the day the decision becomes enforceable under st. 2 is not the day
it was issued (`collide_iff`). They collide for every decision served after the day it was issued
and not waived on the day of issue, whatever st. 2 point applies and whether or not the appeal
suspends execution (`collide_of_served_after`); and, when the appeal suspends execution
(čl. 212 st. 1) and is neither filed nor waived, also for a decision served the day it was issued.
-/

namespace BihLaw.Findings.Bih0003CrossCheck

open BihLaw

/-- A first-instance decision (rješenje) of a body bound by the act (čl. 1 st. 1 and 2: organs of
public administration of Brčko District and institutions with public authority, deciding
administrative matters) that has not been changed or annulled on appeal. Decisions of the second
instance (st. 3) and first-instance decisions changed or annulled on appeal are left out of the
model.

* `ordersAction`: the decision orders an action that is the subject of execution ("radnja koja je
  predmet izvršenja", st. 4).
* `timeLimitSet`: the decision sets a time limit for the action ("u rješenju određeno da se radnja
  … može izvršiti u ostavljenom roku", st. 4 sentence 1; čl. 193 st. 4 requires one, but st. 4
  sentence 2 governs the decision that has none).
* `issuedDay`, `servedDay`: the days the decision is issued (donošenje) and served on the party
  (dostava).
* `appealAllowed`: an appeal lies against it (st. 2 tač. 2 is the case where it does not).
* `lawExecutesPendingAppeal`: a law provides that it may be executed during the appeal period or
  after an appeal is filed (čl. 212 st. 2, first ground).
* `orderedPendingAppeal`: the decision is to be executed pending appeal on another ground of
  čl. 212 st. 2: urgent measures or irreparable damage to a party (čl. 193 st. 5 has the
  dispositive say that the appeal does not suspend execution). This records what the decision
  says, not whether the ground is real.
* `waived`, `waiverDay`: the party waived the right of appeal (čl. 209a), on that day (st. 2
  tač. 5 "danom odricanja prava na žalbu"; čl. 209a st. 4).
* `appealFiled`: an appeal was filed (and, in this model, dismissed or rejected: st. 2 tač. 4).
* `appealPeriod`: the appeal period in days (čl. 211: "u roku od 15 dana od dana dostave
  rješenja, ako zakonom nije drugačije određeno").
* `appealRejectedServedDay`: the day the decision dismissing or rejecting the appeal is served. -/
structure Decision where
  ordersAction : Bool
  timeLimitSet : Bool
  issuedDay : Nat
  servedDay : Nat
  appealAllowed : Bool
  lawExecutesPendingAppeal : Bool
  orderedPendingAppeal : Bool
  waived : Bool
  waiverDay : Nat
  appealFiled : Bool
  appealPeriod : Nat
  appealRejectedServedDay : Nat
  deriving Repr, DecidableEq

/-- čl. 212: "U toku roka za žalbu rješenje se ne može izvršiti" (st. 1) unless "je to zakonom
predviđeno ili ako je riječ o preduzimanju hitnih mjera, ili ako bi usljed odgađanja izvršenja bila
nanesena nekoj stranci šteta koja se ne bi mogla popraviti" (st. 2). -/
def Decision.appealSuspends (d : Decision) : Bool :=
  !d.lawExecutesPendingAppeal && !d.orderedPendingAppeal

/-- čl. 250 st. 2: "Prvostepeno rješenje postaje izvršno: 1. istekom roka za žalbu, ako žalba nije
izjavljena; 2. dostavom stranci, ako žalba nije dopuštena; 3. dostavom stranci, ako žalba ne
odgađa izvršenje; 4. dostavom stranci rješenja kojim se žalba odbacuje ili odbija; 5. danom
odricanja prava na žalbu."
Where the appeal does not suspend execution, tač. 3 is read first (such a decision is enforceable
on service, before any waiver or the end of the appeal period); `collide_of_served_after` holds on
any order of the points, since every day they give is after issue in its hypotheses. -/
def Decision.enforceableDay (d : Decision) : Nat :=
  if d.appealAllowed = false then d.servedDay
  else if d.appealSuspends = false then d.servedDay
  else if d.waived = true then d.waiverDay
  else if d.appealFiled = true then d.appealRejectedServedDay
  else d.servedDay + d.appealPeriod

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, " ++
      "19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18, 23/19", article }

/-- The conditions both sentences share: "radnja koja je predmet izvršenja" (st. 4 sentence 1)
and "Ako rješenjem nije određen rok za izvršenje radnje" (sentence 2); sentence 3's "propisani rok
od petnaest (15) dana" is the period of sentence 2, so it governs the same decisions. -/
def Scope (d : Decision) : Prop := d.ordersAction = true ∧ d.timeLimitSet = false

/-- čl. 250 st. 4 sentence 2: "Ako rješenjem nije određen rok za izvršenje radnje, rješenje postaje
izvršno u roku od petnaest (15) dana od dana donošenja rješenja." The 15-day period ends on the
15th day after issue. -/
def fromIssue : Norm Decision Nat :=
  { source := src "čl. 250 st. 4 (sentence 2)", scope := Scope,
    deontic := .duty fun d c => c = d.issuedDay + 15 }

/-- čl. 250 st. 4 sentence 3: "… propisani rok od petnaest (15) dana za izvršenje počinje da teče
od dana kad rješenje, u smislu stavova 2 i 3 ovog člana postane izvršno." The 15-day period ends
on the 15th day after the day fixed by st. 2. -/
def fromEnforceability : Norm Decision Nat :=
  { source := src "čl. 250 st. 4 (sentence 3)", scope := Scope,
    deontic := .duty fun d c => c = d.enforceableDay + 15 }

/-- The two sentences collide in a decision exactly when it falls under st. 4 sentence 2 and st. 2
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

/-- A decision served after issue, and not waived on the day of issue, becomes enforceable under
st. 2 after the day it was issued. -/
theorem issued_lt_enforceableDay (d : Decision) (hserved : d.issuedDay < d.servedDay)
    (hwaiver : d.waived = true → d.issuedDay < d.waiverDay)
    (hrej : d.appealFiled = true → d.servedDay ≤ d.appealRejectedServedDay) :
    d.issuedDay < d.enforceableDay := by
  unfold Decision.enforceableDay
  split
  · exact hserved
  · split
    · exact hserved
    · split
      · rename_i h; exact hwaiver h
      · split
        · rename_i h; exact Nat.lt_of_lt_of_le hserved (hrej h)
        · exact Nat.lt_of_lt_of_le hserved (Nat.le_add_right _ _)

/-- Every decision under st. 4 sentence 2 served after the day it was issued (and not waived on
that day) is governed by both sentences in incompatible ways, whichever point of st. 2 applies and
whatever čl. 212 st. 2 says about it. -/
theorem collide_of_served_after (d : Decision) (hs : Scope d)
    (hserved : d.issuedDay < d.servedDay)
    (hwaiver : d.waived = true → d.issuedDay < d.waiverDay)
    (hrej : d.appealFiled = true → d.servedDay ≤ d.appealRejectedServedDay) :
    Collide fromIssue fromEnforceability d :=
  (collide_iff d).2 ⟨hs, Nat.ne_of_gt (issued_lt_enforceableDay d hserved hwaiver hrej)⟩

/-- The witness: a decision ordering an action with no time limit, issued on day 1 and served on
day 3; an appeal lies, nothing lets it be executed pending appeal, and it is neither waived nor
filed. By st. 2 tač. 1 it becomes enforceable when the 15-day appeal period (čl. 211) ends, on day
18. Sentence 2 ends the 15 days for performance on day 16 (15 days from issue); sentence 3 starts
them on day 18 and ends them on day 33. -/
def witness : Decision :=
  { ordersAction := true, timeLimitSet := false, issuedDay := 1, servedDay := 3,
    appealAllowed := true, lawExecutesPendingAppeal := false, orderedPendingAppeal := false,
    waived := false, waiverDay := 0, appealFiled := false, appealPeriod := 15,
    appealRejectedServedDay := 0 }

example : witness.enforceableDay = 18 := rfl

/-- The witness decision falls under both sentences (it orders an action and sets no time limit),
and no day can end the 15-day period both 15 days after issue (day 16) and 15 days after
enforceability under st. 2 (day 33). Both sentences are in one article of one act with the same
conditions and neither gives way to the other, so no priority rule settles the collision. -/
theorem conflict : GenuineConflict fromIssue fromEnforceability :=
  ⟨witness, (collide_iff witness).2 ⟨⟨rfl, rfl⟩, by decide⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Served the day it is issued, a decision whose appeal suspends execution and is neither waived
nor filed still falls under both: st. 2 tač. 1 makes it enforceable 15 days after service. -/
theorem collide_same_day_suspensive :
    Collide fromIssue fromEnforceability { witness with servedDay := 1 } :=
  (collide_iff _).2 ⟨⟨rfl, rfl⟩, by decide⟩

/-- The boundary: served the day it is issued, a decision whose appeal does not suspend execution
becomes enforceable on service (st. 2 tač. 3), and the two sentences agree; so they do for a
decision whose appeal is waived on the day of issue (tač. 5). -/
theorem no_collision_same_day :
    ¬ Collide fromIssue fromEnforceability
        { witness with servedDay := 1, orderedPendingAppeal := true } ∧
      ¬ Collide fromIssue fromEnforceability { witness with waived := true, waiverDay := 1 } :=
  ⟨fun h => ((collide_iff _).1 h).2 (by decide), fun h => ((collide_iff _).1 h).2 (by decide)⟩

end BihLaw.Findings.Bih0003CrossCheck
