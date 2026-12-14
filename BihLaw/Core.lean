/-!
# BihLaw.Core

The formal vocabulary for norms of Bosnia and Herzegovina's legal orders and the
conflict notions a finding must prove.

A norm is modelled over two types chosen per finding:

* `S`, the **situations** the norm speaks about (who, when, which procedure, …), and
* `C`, the **conduct** a situation can be met with (a deadline applied, a fee charged,
  an act done or not done, …).

A *duty* (obligation or prohibition) says which conduct is lawful where it applies.
A *permission* says which conduct is allowed where it applies.

A certified finding is a Lean theorem `DutyConflict a b` or `PermissionConflict p d`:
there is a situation both norms govern in which they cannot both be honoured. The proof
carries a witness situation, so a reader can check the conflict by hand.

`BihLaw.Defeasible` builds on these: norms with exceptions and priority data, the rules that
say which of two colliding norms prevails, `GenuineConflict` (the statement new certifications
prove), and open terms that need a human determination.

Lean certifies the conflict **between the formal versions**. Whether each formal version
says what the article says is checked by the finding's citations and original-language
quotes (see `docs/method.md`).
-/

namespace BihLaw

/-- The legal order a norm belongs to. Cantons are named, e.g. `.canton "Sarajevo"`. -/
inductive Jurisdiction where
  | state
  | fbih
  | rs
  | brcko
  | canton (name : String)
  deriving Repr, DecidableEq

/-- The norm's place in its legal order's hierarchy. -/
inductive Rank where
  | constitution
  | law
  | bylaw
  deriving Repr, DecidableEq

/-- Where a norm is written. `gazette` is the official gazette reference of the version
formalized, e.g. "Službene novine FBiH 26/16, 89/18". -/
structure Source where
  jurisdiction : Jurisdiction
  rank : Rank
  act : String
  gazette : String
  article : String
  deriving Repr

/-- An obligation or prohibition: where it applies, only `compliant` conduct is lawful. -/
structure Duty (S C : Type) where
  source : Source
  applies : S → Prop
  compliant : S → C → Prop

/-- A permission: where it applies, `allows` conduct is lawful. -/
structure Permission (S C : Type) where
  source : Source
  applies : S → Prop
  allows : S → C → Prop

/-- Two duties conflict when some situation falls under both and no conduct honours both. -/
def DutyConflict {S C : Type} (a b : Duty S C) : Prop :=
  ∃ s, a.applies s ∧ b.applies s ∧ ∀ c, ¬ (a.compliant s c ∧ b.compliant s c)

/-- A permission conflicts with a duty when, in some situation both govern, it allows
conduct the duty makes unlawful. -/
def PermissionConflict {S C : Type} (p : Permission S C) (d : Duty S C) : Prop :=
  ∃ s c, p.applies s ∧ d.applies s ∧ p.allows s c ∧ ¬ d.compliant s c

/-- Helper for the common case of two norms fixing one value differently
(a deadline, an amount, a quorum). -/
def fixes {S C : Type} (source : Source) (applies : S → Prop) (value : C) : Duty S C :=
  { source, applies, compliant := fun _ c => c = value }

/-- Two norms that fix different values for the same situation conflict. -/
theorem fixes_conflict {S C : Type} {s₁ s₂ : Source} {p q : S → Prop} {v w : C}
    (s : S) (hp : p s) (hq : q s) (hne : v ≠ w) :
    DutyConflict (fixes s₁ p v) (fixes s₂ q w) :=
  ⟨s, hp, hq, fun _ h => hne (Eq.trans (Eq.symm h.1) h.2)⟩

end BihLaw
