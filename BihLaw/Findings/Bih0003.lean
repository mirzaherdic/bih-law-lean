import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0003: the 15 days of čl. 250 st. 4, counted 'od dana donošenja' (sentence 2) and from enforceability (sentence 3)

Zakon o upravnom postupku Brčko distrikta BiH, čl. 250 st. 4. When a decision orders an act but
sets no time limit for it, sentence 2 makes the decision enforceable within fifteen days **from
the day it is issued** ('od dana donošenja rješenja'). Sentence 3 starts that same 'propisani rok
od petnaest (15) dana za izvršenje' on the day the decision becomes enforceable under st. 2 and 3,
which for an appealable first-instance decision is the day the appeal period runs out (st. 2
tač. 1), counted from service (čl. 211). The two sentences give one period two different first
days. The official consolidated text (Službeni glasnik Brčko distrikta BiH 48/11) has the same
three sentences, with '15' for 'petnaest (15)'.

Sentence 2 is not a 'zakonom predviđeno' exception (čl. 212 st. 2) to the ban on execution during
the appeal period (čl. 212 st. 1): the exception is 'izuzetno', sentence 2 covers every decision
without a time limit, and sentence 3 of the same paragraph ties the fifteen days to
enforceability under st. 2, i.e. to the end of the appeal period. Where the law means a decision
to be executed during the appeal period it says so: st. 2 tač. 3 ('ako žalba ne odgađa
izvršenje'), which the dispositive must state (čl. 193 st. 5). The second theorem,
`execution_in_appeal_period`, shows the practical effect of sentence 2 read on its own. The state
(čl. 259 st. 5, BIH-0001) and FBiH (čl. 267 st. 4, BIH-0002) laws carry the same sentences.
-/

namespace BihLaw.Findings.Bih0003

/-- A decision in an administrative procedure, with its days numbered (day of issue, day of
service). -/
structure Case where
  /-- The decision orders the party to perform an act ('radnja koja je predmet izvršenja'). -/
  ordersAct : Bool
  /-- The decision sets a time limit for performing the act ('u rješenju određeno da se radnja …
  može izvršiti u ostavljenom roku'). -/
  timeLimitSet : Bool
  /-- It is a first-instance decision (st. 2). -/
  firstInstance : Bool
  /-- An appeal against it is allowed (st. 2 tač. 2 is the other case). -/
  appealAllowed : Bool
  /-- No law provides that the appeal does not postpone execution or that the decision may be
  executed during the appeal period (st. 2 tač. 3, čl. 193 st. 5, čl. 212 st. 2 first case). -/
  appealSuspends : Bool
  /-- An appeal has been lodged (st. 2 tač. 4; not modelled further). -/
  appealLodged : Bool
  /-- The party has waived the right to appeal (st. 2 tač. 5, 'danom odricanja prava na žalbu';
  not modelled further). -/
  appealWaived : Bool
  /-- The decision is about urgent measures ('preduzimanje hitnih mjera', čl. 212 st. 2 second
  case). -/
  urgentMeasures : Bool
  /-- Execution could not be delayed without irreparable harm to a party (čl. 212 st. 2 third
  case). -/
  irreparableHarm : Bool
  /-- The day the decision is issued ('dan donošenja rješenja'). -/
  issueDay : Nat
  /-- The day it is served on the party (čl. 211: the appeal period counts 'od dana dostave
  rješenja'). -/
  serviceDay : Nat
  /-- The appeal period in days: 15 'ako zakonom nije drugačije određeno' (čl. 211). -/
  appealDays : Nat
  deriving Repr

/-- The day a first-instance decision becomes enforceable under st. 2 tač. 1–3, if one of them
applies: service when no appeal is allowed (tač. 2) or the appeal does not postpone execution
(tač. 3), otherwise the last day of the appeal period, counted from service (tač. 1 with čl. 211;
by čl. 85 st. 2 the day of service is not counted). Decisions under appeal (tač. 4), decisions
whose appeal was waived (tač. 5) and second-instance decisions (st. 3) are left out; leaving
cases out can only remove conflicts. -/
def enforceableDay (s : Case) : Option Nat :=
  if s.firstInstance && !s.appealLodged && !s.appealWaived then
    if !s.appealAllowed || !s.appealSuspends then some s.serviceDay
    else some (s.serviceDay + s.appealDays)
  else none

-- The conduct of `fromIssue` and `fromEnforceability` is a day (`Nat`): the day from which the
-- authority counts the 15 days. For the permission and `noExecutionInAppealPeriod` it is the
-- day the decision is executed.

def source (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18, 23/19",
    article }

/-- čl. 250 st. 4, sentence 2: "Ako rješenjem nije određen rok za izvršenje radnje, rješenje
postaje izvršno u roku od petnaest (15) dana od dana donošenja rješenja."

Conditions encoded: the decision orders an act ('radnja koja je predmet izvršenja', sentence 1)
and sets no time limit for it. Compliant: the 15 days are counted from the day of issue.

Restricted, like `fromEnforceability`, to the cases the model covers (`enforceableDay s ≠ none`;
MH-265). The restriction leaves cases out of the model. It is not a condition of either sentence,
so it is put in both norms alike: in `fromEnforceability` alone it made sentence 3 look strictly
narrower than sentence 2, so *lex specialis* (`BihLaw.Defeasible`) would have settled the pair
(docs/method.md, "Priority data"). -/
def fromIssue : Duty Case Nat :=
  { source := source "čl. 250 st. 4 rečenica 2"
    applies := fun s => s.ordersAct = true ∧ s.timeLimitSet = false ∧ enforceableDay s ≠ none
    compliant := fun s d => d = s.issueDay }

/-- čl. 250 st. 4, sentence 3: "Rješenjem ostavljeni rok za izvršenje rješenja, odnosno propisani
rok od petnaest (15) dana za izvršenje počinje da teče od dana kad rješenje, u smislu stavova 2 i
3 ovog člana postane izvršno."

Conditions encoded: the decision orders an act and sets no time limit (the 'propisani rok od
petnaest (15) dana' is the one of sentence 2, the only 15-day period the paragraph prescribes),
and it becomes enforceable under st. 2 on a known day (`enforceableDay`). Compliant: the fifteen
days are counted from that day. -/
def fromEnforceability : Duty Case Nat :=
  { source := source "čl. 250 st. 4 rečenica 3"
    applies := fun s => s.ordersAct = true ∧ s.timeLimitSet = false ∧ enforceableDay s ≠ none
    compliant := fun s d => enforceableDay s = some d }

/-- The witness decision: issued on 1 March, served on 10 March, appealable with the 15-day
period of čl. 211, no appeal lodged or waived. -/
def witness : Case :=
  { ordersAct := true, timeLimitSet := false, firstInstance := true, appealAllowed := true,
    appealSuspends := true, appealLodged := false, appealWaived := false, urgentMeasures := false,
    irreparableHarm := false,
    issueDay := 1, serviceDay := 10, appealDays := 15 }

/-- Witness: a first-instance decision orders the party to do something but sets no time limit;
it is issued on 1 March and served on 10 March, and the party does not appeal. Sentence 2 counts
the 15 days from 1 March; sentence 3 counts them from 25 March, when the appeal period ends and
the decision becomes enforceable under st. 2 tač. 1. The authority cannot count from both. -/
theorem conflict : DutyConflict fromIssue fromEnforceability :=
  ⟨witness, ⟨rfl, rfl, by simp [enforceableDay, witness]⟩,
    ⟨rfl, rfl, by simp [enforceableDay, witness]⟩, by
    intro d ⟨h1, h2⟩
    simp only [fromIssue, witness] at h1
    simp [fromEnforceability, enforceableDay, witness, h1] at h2⟩

/-- The conflict is not confined to the witness: for every first-instance decision without a
time limit that is appealable, not appealed (nor the appeal waived) and served no earlier than it
is issued, both
sentences apply and no start day satisfies both, because the appeal period ends after the day of
issue. -/
theorem conflict_whenever_appealable (s : Case)
    (hAct : s.ordersAct = true) (hNoLimit : s.timeLimitSet = false)
    (hFirst : s.firstInstance = true) (hAppeal : s.appealAllowed = true)
    (hSusp : s.appealSuspends = true) (hNotLodged : s.appealLodged = false)
    (hNotWaived : s.appealWaived = false)
    (hServed : s.issueDay ≤ s.serviceDay) (hPeriod : 0 < s.appealDays) :
    fromIssue.applies s ∧ fromEnforceability.applies s ∧
      ∀ d, ¬ (fromIssue.compliant s d ∧ fromEnforceability.compliant s d) := by
  have hDay : enforceableDay s = some (s.serviceDay + s.appealDays) := by
    simp [enforceableDay, hFirst, hNotLodged, hNotWaived, hAppeal, hSusp]
  refine ⟨⟨hAct, hNoLimit, by simp [hDay]⟩, ⟨hAct, hNoLimit, by simp [hDay]⟩, ?_⟩
  intro d ⟨h1, h2⟩
  have e1 : d = s.issueDay := h1
  have e2 : some (s.serviceDay + s.appealDays) = some d := by
    have h2' : enforceableDay s = some d := h2
    rw [hDay] at h2'
    exact h2'
  have e3 : s.serviceDay + s.appealDays = d := Option.some.inj e2
  omega

/-- čl. 250 st. 1 with st. 4 sentence 2: "Rješenje doneseno u upravnom postupku izvršava se pošto
postane izvršno." Read with sentence 2 alone, a decision without a time limit may be executed
once the 15 days from issue have run (by čl. 85 st. 2 the day of issue is not counted, so from
the 16th day after it).

Conditions encoded: as for `fromIssue`. Allowed: execution on any day after the 15th day from
issue. -/
def executeAfterIssuePeriod : Permission Case Nat :=
  { source := source "čl. 250 st. 1 i st. 4 rečenica 2"
    applies := fun s => s.ordersAct = true ∧ s.timeLimitSet = false
    allows := fun s day => s.issueDay + 15 < day }

/-- čl. 212 st. 1: "U toku roka za žalbu rješenje se ne može izvršiti." St. 2: "Izuzetno, rješenje se
može izvršiti u žalbenom roku, kao i pošto je žalba izjavljena, ako je to zakonom predviđeno ili
ako je riječ o preduzimanju hitnih mjera, ili ako bi usljed odgađanja izvršenja bila nanesena
nekoj stranci šteta koja se ne bi mogla popraviti."

Conditions encoded: an appeal is allowed (so there is an appeal period), no law provides for
execution during it (`appealSuspends`; sentence 2 of čl. 250 st. 4 is not such a law, see the
module doc), no urgent measures and no irreparable harm. Compliant: no execution on a day of the appeal period
(the days after service up to and including the last day of the period). -/
def noExecutionInAppealPeriod : Duty Case Nat :=
  { source := source "čl. 212 st. 1"
    applies := fun s => s.appealAllowed = true ∧ s.appealSuspends = true ∧
      s.urgentMeasures = false ∧ s.irreparableHarm = false
    compliant := fun s day => ¬ (s.serviceDay < day ∧ day ≤ s.serviceDay + s.appealDays) }

/-- Witness: the same decision. Sentence 2 with st. 2 allows execution on 17 March, after the 15
days from 1 March; the appeal period runs from 11 to 25 March, and čl. 212 st. 1 forbids
execution in it. -/
theorem execution_in_appeal_period :
    PermissionConflict executeAfterIssuePeriod noExecutionInAppealPeriod :=
  ⟨witness, 17, ⟨rfl, rfl⟩, ⟨rfl, rfl, rfl, rfl⟩,
    show witness.issueDay + 15 < 17 by decide,
    show ¬ ¬ (witness.serviceDay < 17 ∧ 17 ≤ witness.serviceDay + witness.appealDays) by decide⟩

/-! ## As a genuine conflict (MH-261, added in the cross-check MH-265)

The same two duties in `BihLaw.Defeasible`, unchanged: no exceptions, no priority data. -/

def fromIssueNorm : Norm Case Nat := fromIssue.toNorm
def fromEnforceabilityNorm : Norm Case Nat := fromEnforceability.toNorm

/-- No priority rule reconciles the two sentences: they are in one paragraph of one act (so *lex
posterior* does not order them), with the same conditions (so neither is *lex specialis*), and
neither says it prevails or gives way. The collision `conflict` proves is genuine. -/
theorem genuine : GenuineConflict fromIssueNorm fromEnforceabilityNorm := by
  obtain ⟨s, hc⟩ := (dutyConflict_iff _ _).1 conflict
  exact ⟨s, hc, unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0003
