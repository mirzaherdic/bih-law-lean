import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2386, cross-check (MH-2194)

Second formalization, written without reading `BihLaw.Findings.Bih2386` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2194 and the texts in `corpus/fbih/`:
Opšti uslovi za isporuku i snabdijevanje električnom energijom (59/24, 43/25) and the Zakon o električnoj energiji (60/23).

**The texts.**

* Opšti uslovi čl. 6 st. 2 tač. a: "Rezervni snabdjevač … ima pravo: a) zahtjevati obustavu isporuke električne energije ukoliko
  krajnji kupac ne zaključi ugovor o rezervnom snabdijevanju u roku od osam dana od dana početka rezervnog snabdijevanja".
* Zakon čl. 107 st. 4: customer and reserve supplier conclude the contract "najkasnije u roku od 8 dana od dana početka rezervnog
  snabdijevanja". st. 5: "Ukoliko krajnji kupac ne zaključi ugovor iz stava (4) ovog člana u roku od 8 dana od dana prijema
  ugovora operator sistema vrši obustavu isporuke električne energije na zahtjev rezervnog snabdjevača".
* Zakon čl. 107 st. 1: reserve supply is for final customers other than those with a right to public supply, in the listed cases.
* Zakon čl. 85 st. 1 tač. k: the operator may suspend delivery also in "drugim slučajevima propisanim Opštim uslovima".

**Reading.** Two steps are inferences.

1. *The time of st. 5 is a limit.* The law does not write "samo". But st. 5 gives the customer eight days from receipt to sign, and
   they would be worth nothing if the supply could be cut for not signing while they run. So no suspension for the missing
   reserve contract before they are over. Without that step nothing collides (`no_collision_if_not_a_limit`). Čl. 85 st. 1 tač. k
   is for "other" cases; this case the law has regulated itself. Were tač. k to let the bylaw set the earlier day too, the law's
   limit would have an exception (`no_collision_if_delegated`).
2. *The right to demand is a right to have the supply suspended.* Read as a right only to hand in the demand, which the operator
   then carries out when the law's time is over, the bylaw collides with nothing (`no_collision_if_demand_only`).

Days are whole days: `sinceStart` from the start of reserve supply, `sinceReceipt` from receipt of the contract, which may be later.
"Not within eight days" is more than eight. Conduct is whether the supply is suspended on that day at the supplier's demand.

**Priority.** A bylaw against its law: *lex superior* does not settle, and neither text gives way.
-/

namespace BihLaw.Findings.Bih2386CrossCheck

open BihLaw

/-- A final customer on reserve supply, on a given day. -/
structure Situation where
  /-- it has the right to reserve supply and uses it (čl. 107 st. 1) -/
  onReserveSupply : Bool
  /-- it has concluded the contract on reserve supply -/
  concluded : Bool
  /-- days since reserve supply began -/
  sinceStart : Nat
  /-- days since the customer received the contract -/
  sinceReceipt : Nat
  deriving Repr, DecidableEq

/-- What is done that day for the missing contract. -/
structure Conduct where
  /-- the reserve supplier demands the suspension -/
  demanded : Bool
  /-- the supply is suspended on that demand -/
  suspended : Bool
  deriving Repr, DecidableEq

def bylawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Opšti uslovi za isporuku i snabdijevanje električnom energijom",
    gazette := "Službene novine Federacije BiH 59/24, 43/25", article }

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article }

/-- A customer on reserve supply that has not concluded the contract. -/
def noContract (s : Situation) : Prop := s.onReserveSupply = true ∧ s.concluded = false

/-- Opšti uslovi čl. 6 st. 2 tač. a: more than eight days after the start the supplier may have the supply suspended. -/
def bylawRight : Norm Situation Conduct :=
  { source := bylawSource "čl. 6 st. 2 tač. a", enacted := 20240808
    scope := fun s => noContract s ∧ 8 < s.sinceStart
    deontic := .permission fun _ c => c.demanded = true ∧ c.suspended = true }

/-- Zakon čl. 107 st. 5 as a limit: for the missing contract the supply is suspended only on demand and only when more than
eight days have passed since receipt. -/
def lawLimit : Norm Situation Conduct :=
  { source := lawSource "čl. 107 st. 5", enacted := 20230817
    scope := noContract
    deontic := .duty fun s c => c.suspended = true → c.demanded = true ∧ 8 < s.sinceReceipt }

/-- Reserve supply began nine days ago; the customer received the contract four days ago and has not signed. -/
def witness : Situation := { onReserveSupply := true, concluded := false, sinceStart := 9, sinceReceipt := 4 }

def cut : Conduct := { demanded := true, suspended := true }

theorem collide : Collide bylawRight lawLimit witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    cut, ⟨rfl, rfl⟩, fun h => absurd (h rfl).2 (by decide)⟩

/-- The customer of the witness has had the contract for four days. By the bylaw the supplier may have it cut off, since nine
days have passed from the start; by the law the customer still has four days to sign. -/
theorem conflict : GenuineConflict bylawRight lawLimit :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Where the contract was received on the first day of reserve supply, the two times end together and nothing collides. -/
theorem no_collision_if_received_at_start (s : Situation) (h : s.sinceReceipt = s.sinceStart) :
    ¬ Collide bylawRight lawLimit s := by
  intro ⟨ha, _, c, hc, hn⟩
  exact hn fun _ => ⟨hc.1, by rw [h]; exact ha.1.2⟩

/-! ## Controls: the readings not taken -/

/-- The bylaw's right as one to hand in the demand, which alone says nothing on the day of the suspension. -/
def demandOnly : Norm Situation Conduct :=
  { bylawRight with deontic := .permission fun _ c => c.demanded = true ∧ c.suspended = false }

theorem no_collision_if_demand_only (s : Situation) : ¬ Collide demandOnly lawLimit s := by
  intro ⟨_, _, c, hc, hn⟩
  exact hn fun h => absurd (hc.2.symm.trans h) (by decide)

/-- Čl. 107 st. 5 as an order only: on demand, once the eight days from receipt are over, the operator suspends. -/
def lawOrder : Norm Situation Conduct :=
  { lawLimit with
    scope := fun s => noContract s ∧ 8 < s.sinceReceipt
    deontic := .duty fun _ c => c.demanded = true → c.suspended = true }

theorem no_collision_if_not_a_limit (s : Situation) : ¬ Collide bylawRight lawOrder s := by
  intro ⟨_, _, c, hc, hn⟩
  exact hn fun _ => hc.2

/-- Čl. 85 st. 1 tač. k read as letting the Opšti uslovi add this case with its own earlier day. -/
def lawLimitDelegating : Norm Situation Conduct :=
  { lawLimit with exceptions := [{ source := lawSource "čl. 85 st. 1 tač. k", holds := fun s => 8 < s.sinceStart }] }

theorem no_collision_if_delegated (s : Situation) : ¬ Collide bylawRight lawLimitDelegating s := by
  intro ⟨ha, hb, _⟩
  exact hb.2 _ (List.mem_singleton.mpr rfl) ha.1.2

end BihLaw.Findings.Bih2386CrossCheck
