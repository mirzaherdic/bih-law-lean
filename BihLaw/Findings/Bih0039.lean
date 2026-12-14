import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0039: an electronic submission is lodged when the authority sends the receipt (čl. 57a st. 3) vs timely if received in the system before the deadline (st. 6)

Zakon o opštem upravnom postupku of Republika Srpska (Službeni glasnik Republike Srpske 13/02,
87/07 ispravka, 50/10, 66/18; čl. 57a inserted by 66/18 čl. 6; the amendments applied by hand in
`corpus/`, as its `meta.json` says; RS numbers no paragraphs, so 'st. N' is the N-th paragraph).
Rejected candidate, proved here (MH-272).

St. 3 fixes the moment an electronic submission counts as lodged: when the authority sent the party
the receipt. That moment serves wherever the act asks when a submission was lodged: whether it came
in time (čl. 90 st. 1, 'Podnesak je podnesen u roku ako je pre nego što je rok istekao predat
nadležnom organu') and when the period for deciding starts (čl. 206 st. 1, 'od dana predaje urednog
zahteva'), among others. St. 6 answers one of those questions, timeliness, by another moment: the
submission's reception in the system. An appeal received in the system at 23:00 on the last day,
whose receipt goes out the next morning, is late by st. 3 with čl. 90 st. 1 and timely by st. 6
(`collide`). St. 6 covers only the question of timeliness, st. 3 every question: st. 6 is strictly
narrower, in the same article, and *lex specialis* settles the collision for st. 6 (`settled`).
St. 3 keeps its effect for the other questions (e.g. čl. 206 st. 1).

Modelling choice: the conduct is the moment the authority takes as the moment of lodging when it
answers the question at hand. The two moments lead to different answers on timeliness only when
they fall on either side of the deadline, as in the witness; when both fall before it the answer
is the same, but the rule applied still differs.
-/

namespace BihLaw.Findings.Bih0039

/-- The question for which the moment of lodging an electronic submission matters. -/
inductive Question where
  /-- Whether it was lodged within a time limit (čl. 90 st. 1, čl. 57a st. 6). -/
  | timeliness
  /-- When the period for deciding starts (čl. 206 st. 1). -/
  | decisionPeriod
  /-- Any other question that turns on the day of lodging. -/
  | other
  deriving Repr, DecidableEq

/-- The moment taken as the moment of lodging. -/
inductive Moment where
  /-- 'primljen u sistemu za prijem podnesaka' -/
  | receivedInSystem
  /-- 'kada je organ stranci poslao potvrdu o prijemu podneska' -/
  | receiptSent
  deriving Repr, DecidableEq

/-- A submission delivered electronically ('elektronskim putem dostavljen podnesak'; st. 6:
'podnesak predat elektronskim putem'), and the question the authority must answer about when it
was lodged. -/
structure Case where
  question : Question
  deriving Repr

def source (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o opštem upravnom postupku",
    gazette := "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18", article }

/-- čl. 57a st. 3: "Elektronskim putem dostavljen podnesak smatra se podnesenim u trenutku kada je
organ stranci poslao potvrdu o prijemu podneska."

Conditions encoded: a submission delivered electronically, for any question that turns on when it
was lodged (every `Case`). Compliant: the moment the receipt was sent. -/
def lodgedAtReceipt : Norm Case Moment :=
  { source := source "čl. 57a st. 3"
    scope := fun _ => True
    deontic := .duty fun _ m => m = .receiptSent }

/-- čl. 57a st. 6: "Podnesci se predaju elektronskim putem svakog dana u toku 24 časa. Smatra se da
je podnesak predat elektronskim putem blagovremen ako je do isteka roka primljen u sistemu za
prijem podnesaka."

Conditions encoded: a submission delivered electronically, and the question is whether it was
lodged in time. Compliant: the moment of reception in the system. -/
def timelyIfReceived : Norm Case Moment :=
  { source := source "čl. 57a st. 6"
    scope := fun s => s.question = .timeliness
    deontic := .duty fun _ m => m = .receivedInSystem }

/-- Witness: whether an electronic appeal was lodged in time. St. 6 takes the reception in the
system, st. 3 the sending of the receipt; received at 23:00 on the last day and confirmed the next
morning, the appeal is timely by the first and late by the second (čl. 90 st. 1). -/
theorem collide : Collide timelyIfReceived lodgedAtReceipt ⟨.timeliness⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    fun m h => by
      have h₁ : m = .receivedInSystem := h.1
      have h₂ : m = .receiptSent := h.2
      rw [h₁] at h₂
      cases h₂⟩

/-- St. 6 is strictly narrower: the start of the period for deciding (čl. 206 st. 1) falls under
st. 3 only. -/
theorem more_specific : MoreSpecific timelyIfReceived lodgedAtReceipt :=
  ⟨fun _ _ => trivial, ⟨⟨.decisionPeriod⟩, trivial, fun h => by cases h⟩⟩

/-- Same act, article, rank and legal order, st. 6 strictly narrower, no clause on priority:
*lex specialis* settles the collision for st. 6. The rejection of BIH-0039, proved. -/
theorem settled : Settled timelyIfReceived lodgedAtReceipt :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ∀ s, ¬ GenuineConflictAt timelyIfReceived lodgedAtReceipt s :=
  fun _ => not_genuine_of_settled (.inl settled)

end BihLaw.Findings.Bih0039
