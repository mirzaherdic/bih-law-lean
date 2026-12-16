import BihLaw.Search
import Logic.Kernel.Grid

/-!
# BihLaw.Threshold

Verified threshold-grid search (MH-351) for schedules that sort cases by **amounts, dates and
counts** compared with constant thresholds: a fee by the value of a claim, a deadline by the number
of employees, a duty from a date on. Built on Lexifina's `Logic.Kernel.Measure` and
`Logic.Kernel.Grid` (vendored, `docs/lexifina.md`).

The values of a measure are endless, yet a schedule that compares measure `i` only with the
thresholds it names for `i` treats alike all values between two neighbouring thresholds. So it is
enough to look, measure by measure, at `0` and the named thresholds: a finite grid. This module

* fixes a **surface grammar** (`Condition`) with the endpoint written as in the text (`lt`, `le`,
  `gt`, `ge`, `eq`) and the unit of every threshold, and proves the compiled condition means
  exactly what the surface says (`Condition.eval_compile`): strict and inclusive endpoints differ
  by one whole unit, never by a guess;
* refuses what the grid cannot decide (`Unsupported`): a measure compared with another measure, a
  computed value or outcome (a percentage of the amount, a date plus some days; an upper bound that is a
  share of a measure is taken by `SBound`, MH-387, at the end of this module), an open term, a
  measure that is not counted in non-negative whole units (a dense or signed quantity), a
  threshold in another unit than its measure (no conversion is ever assumed, so calendar days are
  never working days and KM are never fening). Such a schedule gets `unsupported`, not a result;
* computes the grid's size **before** building it and answers `tooLarge` above a limit;
* returns concrete counterexamples (`found`), each proved to be one (`checkOverlaps_found`,
  `checkGaps_found`), or a proof that there is none for **every** value (`checkOverlaps_none`,
  `checkGaps_none`, gaps always against an explicitly given domain);
* maps BiH norms (`BihLaw.Defeasible`, exceptions included) to schedules (`ThresholdNorm`), so a
  grid entry becomes a `Collide` and then a `BihLaw.Search.Candidate`, which is genuine only with
  `¬ Settled` both ways.
* takes permissions as well as duties (MH-369): `PermissionNorm` and `MixedThresholdNorm` on outcomes
  with an `escapes` test (`PermOutcomes`), whose clash test on a mixed list is proved to be
  `Deontic.Clash` (`PermOutcomes.clashS_iff`); `MixedThresholdNorm.noCollision` and
  `MixedThresholdNorm.collide_of_found` are the analogues of `noCollision` and `collide_of_found`.

A result is about the formal schedule. Whether the measures, units, thresholds and outcomes say
what the articles say is checked as for any formal norm (`docs/method.md`); compilation alone is
never a legal conclusion.
-/

namespace BihLaw.Threshold

open Logic

/-! ## Measures and the surface grammar -/

/-- How a measure is counted. Only `whole` (non-negative whole units: fening, calendar days,
working days, persons, days since an epoch) is supported. -/
inductive Scale where
  | whole
  /-- Fractions of the unit matter (a rate of 2.5 %): give an exact smaller unit instead. -/
  | dense
  /-- Negative values occur (a balance, a temperature). -/
  | signed
  deriving DecidableEq, Repr

/-- A quantity the schedule sorts by, in one exact unit. -/
structure Measure where
  name : String
  unit : String
  scale : Scale := .whole
  deriving Repr

/-- A comparison with a threshold, with the endpoint as the text writes it. -/
inductive Cmp where
  | lt | le | gt | ge | eq
  deriving DecidableEq, Repr

/-- The comparison's meaning on whole numbers. -/
def Cmp.Holds : Cmp → Nat → Nat → Prop
  | .lt, x, k => x < k
  | .le, x, k => x ≤ k
  | .gt, x, k => k < x
  | .ge, x, k => k ≤ x
  | .eq, x, k => x = k

/-- An atomic condition. Only `cmp` is supported; the others exist so that a formalizer can write
what the article says and get `unsupported` instead of a silently wrong result. -/
inductive Atom where
  /-- Measure number `measure` compared with the constant `k`, given in `unit`. -/
  | cmp (measure : Nat) (op : Cmp) (k : Nat) (unit : String)
  /-- One measure compared with another (paid amount below the amount due). -/
  | measures (a : Nat) (op : Cmp) (b : Nat)
  /-- A value computed from the case (a date plus 15 working days, 2 % of the amount). -/
  | computed (what : String)
  /-- A condition only a body can decide ('opravdani razlozi'). -/
  | openTerm (words : String)
  deriving Repr

inductive Condition where
  | atom (a : Atom)
  | and (a b : Condition)
  | or (a b : Condition)
  | not (a : Condition)
  | always
  deriving Repr

/-- Why a schedule is outside what the grid decides. -/
inductive Unsupported where
  | unknownMeasure (measure : Nat)
  | notWhole (measure : String)
  | unitMismatch (measure measureUnit thresholdUnit : String)
  | measureVsMeasure (a b : Nat)
  | computed (what : String)
  | openTerm (words : String)
  | computedOutcome (cite what : String)
  deriving DecidableEq, Repr

/-- Meaning of a supported atom. Unsupported atoms are read as `False` here only so that the
compiled form is total; any condition containing one is reported `unsupported` by the checks. -/
def Atom.Holds (x : Nat → Nat) : Atom → Prop
  | .cmp i op k _ => op.Holds (x i) k
  | _ => False

def Condition.Holds (x : Nat → Nat) : Condition → Prop
  | .atom a => a.Holds x
  | .and a b => a.Holds x ∧ b.Holds x
  | .or a b => a.Holds x ∨ b.Holds x
  | .not a => ¬ a.Holds x
  | .always => True

/-- The atom in Lexifina's threshold grammar (`under i k`: `x i < k`; `atLeast i k`: `k ≤ x i`).
On whole numbers `≤ k` is `< k + 1` and `> k` is `≥ k + 1`. -/
def Atom.compile : Atom → GCond
  | .cmp i .lt k _ => .under i k
  | .cmp i .le k _ => .under i (k + 1)
  | .cmp i .gt k _ => .atLeast i (k + 1)
  | .cmp i .ge k _ => .atLeast i k
  | .cmp i .eq k _ => .both (.atLeast i k) (.under i (k + 1))
  | _ => .neg .always

def Condition.compile : Condition → GCond
  | .atom a => a.compile
  | .and a b => .both a.compile b.compile
  | .or a b => .either a.compile b.compile
  | .not a => .neg a.compile
  | .always => .always

/-- The compiled condition means what the surface condition says, endpoints included. -/
theorem Atom.eval_compile (a : Atom) (x : Nat → Nat) : a.compile.eval x = true ↔ a.Holds x := by
  cases a with
  | cmp i op k u =>
    cases op <;>
      simp only [Atom.compile, Atom.Holds, Cmp.Holds, GCond.eval, decide_eq_true_eq,
        Bool.and_eq_true] <;> omega
  | measures => simp [Atom.compile, Atom.Holds, GCond.eval]
  | computed => simp [Atom.compile, Atom.Holds, GCond.eval]
  | openTerm => simp [Atom.compile, Atom.Holds, GCond.eval]

theorem Condition.eval_compile (c : Condition) (x : Nat → Nat) :
    c.compile.eval x = true ↔ c.Holds x := by
  induction c with
  | atom a => exact a.eval_compile x
  | and a b iha ihb =>
    simp only [Condition.compile, GCond.eval, Bool.and_eq_true, Condition.Holds, iha, ihb]
  | or a b iha ihb =>
    simp only [Condition.compile, GCond.eval, Bool.or_eq_true, Condition.Holds, iha, ihb]
  | not a ih =>
    simp only [Condition.compile, GCond.eval, Bool.not_eq_true', Condition.Holds, ← ih]
    cases a.compile.eval x <;> simp
  | always => simp [Condition.compile, GCond.eval, Condition.Holds]

instance (c : Condition) (x : Nat → Nat) : Decidable (c.Holds x) :=
  decidable_of_iff _ (c.eval_compile x)

/-! ### What the grid cannot decide -/

def Atom.problems (ms : List Measure) : Atom → List Unsupported
  | .cmp i _ _ u =>
    match ms[i]? with
    | none => [.unknownMeasure i]
    | some m =>
      (if m.scale = .whole then [] else [.notWhole m.name]) ++
        (if m.unit = u then [] else [.unitMismatch m.name m.unit u])
  | .measures a _ b => [.measureVsMeasure a b]
  | .computed w => [.computed w]
  | .openTerm w => [.openTerm w]

def Condition.problems (ms : List Measure) : Condition → List Unsupported
  | .atom a => a.problems ms
  | .and a b | .or a b => a.problems ms ++ b.problems ms
  | .not a => a.problems ms
  | .always => []

/-- A condition without problems names only declared measures. -/
theorem Condition.scoped {ms : List Measure} {c : Condition} (h : c.problems ms = []) :
    ∀ p ∈ c.compile.consts, p.1 < ms.length := by
  induction c with
  | atom a =>
    cases a with
    | cmp i op k u =>
      have hi : i < ms.length := by
        simp only [Condition.problems, Atom.problems] at h
        cases hm : ms[i]? with
        | none => rw [hm] at h; cases h
        | some m => exact (List.getElem?_eq_some_iff.1 hm).1
      intro p hp
      cases op <;> simp only [Condition.compile, Atom.compile, GCond.consts, List.mem_singleton,
        List.mem_append] at hp <;> rcases hp with rfl | rfl <;> exact hi
    | measures => simp [Condition.problems, Atom.problems] at h
    | computed => simp [Condition.problems, Atom.problems] at h
    | openTerm => simp [Condition.problems, Atom.problems] at h
  | and a b iha ihb | or a b iha ihb =>
    simp only [Condition.problems, List.append_eq_nil] at h
    intro p hp
    simp only [Condition.compile, GCond.consts, List.mem_append] at hp
    rcases hp with hp | hp
    · exact iha h.1 p hp
    · exact ihb h.2 p hp
  | not a ih => exact ih h
  | always => intro p hp; cases hp

/-! ## Schedules -/

/-- What a rule gives where it applies: a fixed outcome, or one computed from the case
(unsupported). -/
inductive Outcome (Out : Type) where
  | fixed (o : Out)
  | computed (what : String)

structure Rule (Out : Type) where
  cite : String
  when : Condition
  out : Outcome Out

/-- Rules over declared measures, with the relation saying which two outcomes cannot both be
honoured. -/
structure Schedule (Out : Type) where
  measures : List Measure
  rules : List (Rule Out)
  clash : Out → Out → Bool

namespace Schedule

variable {Out : Type} (sch : Schedule Out)

/-- **No overlap**, read directly on the schedule: for every value of the measures, two rules
that both apply never give clashing outcomes. -/
def Consistent : Prop :=
  ∀ (x : Nat → Nat) (r₁ r₂ : Rule Out) (o₁ o₂ : Out), r₁ ∈ sch.rules → r₂ ∈ sch.rules →
    r₁.out = .fixed o₁ → r₂.out = .fixed o₂ → r₁.when.Holds x → r₂.when.Holds x →
      sch.clash o₁ o₂ = false

/-- **No gap on `dom`**: for every value of the measures in the domain, some rule applies and
gives an outcome. -/
def Complete (dom : Condition) : Prop :=
  ∀ x : Nat → Nat, dom.Holds x → ∃ r ∈ sch.rules, ∃ o, r.out = .fixed o ∧ r.when.Holds x

def ruleProblems (r : Rule Out) (ms : List Measure) : List Unsupported :=
  r.when.problems ms ++ match r.out with
    | .fixed _ => []
    | .computed w => [.computedOutcome r.cite w]

def problems : List Unsupported := sch.rules.flatMap fun r => ruleProblems r sch.measures

/-- The rule in compiled form, if its outcome is fixed. -/
def Rule.compile? : Rule Out → Option (GRule Out)
  | ⟨cite, when, .fixed o⟩ => some ⟨cite, when.compile, o⟩
  | ⟨_, _, .computed _⟩ => none

def toGLaw : GLaw Out := ⟨sch.measures.length, sch.rules.filterMap Rule.compile?, sch.clash⟩

theorem mem_toGLaw {r : Rule Out} {o : Out} (hr : r ∈ sch.rules) (ho : r.out = .fixed o) :
    (⟨r.cite, r.when.compile, o⟩ : GRule Out) ∈ sch.toGLaw.rules := by
  apply List.mem_filterMap.2
  refine ⟨r, hr, ?_⟩
  obtain ⟨c, w, out⟩ := r
  simp only at ho
  subst ho
  rfl

theorem of_mem_toGLaw {g : GRule Out} (hg : g ∈ sch.toGLaw.rules) :
    ∃ r ∈ sch.rules, r.cite = g.cite ∧ r.out = .fixed g.out ∧ r.when.compile = g.cond := by
  obtain ⟨r, hr, he⟩ := List.mem_filterMap.1 hg
  obtain ⟨c, w, out⟩ := r
  cases out with
  | fixed o =>
    simp only [Rule.compile?, Option.some.injEq] at he
    subst he
    exact ⟨_, hr, rfl, rfl, rfl⟩
  | computed => cases he

end Schedule

/-! ## The grid, bounded -/

/-- The list without repeated entries (same members). -/
def dedup (l : List (Nat × Nat)) : List (Nat × Nat) :=
  l.foldr (fun p acc => if p ∈ acc then acc else p :: acc) []

theorem mem_dedup {l : List (Nat × Nat)} {p : Nat × Nat} : p ∈ dedup l ↔ p ∈ l := by
  induction l with
  | nil => simp [dedup]
  | cons q qs ih =>
    show p ∈ (if q ∈ dedup qs then dedup qs else q :: dedup qs) ↔ _
    split
    · rename_i hq
      rw [ih, List.mem_cons]
      constructor
      · exact Or.inr
      · rintro (rfl | h)
        · exact ih.1 hq
        · exact h
    · rw [List.mem_cons, ih, List.mem_cons]

/-- The number of grid points, computed without building the grid. -/
def gridSize (K : List (Nat × Nat)) : Nat → Nat
  | 0 => 1
  | n + 1 => gridSize K n * ((thresholdsOn K n).length + 1)

theorem length_flatMap_map {A B : Type} (l : List A) (m : List B) (f : A → B → A) :
    (l.flatMap fun v => m.map (f v)).length = l.length * m.length := by
  induction l with
  | nil => simp
  | cons a as ih => simp [List.flatMap_cons, ih, Nat.succ_mul, Nat.add_comm]

/-- `gridSize` is the grid's length, so the bound in the checks bounds the work. -/
theorem length_grid (K : List (Nat × Nat)) (n : Nat) : (grid K n).length = gridSize K n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [grid, gridSize]
    rw [length_flatMap_map (grid K n) (0 :: thresholdsOn K n) (fun v k => v ++ [k]), ih]
    rfl

/-- On the grid point of `x` (each measure lowered to the largest of `0` and its thresholds not
above it), a condition over thresholds in `K` and measures below `n` gives the same answer. -/
theorem eval_gridPoint (K : List (Nat × Nat)) (n : Nat) (x : Nat → Nat) (c : GCond)
    (hK : ∀ p ∈ c.consts, p ∈ K) (hn : ∀ p ∈ c.consts, p.1 < n) :
    c.eval (vecFun (take (repv K x) n)) = c.eval x :=
  (c.eval_congr _ _ fun p hp => vecFun_take _ _ _ (hn p hp)).trans (c.eval_repv K hK x)

/-- The default bound on grid points. -/
def defaultLimit : Nat := 100000

namespace Schedule

variable {Out : Type} (sch : Schedule Out)

/-- The thresholds of the schedule, without repetition. -/
def keys : List (Nat × Nat) := dedup sch.toGLaw.consts

def overlapGridSize : Nat := gridSize sch.keys sch.measures.length

def overlapEntries : List (List Nat × DRule (List Nat) Out × DRule (List Nat) Out) :=
  sch.toGLaw.toDLaw.contradictions (grid sch.keys sch.measures.length)

/-- The thresholds of the schedule and of the domain, without repetition. -/
def gapKeys (dom : Condition) : List (Nat × Nat) := dedup (sch.toGLaw.consts ++ dom.compile.consts)

def gapGridSize (dom : Condition) : Nat := gridSize (sch.gapKeys dom) sch.measures.length

def gapPoints (dom : Condition) : List (List Nat) :=
  sch.toGLaw.toDLaw.gaps (grid (sch.gapKeys dom) sch.measures.length)
    (fun v => dom.compile.eval (vecFun v))

end Schedule

/-- The answer of the overlap check. Only `none` is a verified result for every value; `found`
lists counterexamples (values of the measures in their order, and the two rules' citations, each
pair in both orders); `unsupported` and `tooLarge` are no result at all. -/
inductive Overlaps where
  | unsupported (why : List Unsupported)
  | tooLarge (points limit : Nat)
  | found (entries : List (List Nat × String × String))
  | none
  deriving DecidableEq, Repr

inductive Gaps where
  | unsupported (why : List Unsupported)
  | tooLarge (points limit : Nat)
  | found (points : List (List Nat))
  | none
  deriving DecidableEq, Repr

/-- Search the schedule for two rules that apply to the same values and give clashing outcomes. -/
def checkOverlaps {Out : Type} (sch : Schedule Out) (limit : Nat := defaultLimit) : Overlaps :=
  if !sch.problems.isEmpty then .unsupported sch.problems
  else if limit < sch.overlapGridSize then .tooLarge sch.overlapGridSize limit
  else match sch.overlapEntries with
    | [] => .none
    | es => .found (es.map fun e => (e.1, e.2.1.cite, e.2.2.cite))

/-- Search the explicitly given domain `dom` for values no rule gives an outcome for. -/
def checkGaps {Out : Type} (sch : Schedule Out) (dom : Condition) (limit : Nat := defaultLimit) :
    Gaps :=
  let ps := sch.problems ++ dom.problems sch.measures
  if !ps.isEmpty then .unsupported ps
  else if limit < sch.gapGridSize dom then .tooLarge (sch.gapGridSize dom) limit
  else match sch.gapPoints dom with
    | [] => .none
    | vs => .found vs

/-! ## Correctness of the checks -/

namespace Schedule

variable {Out : Type} {sch : Schedule Out}

theorem scoped_of_problems (h : sch.problems = []) {r : Rule Out} (hr : r ∈ sch.rules) :
    ∀ p ∈ r.when.compile.consts, p.1 < sch.measures.length := by
  have : ruleProblems r sch.measures = [] :=
    List.eq_nil_iff_forall_not_mem.2 fun u hu =>
      List.not_mem_nil u (h ▸ List.mem_flatMap.2 ⟨r, hr, hu⟩)
  simp only [ruleProblems, List.append_eq_nil] at this
  exact Condition.scoped this.1

theorem fixed_of_problems (h : sch.problems = []) {r : Rule Out} (hr : r ∈ sch.rules) :
    ∃ o, r.out = .fixed o := by
  cases hro : r.out with
  | fixed o => exact ⟨o, rfl⟩
  | computed w =>
    have hu : Unsupported.computedOutcome r.cite w ∈ sch.problems :=
      List.mem_flatMap.2 ⟨r, hr, by simp [ruleProblems, hro]⟩
    rw [h] at hu; cases hu

theorem problems_nil_of_checkOverlaps {limit : Nat} (h : ∀ ps, checkOverlaps sch limit ≠ .unsupported ps) :
    sch.problems = [] := by
  cases hp : sch.problems with
  | nil => rfl
  | cons u us =>
    exfalso; apply h (u :: us)
    simp [checkOverlaps, hp]

/-- **Verified: no overlap for any value.** If the check answers `none`, then for every value of
every measure (not only the grid points) no two applicable rules give clashing outcomes. -/
theorem checkOverlaps_none {limit : Nat} (h : checkOverlaps sch limit = .none) : sch.Consistent := by
  have hp : sch.problems = [] := problems_nil_of_checkOverlaps (by intro ps hc; rw [h] at hc; cases hc)
  have he : sch.overlapEntries = [] := by
    unfold checkOverlaps at h
    rw [hp] at h
    simp only [List.isEmpty_nil, Bool.not_true, Bool.false_eq_true, ↓reduceIte] at h
    split at h
    · cases h
    · split at h
      · assumption
      · cases h
  intro x r₁ r₂ o₁ o₂ hr₁ hr₂ ho₁ ho₂ h₁ h₂
  cases hcl : sch.clash o₁ o₂
  · rfl
  · exfalso
    let K := sch.keys
    let n := sch.measures.length
    have back : ∀ r ∈ sch.rules,
        (r.when.compile).eval (vecFun (take (repv K x) n)) = r.when.compile.eval x := by
      intro r hr
      obtain ⟨o, ho⟩ := fixed_of_problems hp hr
      exact eval_gridPoint K n x _
        (fun p hp' => mem_dedup.2 (List.mem_flatMap.2 ⟨_, mem_toGLaw sch hr ho, hp'⟩))
        (scoped_of_problems hp hr)
    have hm : (take (repv K x) n, (⟨r₁.cite, fun v => r₁.when.compile.eval (vecFun v), fun _ => o₁⟩ :
        DRule (List Nat) Out), (⟨r₂.cite, fun v => r₂.when.compile.eval (vecFun v), fun _ => o₂⟩ :
        DRule (List Nat) Out)) ∈ sch.overlapEntries := by
      refine (sch.toGLaw.toDLaw.mem_contradictions).2 ⟨take_repv_mem _ _ _,
        List.mem_map_of_mem _ (mem_toGLaw sch hr₁ ho₁), List.mem_map_of_mem _ (mem_toGLaw sch hr₂ ho₂),
        ?_, ?_, hcl⟩
      · show r₁.when.compile.eval _ = true
        rw [back r₁ hr₁]; exact (r₁.when.eval_compile x).2 h₁
      · show r₂.when.compile.eval _ = true
        rw [back r₂ hr₂]; exact (r₂.when.eval_compile x).2 h₂
    rw [he] at hm
    exact List.not_mem_nil _ hm

/-- **Counterexamples are real.** Every entry of `found` names two rules of the schedule that both
apply at the listed values and give clashing outcomes. -/
theorem checkOverlaps_found {limit : Nat} {es : List (List Nat × String × String)}
    (h : checkOverlaps sch limit = .found es) {v : List Nat} {c₁ c₂ : String} (hv : (v, c₁, c₂) ∈ es) :
    ∃ r₁ ∈ sch.rules, ∃ r₂ ∈ sch.rules, ∃ o₁ o₂, r₁.cite = c₁ ∧ r₂.cite = c₂ ∧
      r₁.out = .fixed o₁ ∧ r₂.out = .fixed o₂ ∧ r₁.when.Holds (vecFun v) ∧
        r₂.when.Holds (vecFun v) ∧ sch.clash o₁ o₂ = true := by
  have hes : es = sch.overlapEntries.map fun e => (e.1, e.2.1.cite, e.2.2.cite) := by
    unfold checkOverlaps at h
    split at h
    · cases h
    · split at h
      · cases h
      · split at h
        · cases h
        · injection h with h; exact h.symm
  rw [hes] at hv
  obtain ⟨⟨v', d₁, d₂⟩, hm, he⟩ := List.mem_map.1 hv
  simp only [Prod.mk.injEq] at he
  obtain ⟨rfl, rfl, rfl⟩ := he
  obtain ⟨_, hd₁, hd₂, t₁, t₂, cl⟩ := (sch.toGLaw.toDLaw.mem_contradictions).1 hm
  simp only [GLaw.toDLaw, List.mem_map] at hd₁ hd₂
  obtain ⟨g₁, hg₁, rfl⟩ := hd₁
  obtain ⟨g₂, hg₂, rfl⟩ := hd₂
  obtain ⟨r₁, hr₁, ec₁, eo₁, ew₁⟩ := of_mem_toGLaw sch hg₁
  obtain ⟨r₂, hr₂, ec₂, eo₂, ew₂⟩ := of_mem_toGLaw sch hg₂
  refine ⟨r₁, hr₁, r₂, hr₂, g₁.out, g₂.out, ec₁, ec₂, eo₁, eo₂, ?_, ?_, cl⟩
  · exact (r₁.when.eval_compile _).1 (ew₁ ▸ t₁)
  · exact (r₂.when.eval_compile _).1 (ew₂ ▸ t₂)

/-- A counterexample refutes consistency. -/
theorem not_consistent_of_found {limit : Nat} {es : List (List Nat × String × String)}
    (h : checkOverlaps sch limit = .found es) {e : List Nat × String × String} (he : e ∈ es) :
    ¬ sch.Consistent := by
  intro hc
  obtain ⟨r₁, hr₁, r₂, hr₂, o₁, o₂, _, _, eo₁, eo₂, h₁, h₂, cl⟩ := checkOverlaps_found h he
  rw [hc _ r₁ r₂ o₁ o₂ hr₁ hr₂ eo₁ eo₂ h₁ h₂] at cl
  cases cl

private theorem checkGaps_parts {dom : Condition} {limit : Nat} {r : Gaps}
    (h : checkGaps sch dom limit = r) (hu : ∀ ps, r ≠ .unsupported ps) :
    sch.problems = [] ∧ dom.problems sch.measures = [] := by
  cases hp : sch.problems ++ dom.problems sch.measures with
  | nil => exact List.append_eq_nil.1 hp
  | cons u us =>
    exfalso; apply hu (u :: us)
    rw [← h]; simp [checkGaps, hp]

/-- **Verified: no gap on the domain for any value.** -/
theorem checkGaps_none {dom : Condition} {limit : Nat} (h : checkGaps sch dom limit = .none) :
    sch.Complete dom := by
  obtain ⟨hp, hd⟩ := checkGaps_parts h (by intro ps hc; cases hc)
  have hg : sch.gapPoints dom = [] := by
    unfold checkGaps at h
    simp only [hp, hd, List.append_nil, List.isEmpty_nil, Bool.not_true, Bool.false_eq_true,
      ↓reduceIte] at h
    split at h
    · cases h
    · split at h
      · assumption
      · cases h
  intro x hx
  apply Classical.byContradiction
  intro hn
  let K := sch.gapKeys dom
  let n := sch.measures.length
  let v := take (repv K x) n
  have hm : v ∈ sch.gapPoints dom := by
    simp only [Schedule.gapPoints, DLaw.gaps, List.mem_filter, Bool.and_eq_true, List.all_eq_true,
      Bool.not_eq_true']
    refine ⟨take_repv_mem _ _ _, ?_, fun d hd' => ?_⟩
    · rw [eval_gridPoint K n x _ (fun p hp' => mem_dedup.2 (List.mem_append_right _ hp'))
        (Condition.scoped hd)]
      exact (dom.eval_compile x).2 hx
    · simp only [GLaw.toDLaw, List.mem_map] at hd'
      obtain ⟨g, hg', rfl⟩ := hd'
      obtain ⟨r, hr, _, eo, ew⟩ := of_mem_toGLaw sch hg'
      show g.cond.eval (vecFun v) = false
      rw [← ew, eval_gridPoint K n x _
        (fun p hp' => mem_dedup.2 (List.mem_append_left _ (List.mem_flatMap.2 ⟨g, hg', ew ▸ hp'⟩)))
        (scoped_of_problems hp hr)]
      cases e : r.when.compile.eval x
      · rfl
      · exact absurd ⟨r, hr, g.out, eo, (r.when.eval_compile x).1 e⟩ hn
  rw [hg] at hm
  exact List.not_mem_nil _ hm

/-- **Gap counterexamples are real**: each listed point is in the domain and no rule applies. -/
theorem checkGaps_found {dom : Condition} {limit : Nat} {vs : List (List Nat)}
    (h : checkGaps sch dom limit = .found vs) {v : List Nat} (hv : v ∈ vs) :
    dom.Holds (vecFun v) ∧ ∀ r ∈ sch.rules, ¬ r.when.Holds (vecFun v) := by
  obtain ⟨hp, hd⟩ := checkGaps_parts h (by intro ps hc; cases hc)
  have hvs : vs = sch.gapPoints dom := by
    unfold checkGaps at h
    simp only [hp, hd, List.append_nil, List.isEmpty_nil, Bool.not_true, Bool.false_eq_true,
      ↓reduceIte] at h
    split at h
    · cases h
    · split at h
      · cases h
      · injection h with h; exact h.symm
  rw [hvs] at hv
  simp only [Schedule.gapPoints, DLaw.gaps, List.mem_filter, Bool.and_eq_true, List.all_eq_true,
    Bool.not_eq_true'] at hv
  obtain ⟨_, hdom, hn⟩ := hv
  refine ⟨(dom.eval_compile _).1 hdom, fun r hr hw => ?_⟩
  cases hro : r.out with
  | computed w =>
    have hu : Unsupported.computedOutcome r.cite w ∈ sch.problems :=
      List.mem_flatMap.2 ⟨r, hr, by simp [ruleProblems, hro]⟩
    rw [hp] at hu; cases hu
  | fixed o =>
    have := hn _ (List.mem_map_of_mem _ (mem_toGLaw sch hr hro))
    simp only at this
    rw [(r.when.eval_compile _).2 hw] at this
    cases this

theorem not_complete_of_found {dom : Condition} {limit : Nat} {vs : List (List Nat)}
    (h : checkGaps sch dom limit = .found vs) {v : List Nat} (hv : v ∈ vs) : ¬ sch.Complete dom := by
  intro hc
  obtain ⟨hdom, hn⟩ := checkGaps_found h hv
  obtain ⟨r, hr, _, _, hw⟩ := hc _ hdom
  exact hn r hr hw

end Schedule

/-! ## Outcomes: exact values and bounds -/

/-- Outcomes and what they make lawful, with a clash test proved to mean "no conduct honours
both". -/
structure Outcomes (Out C : Type) where
  clash : Out → Out → Bool
  lawful : Out → C → Prop
  clash_iff : ∀ o₁ o₂, clash o₁ o₂ = true ↔ ∀ c, ¬ (lawful o₁ c ∧ lawful o₂ c)

/-- A norm fixes one value: two outcomes clash when they differ. -/
def Outcomes.exact (C : Type) [DecidableEq C] : Outcomes C C where
  clash a b := decide (a ≠ b)
  lawful o c := c = o
  clash_iff a b := by
    simp only [decide_eq_true_eq]
    exact ⟨fun h c ⟨h₁, h₂⟩ => h (h₁.symm.trans h₂), fun h e => h a ⟨rfl, e ▸ rfl⟩⟩

/-- The whole values a norm allows for a quantity: from `lo` to `hi` inclusive (`none`: no upper
bound). "at most 30 days" is `⟨0, some 30⟩`, "at least 100 KM" in fening `⟨10000, none⟩`. -/
structure Bound where
  lo : Nat := 0
  hi : Option Nat := none
  deriving DecidableEq, Repr

def Bound.Allows (b : Bound) (v : Nat) : Prop := b.lo ≤ v ∧ ∀ h, b.hi = some h → v ≤ h

/-- Two bounds clash when no value meets both. -/
def Bound.clash (a b : Bound) : Bool :=
  match a.hi, b.hi with
  | none, none => false
  | some h, none => decide (h < max a.lo b.lo)
  | none, some h => decide (h < max a.lo b.lo)
  | some h₁, some h₂ => decide (min h₁ h₂ < max a.lo b.lo)

theorem Bound.clash_iff (a b : Bound) : a.clash b = true ↔ ∀ v, ¬ (a.Allows v ∧ b.Allows v) := by
  obtain ⟨la, ha⟩ := a
  obtain ⟨lb, hb⟩ := b
  constructor
  · intro hc v ⟨⟨hla, hha⟩, ⟨hlb, hhb⟩⟩
    dsimp only at hla hlb
    cases ha with
    | none => cases hb with
      | none => cases hc
      | some h₂ =>
        have := hhb h₂ rfl
        simp only [Bound.clash, decide_eq_true_eq] at hc
        omega
    | some h₁ => cases hb with
      | none =>
        have := hha h₁ rfl
        simp only [Bound.clash, decide_eq_true_eq] at hc
        omega
      | some h₂ =>
        have := hha h₁ rfl
        have := hhb h₂ rfl
        simp only [Bound.clash, decide_eq_true_eq] at hc
        omega
  · intro hn
    cases ha with
    | none => cases hb with
      | none =>
        exact absurd ⟨⟨Nat.le_max_left la lb, fun _ e => by cases e⟩,
          ⟨Nat.le_max_right la lb, fun _ e => by cases e⟩⟩ (hn (max la lb))
      | some h₂ =>
        simp only [Bound.clash, decide_eq_true_eq]
        apply Nat.lt_of_not_le
        intro hle
        exact hn (max la lb) ⟨⟨Nat.le_max_left la lb, fun _ e => by cases e⟩,
          ⟨Nat.le_max_right la lb, fun _ e => by cases e; exact hle⟩⟩
    | some h₁ => cases hb with
      | none =>
        simp only [Bound.clash, decide_eq_true_eq]
        apply Nat.lt_of_not_le
        intro hle
        exact hn (max la lb) ⟨⟨Nat.le_max_left la lb, fun _ e => by cases e; exact hle⟩,
          ⟨Nat.le_max_right la lb, fun _ e => by cases e⟩⟩
      | some h₂ =>
        simp only [Bound.clash, decide_eq_true_eq]
        apply Nat.lt_of_not_le
        intro hle
        exact hn (max la lb) ⟨⟨Nat.le_max_left la lb, fun _ e => by
            cases e; exact Nat.le_trans hle (Nat.min_le_left _ _)⟩,
          ⟨Nat.le_max_right la lb, fun _ e => by cases e; exact Nat.le_trans hle (Nat.min_le_right _ _)⟩⟩

def Outcomes.bounds : Outcomes Bound Nat where
  clash := Bound.clash
  lawful := Bound.Allows
  clash_iff := Bound.clash_iff

/-! ## BiH norms on the grid -/

section Adapter

variable {S C Out : Type}

/-- How a situation gives the measures: `read` its values; `build` makes a situation with given values
of the declared measures (so a grid point is a situation). -/
structure Reading (S : Type) where
  measures : List Measure
  read : S → Nat → Nat
  build : (Nat → Nat) → S
  read_build : ∀ x i, i < measures.length → read (build x) i = x i

/-- A BiH norm whose conditions (its own, **minus its exceptions**) are a threshold condition on the
measures, and that makes lawful what one outcome allows. -/
structure ThresholdNorm (S C Out : Type) (O : Outcomes Out C) (R : Reading S) where
  norm : Norm S C
  when : Condition
  out : Out
  applies_iff : ∀ s, norm.applies s ↔ when.Holds (R.read s)
  deontic_eq : norm.deontic = .duty fun _ c => O.lawful out c

variable {O : Outcomes Out C} {R : Reading S}

def ThresholdNorm.rule (n : ThresholdNorm S C Out O R) : Rule Out :=
  ⟨n.norm.source.article, n.when, .fixed n.out⟩

def schedule (O : Outcomes Out C) (R : Reading S) (ns : List (ThresholdNorm S C Out O R)) :
    Schedule Out :=
  ⟨R.measures, ns.map ThresholdNorm.rule, O.clash⟩

/-- A condition looks only at the declared measures, so it agrees on a situation built from the
values `x` and on `x`. -/
theorem holds_read_build {c : Condition} (hc : ∀ p ∈ c.compile.consts, p.1 < R.measures.length)
    (x : Nat → Nat) : c.Holds (R.read (R.build x)) ↔ c.Holds x := by
  rw [← c.eval_compile, ← c.eval_compile,
    c.compile.eval_congr _ _ fun p hp => R.read_build x p.1 (hc p hp)]

theorem collide_iff (a b : ThresholdNorm S C Out O R) (s : S) :
    Collide a.norm b.norm s ↔
      a.when.Holds (R.read s) ∧ b.when.Holds (R.read s) ∧ O.clash a.out b.out = true := by
  rw [O.clash_iff, ← a.applies_iff, ← b.applies_iff]
  unfold Collide
  rw [a.deontic_eq, b.deontic_eq]
  exact Iff.rfl

/-- **Verified: no collision.** If the overlap check on the norms' schedule answers `none`, no two
of the norms collide in any situation, exceptions included. -/
theorem noCollision {ns : List (ThresholdNorm S C Out O R)} {limit : Nat}
    (h : checkOverlaps (schedule O R ns) limit = .none) :
    ∀ a ∈ ns, ∀ b ∈ ns, ∀ s, ¬ Collide a.norm b.norm s := by
  intro a ha b hb s hc
  obtain ⟨h₁, h₂, cl⟩ := (collide_iff a b s).1 hc
  have := Schedule.checkOverlaps_none h (R.read s) a.rule b.rule a.out b.out
    (List.mem_map_of_mem _ ha) (List.mem_map_of_mem _ hb) rfl rfl h₁ h₂
  change O.clash a.out b.out = false at this
  rw [this] at cl; cases cl

/-- **A grid entry is a collision.** Every entry of `found` gives two of the norms (by citation) and
a situation, built from the listed values, in which they collide. -/
theorem collide_of_found {ns : List (ThresholdNorm S C Out O R)} {limit : Nat}
    {es : List (List Nat × String × String)} (h : checkOverlaps (schedule O R ns) limit = .found es)
    {v : List Nat} {c₁ c₂ : String} (hv : (v, c₁, c₂) ∈ es) :
    ∃ a ∈ ns, ∃ b ∈ ns, a.norm.source.article = c₁ ∧ b.norm.source.article = c₂ ∧
      Collide a.norm b.norm (R.build (vecFun v)) := by
  obtain ⟨r₁, hr₁, r₂, hr₂, o₁, o₂, ec₁, ec₂, eo₁, eo₂, h₁, h₂, cl⟩ :=
    Schedule.checkOverlaps_found h hv
  have hp : (schedule O R ns).problems = [] := Schedule.problems_nil_of_checkOverlaps
    (by intro ps hc; rw [h] at hc; cases hc)
  obtain ⟨a, ha, rfl⟩ := List.mem_map.1 hr₁
  obtain ⟨b, hb, rfl⟩ := List.mem_map.1 hr₂
  simp only [ThresholdNorm.rule, Outcome.fixed.injEq] at eo₁ eo₂
  subst eo₁; subst eo₂
  refine ⟨a, ha, b, hb, ec₁, ec₂, (collide_iff a b _).2 ⟨?_, ?_, cl⟩⟩
  · exact (holds_read_build (Schedule.scoped_of_problems hp hr₁) _).2 h₁
  · exact (holds_read_build (Schedule.scoped_of_problems hp hr₂) _).2 h₂

end Adapter

/-! ## Permissions on the grid (MH-369)

`ThresholdNorm` takes duties only. A permission makes lawful conduct **allowed** where it applies;
it clashes with a duty when it allows some conduct the duty does not make lawful, and never with
another permission (`Deontic.Clash`). For that the outcomes need a second test, `escapes`, proved
to mean "some conduct one outcome allows that the other does not" (`PermOutcomes`). A mixed list of
duties and permissions becomes a schedule over `Stance × Out`, whose clash test is proved to be
`Deontic.Clash` (`PermOutcomes.clashS_iff`), so the checks and their correctness theorems apply
unchanged and a grid entry is again a `Collide`. -/

open BihLaw.Search (Stance)

/-- Outcomes with a test for "the first allows some conduct the second does not make lawful". -/
structure PermOutcomes (Out C : Type) extends Outcomes Out C where
  escapes : Out → Out → Bool
  escapes_iff : ∀ p d, escapes p d = true ↔ ∃ c, lawful p c ∧ ¬ lawful d c

/-- Exact values: a permission allowing value `p` escapes a duty fixing `d` when `p ≠ d`. -/
def PermOutcomes.exact (C : Type) [DecidableEq C] : PermOutcomes C C where
  toOutcomes := Outcomes.exact C
  escapes p d := decide (p ≠ d)
  escapes_iff p d := by
    show decide (p ≠ d) = true ↔ ∃ c, c = p ∧ ¬ c = d
    simp only [decide_eq_true_eq]
    exact ⟨fun h => ⟨p, rfl, h⟩, fun ⟨c, h₁, h₂⟩ e => h₂ (h₁.trans e)⟩

/-- Some value `p` allows lies outside `d`: below `d.lo`, or above `d.hi`. -/
def Bound.escapes (p d : Bound) : Bool :=
  match p.hi, d.hi with
  | none, none => decide (p.lo < d.lo)
  | none, some _ => true
  | some ph, none => decide (p.lo ≤ ph ∧ p.lo < d.lo)
  | some ph, some h => decide (p.lo ≤ ph ∧ (p.lo < d.lo ∨ h < ph))

theorem Bound.escapes_iff (p d : Bound) :
    p.escapes d = true ↔ ∃ v, p.Allows v ∧ ¬ d.Allows v := by
  obtain ⟨pl, ph⟩ := p
  obtain ⟨dl, dh⟩ := d
  cases ph with
  | none => cases dh with
    | none =>
      simp only [Bound.escapes, Bound.Allows, decide_eq_true_eq, reduceCtorEq, false_implies,
        implies_true, and_true]
      exact ⟨fun h => ⟨pl, Nat.le_refl _, by omega⟩, fun ⟨v, h₁, h₂⟩ => by omega⟩
    | some h =>
      simp only [Bound.escapes, Bound.Allows, reduceCtorEq, false_implies, implies_true, and_true,
        Option.some.injEq, forall_eq', true_iff]
      exact ⟨max pl (h + 1), Nat.le_max_left _ _, by omega⟩
  | some ph => cases dh with
    | none =>
      simp only [Bound.escapes, Bound.Allows, decide_eq_true_eq, reduceCtorEq, false_implies,
        implies_true, and_true, Option.some.injEq, forall_eq']
      exact ⟨fun ⟨h₁, h₂⟩ => ⟨pl, ⟨Nat.le_refl _, h₁⟩, by omega⟩, fun ⟨v, ⟨h₁, h₂⟩, h₃⟩ => by omega⟩
    | some h =>
      simp only [Bound.escapes, Bound.Allows, decide_eq_true_eq, Option.some.injEq, forall_eq']
      constructor
      · rintro ⟨h₁, h₂ | h₂⟩
        · exact ⟨pl, ⟨Nat.le_refl _, h₁⟩, by omega⟩
        · exact ⟨ph, ⟨h₁, Nat.le_refl _⟩, by omega⟩
      · rintro ⟨v, ⟨h₁, h₂⟩, h₃⟩
        omega

/-- Bounds: a permission allowing the values of `p` escapes a duty requiring a value in `d`. -/
def PermOutcomes.bounds : PermOutcomes Bound Nat where
  toOutcomes := Outcomes.bounds
  escapes := Bound.escapes
  escapes_iff := Bound.escapes_iff

/-- **Set-valued outcomes** (MH-383): a norm names a set of conducts, listed ('otvoreni ili ograničeni
postupak, ili pregovarački postupak …'). A conduct is lawful when it is a member. Two duties clash when no
conduct is in both lists (`clash_iff`: no conduct honours both); a permission escapes a duty when it allows a
member the duty does not list. A duty fixing one value is the one-member list. -/
def Outcomes.oneOf (C : Type) [DecidableEq C] : Outcomes (List C) C where
  clash a b := a.all fun c => !decide (c ∈ b)
  lawful o c := c ∈ o
  clash_iff a b := by
    simp only [List.all_eq_true, Bool.not_eq_true', decide_eq_false_iff_not]
    exact ⟨fun h c ⟨h₁, h₂⟩ => h c h₁ h₂, fun h c h₁ h₂ => h c ⟨h₁, h₂⟩⟩

def PermOutcomes.oneOf (C : Type) [DecidableEq C] : PermOutcomes (List C) C where
  toOutcomes := Outcomes.oneOf C
  escapes p d := p.any fun c => !decide (c ∈ d)
  escapes_iff p d := by
    show (p.any fun c => !decide (c ∈ d)) = true ↔ ∃ c, c ∈ p ∧ ¬ c ∈ d
    simp only [List.any_eq_true, Bool.not_eq_true', decide_eq_false_iff_not]

section Mixed

variable {S C Out : Type}

/-- The clash test of two stances with their outcomes: two duties by `clash`, a permission and a duty
(either order) by `escapes`, two permissions never. -/
def PermOutcomes.clashS (O : PermOutcomes Out C) : Stance × Out → Stance × Out → Bool
  | (.duty, a), (.duty, b) => O.clash a b
  | (.permission, p), (.duty, d) => O.escapes p d
  | (.duty, d), (.permission, p) => O.escapes p d
  | (.permission, _), (.permission, _) => false

/-- **The clash test is `Deontic.Clash`**, in every situation, for every pair of stances. -/
theorem PermOutcomes.clashS_iff (O : PermOutcomes Out C) (k₁ k₂ : Stance) (o₁ o₂ : Out) (s : S) :
    O.clashS (k₁, o₁) (k₂, o₂) = true ↔
      Deontic.Clash (k₁.deontic fun (_ : S) c => O.lawful o₁ c) (k₂.deontic fun _ c => O.lawful o₂ c) s := by
  cases k₁ <;> cases k₂
  · exact O.clash_iff o₁ o₂
  · exact O.escapes_iff o₂ o₁
  · exact O.escapes_iff o₁ o₂
  · exact ⟨fun h => Bool.noConfusion h, fun h => h.elim⟩

variable {O : PermOutcomes Out C} {R : Reading S}

/-- A BiH **permission** whose conditions (its own, minus its exceptions) are a threshold condition on
the measures, and that allows what one outcome makes lawful. -/
structure PermissionNorm (S C Out : Type) (O : PermOutcomes Out C) (R : Reading S) where
  norm : Norm S C
  when : Condition
  out : Out
  applies_iff : ∀ s, norm.applies s ↔ when.Holds (R.read s)
  deontic_eq : norm.deontic = .permission fun _ c => O.lawful out c

/-- A duty (`ThresholdNorm`) or a permission (`PermissionNorm`) on the grid. -/
structure MixedThresholdNorm (S C Out : Type) (O : PermOutcomes Out C) (R : Reading S) where
  norm : Norm S C
  when : Condition
  stance : Stance
  out : Out
  applies_iff : ∀ s, norm.applies s ↔ when.Holds (R.read s)
  deontic_eq : norm.deontic = stance.deontic fun _ c => O.lawful out c

def ThresholdNorm.toMixed (n : ThresholdNorm S C Out O.toOutcomes R) : MixedThresholdNorm S C Out O R :=
  ⟨n.norm, n.when, .duty, n.out, n.applies_iff, n.deontic_eq⟩

def PermissionNorm.toMixed (n : PermissionNorm S C Out O R) : MixedThresholdNorm S C Out O R :=
  ⟨n.norm, n.when, .permission, n.out, n.applies_iff, n.deontic_eq⟩

namespace MixedThresholdNorm

def rule (n : MixedThresholdNorm S C Out O R) : Rule (Stance × Out) :=
  ⟨n.norm.source.article, n.when, .fixed (n.stance, n.out)⟩

end MixedThresholdNorm

/-- The schedule of a mixed list: outcomes are stances with their outcomes, clashing by `clashS`. -/
def mixedSchedule (O : PermOutcomes Out C) (R : Reading S) (ns : List (MixedThresholdNorm S C Out O R)) :
    Schedule (Stance × Out) :=
  ⟨R.measures, ns.map MixedThresholdNorm.rule, O.clashS⟩

namespace MixedThresholdNorm

theorem collide_iff (a b : MixedThresholdNorm S C Out O R) (s : S) :
    Collide a.norm b.norm s ↔
      a.when.Holds (R.read s) ∧ b.when.Holds (R.read s) ∧ O.clashS (a.stance, a.out) (b.stance, b.out) = true := by
  rw [O.clashS_iff _ _ _ _ s, ← a.applies_iff, ← b.applies_iff, ← a.deontic_eq, ← b.deontic_eq]
  exact Iff.rfl

/-- Two permissions never collide, whatever their conditions. -/
theorem not_collide_of_permissions {a b : MixedThresholdNorm S C Out O R}
    (ha : a.stance = .permission) (hb : b.stance = .permission) (s : S) : ¬ Collide a.norm b.norm s := by
  intro h
  have := ((collide_iff a b s).1 h).2.2
  rw [ha, hb] at this
  cases this

/-- **Verified: no collision** in a mixed list. If the overlap check on the norms' schedule answers
`none`, no two of the norms (duties or permissions) collide in any situation, exceptions included. -/
theorem noCollision {ns : List (MixedThresholdNorm S C Out O R)} {limit : Nat}
    (h : checkOverlaps (mixedSchedule O R ns) limit = .none) :
    ∀ a ∈ ns, ∀ b ∈ ns, ∀ s, ¬ Collide a.norm b.norm s := by
  intro a ha b hb s hc
  obtain ⟨h₁, h₂, cl⟩ := (collide_iff a b s).1 hc
  have := Schedule.checkOverlaps_none h (R.read s) a.rule b.rule (a.stance, a.out) (b.stance, b.out)
    (List.mem_map_of_mem _ ha) (List.mem_map_of_mem _ hb) rfl rfl h₁ h₂
  change O.clashS (a.stance, a.out) (b.stance, b.out) = false at this
  rw [this] at cl; cases cl

/-- **A grid entry is a collision** in a mixed list: two of the norms (by citation) and a situation,
built from the listed values, in which they collide. -/
theorem collide_of_found {ns : List (MixedThresholdNorm S C Out O R)} {limit : Nat}
    {es : List (List Nat × String × String)} (h : checkOverlaps (mixedSchedule O R ns) limit = .found es)
    {v : List Nat} {c₁ c₂ : String} (hv : (v, c₁, c₂) ∈ es) :
    ∃ a ∈ ns, ∃ b ∈ ns, a.norm.source.article = c₁ ∧ b.norm.source.article = c₂ ∧
      Collide a.norm b.norm (R.build (vecFun v)) := by
  obtain ⟨r₁, hr₁, r₂, hr₂, o₁, o₂, ec₁, ec₂, eo₁, eo₂, h₁, h₂, cl⟩ :=
    Schedule.checkOverlaps_found h hv
  have hp : (mixedSchedule O R ns).problems = [] := Schedule.problems_nil_of_checkOverlaps
    (by intro ps hc; rw [h] at hc; cases hc)
  obtain ⟨a, ha, rfl⟩ := List.mem_map.1 hr₁
  obtain ⟨b, hb, rfl⟩ := List.mem_map.1 hr₂
  simp only [MixedThresholdNorm.rule, Outcome.fixed.injEq] at eo₁ eo₂
  subst eo₁; subst eo₂
  refine ⟨a, ha, b, hb, ec₁, ec₂, (collide_iff a b _).2 ⟨?_, ?_, cl⟩⟩
  · exact (holds_read_build (Schedule.scoped_of_problems hp hr₁) _).2 h₁
  · exact (holds_read_build (Schedule.scoped_of_problems hp hr₂) _).2 h₂

end MixedThresholdNorm

end Mixed

/-! ## Bounds as a share of a measure (MH-387)

'Garancija … neće preći 1,5% procijenjene vrijednosti ugovora': the upper end of the bound is not a constant
but a **share of a measure** of the case. `Lim` is a constant or the share `p/q` of measure `m`, rounded down
to whole units; rounding down is no reading, because the conduct is counted in whole units too
(`Lim.share_exact`: a whole amount is at most `p/q` of `x` exactly when it is at most `⌊x·p/q⌋`). At each
value of the measures a share bound is a `Bound` (`SBound.at`), so `Bound.clash_iff` and `Bound.escapes_iff`
hold for it pointwise.

The grid stays exact because the clash of two stanced share bounds is itself a threshold condition on the
measures (`clashSC`): `⌊x·p/q⌋ < L` holds exactly when `x < ⌈L·q/p⌉` (`share_lt_iff`), so each comparison of a
share with a constant adds one **derived threshold** to the measure the share is of. `clashSC_iff` proves the
condition equal to `PermOutcomes.bounds.clashS` at every value. A probe on the conjunction of two rules'
conditions with their `clashSC` therefore has those derived thresholds among its constants, and the grid of
`checkGaps` decides it for every value (`checkGaps_none`, `checkGaps_found`), with no monotonicity argument.
What the condition cannot express it marks `computed` (two different shares compared; a share with `p = 0`
or `q = 0`), which every check answers `unsupported`. -/

/-- The upper end of a bound: a constant, or the share `p/q` of measure `m` rounded down. -/
inductive Lim where
  | const (k : Nat)
  | share (m p q : Nat)
  deriving DecidableEq, Repr

/-- The limit at the values `x` of the measures. -/
def Lim.at (x : Nat → Nat) : Lim → Nat
  | .const k => k
  | .share m p q => x m * p / q

/-- **Rounding down is exact** for a ceiling on whole units: a whole amount `a` is at most `p/q` of `v`
(`a · q ≤ v · p`) exactly when it is at most `⌊v · p / q⌋`. -/
theorem Lim.share_exact {a v p q : Nat} (hq : 0 < q) : a ≤ v * p / q ↔ a * q ≤ v * p :=
  Nat.le_div_iff_mul_le hq

/-- A bound whose upper end may be a share of a measure (`hi = none`: no upper end). -/
structure SBound where
  lo : Nat := 0
  hi : Option Lim := none
  deriving DecidableEq, Repr

/-- The bound at the values `x` of the measures. -/
def SBound.at (x : Nat → Nat) (b : SBound) : Bound := ⟨b.lo, b.hi.map (Lim.at x)⟩

/-- `⌊x · p / q⌋ < L` exactly when `x < ⌈L · q / p⌉`: the derived threshold. -/
theorem share_lt_iff {x p q L : Nat} (hp : 0 < p) (hq : 0 < q) :
    x * p / q < L ↔ x < (L * q + p - 1) / p := by
  rw [Nat.div_lt_iff_lt_mul hq, show (x < (L * q + p - 1) / p) ↔ (x + 1 ≤ (L * q + p - 1) / p) from Iff.rfl,
    Nat.le_div_iff_mul_le hp, Nat.succ_mul]
  generalize x * p = a
  generalize L * q = b
  omega

/-- The unit of measure `m` (empty if undeclared; `Condition.problems` reports that). -/
def unitOf (ms : List Measure) (m : Nat) : String := (ms[m]?.map Measure.unit).getD ""

/-- A condition for a decided truth value. -/
def ofBool (b : Bool) : Condition := if b then .always else .not .always

theorem holds_ofBool (b : Bool) (x : Nat → Nat) : (ofBool b).Holds x ↔ b = true := by
  cases b <;> simp [ofBool, Condition.Holds]

theorem problems_ofBool (ms : List Measure) (b : Bool) : (ofBool b).problems ms = [] := by
  cases b <;> rfl

/-- "The limit is below `L`" as a threshold condition. -/
def Lim.ltC (ms : List Measure) (L : Nat) : Lim → Condition
  | .const k => ofBool (decide (k < L))
  | .share m p q =>
    if 0 < p ∧ 0 < q then .atom (.cmp m .lt ((L * q + p - 1) / p) (unitOf ms m))
    else .atom (.computed "a share with p = 0 or q = 0")

theorem Lim.ltC_iff (ms : List Measure) (L : Nat) (l : Lim) (x : Nat → Nat) (h : (l.ltC ms L).problems ms = []) :
    (l.ltC ms L).Holds x ↔ l.at x < L := by
  cases l with
  | const k => simp [Lim.ltC, Lim.at, holds_ofBool]
  | share m p q =>
    by_cases hpq : 0 < p ∧ 0 < q
    · simp only [Lim.ltC, hpq, and_self, ↓reduceIte, Condition.Holds, Atom.Holds, Cmp.Holds, Lim.at]
      exact (share_lt_iff hpq.1 hpq.2).symm
    · simp [Lim.ltC, hpq, Condition.problems, Atom.problems] at h

/-! ### Two shares of one measure (MH-394)

`⌊x·p/q⌋ < ⌊x·p'/q'⌋` is no single threshold on `x`: for `p/q < p'/q'` it holds for every `x ≥ N` with
`N = ⌈q·q'/(p'q − pq')⌉` (there `x·p'/q' ≥ x·p/q + 1`, `share_lt_share_of_ge`), but below `N` only for some `x`.
It is decided as a **finite case split**: `x ≥ N`, or `x` is one of the `k < N` where it holds, listed by
computation (`shareBelow`). For `p/q ≥ p'/q'` it never holds (`share_le_share`). Shares of two different measures
are not compared. -/

/-- `x` equals one of the constants `ks` (measure `m`, in `u`). -/
def eqAny (m : Nat) (u : String) : List Nat → Condition
  | [] => .not .always
  | k :: ks => .or (.atom (.cmp m .eq k u)) (eqAny m u ks)

theorem holds_eqAny (m : Nat) (u : String) (ks : List Nat) (x : Nat → Nat) :
    (eqAny m u ks).Holds x ↔ x m ∈ ks := by
  induction ks with
  | nil => simp [eqAny, Condition.Holds]
  | cons k ks ih => simp [eqAny, Condition.Holds, Atom.Holds, Cmp.Holds, ih]

/-- From this point on the share `p'/q'` is always above the share `p/q` (`d = p'q − pq' > 0`):
`⌈q·q' / d⌉`. -/
def shareGap (p q p' q' : Nat) : Nat := (q * q' + (p' * q - p * q') - 1) / (p' * q - p * q')

/-- The values below `shareGap` where the share `p/q` is below the share `p'/q'`. -/
def shareBelow (p q p' q' : Nat) : List Nat :=
  (List.range (shareGap p q p' q')).filter fun k => decide (k * p / q < k * p' / q')

private theorem le_of_mul_le_mul_right' {a b c : Nat} (hc : 0 < c) (h : a * c ≤ b * c) : a ≤ b :=
  Nat.le_of_mul_le_mul_left (by rwa [Nat.mul_comm c a, Nat.mul_comm c b]) hc

/-- A share never falls below a share that is not larger. -/
theorem share_le_share {x p q p' q' : Nat} (hq : 0 < q) (hq' : 0 < q') (hle : p' * q ≤ p * q') :
    x * p' / q' ≤ x * p / q := by
  rw [Nat.le_div_iff_mul_le hq]
  apply le_of_mul_le_mul_right' hq'
  have h1 : x * p' / q' * q' ≤ x * p' := Nat.div_mul_le_self _ _
  calc x * p' / q' * q * q' = x * p' / q' * q' * q := Nat.mul_right_comm _ _ _
    _ ≤ x * p' * q := Nat.mul_le_mul_right _ h1
    _ = x * (p' * q) := by rw [Nat.mul_assoc]
    _ ≤ x * (p * q') := Nat.mul_le_mul_left _ hle
    _ = x * p * q' := by rw [Nat.mul_assoc]

/-- Once `x · (p'q − pq') ≥ q·q'`, the larger share is above the smaller one by at least one unit. -/
theorem share_lt_share_of_ge {x p q p' q' : Nat} (hq : 0 < q) (hq' : 0 < q')
    (hx : q * q' ≤ x * (p' * q - p * q')) : x * p / q < x * p' / q' := by
  show x * p / q + 1 ≤ x * p' / q'
  rw [Nat.le_div_iff_mul_le hq']
  apply le_of_mul_le_mul_right' hq
  have h1 : x * p / q * q ≤ x * p := Nat.div_mul_le_self _ _
  have h2 : x * (p' * q - p * q') = x * p' * q - x * p * q' := by
    rw [Nat.mul_sub_left_distrib, Nat.mul_assoc, Nat.mul_assoc]
  have h3 : x * p / q * q * q' ≤ x * p * q' := Nat.mul_le_mul_right _ h1
  have h4 : (x * p / q + 1) * q' * q = x * p / q * q * q' + q * q' := by
    rw [Nat.add_mul, Nat.add_mul, Nat.one_mul, Nat.mul_right_comm (x * p / q) q' q, Nat.mul_comm q' q]
  have h5 : 0 < q * q' := Nat.mul_pos hq hq'
  rw [h4]
  rw [h2] at hx
  generalize x * p / q * q * q' = A at *
  generalize q * q' = B at *
  generalize x * p' * q = C at *
  generalize x * p * q' = D at *
  omega

theorem ge_shareGap_iff {x p q p' q' : Nat} (hd : p * q' < p' * q) :
    shareGap p q p' q' ≤ x ↔ q * q' ≤ x * (p' * q - p * q') := by
  have hd' : 0 < p' * q - p * q' := by omega
  unfold shareGap
  rw [← Nat.lt_succ_iff, Nat.div_lt_iff_lt_mul hd', Nat.succ_mul]
  generalize p' * q - p * q' = d at *
  generalize q * q' = a
  generalize x * d = b
  omega

/-- Two shares of one measure compared exactly: never when `p/q ≥ p'/q'`, otherwise from `shareGap` on and at
the listed values below it. -/
def shareLtShare (ms : List Measure) (m p q p' q' : Nat) : Condition :=
  if p' * q ≤ p * q' then .not .always
  else .or (.atom (.cmp m .ge (shareGap p q p' q') (unitOf ms m))) (eqAny m (unitOf ms m) (shareBelow p q p' q'))

theorem holds_shareLtShare (ms : List Measure) {m p q p' q' : Nat} (hq : 0 < q) (hq' : 0 < q')
    (x : Nat → Nat) :
    (shareLtShare ms m p q p' q').Holds x ↔ x m * p / q < x m * p' / q' := by
  unfold shareLtShare
  by_cases hle : p' * q ≤ p * q'
  · simp only [hle, ↓reduceIte, Condition.Holds, not_true, false_iff, Nat.not_lt]
    exact share_le_share hq hq' hle
  · have hd : p * q' < p' * q := by omega
    simp only [hle, ↓reduceIte, Condition.Holds, Atom.Holds, Cmp.Holds, holds_eqAny, shareBelow,
      List.mem_filter, List.mem_range, decide_eq_true_eq]
    constructor
    · rintro (h | ⟨_, h⟩)
      · exact share_lt_share_of_ge hq hq' ((ge_shareGap_iff hd).1 h)
      · exact h
    · intro h
      by_cases hx : shareGap p q p' q' ≤ x m
      · exact .inl hx
      · exact .inr ⟨by omega, h⟩

/-- "The first limit is below the second" as a threshold condition. Two shares of one measure are compared by
`shareLtShare` (MH-394); shares of two different measures, or with `p = 0` or `q = 0`, are not compared
(`computed`, so unsupported); a share is never below itself. -/
def Lim.lt2 (ms : List Measure) : Lim → Lim → Condition
  | .const a, .const b => ofBool (decide (a < b))
  | .share m p q, .const b => (Lim.share m p q).ltC ms b
  | .const a, .share m p q => .not ((Lim.share m p q).ltC ms (a + 1))
  | .share m p q, .share m' p' q' =>
    if m = m' ∧ p = p' ∧ q = q' then .not .always
    else if m ≠ m' then .atom (.computed "shares of two measures compared")
    else if 0 < p ∧ 0 < q ∧ 0 < p' ∧ 0 < q' then shareLtShare ms m p q p' q'
    else .atom (.computed "a share with p = 0 or q = 0")

theorem Lim.lt2_iff (ms : List Measure) (a b : Lim) (x : Nat → Nat) (h : (Lim.lt2 ms a b).problems ms = []) :
    (Lim.lt2 ms a b).Holds x ↔ a.at x < b.at x := by
  cases a with
  | const a => cases b with
    | const b => simp [Lim.lt2, Lim.at, holds_ofBool]
    | share m p q =>
      simp only [Lim.lt2, Condition.problems] at h
      simp only [Lim.lt2, Condition.Holds, Lim.ltC_iff ms _ _ x h, Lim.at]
      omega
  | share m p q => cases b with
    | const b =>
      simp only [Lim.lt2] at h ⊢
      exact Lim.ltC_iff ms b _ x h
    | share m' p' q' =>
      by_cases he : m = m' ∧ p = p' ∧ q = q'
      · obtain ⟨rfl, rfl, rfl⟩ := he
        simp [Lim.lt2, Condition.Holds]
      · by_cases hm : m ≠ m'
        · simp [Lim.lt2, he, hm, Condition.problems, Atom.problems] at h
        · have hm' : m = m' := Classical.byContradiction hm
          subst hm'
          by_cases hpos : 0 < p ∧ 0 < q ∧ 0 < p' ∧ 0 < q'
          · dsimp only [Lim.lt2, Lim.at]
            rw [if_neg he, if_neg hm, if_pos hpos]
            exact holds_shareLtShare ms hpos.2.1 hpos.2.2.2 x
          · dsimp only [Lim.lt2] at h
            rw [if_neg he, if_neg hm, if_neg hpos] at h
            simp [Condition.problems, Atom.problems] at h

/-- The clash of two duties with share bounds, as a threshold condition (`Bound.clash` at each value). -/
def SBound.clashC (ms : List Measure) (a b : SBound) : Condition :=
  match a.hi, b.hi with
  | none, none => .not .always
  | some h, none => h.ltC ms (max a.lo b.lo)
  | none, some h => h.ltC ms (max a.lo b.lo)
  | some h₁, some h₂ => .or (h₁.ltC ms (max a.lo b.lo)) (h₂.ltC ms (max a.lo b.lo))

/-- A permission with bound `p` escapes a duty with bound `d`, as a threshold condition (`Bound.escapes`). -/
def SBound.escC (ms : List Measure) (p d : SBound) : Condition :=
  match p.hi, d.hi with
  | none, none => ofBool (decide (p.lo < d.lo))
  | none, some _ => .always
  | some ph, none => .and (.not (ph.ltC ms p.lo)) (ofBool (decide (p.lo < d.lo)))
  | some ph, some h => .and (.not (ph.ltC ms p.lo)) (.or (ofBool (decide (p.lo < d.lo))) (Lim.lt2 ms h ph))

/-- The clash of two stanced share bounds as a threshold condition: two duties by `clashC`, a permission and
a duty by `escC`, two permissions never. -/
def clashSC (ms : List Measure) : Stance × SBound → Stance × SBound → Condition
  | (.duty, a), (.duty, b) => SBound.clashC ms a b
  | (.permission, p), (.duty, d) => SBound.escC ms p d
  | (.duty, d), (.permission, p) => SBound.escC ms p d
  | (.permission, _), (.permission, _) => .not .always

theorem SBound.clashC_iff (ms : List Measure) (a b : SBound) (x : Nat → Nat)
    (h : (SBound.clashC ms a b).problems ms = []) :
    (SBound.clashC ms a b).Holds x ↔ (a.at x).clash (b.at x) = true := by
  obtain ⟨la, ha⟩ := a
  obtain ⟨lb, hb⟩ := b
  cases ha with
  | none => cases hb with
    | none => simp [SBound.clashC, SBound.at, Bound.clash, Condition.Holds]
    | some h₂ =>
      simp only [SBound.clashC] at h ⊢
      simp only [Lim.ltC_iff ms _ _ x h, SBound.at, Option.map, Bound.clash, decide_eq_true_eq]
  | some h₁ => cases hb with
    | none =>
      simp only [SBound.clashC] at h ⊢
      simp only [Lim.ltC_iff ms _ _ x h, SBound.at, Option.map, Bound.clash, decide_eq_true_eq]
    | some h₂ =>
      simp only [SBound.clashC, Condition.problems, List.append_eq_nil] at h ⊢
      simp only [Condition.Holds, Lim.ltC_iff ms _ _ x h.1, Lim.ltC_iff ms _ _ x h.2, SBound.at, Option.map,
        Bound.clash, decide_eq_true_eq]
      omega

theorem SBound.escC_iff (ms : List Measure) (p d : SBound) (x : Nat → Nat)
    (h : (SBound.escC ms p d).problems ms = []) :
    (SBound.escC ms p d).Holds x ↔ (p.at x).escapes (d.at x) = true := by
  obtain ⟨lp, hp⟩ := p
  obtain ⟨ld, hd⟩ := d
  cases hp with
  | none => cases hd with
    | none => simp [SBound.escC, SBound.at, Bound.escapes, holds_ofBool]
    | some h₂ => simp [SBound.escC, SBound.at, Bound.escapes, Condition.Holds]
  | some ph => cases hd with
    | none =>
      simp only [SBound.escC, Condition.problems, List.append_eq_nil] at h ⊢
      simp only [Condition.Holds, Lim.ltC_iff ms _ _ x h.1, holds_ofBool, SBound.at, Option.map, Bound.escapes,
        decide_eq_true_eq]
      omega
    | some h₂ =>
      simp only [SBound.escC, Condition.problems, List.append_eq_nil] at h ⊢
      simp only [Condition.Holds, Lim.ltC_iff ms _ _ x h.1, holds_ofBool, Lim.lt2_iff ms _ _ x h.2.2,
        SBound.at, Option.map, Bound.escapes, decide_eq_true_eq]
      omega

/-- **The share clash is a threshold condition**: wherever `clashSC` has no unsupported part, it holds at
the values `x` exactly when the two stanced bounds, evaluated at `x`, clash (`PermOutcomes.clashS`, itself
`Deontic.Clash` by `PermOutcomes.clashS_iff`). -/
theorem clashSC_iff (ms : List Measure) (k₁ k₂ : Stance) (b₁ b₂ : SBound) (x : Nat → Nat)
    (h : (clashSC ms (k₁, b₁) (k₂, b₂)).problems ms = []) :
    (clashSC ms (k₁, b₁) (k₂, b₂)).Holds x ↔
      PermOutcomes.bounds.clashS (k₁, b₁.at x) (k₂, b₂.at x) = true := by
  cases k₁ <;> cases k₂
  · exact SBound.clashC_iff ms b₁ b₂ x h
  · exact SBound.escC_iff ms b₂ b₁ x h
  · exact SBound.escC_iff ms b₁ b₂ x h
  · simp [clashSC, Condition.Holds, PermOutcomes.clashS]

end BihLaw.Threshold
