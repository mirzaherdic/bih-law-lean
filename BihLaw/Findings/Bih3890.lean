import BihLaw.Defeasible

/-!
# BIH-3890: auction of movable things in Brčko, the highest bidder does not pay at once: the next bidder is the buyer (Zakon o izvršnom postupku čl. 150 st. 2) vs the auction is deemed to have failed (čl. 151 st. 2)

Formalized and rejected in MH-2590 (`settled`, `not_genuine`). Službeni glasnik Brčko distrikta BiH 29/26 (official consolidated text).

* Čl. 150 st. 2: 'Ponuđač s najvećom ponudom će platiti cijenu za pokretnu stvar odmah nakon objavljivanja rezultata ako sud zaključkom ne odluči drukčije. Ukoliko ponuđač ne plati odmah po pozivu suda, drugi ponuđač će biti proglašen kupcem i platit će onu
  cijenu koju je on ponudio i tako redom.'
* Čl. 150 st. 3: 'U slučaju da ni jedan od ponuđača s odgovarajućom ponudom ne uplati cijenu odmah po pozivu suda, sud će na zahtjev jedne od stranaka oglasiti da prvo ročište nije uspjelo.'
* Čl. 151 st. 1: 'Kupac je dužan položiti cijenu i stvari uzeti odmah nakon zaključenja nadmetanja odnosno prodaje neposrednom pogodbom.' St. 2: 'Ako kupac odmah ne položi cijenu, smatrat će se da nadmetanje nije uspjelo. Kupac je dužan strankama nadoknaditi
  štetu koju su one pretrpjele njegovim odustankom …'
* Čl. 111 st. 5 (through čl. 150 st. 1): the thing is sold 'najpovoljnijem ponuđaču'. So the highest bidder is a 'kupac' and čl. 151 st. 2 reaches that bidder too.

**Why it is settled.** Čl. 150 st. 2 needs more: an auction, and another bidder in line ('drugi ponuđač … i tako redom'). Whenever it applies, a buyer has not paid, which is all that čl. 151 st. 2 asks. Čl. 151 st. 2 also covers the only bidder and the last in line, where nobody is left
to be declared the buyer; there it says what čl. 150 st. 3 says (`last_in_line_agrees`). So čl. 150 st. 2 is the narrower rule of the same act and prevails. The buyer who withdraws still owes the damages of čl. 151 st. 2, second sentence.

**An inference**, since neither article names the other. If the next bidder were no condition of čl. 150 st. 2 but part of what it orders, and čl. 151 st. 2 spoke of auctions alone, the two would have the same conditions and collide (`conflict_if_same_conditions`). Not taken: a rule that
declares 'drugi ponuđač' the buyer has nothing to order where there is none. If čl. 151 st. 2 also reaches a sale by direct agreement, as st. 1 does, the auction rule is narrower even then (`settled_with_next_bidder_in_conduct`).

Payment is due at once in every situation modelled (the court has not fixed another time by a 'zaključak').
-/

namespace BihLaw.Findings.Bih3890

/-- The buyer's time to pay for a seized movable thing has come, and payment is due at once. -/
structure Sale where
  /-- by public auction ('nadmetanje'), not by direct agreement -/
  auction : Bool
  /-- the buyer paid at once -/
  paid : Bool
  /-- another bidder with an adequate bid is next in line -/
  nextBidder : Bool
  deriving Repr

/-- What follows. -/
inductive Outcome where
  | nextIsBuyer
  | auctionFailed
  deriving Repr, DecidableEq

def law (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o izvršnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 29/26", article }

/-- Čl. 150 st. 2 (quoted above). Conditions: an auction; the bidder whose turn it is did not pay; another bidder is in line. -/
def nextBuys : Norm Sale Outcome :=
  { source := law "čl. 150 st. 2"
    scope := fun s => s.auction = true ∧ s.paid = false ∧ s.nextBidder = true
    deontic := .duty fun _ c => c = .nextIsBuyer }

/-- Čl. 151 st. 2 (quoted above). Condition: the buyer did not pay at once. -/
def failed : Norm Sale Outcome :=
  { source := law "čl. 151 st. 2"
    scope := fun s => s.paid = false
    deontic := .duty fun _ c => c = .auctionFailed }

theorem narrower : MoreSpecific nextBuys failed :=
  ⟨fun _ h => h.2.1, ⟨true, false, false⟩, rfl, fun h => Bool.noConfusion h.2.2⟩

theorem settled : Settled nextBuys failed :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict nextBuys failed :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-! ## Controls -/

/-- The words do collide where another bidder is in line: it is the priority rule that decides. -/
theorem collision : Collide nextBuys failed ⟨true, false, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Outcome.noConfusion (h.1.symm.trans h.2)⟩

/-- Čl. 150 st. 3: no bidder paid, so the hearing failed. -/
def nobodyPaid : Norm Sale Outcome :=
  { source := law "čl. 150 st. 3"
    scope := fun s => s.auction = true ∧ s.paid = false ∧ s.nextBidder = false
    deontic := .duty fun _ c => c = .auctionFailed }

/-- For the last bidder in line čl. 150 st. 3 and čl. 151 st. 2 say the same. -/
theorem last_in_line_agrees (s : Sale) : ¬ Collide nobodyPaid failed s :=
  fun h => h.2.2 .auctionFailed ⟨rfl, rfl⟩

/-- Čl. 150 st. 2 and 3 as one rule, with the next bidder in what it orders and not in its conditions. -/
def wholeAuctionRule : Norm Sale Outcome :=
  { source := law "čl. 150 st. 2, 3"
    scope := fun s => s.auction = true ∧ s.paid = false
    deontic := .duty fun s c => c = if s.nextBidder then .nextIsBuyer else .auctionFailed }

/-- Even so it is the narrower rule, if čl. 151 st. 2 reaches sales by direct agreement. -/
theorem settled_with_next_bidder_in_conduct : Settled wholeAuctionRule failed :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, ⟨false, false, false⟩, rfl, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 151 st. 2 for auctions alone. -/
def failedAuction : Norm Sale Outcome :=
  { failed with scope := fun s => s.auction = true ∧ s.paid = false }

/-- The reading not taken: both rules for every unpaid auction. -/
theorem conflict_if_same_conditions : GenuineConflict wholeAuctionRule failedAuction :=
  ⟨⟨true, false, true⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ h => Outcome.noConfusion (h.1.symm.trans h.2)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3890
