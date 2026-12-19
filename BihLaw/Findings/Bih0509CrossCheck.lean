import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0509, cross-check (MH-603)

Second formalization, written without reading `BihLaw.Findings.Bih0509` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Act.** Pravilnik o provođenju postupka prinudne naplate indirektnih poreza (Službeni glasnik BiH 35/20), a bylaw
of the Indirect Taxation Authority (UIO) (čl. 1). Both provisions are of this act.

* čl. 26 st. 1: as a rule a deferral is secured by a "sveobuhvatna garancija banke ili druge finansijske
  institucije"; st. 2: otherwise a mortgage, a pledge or a third party's guarantee.
* čl. 26 st. 4: "Garancija banke se dostavlja UIO u roku od 15 dana od dana prijema rješenja kojim se odobrava
  odgođeno plaćanje. Ukoliko se garancija banke ne dostavi u propisanom roku rješenje o odgođenom plaćanju se smatra
  ukinutim, o čemu se ne donosi posebna odluka." The act counts working days only where it says so (čl. 28 st. 4
  tač. a), so these are calendar days.
* čl. 27: "Dužnici čiji je glavni dug manji od 5.000 KM, izuzimaju se od obaveze dostavljanja sredstva
  obezbjeđenja" (an exception to both norms alike).
* čl. 28 st. 1: the decision granting deferral "utvrđuju se uvjeti plaćanja"; čl. 25 st. 7: "Nakon odobravanja
  odgođenog plaćanja, odobreni uvjeti se ne mogu mijenjati."
* čl. 28 st. 4 tač. a: the decision contains "upozorenje da će odgođeno plaćanje biti ukinuto bez prethodne najave,
  ukoliko se odgovarajuća garancija ne podnese u roku od 15 radnih dana od dana prijema rješenja …".

**Reading.** Čl. 26 st. 4 ends the deferral by operation of the rulebook when the bank guarantee is not delivered
within 15 calendar days. Čl. 28 st. 4 tač. a makes the decision itself state the condition as 15 working days; the
decision fixes the conditions (čl. 28 st. 1), which cannot then be changed (čl. 25 st. 7). So a debtor who lodges the
guarantee after the 15th calendar day but within the 15th working day, and meets every other condition, keeps the
deferral under the decision čl. 28 prescribes and loses it under čl. 26 st. 4. The conduct is the UIO's: whether it
treats the deferral as still in force.

Working days are counted from the day after receipt, Monday to Friday, less public holidays falling on those days.

One act; the conditions cross (čl. 26 st. 4 covers a guarantee never delivered, čl. 28 st. 4 tač. a a guarantee
delivered on the 10th day), and no priority clause: `unsettled_within_act_of_incomparable`.
-/

namespace BihLaw.Findings.Bih0509CrossCheck

open BihLaw BihLaw.Patterns

/-- The security offered for the deferral (čl. 26 st. 1 and 2). -/
inductive Security where
  | bankGuarantee
  | mortgage
  | pledge
  | thirdPartyGuarantee
  deriving Repr, DecidableEq

/-- Working days among the `n` calendar days after the day of receipt, the day of receipt being weekday
`receiptDow` (0 = Monday … 6 = Sunday): the days that fall Monday to Friday. -/
def weekdaysAfter (receiptDow n : Nat) : Nat :=
  ((List.range n).filter fun i => (receiptDow + i + 1) % 7 < 5).length

/-- A decision granting deferred payment of an indirect-tax debt, and the security lodged after it. -/
structure Situation where
  /-- a decision granting deferred payment was issued and received (čl. 25 st. 6, čl. 28) -/
  deferralGranted : Bool
  /-- the security on which deferral was granted -/
  security : Security
  /-- the principal debt (čl. 27) -/
  principal : Qty .fening
  /-- the guarantee was delivered to the UIO -/
  delivered : Bool
  /-- calendar days from receipt of the decision to delivery -/
  calendarDays : Nat
  /-- weekday of the day of receipt (0 = Monday … 6 = Sunday) -/
  receiptDow : Nat
  /-- public holidays falling Monday to Friday within those days -/
  weekdayHolidays : Nat
  /-- the debtor meets every other condition of the decision: current obligations, instalments on the 5th or 20th
  (čl. 28 st. 2, 3, st. 4 tač. b; čl. 29) -/
  meetsOtherConditions : Bool
  deriving Repr, DecidableEq

/-- Working days from receipt to delivery. -/
def Situation.workingDays (s : Situation) : Nat := weekdaysAfter s.receiptDow s.calendarDays - s.weekdayHolidays

structure Conduct where
  /-- the UIO treats the deferral as still in force -/
  deferralKept : Bool
  deriving Repr, DecidableEq

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 35/20", article }

/-- Čl. 27: a debtor whose principal debt is below 5.000 KM need lodge no security. -/
def smallDebt : Exception Situation :=
  { source := pravilnik "čl. 27", holds := fun s => s.principal.val < (km 5000).val }

/-- Čl. 26 st. 4: "Garancija banke se dostavlja UIO u roku od 15 dana od dana prijema rješenja … Ukoliko se garancija
banke ne dostavi u propisanom roku rješenje o odgođenom plaćanju se smatra ukinutim". Conditions: a deferral granted
on a bank guarantee, the guarantee not delivered within 15 calendar days of receipt. Exception: čl. 27. Duty: the
deferral is not kept. -/
def art26 : Norm Situation Conduct :=
  { source := pravilnik "čl. 26 st. 4",
    scope := fun s => s.deferralGranted = true ∧ s.security = .bankGuarantee ∧
      (s.delivered = false ∨ 15 < s.calendarDays),
    exceptions := [smallDebt],
    deontic := .duty fun _ c => c.deferralKept = false }

/-- Čl. 28 st. 4 tač. a, with st. 1 and čl. 25 st. 7: the decision warns "da će odgođeno plaćanje biti ukinuto bez
prethodne najave, ukoliko se odgovarajuća garancija ne podnese u roku od 15 radnih dana od dana prijema rješenja",
and its conditions bind. Conditions: a deferral granted on a guarantee (of a bank or of a third party), lodged within
15 working days of receipt, every other condition met. Exception: čl. 27. Duty: the deferral is kept. -/
def art28 : Norm Situation Conduct :=
  { source := pravilnik "čl. 28 st. 4 tač. a",
    scope := fun s => s.deferralGranted = true ∧
      (s.security = .bankGuarantee ∨ s.security = .thirdPartyGuarantee) ∧
      s.delivered = true ∧ s.workingDays ≤ 15 ∧ s.meetsOtherConditions = true,
    exceptions := [smallDebt],
    deontic := .duty fun _ c => c.deferralKept = true }

/-- A debtor granted deferral of a 50.000,00 KM debt on a bank guarantee receives the decision on a Monday and
delivers the guarantee on the Friday of the third week after: the 18th calendar day, the 14th working day (no public
holiday in between); it meets every other condition. -/
def witness : Situation :=
  { deferralGranted := true, security := .bankGuarantee, principal := km 50000, delivered := true,
    calendarDays := 18, receiptDow := 0, weekdayHolidays := 0, meetsOtherConditions := true }

theorem witness_workingDays : witness.workingDays = 14 := by decide

theorem art26_applies : art26.applies witness := by
  refine ⟨⟨rfl, rfl, Or.inr (by decide)⟩, ?_⟩
  intro e he
  simp [art26] at he
  subst he
  show ¬ ((km 50000).val < (km 5000).val)
  decide

theorem art28_applies : art28.applies witness := by
  refine ⟨⟨rfl, Or.inl rfl, rfl, by decide, rfl⟩, ?_⟩
  intro e he
  simp [art28] at he
  subst he
  show ¬ ((km 50000).val < (km 5000).val)
  decide

theorem clash (s : Situation) : Deontic.Clash art26.deontic art28.deontic s := by
  intro c ⟨h1, h2⟩
  have h1' : c.deferralKept = false := h1
  have h2' : c.deferralKept = true := h2
  rw [h1'] at h2'
  exact nomatch h2'

/-- No guarantee delivered at all: under čl. 26 st. 4, not under čl. 28 st. 4 tač. a. -/
def neverDelivered : Situation := { witness with delivered := false }

/-- Delivered on the 10th calendar day (the 8th working day): under čl. 28 st. 4 tač. a, not under čl. 26 st. 4. -/
def early : Situation := { witness with calendarDays := 10 }

theorem unsettled : ¬ Settled art26 art28 ∧ ¬ Settled art28 art26 :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := neverDelivered) ⟨rfl, rfl, Or.inl rfl⟩
      (fun ⟨_, _, h, _⟩ => nomatch h))
    (not_moreSpecific_of (t := early) ⟨rfl, Or.inl rfl, rfl, by decide, rfl⟩
      (fun ⟨_, _, h⟩ => by cases h with
        | inl h => exact nomatch h
        | inr h => exact absurd h (by decide)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness: the bank guarantee arrives on the 18th calendar day, which is the 14th working day. Čl. 26 st. 4:
the 15 days have run, the decision is deemed revoked and the UIO must treat the deferral as ended. Čl. 28 st. 4 tač. a:
the decision, whose conditions bind, revokes only if the guarantee is not lodged within 15 working days; it was, and
the debtor meets every other condition, so the deferral stays. One act, crossing conditions, no priority clause:
genuine. -/
theorem conflict : GenuineConflict art26 art28 :=
  ⟨witness, ⟨art26_applies, art28_applies, clash witness⟩, unsettled⟩

/-- Control: delivered on the 15th calendar day, čl. 26 st. 4 does not end the deferral. -/
theorem day15_outside : ¬ art26.applies { witness with calendarDays := 15 } :=
  fun ⟨⟨_, _, h⟩, _⟩ => by cases h with
    | inl h => exact nomatch h
    | inr h => exact absurd h (by decide)

/-- Control: delivered on the 22nd calendar day (the 16th working day), čl. 28 st. 4 tač. a no longer keeps it. -/
theorem workday16_outside : ¬ art28.applies { witness with calendarDays := 22 } :=
  fun ⟨⟨_, _, _, h, _⟩, _⟩ => absurd h (by decide)

/-- Control: a principal below 5.000 KM needs no security (čl. 27): neither norm applies. -/
theorem small_debt_no_collision : ¬ Collide art26 art28 { witness with principal := km 4999 } :=
  not_collide_of_defeated_left ⟨smallDebt, by simp [art26],
    show (km 4999).val < (km 5000).val by decide⟩

end BihLaw.Findings.Bih0509CrossCheck
