import BihLaw.Defeasible

/-!
# BIH-3913: squeeze-out: default interest on the minority shareholders' compensation runs from the day the court's decision on entry is delivered to the company (RS Закон о привредним друштвима čl. 438a st. 3) vs from the entry in the register (čl. 438v st. 7)

Formalized in MH-2601.

* čl. 438a st. 3: 'На висину накнаде обрачунава се затезна камата која тече од дана када се друштву достави рјешење надлежног суда о упису одлуке о преносу акција на откупиоца до исплате мањинским акционарима.'
* čl. 438v st. 7: 'На висину накнаде обрачунава се затезна камата која тече од уписа одлуке о преносу акција на откупиоца у регистар пословних субјеката до исплате мањинским акционарима.'
* čl. 438 st. 1: 'накнада' is one term, the money the buyer pays for the shares taken over.

**Origin.** One law wrote both: 17/23 čl. 45 put the delivery for the entry in čl. 438a st. 3 (since 100/11 it had been 'од уписа'), and 17/23 čl. 46 rewrote čl. 438v with st. 7. 45/25 changed neither.

**Same conditions, one act**: the same compensation, buyer, shareholders and end day. Neither is narrower and neither is later: nothing settles the pair.

**Other readings.**
* *Only a minimum*: if čl. 438a st. 3 said from when interest is owed at the latest, paying from the entry would honour both (`no_collision_if_minimum`). It says 'која тече од дана', the start itself.
* *'Упис' as an entry made known by delivery*: then the two days are one (`no_collision_if_same_day`). In čl. 438v st. 5 the decision is sent on after the entry, and čl. 438d st. 1 counts the time for the action from 'дана уписа': the act uses the word for
  the entry itself.
* Čl. 438d st. 9 also counts from the entry, but only for the difference a court awards. It is not used here.
-/

namespace BihLaw.Findings.Bih3913

/-- The compensation in a squeeze-out. Days are counted on one calendar. -/
structure Compensation where
  /-- the transfer is decided and entered; the buyer owes the compensation to the minority shareholders (čl. 438 st. 1) -/
  owed : Bool
  /-- the day of the entry in the register -/
  entryDay : Nat
  /-- the day the court's decision on the entry is delivered to the company -/
  deliveryDay : Nat
  /-- the day of payment, on which the interest ends in both articles -/
  paymentDay : Nat
  deriving DecidableEq, Repr

/-- The day from which the interest is counted. -/
abbrev StartDay := Nat

def zpdSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о привредним друштвима",
    gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25", article }

/-- The compensation is owed and is paid after the entry and the delivery, so that interest runs under both articles. -/
def Runs (s : Compensation) : Prop := s.owed = true ∧ s.entryDay < s.paymentDay ∧ s.deliveryDay < s.paymentDay

/-- čl. 438a st. 3 (quoted above). Compliant: interest counted from the delivery to the company. -/
def fromDelivery : Norm Compensation StartDay :=
  { source := zpdSource "čl. 438a st. 3"
    scope := Runs
    deontic := .duty fun s c => c = s.deliveryDay }

/-- čl. 438v st. 7 (quoted above). Compliant: interest counted from the entry. -/
def fromEntry : Norm Compensation StartDay :=
  { source := zpdSource "čl. 438v st. 7"
    scope := Runs
    deontic := .duty fun s c => c = s.entryDay }

theorem unsettled : ¬ Settled fromDelivery fromEntry ∧ ¬ Settled fromEntry fromDelivery :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Whenever the delivery falls on another day than the entry, the two articles give two amounts. -/
theorem collides (s : Compensation) (h : Runs s) (hne : s.entryDay ≠ s.deliveryDay) : Collide fromDelivery fromEntry s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, fun _ hc => hne (hc.2.symm.trans hc.1)⟩

def witness : Compensation := ⟨true, 1, 8, 20⟩

/-- The witness in words: the transfer is entered on day 1, the court's decision reaches the company on day 8, and the buyer pays on day 20. Čl. 438v st. 7 has interest counted from day 1, čl. 438a st. 3 from day 8: one debt and two amounts. -/
theorem conflict : GenuineConflict fromDelivery fromEntry :=
  ⟨witness, collides witness ⟨rfl, by decide, by decide⟩ (by decide), unsettled⟩

/-! ## Controls -/

/-- Decision delivered on the day of the entry: one start day. -/
theorem no_collision_if_same_day (s : Compensation) (h : s.entryDay = s.deliveryDay) : ¬ Collide fromDelivery fromEntry s :=
  fun hc => hc.2.2 s.entryDay ⟨h, rfl⟩

/-- čl. 438a st. 3 read as a minimum: interest from the delivery at the latest. -/
def deliveryAtLatest : Norm Compensation StartDay :=
  { fromDelivery with deontic := .duty fun s c => c ≤ s.deliveryDay }

theorem no_collision_if_minimum (s : Compensation) (h : s.entryDay ≤ s.deliveryDay) : ¬ Collide deliveryAtLatest fromEntry s :=
  fun hc => hc.2.2 s.entryDay ⟨h, rfl⟩

end BihLaw.Findings.Bih3913
