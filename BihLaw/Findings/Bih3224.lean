import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3224: a third party's claim to seized property lodged after the sale order but before the sale ends: may be lodged (Zakon o postupku prinudne naplate indirektnih poreza čl. 8 st. 1) vs too late (Pravilnik o provođenju postupka prinudne naplate indirektnih poreza čl. 41 st. 2)

Formalized in MH-2215.

Zakon o postupku prinudne naplate indirektnih poreza (Službeni glasnik BiH 89/05, 62/11; "law"), read whole:
* čl. 8 st. 1: 'Treća strana, koja smatra da zapljena narušava njeno pravo vlasništva ili neko drugo pravo ili pak smatra da ima pravo da
  namiri svoja potraživanja prije UIO, može podnijeti zahtjev za potraživanje treće strane UIO.' No time limit, here or elsewhere in the law.
* čl. 8 st. 2: on a claim of ownership 'postupak naplate predmetne imovine privremeno se obustavlja sve dok se zahtjev ne riješi'; st. 3: on
  other rights enforcement goes on 'sve dok se ne završi prodaja zaplijenjene imovine' and the money is kept.
* čl. 22 st. 3 sets 10 days, but for objections to the enforcement order, the seizure statement and the decision on sale, not for this claim.
* čl. 2 st. 2 tač. b: rulebooks 'koji se donose u svrhu razrade ovog zakona'; čl. 23 st. 3: the UIO 'je ovlašten da donosi propise za daljnje
  provođenje prinudne naplate'. Čl. 16 st. 1 leaves the cases and conditions of the sale to bylaws; čl. 8 leaves nothing to them.

Pravilnik o provođenju postupka prinudne naplate indirektnih poreza (Službeni glasnik BiH 35/20; "rulebook"):
* čl. 41 st. 2: 'Zahtjev se može podnijeti nakon pljenidbe imovine, a najkasnije do izdavanja naloga za prodaju iste.'
* čl. 39: the claim is open to whoever thinks the seizure breaches ownership or another real right.
* čl. 69 st. 6: the sale begins at least 10 days after the sale order is served, so there is always a time between the two.

Reading (`Reading`).
* `lawGivesUntilSale`: čl. 8 st. 1 gives the claim as long as there is a seizure to complain of. A last day after which the claim is lost
  takes away a right the law gives, and with it the suspension of st. 2; it is no working out ('razrada') of the law. Where the law wants
  a time limit it sets one (čl. 22 st. 3), and where it leaves conditions to bylaws it says so (čl. 16 st. 1).
* `limitLeftToBylaw`: the general power of čl. 23 st. 3 covers a time limit on which the law is silent; then the law's permission runs only
  within it and nothing collides (`no_collision_if_limit_left_to_bylaw`). Not taken, but not excluded by the text.

Modelling choices.
* The law's permission is limited here to the time before the sale has ended. This only narrows it: whether a claim is still open after the
  sale is not needed.
* The civil action before the court (rulebook čl. 39, 40 st. 2) is another remedy and does not suspend the enforcement by čl. 8 st. 2.
* A bylaw against its law: *lex superior* points to the law and does not settle (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih3224

open BihLaw

/-- Whether the law leaves a time limit for the claim to bylaws. -/
inductive Reading where
  | lawGivesUntilSale
  | limitLeftToBylaw
  deriving DecidableEq, Repr

/-- What the third party relies on (law čl. 8 st. 1). -/
inductive Ground where
  | ownership
  /-- another real right in the thing -/
  | otherRealRight
  /-- another right, or a right to be paid before the UIO -/
  | otherRightOrPriority
  deriving DecidableEq, Repr

/-- A third party and a thing seized in enforcement against the debtor. -/
structure Claim where
  /-- the thing has been seized -/
  seized : Bool
  /-- the claimant is someone other than the debtor and thinks the seizure breaches the right in `ground` -/
  thinksBreached : Bool
  ground : Ground
  /-- the sale order for the thing has been issued (rulebook čl. 69) -/
  saleOrderIssued : Bool
  /-- the sale has ended -/
  saleEnded : Bool
  deriving Repr

/-- Rulebook čl. 41 st. 2 with čl. 39 (quoted above): after the sale order no claim may be lodged.

Conditions encoded: a seized thing, a third party relying on ownership or another real right (čl. 39), the sale order issued.
Conduct: whether the claim is lodged now. -/
def tooLate : Norm Claim Bool :=
  { source := { jurisdiction := .state, rank := .bylaw,
                act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
                gazette := "Službeni glasnik BiH 35/20", article := "čl. 41 st. 2" }
    scope := fun c => c.seized = true ∧ c.thinksBreached = true ∧ c.ground ≠ .otherRightOrPriority ∧ c.saleOrderIssued = true
    deontic := .duty fun _ lodges => lodges = false }

/-- Law čl. 8 st. 1 (quoted above): the third party may lodge the claim.

Conditions encoded: a seized thing, a third party who thinks the seizure breaches its right, on any of the grounds; the sale not ended (a
narrowing, see above). On `Reading.limitLeftToBylaw` the permission ends where the rulebook's time limit does. -/
def mayClaim (r : Reading) : Norm Claim Bool :=
  { source := { jurisdiction := .state, rank := .law,
                act := "Zakon o postupku prinudne naplate indirektnih poreza",
                gazette := "Službeni glasnik BiH 89/05, 62/11", article := "čl. 8 st. 1" }
    scope := fun c => c.seized = true ∧ c.thinksBreached = true ∧ c.saleEnded = false
    exceptions := [{ source := { jurisdiction := .state, rank := .law,
                                 act := "Zakon o postupku prinudne naplate indirektnih poreza",
                                 gazette := "Službeni glasnik BiH 89/05, 62/11", article := "čl. 23 st. 3" }
                     holds := fun c => r = .limitLeftToBylaw ∧ c.saleOrderIssued = true }]
    deontic := .permission fun _ lodges => lodges = true }

/-- A leasing company owns a machine seized at the debtor's. The sale order has been issued; the auction is five days away. -/
def leasedMachine : Claim :=
  { seized := true, thinksBreached := true, ground := .ownership, saleOrderIssued := true, saleEnded := false }

theorem mayClaim_applies : (mayClaim .lawGivesUntilSale).applies leasedMachine := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  have he' := List.mem_singleton.mp he
  subst he'
  intro h
  exact Reading.noConfusion h.1

theorem tooLate_applies : tooLate.applies leasedMachine :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, (by decide), rfl⟩

/-- The leasing company learns of the seizure of its machine from the notice of the auction and lodges its claim five days before the sale.
Law čl. 8 st. 1 lets it: it thinks the seizure breaches its ownership, and the law names no last day. Rulebook čl. 41 st. 2 shuts the claim
out from the day of the sale order. On `Reading.lawGivesUntilSale`. -/
theorem conflict : GenuineConflict (mayClaim .lawGivesUntilSale) tooLate :=
  ⟨leasedMachine, ⟨mayClaim_applies, tooLate_applies, true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: before the sale order nothing collides. -/
theorem no_collision_before_sale_order (r : Reading) (c : Claim) (h : c.saleOrderIssued = false) :
    ¬ Collide (mayClaim r) tooLate c := by
  intro hc
  have h' : c.saleOrderIssued = true := hc.2.1.1.2.2.2
  rw [h] at h'
  exact Bool.noConfusion h'

/-- Control: if the law leaves the time limit to the bylaw, nothing collides. -/
theorem no_collision_if_limit_left_to_bylaw (c : Claim) : ¬ Collide (mayClaim .limitLeftToBylaw) tooLate c :=
  fun hc => hc.1.2 _ (List.mem_singleton.mpr rfl) ⟨rfl, hc.2.1.1.2.2.2⟩

end BihLaw.Findings.Bih3224
