import BihLaw.Core
import BihLaw.Defeasible

/-!
# BihLaw.Collective: joint compliance with a finite list of norms (MH-352, experimental)

`GenuineConflict a b` (`BihLaw.Defeasible`) asks whether **two** norms can be honoured together.
Lexifina's `Logic.Kernel` clash relation is pairwise too. Both miss a list of duties each pair of which
can be honoured while all of them together cannot: three rules each giving at least 40 % of one fund to
a different recipient (any two take 80 %, all three 120 %). This module states joint compliance for one
situation and a finite list of norms, and links it to the pairwise notions.

* `Governs ns s n`: `n` is in the list and governs `s`: its own conditions hold and no exception does
  (`Norm.applies`), so exceptions are respected as in the pairwise case.
* `Honours n s c`: what `n` asks of one course of conduct `c` in `s`; a permission asks nothing.
* `JointlyCompliable ns s`: one course of conduct honours every norm governing `s`.
  `JointConflictAt ns s`: none does.
* `GenuineJointConflictAt ns s`: a joint conflict where no governing norm is `Settled` over another
  (the collective analogue of `GenuineConflictAt`). This is conservative: `Settled` compares
  conditions, not subject matter, so a special rule about one part keeps a joint conflict among the
  other parts from being reported; it never makes one up. Displacing the settled norm and testing the
  rest again was considered and not taken, for that reason (`docs/collective.md`).
* `PairwiseCompliable ns s`: every two governing norms can be honoured together.
  `BeyondPairwise ns s`: a genuine joint conflict that is pairwise-compliable, the case a pairwise
  check cannot see.
* `PermissionBlocked`: a governing permission allows conduct that the governing norms together forbid.
  With the project's reading of a permission (`Deontic.Clash`: every conduct it allows is lawful),
  this is always already a pairwise clash with one governing duty (`permissionBlocked_pairwise`), so
  permissions add no case beyond pairs; only the duties' joint satisfiability does.

For two different duties the joint notion is the old one: `genuine_of_pair` and `pair_of_genuine`
turn `GenuineJointConflictAt [a, b] s` into `GenuineConflictAt a b s` and back, and two governing
duties that clash make any list holding them jointly impossible (`jointConflict_of_clash`).

**Experimental.** No finding kind, schema field or cross-check contract uses these predicates
(`docs/collective.md`); nothing here certifies anything. Whether the formal norms say what the articles
say is, as always, a matter of the citations, quotes and the independent cross-check.
-/

namespace BihLaw.Collective

open BihLaw

variable {S C : Type}

/-- What norm `n` asks of the course of conduct `c` in `s`: a duty, that `c` complies with it; a
permission asks nothing of conduct. -/
def Honours (n : Norm S C) (s : S) (c : C) : Prop :=
  match n.deontic with
  | .duty f => f s c
  | .permission _ => True

theorem honours_duty {n : Norm S C} {f : S → C → Prop} (h : n.deontic = .duty f) (s : S) (c : C) :
    Honours n s c ↔ f s c := by
  unfold Honours; rw [h]

theorem honours_permission {n : Norm S C} {p : S → C → Prop} (h : n.deontic = .permission p) (s : S)
    (c : C) : Honours n s c := by
  unfold Honours; rw [h]; trivial

/-- `n` is one of the norms and governs `s`: its own conditions hold and no exception does. -/
def Governs (ns : List (Norm S C)) (s : S) (n : Norm S C) : Prop :=
  n ∈ ns ∧ n.applies s

/-- One course of conduct honours every norm of the list that governs `s`. -/
def JointlyCompliable (ns : List (Norm S C)) (s : S) : Prop :=
  ∃ c, ∀ n, Governs ns s n → Honours n s c

/-- No course of conduct honours every norm of the list that governs `s`. -/
def JointConflictAt (ns : List (Norm S C)) (s : S) : Prop :=
  ¬ JointlyCompliable ns s

/-- No norm governing `s` is settled over another (`Settled`: *lex specialis*, *posterior* or an
express clause, with no rule pointing back). -/
def Unsettled (ns : List (Norm S C)) (s : S) : Prop :=
  ∀ a b, Governs ns s a → Governs ns s b → a ≠ b → ¬ Settled a b

/-- A joint conflict no reconciling priority rule touches: the collective analogue of
`GenuineConflictAt`. -/
def GenuineJointConflictAt (ns : List (Norm S C)) (s : S) : Prop :=
  JointConflictAt ns s ∧ Unsettled ns s

/-- Every two norms governing `s` (a norm with itself included) can be honoured together. -/
def PairwiseCompliable (ns : List (Norm S C)) (s : S) : Prop :=
  ∀ a b, Governs ns s a → Governs ns s b → ∃ c, Honours a s c ∧ Honours b s c

/-- A genuine joint conflict no pairwise check finds. -/
def BeyondPairwise (ns : List (Norm S C)) (s : S) : Prop :=
  GenuineJointConflictAt ns s ∧ PairwiseCompliable ns s

/-- A permission governing `s` allows conduct that the norms governing `s` together make unlawful. -/
def PermissionBlocked (ns : List (Norm S C)) (s : S) (p : Norm S C) : Prop :=
  Governs ns s p ∧ ∃ allows, p.deontic = .permission allows ∧
    ∃ c, allows s c ∧ ¬ ∀ n, Governs ns s n → Honours n s c

/-! ## Lemmas -/

/-- A norm defeated by an exception in `s` does not govern it. -/
theorem not_governs_of_defeated {ns : List (Norm S C)} {s : S} {n : Norm S C} (h : n.Defeated s) :
    ¬ Governs ns s n :=
  fun hi => Norm.not_applies_of_defeated h hi.2

/-- Fewer norms governing, no harder to comply with. -/
theorem jointlyCompliable_of_governs {ns ns' : List (Norm S C)} {s : S}
    (h : ∀ n, Governs ns' s n → Governs ns s n) : JointlyCompliable ns s → JointlyCompliable ns' s :=
  fun ⟨c, hc⟩ => ⟨c, fun n hn => hc n (h n hn)⟩

/-- What can be honoured jointly can be honoured pair by pair. -/
theorem pairwiseCompliable_of_jointly {ns : List (Norm S C)} {s : S} (h : JointlyCompliable ns s) :
    PairwiseCompliable ns s := by
  obtain ⟨c, hc⟩ := h
  exact fun a b ha hb => ⟨c, hc a ha, hc b hb⟩

/-- A norm settled over another one governing the same situation rules out a genuine joint conflict
there. This is conservative: `Settled` compares conditions, not subject matter, so a special rule on
one part can keep a joint conflict among other parts from being reported, never the reverse. -/
theorem not_genuineJoint_of_settled {ns : List (Norm S C)} {s : S} {a b : Norm S C}
    (ha : Governs ns s a) (hb : Governs ns s b) (hne : a ≠ b) (h : Settled a b) :
    ¬ GenuineJointConflictAt ns s :=
  fun hg => hg.2 a b ha hb hne h

/-- Two duties clash exactly when no conduct honours both. -/
theorem clash_duties_iff {a b : Norm S C} {f g : S → C → Prop} (ha : a.deontic = .duty f)
    (hb : b.deontic = .duty g) (s : S) :
    Deontic.Clash a.deontic b.deontic s ↔ ∀ c, ¬ (Honours a s c ∧ Honours b s c) := by
  rw [ha, hb]
  simp only [Deontic.Clash, honours_duty ha, honours_duty hb]

/-- Pairwise conflicts are a special case: two norms governing `s` whose contents no conduct honours
together make the whole list jointly impossible, and it is not pairwise-compliable. -/
theorem jointConflict_of_clash {ns : List (Norm S C)} {s : S} {a b : Norm S C}
    (ha : Governs ns s a) (hb : Governs ns s b) (h : ∀ c, ¬ (Honours a s c ∧ Honours b s c)) :
    JointConflictAt ns s ∧ ¬ PairwiseCompliable ns s :=
  ⟨fun ⟨c, hc⟩ => h c ⟨hc a ha, hc b hb⟩, fun hp => let ⟨c, hc⟩ := hp a b ha hb; h c hc⟩

theorem mem_pair {a b n : Norm S C} (h : n ∈ [a, b]) : n = a ∨ n = b := by
  rcases List.mem_cons.1 h with e | h'
  · exact Or.inl e
  · rcases List.mem_cons.1 h' with e | h''
    · exact Or.inr e
    · cases h''

/-- The two-norm case is `GenuineConflictAt`, one way: a genuine joint conflict of the list `[a, b]` of
two different duties is a genuine conflict of `a` and `b`. -/
theorem genuine_of_pair {a b : Norm S C} {s : S} {f g : S → C → Prop}
    (hfa : a.deontic = .duty f) (hgb : b.deontic = .duty g) (hne : a ≠ b)
    (ha : a.applies s) (hb : b.applies s) (h : GenuineJointConflictAt [a, b] s) :
    GenuineConflictAt a b s := by
  have ga : Governs [a, b] s a := ⟨List.mem_cons_self _ _, ha⟩
  have gb : Governs [a, b] s b := ⟨List.mem_cons.2 (Or.inr (List.mem_cons_self _ _)), hb⟩
  refine ⟨⟨ha, hb, ?_⟩, h.2 a b ga gb hne, h.2 b a gb ga (Ne.symm hne)⟩
  rw [clash_duties_iff hfa hgb]
  intro c ⟨hca, hcb⟩
  apply h.1
  refine ⟨c, fun n hn => ?_⟩
  rcases mem_pair hn.1 with e | e <;> rw [e]
  · exact hca
  · exact hcb

/-- … and the other: a genuine conflict of two different duties is a genuine joint conflict of the
list `[a, b]`. So the joint notion extends the pairwise one and changes nothing for pairs. -/
theorem pair_of_genuine {a b : Norm S C} {s : S} {f g : S → C → Prop}
    (hfa : a.deontic = .duty f) (hgb : b.deontic = .duty g) (hne : a ≠ b)
    (h : GenuineConflictAt a b s) : GenuineJointConflictAt [a, b] s := by
  obtain ⟨⟨ha, hb, hc⟩, hab, hba⟩ := h
  have ga : Governs [a, b] s a := ⟨List.mem_cons_self _ _, ha⟩
  have gb : Governs [a, b] s b := ⟨List.mem_cons.2 (Or.inr (List.mem_cons_self _ _)), hb⟩
  refine ⟨(jointConflict_of_clash ga gb ((clash_duties_iff hfa hgb s).1 hc)).1, ?_⟩
  intro x y hx hy hxy
  rcases mem_pair hx.1 with ex | ex <;> rcases mem_pair hy.1 with ey | ey <;> subst ex <;> subst ey
  · exact absurd rfl hxy
  · exact hab
  · exact hba
  · exact absurd rfl hxy

/-- Permissions add nothing beyond pairs: if a permission governing `s` allows conduct the norms
governing `s` together forbid, it already clashes (`Deontic.Clash`) with one duty governing `s`. -/
theorem permissionBlocked_pairwise {ns : List (Norm S C)} {s : S} {p : Norm S C}
    (h : PermissionBlocked ns s p) :
    ∃ d, Governs ns s d ∧ Deontic.Clash p.deontic d.deontic s := by
  obtain ⟨_, allows, hp, c, hc, hn⟩ := h
  apply Classical.byContradiction
  intro hno
  apply hn
  intro d hd
  cases hdd : d.deontic with
  | permission q => exact honours_permission hdd s c
  | duty g =>
    rw [honours_duty hdd]
    apply Classical.byContradiction
    intro hg
    exact hno ⟨d, hd, by rw [hp, hdd]; exact ⟨c, hc, hg⟩⟩

/-- And conversely: a permission governing `s` that clashes with a duty governing `s` is blocked. -/
theorem permissionBlocked_of_clash {ns : List (Norm S C)} {s : S} {p d : Norm S C}
    (hp : Governs ns s p) (hd : Governs ns s d) {allows : S → C → Prop}
    (hpa : p.deontic = .permission allows) (h : Deontic.Clash p.deontic d.deontic s) :
    PermissionBlocked ns s p := by
  refine ⟨hp, allows, hpa, ?_⟩
  rw [hpa] at h
  cases hdd : d.deontic with
  | permission q => rw [hdd] at h; exact h.elim
  | duty g =>
    rw [hdd] at h
    obtain ⟨c, hc, hg⟩ := h
    exact ⟨c, hc, fun hall => hg ((honours_duty hdd s c).1 (hall d hd))⟩

end BihLaw.Collective
