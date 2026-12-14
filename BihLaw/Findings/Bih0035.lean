import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0035: the 15 days of čl. 255 st. 5, counted 'od dana dostavljanja' (sentence 2) and from enforceability (sentence 3)

Zakon o opštem upravnom postupku of Republika Srpska, čl. 255 st. 5. When a decision orders an
act but sets no time limit for it, sentence 2 makes the decision enforceable within 15 days
**from the day it is served** ('od dana dostavljanja rešenja'). Sentence 3 starts that same
'propisani rok od 15 dana za izvršenje' on the day the decision becomes enforceable 'u smislu
st. 2. i 3.', which for an appealable first-instance decision that is not appealed is the day the
appeal period runs out (st. 3 tač. 1), itself 15 days from service (čl. 215). The two sentences
give one period two different first days. They agree only where the decision is enforceable on
service (st. 3 tač. 2 and 3).

The RS counterpart of BIH-0001 (state), BIH-0002 (FBiH) and BIH-0003 (Brčko), which count
sentence 2 from issue ('donošenja'); a parallel in separate legal orders, not a conflict between
them. Text: the corpus's hand consolidation (13/02 with 87/07, 50/10 and 66/18 applied); the
paragraph is unchanged since 13/02. RS numbers no paragraphs: 'st. N' is the N-th paragraph.
-/

namespace BihLaw.Findings.Bih0035

/-- A decision in an administrative procedure, with its day of service. -/
structure Case where
  /-- The decision orders the party to perform an act ('radnja koja je predmet izvršenja'). -/
  ordersAct : Bool
  /-- The decision sets a time limit for performing the act ('u rešenju određeno da se radnja …
  može izvršiti u ostavljenom roku', st. 5 sentence 1). -/
  timeLimitSet : Bool
  /-- It is a first-instance decision (st. 3). -/
  firstInstance : Bool
  /-- An appeal against it is allowed (st. 3 tač. 2 is the other case). -/
  appealAllowed : Bool
  /-- The appeal postpones execution: no law provides otherwise (st. 3 tač. 3, čl. 196 st. 5). -/
  appealSuspends : Bool
  /-- An appeal has been lodged (st. 3 tač. 4; not modelled further). -/
  appealLodged : Bool
  /-- The day the decision is served on the party ('dan dostavljanja rešenja'; čl. 215: the
  appeal period counts from it). -/
  serviceDay : Nat
  /-- The appeal period in days: 15 'ako zakonom nije drukčije određeno' (čl. 215). -/
  appealDays : Nat
  deriving Repr

/-- The day a first-instance decision becomes enforceable under st. 3 tač. 1–3, if one of them
applies: service when no appeal is allowed (tač. 2) or the appeal does not postpone execution
(tač. 3), otherwise the last day of the appeal period, counted from service (tač. 1 with čl. 215;
by čl. 88 st. 2 the day of service is not counted). Decisions under appeal (tač. 4) and
second-instance decisions (st. 4) are left out; leaving cases out can only remove conflicts. -/
def enforceableDay (s : Case) : Option Nat :=
  if s.firstInstance && !s.appealLodged then
    if !s.appealAllowed || !s.appealSuspends then some s.serviceDay
    else some (s.serviceDay + s.appealDays)
  else none

-- The conduct is a day (`Nat`): the day from which the authority counts the 15 days.

def source (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o opštem upravnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18",
    article }

/-- čl. 255 st. 5, sentence 2: "Ako rešenjem nije određen rok za izvršenje radnje, rešenje
postaje izvršno u roku od 15 dana od dana dostavljanja rešenja."

Conditions encoded: the decision orders an act ('radnja koja je predmet izvršenja', sentence 1)
and sets no time limit for it. Compliant: the 15 days are counted from the day of service.

Restricted, like `fromEnforceability`, to the cases the model covers (`enforceableDay s ≠ none`;
MH-265). The restriction leaves cases out of the model. It is not a condition of either sentence,
so it is put in both norms alike: in `fromEnforceability` alone it made sentence 3 look strictly
narrower than sentence 2, so *lex specialis* (`BihLaw.Defeasible`) would have settled the pair
(docs/method.md, "Priority data"). -/
def fromService : Duty Case Nat :=
  { source := source "čl. 255 st. 5 rečenica 2"
    applies := fun s => s.ordersAct = true ∧ s.timeLimitSet = false ∧ enforceableDay s ≠ none
    compliant := fun s d => d = s.serviceDay }

/-- čl. 255 st. 5, sentence 3: "Rešenjem ostavljeni rok za izvršenje rešenja, odnosno propisani
rok od 15 dana za izvršenje počinje da teče od dana kad rešenje, u smislu st. 2. i 3. ovog člana,
postane izvršno."

Conditions encoded: the decision orders an act and sets no time limit (the 'propisani rok od 15
dana' is the one of sentence 2, the only 15-day period the paragraph prescribes), and it becomes
enforceable under st. 3 on a known day (`enforceableDay`). Compliant: the 15 days are counted
from that day. -/
def fromEnforceability : Duty Case Nat :=
  { source := source "čl. 255 st. 5 rečenica 3"
    applies := fun s => s.ordersAct = true ∧ s.timeLimitSet = false ∧ enforceableDay s ≠ none
    compliant := fun s d => enforceableDay s = some d }

/-- The witness decision: served on 10 March, appealable with the 15-day period of čl. 215,
no appeal lodged. -/
def witness : Case :=
  { ordersAct := true, timeLimitSet := false, firstInstance := true, appealAllowed := true,
    appealSuspends := true, appealLodged := false, serviceDay := 10, appealDays := 15 }

/-- Witness: a first-instance decision orders the party to do something but sets no time limit;
it is served on 10 March and the party does not appeal. Sentence 2 counts the 15 days from
10 March (they end on 25 March); sentence 3 counts them from 25 March, when the appeal period
ends and the decision becomes enforceable under st. 3 tač. 1 (they end on 9 April). The
authority cannot count from both. -/
theorem conflict : DutyConflict fromService fromEnforceability :=
  ⟨witness, ⟨rfl, rfl, by simp [enforceableDay, witness]⟩,
    ⟨rfl, rfl, by simp [enforceableDay, witness]⟩, by
    intro d ⟨h1, h2⟩
    simp only [fromService, witness] at h1
    simp [fromEnforceability, enforceableDay, witness, h1] at h2⟩

/-- The conflict is not confined to the witness: for every appealable first-instance decision
without a time limit that is not appealed, both sentences apply and no start day satisfies both,
because the appeal period ends after the day of service. -/
theorem conflict_whenever_appealable (s : Case)
    (hAct : s.ordersAct = true) (hNoLimit : s.timeLimitSet = false)
    (hFirst : s.firstInstance = true) (hAppeal : s.appealAllowed = true)
    (hSusp : s.appealSuspends = true) (hNotLodged : s.appealLodged = false)
    (hPeriod : 0 < s.appealDays) :
    fromService.applies s ∧ fromEnforceability.applies s ∧
      ∀ d, ¬ (fromService.compliant s d ∧ fromEnforceability.compliant s d) := by
  have hDay : enforceableDay s = some (s.serviceDay + s.appealDays) := by
    simp [enforceableDay, hFirst, hNotLodged, hAppeal, hSusp]
  refine ⟨⟨hAct, hNoLimit, by simp [hDay]⟩, ⟨hAct, hNoLimit, by simp [hDay]⟩, ?_⟩
  intro d ⟨h1, h2⟩
  have e1 : d = s.serviceDay := h1
  have e2 : some (s.serviceDay + s.appealDays) = some d := by
    have h2' : enforceableDay s = some d := h2
    rw [hDay] at h2'
    exact h2'
  have e3 : s.serviceDay + s.appealDays = d := Option.some.inj e2
  omega

/-- Where the decision is enforceable on service (no appeal allowed, st. 3 tač. 2, or the appeal
does not postpone execution, tač. 3) the two sentences agree: counting from service honours
both. -/
theorem agree_when_enforceable_on_service (s : Case)
    (hFirst : s.firstInstance = true) (hNotLodged : s.appealLodged = false)
    (hOnService : s.appealAllowed = false ∨ s.appealSuspends = false) :
    fromService.compliant s s.serviceDay ∧ fromEnforceability.compliant s s.serviceDay := by
  refine ⟨rfl, ?_⟩
  show enforceableDay s = some s.serviceDay
  rcases hOnService with h | h <;> simp [enforceableDay, hFirst, hNotLodged, h]

/-! ## As a genuine conflict (MH-261, added in the cross-check MH-265)

The same two duties in `BihLaw.Defeasible`, unchanged: no exceptions, no priority data. -/

def fromServiceNorm : Norm Case Nat := fromService.toNorm
def fromEnforceabilityNorm : Norm Case Nat := fromEnforceability.toNorm

/-- No priority rule reconciles the two sentences: they are in one paragraph of one act (so *lex
posterior* does not order them), with the same conditions (so neither is *lex specialis*), and
neither says it prevails or gives way. The collision `conflict` proves is genuine. -/
theorem genuine : GenuineConflict fromServiceNorm fromEnforceabilityNorm := by
  obtain ⟨s, hc⟩ := (dutyConflict_iff _ _).1 conflict
  exact ⟨s, hc, unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0035
