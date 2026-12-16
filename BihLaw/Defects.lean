import BihLaw.Defeasible

/-!
# BihLaw.Defects

Lean predicates for two defect kinds of `docs/method.md` "Defects other than conflicts" (MH-346, MH-357):
a **dead rule** (a rule whose conditions, as written, can never hold together) and an **impossible
duty** (a duty that governs some situation in which no conduct complies with it). Both are statements
about **one** `Norm` of `BihLaw.Defeasible`, read with every condition of its article and the
definitions and scope articles it relies on. The other defect kinds (`gap`, `definition_defect`,
`inverted_rule`) have no predicate yet and stay candidates.

## Exceptions

* `DeadRule n` is about `n.scope`, the article's **own** conditions: `∀ s, ¬ n.scope s`. Exceptions
  are ignored on purpose. A rule that exceptions written elsewhere empty out is not a dead rule (the
  table in `docs/method.md`: "a rule an exception removes in some cases"; `BihLaw.Search`'s
  `unreachable` is that other, weaker notion). An exception can never make a live rule dead, nor a
  dead one live (`deadRule_exceptions`).
* `ImpossibleDuty n` is about `n.applies`, scope **and** exceptions: the witness must be a situation
  the duty actually governs. In a situation an exception removes, the duty asks nothing, so it is not
  impossible there (`not_impossibleDutyAt_of_defeated`).

## Open terms

`OpenTerm.Holds` is opaque: nothing about it can be proved or refuted.

* An open term in a dead rule's `scope` can never be what kills it: `∀ s, ¬ n.scope s` must follow
  from the formal conditions alone (`deadRule_of_formal`), and then the rule is dead however the body
  determines the term. A rule that would be dead only if a body determined a term one way is not
  provable here and stays a candidate. No hypothesis is ever needed, so a `DeadRule` theorem never
  rests on a human determination.
* An open term in an impossible duty's `scope` stays a **hypothesis**, as in `GenuineConflict`: the
  theorem takes `Determined [t] w` (or `t.Holds w`) for its witness `w`
  (`impossibleDuty_of_determined`), and the finding lists the term in `open_terms`. An open term in
  the duty's compliance condition ('u razumnom roku') cannot be refuted, so a proof that no conduct
  complies cannot rest on it; that candidate stays a candidate.

## What compliance means

`compliant s c` must say what the duty asks **and** what the legal order makes possible in `s`, each
from a provision read and quoted (`BihLaw/DefectsDemo.lean`: a certificate of entry can be enclosed only if it
exists, and čl. 12 issues it only after the entry). An impossible duty proved from a compliance
condition that is `False` by fiat proves nothing about the article; the cross-check compares these
conditions (`docs/method.md` "Cross-check").
-/

namespace BihLaw

variable {S C : Type}

/-! ## Dead rules -/

/-- A dead rule: the norm's own conditions, as written, hold in no situation. -/
def DeadRule (n : Norm S C) : Prop :=
  ∀ s, ¬ n.scope s

/-- A rule is live when one situation meets its conditions: the repaired controls prove this. -/
theorem not_deadRule_of_scope {n : Norm S C} {s : S} (h : n.scope s) : ¬ DeadRule n :=
  fun hd => hd s h

/-- A dead rule governs nothing, whatever its exceptions. -/
theorem DeadRule.not_applies {n : Norm S C} (h : DeadRule n) (s : S) : ¬ n.applies s :=
  fun ha => h s ha.1

/-- Exceptions do not change whether a rule is dead: it is a property of the article's own
conditions. -/
theorem deadRule_exceptions (n : Norm S C) (es : List (Exception S)) :
    DeadRule { n with exceptions := es } ↔ DeadRule n :=
  Iff.rfl

/-- A rule is dead when its conditions imply a formal condition no situation meets. The usual way to
prove one whose `scope` also holds an open term: the term plays no part. -/
theorem deadRule_of_formal {n : Norm S C} {P : S → Prop} (himp : ∀ s, n.scope s → P s)
    (hP : ∀ s, ¬ P s) : DeadRule n :=
  fun s h => hP s (himp s h)

/-- A dead rule collides with nothing, so it is part of no genuine conflict. -/
theorem DeadRule.not_genuine_left {a b : Norm S C} (h : DeadRule a) (s : S) :
    ¬ GenuineConflictAt a b s :=
  fun hg => h.not_applies s hg.1.1

theorem DeadRule.not_genuine_right {a b : Norm S C} (h : DeadRule b) (s : S) :
    ¬ GenuineConflictAt a b s :=
  fun hg => h.not_applies s hg.1.2.1

/-! ## Impossible duties -/

/-- No conduct meets the content in `s`. Only a duty can be impossible: a permission asks nothing. -/
def Deontic.Unmeetable : Deontic S C → S → Prop
  | .duty compliant, s => ∀ c, ¬ compliant s c
  | .permission _, _ => False

/-- The duty governs `s` (its conditions hold and no exception does) and no conduct complies in `s`. -/
def ImpossibleDutyAt (n : Norm S C) (s : S) : Prop :=
  n.applies s ∧ n.deontic.Unmeetable s

/-- An impossible duty: its scope is not empty, and in a situation it governs no conduct complies. -/
def ImpossibleDuty (n : Norm S C) : Prop :=
  ∃ s, ImpossibleDutyAt n s

/-- The predicate unfolded for a norm whose `deontic` is `.duty compliant`. -/
theorem impossibleDuty_iff {n : Norm S C} {compliant : S → C → Prop} (h : n.deontic = .duty compliant) :
    ImpossibleDuty n ↔ ∃ s, n.applies s ∧ ∀ c, ¬ compliant s c := by
  unfold ImpossibleDuty ImpossibleDutyAt
  rw [h]
  exact Iff.rfl

/-- A `Duty` of `BihLaw.Core` is impossible as a norm exactly when some situation falls under it and
no conduct complies there. -/
theorem impossibleDuty_toNorm (d : Duty S C) :
    ImpossibleDuty d.toNorm ↔ ∃ s, d.applies s ∧ ∀ c, ¬ d.compliant s c := by
  rw [impossibleDuty_iff (n := d.toNorm) rfl]
  constructor
  · intro ⟨s, ha, h⟩
    exact ⟨s, ha.1, h⟩
  · intro ⟨s, ha, h⟩
    exact ⟨s, Norm.applies_of_no_exceptions rfl ha, h⟩

/-- A permission is never an impossible duty. -/
theorem not_impossibleDuty_of_permission {n : Norm S C} {allows : S → C → Prop}
    (h : n.deontic = .permission allows) : ¬ ImpossibleDuty n := by
  intro ⟨_, _, hu⟩
  rw [h] at hu
  exact hu

/-- In a situation an exception removes the duty asks nothing there, so it is not impossible there. -/
theorem not_impossibleDutyAt_of_defeated {n : Norm S C} {s : S} (h : n.Defeated s) :
    ¬ ImpossibleDutyAt n s :=
  fun hi => Norm.not_applies_of_defeated h hi.1

/-- A dead rule is no impossible duty: an impossible duty needs a situation it governs. -/
theorem DeadRule.not_impossibleDuty {n : Norm S C} (h : DeadRule n) : ¬ ImpossibleDuty n :=
  fun ⟨s, ha, _⟩ => h.not_applies s ha

/-- A duty is possible (not an impossible duty) when every situation it governs has complying
conduct: the repaired controls prove this. -/
theorem not_impossibleDuty_of_meetable {n : Norm S C} {compliant : S → C → Prop}
    (h : n.deontic = .duty compliant) (hm : ∀ s, n.applies s → ∃ c, compliant s c) :
    ¬ ImpossibleDuty n := by
  rw [impossibleDuty_iff h]
  intro ⟨s, ha, hno⟩
  obtain ⟨c, hc⟩ := hm s ha
  exact hno c hc

/-- An impossible duty whose scope holds open terms: the body's determination that they are met in the
witness `w` is a hypothesis, never proved (list the terms in the finding's `open_terms`). -/
theorem impossibleDuty_of_determined {n : Norm S C} {compliant : S → C → Prop} {w : S}
    {ts : List (OpenTerm S)}
    (h : n.deontic = .duty compliant)
    (hscope : Determined ts w → n.scope w) (hdet : Determined ts w)
    (hexc : ∀ e ∈ n.exceptions, ¬ e.holds w) (hno : ∀ c, ¬ compliant w c) :
    ImpossibleDuty n :=
  (impossibleDuty_iff h).2 ⟨w, ⟨hscope hdet, hexc⟩, hno⟩

/-- An impossible duty clashes with every duty that governs the same situation, since no conduct meets
it alone. Such a pair is recorded as `impossible_duty` of the one norm, not as a `duty_conflict`
(`docs/method.md`, "Defects other than conflicts"). -/
theorem ImpossibleDutyAt.clash {a b : Norm S C} {s : S} {f g : S → C → Prop}
    (ha : a.deontic = .duty f) (hb : b.deontic = .duty g) (hi : ImpossibleDutyAt a s) :
    Deontic.Clash a.deontic b.deontic s := by
  have hu := hi.2
  rw [ha] at hu
  rw [ha, hb]
  exact fun c hc => hu c hc.1

end BihLaw
