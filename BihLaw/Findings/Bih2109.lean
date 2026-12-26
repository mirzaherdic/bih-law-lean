import BihLaw.Defeasible

/-!
# BIH-2109: repeated requests for information received less than 90 days ago, an abuse of the right: no decision, or a refusal by a decision (state Zakon o slobodi pristupa informacijama čl. 26 st. 2 tač. a against čl. 26 st. 6 tač. d)

Formalized in MH-1556. Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (ZOSPI; Službeni glasnik BiH 61/23).

* Čl. 26 st. 2 tač. a: 'Institucija BiH ne donosi rješenje po zahtjevu u slučaju: a) kad obavještava korisnika da je istu informaciju već dobio, a nije protekao rok od 90 dana
  računajući od dana podnošenja prethodnog zahtjeva'.
* Čl. 26 st. 6 tač. d: 'Institucija BiH će rješenjem odbiti zahtjev ako: … jedan ili više međusobno povezanih podnosilaca putem jednog ili više funkcionalno povezanih zahtjeva očito
  zloupotrebljava pravo na pristup informacijama, a posebno kad zbog učestalih zahtjeva za njihovu dostavu ili istovrsnih informacija ili zahtjeva kojima se traži veliki broj
  informacija dolazi do opterećivanja rada i redovnog funkcioniranja institucija BiH.'

**The conditions cross.** A single repeated request within 90 days falls under tač. a and is no abuse; an abuse by requests for masses of information never received falls under tač. d
only. Tač. d names frequent requests for the same kind of information itself, so it was not written for other cases only. One act, one article, no clause between the paragraphs.

**Open term.** Whether the applicant 'očito zloupotrebljava' the right is for the institution to determine; 'a posebno kad' gives examples, not a definition. The theorem takes three
determinations as hypotheses: the daily requests are an abuse, the mass requests are an abuse, one polite repetition is none. The last two only show that neither rule contains the other.

**The reading the result rests on.** 'Kad obavještava' in tač. a is read as a ground on which no decision is made. St. 3 calls the points of st. 2 'razlozi', and čl. 28 st. 3 gives an appeal
where the institution 'ne donosi rješenje iz člana 26. stav (2)'. Against it: st. 3 makes the notice a duty for tač. b to e and leaves out tač. a. If the institution may choose
whether to give the notice of tač. a, it can refuse by a decision and honours both (`no_collision_if_choice`).
-/

namespace BihLaw.Findings.Bih2109

open BihLaw

/-- A proper request to a state institution, with those that preceded it. -/
structure Request where
  /-- the user has already received the same information -/
  alreadyReceived : Bool
  /-- days since the previous request was filed -/
  daysSincePrevious : Nat
  /-- how many requests the applicant filed in the last month -/
  requestsInMonth : Nat
  /-- a large number of pieces of information is asked for -/
  massOfInformation : Bool
  deriving DecidableEq, Repr

/-- How the institution answers. -/
structure Answer where
  /-- it notifies the user that the information was already received -/
  notifies : Bool
  /-- it makes a decision refusing the request -/
  refusesByDecision : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 61/23", article }

/-- The abuse of čl. 26 st. 6 tač. d. -/
def abuse : OpenTerm Request :=
  { term := "očito zloupotrebljava pravo na pristup informacijama", source := src "čl. 26 st. 6 tač. d",
    decidedBy := "the institution deciding on the request, under review by the appeals council and the court",
    why := "the act gives examples ('a posebno kad'), no measure of frequency or burden" }

/-- Čl. 26 st. 2 tač. a (quoted above). Conditions: the same information was received, and 90 days have not passed since the previous request. The day of that request
is not counted (state Zakon o upravnom postupku čl. 91 st. 2, by čl. 51 of this law), so the 90th day is still within the period (corrected in the cross-check, MH-1893; it was `< 90`).
Compliant: no decision is made. -/
def noDecision : Norm Request Answer :=
  { source := src "čl. 26 st. 2 tač. a"
    scope := fun r => r.alreadyReceived = true ∧ r.daysSincePrevious ≤ 90
    deontic := .duty fun _ a => a.refusesByDecision = false }

/-- Čl. 26 st. 6 tač. d (quoted above). Condition: a plain abuse of the right. Compliant: a decision that refuses. -/
def refuse : Norm Request Answer :=
  { source := src "čl. 26 st. 6 tač. d"
    scope := fun r => abuse.Holds r
    deontic := .duty fun _ a => a.refusesByDecision = true }

/-- The same document asked for again every day for a month. -/
def daily : Request := ⟨true, 1, 30, false⟩

/-- One repetition after two months. -/
def once : Request := ⟨true, 60, 1, false⟩

/-- Daily requests for masses of information never received. -/
def mass : Request := ⟨false, 1, 30, true⟩

/-- The witness in words: a user who has received a document asks for it again every day for a month and burdens the institution's work. The same information was received less than
90 days ago, so no decision is made; the requests are an abuse, so the institution must refuse by a decision. -/
theorem conflict (hDaily : abuse.Holds daily) (hMass : abuse.Holds mass) (hOnce : ¬ abuse.Holds once) : GenuineConflict noDecision refuse :=
  ⟨daily, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl hDaily,
      fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := once) ⟨rfl, by decide⟩ hOnce)
      (not_moreSpecific_of (t := mass) hMass (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The reading **not** taken: tač. a binds only an institution that chooses to give the notice. -/
def noDecisionIfNotified : Norm Request Answer :=
  { noDecision with deontic := .duty fun _ a => a.notifies = true → a.refusesByDecision = false }

theorem no_collision_if_choice (r : Request) : ¬ Collide noDecisionIfNotified refuse r :=
  fun ⟨_, _, h⟩ => h ⟨false, true⟩ ⟨fun h => Bool.noConfusion h, rfl⟩

end BihLaw.Findings.Bih2109
