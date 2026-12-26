import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3222: the buyer at an auction of seized property who pays the rest of the price after 5 (real estate: 15) days but within 5 (15) working days: too late (Pravilnik o provođenju postupka prinudne naplate indirektnih poreza čl. 71 st. 5) vs in time (čl. 73 st. 8 tač. b)

Formalized in MH-2215. Pravilnik o provođenju postupka prinudne naplate indirektnih poreza (Službeni glasnik BiH 35/20), read whole on
the sale of seized property (čl. 67 to 80):
* čl. 71 st. 5: 'U periodu od najkasnije 5 dana, odnosno 15 dana ukoliko se radi o nepokretnoj imovini, kupac imovine plaća razliku između
  deponovanog iznosa i prodajne cijene.'
* čl. 70 st. 2 tač. h: the notice of the auction states the duty to pay the difference 'najkasnije u roku 5 dana od dana održavanja aukcije,
  odnosno u roku od 15 dana od dana održavanja aukcije ukoliko se radi o nepokretnoj imovini'. It gives the day from which čl. 71 st. 5 runs.
* čl. 73 st. 8 tač. b: 'Nakon okončanja aukcije Predsjednik Odbora: … zahtijeva od kupca da izvrši uplatu, uz upozorenje da, ako to ne učini
  najmanje u toku sljedećih 5, odnosno 15 radnih dana, gubi pravo na povrat depozita'.
* čl. 73 st. 8 tač. a: a buyer whose deposit exceeds the price gets the rest back, so nothing is left to pay.
* čl. 78 st. 2: the Board itself sells real estate only where it is unencumbered and its ownership undisputed; otherwise the courts sell it
  (st. 1). Direct sale (čl. 74 st. 16: 24 hours) and the public tender (čl. 75 st. 4: terms in the call) have their own times to pay.

Readings.
* 'Dana' are calendar days: the same rulebook writes 'radnih dana' where it means working days (čl. 73 st. 8 tač. b, čl. 28 st. 4 tač. a).
* **'5, odnosno 15 radnih dana' (`fiveAreWorking`).** 'Radnih' is naturally read with both numbers; it could be read with 15 only. The
  conflict is proved for both readings, on real estate, where the text says '15 dana' against '15 radnih dana' outright.
* **What the demand fixes (`Reading`).** `paymentTime`: the chair demands payment within the next 5 (15) working days, so a payment on any
  of them is in time. `sanctionOnly`: the demand leaves the time to pay to čl. 71 st. 5 and only delays the loss of the deposit; the buyer
  is then late but keeps the deposit, and nothing collides (`no_collision_if_sanction_only`). The first is taken: tač. b is the only demand
  the buyer receives, and it names one period; čl. 70 st. 2 tač. e ties the loss of the deposit to not meeting the duty to pay, whose time
  tač. h sets, so the rulebook itself gives the two one time. The text does not exclude the second.
* The Zakon o postupku prinudne naplate indirektnih poreza sets no time to pay (čl. 16 st. 1 leaves the sale to bylaws).

Modelling choices.
* A day is counted from the auction (its day not counted); `isWorking k` says whether the k-th day after it is a working day. `shift` is
  what a rule moving a last day to the next working day would add to čl. 71 st. 5, whether or not one applies here (the enforcement law
  čl. 2 st. 4 shuts out the Zakon o upravnom postupku); it is 0 in the witnesses, whose last days are working days.
* Conduct: the day on which the buyer pays the whole difference.
* One rulebook, the same conditions, no clause on priority: `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih3222

open BihLaw

/-- What čl. 73 st. 8 tač. b fixes. -/
inductive Reading where
  | paymentTime
  | sanctionOnly
  deriving DecidableEq, Repr

/-- A purchase of seized property. -/
structure Purchase where
  /-- bought at an auction held by the Authority's Board (not direct sale, public tender or a court sale) -/
  atBoardAuction : Bool
  /-- the price exceeds the deposit, so a difference is left to pay -/
  differenceDue : Bool
  /-- 'nepokretna imovina' -/
  realEstate : Bool
  /-- whether the k-th day after the auction is a working day -/
  isWorking : Nat → Bool
  /-- days added to the limit of čl. 71 st. 5 when its last day is not a working day -/
  shift : Nat

/-- 5, or 15 for real estate. -/
def limit (p : Purchase) : Nat := if p.realEstate then 15 else 5

/-- The working days among the first `n` days after the auction. -/
def workingDaysTo (p : Purchase) (n : Nat) : Nat :=
  ((List.range n).filter fun k => p.isWorking (k + 1)).length

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 35/20", article }

/-- Čl. 71 st. 5, with čl. 70 st. 2 tač. h (quoted above): the difference is paid at the latest on the 5th day after the auction, the 15th
for real estate.

Conditions encoded: bought at the Board's auction, a difference left to pay. -/
def dueInDays : Norm Purchase Nat :=
  { source := rulebook "čl. 71 st. 5"
    scope := fun p => p.atBoardAuction = true ∧ p.differenceDue = true
    deontic := .duty fun p day => day ≤ limit p + p.shift }

/-- Čl. 73 st. 8 tač. b (quoted above): the buyer may pay on any of the next 5 working days, 15 for real estate.

Conditions encoded: as for čl. 71 st. 5. `fiveAreWorking = false` counts the 5 days of movable property as calendar days. On
`Reading.sanctionOnly` the point gives no time to pay. -/
def demandInWorkingDays (r : Reading) (fiveAreWorking : Bool) : Norm Purchase Nat :=
  { source := rulebook "čl. 73 st. 8 tač. b"
    scope := fun p => p.atBoardAuction = true ∧ p.differenceDue = true
    exceptions := [{ source := rulebook "čl. 73 st. 8 tač. b (read as fixing the loss of the deposit only)"
                     holds := fun _ => r = .sanctionOnly }]
    deontic := .permission fun p day =>
      if p.realEstate || fiveAreWorking then workingDaysTo p day ≤ limit p else day ≤ limit p }

/-- An auction on a Thursday: the 2nd and 3rd day after it, and every 7th from them, are Saturday and Sunday. -/
def afterThursday (k : Nat) : Bool := !(k % 7 == 2 || k % 7 == 3)

/-- A flat sold by the Board on Thursday 5 November 2026. -/
def flat : Purchase :=
  { atBoardAuction := true, differenceDue := true, realEstate := true, isWorking := afterThursday, shift := 0 }

/-- A car sold the same day. -/
def car : Purchase := { flat with realEstate := false }

theorem demand_applies {p : Purchase} {w : Bool} (h : p.atBoardAuction = true ∧ p.differenceDue = true) :
    (demandInWorkingDays .paymentTime w).applies p := by
  refine ⟨h, ?_⟩
  intro e he
  have he' := List.mem_singleton.mp he
  subst he'
  intro h'
  exact Reading.noConfusion h'

theorem unsettled (r : Reading) (w : Bool) :
    ¬ Settled dueInDays (demandInWorkingDays r w) ∧ ¬ Settled (demandInWorkingDays r w) dueInDays :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The Board auctions an unencumbered flat on Thursday 5 November 2026. The buyer pays the difference on Tuesday 24 November, the 19th day
and the 13th working day. Čl. 71 st. 5 ended the time on Friday 20 November; by the demand of čl. 73 st. 8 tač. b the buyer has 15 working
days and is in time. Both points speak of the same buyer, sale and payment. It does not matter whether 'radnih' also goes with the 5. -/
theorem conflict (fiveAreWorking : Bool) :
    GenuineConflict dueInDays (demandInWorkingDays .paymentTime fiveAreWorking) :=
  ⟨flat, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, demand_applies ⟨rfl, rfl⟩,
    19, by cases fiveAreWorking <;> decide, by decide⟩, unsettled _ _⟩

/-- The same for a car, 'radnih' read with both numbers: paid on Wednesday 11 November, the 6th day and the 4th working day. -/
theorem conflict_movable : GenuineConflict dueInDays (demandInWorkingDays .paymentTime true) :=
  ⟨car, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, demand_applies ⟨rfl, rfl⟩,
    6, by decide, by decide⟩, unsettled _ _⟩

/-- Control: for movable property nothing collides if 'radnih' goes with 15 only. -/
theorem no_collision_movable_calendar (p : Purchase) (h : p.realEstate = false) :
    ¬ Collide dueInDays (demandInWorkingDays .paymentTime false) p := by
  intro ⟨_, _, day, hp, hn⟩
  apply hn
  have hp' : (if p.realEstate || false then workingDaysTo p day ≤ limit p else day ≤ limit p) := hp
  rw [h] at hp'
  exact Nat.le_trans hp' (Nat.le_add_right _ _)

/-- Control: if the demand only fixes when the deposit is lost, it gives no second time to pay and nothing collides. -/
theorem no_collision_if_sanction_only (w : Bool) (p : Purchase) :
    ¬ Collide dueInDays (demandInWorkingDays .sanctionOnly w) p :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, rfl⟩

end BihLaw.Findings.Bih3222
