import BihLaw.Core
import BihLaw.Defeasible

/-!
# BihLaw.Patterns.Numeric: proof templates for numerical defects (MH-350)

Reusable definitions and lemmas for the numerical shapes that recur among the findings: an amount or
deadline fixed by classes of a measure (fees by estimated value), a threshold both classes take or
neither takes, a floor and a ceiling on one quantity, two ceilings, a permitted period against a
required one. Adapted from Lexifina's `Logic.Schemes.Boundary` and `Logic.Schemes.Figures` (vendored in
`vendor/lexifina/`, bridged in `vendor/LexifinaCompat.lean`), but stated over `BihLaw.Norm`, so a
template's result is the `Collide` / `GenuineConflict` of `BihLaw.Defeasible`, with exceptions and
priority data unchanged. `docs/patterns.md` says which slots a session fills and how to cite.

What the templates decide and what they do not:

* **Units.** A quantity is a whole number of one unit (`QUnit`): fening for money (1 KM = 100 fening,
  so "800.001,00 KM" is exact), calendar days, working days, months, years, basis points (0,01 %) for
  percentages, or a count. `Qty u` carries its unit in its type, so a working-day deadline cannot be
  compared with a calendar-day one: that needs a calendar (holidays, the day a period starts), which
  nothing here models. Two units are never converted except KM to fening (`km`).
* **Ends of a class.** "do x" read as inclusive is a reading, not a fact: `Upper.atMost` says so where it
  is used; "manja od x" is `Upper.below`. Whether the classes meet, overlap or leave a hole depends on
  the reading and on the unit (`Band.gap_between`: whole-KM classes "do 50.000,00" and "od 50.001,00"
  leave 50 000,50 KM in neither).
* **Ceilings are not conflicts.** Two maximum deadlines or two maximum amounts never make two duties
  collide (`not_clash_atMost_atMost`); nor do two floors, or a floor below a ceiling. Only a floor above
  a ceiling, two different exact values, two disjoint ranges, or a permission reaching past a duty's
  limit do.
* **A collision is not yet a defect.** The templates give `Deontic.Clash` and `Collide`; whether the
  collision is genuine is still decided by `BihLaw.Defeasible` (exceptions, specialis, posterior,
  express clauses, rank). `genuine_of_one_act` packages the common case of one act's classes whose
  conditions cross.
-/

namespace BihLaw.Patterns

open BihLaw

/-! ## Units and quantities -/

/-- The unit a quantity is counted in. Each is the smallest unit the provisions use, so every figure
they print is a whole number of it. -/
inductive QUnit where
  /-- money: 1/100 KM ("1.200,00 KM" is 120 000) -/
  | fening
  /-- a period in calendar days ("u roku od 15 dana") -/
  | calendarDay
  /-- a period in working days ("osam radnih dana"); not convertible to calendar days here -/
  | workingDay
  | month
  | year
  /-- a rate in 1/100 of a percent ("25 %" is 2 500, "0,50 %" is 50) -/
  | basisPoint
  /-- a number of persons, companies, items -/
  | count
  deriving DecidableEq, Repr

/-- A whole number of unit `u`. Quantities of different units have different types. -/
structure Qty (u : QUnit) where
  val : Nat
  deriving DecidableEq, Repr

namespace Qty

variable {u : QUnit}

instance : LE (Qty u) := ⟨fun a b => a.val ≤ b.val⟩
instance : LT (Qty u) := ⟨fun a b => a.val < b.val⟩
instance (a b : Qty u) : Decidable (a ≤ b) := inferInstanceAs (Decidable (a.val ≤ b.val))
instance (a b : Qty u) : Decidable (a < b) := inferInstanceAs (Decidable (a.val < b.val))

@[simp] theorem le_def {a b : Qty u} : a ≤ b ↔ a.val ≤ b.val := Iff.rfl
@[simp] theorem lt_def {a b : Qty u} : a < b ↔ a.val < b.val := Iff.rfl

theorem ext_iff' {a b : Qty u} : a = b ↔ a.val = b.val := by
  cases a; cases b; simp

theorem ne_of_val_ne {a b : Qty u} (h : a.val ≠ b.val) : a ≠ b := fun e => h (congrArg val e)

end Qty

/-- An amount in KM and fening, as printed: `km 800001` is "800.001,00 KM", `km 0 50` is "0,50 KM". -/
def km (whole : Nat) (fen : Nat := 0) : Qty .fening := ⟨whole * 100 + fen⟩

/-- A period of calendar days. -/
def days (n : Nat) : Qty .calendarDay := ⟨n⟩

/-- A period of working days. -/
def workingDays (n : Nat) : Qty .workingDay := ⟨n⟩

/-- A percentage given in hundredths of a percent: `pct 25` is 25 %, `pct 0 50` is 0,50 %. -/
def pct (whole : Nat) (hundredths : Nat := 0) : Qty .basisPoint := ⟨whole * 100 + hundredths⟩

/-! ## Bands: the classes of a measure -/

/-- The lower end of a class, as the article words it. -/
inductive Lower (u : QUnit) where
  /-- no lower end ("do 50.000,00 KM" alone) -/
  | none
  /-- inclusive: "od x", "jednaka ili veća od x", "najmanje x", "ne manje od x" -/
  | atLeast (x : Qty u)
  /-- exclusive: "veća od x", "preko x", "više od x" -/
  | above (x : Qty u)
  deriving DecidableEq, Repr

/-- The upper end of a class, as the article words it. -/
inductive Upper (u : QUnit) where
  /-- no upper end ("jednaka ili veća od x" alone) -/
  | none
  /-- inclusive: "najviše x", "ne veća od x", and "do x" where read so (a reading: say why) -/
  | atMost (x : Qty u)
  /-- exclusive: "manja od x", "ispod x", "do x" where read so -/
  | below (x : Qty u)
  deriving DecidableEq, Repr

def Lower.Admits {u : QUnit} : Lower u → Qty u → Prop
  | .none, _ => True
  | .atLeast x, q => x ≤ q
  | .above x, q => x < q

def Upper.Admits {u : QUnit} : Upper u → Qty u → Prop
  | .none, _ => True
  | .atMost x, q => q ≤ x
  | .below x, q => q < x

instance {u : QUnit} (l : Lower u) (q : Qty u) : Decidable (l.Admits q) := by
  cases l <;> unfold Lower.Admits <;> infer_instance

instance {u : QUnit} (h : Upper u) (q : Qty u) : Decidable (h.Admits q) := by
  cases h <;> unfold Upper.Admits <;> infer_instance

/-- A class of a measure: the values between its two ends. -/
structure Band (u : QUnit) where
  lower : Lower u := .none
  upper : Upper u := .none
  deriving DecidableEq, Repr

namespace Band

variable {u : QUnit}

def Contains (b : Band u) (q : Qty u) : Prop := b.lower.Admits q ∧ b.upper.Admits q

instance (b : Band u) (q : Qty u) : Decidable (b.Contains q) := inferInstanceAs (Decidable (_ ∧ _))

/-- Two classes meet at a value both contain. -/
def Overlap (b c : Band u) : Prop := ∃ q, b.Contains q ∧ c.Contains q

/-- No value is in both classes. -/
def Disjoint (b c : Band u) : Prop := ∀ q, b.Contains q → ¬ c.Contains q

/-- A **closed split** at `x`: a class ending "do x" read inclusive (or "najviše x") and one beginning
"od x" / "jednaka ili veća od x" both contain `x`. Lexifina `Logic.Boundary.closed_contradiction`. -/
theorem closed_split_overlap (lo : Lower u) (hi : Upper u) (x : Qty u)
    (hlo : lo.Admits x) (hhi : hi.Admits x) :
    (Band.mk lo (.atMost x)).Contains x ∧ (Band.mk (.atLeast x) hi).Contains x :=
  ⟨⟨hlo, Nat.le_refl _⟩, ⟨Nat.le_refl _, hhi⟩⟩

/-- A **strict split** at `x`: "manja od x" and "veća od x" both leave `x` out, a hole.
Lexifina `Logic.Boundary.strict_gap`. -/
theorem strict_split_gap (lo : Lower u) (hi : Upper u) (x : Qty u) :
    ¬ (Band.mk lo (.below x)).Contains x ∧ ¬ (Band.mk (.above x) hi).Contains x :=
  ⟨fun h => Nat.lt_irrefl _ h.2, fun h => Nat.lt_irrefl _ h.1⟩

/-- A hole between classes "do x" and "od y" with `x < q < y`: `q` is in neither. With whole-KM
figures counted in fening, "do 50.000,00" and "od 50.001,00" leave 50 000,01 – 50 000,99 KM out; in
whole KM they are adjacent. Which unit the measure takes is a reading of the article. -/
theorem gap_between (lo : Lower u) (hi : Upper u) {x y q : Qty u} (hxq : x < q) (hqy : q < y) :
    ¬ (Band.mk lo (.atMost x)).Contains q ∧ ¬ (Band.mk (.atLeast y) hi).Contains q := by
  simp only [Qty.lt_def] at hxq hqy
  refine ⟨fun h => ?_, fun h => ?_⟩
  · have : q.val ≤ x.val := h.2
    omega
  · have : y.val ≤ q.val := h.1
    omega

/-- The repaired **adjacent split**: "do x" (inclusive) and "od x+1" in the measure's unit never meet. -/
theorem adjacent_disjoint (lo : Lower u) (hi : Upper u) (x : Qty u) :
    Disjoint (Band.mk lo (.atMost x)) (Band.mk (.atLeast ⟨x.val + 1⟩) hi) := by
  intro q h₁ h₂
  have a : q.val ≤ x.val := h₁.2
  have b : x.val + 1 ≤ q.val := h₂.1
  omega

/-- … and leave no hole: every value is at most `x` or at least `x+1`. -/
theorem adjacent_cover (x q : Qty u) :
    (Upper.atMost x).Admits q ∨ (Lower.atLeast (⟨x.val + 1⟩ : Qty u)).Admits q := by
  show q.val ≤ x.val ∨ x.val + 1 ≤ q.val
  omega

/-- The repaired **half-open split**: "manja od x" and "od x" never meet … -/
theorem halfOpen_disjoint (lo : Lower u) (hi : Upper u) (x : Qty u) :
    Disjoint (Band.mk lo (.below x)) (Band.mk (.atLeast x) hi) := by
  intro q h₁ h₂
  have a : q.val < x.val := h₁.2
  have b : x.val ≤ q.val := h₂.1
  omega

/-- … and leave no hole. -/
theorem halfOpen_cover (x q : Qty u) : (Upper.below x).Admits q ∨ (Lower.atLeast x).Admits q := by
  show q.val < x.val ∨ x.val ≤ q.val
  omega

end Band

/-! ## Class rules: a fixed outcome for each class of a measure -/

/-- The slots of a provision that fixes one outcome (a fee, a deadline, a rate) for the situations
whose measure lies in a class: "11.250,00 KM za procijenjenu vrijednost nabavke od 800.001,00 KM do
9.000.000,00 KM".

* `source`, `enacted`: as for any `Norm`.
* `conditions`: every other condition of the article and of the definitions it relies on.
* `measure`: the quantity the class is about, read from the situation (the estimated value).
* `band`: the class, its ends worded as in the article.
* `exceptions`: carve-outs written elsewhere (`Exception`), not folded into `conditions`.
* `outcome`: the value fixed ("u iznosu od", "u roku od"): the only compliant conduct. -/
structure ClassRule (S : Type) (u v : QUnit) where
  source : Source
  enacted : Nat := 0
  conditions : S → Prop := fun _ => True
  measure : S → Qty u
  band : Band u
  exceptions : List (Exception S) := []
  outcome : Qty v

namespace ClassRule

variable {S : Type} {u v : QUnit}

/-- The provision as a `Norm`: a duty whose only compliant conduct is the outcome, with no clause on
priority (set `yields`/`overrides` on the result only from a clause you read). -/
def toNorm (r : ClassRule S u v) : Norm S (Qty v) :=
  { source := r.source, enacted := r.enacted,
    scope := fun s => r.conditions s ∧ r.band.Contains (r.measure s),
    exceptions := r.exceptions,
    deontic := .duty fun _ c => c = r.outcome }

theorem applies_of {r : ClassRule S u v} {s : S} (hc : r.conditions s)
    (hb : r.band.Contains (r.measure s)) (hx : ∀ e ∈ r.exceptions, ¬ e.holds s) :
    r.toNorm.applies s :=
  ⟨⟨hc, hb⟩, hx⟩

/-- Two class rules both governing `s` with different outcomes collide there (Lexifina
`Logic.Figures.contradiction`). -/
theorem collide {a b : ClassRule S u v} {s : S} (ha : a.toNorm.applies s) (hb : b.toNorm.applies s)
    (hne : a.outcome ≠ b.outcome) : Collide a.toNorm b.toNorm s :=
  ⟨ha, hb, fun _ h => hne (Eq.trans (Eq.symm h.1) h.2)⟩

/-- Class rules on the same measure whose classes are disjoint never collide (the repaired control). -/
theorem not_collide_of_disjoint {a b : ClassRule S u v} (hm : ∀ s, a.measure s = b.measure s)
    (hd : a.band.Disjoint b.band) (s : S) : ¬ Collide a.toNorm b.toNorm s := by
  intro h
  have hb := h.2.1.1.2
  rw [← hm s] at hb
  exact hd _ h.1.1.2 hb

/-- Class rules with the same outcome never collide, however their classes overlap. -/
theorem not_collide_of_same_outcome {a b : ClassRule S u v} (he : a.outcome = b.outcome) (s : S) :
    ¬ Collide a.toNorm b.toNorm s :=
  fun h => h.2.2 a.outcome ⟨rfl, he⟩

end ClassRule

/-! ## Limits on one quantity: exact values, floors, ceilings, ranges -/

section Limits

variable {S : Type} {u : QUnit}

/-- A duty fixing the value: "u iznosu od v", "u roku od v dana" read as the one value due. -/
def exactly (v : S → Qty u) : Deontic S (Qty u) := .duty fun s c => c = v s

/-- A floor: "najmanje", "ne manje od", "ne kraći od". -/
def atLeast (lo : S → Qty u) : Deontic S (Qty u) := .duty fun s c => lo s ≤ c

/-- A ceiling: "najviše", "ne veći od", "najkasnije u roku od" (a maximum deadline is a ceiling on
the day the act is done). -/
def atMost (hi : S → Qty u) : Deontic S (Qty u) := .duty fun s c => c ≤ hi s

/-- A range: "od lo do hi" (a fine "od 2.000 do 8.000 KM"). -/
def within (lo hi : S → Qty u) : Deontic S (Qty u) := .duty fun s c => lo s ≤ c ∧ c ≤ hi s

/-- A permitted period: the addressee may act up to `hi` ("može podnijeti … u roku od 15 dana":
lodged on day 15 it is still in time). -/
def mayUpTo (hi : S → Qty u) : Deontic S (Qty u) := .permission fun s c => c ≤ hi s

/-- Clashes are symmetric. -/
theorem clash_comm {C : Type} (d e : Deontic S C) (s : S) : Deontic.Clash d e s ↔ Deontic.Clash e d s := by
  cases d <;> cases e <;> simp only [Deontic.Clash] <;>
    first
    | exact Iff.rfl
    | exact ⟨fun h c hc => h c ⟨hc.2, hc.1⟩, fun h c hc => h c ⟨hc.2, hc.1⟩⟩

/-- Two different exact values clash. -/
theorem clash_exactly {v w : S → Qty u} {s : S} (h : v s ≠ w s) : Deontic.Clash (exactly v) (exactly w) s :=
  fun _ hc => h (Eq.trans (Eq.symm hc.1) hc.2)

/-- A floor above a ceiling: no value meets both (an incompatible lower and upper limit). -/
theorem clash_atLeast_atMost {lo hi : S → Qty u} {s : S} (h : hi s < lo s) :
    Deontic.Clash (atLeast lo) (atMost hi) s := by
  intro c ⟨h₁, h₂⟩
  have a : (lo s).val ≤ c.val := h₁
  have b : c.val ≤ (hi s).val := h₂
  have d : (hi s).val < (lo s).val := h
  omega

/-- A floor at or below the ceiling: the floor itself meets both (repaired control). -/
theorem not_clash_atLeast_atMost {lo hi : S → Qty u} {s : S} (h : lo s ≤ hi s) :
    ¬ Deontic.Clash (atLeast lo) (atMost hi) s :=
  fun hc => hc (lo s) ⟨Nat.le_refl _, h⟩

/-- **Two ceilings never clash**: the lower one meets both. Two maximum deadlines (seven days and 15
days to notify) or two maximum amounts are not a conflict between duties. -/
theorem not_clash_atMost_atMost (h₁ h₂ : S → Qty u) (s : S) :
    ¬ Deontic.Clash (atMost h₁) (atMost h₂) s := by
  intro hc
  apply hc ⟨0⟩
  exact ⟨Nat.zero_le _, Nat.zero_le _⟩

/-- **Two floors never clash**: the higher one meets both. -/
theorem not_clash_atLeast_atLeast (l₁ l₂ : S → Qty u) (s : S) :
    ¬ Deontic.Clash (atLeast l₁) (atLeast l₂) s := by
  intro hc
  apply hc ⟨(l₁ s).val + (l₂ s).val⟩
  exact ⟨Nat.le_add_right _ _, Nat.le_add_left _ _⟩

/-- Two ranges clash exactly when no value lies in both: one ends below the other's start, or one is
empty. Overlapping ranges (fines of 2.000–8.000 KM and 1.500–6.000 KM) do not clash. -/
theorem clash_within_iff (l₁ h₁ l₂ h₂ : S → Qty u) (s : S) :
    Deontic.Clash (within l₁ h₁) (within l₂ h₂) s ↔
      (h₁ s < l₂ s ∨ h₂ s < l₁ s ∨ h₁ s < l₁ s ∨ h₂ s < l₂ s) := by
  simp only [Qty.lt_def]
  constructor
  · intro hc
    apply Classical.byContradiction
    intro hn
    apply hc ⟨max (l₁ s).val (l₂ s).val⟩
    show ((l₁ s).val ≤ max (l₁ s).val (l₂ s).val ∧ max (l₁ s).val (l₂ s).val ≤ (h₁ s).val) ∧
      ((l₂ s).val ≤ max (l₁ s).val (l₂ s).val ∧ max (l₁ s).val (l₂ s).val ≤ (h₂ s).val)
    omega
  · intro h c ⟨⟨a₁, b₁⟩, ⟨a₂, b₂⟩⟩
    have : (l₁ s).val ≤ c.val := a₁
    have : c.val ≤ (h₁ s).val := b₁
    have : (l₂ s).val ≤ c.val := a₂
    have : c.val ≤ (h₂ s).val := b₂
    omega

/-- A permitted period longer than a required one clashes with it: acting on the last permitted day
is allowed by one and late under the other. -/
theorem clash_mayUpTo_atMost {hp hd : S → Qty u} {s : S} (h : hd s < hp s) :
    Deontic.Clash (mayUpTo hp) (atMost hd) s := by
  refine ⟨hp s, Nat.le_refl _, fun hle => ?_⟩
  have a : (hp s).val ≤ (hd s).val := hle
  have b : (hd s).val < (hp s).val := h
  omega

/-- A permitted period no longer than the required one does not clash with it. -/
theorem not_clash_mayUpTo_atMost {hp hd : S → Qty u} {s : S} (h : hp s ≤ hd s) :
    ¬ Deontic.Clash (mayUpTo hp) (atMost hd) s := by
  intro ⟨c, hc, hn⟩
  apply hn
  show c.val ≤ (hd s).val
  have a : c.val ≤ (hp s).val := hc
  have b : (hp s).val ≤ (hd s).val := h
  omega

end Limits

/-! ## From a collision to a genuine conflict, and back -/

section Genuine

variable {S C : Type}

/-- The common case of one act: two norms of the same act, with no clause on priority, collide in
`s`, and their conditions cross (`t₁` falls only under `a`, `t₂` only under `b`). Then the conflict is
genuine (`unsettled_within_act_of_incomparable`). Norms made by `ClassRule.toNorm` have no clauses,
so the last four arguments are `fun _ h => h`. -/
theorem genuine_of_one_act {a b : Norm S C} {s : S} (hc : Collide a b s)
    (hact : a.source.act = b.source.act)
    {t₁ t₂ : S} (h₁a : a.scope t₁) (h₁b : ¬ b.scope t₁) (h₂b : b.scope t₂) (h₂a : ¬ a.scope t₂)
    (hya : ∀ src, ¬ a.yields src) (hyb : ∀ src, ¬ b.yields src)
    (hoa : ∀ src, ¬ a.overrides src) (hob : ∀ src, ¬ b.overrides src) :
    GenuineConflict a b :=
  ⟨s, hc, unsettled_within_act_of_incomparable hact
    (not_moreSpecific_of h₁a h₁b) (not_moreSpecific_of h₂b h₂a) hya hyb hoa hob⟩

/-- The other case of one act: two norms of the same act with the same conditions (a floor and a
ceiling on one payment, two deadlines for one step), no clause on priority, collide in `s`: genuine
(`unsettled_within_act`). -/
theorem genuine_of_one_act_same_scope {a b : Norm S C} {s : S} (hc : Collide a b s)
    (hord : SameOrder a b) (hact : a.source.act = b.source.act) (hscope : ∀ t, a.scope t ↔ b.scope t)
    (hya : ∀ src, ¬ a.yields src) (hyb : ∀ src, ¬ b.yields src)
    (hoa : ∀ src, ¬ a.overrides src) (hob : ∀ src, ¬ b.overrides src) :
    GenuineConflict a b :=
  ⟨s, hc, unsettled_within_act hord hact hscope hya hyb hoa hob⟩

/-- Norms whose contents never clash are never in a genuine conflict (the controls: two ceilings,
a floor below a ceiling, overlapping ranges, disjoint classes). -/
theorem not_genuine_of_no_clash {a b : Norm S C} (h : ∀ s, ¬ Deontic.Clash a.deontic b.deontic s) :
    ¬ GenuineConflict a b :=
  fun ⟨s, hc, _⟩ => h s hc.2.2

/-- Norms that never collide are never in a genuine conflict. -/
theorem not_genuine_of_no_collide {a b : Norm S C} (h : ∀ s, ¬ Collide a b s) :
    ¬ GenuineConflict a b :=
  fun ⟨s, hc, _⟩ => h s hc

end Genuine

end BihLaw.Patterns
