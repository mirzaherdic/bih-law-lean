import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0035, cross-check (MH-265)

Second formalization, written without reading `BihLaw.Findings.Bih0035` or the finding's
explanation (docs/method.md, "Cross-check").

Zakon o opštem upravnom postupku of Republika Srpska (Službeni glasnik Republike Srpske 13/02,
87/07 (ispravka), 50/10, 66/18; amendments applied by hand, see the corpus meta), čl. 255 st. 5
(the article's paragraphs are not numbered; st. 5 is the fifth), for a decision that orders an
action and sets no time limit for it:

* sentence 2: "Ako rešenjem nije određen rok za izvršenje radnje, rešenje postaje izvršno u roku od
  15 dana od dana dostavljanja rešenja." The 15 days run from the day the decision is served.
* sentence 3: "Rešenjem ostavljeni rok za izvršenje rešenja, odnosno propisani rok od 15 dana za
  izvršenje počinje da teče od dana kad rešenje, u smislu st. 2. i 3. ovog člana, postane
  izvršno." The same prescribed 15 days run from the day the decision becomes enforceable; for a
  first-instance decision that day is fixed by st. 3. (Counting the article's paragraphs, st. 2 is
  the general rule "Rešenje doneseno u upravnom postupku izvršava se kad postane izvršno" and st. 3
  the list for first-instance decisions; the second-instance rule is st. 4, which the reference
  does not name. The model has only first-instance decisions, so this does not matter here.)

The conduct is the last day of that 15-day period, after which the decision is enforced (st. 2).
Day counts follow čl. 88 st. 2: the day of the event is not counted, so a period of `n` days from
day `d` ends on day `d + n`.

Unlike the state, FBiH and Brčko texts, sentence 2 counts from service, not from issue. So the two
collide exactly where st. 3 makes the decision enforceable on another day than the day it was
served (`collide_iff`): where the appeal suspends execution (čl. 216 st. 1) and either is not filed
(st. 3 tač. 1: the end of the appeal period, 15 days after service by čl. 215) or is dismissed or
rejected by a decision served later (tač. 4). Where no appeal lies (tač. 2) or the appeal does not
suspend execution (tač. 3, čl. 216 st. 2), st. 3 makes the decision enforceable on service and the
two sentences agree (`no_collision_of_enforceable_on_service`).
-/

namespace BihLaw.Findings.Bih0035CrossCheck

open BihLaw

/-- A first-instance decision (rešenje) of a body bound by the act (čl. 1: republic organs of
administration, city and municipal organs doing state administration, and companies, institutions
and other organisations exercising public authority, deciding administrative matters) that has not
been changed or annulled on appeal, and whose appeal the party has not waived (čl. 212a; čl. 255
st. 3 has no point for a waiver). Decisions of the second instance (st. 4), first-instance decisions
changed or annulled on appeal, and waivers are left out of the model.

* `ordersAction`: the decision orders an action that is the subject of execution ("radnja koja je
  predmet izvršenja", st. 5).
* `timeLimitSet`: the decision sets a time limit for the action ("u rešenju određeno da se radnja
  … može izvršiti u ostavljenom roku", st. 5 sentence 1; čl. 196 st. 4 requires one, but st. 5
  sentence 2 governs the decision that has none).
* `servedDay`: the day the decision is served on the party (dostavljanje).
* `appealAllowed`: an appeal lies against it (st. 3 tač. 2 is the case where it does not).
* `lawExecutesPendingAppeal`: a law provides that it may be executed during the appeal period or
  after an appeal is filed (čl. 216 st. 2, first ground).
* `orderedPendingAppeal`: the decision is to be executed pending appeal on another ground of
  čl. 216 st. 2: urgent measures (čl. 129 tač. 4) or damage to a party that could not be made good
  (čl. 196 st. 5 has the dispositive say that the appeal does not suspend execution, čl. 197 st. 2
  the reasoning cite the rule). This records what the decision says, not whether the ground is
  real.
* `appealFiled`: an appeal was filed (and, in this model, dismissed or rejected: st. 3 tač. 4).
* `appealPeriod`: the appeal period in days (čl. 215: "u roku od 15 dana od dana dostavljanja
  rešenja, ako zakonom nije drukčije određeno").
* `appealRejectedServedDay`: the day the decision dismissing or rejecting the appeal is served. -/
structure Decision where
  ordersAction : Bool
  timeLimitSet : Bool
  servedDay : Nat
  appealAllowed : Bool
  lawExecutesPendingAppeal : Bool
  orderedPendingAppeal : Bool
  appealFiled : Bool
  appealPeriod : Nat
  appealRejectedServedDay : Nat
  deriving Repr, DecidableEq

/-- čl. 216: "U toku roka za žalbu rešenje se ne može izvršiti" (st. 1) unless "je to zakonom
predviđeno, ako je reč o preduzimanju hitnih mera (član 129. stav 1. tačka 4.) ili ako bi usled
odlaganja izvršenja bila nanesena stranci šteta koja se ne bi mogla nadoknaditi" (st. 2). -/
def Decision.appealSuspends (d : Decision) : Bool :=
  !d.lawExecutesPendingAppeal && !d.orderedPendingAppeal

/-- čl. 255 st. 3: "Prvostepeno rešenje postaje izvršno: 1) istekom roka za žalbu ako žalba nije
izjavljena, 2) dostavljanjem stranci ako žalba nije dopuštena, 3) dostavljanjem stranci, ako žalba
ne odlaže izvršenje, 4) dostavljanjem stranci rešenja kojim se žalba odbacuje ili odbija."
Where the appeal does not suspend execution and none is filed, tač. 3 is read over tač. 1 (čl. 216
st. 2 lets such a decision be executed during the appeal period). -/
def Decision.enforceableDay (d : Decision) : Nat :=
  if d.appealAllowed = false then d.servedDay
  else if d.appealSuspends = false then d.servedDay
  else if d.appealFiled = true then d.appealRejectedServedDay
  else d.servedDay + d.appealPeriod

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o opštem upravnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18", article }

/-- The conditions both sentences share: "radnja koja je predmet izvršenja" (st. 5 sentence 1)
and "Ako rešenjem nije određen rok za izvršenje radnje" (sentence 2); sentence 3's "propisani rok
od 15 dana" is the period of sentence 2, so it governs the same decisions. -/
def Scope (d : Decision) : Prop := d.ordersAction = true ∧ d.timeLimitSet = false

/-- čl. 255 st. 5 sentence 2: "Ako rešenjem nije određen rok za izvršenje radnje, rešenje postaje
izvršno u roku od 15 dana od dana dostavljanja rešenja." The 15-day period ends on the 15th day
after service. -/
def fromService : Norm Decision Nat :=
  { source := src "čl. 255 st. 5 (sentence 2)", scope := Scope,
    deontic := .duty fun d c => c = d.servedDay + 15 }

/-- čl. 255 st. 5 sentence 3: "… propisani rok od 15 dana za izvršenje počinje da teče od dana kad
rešenje, u smislu st. 2. i 3. ovog člana, postane izvršno." The 15-day period ends on the 15th day
after the day fixed by st. 3. -/
def fromEnforceability : Norm Decision Nat :=
  { source := src "čl. 255 st. 5 (sentence 3)", scope := Scope,
    deontic := .duty fun d c => c = d.enforceableDay + 15 }

/-- The two sentences collide in a decision exactly when it falls under st. 5 sentence 2 and st. 3
makes it enforceable on another day than the day it was served. -/
theorem collide_iff (d : Decision) :
    Collide fromService fromEnforceability d ↔ Scope d ∧ d.enforceableDay ≠ d.servedDay := by
  constructor
  · intro ⟨ha, _, hc⟩
    refine ⟨ha.1, fun he => hc (d.servedDay + 15) ⟨rfl, ?_⟩⟩
    show d.servedDay + 15 = d.enforceableDay + 15
    omega
  · intro ⟨hs, hne⟩
    refine ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hs, ?_⟩
    intro c h
    have h₁ : c = d.servedDay + 15 := h.1
    have h₂ : c = d.enforceableDay + 15 := h.2
    omega

/-- Where the appeal lies and suspends execution, the two collide if it is not filed (the appeal
period is not zero days), or if the decision rejecting it is served after the decision itself. -/
theorem collide_of_suspensive (d : Decision) (hs : Scope d) (hallowed : d.appealAllowed = true)
    (hsusp : d.appealSuspends = true)
    (hrest : (d.appealFiled = false ∧ 0 < d.appealPeriod) ∨
      (d.appealFiled = true ∧ d.servedDay < d.appealRejectedServedDay)) :
    Collide fromService fromEnforceability d := by
  refine (collide_iff d).2 ⟨hs, ?_⟩
  unfold Decision.enforceableDay
  rw [hallowed, hsusp]
  rcases hrest with ⟨hf, hp⟩ | ⟨hf, hr⟩
  · rw [hf]; simp; omega
  · rw [hf]; simp; omega

/-- Where no appeal lies, or the appeal does not suspend execution, st. 3 makes the decision
enforceable on service and the two sentences agree. -/
theorem no_collision_of_enforceable_on_service (d : Decision)
    (h : d.appealAllowed = false ∨ d.appealSuspends = false) :
    ¬ Collide fromService fromEnforceability d := by
  intro hc
  apply ((collide_iff d).1 hc).2
  unfold Decision.enforceableDay
  rcases h with h | h
  · rw [h]; rfl
  · cases ha : d.appealAllowed
    · rfl
    · rw [h]; rfl

/-- The witness: a decision ordering an action with no time limit, served on day 3; an appeal
lies, no law and no order in the decision lets it be executed pending appeal, and none is filed.
By st. 3 tač. 1 it becomes enforceable when the 15-day appeal period (čl. 215) ends, on day 18.
Sentence 2 ends the 15 days for performance on day 18 (15 days from service); sentence 3 starts
them on day 18 and ends them on day 33. -/
def witness : Decision :=
  { ordersAction := true, timeLimitSet := false, servedDay := 3, appealAllowed := true,
    lawExecutesPendingAppeal := false, orderedPendingAppeal := false, appealFiled := false,
    appealPeriod := 15, appealRejectedServedDay := 0 }

example : witness.enforceableDay = 18 := rfl

/-- The witness decision falls under both sentences (it orders an action and sets no time limit),
and no day can end the 15-day period both 15 days after service (day 18) and 15 days after
enforceability under st. 3 (day 33). Both sentences are in one article of one act with the same
conditions and neither gives way to the other, so no priority rule settles the collision. -/
theorem conflict : GenuineConflict fromService fromEnforceability :=
  ⟨witness, collide_of_suspensive witness ⟨rfl, rfl⟩ rfl rfl (.inl ⟨rfl, by decide⟩),
    unsettled_within_act rfl rfl (fun _ => Iff.rfl)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0035CrossCheck
