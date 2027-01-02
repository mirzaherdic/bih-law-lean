import BihLaw.Defeasible

/-!
# BIH-3184: urgent decision of the High Judicial and Prosecutorial Council by e-mail or telephone, without a session (Poslovnik VSTV čl. 31 st. 2) vs only with eleven members present (Zakon o VSTV čl. 14 st. 1, 2)

Formalized in MH-2197.

* Poslovnik čl. 31 st. 2: 'Izuzetno, u hitnim slučajevima, Vijeće može donijeti odluku i bez održavanja sjednice, glasanjem putem elektronske pošte ili, izuzetno, telefonskim putem.'
* Zakon o VSTV čl. 14 st. 1: 'Za kvorum je neophodno prisustvo najmanje jedanaest (11) članova.' St. 2: 'Vijeće odlučuje većinom glasova svih članova koji su prisutni, ukoliko nije drugačije propisano ovim zakonom.'

**'Prisustvo'.** Read as being present at a meeting of the Council, in the room or (the widest reading that keeps the word) live at a distance, as in čl. 26 st. 5 of the rules. An exchange of e-mails has no meeting at which anyone is
present. The rules say so themselves: čl. 31 st. 1 has decisions adopted 'na sjednici Vijeća u skladu s članom 14. Zakona', and st. 2 is the exception from that ('Izuzetno', 'bez održavanja sjednice'). The law allows another rule
only 'ovim zakonom', and none of its articles has one for urgent decisions. The reading not taken, where whoever answers is present, leaves no collision (`apart_if_answering_is_presence`).

**What the permission is taken to allow.** The rules do not say how many must answer. Only the most careful use is taken as allowed: at least eleven answer and a majority of them votes for the decision. So the collision does not come
from a low number of votes.

**Priority.** The rules of procedure are a bylaw adopted under the law (čl. 16, 35 and 62 of the law). *Lex superior* names the law as the norm to apply (`law_prevails`) and does not settle the collision
(`unsettled_of_rank_ne`). Neither article gives way to the other.
-/

namespace BihLaw.Findings.Bih3184

open BihLaw

def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26",
    article }

def lawOnCouncil (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- A question before the Council. -/
structure Question where
  /-- 'u hitnim slučajevima' -/
  urgent : Bool
  /-- a provision of the law on the Council itself lays down another way of deciding this question -/
  lawProvidesOtherwise : Bool
  deriving DecidableEq, Repr

/-- How the Council adopts the decision. -/
structure Adoption where
  /-- a session is held, in one place or live at a distance -/
  session : Bool
  /-- members present -/
  present : Nat
  /-- members who answer by e-mail or telephone -/
  answering : Nat
  votesFor : Nat
  deriving DecidableEq, Repr

/-- Čl. 31 st. 2 (quoted above). Condition: an urgent case. Allowed: a decision without a session, so with nobody present, by the votes of the members who answer (at least eleven, a majority of them in favour). -/
def byMail : Norm Question Adoption :=
  { source := rules "čl. 31 st. 2"
    scope := fun q => q.urgent = true
    deontic := .permission fun _ c => c.session = false ∧ c.present = 0 ∧ 11 ≤ c.answering ∧ c.answering < 2 * c.votesFor }

/-- Čl. 14 st. 1, 2 (quoted above). Condition: the law on the Council does not provide otherwise. Compliant: at least eleven members are present and a majority of those present votes for the decision. -/
def quorum : Norm Question Adoption :=
  { source := lawOnCouncil "čl. 14 st. 1, 2"
    scope := fun q => q.lawProvidesOtherwise = false
    deontic := .duty fun _ c => 11 ≤ c.present ∧ c.present < 2 * c.votesFor }

/-- An urgent question for which the law has no rule of its own. -/
def urgentQuestion : Question := { urgent := true, lawProvidesOtherwise := false }

/-- All fifteen members answer the e-mail and vote for; no session is held. -/
def mailVote : Adoption := { session := false, present := 0, answering := 15, votesFor := 15 }

theorem quorum_applies : quorum.applies urgentQuestion := Norm.applies_of_no_exceptions rfl rfl
theorem byMail_applies : byMail.applies urgentQuestion := Norm.applies_of_no_exceptions rfl rfl

/-- Witness: an urgent question is put to the vote by e-mail and all fifteen members vote for the decision from their offices. The rules of procedure allow it; the law does not, since no member is present. -/
theorem conflict : GenuineConflict byMail quorum :=
  ⟨urgentQuestion, ⟨byMail_applies, quorum_applies, mailVote, ⟨rfl, rfl, by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails quorum byMail urgentQuestion :=
  (superior_beats_posterior (a := quorum) (b := byMail) rfl (by decide) (fun h => h) (fun h => h) quorum_applies byMail_applies).2

/-- The law on the reading not taken: whoever answers is present. -/
def quorumByAnswer : Norm Question Adoption :=
  { quorum with deontic := .duty fun _ c => 11 ≤ c.present + c.answering ∧ c.present + c.answering < 2 * c.votesFor }

/-- Control: on that reading nothing collides. -/
theorem apart_if_answering_is_presence (q : Question) : ¬ Collide byMail quorumByAnswer q := by
  rintro ⟨_, _, c, ⟨_, h0, h1, h2⟩, hn⟩
  exact hn ⟨by omega, by omega⟩

end BihLaw.Findings.Bih3184
