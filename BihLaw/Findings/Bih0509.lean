import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0509: a bank guarantee for a granted deferral delivered after 15 days but within 15 working days of receipt: the deferral is deemed revoked (Pravilnik o provođenju postupka prinudne naplate indirektnih poreza čl. 26 st. 4) vs it stands, the guarantee being lodged within the time the decision must state (čl. 28 st. 4 tač. a)

Bosnia and Herzegovina: the Indirect Taxation Authority's Pravilnik o provođenju postupka prinudne naplate indirektnih
poreza (Službeni glasnik BiH 35/20; the gazette's act page on sluzbenilist.ba), adopted under Zakon o postupku prinudne
naplate indirektnih poreza čl. 23 st. 3 and Zakon o Upravi za indirektno oporezivanje čl. 15. Formalized in MH-597.

Dates. Both paragraphs are the 35/20 text; `corpus/` records no amending rulebook. One act: no *lex posterior*.

The texts, read whole.
* Čl. 26 st. 4: 'Garancija banke se dostavlja UIO u roku od 15 dana od dana prijema rješenja kojim se odobrava odgođeno
  plaćanje. Ukoliko se garancija banke ne dostavi u propisanom roku rješenje o odgođenom plaćanju se smatra ukinutim, o
  čemu se ne donosi posebna odluka.' (St. 1: the bank guarantee is the rule; st. 5 gives the pledge its own 15 days.)
* Čl. 28 st. 4: 'Rješenje kojim se odobrava odgođeno plaćanje sadrži: a) upozorenje da će odgođeno plaćanje biti
  ukinuto bez prethodne najave, ukoliko se odgovarajuća garancija ne podnese u roku od 15 radnih dana od dana prijema
  rješenja ili ukoliko dužnik sa UIO u zakazanom roku ne zaključi ugovor o zalogu; …'.
* Čl. 27: debtors whose principal debt is below 5.000 KM need no security (also Zakon o postupku indirektnog
  oporezivanja čl. 47 st. 3), so neither paragraph reaches them (an `Exception` of both). The law (Zakon o postupku
  indirektnog oporezivanja čl. 35, 47; Zakon o postupku prinudne naplate) sets no time limit for the guarantee.

Readings the proof rests on.
* '15 dana' in čl. 26 st. 4 are calendar days: the rulebook itself says '15 radnih dana' where it means working days
  (čl. 28 st. 4 tač. a), and Zakon o upravnom postupku (Službeni glasnik BiH 29/02 …) čl. 92 st. 1 lets Sundays and
  holidays run in a time limit. Days are counted as its čl. 91 st. 2 counts them (the day of receipt not counted); a
  last day on a Sunday, a holiday or a day the office does not work moves to the next working day (čl. 92 st. 2):
  `shift`.
* **The open reading (`Reading`).** Čl. 28 st. 4 tač. a is read as fixing the time limit the decision gives the debtor:
  'ukinuto … ukoliko se … ne podnese u roku od 15 radnih dana' states that a guarantee lodged within 15 working days is
  in time, so the deferral stands (`Reading.timeLimit`). Read literally as a bare 'if', the warning only says what
  happens after 15 working days and is silent about earlier lodging; on that reading it is information that the
  rulebook makes misleading, and nothing collides (`Reading.informationOnly`,
  `no_collision_on_informationOnly`). A time limit stated 'u roku od' is ordinarily the whole period in which the act
  is in time, and 'bez prethodne najave' makes the warning the debtor's only notice, so the module proves the conflict
  on `Reading.timeLimit`; the text does not settle it beyond doubt.
* Kind: both paragraphs fix one thing, whether the deferral stands after a guarantee lodged on a given day: čl. 26 st. 4
  that it is revoked by force of the rulebook, čl. 28 st. 4 tač. a (on the reading) that it is not. Two duties of the
  UIO that no treatment of the deferral meets together: `duty_conflict`, as recorded.

Modelling choices.
* Situation: a debtor who received a decision granting deferred payment secured by a bank guarantee; whether the
  principal debt is below 5.000 KM; the calendar days and the working days from receipt (not counted) to the day the
  guarantee is delivered; the days `shift` that čl. 92 st. 2 ZUP adds to the 15-day limit. Calendar and working days
  are separate measures (`Qty .calendarDay`, `Qty .workingDay`), never converted. Conduct: whether the UIO treats the
  deferral as standing.
* Two norms of one rulebook whose conditions cross: `unsettled_within_act_of_incomparable` (`genuine_of_one_act`).
-/

namespace BihLaw.Findings.Bih0509

open BihLaw BihLaw.Patterns

/-- How čl. 28 st. 4 tač. a is read. -/
inductive Reading where
  /-- The warning fixes the time limit: a guarantee lodged within 15 working days is in time. -/
  | timeLimit
  /-- The warning is information only; the time limit is čl. 26 st. 4's alone. -/
  | informationOnly
  deriving Repr, DecidableEq

/-- A debtor's bank guarantee for a granted deferral. -/
structure Lodging where
  /-- A decision granting deferred payment (or payment in instalments) was received (čl. 26 st. 4; čl. 28 st. 4). -/
  deferralGranted : Bool
  /-- The security is a bank guarantee (čl. 26 st. 1 and 4). -/
  bankGuarantee : Bool
  /-- The principal debt is below 5.000 KM (čl. 27). -/
  principalBelow5000 : Bool
  /-- Calendar days from receipt of the decision (not counted) to delivery of the guarantee. -/
  calendarDays : Qty .calendarDay
  /-- Working days from receipt of the decision (not counted) to delivery of the guarantee. -/
  workingDays : Qty .workingDay
  /-- Days by which Zakon o upravnom postupku čl. 92 st. 2 moves the last of the 15 days to a working day. -/
  shift : Nat
  deriving Repr

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 35/20", article }

/-- Čl. 27: "Dužnici čiji je glavni dug manji od 5.000 KM, izuzimaju se od obaveze dostavljanja sredstva obezbjeđenja za
odgođeno plaćanje." -/
def exemption : Exception Lodging :=
  { source := rulebookSrc "čl. 27", holds := fun s => s.principalBelow5000 = true }

/-- Čl. 26 st. 4: "Garancija banke se dostavlja UIO u roku od 15 dana od dana prijema rješenja kojim se odobrava
odgođeno plaćanje. Ukoliko se garancija banke ne dostavi u propisanom roku rješenje o odgođenom plaćanju se smatra
ukinutim, o čemu se ne donosi posebna odluka."

Conditions encoded: a deferral granted, secured by a bank guarantee, delivered after the 15th calendar day (moved to a
working day). Compliant: the deferral does not stand. Exception: čl. 27. -/
def deemedRevoked : Norm Lodging Bool :=
  { source := rulebookSrc "čl. 26 st. 4"
    scope := fun s => s.deferralGranted = true ∧ s.bankGuarantee = true ∧ days (15 + s.shift) < s.calendarDays
    exceptions := [exemption]
    deontic := .duty fun _ stands => stands = false }

/-- Čl. 28 st. 4 tač. a: "Rješenje kojim se odobrava odgođeno plaćanje sadrži: a) upozorenje da će odgođeno plaćanje biti
ukinuto bez prethodne najave, ukoliko se odgovarajuća garancija ne podnese u roku od 15 radnih dana od dana prijema
rješenja …"

Conditions encoded: a deferral granted, secured by a bank guarantee, the guarantee lodged within 15 working days.
Compliant: the deferral stands. Exceptions: čl. 27; and on `Reading.informationOnly` the paragraph fixes nothing. -/
def standsWithin15WorkingDays (r : Reading) : Norm Lodging Bool :=
  { source := rulebookSrc "čl. 28 st. 4 tač. a"
    scope := fun s => s.deferralGranted = true ∧ s.bankGuarantee = true ∧ s.workingDays ≤ workingDays 15
    exceptions := [exemption, { source := rulebookSrc "čl. 28 st. 4 tač. a (read as information only)"
                                holds := fun _ => r = .informationOnly }]
    deontic := .duty fun _ stands => stands = true }

/-- Witness: a debtor owing 60.000 KM receives on Monday 5 October 2026 a decision granting payment in instalments,
secured by a bank guarantee, and delivers the guarantee on Friday 23 October: the 18th calendar day after receipt (the
15th, Tuesday 20 October, is a working day) and the 14th working day (6–9, 12–16 and 19–23 October). -/
def witness : Lodging :=
  { deferralGranted := true, bankGuarantee := true, principalBelow5000 := false,
    calendarDays := days 18, workingDays := workingDays 14, shift := 0 }

theorem clash (s : Lodging) (r : Reading) :
    Deontic.Clash deemedRevoked.deontic (standsWithin15WorkingDays r).deontic s := by
  intro b ⟨h₁, h₂⟩
  rw [h₁] at h₂
  exact Bool.noConfusion h₂

theorem deemedRevoked_applies {s : Lodging} (hg : s.deferralGranted = true) (hb : s.bankGuarantee = true)
    (hl : days (15 + s.shift) < s.calendarDays) (hn : s.principalBelow5000 = false) : deemedRevoked.applies s := by
  refine ⟨⟨hg, hb, hl⟩, ?_⟩
  intro e he
  simp only [deemedRevoked, List.mem_singleton] at he
  subst he
  show ¬ s.principalBelow5000 = true
  rw [hn]
  exact Bool.noConfusion

theorem stands_applies {s : Lodging} (hg : s.deferralGranted = true) (hb : s.bankGuarantee = true)
    (hw : s.workingDays ≤ workingDays 15) (hn : s.principalBelow5000 = false) :
    (standsWithin15WorkingDays .timeLimit).applies s := by
  refine ⟨⟨hg, hb, hw⟩, ?_⟩
  intro e he
  simp only [standsWithin15WorkingDays, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · show ¬ s.principalBelow5000 = true
    rw [hn]
    exact Bool.noConfusion
  · intro h
    exact Reading.noConfusion h

theorem collide : Collide deemedRevoked (standsWithin15WorkingDays .timeLimit) witness :=
  ⟨deemedRevoked_applies rfl rfl (by decide) rfl, stands_applies rfl rfl (by decide) rfl, clash witness _⟩

/-- Under čl. 26 st. 4 only: delivered on the 40th calendar day, the 28th working day. -/
def onlyRevoked : Lodging :=
  { deferralGranted := true, bankGuarantee := true, principalBelow5000 := false,
    calendarDays := days 40, workingDays := workingDays 28, shift := 0 }

/-- Under čl. 28 st. 4 tač. a only: delivered on the 10th calendar day, the 8th working day. -/
def onlyStands : Lodging :=
  { deferralGranted := true, bankGuarantee := true, principalBelow5000 := false,
    calendarDays := days 10, workingDays := workingDays 8, shift := 0 }

/-- The witness in words: the debtor received the decision granting instalments on Monday 5 October 2026 and delivers
the bank guarantee on Friday 23 October. Under čl. 26 st. 4 its 15 days ended on Tuesday 20 October, so the decision is
deemed revoked with no further decision, and the UIO collects the debt (čl. 29). Under the warning čl. 28 st. 4 tač. a
requires the decision to contain, the guarantee was lodged on the 14th of 15 working days, in time, and the deferral
stands. No treatment of the deferral honours both. The two paragraphs are of one rulebook, neither has a clause on
priority and their conditions cross, so no reconciling rule decides. On `Reading.timeLimit`. -/
theorem conflict : GenuineConflict deemedRevoked (standsWithin15WorkingDays .timeLimit) :=
  genuine_of_one_act collide rfl (t₁ := onlyRevoked) (t₂ := onlyStands)
    ⟨rfl, rfl, by decide⟩ (fun ⟨_, _, h⟩ => absurd h (by decide))
    ⟨rfl, rfl, by decide⟩ (fun ⟨_, _, h⟩ => absurd h (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: a guarantee delivered within the 15 calendar days is in time under both paragraphs. -/
theorem no_collision_within_15_days (r : Reading) (s : Lodging) (h : s.calendarDays ≤ days (15 + s.shift)) :
    ¬ Collide deemedRevoked (standsWithin15WorkingDays r) s := by
  intro ⟨⟨⟨_, _, hl⟩, _⟩, _⟩
  have a : (days (15 + s.shift)).val < s.calendarDays.val := hl
  have b : s.calendarDays.val ≤ (days (15 + s.shift)).val := h
  omega

/-- Control: a guarantee delivered after 15 working days is late under both paragraphs. -/
theorem no_collision_after_15_working_days (r : Reading) (s : Lodging) (h : workingDays 15 < s.workingDays) :
    ¬ Collide deemedRevoked (standsWithin15WorkingDays r) s := by
  intro ⟨_, ⟨⟨_, _, hw⟩, _⟩, _⟩
  have a : s.workingDays.val ≤ (workingDays 15).val := hw
  have b : (workingDays 15).val < s.workingDays.val := h
  omega

/-- Control: a debtor exempt from security (čl. 27) is under neither paragraph. -/
theorem no_collision_exempt (r : Reading) (s : Lodging) (h : s.principalBelow5000 = true) :
    ¬ Collide deemedRevoked (standsWithin15WorkingDays r) s :=
  not_collide_of_defeated_left ⟨exemption, List.mem_singleton.mpr rfl, h⟩

/-- On the other reading (the warning is information only) nothing collides. -/
theorem no_collision_on_informationOnly (s : Lodging) :
    ¬ Collide deemedRevoked (standsWithin15WorkingDays .informationOnly) s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_singleton.mpr rfl), rfl⟩

end BihLaw.Findings.Bih0509
