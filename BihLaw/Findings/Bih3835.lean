import BihLaw.Patterns.Numeric
import BihLaw.Temporal

/-!
# BIH-3835 (rejected): a change of the main place of business reported "najkasnije do kraja godine" (RS Zakon o poreskom postupku čl. 34 st. 5) and within eight days (čl. 35 st. 3 and 4)

Službeni glasnik Republike Srpske 78/20, 37/22. Examined in MH-2580.

* čl. 34 st. 5: "Poreski obveznik iz st. 3. i 4. ovog člana dužan je da prijavi promjenu glavnog mjesta poslovanja najkasnije do kraja godine u kojoj je
  izvršio promjenu."
* čl. 35 st. 3: "Ako obveznik iz člana 34. ovog zakona promijeni svoje glavno mjesto poslovanja, vlasničku strukturu, izvrši statusnu promjenu ili promjenu
  pravne forme, obavezan je da u roku od osam dana od dana nastale promjene o tome pismeno obavijesti Poresku upravu."
* čl. 35 st. 4: the same eight days "Ako obveznik iz člana 34. ovog zakona promijeni svoje glavno mjesto poslovanja, a novo glavno mjesto poslovanja je u
  nadležnosti druge organizacione jedinice Poreske uprave".

**Why rejected: a time for performing a duty is an outer limit, not leave to wait.** Čl. 34 st. 5 commands ("dužan je da prijavi") and sets the latest day
("najkasnije"). It does not say that the taxpayer may wait, or that čl. 35 does not apply. Čl. 35 commands too. A written report within eight days and within
the year honours all three (`not_genuine`, `not_genuine_unit`), as BIH-0133, 0845, 1633 and 3754 were decided.

**The objection.** As an outer limit čl. 34 st. 5 adds little: only that a change of the last days of December is reported before the year ends, when the eight
days run into January (`own_work`). BIH-0632 read a time limit as a permission where it would have added nothing at all.

**The reading not taken.** As leave to wait, the result would turn on what is compared (`leave_prevails`, `conflict_if_leave`, `eight_days_prevail`):
* against čl. 35 st. 3 as a whole, čl. 34 st. 5 is the special rule and prevails: st. 3 also covers other changes, and representative offices;
* against čl. 35 st. 4 the conditions cross if a representative office (čl. 34, the paragraph numbered 6) is an "obveznik iz člana 34": a genuine conflict;
* if it is none, st. 4 is the special rule and the eight days prevail.
-/

namespace BihLaw.Findings.Bih3835

open BihLaw

/-- Who has the main place of business (čl. 34). -/
inductive Who where
  /-- st. 1 and 3: a legal person or trader of the Republic, with one registered seat or several shops -/
  | domestic
  /-- st. 2 and 4: a person with its seat elsewhere and one or several business units in the Republic -/
  | withUnits
  /-- the paragraph numbered 6: a representative office of a foreign person -/
  | representativeOffice
  deriving DecidableEq, Repr

inductive Change where
  | mainPlace
  /-- ownership, status or legal form (čl. 35 st. 3) -/
  | other
  deriving DecidableEq, Repr

structure Situation where
  who : Who
  change : Change
  /-- the new main place is under another unit of the Tax Administration (čl. 35 st. 4) -/
  otherUnit : Bool
  day : Date
  dayValid : day.Valid

def yearEnd (s : Situation) : Date := ⟨s.day.year, 12, 31⟩

/-- The last of the eight days, the day of the change not counted. -/
def eighthDay (s : Situation) : Date := s.day.addDays 8

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o poreskom postupku Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 78/20, 37/22", article }

/-- Čl. 34 st. 5 (quoted above). Conditions: a taxpayer of st. 3 or 4, a change of the main place. Conduct: the day of a written report. St. 7 lets special
regulations provide otherwise; čl. 35 is no special regulation, and none was found. -/
def byYearEnd : Norm Situation Date :=
  { source := src "čl. 34 st. 5"
    enacted := 20200813
    scope := fun s => s.who ≠ .representativeOffice ∧ s.change = .mainPlace
    deontic := .duty fun s d => s.day ≤ d ∧ d ≤ yearEnd s }

/-- Čl. 35 st. 3 (quoted above). Conditions: a taxpayer of čl. 34, one of the changes listed. -/
def inEightDays : Norm Situation Date :=
  { source := src "čl. 35 st. 3"
    enacted := 20200813
    scope := fun _ => True
    deontic := .duty fun s d => s.day ≤ d ∧ d ≤ eighthDay s }

/-- Čl. 35 st. 4 (quoted above). Conditions: a taxpayer of čl. 34, a change of the main place to another unit's territory. `officeCounts`: whether a
representative office is an "obveznik iz člana 34". -/
def inEightDaysUnit (officeCounts : Bool) : Norm Situation Date :=
  { source := src "čl. 35 st. 4"
    enacted := 20200813
    scope := fun s => (officeCounts = true ∨ s.who ≠ .representativeOffice) ∧ s.change = .mainPlace ∧ s.otherUnit = true
    deontic := .duty fun s d => s.day ≤ d ∧ d ≤ eighthDay s }

theorem le_yearEnd (s : Situation) : s.day ≤ yearEnd s := by
  have h := s.dayValid
  have hm : s.day.month ≤ 12 := h.2.1
  have hd : s.day.day ≤ 31 := Nat.le_trans h.2.2.2 (Date.daysIn_le _ _)
  show s.day.key ≤ (yearEnd s).key
  simp only [Date.key, yearEnd]
  omega

/-- A report on the day of the change is in time under every one of the paragraphs. -/
theorem same_day (s : Situation) : (s.day ≤ s.day ∧ s.day ≤ yearEnd s) ∧ (s.day ≤ s.day ∧ s.day ≤ eighthDay s) :=
  ⟨⟨Nat.le_refl _, le_yearEnd s⟩, Nat.le_refl _, Date.le_addDays s.dayValid 8⟩

/-- The rejection, against čl. 35 st. 3. -/
theorem not_genuine : ¬ GenuineConflict byYearEnd inEightDays :=
  Patterns.not_genuine_of_no_clash fun s h => h s.day (same_day s)

/-- And against čl. 35 st. 4. -/
theorem not_genuine_unit (o : Bool) : ¬ GenuineConflict byYearEnd (inEightDaysUnit o) :=
  Patterns.not_genuine_of_no_clash fun s h => h s.day (same_day s)

/-- A trader with two shops makes the other shop, under another unit, the main place on 2 March 2026. -/
def trader : Situation := { who := .domestic, change := .mainPlace, otherUnit := true, day := ⟨2026, 3, 2⟩, dayValid := by decide }

/-- All three norms govern the trader: the theorems above are not vacuous. -/
theorem all_govern (o : Bool) : byYearEnd.applies trader ∧ inEightDays.applies trader ∧ (inEightDaysUnit o).applies trader :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl ⟨Or.inr (by decide), rfl, rfl⟩⟩

/-- A change on 28 December 2026. -/
def december : Situation := { trader with day := ⟨2026, 12, 28⟩, dayValid := by decide }

/-- What čl. 34 st. 5 adds as an outer limit: a report on 4 January 2027 is within the eight days and after the end of the year. -/
theorem own_work : (⟨2027, 1, 4⟩ : Date) ≤ eighthDay december ∧ ¬ (⟨2027, 1, 4⟩ : Date) ≤ yearEnd december := by decide

/-! ## The reading not taken -/

/-- Čl. 34 st. 5 as leave to report on any day until the end of the year. -/
def asLeave : Norm Situation Date :=
  { byYearEnd with deontic := .permission fun s d => s.day ≤ d ∧ d ≤ yearEnd s }

def representative : Situation := { trader with who := .representativeOffice }

/-- Against čl. 35 st. 3 as a whole the leave is the special rule and prevails. -/
theorem leave_prevails : Settled asLeave inEightDays :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, representative, trivial, fun h => h.1 rfl⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Against čl. 35 st. 4 the conditions cross where a representative office counts: the trader's report of 1 June 2026 is in time under the one and late under
the other, and nothing decides. -/
theorem conflict_if_leave : GenuineConflict asLeave (inEightDaysUnit true) :=
  ⟨trader, ⟨Norm.applies_of_no_exceptions rfl (all_govern true).1.1, (all_govern true).2.2, ⟨2026, 6, 1⟩, by decide, by decide⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { trader with otherUnit := false }) ⟨by decide, rfl⟩ (fun h => Bool.noConfusion h.2.2))
      (not_moreSpecific_of (t := representative) ⟨Or.inl rfl, rfl, rfl⟩ (fun h => h.1 rfl))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Where it does not count, st. 4 is the special rule and the eight days prevail. -/
theorem eight_days_prevail : Settled (inEightDaysUnit false) asLeave :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.resolve_left (by decide), h.2.1⟩,
      { trader with otherUnit := false }, ⟨by decide, rfl⟩, fun h => Bool.noConfusion h.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3835
