import BihLaw.Defeasible

/-!
# BIH-3913, blind cross-check (MH-2605)

Independent second formalization, from the claim and the corpus text only. The meeting of a joint-stock company in Republika Srpska has
transferred the minority's shares to the buyer ('откупилац', at least 90% of the capital), and the decision is entered in the register.
The conduct judged is the day from which default interest on the compensation is counted.
-/

namespace BihLaw.Findings.Bih3913CrossCheck

/-- The RS law on companies, at the article given. -/
def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Закон о привредним друштвима"
    gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25"
    article }

structure Situation where
  /-- the meeting decided to transfer the shares of the minority to a holder of at least 90% of the capital, for money (čl. 438 st. 1) -/
  transferDecided : Bool
  /-- the court entered the decision in the register of business entities -/
  entered : Bool
  /-- the day of the entry -/
  entryDay : Nat
  /-- the day the court's decision on the entry was delivered to the company -/
  deliveryDay : Nat

/-- The first day for which default interest is counted; it runs from there until payment under both paragraphs. -/
structure Conduct where
  firstDay : Nat

/-- The case both paragraphs govern: compensation for shares transferred by a decision that has been entered. -/
def compensationDue (s : Situation) : Prop := s.transferDecided = true ∧ s.entered = true

/-- Čl. 438a st. 3: 'На висину накнаде обрачунава се затезна камата која тече од дана када се друштву достави рјешење надлежног суда о упису
одлуке о преносу акција на откупиоца до исплате мањинским акционарима.' (17/23 čl. 45 put these words for 'уписа одлуке о преносу акција на
откупиоца'.) -/
def fromDelivery : Norm Situation Conduct where
  source := law "čl. 438a st. 3"
  scope := compensationDue
  deontic := .duty fun s c => c.firstDay = s.deliveryDay

/-- Čl. 438v st. 7: 'На висину накнаде обрачунава се затезна камата која тече од уписа одлуке о преносу акција на откупиоца у регистар
пословних субјеката до исплате мањинским акционарима.' (In the words of 17/23 čl. 46, the same amending law.) -/
def fromEntry : Norm Situation Conduct where
  source := law "čl. 438v st. 7"
  scope := compensationDue
  deontic := .duty fun s c => c.firstDay = s.entryDay

/-- The decision is entered on day 100 and the court's decision reaches the company on day 108. -/
def witness : Situation := { transferDecided := true, entered := true, entryDay := 100, deliveryDay := 108 }

/-- The same compensation of the same shareholders; one act; no clause orders the two. -/
theorem unsettled : ¬ Settled fromDelivery fromEntry ∧ ¬ Settled fromEntry fromDelivery :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Wherever the delivery falls on another day than the entry, no first day of interest honours both. -/
theorem collide_of_ne {s : Situation} (hs : compensationDue s) (h : s.entryDay ≠ s.deliveryDay) : Collide fromDelivery fromEntry s :=
  ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hs, fun _ hc => h (hc.2.symm.trans hc.1)⟩

/-- Interest on the compensation runs from day 108 by the one paragraph and from day 100 by the other. -/
theorem conflict : GenuineConflict fromDelivery fromEntry :=
  ⟨witness, collide_of_ne ⟨rfl, rfl⟩ (by simp [witness]), unsettled⟩

/-! ## Controls -/

/-- Control: delivery on the day of the entry (as may happen in electronic registration) leaves no collision. -/
theorem no_collision_on_same_day (s : Situation) (h : s.entryDay = s.deliveryDay) : ¬ Collide fromDelivery fromEntry s :=
  fun hc => hc.2.2 ⟨s.entryDay⟩ ⟨h, rfl⟩

/-- Čl. 438d st. 9, on the difference a court adds to the compensation: 'мањинском акционару обрачунава се затезна камата која тече од дана уписа
одлуке о преносу акција на откупиоца у регистар пословних субјеката до дана уплате разлике …'. Another sum, so no third side of the
conflict; it counts as čl. 438v st. 7 does. -/
def differenceFromEntry : Norm Situation Conduct := { fromEntry with source := law "čl. 438d st. 9" }

/-- Control: čl. 438v st. 7 and čl. 438d st. 9 never collide. -/
theorem no_collision_with_difference (s : Situation) : ¬ Collide fromEntry differenceFromEntry s :=
  fun hc => hc.2.2 ⟨s.entryDay⟩ ⟨rfl, rfl⟩

/-- Čl. 438a st. 3 read as a minimum: interest at the latest from the delivery. -/
def atLatestFromDelivery : Norm Situation Conduct :=
  { fromDelivery with deontic := .duty fun s c => c.firstDay ≤ s.deliveryDay }

/-- Control: on that reading interest from the entry honours both, as the delivery follows the entry. The words fix the day ('тече од дана
када'), and 17/23 put the delivery in the place of the entry, so the minimum is not the reading of the text. -/
theorem no_collision_if_minimum (s : Situation) (h : s.entryDay ≤ s.deliveryDay) : ¬ Collide atLatestFromDelivery fromEntry s :=
  fun hc => hc.2.2 ⟨s.entryDay⟩ ⟨h, rfl⟩

end BihLaw.Findings.Bih3913CrossCheck
