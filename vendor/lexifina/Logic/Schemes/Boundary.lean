import Logic.Kernel.Law

/-!
# Logic.Schemes.Boundary: a threshold met from both sides, or from neither

Law sorts cases by a measure: an amount, a speed, a length, a date, an age. Where it splits the measure at a
threshold `a`, the two sides must meet exactly once. They do not when

* both sides are strict ("less than `a`", "more than `a`"): the threshold itself is on neither side, a **gap**
  (`strict_gap`);
* both sides are closed ("not more than `a`", "`a` or more"): the threshold is on both, a **contradiction** wherever
  the two sides yield outcomes that clash (`closed_contradiction`).

Measures are whole numbers in the provision's own smallest unit (a day, a millimetre, a hundredth of a mile an hour),
so the same two theorems serve every such fault. Dates count days, so "before 31 December" and "after 31 December" are
a strict split at 31 December.
-/

namespace Logic.Boundary

variable {Out : Type}

/-- A measure split at `a` into "less than `a`" and "more than `a`". -/
def strict (a : Nat) (below above : Out) (clash : Out → Out → Prop) (citeBelow citeAbove : String := "") : Law Nat Out where
  rules := [⟨citeBelow, fun x => x < a, fun _ => below⟩, ⟨citeAbove, fun x => a < x, fun _ => above⟩]
  clash := clash

/-- A strict split leaves the threshold itself unsettled: a gap at `a`, among the measures `dom` the law is meant to
settle. -/
def strict_gap (a : Nat) (below above : Out) (clash : Out → Out → Prop) (citeBelow citeAbove : String)
    (dom : Nat → Prop) (ha : dom a) : Gap (strict a below above clash citeBelow citeAbove) dom where
  case := a
  in_dom := ha
  uncovered := by
    intro r hr
    simp only [strict, List.mem_cons, List.not_mem_nil, or_false] at hr
    rcases hr with rfl | rfl <;> exact Nat.lt_irrefl a

/-- A measure split at `a` into "`a` or less" and "`a` or more". -/
def closed (a : Nat) (below above : Out) (clash : Out → Out → Prop) (citeBelow citeAbove : String := "") : Law Nat Out where
  rules := [⟨citeBelow, fun x => x ≤ a, fun _ => below⟩, ⟨citeAbove, fun x => a ≤ x, fun _ => above⟩]
  clash := clash

/-- A closed split settles the threshold twice: where the two outcomes clash, a contradiction at `a`. -/
def closed_contradiction (a : Nat) (below above : Out) (clash : Out → Out → Prop) (citeBelow citeAbove : String)
    (h : clash below above) : Contradiction (closed a below above clash citeBelow citeAbove) where
  case := a
  first := ⟨citeBelow, fun x => x ≤ a, fun _ => below⟩
  second := ⟨citeAbove, fun x => a ≤ x, fun _ => above⟩
  first_mem := List.Mem.head _
  second_mem := List.Mem.tail _ (List.Mem.head _)
  first_covers := Nat.le_refl a
  second_covers := Nat.le_refl a
  clash := h

/-- Two ranges of a measure, `[lo₁, hi₁]` and `[lo₂, hi₂]`, both inclusive: where they share a value and their
outcomes clash, a contradiction at that value. -/
def ranges (lo₁ hi₁ lo₂ hi₂ : Nat) (first second : Out) (clash : Out → Out → Prop) (cite₁ cite₂ : String := "") : Law Nat Out where
  rules := [⟨cite₁, fun x => lo₁ ≤ x ∧ x ≤ hi₁, fun _ => first⟩, ⟨cite₂, fun x => lo₂ ≤ x ∧ x ≤ hi₂, fun _ => second⟩]
  clash := clash

def ranges_contradiction (lo₁ hi₁ lo₂ hi₂ : Nat) (first second : Out) (clash : Out → Out → Prop) (cite₁ cite₂ : String)
    (x : Nat) (h₁ : lo₁ ≤ x ∧ x ≤ hi₁) (h₂ : lo₂ ≤ x ∧ x ≤ hi₂) (h : clash first second) :
    Contradiction (ranges lo₁ hi₁ lo₂ hi₂ first second clash cite₁ cite₂) where
  case := x
  first := ⟨cite₁, fun x => lo₁ ≤ x ∧ x ≤ hi₁, fun _ => first⟩
  second := ⟨cite₂, fun x => lo₂ ≤ x ∧ x ≤ hi₂, fun _ => second⟩
  first_mem := List.Mem.head _
  second_mem := List.Mem.tail _ (List.Mem.head _)
  first_covers := h₁
  second_covers := h₂
  clash := h

end Logic.Boundary
