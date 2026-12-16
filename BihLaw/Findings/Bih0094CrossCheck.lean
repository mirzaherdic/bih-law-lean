import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0094, cross-check (MH-339)

Second formalization, written without reading `BihLaw.Findings.Bih0094` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/fbih/zakon-o-bankama/` (27/17, 22/25, 59/26, consolidated in the corpus), with the
Odluka o uslovima i postupku za izdavanje i odbijanje izdavanja saglasnosti … (90/17) read for the
consent procedure.

**The texts.**

* Zakon o bankama čl. 51 st. 1: "Članom nadzornog odbora banke može biti imenovano samo lice koje
  je dobilo prethodnu saglasnost Agencije za obavlјanje funkcije člana nadzornog odbora."
* čl. 53 st. 1: the Agency "će ukinuti saglasnost za člana nadzornog odbora banke" on the grounds of
  tač. a) to e) (false documents, conditions of čl. 48 no longer met, breach of čl. 55 and 56,
  failure to take office within six months, an external or special administrator appointed);
  st. 2: "Ukidanje saglasnosti Agencije znači prestanak obavlјanja funkcije člana nadzornog odbora
  banke."
* čl. 53 st. 4: "Ako Agencija ukine saglasnost za imenovanje člana nadzornog odbora, skupština
  banke dužna je, na prvoj narednoj sjednici, koja mora biti hitno sazvana, donijeti odluku o
  razrješenju člana nadzornog odbora i imenovanju novog člana."
* Read for context: čl. 51 st. 2–7 (the bank or founders ask for consent, with the documents of
  st. 3; the Agency decides on them and refuses when the conditions of čl. 48 are not met or the
  bank's assessment is missing or negative), čl. 52 st. 2 (a bank that dismisses a member with no
  candidate files a complete request for a new one "najkasnije 30 dana od dana razrješenja"), čl. 44
  st. 3 (an extraordinary general meeting is announced at least 14 days ahead), and the Odluka čl. 3
  st. 3, čl. 6 st. 15–16 (an interview, then the Agency's decision "u roku od 30 dana od dana
  podnošenja urednog odnosno kompletnog zahtjeva"), čl. 9.

  *Corrected after the comparison (MH-339):* the version of this module committed before the first
  module was opened said the Odluka sets no time limit for supervisory board candidates; čl. 6 st. 16
  sets 30 days. It also took "no candidate with consent at the session" as a plain fact, though it
  depends on when the session is held, which 'hitno' governs; the open term `urgent` below was added
  after reading the first module, which models it so.

**The collision.** The Agency revokes a member's consent (say under čl. 53 st. 1 tač. c, for breach
of duties); the bank has no candidate who already holds consent. It can hold the session 14 days
on at the earliest; a consent needs a complete request, the bank's assessment, an interview and up
to 30 days. If a session that waits for the consent procedure is not "hitno sazvana" (an open term,
`urgent`, for the Agency in supervision and the courts), čl. 53 st. 4 requires the meeting to
dismiss the member and appoint a new one at a session held before any consent can exist, and čl. 51
st. 1 forbids appointing anyone without prior consent. Every course breaks one: waiting breaks the
urgency, appointing nobody breaks st. 4, appointing a person without consent breaks čl. 51 st. 1.
If waiting is still urgent, the meeting appoints the consented candidate and both are honoured
(`compatible_if_waiting_urgent`).

**Readings.**

* *The situation type* is the replacement of a member whose consent the Agency revoked, at the
  meeting's first session after the revocation, for both norms alike. Čl. 51 st. 1 governs every
  appointment of a member, so on a wider type (every session that appoints a member) čl. 53 st. 4
  would be the narrower norm and the framework's `specialis` would settle the collision for it: the
  meeting would have to appoint a person without consent. That is not a reading of the law. Čl. 53
  st. 4 says when the seat is to be filled, not who may fill it; it is no special rule on
  eligibility. Where the law lets a person be appointed without prior consent it says so in terms
  ("bez prethodne saglasnosti Agencije", čl. 65 st. 12 for an acting chair of the management board),
  and the consent of čl. 51 st. 1 is the Agency's check on fitness that the revocation itself
  enforces. Nor does čl. 51 st. 1 prevail by specialis: it is the broader norm. Read together, the
  two collide only where no consented candidate exists at the session, and no priority rule decides
  that case (`unsettled_within_act` on the common situation type).
* *Appointment "subject to consent".* Čl. 51 st. 1 asks for consent obtained before the appointment
  ("prethodnu", "koje je dobilo"), so appointing a person and asking for consent afterwards does not
  honour it.
* *Ground e) of čl. 53 st. 1* (an external or special administrator appointed) may carry its own
  rules on the bank's organs; the witness uses ground c), so nothing rests on it.
* *Feasibility.* A person with consent can be appointed only at a session that waited for the
  consent procedure, or if such a person is at hand anyway (`Possible`); this is put in the conduct
  the situation makes possible, in both norms alike.
-/

namespace BihLaw.Findings.Bih0094CrossCheck

open BihLaw

/-- The first session of a bank's general meeting after the Agency revoked the consent of a member
of its supervisory board (čl. 53 st. 1, ground c). -/
structure Situation where
  /-- a candidate who already holds the Agency's prior consent for the seat is at hand -/
  consentedCandidateAtHand : Bool
  deriving Repr, DecidableEq

/-- Whom the meeting appoints to the seat. -/
inductive Appointee where
  | nobody
  | withConsent
  | withoutConsent
  deriving Repr, DecidableEq

/-- What the bank and its meeting do. -/
structure Conduct where
  /-- the session is held only once the consent procedure for a new candidate is over -/
  waits : Bool
  /-- the meeting dismisses the member whose consent was revoked -/
  dismisses : Bool
  appointee : Appointee
  deriving Repr, DecidableEq

/-- A person with consent can be appointed only at a session that waited for the consent procedure,
or if one is at hand anyway. -/
def Possible (s : Situation) (c : Conduct) : Prop :=
  c.appointee = .withConsent → c.waits = true ∨ s.consentedCandidateAtHand = true

def zob (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

/-- Čl. 53 st. 4. `Holds s`: in `s`, a session held only after the consent procedure is not
"hitno sazvana". -/
def urgent : OpenTerm Situation :=
  { term := "koja mora biti hitno sazvana",
    source := zob "čl. 53 st. 4",
    decidedBy := "the Banking Agency of the Federation in supervision, under the courts' review",
    why := "the law sets no period; whether waiting for the consent procedure (14 days' notice of the meeting, up to 30 days for the Agency's decision) is still urgent is a judgement" }

/-- Conduct čl. 51 st. 1 allows: no appointee without consent, among the courses possible. -/
def ConsentOk (s : Situation) (c : Conduct) : Prop :=
  Possible s c ∧ c.appointee ≠ .withoutConsent

/-- Conduct čl. 53 st. 4 requires: an urgent session (waiting only where that is still urgent) that
dismisses and appoints someone, among the courses possible. -/
def ReplaceOk (s : Situation) (c : Conduct) : Prop :=
  Possible s c ∧ (c.waits = true → ¬ urgent.Holds s) ∧ c.dismisses = true ∧ c.appointee ≠ .nobody

/-- Zakon o bankama čl. 51 st. 1. Conditions: an appointment of a member of a bank's supervisory
board (every session of the situation type, which is about filling the seat). Lawful: appointing no
one, or "samo lice koje je dobilo prethodnu saglasnost Agencije". -/
def consentRule : Norm Situation Conduct :=
  { source := zob "čl. 51 st. 1",
    enacted := 20170420,
    scope := fun _ => True,
    deontic := .duty ConsentOk }

/-- Zakon o bankama čl. 53 st. 4. Conditions: "Ako Agencija ukine saglasnost za imenovanje člana
nadzornog odbora", "na prvoj narednoj sjednici" of the general meeting (every situation of the
type). Duty: at a session "koja mora biti hitno sazvana", "donijeti odluku o razrješenju člana
nadzornog odbora i imenovanju novog člana". -/
def replaceRule : Norm Situation Conduct :=
  { source := zob "čl. 53 st. 4",
    enacted := 20170420,
    scope := fun _ => True,
    deontic := .duty ReplaceOk }

/-- No candidate with consent is at hand when the consent is revoked. -/
def witness : Situation := { consentedCandidateAtHand := false }

theorem collide (h : Determined [urgent] witness) : Collide consentRule replaceRule witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro ⟨w, d, a⟩ ⟨⟨hp, hn⟩, _, hw, _, ha⟩
  cases w with
  | true => exact hw rfl (h _ (List.Mem.head _))
  | false =>
    cases a with
    | nobody => exact ha rfl
    | withConsent => exact Bool.noConfusion ((hp rfl).elim id id)
    | withoutConsent => exact hn rfl

/-- One act, one rank, the same conditions, no clause on priority: neither is settled. -/
theorem unsettled : ¬ Settled consentRule replaceRule ∧ ¬ Settled replaceRule consentRule :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The Agency revokes a supervisory board member's consent for breach of duties and the bank has no
candidate holding consent. If a session that waits for the consent procedure (14 days' notice, up to
30 days for the Agency) is not "hitno sazvana" (the hypothesis), čl. 53 st. 4 requires the meeting
to appoint a new member at a session held before any consent can exist, and čl. 51 st. 1 forbids
appointing anyone without prior consent. -/
theorem conflict (h : Determined [urgent] witness) : GenuineConflict consentRule replaceRule :=
  ⟨witness, collide h, unsettled⟩

/-- If waiting for the consent procedure is still urgent, the meeting waits, dismisses and appoints
the consented candidate: both are honoured. -/
theorem compatible_if_waiting_urgent (s : Situation) (h : ¬ urgent.Holds s) :
    ConsentOk s ⟨true, true, .withConsent⟩ ∧ ReplaceOk s ⟨true, true, .withConsent⟩ :=
  ⟨⟨fun _ => Or.inl rfl, fun e => Appointee.noConfusion e⟩,
    ⟨fun _ => Or.inl rfl, fun _ => h, rfl, fun e => Appointee.noConfusion e⟩⟩

end BihLaw.Findings.Bih0094CrossCheck
