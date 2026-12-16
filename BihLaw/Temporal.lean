import BihLaw.Defeasible

/-!
# BihLaw.Temporal

When a provision governs (MH-347, Lexifina 11). Adapted from the ideas of Lexifina's
`Logic/Kernel/Time.lean` (a rule carries the day it takes effect and the first day it no longer
applies; a fault is a fault of the law *at a date*) and `Logic/Kernel/Amend.lean` (a repeal only
removes rules), rewritten for `BihLaw.Defeasible`; nothing is imported from `Logic`
(`docs/lexifina.md`).

Four dates are kept apart, because BiH acts set them apart:

* `published`: the day the gazette issue appeared ('dan objavljivanja');
* `inForce`: entry into force ('stupa na snagu osmog dana od dana objavljivanja');
* `appliesFrom`: the first day the provision is applied ('a primjenjuje se od 30.06.2026. godine'),
  which can be later than entry into force (delayed applicability) or set for one article only;
* `ends`: the first day it no longer applies ('danom početka primjene ove odluke prestaje da važi'),
  or `unrepealed` when no repealing or amending act was found by a recorded check.

A bound is either `known` (a `Date` and the `Evidence` it rests on) or `unknown`. An unknown bound
is an `OpenTerm`: `OpenTerm.Holds` is opaque, so nothing about the norm's applicability can be
proved from a bound that the source history does not give. A theorem that needs it takes it as a
hypothesis, as with any open term. In particular a no-collision theorem cannot rest on a date
nobody read.

`Norm.dated n τ` adds one `Exception` to `n`: "not governed at the situation's date". Its `scope`
and its priority data are untouched, so `PrevailsBy`, `Settled` and `Prevails` are the same as for
`n` (`prevailsBy_dated`, `settled_dated`, `prevails_dated`): dating a norm never makes a collision
settled, and *lex superior* still decides without settling (a lower rule that collides in force is
still unlawful). The main theorem, `not_genuine_of_endsBefore`, says that norms whose known windows
are disjoint (half-open: the end day belongs to the successor) never collide, whatever their
contents and whatever their other, unknown, bounds.
-/

namespace BihLaw

/-! ## Dates -/

/-- A calendar date (Gregorian). Ordered by `key`, the `YYYYMMDD` number `Norm.enacted` uses. -/
structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving Repr, DecidableEq

namespace Date

/-- `YYYYMMDD`, as in `Norm.enacted`. -/
def key (d : Date) : Nat := d.year * 10000 + d.month * 100 + d.day

/-- Gregorian leap year. -/
def leap (y : Nat) : Bool := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

/-- Days in month `m` of year `y` (0 for a month that does not exist). -/
def daysIn (y m : Nat) : Nat :=
  match m with
  | 1 | 3 | 5 | 7 | 8 | 10 | 12 => 31
  | 4 | 6 | 9 | 11 => 30
  | 2 => if leap y then 29 else 28
  | _ => 0

/-- The date exists in the calendar (no 31 April, no 29 February 2025). -/
def Valid (d : Date) : Prop :=
  1 ≤ d.month ∧ d.month ≤ 12 ∧ 1 ≤ d.day ∧ d.day ≤ daysIn d.year d.month

instance (d : Date) : Decidable d.Valid := by unfold Valid; exact inferInstance

instance : LE Date := ⟨fun a b => a.key ≤ b.key⟩
instance : LT Date := ⟨fun a b => a.key < b.key⟩
instance (a b : Date) : Decidable (a ≤ b) := inferInstanceAs (Decidable (a.key ≤ b.key))
instance (a b : Date) : Decidable (a < b) := inferInstanceAs (Decidable (a.key < b.key))

theorem le_def {a b : Date} : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem lt_def {a b : Date} : a < b ↔ a.key < b.key := Iff.rfl

theorem daysIn_le (y m : Nat) : daysIn y m ≤ 31 := by
  unfold daysIn; split <;> (try split) <;> omega

theorem daysIn_ge {y m : Nat} (h1 : 1 ≤ m) (h2 : m ≤ 12) : 28 ≤ daysIn y m := by
  have : m = 1 ∨ m = 2 ∨ m = 3 ∨ m = 4 ∨ m = 5 ∨ m = 6 ∨ m = 7 ∨ m = 8 ∨ m = 9 ∨ m = 10 ∨
      m = 11 ∨ m = 12 := by omega
  rcases this with h | h | h | h | h | h | h | h | h | h | h | h <;> subst h <;>
    simp only [daysIn] <;> (try split) <;> omega

/-- **The key orders valid dates as the calendar does**: year first, then month, then day. So
comparing `YYYYMMDD` numbers (as `Norm.enacted` and `posterior` do) is comparing dates. -/
theorem lt_iff_lex {a b : Date} (ha : a.Valid) (hb : b.Valid) :
    a < b ↔ a.year < b.year ∨ (a.year = b.year ∧
      (a.month < b.month ∨ (a.month = b.month ∧ a.day < b.day))) := by
  have da := daysIn_le a.year a.month
  have db := daysIn_le b.year b.month
  obtain ⟨_, ha2, _, ha4⟩ := ha
  obtain ⟨_, hb2, _, hb4⟩ := hb
  show a.key < b.key ↔ _
  unfold key
  omega

/-- Two valid dates with the same key are the same date. -/
theorem eq_of_key_eq {a b : Date} (ha : a.Valid) (hb : b.Valid) (h : a.key = b.key) : a = b := by
  have da := daysIn_le a.year a.month
  have db := daysIn_le b.year b.month
  obtain ⟨_, _, _, _⟩ := ha
  obtain ⟨_, _, _, _⟩ := hb
  unfold key at h
  have hy : a.year = b.year := by omega
  have hm : a.month = b.month := by omega
  have hd : a.day = b.day := by omega
  cases a; cases b; simp only at hy hm hd; subst hy; subst hm; subst hd; rfl

/-- The next day. -/
def next (d : Date) : Date :=
  if d.day < daysIn d.year d.month then { d with day := d.day + 1 }
  else if d.month < 12 then { year := d.year, month := d.month + 1, day := 1 }
  else { year := d.year + 1, month := 1, day := 1 }

/-- `n` days later ('osmog dana od dana objavljivanja' is `addDays 8` of the publication day). -/
def addDays (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => (d.addDays n).next

theorem next_valid {d : Date} (h : d.Valid) : d.next.Valid := by
  obtain ⟨h1, h2, h3, h4⟩ := h
  unfold next
  split
  · exact ⟨h1, h2, by simp, by simp; omega⟩
  · split
    · have := daysIn_ge (y := d.year) (m := d.month + 1) (by omega) (by omega)
      exact ⟨by simp, by simp; omega, by simp, by simp; omega⟩
    · have := daysIn_ge (y := d.year + 1) (m := 1) (by omega) (by omega)
      exact ⟨by simp, by simp, by simp, by simp; omega⟩

theorem lt_next {d : Date} (h : d.Valid) : d < d.next := by
  obtain ⟨_, h2, _, h4⟩ := h
  have := daysIn_le d.year d.month
  show d.key < d.next.key
  unfold next
  split
  · simp only [key]; omega
  · split <;> simp only [key] <;> omega

theorem addDays_valid {d : Date} (h : d.Valid) (n : Nat) : (d.addDays n).Valid := by
  induction n with
  | zero => exact h
  | succ n ih => exact next_valid ih

/-- Counting days forward never goes back. -/
theorem le_addDays {d : Date} (h : d.Valid) (n : Nat) : d ≤ d.addDays n := by
  induction n with
  | zero => exact Nat.le_refl _
  | succ n ih => exact Nat.le_of_lt (Nat.lt_of_le_of_lt ih (lt_next (addDays_valid h n)))

end Date

/-! ## Bounds and their evidence -/

/-- What a known date rests on. -/
inductive Evidence where
  /-- The act's own words give the date ('a primjenjuje se od 30.06.2026. godine'). -/
  | text (article : String) (words : String)
  /-- The gazette's record of the issue gives it (the publication day of an issue). -/
  | gazette (issue : String) (record : String)
  /-- Reckoned from another known date by a rule the text gives: `rule` says how it was counted
  ('osmog dana od dana objavljivanja' is the publication day plus eight, the day of publication not
  counted), `words` are the words of `article` that give the rule (MH-368). -/
  | reckoned (rule : String) (article : String) (words : String)
  deriving Repr

/-- The start of a window: a known date, or unknown. An unknown bound is an `OpenTerm` whose
`Holds s` reads "the bound is reached at the date of `s`"; it is opaque, so it is never proved or
refuted, only assumed. Give its `why` (which record is missing) and `decidedBy` (where the date
would be found, e.g. the gazette issue not in `corpus/`). -/
inductive Bound (S : Type) where
  | known (date : Date) (evidence : Evidence)
  | unknown (gap : OpenTerm S)

/-- The end of a window: the first day the provision no longer applies. `unrepealed` records the
check that found no repealing or amending act (which act lists, read when); it is the state of the
source history as read, not a promise that the act still applies today. -/
inductive Ends (S : Type) where
  | unrepealed (checked : String)
  | known (date : Date) (evidence : Evidence)
  | unknown (gap : OpenTerm S)

namespace Bound
variable {S : Type}

/-- The window has started by day `t` (for situation `s`). -/
def Reached : Bound S → S → Date → Prop
  | .known d _, _, t => d ≤ t
  | .unknown g, s, _ => g.Holds s

/-- The known date, if any. -/
def date? : Bound S → Option Date
  | .known d _ => some d
  | .unknown _ => none

end Bound

namespace Ends
variable {S : Type}

/-- Day `t` (for situation `s`) is before the end. -/
def Before : Ends S → S → Date → Prop
  | .unrepealed _, _, _ => True
  | .known e _, _, t => t < e
  | .unknown g, s, _ => g.Holds s

def date? : Ends S → Option Date
  | .known e _ => some e
  | _ => none

end Ends

/-! ## Validity of a provision -/

/-- The dates of one provision (or a whole act when all its provisions share them). -/
structure Validity (S : Type) where
  published : Bound S
  inForce : Bound S
  appliesFrom : Bound S
  ends : Ends S

namespace Validity
variable {S : Type}

/-- In force (entered into force and not yet ended) on day `t`. -/
def InForceAt (v : Validity S) (s : S) (t : Date) : Prop :=
  v.inForce.Reached s t ∧ v.ends.Before s t

/-- Applied on day `t`: the first day of application reached and not yet ended. This, not
`InForceAt`, decides whether a provision governs a situation. -/
def AppliesAt (v : Validity S) (s : S) (t : Date) : Prop :=
  v.appliesFrom.Reached s t ∧ v.ends.Before s t

def ordered (strict : Bool) : Option Date → Option Date → Bool
  | some a, some b => if strict then decide (a < b) else decide (a ≤ b)
  | _, _ => true

/-- The known dates are in order: published ≤ in force, and application starts before it ends.
Unknown dates are not checked. -/
def wellFormed (v : Validity S) : Bool :=
  ordered false v.published.date? v.inForce.date? &&
    ordered true v.appliesFrom.date? v.ends.date?

/-- Application starts before entry into force (retroactive application): legal only where the
constitution allows it, so worth a reviewer's look. -/
def retroactive (v : Validity S) : Bool :=
  match v.appliesFrom.date?, v.inForce.date? with
  | some a, some f => decide (a < f)
  | _, _ => false

/-- `v` ends, on a known day, no later than `w` starts, on a known day. -/
def EndsBefore (v w : Validity S) : Prop :=
  ∃ e d, v.ends.date? = some e ∧ w.appliesFrom.date? = some d ∧ e ≤ d

theorem ends_of_date {u : Ends S} {e : Date} (h : u.date? = some e) :
    ∃ ev, u = .known e ev := by
  cases u with
  | known e' ev => simp [Ends.date?] at h; exact ⟨ev, by rw [h]⟩
  | unrepealed _ => simp [Ends.date?] at h
  | unknown _ => simp [Ends.date?] at h

theorem bound_of_date {b : Bound S} {d : Date} (h : b.date? = some d) :
    ∃ ev, b = .known d ev := by
  cases b with
  | known d' ev => simp [Bound.date?] at h; exact ⟨ev, by rw [h]⟩
  | unknown _ => simp [Bound.date?] at h

/-- **Disjoint windows**: where `v` ends no later than `w` starts, no day is a day of application
of both, whatever the other bounds (known or not) say. The end day itself belongs to `w`
(half-open windows). -/
theorem not_both_apply {v w : Validity S} (h : v.EndsBefore w) (sv sw : S) (t : Date) :
    ¬ (v.ends.Before sv t ∧ w.appliesFrom.Reached sw t) := by
  obtain ⟨e, d, he, hd, hed⟩ := h
  obtain ⟨_, he'⟩ := ends_of_date he
  obtain ⟨_, hd'⟩ := bound_of_date hd
  rw [he', hd']
  intro ⟨h1, h2⟩
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h1 (Nat.le_trans hed h2))

end Validity

/-! ## Known windows: overlap check -/

/-- A window with known bounds: `[start, stop)`, `stop = none` when unrepealed. -/
structure Window where
  start : Date
  stop : Option Date

namespace Window

def Contains (w : Window) (t : Date) : Prop :=
  w.start ≤ t ∧ ∀ e, w.stop = some e → t < e

private def below (t : Date) : Option Date → Bool
  | some e => decide (t < e)
  | none => true

/-- The later of the two starts. -/
def latestStart (v w : Window) : Date := if v.start ≤ w.start then w.start else v.start

/-- Do two known windows share a day? The latest start must come before both ends. -/
def overlaps (v w : Window) : Bool :=
  below (latestStart v w) v.stop && below (latestStart v w) w.stop

private theorem below_iff (t : Date) (o : Option Date) : below t o = true ↔ ∀ e, o = some e → t < e := by
  cases o with
  | none => simp [below]
  | some e => simp [below]

private theorem latestStart_ge (v w : Window) :
    v.start ≤ latestStart v w ∧ w.start ≤ latestStart v w := by
  unfold latestStart
  by_cases h : v.start ≤ w.start
  · rw [if_pos h]; exact ⟨h, Nat.le_refl _⟩
  · rw [if_neg h]; exact ⟨Nat.le_refl _, Nat.le_of_lt (Nat.lt_of_not_le h)⟩

private theorem latestStart_le {v w : Window} {t : Date} (hv : v.start ≤ t) (hw : w.start ≤ t) :
    latestStart v w ≤ t := by
  unfold latestStart
  by_cases h : v.start ≤ w.start
  · rw [if_pos h]; exact hw
  · rw [if_neg h]; exact hv

/-- **The overlap check is exact**: `overlaps` is true just when some day lies in both windows, and
then the latest start is such a day. -/
theorem overlaps_iff (v w : Window) : v.overlaps w = true ↔ ∃ t, v.Contains t ∧ w.Contains t := by
  constructor
  · intro h
    simp only [overlaps, Bool.and_eq_true] at h
    obtain ⟨hv, hw⟩ := h
    have ⟨g1, g2⟩ := latestStart_ge v w
    exact ⟨latestStart v w, ⟨g1, (below_iff _ _).1 hv⟩, ⟨g2, (below_iff _ _).1 hw⟩⟩
  · intro ⟨t, ⟨hv1, hv2⟩, ⟨hw1, hw2⟩⟩
    have hl := latestStart_le hv1 hw1
    simp only [overlaps, Bool.and_eq_true]
    refine ⟨(below_iff _ _).2 fun e he => ?_, (below_iff _ _).2 fun e he => ?_⟩
    · exact Nat.lt_of_le_of_lt hl (hv2 e he)
    · exact Nat.lt_of_le_of_lt hl (hw2 e he)

/-- Endpoints: the first day is in the window (if the window is not empty), the end day is not. -/
theorem contains_start {w : Window} (h : ∀ e, w.stop = some e → w.start < e) : w.Contains w.start :=
  ⟨Nat.le_refl _, h⟩

theorem not_contains_stop {w : Window} {e : Date} (h : w.stop = some e) : ¬ w.Contains e :=
  fun ⟨_, h2⟩ => Nat.lt_irrefl _ (h2 e h)

/-- A successor that starts on the day its predecessor ends shares no day with it. -/
theorem not_overlaps_handover (a b : Date) (o : Option Date) :
    (⟨a, some b⟩ : Window).overlaps ⟨b, o⟩ = false := by
  apply Bool.eq_false_iff.2
  intro h
  obtain ⟨t, ⟨_, h1⟩, ⟨h2, _⟩⟩ := (overlaps_iff _ _).1 h
  exact Nat.lt_irrefl _ (Nat.lt_of_le_of_lt h2 (h1 b rfl))

end Window

namespace Validity
variable {S : Type}

/-- The known window of application, when both its bounds are known (or it is unrepealed). -/
def window? (v : Validity S) : Option Window :=
  match v.appliesFrom, v.ends with
  | .known d _, .known e _ => some ⟨d, some e⟩
  | .known d _, .unrepealed _ => some ⟨d, none⟩
  | _, _ => none

/-- Where the window is known, applying on a day is lying in the window. -/
theorem appliesAt_iff_contains {v : Validity S} {w : Window} (h : v.window? = some w) (s : S)
    (t : Date) : v.AppliesAt s t ↔ w.Contains t := by
  unfold window? at h
  unfold AppliesAt
  split at h <;> simp only [Option.some.injEq, reduceCtorEq] at h <;> subst h <;>
    rename_i hf hu <;> rw [hf, hu] <;> simp [Bound.Reached, Ends.Before, Window.Contains]

end Validity

/-! ## Dated norms -/

/-- When a norm governs a situation.

* `validity`: the provision's dates;
* `source`: where they are written (the final or transitional provisions);
* `time`: the date by which a situation falls under one version or another (the day of the
  conduct, the start of the procedure, the reporting date …), as the transitional provisions say.
  Two dated norms are compared on the same `time`;
* `carryover`: transitional clauses that keep the norm for some situations after its end
  ('postupci započeti prije … okončat će se po odredbama ranijeg propisa'), each with its source. -/
structure Temporal (S : Type) where
  validity : Validity S
  source : Source
  time : S → Date
  carryover : List (Exception S) := []

namespace Temporal
variable {S : Type}

/-- The norm governs `s`: application has started at `s`'s date, and it has not ended or a
transitional clause keeps it for `s`. -/
def Governs (τ : Temporal S) (s : S) : Prop :=
  τ.validity.appliesFrom.Reached s (τ.time s) ∧
    (τ.validity.ends.Before s (τ.time s) ∨ ∃ e ∈ τ.carryover, e.holds s)

end Temporal

namespace Norm
variable {S C : Type}

/-- The norm, governing only at the dates `τ` gives. One exception is added (with `τ.source`);
scope, deontic content and priority data stay as they are. -/
def dated (n : Norm S C) (τ : Temporal S) : Norm S C :=
  { n with exceptions := n.exceptions ++ [{ source := τ.source, holds := fun s => ¬ τ.Governs s }] }

theorem dated_applies {n : Norm S C} {τ : Temporal S} {s : S} :
    (n.dated τ).applies s ↔ n.applies s ∧ τ.Governs s := by
  constructor
  · intro ⟨hs, hall⟩
    refine ⟨⟨hs, fun e he => hall e (List.mem_append_left _ he)⟩, ?_⟩
    have := hall _ (List.mem_append_right _ (List.mem_singleton.2 rfl))
    exact Classical.not_not.1 this
  · intro ⟨⟨hs, hall⟩, hg⟩
    refine ⟨hs, fun e he => ?_⟩
    rcases List.mem_append.1 he with he | he
    · exact hall e he
    · rw [List.mem_singleton] at he; subst he; exact fun h => h hg

end Norm

section Preserved
variable {S C : Type}

/-- Dating changes no priority rule: specialis, posterior, superior and express clauses see the
same scope, source, date of enactment and clauses. -/
theorem prevailsBy_dated (β : Basis) (a b : Norm S C) (τa τb : Temporal S) :
    PrevailsBy β (a.dated τa) (b.dated τb) ↔ PrevailsBy β a b := by
  cases β <;> exact Iff.rfl

theorem settled_dated (a b : Norm S C) (τa τb : Temporal S) :
    Settled (a.dated τa) (b.dated τb) ↔ Settled a b := by
  simp only [Settled, prevailsBy_dated]

/-- Which norm is applied where both govern is decided as before; only "both govern" now includes
the dates. *Lex superior* keeps deciding without settling. -/
theorem prevails_dated (a b : Norm S C) (τa τb : Temporal S) (s : S) :
    Prevails (a.dated τa) (b.dated τb) s ↔
      Prevails a b s ∧ τa.Governs s ∧ τb.Governs s := by
  simp only [Prevails, Norm.dated_applies, prevailsBy_dated]
  constructor
  · intro ⟨⟨ha, hga⟩, ⟨hb, hgb⟩, h1, h2⟩; exact ⟨⟨ha, hb, h1, h2⟩, hga, hgb⟩
  · intro ⟨⟨ha, hb, h1, h2⟩, hga, hgb⟩; exact ⟨⟨ha, hga⟩, ⟨hb, hgb⟩, h1, h2⟩

/-- A genuine conflict of the dated norms is a genuine conflict of the norms in a situation both
govern at its date. -/
theorem genuineAt_dated (a b : Norm S C) (τa τb : Temporal S) (s : S) :
    GenuineConflictAt (a.dated τa) (b.dated τb) s ↔
      GenuineConflictAt a b s ∧ τa.Governs s ∧ τb.Governs s := by
  simp only [GenuineConflictAt, Collide, Norm.dated_applies, settled_dated]
  constructor
  · intro ⟨⟨⟨ha, hga⟩, ⟨hb, hgb⟩, hc⟩, h1, h2⟩; exact ⟨⟨⟨ha, hb, hc⟩, h1, h2⟩, hga, hgb⟩
  · intro ⟨⟨⟨ha, hb, hc⟩, h1, h2⟩, hga, hgb⟩; exact ⟨⟨⟨ha, hga⟩, ⟨hb, hgb⟩, hc⟩, h1, h2⟩

/-- Dating settles no collision across ranks: a bylaw that collides with its law while both govern is
still a genuine conflict (the bylaw is unlawful there), and *lex superior* still names the law to apply
(`prevails_dated`). -/
theorem unsettled_dated_of_rank_ne {a b : Norm S C} (τa τb : Temporal S)
    (hne : a.source.rank ≠ b.source.rank) (hya : ¬ a.yields b.source) (hyb : ¬ b.yields a.source) :
    ¬ Settled (a.dated τa) (b.dated τb) ∧ ¬ Settled (b.dated τb) (a.dated τa) := by
  rw [settled_dated, settled_dated]
  exact unsettled_of_rank_ne hne hya hyb

/-! ## Disjoint windows cannot collide -/

/-- Where `τa`'s window ends no later than `τb`'s starts, both read on the same date of the
situation, and no transitional clause of `a` keeps it for the situation, the two never govern the
same situation. -/
theorem not_both_govern {τa τb : Temporal S} (h : τa.validity.EndsBefore τb.validity)
    (ht : ∀ s, τa.time s = τb.time s) {s : S} (hc : ∀ e ∈ τa.carryover, ¬ e.holds s) :
    ¬ (τa.Governs s ∧ τb.Governs s) := by
  intro ⟨⟨_, hu⟩, ⟨hb, _⟩⟩
  rcases hu with hu | ⟨e, he, hh⟩
  · rw [ht s] at hu; exact Validity.not_both_apply h s s (τb.time s) ⟨hu, hb⟩
  · exact hc e he hh

/-- **Disjoint windows generate no collision**: whatever the two norms say, they collide in no
situation without a carry-over clause of the earlier one. -/
theorem not_collide_of_endsBefore {a b : Norm S C} {τa τb : Temporal S}
    (h : τa.validity.EndsBefore τb.validity) (ht : ∀ s, τa.time s = τb.time s) {s : S}
    (hc : ∀ e ∈ τa.carryover, ¬ e.holds s) : ¬ Collide (a.dated τa) (b.dated τb) s := by
  intro ⟨ha, hb, _⟩
  exact not_both_govern h ht hc ⟨(Norm.dated_applies.1 ha).2, (Norm.dated_applies.1 hb).2⟩

/-- So they are in no genuine conflict, in either order, when the earlier norm has no carry-over
clause. The proof uses only the known end of one and the known start of the other. -/
theorem not_genuine_of_endsBefore {a b : Norm S C} {τa τb : Temporal S}
    (h : τa.validity.EndsBefore τb.validity) (ht : ∀ s, τa.time s = τb.time s)
    (hc : τa.carryover = []) :
    ¬ GenuineConflict (a.dated τa) (b.dated τb) ∧ ¬ GenuineConflict (b.dated τb) (a.dated τa) := by
  have hc' : ∀ s, ∀ e ∈ τa.carryover, ¬ e.holds s := by intro s e he; rw [hc] at he; cases he
  refine ⟨fun ⟨s, hg, _⟩ => not_collide_of_endsBefore h ht (hc' s) hg, fun ⟨s, ⟨hb, ha, _⟩, _⟩ => ?_⟩
  exact not_both_govern h ht (hc' s) ⟨(Norm.dated_applies.1 ha).2, (Norm.dated_applies.1 hb).2⟩

/-- A carry-over clause keeps a norm governing after its end for the situations it names (if
application had started at their date). -/
theorem governs_of_carryover {τ : Temporal S} {s : S} {e : Exception S} (he : e ∈ τ.carryover)
    (hh : e.holds s) (hr : τ.validity.appliesFrom.Reached s (τ.time s)) : τ.Governs s :=
  ⟨hr, Or.inr ⟨e, he, hh⟩⟩

end Preserved

end BihLaw
