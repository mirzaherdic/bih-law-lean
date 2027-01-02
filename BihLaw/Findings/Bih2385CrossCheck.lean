import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2385, cross-check (MH-2194)

Second formalization, written without reading `BihLaw.Findings.Bih2385` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2194 and the texts in `corpus/fbih/`:
Opšti uslovi za isporuku i snabdijevanje električnom energijom (59/24, 43/25), a bylaw of the regulator FERK under čl. 112 of the
Zakon o električnoj energiji (60/23), and that law.

**The texts.**

* Opšti uslovi čl. 71 st. 8: "ODS može isključiti sa mreže proizvođača koji ne posjeduje dozvolu za obavljanje elektroenergetske
  djelatnosti u skladu sa Zakonom." st. 9: in the cases of st. 6, 7 and 8 "ODS je dužan da prethodno u pisanoj formi upozori
  proizvođača … i odrediti rok za otklanjanje nedostataka ili nepravilnosti". čl. 72 st. 2: where the producer does not act on the
  warning, a notice at least eight days before.
* Zakon čl. 63 st. 3: "Operator distributivnog sistema dužan je odbiti pristup, odnosno isključiti sa mreže proizvođača koji ne
  posjeduje dozvolu za obavljanje elektroenergetske djelatnosti u skladu sa ovim zakonom."
* Zakon čl. 14 st. 2, 15 tač. a: production needs a licence unless the law says otherwise; čl. 17 st. 1: none for plants up to
  1 MW (st. 2: unless one undertaking's plants together exceed it), for own use without delivery to the network, or for a new
  plant for six months. So "ne posjeduje dozvolu … u skladu sa zakonom" means a producer that needs one and has none, in both.

**Reading.**

* "Odbiti pristup, odnosno isključiti": access is refused to a producer not yet connected; one already connected is
  disconnected. The model has connected producers only, the case of čl. 71 st. 8.
* "Može" in čl. 71 st. 8 leaves the operator the choice. The same article says "ODS vrši isključenje" (st. 6) and "ODS vrši
  obustavu preuzimanja" (st. 7) where it orders, so "može" in st. 8 is meant as a choice. An inference; the other reading, that
  "može" only names the operator's power, is the control `no_collision_if_power_only`.
* The warning and the notice alone do not clash with the law, which names no time. So the witness is a producer for whom the time
  of the warning has run out and the notice has been given (`after_warning`): what then clashes is leaving it connected.

**Priority.** A bylaw against its law: *lex superior* names the law's rule but does not settle, and neither text gives way.
-/

namespace BihLaw.Findings.Bih2385CrossCheck

open BihLaw

/-- A producer connected to the distribution network, seen by the operator of that network. -/
structure Situation where
  /-- it is connected to the distribution network -/
  connected : Bool
  /-- the law asks it for a licence (čl. 14 st. 2, none of the cases of čl. 17) -/
  licenceRequired : Bool
  /-- it holds one -/
  licenceHeld : Bool
  /-- the time given in the written warning is over and the eight days of the notice have passed (čl. 71 st. 9, 72 st. 2) -/
  warningOver : Bool
  deriving Repr, DecidableEq

/-- What the operator does. -/
inductive Conduct where
  | disconnect
  | leaveConnected
  deriving Repr, DecidableEq

def bylawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Opšti uslovi za isporuku i snabdijevanje električnom energijom",
    gazette := "Službene novine Federacije BiH 59/24, 43/25", article }

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article }

/-- A connected producer without the licence the law asks for. -/
def unlicensed (s : Situation) : Prop :=
  s.connected = true ∧ s.licenceRequired = true ∧ s.licenceHeld = false

/-- Opšti uslovi čl. 71 st. 8 and 9: the operator may disconnect, once the warning has run out; it may also leave it connected. -/
def mayDisconnect : Norm Situation Conduct :=
  { source := bylawSource "čl. 71 st. 8, 9", enacted := 20240808, scope := unlicensed
    deontic := .permission fun s c => c = .leaveConnected ∨ s.warningOver = true }

/-- Zakon čl. 63 st. 3: "dužan je … isključiti sa mreže proizvođača koji ne posjeduje dozvolu". -/
def mustDisconnect : Norm Situation Conduct :=
  { source := lawSource "čl. 63 st. 3", enacted := 20230817, scope := unlicensed
    deontic := .duty fun _ c => c = .disconnect }

/-- A plant of 5 MW whose licence has run out; the warning and the notice have had no effect. -/
def witness : Situation :=
  { connected := true, licenceRequired := true, licenceHeld := false, warningOver := true }

theorem collide : Collide mayDisconnect mustDisconnect witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    .leaveConnected, Or.inl rfl, fun h => Conduct.noConfusion h⟩

/-- The plant of the witness is a connected producer that needs a licence and has none. The Opšti uslovi let the operator leave
it on the network; the law orders the operator to disconnect it. -/
theorem conflict : GenuineConflict mayDisconnect mustDisconnect :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law's rule is the one to apply. -/
theorem law_prevails : Prevails mustDisconnect mayDisconnect witness := by
  refine ⟨collide.2.1, collide.1, ⟨.superior, Or.inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Rank.noConfusion (show Rank.bylaw = Rank.law from h.2.1)
  | posterior => exact Rank.noConfusion (show Rank.bylaw = Rank.law from h.2.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.2.1 (by decide)
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- After the warning the two texts can both be met by disconnecting: the clash is in the choice, not in the warning. -/
theorem after_warning (s : Situation) (h : s.warningOver = true) :
    ∃ c : Conduct, (c = .leaveConnected ∨ s.warningOver = true) ∧ c = .disconnect :=
  ⟨.disconnect, Or.inr h, rfl⟩

/-! ## Control: "može" as a mere power (the reading not taken) -/

/-- Čl. 71 st. 8 as giving only the power to disconnect, and no leave not to. -/
def powerOnly : Norm Situation Conduct :=
  { mayDisconnect with deontic := .permission fun s c => c = .disconnect ∧ s.warningOver = true }

theorem no_collision_if_power_only (s : Situation) : ¬ Collide powerOnly mustDisconnect s := by
  intro ⟨_, _, c, hc, hn⟩
  exact hn hc.1

end BihLaw.Findings.Bih2385CrossCheck
