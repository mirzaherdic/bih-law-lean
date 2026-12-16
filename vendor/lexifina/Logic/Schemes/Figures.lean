import Logic.Kernel.Law

/-!
# Logic.Schemes.Figures: one quantity, two figures

Two provisions give one quantity two values in the same cases: two compliance dates for one obligation, two sponsor
numbers for one drug, two rates for one fee, two dates of approval for one incorporation. Whatever the quantity, the
fault is the same: the law yields two different values where it must yield one. `contradiction` builds it from the two
figures and a case both provisions cover.
-/

namespace Logic.Figures

variable {Case V : Type}

/-- Two provisions that each fix the same quantity, in the cases `scope₁` and `scope₂`. -/
def law (scope₁ scope₂ : Case → Prop) (v₁ v₂ : V) (cite₁ cite₂ : String := "") : Law Case V where
  rules := [⟨cite₁, scope₁, fun _ => v₁⟩, ⟨cite₂, scope₂, fun _ => v₂⟩]
  clash := fun a b => a ≠ b

/-- Two different figures for one quantity, in a case both provisions cover: a contradiction. -/
def contradiction (scope₁ scope₂ : Case → Prop) (v₁ v₂ : V) (cite₁ cite₂ : String) (c : Case)
    (h₁ : scope₁ c) (h₂ : scope₂ c) (ne : v₁ ≠ v₂) : Contradiction (law scope₁ scope₂ v₁ v₂ cite₁ cite₂) where
  case := c
  first := ⟨cite₁, scope₁, fun _ => v₁⟩
  second := ⟨cite₂, scope₂, fun _ => v₂⟩
  first_mem := List.Mem.head _
  second_mem := List.Mem.tail _ (List.Mem.head _)
  first_covers := h₁
  second_covers := h₂
  clash := ne

/-- The common case: both provisions govern every case of the quantity (one compliance date for "any contract"). -/
def everywhere (v₁ v₂ : V) (cite₁ cite₂ : String) (c : Case) (ne : v₁ ≠ v₂) :=
  contradiction (fun _ : Case => True) (fun _ => True) v₁ v₂ cite₁ cite₂ c trivial trivial ne

end Logic.Figures
