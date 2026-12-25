import BihLaw.Defects

/-!
# BIH-2111 (rejected): a state institution that alone holds international information it does not own, and the duty to cede the request to its holder (state Zakon o slobodi pristupa informacijama čl. 23 st. 7): no impossible duty

Formalized in MH-1556. Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine (ZOSPI; Službeni glasnik BiH 61/23).

* Čl. 23 st. 7: 'Ako institucija BiH koja je zaprimila zahtjev nije vlasnik informacije, dužna je u roku od osam dana … ustupiti zahtjev instituciji BiH koja, u skladu sa svojim
  nadležnostima, posjeduje informaciju …, a u tom slučaju rok za rješavanje zahtjeva teče od dana kada je zahtjev zaprimila institucija BiH kojoj je upućen.'
* Čl. 5 tač. i: the owner of international information is the 'organ druge države ili međunarodne organizacije u okviru čijeg djelokruga je nastala'.
* Čl. 23 st. 8: a conclusion where the institution neither holds the information nor can find the owner. St. 9: requests for classified information.
* Čl. 25 st. 1: 'institucija BiH obavezna je rješenjem odlučiti po zahtjevu'. Čl. 5 tač. c: information is content an institution 'sačinila, primijenila ili dobila'. Čl. 19 st. 1: what an institution holds is public.

**The reading.** St. 7 describes the recipient by a relation: the institution that holds the information. It sends a request on to where the information is, and the duty is owed where there is
such an institution other than the one that received the request; its last clause, a new time limit from the day the other one receives it, supposes the same. Where the information already lies with the
institution asked, there is nowhere to send the request, and the general duty of čl. 25 st. 1 to decide remains. BIH-2023 reads a duty towards a recipient described by a relation in the same way. The duty can then always be
met (`not_defect`), and it keeps its cases, international information that a second institution holds among them (`keeps_cases`).

**What the rejection rests on.** The condition of st. 7 is ownership and the text has no exception for the sole holder. Read without the relation, no conduct would meet it
(`impossible_if_unconditional`). That čl. 23 st. 1 gives the decision to the owner, and nobody in BiH owns international information, is a flaw of drafting; the claim here is only about st. 7.
-/

namespace BihLaw.Findings.Bih2111

open BihLaw

/-- A request for unclassified information that some institution of BiH holds. -/
structure Request where
  /-- the institution that received the request owns the information (čl. 5 tač. i) -/
  owner : Bool
  /-- that institution holds it -/
  holds : Bool
  /-- another institution of BiH holds it in line with its competences -/
  otherHolds : Bool
  deriving DecidableEq, Repr

/-- Conduct: the request is ceded within eight days to another institution that holds the information. -/
abbrev Cedes := Bool

/-- Čl. 23 st. 7 (quoted above), with the cases in which cession is owed left open as `owed`. Condition: the institution is not the owner. Compliant: the request is ceded where that is
owed, and only an institution that holds the information, other than the one ceding, can be the recipient. -/
def cede (owed : Request → Prop) : Norm Request Cedes :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o slobodi pristupa informacijama na nivou institucija Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 61/23", article := "čl. 23 st. 7" }
    scope := fun r => r.owner = false
    deontic := .duty fun r c => (owed r → c = true) ∧ (c = true → r.otherHolds = true) }

/-- St. 7 as read here: owed where another institution holds the information. -/
def duty : Norm Request Cedes := cede fun r => r.otherHolds = true

/-- **The rejection**: the duty can be met in every case. -/
theorem not_defect : ¬ ImpossibleDuty duty :=
  not_impossibleDuty_of_meetable (n := duty) rfl fun s _ => ⟨s.otherHolds, fun h => h, fun h => h⟩

/-- Where a second institution holds the international information, the request must be ceded, also by one that has a copy. -/
theorem keeps_cases : duty.applies ⟨false, true, true⟩ ∧
    ∀ c : Cedes, ((Request.otherHolds ⟨false, true, true⟩ = true → c = true) ∧ (c = true → Request.otherHolds ⟨false, true, true⟩ = true)) → c = true :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, fun _ h => h.1 rfl⟩

/-- The reading **not** taken, that of the candidate: cession is owed in every case. Then a sole holder that is not the owner cannot comply. -/
theorem impossible_if_unconditional : ImpossibleDuty (cede fun _ => True) :=
  (impossibleDuty_iff (n := cede fun _ => True) rfl).2
    ⟨⟨false, true, false⟩, Norm.applies_of_no_exceptions rfl rfl, fun _ h => Bool.noConfusion (h.2 (h.1 trivial))⟩

end BihLaw.Findings.Bih2111
