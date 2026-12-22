/-!
# BihLaw.Lint.Text

Mechanical errors read from the words of a provision rather than from its references (MH-259):

* `ImpossibleDate r`: the day and month printed at `r` do not exist (31 April, 30 February, 29 February of a
  common year, a month above 12).
* `ExpiredAtPublication x`: a fixed calendar deadline that was already past on the day the act was published.
* `RepeatedWord r`: a paragraph prints the same word twice in a row, separated by one space.

The day, month, year and publication date are extracted from the text and `meta.json` by `scripts/lint/text.py`;
the repeated word is checked against the whole paragraph, copied from `articles.jsonl` by `scripts/lint/gen_lean.py`
(of a paragraph too long for the kernel, against the line that prints it).
Each generated theorem is `check…_sound (by decide +kernel)`: the Boolean checker runs on those facts in the kernel,
and the soundness lemma turns its `true` into the proposition.
-/

namespace BihLaw.Lint

/-- Gregorian leap years. -/
def leapYear (y : Nat) : Bool := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

/-- Days in a month (0 for a number that is no month). February of an unknown year has 29: a date printed without a
year ("29. februara tekuće godine") exists in some year. -/
def daysInMonth (year : Option Nat) : Nat → Nat
  | 1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
  | 4 | 6 | 9 | 11 => 30
  | 2 => match year with
    | some y => if leapYear y then 29 else 28
    | none => 29
  | _ => 0

/-- A date as printed: day, month and, if printed, year. -/
structure PrintedDate where
  day : Nat
  month : Nat
  year : Option Nat
  deriving Repr, DecidableEq

/-- The date exists (the month is 1–12, since other months have 0 days). -/
def PrintedDate.Exists (d : PrintedDate) : Prop := 1 ≤ d.day ∧ d.day ≤ daysInMonth d.year d.month

/-- A date printed in a provision: citing act and article, the words verbatim, and the date they give. -/
structure DateRef where
  act : String
  article : String
  quote : String
  date : PrintedDate
  deriving Repr

/-- The date printed does not exist. -/
def ImpossibleDate (r : DateRef) : Prop := ¬ r.date.Exists

/-- Boolean check for `ImpossibleDate`. -/
def checkDate (r : DateRef) : Bool := !(decide (1 ≤ r.date.day) && decide (r.date.day ≤ daysInMonth r.date.year r.date.month))

theorem checkDate_sound {r : DateRef} (h : checkDate r = true) : ImpossibleDate r := by
  intro ⟨h1, h2⟩
  simp [checkDate, h1, h2] at h

/-- A calendar date. -/
structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving Repr, DecidableEq

def Date.Exists (d : Date) : Prop := (PrintedDate.mk d.day d.month (some d.year)).Exists

/-- `a` is an earlier day than `b`. -/
def Date.Before (a b : Date) : Prop :=
  a.year < b.year ∨ a.year = b.year ∧ (a.month < b.month ∨ a.month = b.month ∧ a.day < b.day)

/-- A fixed deadline in a provision and the publication of the gazette issue that carried the act. -/
structure Deadline where
  act : String
  article : String
  quote : String
  deadline : Date
  issue : String
  published : Date
  deriving Repr

/-- The deadline (a real day) fell before the (real) day of publication: nobody could meet it once the act was
published. -/
def ExpiredAtPublication (x : Deadline) : Prop :=
  x.deadline.Exists ∧ x.published.Exists ∧ x.deadline.Before x.published

/-- Boolean check for `ExpiredAtPublication`. -/
def checkExpired (x : Deadline) : Bool :=
  let ok (d : Date) := decide (1 ≤ d.day) && decide (d.day ≤ daysInMonth (some d.year) d.month)
  let a := x.deadline
  let b := x.published
  ok a && ok b && (decide (a.year < b.year) ||
    decide (a.year = b.year) && (decide (a.month < b.month) || decide (a.month = b.month) && decide (a.day < b.day)))

theorem checkExpired_sound {x : Deadline} (h : checkExpired x = true) : ExpiredAtPublication x := by
  simp only [checkExpired, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨a1, a2⟩, b1, b2⟩, hb⟩ := h
  exact ⟨⟨a1, a2⟩, ⟨b1, b2⟩, hb⟩

/-- Characters that may stand next to a word; the same list as `BREAKS` in `scripts/lint/text.py`. -/
def isBreak (c : Char) : Bool := " \n,.;:()!?\"„“”-–".toList.contains c

/-- A paragraph cut around a repetition: `paragraph = before ++ word ++ " " ++ word ++ after`. -/
structure Repetition where
  act : String
  article : String
  quote : String
  paragraph : String
  before : String
  word : String
  after : String
  deriving Repr

/-- The paragraph prints `word` twice in a row, separated by one space, and `word` is a whole word: not empty, no
break character inside, and a break character (or the paragraph's edge) on each side. `quote` is the two words. -/
def RepeatedWord (r : Repetition) : Prop :=
  r.paragraph = r.before ++ r.word ++ " " ++ r.word ++ r.after ∧
  r.quote = r.word ++ " " ++ r.word ∧
  r.word ≠ "" ∧
  r.word.data.all (fun c => !isBreak c) = true ∧
  (match r.before.data.getLast? with | some c => isBreak c | none => true) = true ∧
  (match r.after.data.head? with | some c => isBreak c | none => true) = true

/-- Boolean check for `RepeatedWord`. -/
def checkRepeated (r : Repetition) : Bool :=
  r.paragraph == r.before ++ r.word ++ " " ++ r.word ++ r.after &&
  r.quote == r.word ++ " " ++ r.word &&
  r.word != "" &&
  r.word.data.all (fun c => !isBreak c) &&
  (match r.before.data.getLast? with | some c => isBreak c | none => true) &&
  (match r.after.data.head? with | some c => isBreak c | none => true)

theorem checkRepeated_sound {r : Repetition} (h : checkRepeated r = true) : RepeatedWord r := by
  simp only [checkRepeated, Bool.and_eq_true, beq_iff_eq, bne_iff_ne, ne_eq] at h
  obtain ⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩ := h
  exact ⟨h1, h2, h3, h4, h5, h6⟩

/-! Examples in the shape `scripts/lint/gen_lean.py` writes, so that `lake build` checks each kind of certificate even
while the corpus has no such error (the texts are made up). -/

example : ImpossibleDate
    { act := "example", article := "čl. 1", quote := "31. aprila", date := ⟨31, 4, none⟩ } :=
  checkDate_sound (by decide +kernel)

example : ImpossibleDate
    { act := "example", article := "čl. 1", quote := "29. februara 2019", date := ⟨29, 2, some 2019⟩ } :=
  checkDate_sound (by decide +kernel)

example : ¬ ImpossibleDate
    { act := "example", article := "čl. 1", quote := "29. februara 2020", date := ⟨29, 2, some 2020⟩ } :=
  fun h => h ⟨by decide, by decide⟩

example : ExpiredAtPublication
    { act := "example", article := "čl. 1", quote := "najkasnije do 31. decembra 2019",
      deadline := ⟨2019, 12, 31⟩, issue := "1/20", published := ⟨2020, 1, 8⟩ } :=
  checkExpired_sound (by decide +kernel)

example : checkExpired
    { act := "example", article := "čl. 1", quote := "najkasnije do 28. aprila 2023",
      deadline := ⟨2023, 4, 28⟩, issue := "31/23", published := ⟨2023, 4, 28⟩ } = false := by decide +kernel

example : RepeatedWord
    { act := "example", article := "čl. 1", quote := "je je",
      paragraph := "Rok je je osam dana.", before := "Rok ", word := "je", after := " osam dana." } :=
  checkRepeated_sound (by decide +kernel)

end BihLaw.Lint
