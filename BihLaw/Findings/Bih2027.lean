import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2027: informing the Government about a requested guarantee when the state aid decision has not arrived: within 90 days (FBiH Zakon o dugu čl. 45 st. 8) vs excepted (guarantee rulebook čl. 7 st. 1)

Formalized in MH-1449; the condition `aidNeeded` added in the cross-check (MH-1796).

Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 45/25), čl. 45:
* st. 8: 'Federalno ministarstvo finansija dužno je, u roku ne kraćem od 30 dana i ne dužem od 90 dana od dana prijema potpunog zahtjeva za
  izdavanje garancije, izvršiti analizu dokumentacije i procjenu rizika, te Vladi Federacije, uz informaciju o traženoj garanciji, dostaviti: …';
* st. 9: 'U slučaju angažovanja profesionalnog vanjskog savjetnika za procjenu rizika, rok iz stava (8) ovog člana bit će produžen …'.
Čl. 49 applies čl. 45 to cantons, cities and municipalities too.

Pravilnik o postupku izdavanja garancija (Službene novine Federacije BiH 98/25):
* čl. 7 st. 1: 'Nadležno ministarstvo finansija, odnosno služba izdavaoca garancije dužni su, u roku ne kraćem od 30 dana i ne dužem od 90 dana od
  dana prijema propisno podnesenog zahtjeva i potpune dokumentacije, dostaviti nadležnoj vladi … informaciju o traženoj garanciji, izuzev u
  slučaju kada nije zaprimljena odluka odnosno mišljenje organa nadležnog za dodjelu državne pomoći, kao i sljedeće: …';
* čl. 6 st. 1 tač. i: the issuer's body carries out 'provjeru usklađenosti sa pravilima o državnoj pomoći, uključujući pribavljanje mišljenja ili
  odluke nadležnog organa, ako je primjenjivo'.

**The reading** (`Complete`): when a request is 'potpun'. `.documents`: when the documents the act and its bylaws ask of the applicant are filed.
`.withAidDecision`: only with the state aid decision as well; then the provisions never meet (`no_conflict_withAidDecision`). The finding rests
on the first:
* čl. 45 st. 7 speaks of 'potpune dokumentacije u skladu sa ovim Zakonom i propisima koji iz njega proizlaze', and the list of those bylaws
  (rulebook čl. 5 st. 3 and 4) does not have the decision; the issuer's body obtains it (čl. 6 st. 1 tač. i);
* čl. 7 st. 1 itself counts from 'potpune dokumentacije' and then excepts the missing decision. If the decision belonged to the complete
  documents, the time would not have begun and the exception would have no use.
Against it: a positive decision is a criterion for the guarantee (čl. 3 st. 1 tač. e), and čl. 5 st. 2 asks for documents that allow the
applicant to be judged by the criteria of čl. 3.

**What the exception allows.** It stands in the sentence that sets the duty and its time, so without the decision the rulebook does not require the
information within 90 days. Only that is encoded (a day after the 90th), not that the Ministry may stay silent for good.

**Priority.** A law and a bylaw; čl. 45 has no clause that gives way to the rulebook, and čl. 44 authorises the minister to prescribe the
procedure, not to change the time.
-/

namespace BihLaw.Findings.Bih2027

/-- A request for a guarantee. -/
structure Request where
  /-- Every document of čl. 5 of the rulebook is filed, in the proper form. -/
  documentsFiled : Bool
  /-- The state aid body must decide on the guarantee ('ako je primjenjivo', rulebook čl. 6 st. 1 tač. i). -/
  aidNeeded : Bool
  /-- The decision or opinion of the state aid body has been received. -/
  aidDecision : Bool
  /-- An outside adviser is engaged for the risk assessment, with this many days in the contract. -/
  adviserDays : Option Nat
  deriving Repr

/-- The day on which the Ministry informs the Government, counted from the receipt of the complete request. -/
abbrev Day := Nat

/-- When a request is 'potpun'. -/
inductive Complete where
  | documents
  | withAidDecision
  deriving Repr, DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/25", article := article }

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku izdavanja garancija",
    gazette := "Službene novine Federacije BiH 98/25", article := article }

/-- Čl. 45 st. 9: the time of st. 8 is extended where an outside adviser is engaged. -/
def adviserEngaged : Exception Request :=
  { source := law "čl. 45 st. 9", holds := fun q => q.adviserDays.isSome = true }

/-- Čl. 45 st. 8. Conditions encoded: the request is complete; st. 9 is the exception. Compliant: the Government is informed on day 30 to 90. -/
def within90 (r : Complete) : Norm Request Day :=
  { source := law "čl. 45 st. 8"
    enacted := 20250626
    scope := fun q => q.documentsFiled = true ∧ (r = .withAidDecision → q.aidDecision = true)
    exceptions := [adviserEngaged]
    deontic := .duty fun _ d => 30 ≤ d ∧ d ≤ 90 }

/-- Čl. 7 st. 1, the words from 'izuzev'. Conditions encoded: the documents are complete, a state aid decision is needed and it has not been received.
Allowed: informing the Government after the 90th day. -/
def mayWait : Norm Request Day :=
  { source := rulebook "čl. 7 st. 1"
    enacted := 20251225
    scope := fun q => q.documentsFiled = true ∧ q.aidDecision = false ∧ q.aidNeeded = true
    deontic := .permission fun _ d => 90 < d }

/-- A public enterprise has filed every document; no adviser is engaged; the state aid body has not answered. -/
def witness : Request := { documentsFiled := true, aidNeeded := true, aidDecision := false, adviserDays := none }

/-- The Ministry waits for the state aid body and informs the Government on day 120. The rulebook excepts this case from its 90 days; the law
does not. A law and a bylaw, no yielding clause: genuine. -/
theorem conflict : GenuineConflict (within90 .documents) mayWait :=
  ⟨witness, ⟨⟨⟨rfl, fun h => Complete.noConfusion h⟩, fun e he h => by
      cases List.mem_singleton.1 he
      exact Bool.noConfusion (show false = true from h)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨120, show (90 : Nat) < 120 by decide, show ¬ ((30 : Nat) ≤ 120 ∧ (120 : Nat) ≤ 90) by decide⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if a request is complete only with the state aid decision, the law's time has not begun where the rulebook's exception applies. -/
theorem no_conflict_withAidDecision : ¬ GenuineConflict (within90 .withAidDecision) mayWait :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => Bool.noConfusion ((ha.1.2 rfl).symm.trans hb.1.2.1)

end BihLaw.Findings.Bih2027
