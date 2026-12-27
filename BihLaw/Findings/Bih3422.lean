import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3422 (rejected): destroying goods ceded to the state: no cost to the state (state Zakon o carinskoj politici u BiH čl. 201 st. 5) vs the customs authority pays when the owner and importer cannot be reached (čl. 270 st. 2)

Decided in MH-2411: settled by *lex specialis* for čl. 270 st. 2. Službeni glasnik BiH 58/15, no amendments.

**The reading taken.** Čl. 201 st. 5 is the general rule on the cost of ceding and destroying goods. Čl. 270 st. 2 is about goods of čl. 269 that cannot be
sold or used and are therefore destroyed, and says who pays, also when nobody else can.
* Čl. 269 st. 1 lists goods that are different facts: seized, ceded to the state, confiscated by a court. Such alternatives are compared one by one
  (`docs/method/conflicts.md`, "Two fine ranges for one act"). Ceded goods that cannot be sold or used are strictly narrower than ceded goods (`settled`).
* If čl. 201 st. 5 means every destruction of goods, as its words 'uništenjem … robe' allow, the whole list of čl. 270 is narrower too (`settled_whole_list`).
* If čl. 201 st. 5 means only the cost of the holder's own act of ceding or destroying (čl. 200), nothing collides (`no_collision_if_holders_act`).

**The reading not taken.** Čl. 201 covers the goods a holder cedes or destroys, and čl. 270 is compared as one list with the seized and confiscated goods. The
conditions then cross and the conflict is genuine (`conflict_if_list_whole`).
-/

namespace BihLaw.Findings.Bih3422

open BihLaw

/-- How foreign goods came to be disposed of. -/
inductive Origin where
  /-- The holder destroys them as a customs-approved treatment (čl. 200 tač. b). -/
  | holderDestroys
  /-- The holder ceded them to the state (čl. 200 tač. c). -/
  | ceded
  /-- The customs authority seized them. -/
  | seized
  /-- A court confiscated them and left them to the customs authority. -/
  | confiscated
  deriving Repr, DecidableEq

/-- Foreign goods. -/
structure Case where
  origin : Origin
  /-- 'ne može prodati, odnosno upotrijebiti iz zdravstvenih, veterinarskih, fitosanitarnih, sigurnosnih ili drugih razloga propisanih posebnim propisima';
  the goods are then destroyed under customs supervision (čl. 270 st. 1). -/
  unfit : Bool
  /-- 'nepoznati ili nedostupni': neither the owner nor the importer can be charged. -/
  nobodyToCharge : Bool
  /-- Cost of the destruction, in KM. -/
  cost : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o carinskoj politici u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 58/15", article := article }

/-- The conduct is the part of the cost, in KM, borne by the state; the customs authority is a body of the state.

Čl. 201 st. 5: 'Uništenjem ili ustupanjem robe ne mogu nastati troškovi na teret države.' Conditions: goods the holder destroys or cedes; the later cost of
destroying ceded goods is counted as a cost of ceding them. -/
def noCost : Norm Case Nat :=
  { source := src "čl. 201 st. 5"
    scope := fun c => c.origin = .holderDestroys ∨ c.origin = .ceded
    deontic := .duty fun _ borne => borne = 0 }

/-- What čl. 270 st. 2 says: 'Troškove uništenja snosi vlasnik ili uvoznik robe, a ako su oni nepoznati ili nedostupni, troškove uništenja snosi carinski
organ.' -/
def Shares (c : Case) (borne : Nat) : Prop := borne = if c.nobodyToCharge then c.cost else 0

/-- Čl. 270 st. 2 with st. 1 and čl. 269 st. 1, for ceded goods ('ustupljena u korist države'). Conditions: ceded; cannot be sold or used. -/
def costCeded : Norm Case Nat :=
  { source := src "čl. 270 st. 2"
    scope := fun c => c.origin = .ceded ∧ c.unfit = true
    deontic := .duty Shares }

/-- The same for the whole list of čl. 269 st. 1: seized, ceded or confiscated goods. -/
def costList : Norm Case Nat :=
  { costCeded with scope := fun c => c.origin ≠ .holderDestroys ∧ c.unfit = true }

/-- An importer cedes food to the state; it proves unfit and is destroyed for 500 KM; the importer has been wound up. -/
def witness : Case := { origin := .ceded, unfit := true, nobodyToCharge := true, cost := 500 }

/-- The two do collide in the witness: 0 KM against 500 KM. -/
theorem collide : Collide costCeded noCost witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inr rfl), ?_⟩
  intro n ⟨h1, h2⟩
  have h1' : n = 500 := h1
  have h2' : n = 0 := h2
  omega

/-- *Lex specialis*: čl. 270 st. 2 prevails for ceded goods. -/
theorem settled : Settled costCeded noCost :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr h.1, { witness with unfit := false }, Or.inr rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict costCeded noCost :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- Čl. 201 st. 5 for every destruction or ceding of foreign goods, whoever orders it: ceded goods, and all goods destroyed. -/
def noCostAnyDestruction : Norm Case Nat :=
  { noCost with scope := fun c => c.origin = .holderDestroys ∨ c.origin = .ceded ∨ c.unfit = true }

/-- On that reading the whole list of čl. 270 is the narrower one. -/
theorem settled_whole_list : Settled costList noCostAnyDestruction :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr (Or.inr h.2), { witness with origin := .holderDestroys }, Or.inl rfl, fun h => h.1 rfl⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 201 st. 5 for the cost of the holder's own act only: it says nothing on what the authority later pays to destroy goods already ceded. -/
def noCostOfHoldersAct : Norm Case Nat :=
  { noCost with deontic := .duty fun c borne => c.origin = .ceded ∧ c.unfit = true ∨ borne = 0 }

theorem no_collision_if_holders_act : ¬ GenuineConflict costCeded noCostOfHoldersAct :=
  fun ⟨s, ⟨ha, _, hc⟩, _⟩ => hc (if s.nobodyToCharge then s.cost else 0) ⟨rfl, Or.inl ha.1⟩

/-- Control, the reading not taken: with čl. 270 compared as one list and čl. 201 limited to what a holder destroys or cedes, the conditions cross (seized
goods; goods the holder destroys) and the conflict would be genuine. -/
theorem conflict_if_list_whole : GenuineConflict costList noCost :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨fun h => Origin.noConfusion h, rfl⟩, collide.2.1, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with origin := .seized }) ⟨fun h => Origin.noConfusion h, rfl⟩
        (fun h => h.elim (fun h => Origin.noConfusion h) (fun h => Origin.noConfusion h)))
      (not_moreSpecific_of (t := { witness with origin := .holderDestroys }) (Or.inl rfl) (fun h => h.1 rfl))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3422
