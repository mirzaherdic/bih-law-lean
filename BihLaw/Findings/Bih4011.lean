import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-4011: eleven months of work on a one-year sentence: at least 18 working days of rest, or eleven days (state law on the execution of sanctions čl. 162 st. 1 and 2)

Text: the official consolidated text, Službeni glasnik BiH 22/16. Čl. 162:
* st. 1: 'Zatvorenici koji su na neprekidnom radu proveli 11 mjeseci, uključujući i vrijeme provedeno na liječenju zbog povrede na radu ili profesionalnog oboljenja do kojeg je došlo radom u zavodu, imaju
  pravo na neprekidan odmor od najmanje 18, a najviše 30 radnih dana u toku jedne godine.'
* st. 2: 'Zatvorenici koji su osuđeni na kaznu zatvora do jedne godine i koji su na radu proveli neprekidno šest mjeseci imaju pravo na odmor u trajanju od jednog dana za svakih navršenih mjesec dana rada.'

`conflict` reads st. 2 as fixing the length of the rest and the two paragraphs side by side. The article does not say either. The controls prove the other readings:
* `not_genuine_if_least`: st. 2 names only the least a prisoner gets;
* `not_genuine_if_short_sentences_apart`: st. 2 alone governs short sentences;
* `not_genuine_if_only_before_eleven_months`: st. 2 is for those who have not reached the eleven months.
-/

namespace BihLaw.Findings.Bih4011

open BihLaw BihLaw.Patterns

/-- A prisoner whose annual rest is being set. Whole months. -/
structure Prisoner where
  /-- The sentence of imprisonment ('osuđeni na kaznu zatvora'). -/
  sentence : Nat
  /-- Completed months of work without a break. -/
  worked : Nat
  /-- Months of treatment for an injury at work or an occupational disease caused by work in the prison. -/
  treated : Nat
  /-- Work and treatment in prison last no longer than the sentence. -/
  within : worked + treated ≤ sentence

/-- The rest the prison gives in a year. -/
structure Rest where
  working : Qty .workingDay
  /-- The same rest in calendar days. -/
  calendar : Nat
  /-- 'Neprekidan'. -/
  unbroken : Bool
  /-- Working days are among the calendar days. -/
  among : working.val ≤ calendar

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon Bosne i Hercegovine o izvršenju krivičnih sankcija, pritvora i drugih mjera",
    gazette := "Službeni glasnik BiH 22/16 (prečišćeni tekst: 12/10, 100/13)", article }

/-- St. 1. Conditions: eleven months of uninterrupted work, the named treatment counted in ('uključujući i vrijeme provedeno na liječenju'); nothing on the sentence.
'11 mjeseci' is read as a minimum: longer work does not lose the right. Compliant: an unbroken rest of 18 to 30 working days. -/
def fullRest : Norm Prisoner Rest :=
  { source := src "čl. 162 st. 1"
    scope := fun p => 11 ≤ p.worked + p.treated
    deontic := .duty fun _ r => r.unbroken = true ∧ workingDays 18 ≤ r.working ∧ r.working ≤ workingDays 30 }

/-- St. 2. Conditions: a sentence 'do jedne godine' (one year included, as čl. 150 st. 3 uses the words: 'do jedne godine' against 'preko jedne godine') and six months of uninterrupted
work, a minimum too, since the rest grows with each completed month. Compliant: a rest of one day for each completed month. The days are read as working days, as in st. 1. -/
def dayPerMonth : Norm Prisoner Rest :=
  { source := src "čl. 162 st. 2"
    scope := fun p => p.sentence ≤ 12 ∧ 6 ≤ p.worked
    deontic := .duty fun p r => r.working.val = p.worked }

/-- Sentenced to one year, at work from the first day, eleven months without a break. -/
def witness : Prisoner := { sentence := 12, worked := 11, treated := 0, within := by decide }

/-- Sentenced to five years, eleven months of work: only st. 1. -/
def longSentence : Prisoner := { sentence := 60, worked := 11, treated := 0, within := by decide }

/-- Sentenced to one year, six months of work: only st. 2. -/
def halfYear : Prisoner := { sentence := 12, worked := 6, treated := 0, within := by decide }

/-- The conditions cross, both paragraphs are of one act and no clause orders them. -/
theorem unsettled (second : Norm Prisoner Rest) (hs : second.source = dayPerMonth.source) (hc : second.scope = dayPerMonth.scope)
    (hy : ∀ x, ¬ second.yields x) (ho : ∀ x, ¬ second.overrides x) :
    ¬ Settled fullRest second ∧ ¬ Settled second fullRest := by
  refine unsettled_within_act_of_incomparable (by rw [hs]; rfl)
    (not_moreSpecific_of (t := longSentence) (by simp [fullRest, longSentence]) (by rw [hc]; simp [dayPerMonth, longSentence]))
    (not_moreSpecific_of (t := halfYear) (by rw [hc]; simp [dayPerMonth, halfYear]) (by simp [fullRest, halfYear]))
    (fun _ h => h) hy (fun _ h => h) ho

/-- **BIH-4011.** A prisoner sentenced to one year has worked eleven months without a break. That is the eleven months of st. 1, so the rest is at least 18 working days; it is also a sentence of up to
one year and more than six months of work, so under st. 2 it is eleven days. No length is both. Rests on two readings: st. 2 fixes the length, and neither paragraph gives way. -/
theorem conflict : GenuineConflict fullRest dayPerMonth := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [fullRest, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [dayPerMonth, witness]), ?_⟩,
    unsettled dayPerMonth rfl rfl (fun _ h => h) (fun _ h => h)⟩
  intro r ⟨⟨_, h18, _⟩, h11⟩
  have h1 : 18 ≤ r.working.val := h18
  have h2 : r.working.val = 11 := h11
  omega

/-- St. 2 with its days counted as calendar days. -/
def dayPerMonthCalendar : Norm Prisoner Rest :=
  { dayPerMonth with deontic := .duty fun p r => r.calendar = p.worked }

/-- Control: the kind of day changes nothing, since eleven calendar days hold no 18 working days. -/
theorem conflict_if_calendar_days : GenuineConflict fullRest dayPerMonthCalendar := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [fullRest, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [dayPerMonthCalendar, dayPerMonth, witness]), ?_⟩,
    unsettled dayPerMonthCalendar rfl rfl (fun _ h => h) (fun _ h => h)⟩
  intro r ⟨⟨_, h18, _⟩, h11⟩
  have h1 : 18 ≤ r.working.val := h18
  have h2 : r.calendar = 11 := h11
  have := r.among
  omega

/-- St. 2 read as the least a prisoner gets: at least one day for each completed month. -/
def leastPerMonth : Norm Prisoner Rest :=
  { dayPerMonth with deontic := .duty fun p r => p.worked ≤ r.working.val }

/-- Control: on that reading a rest of 18 working days honours both paragraphs for every prisoner under both. -/
theorem not_genuine_if_least : ¬ GenuineConflict fullRest leastPerMonth := by
  intro ⟨p, ⟨_, hb, hclash⟩, _⟩
  have hs : p.sentence ≤ 12 := hb.1.1
  have hw := p.within
  refine hclash { working := workingDays 18, calendar := 18, unbroken := true, among := Nat.le_refl _ }
    ⟨⟨rfl, Nat.le_refl 18, (by decide : 18 ≤ 30)⟩, ?_⟩
  show p.worked ≤ 18
  omega

/-- St. 1 read as leaving sentences of up to one year to st. 2. The article has no such words. -/
def fullRestLongSentences : Norm Prisoner Rest :=
  { fullRest with exceptions := [{ source := src "čl. 162 st. 2", holds := fun p => p.sentence ≤ 12 }] }

/-- Control: if st. 2 alone governs short sentences, nobody is under both paragraphs. -/
theorem not_genuine_if_short_sentences_apart : ¬ GenuineConflict fullRestLongSentences dayPerMonth :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => ha.2 _ (List.Mem.head _) hb.1.1

/-- St. 2 read as a smaller right of those who have not reached the eleven months of st. 1. The article has no such words. -/
def dayPerMonthBeforeEleven : Norm Prisoner Rest :=
  { dayPerMonth with exceptions := [{ source := src "čl. 162 st. 1", holds := fun p => 11 ≤ p.worked + p.treated }] }

/-- Control: if so, nobody is under both paragraphs. -/
theorem not_genuine_if_only_before_eleven_months : ¬ GenuineConflict fullRest dayPerMonthBeforeEleven :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.2 _ (List.Mem.head _) ha.1

/-- On that reading st. 2 keeps its field: the prisoner with six months of work. -/
theorem before_eleven_still_governs : dayPerMonthBeforeEleven.applies halfYear := by
  refine ⟨by simp [dayPerMonthBeforeEleven, dayPerMonth, halfYear], ?_⟩
  simp [dayPerMonthBeforeEleven, halfYear]

end BihLaw.Findings.Bih4011
