import BihLaw.Collective
import BihLaw.Patterns.Shares

/-!
# BihLaw.CollectiveDemo

**Fictional** controls for joint compliance (`BihLaw.Collective`, MH-352). Nothing here cites a real
act or is a finding: the act is a made-up "DEMO Law on Cultural Funds", and every assumption is named
below with where it comes from.

The DEMO law divides a fund each year. Art. 2, 3 and 4 give theatres, libraries and museums each at
least 40 % of the culture fund. Any two can be met (80 %), all three cannot (120 %): a joint conflict
no pairwise check sees (`beyond_pairwise`), and indeed the pairwise model finds no genuine conflict
between any two of them (`pairwise_model_silent`).

Assumptions, and their source:

* **The whole is finite** (`Split.within`): the parts of one fund add up to at most the fund. This is
  arithmetic, not a rule of the DEMO law, so it is the conduct type's bound, not a `Norm`. Parts are in
  basis points of the fund (10 000 = all of it), so "40 %" is exactly 4 000 and no rounding arises; for
  floors on amounts see `Patterns.minPart`.
* **Same whole**: each rule names the fund it governs (`Plan.fund`). A rule on another fund does not
  govern the situation and adds nothing to the test (`different_funds`).
* **Scope** of each floor: the fund being divided is the one it names; Art. 4 with the exception of
  Art. 9 ("not in an emergency year"); Art. 5 ("in an emergency year, theatres at least 10 %"), more
  special than Art. 2.

Controls:

* positive: `beyond_pairwise` (three 40 % floors, one fund);
* repaired: `repaired_compliable` (three 30 % floors: 90 %);
* different wholes: `different_funds` (the museums' floor on the sport fund);
* exception: `exception_removes` (Art. 4 not in emergency years) and `exception_keeps` (other years);
* priority: `specialis_not_genuine` (Art. 5 settled over Art. 2 by *lex specialis*: not reported as a
  genuine joint conflict; with Art. 2 left out the rest is compliable, `specialis_rest_compliable`).
-/

namespace BihLaw.CollectiveDemo

open BihLaw BihLaw.Collective BihLaw.Patterns

/-- Which whole is divided. -/
inductive Fund where
  | culture
  | sport
  deriving DecidableEq, Repr

/-- The situation: the fund being divided this year, and whether the year is an emergency year. -/
structure Plan where
  fund : Fund
  emergency : Bool

/-- The conduct: a split of the fund being divided, in basis points of it. The explicit domain bound
`within`: the parts add up to at most the whole fund (10 000). -/
structure Split where
  theatres : Nat
  libraries : Nat
  museums : Nat
  within : theatres + libraries + museums ≤ 10000

def Split.parts (c : Split) : List Nat := [c.theatres, c.libraries, c.museums]

theorem Split.parts_sum (c : Split) : c.parts.sum ≤ 10000 := by
  have := c.within
  simp only [Split.parts, List.sum_cons, List.sum_nil]
  omega

def art (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "DEMO Law on Cultural Funds",
    gazette := "fictional", article }

/-- A floor of `bp` basis points of fund `fund` for one part. -/
def floor (article : String) (fund : Fund) (part : Split → Nat) (bp : Nat) : Norm Plan Split :=
  { source := art article, scope := fun s => s.fund = fund,
    deontic := .duty fun _ c => bp ≤ part c }

def theatres40 : Norm Plan Split := floor "Art. 2" .culture Split.theatres 4000
def libraries40 : Norm Plan Split := floor "Art. 3" .culture Split.libraries 4000
def museums40 : Norm Plan Split := floor "Art. 4" .culture Split.museums 4000

def floors40 : List (Norm Plan Split) := [theatres40, libraries40, museums40]

def culture : Plan := ⟨.culture, false⟩
def cultureEmergency : Plan := ⟨.culture, true⟩

/-! ## Helpers -/

theorem honours_floor {a : String} {f : Fund} {part : Split → Nat} {bp : Nat} {s : Plan} {c : Split} :
    Honours (floor a f part bp) s c ↔ bp ≤ part c :=
  honours_duty (f := fun _ c => bp ≤ part c) rfl s c

/-- Floors of one act on one fund are never settled over each other (same conditions, no clause). -/
theorem floor_unsettled (a₁ a₂ : String) (f : Fund) (p₁ p₂ : Split → Nat) (b₁ b₂ : Nat) :
    ¬ Settled (floor a₁ f p₁ b₁) (floor a₂ f p₂ b₂) :=
  (unsettled_within_act (a := floor a₁ f p₁ b₁) (b := floor a₂ f p₂ b₂) rfl rfl
    (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)).1

theorem floor_applies {a : String} {f : Fund} {part : Split → Nat} {bp : Nat} {s : Plan}
    (h : s.fund = f) : (floor a f part bp).applies s :=
  Norm.applies_of_no_exceptions rfl h

/-- Every norm governing a situation in a list of floors is one of them. -/
theorem governs_floors40 {s : Plan} {n : Norm Plan Split} (h : Governs floors40 s n) :
    n = theatres40 ∨ n = libraries40 ∨ n = museums40 := by
  simpa [floors40] using h.1

/-! ## Positive control: three 40 % floors of one fund -/

/-- In a culture-fund year all three floors govern and no split meets them together: the template
`floors_compliable_iff` says floors can be met together only if they add up to at most the whole,
and 12 000 > 10 000. -/
theorem joint_conflict (s : Plan) (hs : s.fund = .culture) : JointConflictAt floors40 s := by
  intro ⟨c, hc⟩
  have h2 := honours_floor.1 (hc theatres40 ⟨by simp [floors40], floor_applies hs⟩)
  have h3 := honours_floor.1 (hc libraries40 ⟨by simp [floors40], floor_applies hs⟩)
  have h4 := honours_floor.1 (hc museums40 ⟨by simp [floors40], floor_applies hs⟩)
  have := (floors_compliable_iff [4000, 4000, 4000] 10000).1
    ⟨c.parts, ⟨h2, h3, h4, trivial⟩, c.parts_sum⟩
  exact absurd this (by decide)

/-- No floor is settled over another, so the joint conflict is genuine. -/
theorem floors40_unsettled (s : Plan) : Unsettled floors40 s := by
  intro a b ha hb _
  rcases governs_floors40 ha with rfl | rfl | rfl <;>
    rcases governs_floors40 hb with rfl | rfl | rfl <;> exact floor_unsettled _ _ _ _ _ _ _

/-- Any two of the floors (or one with itself) can be met: give each of the two 40 %. -/
theorem floors40_pairwise (s : Plan) : PairwiseCompliable floors40 s := by
  intro a b ha hb
  rcases governs_floors40 ha with rfl | rfl | rfl <;>
    rcases governs_floors40 hb with rfl | rfl | rfl <;>
    first
    | exact ⟨⟨4000, 4000, 0, by decide⟩, honours_floor.2 (by decide), honours_floor.2 (by decide)⟩
    | exact ⟨⟨4000, 0, 4000, by decide⟩, honours_floor.2 (by decide), honours_floor.2 (by decide)⟩
    | exact ⟨⟨0, 4000, 4000, by decide⟩, honours_floor.2 (by decide), honours_floor.2 (by decide)⟩

/-- **The pilot's claim.** In a culture-fund year the three floors are in genuine joint conflict and
every two of them can be met: a pairwise check cannot find it. -/
theorem beyond_pairwise : BeyondPairwise floors40 culture :=
  ⟨⟨joint_conflict culture rfl, floors40_unsettled culture⟩, floors40_pairwise culture⟩

/-- Every norm of `floors40` is a duty. -/
theorem floors40_duties : ∀ n ∈ floors40, ∃ f, n.deontic = .duty f := by
  intro n hn
  rcases (by simpa [floors40] using hn : n = theatres40 ∨ n = libraries40 ∨ n = museums40)
    with rfl | rfl | rfl <;> exact ⟨_, rfl⟩

/-- The pairwise model (`GenuineConflictAt`, `BihLaw.Defeasible`) finds nothing: no two of the floors
collide in any situation. -/
theorem pairwise_model_silent (a b : Norm Plan Split) (ha : a ∈ floors40) (hb : b ∈ floors40)
    (s : Plan) : ¬ GenuineConflictAt a b s := by
  intro ⟨⟨hA, hB, hcl⟩, _, _⟩
  obtain ⟨c, hca, hcb⟩ := floors40_pairwise s a b ⟨ha, hA⟩ ⟨hb, hB⟩
  obtain ⟨f, hf⟩ := floors40_duties a ha
  obtain ⟨g, hg⟩ := floors40_duties b hb
  exact (clash_duties_iff hf hg s).1 hcl c ⟨hca, hcb⟩

/-- No split meets three 40 % floors. -/
theorem no_split_meets (c : Split) (h₂ : 4000 ≤ c.theatres) (h₃ : 4000 ≤ c.libraries)
    (h₄ : 4000 ≤ c.museums) : False :=
  absurd ((floors_compliable_iff [4000, 4000, 4000] 10000).1 ⟨c.parts, ⟨h₂, h₃, h₄, trivial⟩, c.parts_sum⟩)
    (by decide)

/-! ## Repaired control: three 30 % floors -/

def floors30 : List (Norm Plan Split) :=
  [floor "Art. 2" .culture Split.theatres 3000, floor "Art. 3" .culture Split.libraries 3000,
   floor "Art. 4" .culture Split.museums 3000]

/-- Repaired to 30 % each, the floors are met together in every situation (90 % of the fund). -/
theorem repaired_compliable (s : Plan) : JointlyCompliable floors30 s := by
  refine ⟨⟨3000, 3000, 3000, by decide⟩, fun n hn => ?_⟩
  rcases (by simpa [floors30] using hn.1 : n = floor "Art. 2" .culture Split.theatres 3000 ∨
      n = floor "Art. 3" .culture Split.libraries 3000 ∨ n = floor "Art. 4" .culture Split.museums 3000)
    with rfl | rfl | rfl <;> exact honours_floor.2 (by decide)

/-! ## Different wholes: not every rule governs the same fund -/

/-- Art. 4 written for the sport fund instead. -/
def museumsSport : Norm Plan Split := floor "Art. 4" .sport Split.museums 4000

def differentFunds : List (Norm Plan Split) := [theatres40, libraries40, museumsSport]

/-- The same three 40 % floors, one of them on another fund, never conflict: in each situation only
the floors on the fund being divided govern. -/
theorem different_funds (s : Plan) : JointlyCompliable differentFunds s := by
  cases hf : s.fund with
  | culture =>
    refine ⟨⟨4000, 4000, 0, by decide⟩, fun n hn => ?_⟩
    rcases (by simpa [differentFunds] using hn.1 :
        n = theatres40 ∨ n = libraries40 ∨ n = museumsSport) with rfl | rfl | rfl
    · exact honours_floor.2 (by decide)
    · exact honours_floor.2 (by decide)
    · have h : s.fund = .sport := hn.2.1
      rw [hf] at h; cases h
  | sport =>
    refine ⟨⟨0, 0, 4000, by decide⟩, fun n hn => ?_⟩
    rcases (by simpa [differentFunds] using hn.1 :
        n = theatres40 ∨ n = libraries40 ∨ n = museumsSport) with rfl | rfl | rfl
    · have h : s.fund = .culture := hn.2.1
      rw [hf] at h; cases h
    · have h : s.fund = .culture := hn.2.1
      rw [hf] at h; cases h
    · exact honours_floor.2 (by decide)

/-! ## Exception: Art. 9 takes emergency years out of Art. 4 -/

/-- Art. 4 with the exception of Art. 9: "not in an emergency year". -/
def museums40x : Norm Plan Split :=
  { museums40 with exceptions := [⟨art "Art. 9", fun s => s.emergency = true⟩] }

def floors40x : List (Norm Plan Split) := [theatres40, libraries40, museums40x]

theorem honours_museums40x {s : Plan} {c : Split} : Honours museums40x s c ↔ 4000 ≤ c.museums :=
  honours_duty (f := fun _ c => 4000 ≤ c.museums) rfl s c

/-- In an emergency year Art. 4 does not govern, and the two remaining floors are met together. -/
theorem exception_removes : JointlyCompliable floors40x cultureEmergency := by
  refine ⟨⟨4000, 4000, 0, by decide⟩, fun n hn => ?_⟩
  rcases (by simpa [floors40x] using hn.1 : n = theatres40 ∨ n = libraries40 ∨ n = museums40x)
    with rfl | rfl | rfl
  · exact honours_floor.2 (by decide)
  · exact honours_floor.2 (by decide)
  · exact absurd hn (not_governs_of_defeated ⟨_, List.mem_singleton_self _, rfl⟩)

/-- In other culture-fund years the exception does not hold and the joint conflict stays. -/
theorem exception_keeps : JointConflictAt floors40x culture := by
  intro ⟨c, hc⟩
  have hx : museums40x.applies culture := ⟨rfl, by
    intro e he
    rw [List.mem_singleton.1 he]
    exact Bool.false_ne_true⟩
  exact no_split_meets c
    (honours_floor.1 (hc theatres40 ⟨by simp [floors40x], floor_applies rfl⟩))
    (honours_floor.1 (hc libraries40 ⟨by simp [floors40x], floor_applies rfl⟩))
    (honours_museums40x.1 (hc museums40x ⟨by simp [floors40x], hx⟩))

/-! ## Priority: Art. 5, more special than Art. 2 -/

/-- Art. 5: "in an emergency year, theatres get at least 10 % of the culture fund". -/
def theatresEmergency : Norm Plan Split :=
  { source := art "Art. 5", scope := fun s => s.fund = .culture ∧ s.emergency = true,
    deontic := .duty fun _ c => 1000 ≤ c.theatres }

def withSpecial : List (Norm Plan Split) := [theatres40, libraries40, museums40, theatresEmergency]

/-- *Lex specialis*: Art. 5 is settled over Art. 2 (same act, narrower conditions, no clause). -/
theorem specialis_settled : Settled theatresEmergency theatres40 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨culture, rfl, fun h => Bool.false_ne_true h.2⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem theatresEmergency_ne : theatresEmergency ≠ theatres40 :=
  fun h => absurd (congrArg (fun n => n.source.article) h) (by decide)

/-- In an emergency year all four govern and no split meets them (Art. 2 still asks 40 %), but Art. 5
is settled over Art. 2, so no genuine joint conflict is reported. -/
theorem specialis_not_genuine :
    JointConflictAt withSpecial cultureEmergency ∧ ¬ GenuineJointConflictAt withSpecial cultureEmergency := by
  have g2 : Governs withSpecial cultureEmergency theatres40 := ⟨by simp [withSpecial], floor_applies rfl⟩
  have g5 : Governs withSpecial cultureEmergency theatresEmergency :=
    ⟨by simp [withSpecial], Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩⟩
  refine ⟨fun ⟨c, hc⟩ => ?_, not_genuineJoint_of_settled g5 g2 theatresEmergency_ne specialis_settled⟩
  exact no_split_meets c (honours_floor.1 (hc theatres40 g2))
    (honours_floor.1 (hc libraries40 ⟨by simp [withSpecial], floor_applies rfl⟩))
    (honours_floor.1 (hc museums40 ⟨by simp [withSpecial], floor_applies rfl⟩))

/-- With Art. 2 left out where Art. 5 governs, the rest is met together (10 % + 40 % + 40 %). -/
theorem specialis_rest_compliable :
    JointlyCompliable [libraries40, museums40, theatresEmergency] cultureEmergency := by
  refine ⟨⟨1000, 4000, 4000, by decide⟩, fun n hn => ?_⟩
  rcases (by simpa using hn.1 : n = libraries40 ∨ n = museums40 ∨ n = theatresEmergency)
    with rfl | rfl | rfl
  · exact honours_floor.2 (by decide)
  · exact honours_floor.2 (by decide)
  · exact (honours_duty (f := fun _ c => 1000 ≤ c.theatres) rfl _ _).2 (by decide)

/-- In other culture-fund years Art. 5 does not govern, and the three floors are in genuine joint
conflict as before. -/
theorem specialis_other_years : GenuineJointConflictAt withSpecial culture := by
  have gov : ∀ n, Governs withSpecial culture n → n = theatres40 ∨ n = libraries40 ∨ n = museums40 := by
    intro n hn
    rcases (by simpa [withSpecial] using hn.1 :
        n = theatres40 ∨ n = libraries40 ∨ n = museums40 ∨ n = theatresEmergency) with h | h | h | h
    · exact Or.inl h
    · exact Or.inr (Or.inl h)
    · exact Or.inr (Or.inr h)
    · subst h; exact absurd hn.2.1.2 Bool.false_ne_true
  refine ⟨fun ⟨c, hc⟩ => ?_, ?_⟩
  · exact no_split_meets c
      (honours_floor.1 (hc theatres40 ⟨by simp [withSpecial], floor_applies rfl⟩))
      (honours_floor.1 (hc libraries40 ⟨by simp [withSpecial], floor_applies rfl⟩))
      (honours_floor.1 (hc museums40 ⟨by simp [withSpecial], floor_applies rfl⟩))
  · intro a b ha hb _
    rcases gov a ha with rfl | rfl | rfl <;>
      rcases gov b hb with rfl | rfl | rfl <;> exact floor_unsettled _ _ _ _ _ _ _

end BihLaw.CollectiveDemo
