import BihLaw.Core

/-!
# BihLaw.Defeasible

Exceptions, priority rules and open terms (MH-261), after the defeasibility of default logic
(Catala) and LegalLean's split between formally verified conclusions and those that require a
human determination.

`BihLaw.Core` asks only whether two norms collide: some situation falls under both and no conduct
honours both. Real law is written as base rules with exceptions spread across articles, and the
legal order has rules that say which of two colliding norms prevails. This module adds both, so
that Lean, not prose, tells a collision the legal order itself settles from a **genuine** conflict.

* A `Norm` is a duty or a permission with its priority data: the article's own conditions
  (`scope`), the `exceptions` other provisions carve out of it, the day its act was `enacted`, and
  what its text says about other norms (`overrides`, `yields`) or what a higher constitution says
  about it (`outranks`).
* `PrevailsBy β a b`: `a` prevails over `b` on basis `β`: `specialis`, `posterior`, `superior`
  or `express`.
* `Settled a b`: `a` prevails by a basis that **reconciles** the two (specialis, posterior,
  express) and no basis points to `b`. The legal order meant `b` to give way, so the collision is
  no defect.
* `GenuineConflict a b`: a collision in a situation where neither norm is settled over the other:
  no rule decides it, the rules point in opposite directions (an earlier special law against a
  later general one), or only `superior` decides it. A collision only `superior` decides is a
  defect too: the lower norm is unlawful or unconstitutional where it collides (a bylaw against
  its law, an entity norm against the BiH Constitution). `Prevails a b s` still tells which norm
  to apply there.
* An `OpenTerm` ('opravdani razlozi', 'javni interes', 'u razumnom roku') is a condition only a
  named body can determine. `OpenTerm.Holds` is opaque: no proof can establish or refute it, so a
  theorem that needs it must take it as a hypothesis, and the finding must say so (`open_terms`).
-/

namespace BihLaw

/-! ## Ranks -/

/-- A rank's height: constitution above law above bylaw. -/
def Rank.level : Rank → Nat
  | .constitution => 2
  | .law => 1
  | .bylaw => 0

/-- `r` is above `q` in the hierarchy of one legal order. -/
def Rank.Above (r q : Rank) : Prop := q.level < r.level

instance (r q : Rank) : Decidable (r.Above q) := inferInstanceAs (Decidable (q.level < r.level))

theorem Rank.above_ne {r q : Rank} (h : r.Above q) : r ≠ q := by
  intro e
  subst e
  exact Nat.lt_irrefl _ h

theorem Rank.not_above_symm {r q : Rank} (h : r.Above q) : ¬ q.Above r :=
  fun h' => Nat.lt_asymm h h'

/-- BiH Constitution čl. III st. 3 tač. b: "Entiteti i sve njihove administrativne jedinice će se u
potpunosti pridržavati ovog Ustava, kojim se stavljaju van snage zakonske odredbe Bosne i
Hercegovine i ustavne i zkonske odredbe entiteta koje mu nisu saglasne, …" (the corpus text has
the typo 'zkonske'). A provision of the BiH Constitution prevails over any norm of an entity or of
a canton (an administrative unit of the Federation). Brčko District and the priority of the
European Convention (čl. II st. 2) are not built in: give them with `Norm.outranks`. -/
def StateConstitutionOver (a b : Source) : Prop :=
  a.jurisdiction = .state ∧ a.rank = .constitution ∧
    (b.jurisdiction = .fbih ∨ b.jurisdiction = .rs ∨ ∃ n, b.jurisdiction = .canton n)

/-! ## Norms with exceptions -/

/-- An exception: a provision that takes the situations where `holds` is true out of a norm
('osim ako', 'izuzetno', 'ne primjenjuje se na'). -/
structure Exception (S : Type) where
  source : Source
  holds : S → Prop

/-- What a norm says about conduct: an obligation or prohibition (`compliant`), or a
permission (`allows`). -/
inductive Deontic (S C : Type) where
  | duty (compliant : S → C → Prop)
  | permission (allows : S → C → Prop)

/-- A norm with the data the priority rules need.

* `scope`: the conditions of the article itself, read with the definitions and scope articles it
  relies on, as `Duty.applies` always was. Exceptions written elsewhere go in `exceptions`.
* `enacted`: the day the act that wrote the provision entered into force, as `YYYYMMDD`
  (0 = not given; `posterior` then never applies).
* `overrides src`: the norm's text says it applies notwithstanding norms from `src`
  ('bez obzira na', 'odstupajući od'). Effective only within one legal order and rank.
* `yields src`: the norm's text gives way to norms from `src` ('ako zakonom nije drugačije
  određeno', 'ako posebnim zakonom nije drugačije propisano'), at any rank.
* `outranks src`: a higher constitution gives this norm priority over norms from `src`, across
  legal orders (BiH Constitution čl. II st. 2 for the European Convention and its protocols), or the
  bylaws from `src` were issued to execute this norm's bylaw, which `Rank` cannot tell apart
  (MH-722, `unsettled_of_outranks`). -/
structure Norm (S C : Type) where
  source : Source
  enacted : Nat := 0
  scope : S → Prop
  exceptions : List (Exception S) := []
  overrides : Source → Prop := fun _ => False
  yields : Source → Prop := fun _ => False
  outranks : Source → Prop := fun _ => False
  deontic : Deontic S C

namespace Norm

variable {S C : Type}

/-- The norm governs `s`: its own conditions hold and no exception does. -/
def applies (n : Norm S C) (s : S) : Prop :=
  n.scope s ∧ ∀ e ∈ n.exceptions, ¬ e.holds s

/-- Some exception of the norm holds in `s`. -/
def Defeated (n : Norm S C) (s : S) : Prop :=
  ∃ e ∈ n.exceptions, e.holds s

theorem not_applies_of_defeated {n : Norm S C} {s : S} (h : n.Defeated s) : ¬ n.applies s := by
  intro ⟨_, hall⟩
  obtain ⟨e, he, hs⟩ := h
  exact hall e he hs

/-- A norm without exceptions governs exactly where its conditions hold. -/
theorem applies_of_no_exceptions {n : Norm S C} {s : S} (hn : n.exceptions = []) (h : n.scope s) :
    n.applies s :=
  ⟨h, by rw [hn]; intro e he; cases he⟩

end Norm

/-- A `Duty` of `BihLaw.Core` as a norm with no exceptions and no priority data; set them with
`{ d.toNorm with enacted := …, exceptions := … }`. -/
def Duty.toNorm {S C : Type} (d : Duty S C) : Norm S C :=
  { source := d.source, scope := d.applies, deontic := .duty d.compliant }

/-- A `Permission` of `BihLaw.Core` as a norm with no exceptions and no priority data. -/
def Permission.toNorm {S C : Type} (p : Permission S C) : Norm S C :=
  { source := p.source, scope := p.applies, deontic := .permission p.allows }

/-! ## Collisions -/

/-- In `s`, the two contents cannot both be honoured: two duties no conduct meets together, or
a permission allowing conduct a duty makes unlawful (in either order). Two permissions never
clash. -/
def Deontic.Clash {S C : Type} : Deontic S C → Deontic S C → S → Prop
  | .duty f, .duty g, s => ∀ c, ¬ (f s c ∧ g s c)
  | .permission p, .duty g, s => ∃ c, p s c ∧ ¬ g s c
  | .duty f, .permission p, s => ∃ c, p s c ∧ ¬ f s c
  | .permission _, .permission _, _ => False

/-- Both norms govern `s` and cannot both be honoured in it. -/
def Collide {S C : Type} (a b : Norm S C) (s : S) : Prop :=
  a.applies s ∧ b.applies s ∧ Deontic.Clash a.deontic b.deontic s

/-- `DutyConflict` is exactly a collision of the two duties as norms. -/
theorem dutyConflict_iff {S C : Type} (a b : Duty S C) :
    DutyConflict a b ↔ ∃ s, Collide a.toNorm b.toNorm s := by
  constructor
  · intro ⟨s, ha, hb, h⟩
    exact ⟨s, Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, h⟩
  · intro ⟨s, ha, hb, h⟩
    exact ⟨s, ha.1, hb.1, h⟩

/-- `PermissionConflict` is exactly a collision of the permission and the duty as norms. -/
theorem permissionConflict_iff {S C : Type} (p : Permission S C) (d : Duty S C) :
    PermissionConflict p d ↔ ∃ s, Collide p.toNorm d.toNorm s := by
  constructor
  · intro ⟨s, c, hp, hd, ha, hn⟩
    exact ⟨s, Norm.applies_of_no_exceptions rfl hp, Norm.applies_of_no_exceptions rfl hd, c, ha, hn⟩
  · intro ⟨s, hp, hd, c, ha, hn⟩
    exact ⟨s, c, hp.1, hd.1, ha, hn⟩

/-- A norm defeated by an exception in `s` collides with nothing in `s`. -/
theorem not_collide_of_defeated_left {S C : Type} {a b : Norm S C} {s : S}
    (h : a.Defeated s) : ¬ Collide a b s :=
  fun hc => Norm.not_applies_of_defeated h hc.1

theorem not_collide_of_defeated_right {S C : Type} {a b : Norm S C} {s : S}
    (h : b.Defeated s) : ¬ Collide a b s :=
  fun hc => Norm.not_applies_of_defeated h hc.2.1

/-! ## Priority rules -/

/-- Why one norm prevails over another. -/
inductive Basis where
  /-- *Lex specialis*: within one legal order and rank, the norm whose conditions are strictly
  narrower. -/
  | specialis
  /-- *Lex posterior*: within one legal order and rank, the norm of the later act. Provisions of
  one act (amendments included, once consolidated) are never ordered by it. -/
  | posterior
  /-- *Lex superior*: the higher rank in one legal order, or a constitution's priority clause
  across legal orders (`StateConstitutionOver`, `Norm.outranks`), or a bylaw over a bylaw issued
  under it (`Norm.outranks`), unless the higher norm itself yields. -/
  | superior
  /-- An article that says which prevails: the losing norm yields, or the winner overrides a norm
  of its own order and rank. -/
  | express
  deriving Repr, DecidableEq

/-- Whether prevailing on this basis means the legal order meant the other norm to give way. Only
`superior` does not: there the lower norm is unlawful where it collides, which is a defect. -/
def Basis.reconciles : Basis → Bool
  | .superior => false
  | _ => true

section Priority

variable {S C : Type}

def SameOrder (a b : Norm S C) : Prop := a.source.jurisdiction = b.source.jurisdiction

def SameRank (a b : Norm S C) : Prop := a.source.rank = b.source.rank

/-- `a`'s own conditions are strictly narrower than `b`'s. -/
def MoreSpecific (a b : Norm S C) : Prop :=
  (∀ t, a.scope t → b.scope t) ∧ ∃ t, b.scope t ∧ ¬ a.scope t

/-- `a` prevails over `b` on basis `β`. -/
def PrevailsBy : Basis → Norm S C → Norm S C → Prop
  | .specialis, a, b => SameOrder a b ∧ SameRank a b ∧ MoreSpecific a b
  | .posterior, a, b => SameOrder a b ∧ SameRank a b ∧ a.source.act ≠ b.source.act ∧
      0 < b.enacted ∧ b.enacted < a.enacted
  | .superior, a, b =>
      ((SameOrder a b ∧ a.source.rank.Above b.source.rank) ∨
        StateConstitutionOver a.source b.source ∨ a.outranks b.source) ∧ ¬ a.yields b.source
  | .express, a, b => b.yields a.source ∨ (a.overrides b.source ∧ SameOrder a b ∧ SameRank a b)

/-- In `s`, both norms govern and `a` is the one to apply: some rule says so and none says the
opposite. -/
def Prevails (a b : Norm S C) (s : S) : Prop :=
  a.applies s ∧ b.applies s ∧ (∃ β, PrevailsBy β a b) ∧ ∀ β, ¬ PrevailsBy β b a

/-- `a` prevails over `b` by a rule that reconciles them, and no rule points to `b`: the legal
order meant `b` to give way, so their collision is no defect. -/
def Settled (a b : Norm S C) : Prop :=
  (∃ β, β.reconciles = true ∧ PrevailsBy β a b) ∧ ∀ β, ¬ PrevailsBy β b a

/-- The norms collide in `s` and neither is settled over the other. -/
def GenuineConflictAt (a b : Norm S C) (s : S) : Prop :=
  Collide a b s ∧ ¬ Settled a b ∧ ¬ Settled b a

/-- A genuine conflict: some situation in which the norms collide and no reconciling rule
decides between them. New certifications prove this (`docs/method.md`). -/
def GenuineConflict (a b : Norm S C) : Prop :=
  ∃ s, GenuineConflictAt a b s

/-! ### Lemmas -/

/-- A norm defeated by an exception in `s` is part of no genuine conflict in `s`. -/
theorem not_genuine_of_defeated {a b : Norm S C} {s : S} (h : a.Defeated s ∨ b.Defeated s) :
    ¬ GenuineConflictAt a b s := by
  intro hg
  cases h with
  | inl h => exact not_collide_of_defeated_left h hg.1
  | inr h => exact not_collide_of_defeated_right h hg.1

/-- A settled collision is not genuine. -/
theorem not_genuine_of_settled {a b : Norm S C} {s : S} (h : Settled a b ∨ Settled b a) :
    ¬ GenuineConflictAt a b s := by
  intro ⟨_, hab, hba⟩
  cases h with
  | inl h => exact hab h
  | inr h => exact hba h

/-- Only `specialis`, `posterior` and an `overrides` clause order norms of one rank, and they need
it: between different ranks a reconciling rule can only be a `yields` clause. -/
theorem yields_of_reconciles_of_rank_ne {a b : Norm S C} {β : Basis}
    (hr : β.reconciles = true) (hp : PrevailsBy β a b) (hne : a.source.rank ≠ b.source.rank) :
    b.yields a.source := by
  cases β with
  | specialis => exact absurd hp.2.1 hne
  | posterior => exact absurd hp.2.1 hne
  | superior => cases hr
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact absurd h.2.2 hne

/-- Norms of different ranks, neither yielding to the other, are never settled: a bylaw that
collides with its law is a genuine conflict however special or recent the bylaw (specialis and
posterior do not reach across ranks; superior decides but does not reconcile). -/
theorem unsettled_of_rank_ne {a b : Norm S C} (hne : a.source.rank ≠ b.source.rank)
    (hya : ¬ a.yields b.source) (hyb : ¬ b.yields a.source) :
    ¬ Settled a b ∧ ¬ Settled b a := by
  constructor
  · intro ⟨⟨β, hr, hp⟩, _⟩
    exact hyb (yields_of_reconciles_of_rank_ne hr hp hne)
  · intro ⟨⟨β, hr, hp⟩, _⟩
    exact hya (yields_of_reconciles_of_rank_ne hr hp (Ne.symm hne))

/-- Norms of different legal orders, neither yielding to the other, are never settled: specialis,
posterior and an `overrides` clause work only within one legal order. Where an entity norm
collides with a state norm that binds the entity, the conflict is genuine; `Prevails` tells
whether a constitution's priority clause decides it. -/
theorem unsettled_of_order_ne {a b : Norm S C}
    (hne : a.source.jurisdiction ≠ b.source.jurisdiction)
    (hya : ¬ a.yields b.source) (hyb : ¬ b.yields a.source) :
    ¬ Settled a b ∧ ¬ Settled b a := by
  have key : ∀ {x y : Norm S C}, x.source.jurisdiction ≠ y.source.jurisdiction →
      ¬ y.yields x.source → ¬ Settled x y := by
    intro x y hxy hy ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis => exact hxy hp.1
    | posterior => exact hxy hp.1
    | superior => cases hr
    | express =>
      cases hp with
      | inl h => exact hy h
      | inr h => exact hxy h.2.1
  exact ⟨key hne hyb, key (Ne.symm hne) hya⟩

/-- A bylaw against a bylaw issued under it (MH-722, `docs/method/formalizing.md`, "Priority data"): both are
`.bylaw` of one legal order, and the priority of the act a bylaw was issued under is `a.outranks` (the lower act).
When `a` is not later than `b`, not strictly narrower, and no express clause orders them, neither is settled: *lex
superior* points to `a`, so `b` is not settled over it however late or special `b` is, and nothing reconciling
points to `a`. The collision is genuine (the lower bylaw is unlawful where it collides), as `unsettled_of_rank_ne`
makes a bylaw against its law. -/
theorem unsettled_of_outranks {a b : Norm S C} (hout : a.outranks b.source) (hya : ¬ a.yields b.source)
    (hdate : a.enacted ≤ b.enacted) (hspec : ¬ MoreSpecific a b)
    (hyb : ¬ b.yields a.source) (hoa : ¬ a.overrides b.source) :
    ¬ Settled a b ∧ ¬ Settled b a := by
  refine ⟨?_, fun h => h.2 .superior ⟨Or.inr (Or.inr hout), hya⟩⟩
  intro ⟨⟨β, hr, hp⟩, _⟩
  cases β with
  | specialis => exact hspec hp.2.2
  | posterior => exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hp.2.2.2.2 hdate)
  | superior => cases hr
  | express =>
    cases hp with
    | inl h => exact hyb h
    | inr h => exact hoa h.1

/-- *Lex superior* beats *lex posterior*: a later norm of lower rank in the same legal order does
not prevail over an earlier higher one, whatever their dates; the higher one is applied. -/
theorem superior_beats_posterior {a b : Norm S C} {s : S}
    (hord : SameOrder a b) (hrank : a.source.rank.Above b.source.rank)
    (hya : ¬ a.yields b.source) (hout : ¬ b.outranks a.source)
    (ha : a.applies s) (hb : b.applies s) :
    ¬ PrevailsBy .posterior b a ∧ Prevails a b s := by
  have hne : b.source.rank ≠ a.source.rank := Ne.symm (Rank.above_ne hrank)
  refine ⟨fun hp => hne hp.2.1, ha, hb, ⟨.superior, Or.inl ⟨hord, hrank⟩, hya⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hne hp.2.1
  | posterior => exact hne hp.2.1
  | express =>
    cases hp with
    | inl h => exact hya h
    | inr h => exact hne h.2.2
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨hj, _, hk⟩ | h
    · exact Rank.not_above_symm hrank h
    · have hj' : a.source.jurisdiction = .state := by
        have : b.source.jurisdiction = a.source.jurisdiction := Eq.symm hord
        rw [← this]; exact hj
      rcases hk with hk | hk | ⟨n, hk⟩ <;> rw [hj'] at hk <;> cases hk
    · exact hout h

/-- The rules can point in opposite directions: an earlier special law and a later general law
of the same rank and legal order (*lex posterior generalis* against *lex prior specialis*).
Neither is settled, so where they collide the conflict is genuine. -/
theorem unsettled_specialis_posterior {a b : Norm S C}
    (hspec : PrevailsBy .specialis a b) (hpost : PrevailsBy .posterior b a) :
    ¬ Settled a b ∧ ¬ Settled b a :=
  ⟨fun h => h.2 .posterior hpost, fun h => h.2 .specialis hspec⟩

/-- Within one act, one rank and one legal order, a strictly narrower norm with no clause on
priority is settled over the broader one: the *lex specialis* case sessions used to reject by
prose. -/
theorem settled_specialis_within_act {a b : Norm S C}
    (hord : SameOrder a b) (hrank : SameRank a b) (hact : a.source.act = b.source.act)
    (hspec : MoreSpecific a b)
    (hya : ∀ src, ¬ a.yields src) (hob : ∀ src, ¬ b.overrides src) (houtb : ∀ src, ¬ b.outranks src) :
    Settled a b := by
  refine ⟨⟨.specialis, rfl, hord, hrank, hspec⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨hb, ha⟩ => ha (hspec.1 t hb)
  | posterior => exact hp.2.2.1 (Eq.symm hact)
  | express =>
    cases hp with
    | inl h => exact hya _ h
    | inr h => exact hob _ h.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨_, hc, _⟩ | h
    · have : b.source.rank = a.source.rank := Eq.symm hrank
      rw [this] at h; exact Nat.lt_irrefl _ h
    · have hj : a.source.jurisdiction = b.source.jurisdiction := hord
      rename_i hk
      have hs : b.source.jurisdiction = .state := by assumption
      rcases hk with hk | hk | ⟨n, hk⟩ <;> rw [hj, hs] at hk <;> cases hk
    · exact houtb _ h

/-- Two norms of one act, rank and legal order with the same conditions and no clause on priority
are never settled: a collision between them is genuine. -/
theorem unsettled_within_act {a b : Norm S C}
    (hord : SameOrder a b) (hact : a.source.act = b.source.act)
    (hscope : ∀ t, a.scope t ↔ b.scope t)
    (hya : ∀ src, ¬ a.yields src) (hyb : ∀ src, ¬ b.yields src)
    (hoa : ∀ src, ¬ a.overrides src) (hob : ∀ src, ¬ b.overrides src) :
    ¬ Settled a b ∧ ¬ Settled b a := by
  have key : ∀ {x y : Norm S C}, SameOrder x y → x.source.act = y.source.act →
      (∀ t, x.scope t ↔ y.scope t) → (∀ src, ¬ x.overrides src) → (∀ src, ¬ y.yields src) →
      ¬ Settled x y := by
    intro x y _ hxy hs hox hyy ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis => exact hp.2.2.2.elim fun t ⟨hy, hx⟩ => hx ((hs t).2 hy)
    | posterior => exact hp.2.2.1 hxy
    | superior => cases hr
    | express =>
      cases hp with
      | inl h => exact hyy _ h
      | inr h => exact hox _ h.1
  exact ⟨key hord hact hscope hoa hyb,
    key (Eq.symm hord) (Eq.symm hact) (fun t => (hscope t).symm) hob hya⟩

/-- Two norms of one act whose conditions cross (neither strictly narrower than the other) and with
no clause on priority are never settled: specialis needs a narrower norm, posterior two acts, and
`superior` does not reconcile. `unsettled_within_act` is the case of equal conditions. (MH-313) -/
theorem unsettled_within_act_of_incomparable {a b : Norm S C}
    (hact : a.source.act = b.source.act)
    (hab : ¬ MoreSpecific a b) (hba : ¬ MoreSpecific b a)
    (hya : ∀ src, ¬ a.yields src) (hyb : ∀ src, ¬ b.yields src)
    (hoa : ∀ src, ¬ a.overrides src) (hob : ∀ src, ¬ b.overrides src) :
    ¬ Settled a b ∧ ¬ Settled b a := by
  have key : ∀ {x y : Norm S C}, x.source.act = y.source.act →
      ¬ MoreSpecific x y → (∀ src, ¬ x.overrides src) → (∀ src, ¬ y.yields src) →
      ¬ Settled x y := by
    intro x y hxy hs hox hyy ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis => exact hs hp.2.2
    | posterior => exact hp.2.2.1 hxy
    | superior => cases hr
    | express =>
      cases hp with
      | inl h => exact hyy _ h
      | inr h => exact hox _ h.1
  exact ⟨key hact hab hoa hyb, key (Eq.symm hact) hba hob hya⟩

/-- `a` is not narrower than `b` when some situation falls under `a`'s conditions and not `b`'s. -/
theorem not_moreSpecific_of {a b : Norm S C} {t : S} (ha : a.scope t) (hb : ¬ b.scope t) :
    ¬ MoreSpecific a b :=
  fun h => hb (h.1 t ha)

end Priority

/-! ## Open terms -/

/-- An open-textured term: a condition whose truth in a situation only a named body can
determine ('opravdani razlozi', 'javni interes', 'u razumnom roku'). -/
structure OpenTerm (S : Type) where
  /-- The words of the article, verbatim. -/
  term : String
  /-- Where the term is written. -/
  source : Source
  /-- Who determines it: the authority conducting the procedure, the court, … -/
  decidedBy : String
  /-- Why it cannot be decided formally. -/
  why : String

/-- Whether the term is met in a situation. Opaque: no proof can unfold it, so nothing about it can
be proved or refuted. A theorem that needs it takes `t.Holds s` (or `Determined`) as a hypothesis,
which marks its conclusion as resting on a human determination. -/
opaque OpenTerm.Holds {S : Type} (t : OpenTerm S) : S → Prop

/-- The body named by each term has determined it to be met in `s`. -/
def Determined {S : Type} (ts : List (OpenTerm S)) (s : S) : Prop :=
  ∀ t ∈ ts, t.Holds s

end BihLaw
