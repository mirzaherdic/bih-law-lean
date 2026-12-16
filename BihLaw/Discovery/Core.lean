import BihLaw.Threshold
import BihLaw.Search

/-!
# BihLaw.Discovery.Core

MH-355 (Lexifina 9): the pieces the deterministic discovery pilot adds on top of the threshold grid
(`BihLaw.Threshold`, MH-351). The pilot's schedules are written as structured data
(`scripts/discovery/schedules/*.json`, each field linked to a verbatim quote of the article), and
`scripts/discovery/run.py` generates one module per schedule (`BihLaw/Discovery/<Id>.lean`) in which
every search answer is a theorem proved by `decide`. This module holds what those modules share:

* **unreachable rules** and **inclusion between conditions**, both decided on the grid by asking for
  the gaps of a probe schedule: a condition `c` no value meets has no gap in the schedule with no rules
  (`unreachable_of_none`); `c` implies `d` for every value when the one-rule schedule `[d]` has no gap
  on `c` (`implies_of_none`). The second gives *lex specialis* (`MoreSpecific`) between two norms of
  one act without a hand-chosen proof; a gap point refutes it (`not_moreSpecific_of_witness`).
* `plain`: a duty with no exceptions written elsewhere whose conditions are one threshold condition,
  as a `ThresholdNorm` (the generated modules use it for every rule they model).

Nothing here is a finding. A grid entry stays a `Candidate`; certification still needs the
independent cross-check (`docs/method.md`, "Threshold-grid search", "Deterministic discovery").
-/

namespace BihLaw.Discovery

open BihLaw.Threshold

/-- A schedule used only to ask the grid a question: the given measures and rules, no outcomes that
clash. -/
def probe (ms : List Measure) (rules : List Condition) : Schedule Unit :=
  ⟨ms, rules.map fun c => ⟨"", c, .fixed ()⟩, fun _ _ => false⟩

/-- **Unreachable for every value.** If the schedule with no rules has no gap on `c`, no value of the
measures meets `c`. -/
theorem unreachable_of_none {ms : List Measure} {c : Condition} {limit : Nat}
    (h : checkGaps (probe ms []) c limit = .none) : ∀ x, ¬ c.Holds x := by
  intro x hx
  obtain ⟨r, hr, _⟩ := Schedule.checkGaps_none h x hx
  cases hr

/-- **Reachable.** A gap point of the schedule with no rules meets `c`. -/
theorem reachable_of_found {ms : List Measure} {c : Condition} {limit : Nat} {vs : List (List Nat)}
    (h : checkGaps (probe ms []) c limit = .found vs) {v : List Nat} (hv : v ∈ vs) :
    c.Holds (Logic.vecFun v) :=
  (Schedule.checkGaps_found h hv).1

/-- **Inclusion for every value.** If the one-rule schedule `[d]` has no gap on `c`, every value that
meets `c` meets `d`. -/
theorem implies_of_none {ms : List Measure} {c d : Condition} {limit : Nat}
    (h : checkGaps (probe ms [d]) c limit = .none) : ∀ x, c.Holds x → d.Holds x := by
  intro x hx
  obtain ⟨r, hr, _, _, hw⟩ := Schedule.checkGaps_none h x hx
  simp only [probe, List.map_cons, List.map_nil, List.mem_singleton] at hr
  subst hr
  exact hw

/-- **Not included.** A gap point of the one-rule schedule `[d]` on `c` meets `c` and not `d`. -/
theorem not_implies_of_found {ms : List Measure} {c d : Condition} {limit : Nat}
    {vs : List (List Nat)} (h : checkGaps (probe ms [d]) c limit = .found vs) {v : List Nat}
    (hv : v ∈ vs) : c.Holds (Logic.vecFun v) ∧ ¬ d.Holds (Logic.vecFun v) := by
  obtain ⟨hc, hn⟩ := Schedule.checkGaps_found h hv
  exact ⟨hc, hn ⟨"", d, .fixed ()⟩ (by simp [probe])⟩

section Norms

variable {S C Out : Type}

/-- A duty of one article whose conditions are exactly the threshold condition `when` on the measures
`R` reads, with no exception written elsewhere, making lawful what the outcome `out` allows. -/
def plain (O : Outcomes Out C) (R : Reading S) (src : Source) (when : Condition) (out : Out) :
    ThresholdNorm S C Out O R where
  norm := { source := src, scope := fun s => when.Holds (R.read s),
            deontic := .duty fun _ c => O.lawful out c }
  when := when
  out := out
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

variable {O : Outcomes Out C} {R : Reading S}

/-- *Lex specialis* from the grid: if `a`'s condition implies `b`'s for every value, and some
situation meets `b`'s and not `a`'s, then `a` is more specific. -/
theorem moreSpecific_of_grid {src₁ src₂ : Source} {c d : Condition} {o₁ o₂ : Out}
    (hin : ∀ x, c.Holds x → d.Holds x) (t : S) (ht : d.Holds (R.read t)) (hnt : ¬ c.Holds (R.read t)) :
    MoreSpecific (plain O R src₁ c o₁).norm (plain O R src₂ d o₂).norm :=
  ⟨fun _ h => hin _ h, t, ht, hnt⟩

/-- A situation that meets `a`'s condition and not `b`'s: `a` is not more specific than `b`. -/
theorem not_moreSpecific_of_witness {src₁ src₂ : Source} {c d : Condition} {o₁ o₂ : Out}
    (t : S) (ht : c.Holds (R.read t)) (hnt : ¬ d.Holds (R.read t)) :
    ¬ MoreSpecific (plain O R src₁ c o₁).norm (plain O R src₂ d o₂).norm :=
  fun h => hnt (h.1 t ht)

end Norms

/-! ## Finite features (MH-374)

Yes/no flags and small categories (the value of the procurement unknown; an institution of BiH; works
against goods and services) are **not** measures: a feature is a field of a finite type `F` (a structure
of `Bool`s and small inductives), never a 0/1 number. A rule's conditions are a list of alternatives,
each a test on the features and a threshold condition on the measures. The search runs one threshold
grid per feature assignment (`FSchedule.at`); over an `Enumeration F` (a list with a proof that it holds
every assignment) the answers hold for every assignment and every value (`consistent_of_none`,
`complete_of_none`, `unreachable_of_none'`, `implies_of_none'`), and every `found` entry is real
(`collide_of_found'`, `gap_of_found'`, `reachable_of_found'`, `not_implies_of_found'`). -/

/-- Any of the conditions holds (none for the empty list). -/
def anyOf : List Condition → Condition
  | [] => .not .always
  | c :: cs => .or c (anyOf cs)

theorem holds_anyOf {x : Nat → Nat} : ∀ {cs : List Condition}, (anyOf cs).Holds x ↔ ∃ c ∈ cs, c.Holds x
  | [] => by simp [anyOf, Condition.Holds]
  | c :: cs => by simp [anyOf, Condition.Holds, holds_anyOf]

section Features

variable {F Out : Type}

/-- One alternative of a rule's conditions: a test on the features and a threshold condition. -/
structure Alt (F : Type) where
  given : F → Bool
  when : Condition

/-- A rule with a fixed outcome whose conditions are alternatives (read with 'ili'/'kao i'). -/
structure FRule (F Out : Type) where
  cite : String
  alts : List (Alt F)
  out : Out

namespace FRule

/-- The rule's conditions hold for the feature values `f` and the measures `x`. -/
def Holds (r : FRule F Out) (f : F) (x : Nat → Nat) : Prop :=
  ∃ a ∈ r.alts, a.given f = true ∧ a.when.Holds x

instance (r : FRule F Out) (f : F) (x : Nat → Nat) : Decidable (r.Holds f x) := by
  unfold Holds; infer_instance

/-- The threshold condition the rule has once the features are fixed to `f`. -/
def cond (r : FRule F Out) (f : F) : Condition :=
  anyOf ((r.alts.filter fun a => a.given f).map Alt.when)

theorem holds_cond (r : FRule F Out) (f : F) (x : Nat → Nat) : (r.cond f).Holds x ↔ r.Holds f x := by
  simp only [cond, holds_anyOf, Holds, List.mem_map, List.mem_filter]
  constructor
  · rintro ⟨_, ⟨a, ⟨ha, hg⟩, rfl⟩, hw⟩
    exact ⟨a, ha, hg, hw⟩
  · rintro ⟨a, ha, hg, hw⟩
    exact ⟨_, ⟨a, ⟨ha, hg⟩, rfl⟩, hw⟩

/-- The rule as a threshold rule under the feature values `f`. -/
def «at» (r : FRule F Out) (f : F) : Rule Out := ⟨r.cite, r.cond f, .fixed r.out⟩

/-- The rule with exceptions `exs` (tests on the features) taken out of every alternative. -/
def minus (r : FRule F Out) (exs : List (F → Bool)) : FRule F Out :=
  { r with alts := r.alts.map fun a => ⟨fun f => a.given f && !(exs.any fun e => e f), a.when⟩ }

theorem holds_minus (r : FRule F Out) (exs : List (F → Bool)) (f : F) (x : Nat → Nat) :
    (r.minus exs).Holds f x ↔ r.Holds f x ∧ ∀ e ∈ exs, e f = false := by
  have key : (exs.any fun e => e f) = false ↔ ∀ e ∈ exs, e f = false := by simp
  constructor
  · rintro ⟨_, hm, hg, hw⟩
    obtain ⟨a, ha, rfl⟩ := List.mem_map.1 hm
    simp only [Bool.and_eq_true, Bool.not_eq_true'] at hg
    exact ⟨⟨a, ha, hg.1, hw⟩, key.1 hg.2⟩
  · rintro ⟨⟨a, ha, hg, hw⟩, hn⟩
    refine ⟨_, List.mem_map_of_mem _ ha, ?_, hw⟩
    simp only [Bool.and_eq_true, Bool.not_eq_true']
    exact ⟨hg, key.2 hn⟩

end FRule

/-- Rules over declared measures and a finite feature type. -/
structure FSchedule (F Out : Type) where
  measures : List Measure
  rules : List (FRule F Out)
  clash : Out → Out → Bool

namespace FSchedule

variable (sch : FSchedule F Out)

/-- The threshold schedule under one feature assignment. -/
def «at» (f : F) : Schedule Out := ⟨sch.measures, sch.rules.map (FRule.at · f), sch.clash⟩

/-- **No overlap** for every feature assignment and every value. -/
def Consistent : Prop :=
  ∀ (f : F) (x : Nat → Nat) (r₁ r₂ : FRule F Out), r₁ ∈ sch.rules → r₂ ∈ sch.rules →
    r₁.Holds f x → r₂.Holds f x → sch.clash r₁.out r₂.out = false

/-- **No gap on `dom`** (a condition on the measures) for every feature assignment. -/
def Complete (dom : Condition) : Prop :=
  ∀ (f : F) (x : Nat → Nat), dom.Holds x → ∃ r ∈ sch.rules, r.Holds f x

variable {sch}

theorem mem_at {f : F} {r : Rule Out} (h : r ∈ (sch.at f).rules) : ∃ q ∈ sch.rules, r = q.at f := by
  obtain ⟨q, hq, rfl⟩ := List.mem_map.1 h
  exact ⟨q, hq, rfl⟩

/-- **Verified for every assignment and value**: the overlap check answers `none` on every assignment
of an enumeration. -/
theorem consistent_of_none {limit : Nat} (E : BihLaw.Search.Enumeration F)
    (h : ∀ f ∈ E.all, checkOverlaps (sch.at f) limit = .none) : sch.Consistent := by
  intro f x r₁ r₂ h₁ h₂ w₁ w₂
  exact Schedule.checkOverlaps_none (h f (E.complete f)) x (r₁.at f) (r₂.at f) r₁.out r₂.out
    (List.mem_map_of_mem _ h₁) (List.mem_map_of_mem _ h₂) rfl rfl
    ((r₁.holds_cond f x).2 w₁) ((r₂.holds_cond f x).2 w₂)

/-- **A grid entry under an assignment is real.** -/
theorem collide_of_found' {f : F} {limit : Nat} {es : List (List Nat × String × String)}
    (h : checkOverlaps (sch.at f) limit = .found es) {v : List Nat} {c₁ c₂ : String} (hv : (v, c₁, c₂) ∈ es) :
    ∃ r₁ ∈ sch.rules, ∃ r₂ ∈ sch.rules, r₁.cite = c₁ ∧ r₂.cite = c₂ ∧ r₁.Holds f (Logic.vecFun v) ∧
      r₂.Holds f (Logic.vecFun v) ∧ sch.clash r₁.out r₂.out = true := by
  obtain ⟨q₁, hq₁, q₂, hq₂, o₁, o₂, e₁, e₂, eo₁, eo₂, w₁, w₂, cl⟩ := Schedule.checkOverlaps_found h hv
  obtain ⟨r₁, hr₁, rfl⟩ := mem_at hq₁
  obtain ⟨r₂, hr₂, rfl⟩ := mem_at hq₂
  simp only [FRule.at, Outcome.fixed.injEq] at eo₁ eo₂
  subst eo₁; subst eo₂
  exact ⟨r₁, hr₁, r₂, hr₂, e₁, e₂, (r₁.holds_cond f _).1 w₁, (r₂.holds_cond f _).1 w₂, cl⟩

/-- **Verified: no gap** for every assignment of an enumeration and every value of the domain. -/
theorem complete_of_none {dom : Condition} {limit : Nat} (E : BihLaw.Search.Enumeration F)
    (h : ∀ f ∈ E.all, checkGaps (sch.at f) dom limit = .none) : sch.Complete dom := by
  intro f x hx
  obtain ⟨q, hq, o, _, hw⟩ := Schedule.checkGaps_none (h f (E.complete f)) x hx
  obtain ⟨r, hr, rfl⟩ := mem_at hq
  exact ⟨r, hr, (r.holds_cond f x).1 hw⟩

/-- **A gap point under an assignment is real.** -/
theorem gap_of_found' {f : F} {dom : Condition} {limit : Nat} {vs : List (List Nat)}
    (h : checkGaps (sch.at f) dom limit = .found vs) {v : List Nat} (hv : v ∈ vs) :
    dom.Holds (Logic.vecFun v) ∧ ∀ r ∈ sch.rules, ¬ r.Holds f (Logic.vecFun v) := by
  obtain ⟨hd, hn⟩ := Schedule.checkGaps_found h hv
  exact ⟨hd, fun r hr hw => hn (r.at f) (List.mem_map_of_mem _ hr) ((r.holds_cond f _).2 hw)⟩

end FSchedule

/-- **Reachable**: a gap point of the empty schedule on the rule's condition under `f`. -/
theorem reachable_of_found' {ms : List Measure} {r : FRule F Out} {f : F} {limit : Nat}
    {vs : List (List Nat)} (h : checkGaps (probe ms []) (r.cond f) limit = .found vs) {v : List Nat}
    (hv : v ∈ vs) : r.Holds f (Logic.vecFun v) :=
  (r.holds_cond f _).1 (reachable_of_found h hv)

/-- **Unreachable** for every assignment of an enumeration and every value. -/
theorem unreachable_of_none' {ms : List Measure} {r : FRule F Out} {limit : Nat}
    (E : BihLaw.Search.Enumeration F) (h : ∀ f ∈ E.all, checkGaps (probe ms []) (r.cond f) limit = .none) :
    ∀ f x, ¬ r.Holds f x :=
  fun f x hx => unreachable_of_none (h f (E.complete f)) x ((r.holds_cond f x).2 hx)

/-- **Inclusion** for every assignment of an enumeration and every value. -/
theorem implies_of_none' {ms : List Measure} {c d : FRule F Out} {limit : Nat}
    (E : BihLaw.Search.Enumeration F)
    (h : ∀ f ∈ E.all, checkGaps (probe ms [d.cond f]) (c.cond f) limit = .none) :
    ∀ f x, c.Holds f x → d.Holds f x :=
  fun f x hx => (d.holds_cond f x).1
    (implies_of_none (h f (E.complete f)) x ((c.holds_cond f x).2 hx))

/-- **Not included**: a gap point under `f` meets `c` and not `d`. -/
theorem not_implies_of_found' {ms : List Measure} {c d : FRule F Out} {f : F} {limit : Nat}
    {vs : List (List Nat)} (h : checkGaps (probe ms [d.cond f]) (c.cond f) limit = .found vs)
    {v : List Nat} (hv : v ∈ vs) : c.Holds f (Logic.vecFun v) ∧ ¬ d.Holds f (Logic.vecFun v) := by
  obtain ⟨h₁, h₂⟩ := not_implies_of_found h hv
  exact ⟨(c.holds_cond f _).1 h₁, fun hd => h₂ ((d.holds_cond f _).2 hd)⟩

end Features

section FeatureNorms

variable {S C Out F : Type}

/-- A BiH duty whose own conditions are the feature rule `r`, read on a situation through `feat`
(its features) and `R` (its measures), with exceptions written elsewhere: each a source and a test on
the features. It makes lawful what the outcome allows. -/
def fnorm (O : Outcomes Out C) (R : Reading S) (feat : S → F) (src : Source) (r : FRule F Out)
    (exs : List (Source × (F → Bool))) : Norm S C where
  source := src
  scope s := r.Holds (feat s) (R.read s)
  exceptions := exs.map fun e => ⟨e.1, fun s => e.2 (feat s) = true⟩
  deontic := .duty fun _ c => O.lawful r.out c

variable {O : Outcomes Out C} {R : Reading S} {feat : S → F}

/-- The norm governs exactly where the rule minus its exceptions holds. -/
theorem fnorm_applies_iff (src : Source) (r : FRule F Out) (exs : List (Source × (F → Bool))) (s : S) :
    (fnorm O R feat src r exs).applies s ↔ (r.minus (exs.map Prod.snd)).Holds (feat s) (R.read s) := by
  rw [FRule.holds_minus]
  simp only [Norm.applies, fnorm, List.mem_map]
  constructor
  · rintro ⟨h, hn⟩
    refine ⟨h, ?_⟩
    rintro e ⟨p, hp, rfl⟩
    cases hpe : p.2 (feat s)
    · rfl
    · exact absurd hpe (hn _ ⟨p, hp, rfl⟩)
  · rintro ⟨h, hn⟩
    refine ⟨h, ?_⟩
    rintro e ⟨p, hp, rfl⟩ he
    have h' := hn _ ⟨p, hp, rfl⟩
    simp only at he h'
    rw [h'] at he; cases he

theorem fcollide_iff (sa sb : Source) (a b : FRule F Out) (ea eb : List (Source × (F → Bool))) (s : S) :
    Collide (fnorm O R feat sa a ea) (fnorm O R feat sb b eb) s ↔
      (a.minus (ea.map Prod.snd)).Holds (feat s) (R.read s) ∧
      (b.minus (eb.map Prod.snd)).Holds (feat s) (R.read s) ∧ O.clash a.out b.out = true := by
  rw [O.clash_iff, ← fnorm_applies_iff, ← fnorm_applies_iff]
  exact Iff.rfl

/-- **Never collide**: the two-rule schedule of the norms (exceptions applied) has no overlap on any
assignment of an enumeration. -/
theorem apart_of_none {limit : Nat} (E : BihLaw.Search.Enumeration F) {sa sb : Source} {a b : FRule F Out}
    {ea eb : List (Source × (F → Bool))}
    (h : ∀ f ∈ E.all, checkOverlaps (FSchedule.at ⟨R.measures, [a.minus (ea.map Prod.snd),
      b.minus (eb.map Prod.snd)], O.clash⟩ f) limit = .none) :
    ∀ s, ¬ Collide (fnorm O R feat sa a ea) (fnorm O R feat sb b eb) s := by
  intro s hc
  obtain ⟨h₁, h₂, cl⟩ := (fcollide_iff sa sb a b ea eb s).1 hc
  have := FSchedule.consistent_of_none E h (feat s) (R.read s) _ _ (List.Mem.head _)
    (List.Mem.tail _ (List.Mem.head _)) h₁ h₂
  simp only [FRule.minus] at this
  rw [this] at cl; cases cl

/-- *Lex specialis* from the grid, with features: `a`'s own conditions imply `b`'s for every assignment
and value, and some situation meets `b`'s and not `a`'s. -/
theorem fmoreSpecific {sa sb : Source} {a b : FRule F Out} {ea eb : List (Source × (F → Bool))}
    (hin : ∀ f x, a.Holds f x → b.Holds f x) (t : S) (ht : b.Holds (feat t) (R.read t))
    (hnt : ¬ a.Holds (feat t) (R.read t)) :
    MoreSpecific (fnorm O R feat sa a ea) (fnorm O R feat sb b eb) :=
  ⟨fun _ h => hin _ _ h, t, ht, hnt⟩

/-- A situation that meets `a`'s own conditions and not `b`'s: `a` is not more specific than `b`. -/
theorem not_fmoreSpecific {sa sb : Source} {a b : FRule F Out} {ea eb : List (Source × (F → Bool))}
    (t : S) (ht : a.Holds (feat t) (R.read t)) (hnt : ¬ b.Holds (feat t) (R.read t)) :
    ¬ MoreSpecific (fnorm O R feat sa a ea) (fnorm O R feat sb b eb) :=
  fun h => hnt (h.1 t ht)

end FeatureNorms

/-! ## Permissions and set-valued outcomes (MH-383)

A rule of a mixed schedule gives a **stance** with its outcome (`Stance × Out`): a duty makes lawful what
the outcome allows, a permission allows it. With set-valued outcomes (`PermOutcomes.oneOf`) the outcome is a
list of conducts ('otvoreni ili ograničeni postupak, ili …'), lawful by membership. The schedule's clash test
is `PermOutcomes.clashS` (proved to be `Deontic.Clash`, `PermOutcomes.clashS_iff`), so the feature search and
its theorems above apply unchanged (`FSchedule` is generic in the outcome and its clash). `fmnorm` is the BiH
norm of such a rule; `fmcollide_iff`, `fmapart_of_none`, `fmmoreSpecific` and `not_fmmoreSpecific` are the
lemmas of `fnorm` for it. Two permissions never collide (`clashS` is `false` on them). -/

section MixedFeatureNorms

open BihLaw.Search (Stance)

variable {S C Out F : Type}

/-- A BiH duty or permission (by the stance of `r.out`) whose own conditions are the feature rule `r`,
with exceptions written elsewhere (each a source and a test on the features). -/
def fmnorm (O : PermOutcomes Out C) (R : Reading S) (feat : S → F) (src : Source)
    (r : FRule F (Stance × Out)) (exs : List (Source × (F → Bool))) : Norm S C where
  source := src
  scope s := r.Holds (feat s) (R.read s)
  exceptions := exs.map fun e => ⟨e.1, fun s => e.2 (feat s) = true⟩
  deontic := r.out.1.deontic fun _ c => O.lawful r.out.2 c

variable {O : PermOutcomes Out C} {R : Reading S} {feat : S → F}

/-- The norm governs exactly where the rule minus its exceptions holds. -/
theorem fmnorm_applies_iff (src : Source) (r : FRule F (Stance × Out)) (exs : List (Source × (F → Bool)))
    (s : S) : (fmnorm O R feat src r exs).applies s ↔ (r.minus (exs.map Prod.snd)).Holds (feat s) (R.read s) := by
  rw [FRule.holds_minus]
  simp only [Norm.applies, fmnorm, List.mem_map]
  constructor
  · rintro ⟨h, hn⟩
    refine ⟨h, ?_⟩
    rintro e ⟨p, hp, rfl⟩
    cases hpe : p.2 (feat s)
    · rfl
    · exact absurd hpe (hn _ ⟨p, hp, rfl⟩)
  · rintro ⟨h, hn⟩
    refine ⟨h, ?_⟩
    rintro e ⟨p, hp, rfl⟩ he
    have h' := hn _ ⟨p, hp, rfl⟩
    simp only at he h'
    rw [h'] at he; cases he

theorem fmcollide_iff (sa sb : Source) (a b : FRule F (Stance × Out)) (ea eb : List (Source × (F → Bool)))
    (s : S) :
    Collide (fmnorm O R feat sa a ea) (fmnorm O R feat sb b eb) s ↔
      (a.minus (ea.map Prod.snd)).Holds (feat s) (R.read s) ∧
      (b.minus (eb.map Prod.snd)).Holds (feat s) (R.read s) ∧ O.clashS a.out b.out = true := by
  rw [← fmnorm_applies_iff, ← fmnorm_applies_iff,
    show O.clashS a.out b.out = O.clashS (a.out.1, a.out.2) (b.out.1, b.out.2) from rfl,
    O.clashS_iff _ _ _ _ s]
  exact Iff.rfl

/-- **Never collide**: the two-rule schedule of the norms (exceptions applied, clash by stance) has no
overlap on any assignment of an enumeration. -/
theorem fmapart_of_none {limit : Nat} (E : BihLaw.Search.Enumeration F) {sa sb : Source}
    {a b : FRule F (Stance × Out)} {ea eb : List (Source × (F → Bool))}
    (h : ∀ f ∈ E.all, checkOverlaps (FSchedule.at ⟨R.measures, [a.minus (ea.map Prod.snd),
      b.minus (eb.map Prod.snd)], O.clashS⟩ f) limit = .none) :
    ∀ s, ¬ Collide (fmnorm O R feat sa a ea) (fmnorm O R feat sb b eb) s := by
  intro s hc
  obtain ⟨h₁, h₂, cl⟩ := (fmcollide_iff sa sb a b ea eb s).1 hc
  have := FSchedule.consistent_of_none E h (feat s) (R.read s) _ _ (List.Mem.head _)
    (List.Mem.tail _ (List.Mem.head _)) h₁ h₂
  simp only [FRule.minus] at this
  rw [this] at cl; cases cl

/-- *Lex specialis* from the grid, for duties and permissions alike (it reads the conditions only). -/
theorem fmmoreSpecific {sa sb : Source} {a b : FRule F (Stance × Out)} {ea eb : List (Source × (F → Bool))}
    (hin : ∀ f x, a.Holds f x → b.Holds f x) (t : S) (ht : b.Holds (feat t) (R.read t))
    (hnt : ¬ a.Holds (feat t) (R.read t)) :
    MoreSpecific (fmnorm O R feat sa a ea) (fmnorm O R feat sb b eb) :=
  ⟨fun _ h => hin _ _ h, t, ht, hnt⟩

theorem not_fmmoreSpecific {sa sb : Source} {a b : FRule F (Stance × Out)} {ea eb : List (Source × (F → Bool))}
    (t : S) (ht : a.Holds (feat t) (R.read t)) (hnt : ¬ b.Holds (feat t) (R.read t)) :
    ¬ MoreSpecific (fmnorm O R feat sa a ea) (fmnorm O R feat sb b eb) :=
  fun h => hnt (h.1 t ht)

/-- A permission rule never collides with another permission rule, whatever their conditions. -/
theorem fm_not_collide_of_permissions {sa sb : Source} {a b : FRule F (Stance × Out)}
    {ea eb : List (Source × (F → Bool))} (ha : a.out.1 = .permission) (hb : b.out.1 = .permission) (s : S) :
    ¬ Collide (fmnorm O R feat sa a ea) (fmnorm O R feat sb b eb) s := by
  intro hc
  have cl := ((fmcollide_iff sa sb a b ea eb s).1 hc).2.2
  rw [show O.clashS a.out b.out = O.clashS (a.out.1, a.out.2) (b.out.1, b.out.2) from rfl, ha, hb] at cl
  cases cl

end MixedFeatureNorms

/-! ## Bounds as a share of a measure (MH-387)

A rule may give a stanced bound whose upper end is a share of a measure (`SBound`, `BihLaw.Threshold`): 'neće
preći 1,5% procijenjene vrijednosti ugovora'. The lawful conduct then depends on the values, so the clash is not
a fixed relation between outcomes and `FSchedule`'s overlap check does not apply. Instead each pair of rules is
searched with one probe: the conjunction of both rules' conditions (exceptions applied) with their clash written
as a threshold condition (`pairCond`, by `clashSC`). Its constants include the **derived thresholds** of the
shares, so the grid of `checkGaps` decides it for every assignment and value: `none` means the two norms never
collide (`fsapart_of_none`; for a whole list `sconsistent_of_none`), and every `found` point is a real clash
(`sclash_of_found`). `fsnorm` is the BiH norm of such a rule. -/

section ShareNorms

open BihLaw.Search (Stance)

variable {S F Out : Type}

/-- A probe that answers `none` had no unsupported part. -/
theorem problems_nil_of_none {ms : List Measure} {c : Condition} {limit : Nat}
    (h : checkGaps (probe ms []) c limit = .none) : c.problems ms = [] := by
  cases hp : c.problems ms with
  | nil => rfl
  | cons u us =>
    simp [checkGaps, hp, probe, Schedule.problems] at h

/-- A probe that answers `found` had no unsupported part. -/
theorem problems_nil_of_found {ms : List Measure} {c : Condition} {limit : Nat} {vs : List (List Nat)}
    (h : checkGaps (probe ms []) c limit = .found vs) : c.problems ms = [] := by
  cases hp : c.problems ms with
  | nil => rfl
  | cons u us =>
    simp [checkGaps, hp, probe, Schedule.problems] at h

/-- The rule has an alternative whose feature test `f` passes. -/
def FRule.open? (r : FRule F Out) (f : F) : Bool := r.alts.any fun al => al.given f

theorem FRule.open_of_holds {r : FRule F Out} {f : F} {x : Nat → Nat} (h : r.Holds f x) : r.open? f = true := by
  obtain ⟨al, ha, hg, _⟩ := h
  exact List.any_eq_true.2 ⟨al, ha, hg⟩

/-- The probe of a pair of rules under the features `f`: both hold and their stanced bounds clash. A pair whose
feature tests exclude each other under `f` is never compared (its probe is the empty condition), so two shares of
rules that cannot meet do not make the probe unsupported. -/
def pairCond (ms : List Measure) (a b : FRule F (Stance × SBound)) (f : F) : Condition :=
  if a.open? f && b.open? f then .and (a.cond f) (.and (b.cond f) (clashSC ms a.out b.out)) else .not .always

theorem holds_pairCond {ms : List Measure} {a b : FRule F (Stance × SBound)} {f : F} {x : Nat → Nat}
    (hp : (pairCond ms a b f).problems ms = []) :
    (pairCond ms a b f).Holds x ↔ a.Holds f x ∧ b.Holds f x ∧
      PermOutcomes.bounds.clashS (a.out.1, a.out.2.at x) (b.out.1, b.out.2.at x) = true := by
  by_cases hab : (a.open? f && b.open? f) = true
  · obtain ⟨ca, aa, ka, oa⟩ := a
    obtain ⟨cb, ab, kb, ob⟩ := b
    simp only [pairCond, hab, ↓reduceIte, Condition.problems, List.append_eq_nil] at hp ⊢
    simp only [Condition.Holds, FRule.holds_cond, clashSC_iff ms ka kb oa ob x hp.2.2]
  · simp only [pairCond, hab, Bool.false_eq_true, ↓reduceIte, Condition.Holds, not_true, false_iff]
    rintro ⟨h₁, h₂, _⟩
    exact hab (by rw [FRule.open_of_holds h₁, FRule.open_of_holds h₂]; rfl)

/-- **A found point is a clash**: both rules hold there and their bounds, evaluated there, clash. -/
theorem sclash_of_found {ms : List Measure} {a b : FRule F (Stance × SBound)} {f : F} {limit : Nat}
    {vs : List (List Nat)} (h : checkGaps (probe ms []) (pairCond ms a b f) limit = .found vs) {v : List Nat}
    (hv : v ∈ vs) : a.Holds f (Logic.vecFun v) ∧ b.Holds f (Logic.vecFun v) ∧
      PermOutcomes.bounds.clashS (a.out.1, a.out.2.at (Logic.vecFun v)) (b.out.1, b.out.2.at (Logic.vecFun v)) = true :=
  (holds_pairCond (problems_nil_of_found h)).1 (reachable_of_found h hv)

/-- **No overlap** in a list of rules with share bounds, for every assignment and value. -/
def SConsistent (rules : List (FRule F (Stance × SBound))) : Prop :=
  ∀ (f : F) (x : Nat → Nat) (r₁ r₂ : FRule F (Stance × SBound)), r₁ ∈ rules → r₂ ∈ rules →
    r₁.Holds f x → r₂.Holds f x →
      PermOutcomes.bounds.clashS (r₁.out.1, r₁.out.2.at x) (r₂.out.1, r₂.out.2.at x) = false

/-- **Verified for every assignment and value**: every pair's probe answers `none`. -/
theorem sconsistent_of_none {ms : List Measure} {rules : List (FRule F (Stance × SBound))} {limit : Nat}
    (E : BihLaw.Search.Enumeration F)
    (h : ∀ f ∈ E.all, ∀ r₁ ∈ rules, ∀ r₂ ∈ rules, checkGaps (probe ms []) (pairCond ms r₁ r₂ f) limit = .none) :
    SConsistent rules := by
  intro f x r₁ r₂ h₁ h₂ w₁ w₂
  cases hcl : PermOutcomes.bounds.clashS (r₁.out.1, r₁.out.2.at x) (r₂.out.1, r₂.out.2.at x)
  · rfl
  · exfalso
    have hn := h f (E.complete f) r₁ h₁ r₂ h₂
    exact unreachable_of_none hn x ((holds_pairCond (problems_nil_of_none hn)).2 ⟨w₁, w₂, hcl⟩)

/-- A BiH duty or permission (by the stance of `r.out`) whose own conditions are the feature rule `r`, with
exceptions written elsewhere, and whose lawful conduct in a situation is what its bound allows at the
situation's measures. -/
def fsnorm (R : Reading S) (feat : S → F) (src : Source) (r : FRule F (Stance × SBound))
    (exs : List (Source × (F → Bool))) : Norm S Nat where
  source := src
  scope s := r.Holds (feat s) (R.read s)
  exceptions := exs.map fun e => ⟨e.1, fun s => e.2 (feat s) = true⟩
  deontic := r.out.1.deontic fun s c => (r.out.2.at (R.read s)).Allows c

variable {R : Reading S} {feat : S → F}

theorem fsnorm_applies_iff (src : Source) (r : FRule F (Stance × SBound)) (exs : List (Source × (F → Bool)))
    (s : S) : (fsnorm R feat src r exs).applies s ↔ (r.minus (exs.map Prod.snd)).Holds (feat s) (R.read s) := by
  rw [FRule.holds_minus]
  simp only [Norm.applies, fsnorm, List.mem_map]
  constructor
  · rintro ⟨h, hn⟩
    refine ⟨h, ?_⟩
    rintro e ⟨p, hp, rfl⟩
    cases hpe : p.2 (feat s)
    · rfl
    · exact absurd hpe (hn _ ⟨p, hp, rfl⟩)
  · rintro ⟨h, hn⟩
    refine ⟨h, ?_⟩
    rintro e ⟨p, hp, rfl⟩ he
    have h' := hn _ ⟨p, hp, rfl⟩
    simp only at he h'
    rw [h'] at he; cases he

theorem fscollide_iff (sa sb : Source) (a b : FRule F (Stance × SBound)) (ea eb : List (Source × (F → Bool)))
    (s : S) :
    Collide (fsnorm R feat sa a ea) (fsnorm R feat sb b eb) s ↔
      (a.minus (ea.map Prod.snd)).Holds (feat s) (R.read s) ∧
      (b.minus (eb.map Prod.snd)).Holds (feat s) (R.read s) ∧
      PermOutcomes.bounds.clashS (a.out.1, a.out.2.at (R.read s)) (b.out.1, b.out.2.at (R.read s)) = true := by
  rw [← fsnorm_applies_iff, ← fsnorm_applies_iff, PermOutcomes.clashS_iff _ _ _ _ _ s]
  obtain ⟨ca, aa, ka, oa⟩ := a
  obtain ⟨cb, ab, kb, ob⟩ := b
  cases ka <;> cases kb <;> exact Iff.rfl

/-- **Never collide**: the pair's probe (exceptions applied) answers `none` on every assignment. -/
theorem fsapart_of_none {limit : Nat} (E : BihLaw.Search.Enumeration F) {sa sb : Source}
    {a b : FRule F (Stance × SBound)} {ea eb : List (Source × (F → Bool))}
    (h : ∀ f ∈ E.all, checkGaps (probe R.measures [])
      (pairCond R.measures (a.minus (ea.map Prod.snd)) (b.minus (eb.map Prod.snd)) f) limit = .none) :
    ∀ s, ¬ Collide (fsnorm R feat sa a ea) (fsnorm R feat sb b eb) s := by
  intro s hc
  obtain ⟨h₁, h₂, cl⟩ := (fscollide_iff sa sb a b ea eb s).1 hc
  have hn := h (feat s) (E.complete (feat s))
  exact unreachable_of_none hn (R.read s) ((holds_pairCond (problems_nil_of_none hn)).2 ⟨h₁, h₂, cl⟩)

/-- *Lex specialis* from the grid (it reads the conditions only). -/
theorem fsmoreSpecific {sa sb : Source} {a b : FRule F (Stance × SBound)} {ea eb : List (Source × (F → Bool))}
    (hin : ∀ f x, a.Holds f x → b.Holds f x) (t : S) (ht : b.Holds (feat t) (R.read t))
    (hnt : ¬ a.Holds (feat t) (R.read t)) :
    MoreSpecific (fsnorm R feat sa a ea) (fsnorm R feat sb b eb) :=
  ⟨fun _ h => hin _ _ h, t, ht, hnt⟩

theorem not_fsmoreSpecific {sa sb : Source} {a b : FRule F (Stance × SBound)} {ea eb : List (Source × (F → Bool))}
    (t : S) (ht : a.Holds (feat t) (R.read t)) (hnt : ¬ b.Holds (feat t) (R.read t)) :
    ¬ MoreSpecific (fsnorm R feat sa a ea) (fsnorm R feat sb b eb) :=
  fun h => hnt (h.1 t ht)

end ShareNorms

/-! ## Answers as JSON (read by `scripts/discovery/run.py` from a probe file outside `BihLaw/`) -/

private def jsonStr (s : String) : String :=
  "\"" ++ (s.replace "\\" "\\\\").replace "\"" "\\\"" ++ "\""

private def jsonVec (v : List Nat) : String := "[" ++ ",".intercalate (v.map toString) ++ "]"

def overlapsJson : Overlaps → String
  | .none => "{\"result\":\"none\"}"
  | .found es => "{\"result\":\"found\",\"entries\":[" ++
      ",".intercalate (es.map fun e => "[" ++ jsonVec e.1 ++ "," ++ jsonStr e.2.1 ++ "," ++ jsonStr e.2.2 ++ "]") ++ "]}"
  | .tooLarge p l => "{\"result\":\"tooLarge\",\"points\":" ++ toString p ++ ",\"limit\":" ++ toString l ++ "}"
  | .unsupported why => "{\"result\":\"unsupported\",\"why\":" ++ jsonStr (toString (repr why)) ++ "}"

def gapsJson : Gaps → String
  | .none => "{\"result\":\"none\"}"
  | .found vs => "{\"result\":\"found\",\"points\":[" ++ ",".intercalate (vs.map jsonVec) ++ "]}"
  | .tooLarge p l => "{\"result\":\"tooLarge\",\"points\":" ++ toString p ++ ",\"limit\":" ++ toString l ++ "}"
  | .unsupported why => "{\"result\":\"unsupported\",\"why\":" ++ jsonStr (toString (repr why)) ++ "}"

end BihLaw.Discovery
