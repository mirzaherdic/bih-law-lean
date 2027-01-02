import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2386: cut-off for a customer who has not concluded the reserve supply contract: eight days from the start of reserve supply (FBiH Opšti uslovi čl. 6 st. 2 tač. a) vs eight days from receipt of the contract (Zakon o električnoj energiji čl. 107 st. 5)

Zakon o električnoj energiji Federacije Bosne i Hercegovine (Službene novine Federacije BiH 60/23, 'E') and the bylaw made under its čl. 112,
Opšti uslovi za isporuku i snabdijevanje električnom energijom (59/24, 43/25, 'OU'). Formalized in MH-1801.

* E čl. 107 st. 4: 'Krajnji kupac koji koristi pravo na rezervno snabdijevanje i rezervni snabdjevač zaključuju ugovor o rezervnom snabdijevanju
  najkasnije u roku od 8 dana od dana početka rezervnog snabdijevanja.'
* E čl. 107 st. 5: 'Ukoliko krajnji kupac ne zaključi ugovor iz stava (4) ovog člana u roku od 8 dana od dana prijema ugovora operator sistema vrši
  obustavu isporuke električne energije na zahtjev rezervnog snabdjevača …'
* OU čl. 6 st. 2: 'Rezervni snabdjevač … ima pravo: a) zahtjevati obustavu isporuke električne energije ukoliko krajnji kupac ne zaključi ugovor o
  rezervnom snabdijevanju u roku od osam dana od dana početka rezervnog snabdijevanja'.

Modelling choices.
* Situation: a customer in reserve supply who has received the contract and not concluded it. Days are counted from the start of reserve
  supply (day 0), which is not counted itself: a period of eight days from day d ends with day d + 8.
* Conduct: whether the supply is cut off on the reserve supplier's demand that day. The bylaw speaks of the demand, the law of the cut-off made on
  it; a demand is lawful only for a cut-off the operator may make.
* **The law's period is a limit.** St. 5 says from when the customer's failure is answered by a cut-off on the supplier's demand, and gives eight
  days from receipt. It is not one ground among others:
  - the customer is entitled to reserve supply for up to 90 days (st. 3), and in čl. 107 only st. 5 and 6 end it before;
  - a contract is received on the day reserve supply starts or later, so whenever the law's period has run, the bylaw's has too
    (`bylaw_period_never_later`). If the bylaw's period sufficed, the customer would gain nothing from the law's; it could still say from when
    the operator must cut off, no longer only may (corrected in MH-2194).
* **The reading not taken**: st. 5 only orders the operator to cut off in its own case, and E čl. 85 st. 1 tač. k ('drugim slučajevima propisanim
  Opštim uslovima') lets the bylaw add this one. Then nothing collides (`no_collision_if_not_limit`). But 'drugi slučajevi' are cases the law has
  not regulated, and this one it has. That st. 4 counts eight days from the start for concluding the contract does not help the bylaw: st. 5
  ties the cut-off to another day.
* Priority: a bylaw against its law; neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih2386

open BihLaw

/-- A customer in reserve supply who has received the contract. Days are counted from the start of reserve supply. -/
structure Case where
  /-- the customer has the right to reserve supply and uses it (E čl. 107 st. 1, 3) -/
  reserveSupply : Bool
  /-- the contract has been concluded -/
  concluded : Bool
  /-- the day the customer received the contract -/
  received : Nat
  today : Nat
  deriving Repr

/-- Conduct: today the supply is, or is not, cut off on the reserve supplier's demand. -/
inductive Action where
  | cutOffOnDemand
  | keepSupplying
  deriving Repr, DecidableEq

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article := "čl. 107 st. 5" }

def bylawSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Opšti uslovi za isporuku i snabdijevanje električnom energijom",
    gazette := "Službene novine Federacije BiH 59/24, 43/25", article := "čl. 6 st. 2 tač. a" }

/-- OU čl. 6 st. 2 tač. a (quoted above). Conditions encoded: reserve supply, no contract concluded, eight days from its start have passed.
Allowed: the cut-off on the supplier's demand. -/
def bylaw : Norm Case Action :=
  { source := bylawSource
    enacted := 20240808
    scope := fun s => s.reserveSupply = true ∧ s.concluded = false ∧ 8 < s.today
    deontic := .permission fun _ a => a = .cutOffOnDemand }

/-- E čl. 107 st. 5 (quoted above). Conditions encoded: reserve supply, the contract received and not concluded. Compliant: a cut-off on the
supplier's demand only when eight days from receipt have passed. -/
def law : Norm Case Action :=
  { source := lawSource
    enacted := 20230817
    scope := fun s => s.reserveSupply = true ∧ s.concluded = false ∧ s.received ≤ s.today
    deontic := .duty fun s a => a = .cutOffOnDemand → s.received + 8 < s.today }

/-- Witness: a company's supplier goes bankrupt; the reserve supplier's contract arrives on day 6 and on day 10 is not yet signed. -/
def witness : Case := { reserveSupply := true, concluded := false, received := 6, today := 10 }

theorem collide : Collide bylaw law witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
    ⟨.cutOffOnDemand, rfl, fun h => absurd (h rfl) (by decide)⟩⟩

/-- The contract reached the customer on day 6 of reserve supply; on day 10 it is not signed. Under the bylaw the reserve supplier may have the
supply cut off, eight days from the start having passed; under the law the customer has until day 14. A bylaw and its law: genuine. -/
theorem conflict : GenuineConflict bylaw law :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Whenever the law's period has run, the bylaw's has run too: beside the bylaw's, the law's period would give the customer no day more. -/
theorem bylaw_period_never_later (s : Case) (h : s.received + 8 < s.today) : 8 < s.today := by omega

/-- Control: if the contract arrives on the day reserve supply starts, the periods coincide and nothing collides. -/
theorem no_collision_same_day (s : Case) (h : s.received = 0) : ¬ Collide bylaw law s := by
  intro ⟨⟨⟨_, _, h8⟩, _⟩, _, _, _, hn⟩
  exact hn fun _ => by omega

/-- The reading not taken: st. 5 only orders the cut-off in its own case. -/
def lawOrderOnly : Norm Case Action :=
  { law with
    scope := fun s => s.reserveSupply = true ∧ s.concluded = false ∧ s.received + 8 < s.today
    deontic := .duty fun _ a => a = .cutOffOnDemand }

theorem no_collision_if_not_limit (s : Case) : ¬ Collide bylaw lawOrderOnly s := by
  intro ⟨_, _, _, hp, hn⟩
  exact hn hp

end BihLaw.Findings.Bih2386
