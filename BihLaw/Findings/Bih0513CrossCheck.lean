import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0513, cross-check (MH-612)

Second formalization, written without reading `BihLaw.Findings.Bih0513` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o postupku prinudne naplate indirektnih poreza (Službeni glasnik BiH 89/05, 62/11), čl. 16:

* st. 1: "Prodaja imovine vrši se putem aukcije, licitacije ili direktne prodaje …".
* st. 5: "Upravne radnje koje prethode prodaji imovine mogu se obustaviti u svakom momentu do otvaranja licitacije,
  tendera ili direktne prodaje, plaćanjem duga po osnovu indirektnog poreza, naknadnog tereta prinude, zateznih
  kamata i troškova postupka."

*Reading.* St. 5 lets the debtor stop the steps leading to the sale at any moment before the bidding, the tender
or the direct sale opens, by paying the whole amount (debt, surcharge, interest, costs). St. 1 names 'aukcija' and
'licitacija' apart and st. 5 only 'licitacija': whether st. 5 reaches an auction is left open here, and the
witness is a direct sale, which st. 5 names. Permission (for the debtor): pay and so stop the sale.

**Bylaw.** Pravilnik o provođenju postupka prinudne naplate indirektnih poreza (Službeni glasnik BiH 35/20):

* čl. 38 st. 3: "Dužnik može izmiriti dug ili dio duga u svakoj fazi postupka sve do jednog sata prije početka
  prodaje zaplijenjene imovine."
* čl. 68 st. 1: sale "putem javne aukcije, javne licitacije ili direktnom prodajom"; čl. 74 st. 6 tač. b, st. 9:
  the direct sale is held on a set date and time, when the Board opens the envelopes.
* čl. 70 st. 2 tač. f (the auction notice): "upozorenje da se aukcija poništava ako su dug, naknadni teret
  prinude, troškovi pljenidbe i zatezne kamate plaćeni prije otvaranja aukcije;".

*Reading (a contrario).* Čl. 38 st. 3 grants the right to settle "sve do jednog sata prije početka prodaje": read
a contrario, within the last hour before the sale starts the debtor may no longer settle the debt so as to stop
the sale. The bylaw's own čl. 70 st. 2 tač. f repeats the law for auctions, which shows the bylaw inconsistent, not
that st. 3 means otherwise. Duty (prohibition) in the last hour: no settling payment that stops the sale.

**Priority.** A state law and the bylaw implementing it (bylaw čl. 1); neither yields. Different ranks: genuine.

**Conduct.** Whether the debtor pays the whole amount and so stops the sale.
-/

namespace BihLaw.Findings.Bih0513CrossCheck

open BihLaw

/-- How the seized property is sold (law čl. 16 st. 1; bylaw čl. 68 st. 1). -/
inductive SaleKind where
  | auction
  | licitation
  | direct
  deriving Repr, DecidableEq

/-- An enforced collection in which seized property is set for sale. -/
structure Situation where
  /-- enforced collection under way, property seized and its sale ordered (steps preceding the sale) -/
  saleUnderway : Bool
  kind : SaleKind
  /-- minutes left until the sale opens (0: opened) -/
  minutesBeforeOpening : Nat
  deriving Repr, DecidableEq

structure Conduct where
  /-- the debtor pays the debt, surcharge, interest and costs, stopping the sale -/
  paysAndStops : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 89/05, 62/11", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 35/20", article }

/-- Law čl. 16 st. 5: "Upravne radnje koje prethode prodaji imovine mogu se obustaviti u svakom momentu do
otvaranja licitacije, tendera ili direktne prodaje, plaćanjem duga …". Conditions: steps preceding a sale by
bidding or direct sale, before it opens. Permission: pay and stop. -/
def lawStop : Norm Situation Conduct :=
  { source := zakon "čl. 16 st. 5",
    scope := fun s => s.saleUnderway = true ∧ (s.kind = .licitation ∨ s.kind = .direct) ∧
      0 < s.minutesBeforeOpening,
    deontic := .permission fun _ c => c.paysAndStops = true }

/-- Bylaw čl. 38 st. 3, a contrario: "Dužnik može izmiriti dug ili dio duga u svakoj fazi postupka sve do jednog
sata prije početka prodaje zaplijenjene imovine." Conditions: a sale under way, less than an hour before it
starts. Duty: no settling payment. -/
def bylawCutoff : Norm Situation Conduct :=
  { source := pravilnik "čl. 38 st. 3 (a contrario)",
    scope := fun s => s.saleUnderway = true ∧ 0 < s.minutesBeforeOpening ∧ s.minutesBeforeOpening < 60,
    deontic := .duty fun _ c => c.paysAndStops = false }

/-- A direct sale set for noon; the debtor comes to pay the whole debt at 11:30. -/
def witness : Situation :=
  { saleUnderway := true, kind := .direct, minutesBeforeOpening := 30 }

theorem clash (s : Situation) : Deontic.Clash lawStop.deontic bylawCutoff.deontic s :=
  ⟨⟨true⟩, rfl, Bool.noConfusion⟩

theorem unsettled : ¬ Settled lawStop bylawCutoff ∧ ¬ Settled bylawCutoff lawStop :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: the seized property is to be sold by direct sale at noon; at 11:30 the debtor offers the whole
debt with surcharge, interest and costs. Law čl. 16 st. 5 lets the debtor stop the sale by paying at any moment
before the direct sale opens; bylaw čl. 38 st. 3 allows settling only up to one hour before the sale starts.
Law against bylaw, no yielding clause: genuine. -/
theorem conflict : GenuineConflict lawStop bylawCutoff :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl, by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩, clash witness⟩,
    unsettled⟩

/-- Control: two hours before the sale both allow the payment; no collision. -/
theorem no_collision_early :
    ¬ Collide lawStop bylawCutoff { witness with minutesBeforeOpening := 120 } := by
  intro ⟨_, ⟨⟨_, _, h⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0513CrossCheck
