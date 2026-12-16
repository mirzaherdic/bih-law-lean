import BihLaw.Defeasible
import Logic.Kernel.Search

/-!
# BihLaw.Search

Verified finite-case search (MH-348), built on Lexifina's `Logic.Kernel.Search` (vendored in
`vendor/lexifina/`, `docs/lexifina.md`). When the situations two or more norms distinguish can be
listed (yes/no features, a handful of categories), a search over the list finds

* **overlaps**: a situation and two rules that cover it and yield clashing outcomes,
* **uncovered situations** of an explicitly given domain, which no rule covers, and
* **unreachable rules**, which no listed situation meets.

Two directions, kept apart on purpose:

* **Soundness holds on any list.** Every entry the search returns is a witness: an overlap is a
  `Logic.Contradiction`, an uncovered situation a `Logic.Gap`. A sample of situations is enough.
* **Completeness needs an explicit complete enumeration** (`Enumeration`, `DomainEnumeration`): a
  list with a proof that it holds every situation. Only then does an empty result prove that no
  overlap (or gap) exists, and only then is a listed rule proved unreachable. An empty result over
  a sample proves nothing (`BihLaw.SearchDemo.skipped_*`).

The adapter at the end maps BiH norms that fix one value where they apply (a deadline, an amount, a
quorum) to Lexifina rules, exceptions included, and maps each search entry back to a `Collide` of
the two norms. `MixedNorm` (MH-369) does the same for a list of such duties and permissions that
allow one value. **A collision is not a finding.** `GenuineConflictAt` also needs that neither norm is
`Settled` over the other (*lex specialis*, *posterior*, an express clause), proved with
`BihLaw.Defeasible`; a collision that only *lex superior* decides stays genuine (the lower norm is
unlawful there, `Prevails` says which applies). A finding is certified only by its
`GenuineConflict` theorem and the independent cross-check (`docs/method.md`), never by a search.
-/

namespace BihLaw.Search

open Logic

/-! ## Explicit enumerations -/

/-- A list of situations with a proof that it holds every situation of the type. -/
structure Enumeration (S : Type) where
  all : List S
  complete : ∀ s, s ∈ all

/-- A list with a proof that it holds every situation of the domain `dom`. -/
structure DomainEnumeration (S : Type) (dom : S → Bool) where
  all : List S
  complete : ∀ s, dom s = true → s ∈ all

/-- An enumeration of the whole type enumerates every domain. -/
def Enumeration.onDomain {S : Type} (E : Enumeration S) (dom : S → Bool) : DomainEnumeration S dom :=
  ⟨E.all, fun s _ => E.complete s⟩

/-- Both truth values. -/
def Enumeration.bool : Enumeration Bool :=
  ⟨[false, true], fun b => by cases b <;> simp⟩

/-- Every pair, from enumerations of both sides. -/
def Enumeration.prod {A B : Type} (E : Enumeration A) (F : Enumeration B) : Enumeration (A × B) :=
  ⟨E.all.flatMap fun a => F.all.map fun b => (a, b), fun ⟨a, b⟩ => by
    simp only [List.mem_flatMap, List.mem_map, Prod.mk.injEq]
    exact ⟨a, E.complete a, b, F.complete b, rfl, rfl⟩⟩

/-- The image of an enumeration under a surjective map (e.g. from a product of `Bool`s onto a
structure of yes/no features). -/
def Enumeration.map {A B : Type} (E : Enumeration A) (f : A → B) (surj : ∀ b, ∃ a, f a = b) :
    Enumeration B :=
  ⟨E.all.map f, fun b => by
    obtain ⟨a, rfl⟩ := surj b
    exact List.mem_map_of_mem f (E.complete a)⟩

/-! ## The search on a decidable body of law -/

namespace DLaw

variable {S Out : Type} (L : Logic.DLaw S Out)

/-- Sound on any list: every overlap the search finds is a contradiction of the law. -/
def overlap_sound {all : List S} {s : S} {r₁ r₂ : DRule S Out}
    (h : (s, r₁, r₂) ∈ L.contradictions all) : Contradiction L.toLaw :=
  L.contradiction_of_mem h

/-- Complete over an explicit enumeration: the law is consistent exactly when the search finds no
overlap. -/
theorem consistent_iff (E : Enumeration S) : L.toLaw.Consistent ↔ L.contradictions E.all = [] :=
  L.consistent_iff E.all E.complete

theorem mem_gaps {all : List S} {dom : S → Bool} {s : S} :
    s ∈ L.gaps all dom ↔ s ∈ all ∧ dom s = true ∧ ∀ r ∈ L.rules, r.test s = false := by
  simp only [Logic.DLaw.gaps, List.mem_filter, Bool.and_eq_true, List.all_eq_true, Bool.not_eq_true']

/-- Sound on any list: every situation the search lists as uncovered is a gap of the law on `dom`. -/
def gap_of_mem {all : List S} {dom : S → Bool} {s : S} (h : s ∈ L.gaps all dom) :
    Gap L.toLaw (fun c => dom c = true) where
  case := s
  in_dom := ((BihLaw.Search.DLaw.mem_gaps L).1 h).2.1
  uncovered := fun r hr hc => by
    simp only [Logic.DLaw.toLaw, List.mem_map] at hr
    obtain ⟨d, hd, rfl⟩ := hr
    have hf := ((BihLaw.Search.DLaw.mem_gaps L).1 h).2.2 d hd
    simp only [DRule.toRule] at hc
    rw [hf] at hc
    exact Bool.noConfusion hc

/-- Complete over an explicit enumeration of the domain: the law covers the whole domain exactly
when the search lists no gap. -/
theorem complete_iff {dom : S → Bool} (E : DomainEnumeration S dom) :
    L.toLaw.Complete (fun c => dom c = true) ↔ L.gaps E.all dom = [] :=
  L.complete_iff E.all dom E.complete

/-- A rule some situation meets is not dead, whatever list was searched. -/
theorem not_dead_of_test {r : DRule S Out} {s : S} (h : r.test s = true) : ¬ r.toRule.Dead :=
  fun hd => hd s h

/-- Over an explicit enumeration, a rule of the law is unreachable exactly when the search lists
it. Over a sample, a listed rule may still apply to a situation the sample left out. -/
theorem dead_iff (E : Enumeration S) {r : DRule S Out} (hr : r ∈ L.rules) :
    r.toRule.Dead ↔ r ∈ L.deadRules E.all :=
  L.dead_iff E.all E.complete r hr

end DLaw

/-! ## Adapter: BiH norms that fix a value -/

section Adapter

variable {S C : Type}

/-- A BiH norm that, where it applies, makes exactly one value lawful (a deadline, an amount, a
quorum; `fixes` of `BihLaw.Core` with exceptions and priority data), with a test that decides
where it applies. `test_iff` makes the test agree with `Norm.applies`, **exceptions included**, so
the search never reports a situation an exception takes out of the norm. -/
structure FixingNorm (S C : Type) where
  norm : Norm S C
  test : S → Bool
  value : S → C
  test_iff : ∀ s, test s = true ↔ norm.applies s
  fixes : norm.deontic = .duty (fun s c => c = value s)

namespace FixingNorm

/-- The norm as a Lexifina rule: it covers where it applies and yields the value it fixes. -/
def toDRule (n : FixingNorm S C) : DRule S C :=
  { cite := n.norm.source.article, test := n.test, yields := n.value }

/-- Two value-fixing norms cannot both be honoured exactly where they fix different values. -/
theorem clash_iff (a b : FixingNorm S C) (s : S) :
    Deontic.Clash a.norm.deontic b.norm.deontic s ↔ a.value s ≠ b.value s := by
  rw [a.fixes, b.fixes]
  show (∀ c, ¬ (c = a.value s ∧ c = b.value s)) ↔ _
  constructor
  · intro h e
    exact h (a.value s) ⟨rfl, e⟩
  · intro h c ⟨h₁, h₂⟩
    exact h (h₁.symm.trans h₂)

theorem collide_iff (a b : FixingNorm S C) (s : S) :
    Collide a.norm b.norm s ↔ a.test s = true ∧ b.test s = true ∧ a.value s ≠ b.value s := by
  rw [a.test_iff, b.test_iff, ← clash_iff]
  exact Iff.rfl

end FixingNorm

variable [DecidableEq C]

/-- Value-fixing norms as a Lexifina body of law: two values clash when they differ. -/
def toDLaw (ns : List (FixingNorm S C)) : Logic.DLaw S C :=
  { rules := ns.map FixingNorm.toDRule, clash := fun x y => decide (x ≠ y) }

/-- Lexifina's overlap search on the norms: every listed situation and ordered pair of norms that
govern it and fix different values. -/
def collisions (ns : List (FixingNorm S C)) (all : List S) : List (S × DRule S C × DRule S C) :=
  (toDLaw ns).contradictions all

/-- The search result in readable form: situation and the two cited articles. -/
def report (ns : List (FixingNorm S C)) (all : List S) : List (S × String × String) :=
  (collisions ns all).map fun (s, r₁, r₂) => (s, r₁.cite, r₂.cite)

/-- Sound on any list: an entry for two given norms is a collision of the two norms. -/
theorem collide_of_mem {ns : List (FixingNorm S C)} {all : List S} {a b : FixingNorm S C} {s : S}
    (h : (s, a.toDRule, b.toDRule) ∈ collisions ns all) : Collide a.norm b.norm s := by
  obtain ⟨_, _, _, ta, tb, cl⟩ := ((toDLaw ns).mem_contradictions).1 h
  exact (FixingNorm.collide_iff a b s).2 ⟨ta, tb, of_decide_eq_true cl⟩

/-- Sound on any list: every entry is a collision of two of the norms searched. -/
theorem sound {ns : List (FixingNorm S C)} {all : List S} {s : S} {r₁ r₂ : DRule S C}
    (h : (s, r₁, r₂) ∈ collisions ns all) :
    ∃ a ∈ ns, ∃ b ∈ ns, r₁ = a.toDRule ∧ r₂ = b.toDRule ∧ Collide a.norm b.norm s := by
  obtain ⟨_, h₁, h₂, _, _, _⟩ := ((toDLaw ns).mem_contradictions).1 h
  simp only [toDLaw, List.mem_map] at h₁ h₂
  obtain ⟨a, ha, rfl⟩ := h₁
  obtain ⟨b, hb, rfl⟩ := h₂
  exact ⟨a, ha, b, hb, rfl, rfl, collide_of_mem h⟩

/-- Every collision of two searched norms in a listed situation is found. -/
theorem mem_of_collide {ns : List (FixingNorm S C)} {all : List S} {a b : FixingNorm S C} {s : S}
    (ha : a ∈ ns) (hb : b ∈ ns) (hs : s ∈ all) (h : Collide a.norm b.norm s) :
    (s, a.toDRule, b.toDRule) ∈ collisions ns all := by
  obtain ⟨ta, tb, ne⟩ := (FixingNorm.collide_iff a b s).1 h
  exact ((toDLaw ns).mem_contradictions).2
    ⟨hs, List.mem_map_of_mem _ ha, List.mem_map_of_mem _ hb, ta, tb, decide_eq_true ne⟩

/-- Complete over an explicit enumeration: no two of the norms collide in any situation exactly
when the search finds nothing. -/
theorem noCollision_iff (ns : List (FixingNorm S C)) (E : Enumeration S) :
    collisions ns E.all = [] ↔ ∀ a ∈ ns, ∀ b ∈ ns, ∀ s, ¬ Collide a.norm b.norm s := by
  constructor
  · intro h a ha b hb s hc
    have hm := mem_of_collide ha hb (E.complete s) hc
    rw [h] at hm
    exact List.not_mem_nil _ hm
  · intro h
    apply List.eq_nil_iff_forall_not_mem.2
    rintro ⟨s, r₁, r₂⟩ hm
    obtain ⟨a, ha, b, hb, _, _, hc⟩ := sound hm
    exact h a ha b hb s hc

/-- Situations of the domain `dom` that none of the norms governs (sound on any list). -/
def uncovered (ns : List (FixingNorm S C)) (all : List S) (dom : S → Bool) : List S :=
  (toDLaw ns).gaps all dom

theorem uncovered_sound {ns : List (FixingNorm S C)} {all : List S} {dom : S → Bool} {s : S}
    (h : s ∈ uncovered ns all dom) : dom s = true ∧ ∀ n ∈ ns, ¬ n.norm.applies s := by
  obtain ⟨_, hd, hn⟩ := (BihLaw.Search.DLaw.mem_gaps (toDLaw ns)).1 h
  refine ⟨hd, fun n hn' ha => ?_⟩
  have hf := hn n.toDRule (List.mem_map_of_mem _ hn')
  have ht := (n.test_iff s).2 ha
  simp only [FixingNorm.toDRule] at hf
  rw [hf] at ht
  exact Bool.noConfusion ht

/-- Complete over an explicit enumeration of the domain: some norm governs every situation of the
domain exactly when the search lists none uncovered. -/
theorem covered_iff (ns : List (FixingNorm S C)) {dom : S → Bool} (E : DomainEnumeration S dom) :
    uncovered ns E.all dom = [] ↔ ∀ s, dom s = true → ∃ n ∈ ns, n.norm.applies s := by
  constructor
  · intro h s hd
    apply Classical.byContradiction
    intro hn
    have hm : s ∈ uncovered ns E.all dom := by
      refine (BihLaw.Search.DLaw.mem_gaps (toDLaw ns)).2 ⟨E.complete s hd, hd, fun r hr => ?_⟩
      simp only [toDLaw, List.mem_map] at hr
      obtain ⟨n, hn', rfl⟩ := hr
      cases ht : n.test s
      · exact ht
      · exact absurd ⟨n, hn', (n.test_iff s).1 ht⟩ hn
    rw [h] at hm
    exact List.not_mem_nil _ hm
  · intro h
    apply List.eq_nil_iff_forall_not_mem.2
    intro s hm
    obtain ⟨hd, hn⟩ := uncovered_sound hm
    obtain ⟨n, hn', ha⟩ := h s hd
    exact hn n hn' ha

/-- Norms no listed situation reaches. -/
def unreachable (ns : List (FixingNorm S C)) (all : List S) : List (DRule S C) :=
  (toDLaw ns).deadRules all

/-- Over an explicit enumeration, a searched norm governs no situation at all exactly when the
search lists it. -/
theorem unreachable_iff {ns : List (FixingNorm S C)} (E : Enumeration S) {n : FixingNorm S C}
    (hn : n ∈ ns) : (∀ s, ¬ n.norm.applies s) ↔ n.toDRule ∈ unreachable ns E.all := by
  unfold unreachable
  rw [← (toDLaw ns).dead_iff E.all E.complete n.toDRule (List.mem_map_of_mem _ hn)]
  simp only [Rule.Dead, DRule.toRule, FixingNorm.toDRule]
  exact ⟨fun h s ht => h s ((n.test_iff s).1 ht), fun h s ha => h s ((n.test_iff s).2 ha)⟩

end Adapter

/-! ## Adapter: duties and permissions that fix a value (MH-369)

`FixingNorm` takes duties only. A permission that allows one value where it applies ('may receive
the payment in cash', 'may extend the deadline to 30 days') clashes with a duty exactly when the
value it allows is not the one the duty makes lawful; two permissions never clash
(`Deontic.Clash`). `MixedNorm` carries the norm's `Stance`, and the search on a mixed list uses
that clash test, proved to be `Deontic.Clash` (`MixedNorm.clash_iff`). -/

/-- Whether a norm obliges (or forbids) or permits. -/
inductive Stance where
  | duty
  | permission
  deriving DecidableEq, Repr

/-- The deontic content of a norm with this stance: `f` is what it makes lawful (a duty) or what it
allows (a permission). -/
def Stance.deontic {S C : Type} : Stance → (S → C → Prop) → Deontic S C
  | .duty, f => .duty f
  | .permission, f => .permission f

section Mixed

variable {S C : Type}

/-- A BiH norm that, where it applies, makes exactly one value lawful (`stance = .duty`, as a
`FixingNorm`) or allows exactly one value (`stance = .permission`), with a test that decides where
it applies, **exceptions included**. -/
structure MixedNorm (S C : Type) where
  norm : Norm S C
  stance : Stance
  test : S → Bool
  value : S → C
  test_iff : ∀ s, test s = true ↔ norm.applies s
  fixes : norm.deontic = stance.deontic (fun s c => c = value s)

/-- A value-fixing duty in a mixed list. -/
def FixingNorm.toMixed (n : FixingNorm S C) : MixedNorm S C :=
  ⟨n.norm, .duty, n.test, n.value, n.test_iff, n.fixes⟩

namespace MixedNorm

/-- The norm as a Lexifina rule yielding its stance and value. -/
def toDRule (n : MixedNorm S C) : DRule S (Stance × C) :=
  { cite := n.norm.source.article, test := n.test, yields := fun s => (n.stance, n.value s) }

/-- Two stances with their values clash unless both are permissions or the values agree. -/
def clash [DecidableEq C] : Stance × C → Stance × C → Bool
  | (.duty, x), (.duty, y) => decide (x ≠ y)
  | (.permission, x), (.duty, y) => decide (x ≠ y)
  | (.duty, x), (.permission, y) => decide (x ≠ y)
  | (.permission, _), (.permission, _) => false

/-- The clash test is `Deontic.Clash`: two duties fixing different values, a permission allowing a
value a duty does not make lawful (either order); never two permissions. -/
theorem clash_iff [DecidableEq C] (a b : MixedNorm S C) (s : S) :
    Deontic.Clash a.norm.deontic b.norm.deontic s ↔
      clash (a.stance, a.value s) (b.stance, b.value s) = true := by
  rw [a.fixes, b.fixes]
  cases a.stance <;> cases b.stance <;>
    simp only [Stance.deontic, Deontic.Clash, clash, decide_eq_true_eq, Bool.false_eq_true,
      iff_false, not_false_eq_true]
  · exact ⟨fun h e => h (a.value s) ⟨rfl, e⟩, fun h c ⟨h₁, h₂⟩ => h (h₁.symm.trans h₂)⟩
  · exact ⟨fun ⟨c, h₁, h₂⟩ e => h₂ (h₁.trans e.symm), fun h => ⟨b.value s, rfl, fun e => h e.symm⟩⟩
  · exact ⟨fun ⟨c, h₁, h₂⟩ e => h₂ (h₁.trans e), fun h => ⟨a.value s, rfl, h⟩⟩

theorem collide_iff [DecidableEq C] (a b : MixedNorm S C) (s : S) :
    Collide a.norm b.norm s ↔
      a.test s = true ∧ b.test s = true ∧ clash (a.stance, a.value s) (b.stance, b.value s) = true := by
  rw [a.test_iff, b.test_iff, ← clash_iff]
  exact Iff.rfl

/-- Two permissions never collide. -/
theorem not_collide_of_permissions [DecidableEq C] {a b : MixedNorm S C}
    (ha : a.stance = .permission) (hb : b.stance = .permission) (s : S) : ¬ Collide a.norm b.norm s := by
  intro h
  have := ((collide_iff a b s).1 h).2.2
  rw [ha, hb] at this
  cases this

variable [DecidableEq C]

/-- Mixed norms as a Lexifina body of law with the mixed clash test. -/
def toDLaw (ns : List (MixedNorm S C)) : Logic.DLaw S (Stance × C) :=
  { rules := ns.map toDRule, clash := clash }

/-- Every listed situation and ordered pair of norms that govern it and clash. -/
def collisions (ns : List (MixedNorm S C)) (all : List S) :
    List (S × DRule S (Stance × C) × DRule S (Stance × C)) :=
  (toDLaw ns).contradictions all

def report (ns : List (MixedNorm S C)) (all : List S) : List (S × String × String) :=
  (collisions ns all).map fun (s, r₁, r₂) => (s, r₁.cite, r₂.cite)

/-- Sound on any list: an entry for two given norms is a collision of the two norms. -/
theorem collide_of_mem {ns : List (MixedNorm S C)} {all : List S} {a b : MixedNorm S C} {s : S}
    (h : (s, a.toDRule, b.toDRule) ∈ collisions ns all) : Collide a.norm b.norm s := by
  obtain ⟨_, _, _, ta, tb, cl⟩ := ((toDLaw ns).mem_contradictions).1 h
  exact (collide_iff a b s).2 ⟨ta, tb, cl⟩

/-- Sound on any list: every entry is a collision of two of the norms searched. -/
theorem sound {ns : List (MixedNorm S C)} {all : List S} {s : S} {r₁ r₂ : DRule S (Stance × C)}
    (h : (s, r₁, r₂) ∈ collisions ns all) :
    ∃ a ∈ ns, ∃ b ∈ ns, r₁ = a.toDRule ∧ r₂ = b.toDRule ∧ Collide a.norm b.norm s := by
  obtain ⟨_, h₁, h₂, _, _, _⟩ := ((toDLaw ns).mem_contradictions).1 h
  simp only [toDLaw, List.mem_map] at h₁ h₂
  obtain ⟨a, ha, rfl⟩ := h₁
  obtain ⟨b, hb, rfl⟩ := h₂
  exact ⟨a, ha, b, hb, rfl, rfl, collide_of_mem h⟩

/-- Every collision of two searched norms in a listed situation is found. -/
theorem mem_of_collide {ns : List (MixedNorm S C)} {all : List S} {a b : MixedNorm S C} {s : S}
    (ha : a ∈ ns) (hb : b ∈ ns) (hs : s ∈ all) (h : Collide a.norm b.norm s) :
    (s, a.toDRule, b.toDRule) ∈ collisions ns all := by
  obtain ⟨ta, tb, cl⟩ := (collide_iff a b s).1 h
  exact ((toDLaw ns).mem_contradictions).2
    ⟨hs, List.mem_map_of_mem _ ha, List.mem_map_of_mem _ hb, ta, tb, cl⟩

/-- Complete over an explicit enumeration: no two of the norms collide in any situation exactly
when the search finds nothing. -/
theorem noCollision_iff (ns : List (MixedNorm S C)) (E : Enumeration S) :
    collisions ns E.all = [] ↔ ∀ a ∈ ns, ∀ b ∈ ns, ∀ s, ¬ Collide a.norm b.norm s := by
  constructor
  · intro h a ha b hb s hc
    have hm := mem_of_collide ha hb (E.complete s) hc
    rw [h] at hm
    exact List.not_mem_nil _ hm
  · intro h
    apply List.eq_nil_iff_forall_not_mem.2
    rintro ⟨s, r₁, r₂⟩ hm
    obtain ⟨a, ha, b, hb, _, _, hc⟩ := sound hm
    exact h a ha b hb s hc

end MixedNorm

end Mixed

/-! ## From a collision to a finding -/

section Bridge

variable {S C : Type}

/-- A raw collision: both norms govern `situation` (exceptions applied) and cannot both be
honoured there. A candidate for a finding, not a finding. -/
structure Candidate (a b : Norm S C) where
  situation : S
  collide : Collide a b situation

/-- A search entry for two given value-fixing norms is a candidate. -/
def Candidate.ofMem [DecidableEq C] {ns : List (FixingNorm S C)} {all : List S}
    {a b : FixingNorm S C} {s : S} (h : (s, a.toDRule, b.toDRule) ∈ collisions ns all) :
    Candidate a.norm b.norm :=
  ⟨s, collide_of_mem h⟩

/-- A search entry for two given norms of a mixed list is a candidate. -/
def Candidate.ofMixedMem [DecidableEq C] {ns : List (MixedNorm S C)} {all : List S}
    {a b : MixedNorm S C} {s : S} (h : (s, a.toDRule, b.toDRule) ∈ MixedNorm.collisions ns all) :
    Candidate a.norm b.norm :=
  ⟨s, MixedNorm.collide_of_mem h⟩

/-- A candidate becomes a genuine conflict only with proofs that neither norm is settled over the
other: no *lex specialis*, *posterior* or express clause reconciles them. -/
theorem Candidate.genuine {a b : Norm S C} (x : Candidate a b) (hab : ¬ Settled a b)
    (hba : ¬ Settled b a) : GenuineConflictAt a b x.situation :=
  ⟨x.collide, hab, hba⟩

/-- A settled pair has no genuine conflict in any situation, however many collisions the search
finds: settledness does not depend on the situation. -/
theorem not_genuineConflict_of_settled {a b : Norm S C} (h : Settled a b ∨ Settled b a) :
    ¬ GenuineConflict a b :=
  fun ⟨_, hg⟩ => BihLaw.not_genuine_of_settled h hg

end Bridge

end BihLaw.Search
