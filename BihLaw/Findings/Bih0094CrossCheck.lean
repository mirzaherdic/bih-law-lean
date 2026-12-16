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
  candidate files a complete request for a new one "najkasnije 30 dana od dana razrješenja"), and
  the Odluka čl. 3 st. 3, čl. 5, čl. 6, čl. 9, which set no time limit for the Agency's decision on
  a supervisory board candidate (the 30 days of čl. 7 st. 16 and čl. 8 st. 5, 8 are for the
  management board).

**The collision.** The Agency revokes a member's consent (say under čl. 53 st. 1 tač. c, for breach
of duties). The general meeting is convened urgently; at that first session no candidate holds the
Agency's prior consent (none was asked for in advance, or the Agency has not yet decided, or it
refused). Čl. 53 st. 4 requires the meeting to dismiss the member and appoint a new one at that
session; čl. 51 st. 1 forbids appointing anyone without prior consent. Every course breaks one:
appointing nobody breaks st. 4, appointing a person without consent breaks čl. 51 st. 1, and a
person with consent is not there to appoint.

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
* *Feasibility.* A person with consent can be appointed only if one exists at the session
  (`consentedCandidate`); this is put in the conduct the situation makes possible, not in either
  norm's conditions.
-/

namespace BihLaw.Findings.Bih0094CrossCheck

open BihLaw

/-- The first session of a bank's general meeting after the Agency revoked the consent of a member
of its supervisory board (čl. 53 st. 1, ground c). -/
structure Situation where
  /-- at the session some candidate holds the Agency's prior consent for the seat -/
  consentedCandidate : Bool
  deriving Repr, DecidableEq

/-- Whom the meeting appoints to the seat. -/
inductive Appointee where
  | nobody
  | withConsent
  | withoutConsent
  deriving Repr, DecidableEq

/-- What the meeting decides at the session. -/
structure Conduct where
  /-- dismisses the member whose consent was revoked -/
  dismisses : Bool
  appointee : Appointee
  deriving Repr, DecidableEq

/-- The meeting can appoint a person with consent only if there is one. -/
def Possible (s : Situation) (c : Conduct) : Prop :=
  c.appointee = .withConsent → s.consentedCandidate = true

instance (s : Situation) (c : Conduct) : Decidable (Possible s c) :=
  inferInstanceAs (Decidable (_ → _))

/-- Conduct čl. 51 st. 1 allows: no appointee without consent, among the courses possible. -/
def ConsentOk (s : Situation) (c : Conduct) : Prop :=
  Possible s c ∧ c.appointee ≠ .withoutConsent

/-- Conduct čl. 53 st. 4 requires: dismiss and appoint someone, among the courses possible. -/
def ReplaceOk (s : Situation) (c : Conduct) : Prop :=
  Possible s c ∧ c.dismisses = true ∧ c.appointee ≠ .nobody

instance (s : Situation) (c : Conduct) : Decidable (ConsentOk s c) :=
  inferInstanceAs (Decidable (_ ∧ _))

instance (s : Situation) (c : Conduct) : Decidable (ReplaceOk s c) :=
  inferInstanceAs (Decidable (_ ∧ _))

def zob (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

/-- Zakon o bankama čl. 51 st. 1. Conditions: an appointment of a member of a bank's supervisory
board (every session of the situation type, which is about filling the seat). Lawful: appointing no
one, or "samo lice koje je dobilo prethodnu saglasnost Agencije", among the courses possible. -/
def consentRule : Norm Situation Conduct :=
  { source := zob "čl. 51 st. 1",
    enacted := 20170420,
    scope := fun _ => True,
    deontic := .duty ConsentOk }

/-- Zakon o bankama čl. 53 st. 4. Conditions: "Ako Agencija ukine saglasnost za imenovanje člana
nadzornog odbora", "na prvoj narednoj sjednici" of the general meeting (every situation of the
type). Duty: "donijeti odluku o razrješenju člana nadzornog odbora i imenovanju novog člana". -/
def replaceRule : Norm Situation Conduct :=
  { source := zob "čl. 53 st. 4",
    enacted := 20170420,
    scope := fun _ => True,
    deontic := .duty ReplaceOk }

/-- No candidate holds consent at the urgently convened session. -/
def witness : Situation := { consentedCandidate := false }

theorem collide : Collide consentRule replaceRule witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro ⟨d, a⟩ ⟨⟨hp, hn⟩, _, _, ha⟩
  cases a with
  | nobody => exact ha rfl
  | withConsent => exact absurd (hp rfl) (by decide)
  | withoutConsent => exact hn rfl

/-- One act, one rank, the same conditions, no clause on priority: neither is settled. -/
theorem unsettled : ¬ Settled consentRule replaceRule ∧ ¬ Settled replaceRule consentRule :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The Agency revokes a supervisory board member's consent for breach of duties; at the general
meeting's first, urgently convened session no candidate holds the Agency's prior consent. Čl. 53
st. 4 requires the meeting to appoint a new member at that session, čl. 51 st. 1 forbids appointing
anyone without prior consent, and no one with consent is there to appoint. -/
theorem conflict : GenuineConflict consentRule replaceRule :=
  ⟨witness, collide, unsettled⟩

/-- With a consented candidate at the session, both are honoured: dismiss and appoint that
candidate. The conflict is only the case of the witness. -/
theorem compatible_with_candidate :
    ∃ c, ConsentOk ⟨true⟩ c ∧ ReplaceOk ⟨true⟩ c :=
  ⟨⟨true, .withConsent⟩, by decide, by decide⟩

end BihLaw.Findings.Bih0094CrossCheck
