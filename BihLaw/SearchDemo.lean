import BihLaw.Search

/-!
# BihLaw.SearchDemo

**Fictional** controls for the finite-case search (`BihLaw.Search`, MH-348). Nothing here cites a
real act or is a finding; the acts are the `DEMO` acts of `BihLaw.Demo`.

A DEMO law fixes 8 days to appeal a first-instance decision (Art. 1(1)) and 3 days in an urgent
matter (Art. 7); a DEMO rulebook under it fixes 15 days (Art. 4). The situations are two yes/no
features, so four situations, all listed with a proof (`allCases`).

* Positive control: the search finds the law against the rulebook; the collision is a genuine
  conflict (different ranks, nothing reconciles them), and *lex superior* says the law applies, so
  the rulebook is unlawful where it collides (subordinate illegality).
* Negative control, priority: the search also finds Art. 7 against Art. 1(1), a raw collision that
  *lex specialis* settles: no genuine conflict anywhere.
* Negative control, exception: with Art. 1(1) written "except in urgent matters", the search over
  every situation finds nothing, which proves no collision.
* Incomplete enumeration: a sample that skips the urgent first-instance situation finds no
  collision of Art. 7 and Art. 1(1) and lists Art. 7 as unreachable; both are false.
* Uncovered situations on an explicit domain, and an unreachable rule.
* Permissions (MH-369, `MixedNorm`): a permission to shorten the deadline to 3 days in urgent matters
  collides with the 8-day duty there; two permissions with different values never collide, verified
  over every situation.
-/

namespace BihLaw.SearchDemo

open BihLaw.Search

/-- A decision: first instance or not, urgent matter or not. -/
structure Case where
  firstInstance : Bool
  urgent : Bool
  deriving DecidableEq, Repr

/-- The four situations, with a proof that there are no others. -/
def allCases : Enumeration Case :=
  (Enumeration.bool.prod Enumeration.bool).map (fun p => ⟨p.1, p.2⟩)
    (fun ⟨a, b⟩ => ⟨(a, b), rfl⟩)

def lawArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "DEMO Law on Procedure",
    gazette := "fictional", article }

def rulebookArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "DEMO Rulebook",
    gazette := "fictional", article }

/-- A norm without exceptions fixing `v` where `test` holds. -/
def plain (src : Source) (test : Case → Bool) (v : Nat) : FixingNorm Case Nat where
  norm := { source := src, scope := fun s => test s = true, deontic := .duty fun _ c => c = v }
  test := test
  value := fun _ => v
  test_iff := fun _ => ⟨fun h => ⟨h, fun _ he => nomatch he⟩, fun h => h.1⟩
  fixes := rfl

/-- Art. 1(1): 8 days to appeal a first-instance decision. -/
def general : FixingNorm Case Nat := plain (lawArt "Art. 1(1)") (fun s => s.firstInstance) 8

/-- Art. 7: 3 days in an urgent matter. -/
def urgentRule : FixingNorm Case Nat :=
  plain (lawArt "Art. 7") (fun s => s.firstInstance && s.urgent) 3

/-- Rulebook Art. 4: 15 days to appeal a first-instance decision. -/
def rulebook : FixingNorm Case Nat := plain (rulebookArt "Art. 4") (fun s => s.firstInstance) 15

def demoNorms : List (FixingNorm Case Nat) := [general, urgentRule, rulebook]

/-! ## What the search finds -/

/-- Over all four situations: the law against the rulebook in both first-instance situations, and
Art. 7 against both others in the urgent one (each pair in both orders). -/
theorem demo_report : report demoNorms allCases.all =
    [(⟨true, false⟩, "Art. 1(1)", "Art. 4"), (⟨true, false⟩, "Art. 4", "Art. 1(1)"),
     (⟨true, true⟩, "Art. 1(1)", "Art. 7"), (⟨true, true⟩, "Art. 1(1)", "Art. 4"),
     (⟨true, true⟩, "Art. 7", "Art. 1(1)"), (⟨true, true⟩, "Art. 7", "Art. 4"),
     (⟨true, true⟩, "Art. 4", "Art. 1(1)"), (⟨true, true⟩, "Art. 4", "Art. 7")] := by
  decide

/-! ## Positive control: law against rulebook -/

theorem found_law_rulebook :
    (⟨true, false⟩, general.toDRule, rulebook.toDRule) ∈ collisions demoNorms allCases.all :=
  mem_of_collide (List.Mem.head _) (List.Mem.tail _ (List.Mem.tail _ (List.Mem.head _)))
    (allCases.complete _) ((FixingNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

def lawRulebook : Candidate general.norm rulebook.norm := Candidate.ofMem found_law_rulebook

/-- The candidate is genuine: different ranks and no `yields` clause, so nothing reconciles them. -/
theorem demo_genuine : GenuineConflictAt general.norm rulebook.norm lawRulebook.situation :=
  lawRulebook.genuine
    (unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)).1
    (unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)).2

/-- *Lex superior* decides which applies (the law), but does not reconcile: the rulebook is
unlawful where it collides, which is why the conflict stays genuine. -/
theorem demo_law_applies : Prevails general.norm rulebook.norm lawRulebook.situation :=
  (superior_beats_posterior (a := general.norm) (b := rulebook.norm) rfl (by decide)
    (fun h => h) (fun h => h) lawRulebook.collide.1 lawRulebook.collide.2.1).2

/-! ## Negative control: a raw collision *lex specialis* settles -/

theorem found_urgent_general :
    (⟨true, true⟩, urgentRule.toDRule, general.toDRule) ∈ collisions demoNorms allCases.all :=
  mem_of_collide (List.Mem.tail _ (List.Mem.head _)) (List.Mem.head _)
    (allCases.complete _) ((FixingNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

def urgentGeneral : Candidate urgentRule.norm general.norm := Candidate.ofMem found_urgent_general

/-- Art. 7 is strictly narrower than Art. 1(1) in the same act. -/
theorem demo_specialis : Settled urgentRule.norm general.norm :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t h => by
        show t.firstInstance = true
        have h' : (t.firstInstance && t.urgent) = true := h
        cases hf : t.firstInstance <;> simp_all,
      ⟨⟨true, false⟩, rfl, fun h => Bool.false_ne_true h⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The collision is real, yet no situation makes it a genuine conflict. -/
theorem demo_settled_not_genuine : ¬ GenuineConflict urgentRule.norm general.norm :=
  not_genuineConflict_of_settled (.inl demo_specialis)

/-! ## Negative control: an exception -/

/-- Art. 1(1) with Art. 1(2): "except in urgent matters". The test applies the exception. -/
def generalExcept : FixingNorm Case Nat where
  norm := { source := lawArt "Art. 1(1)", scope := fun s => s.firstInstance = true,
            exceptions := [{ source := lawArt "Art. 1(2)", holds := fun s => s.urgent = true }],
            deontic := .duty fun _ c => c = 8 }
  test := fun s => s.firstInstance && !s.urgent
  value := fun _ => 8
  test_iff := fun s => by
    cases hf : s.firstInstance <;> cases hu : s.urgent <;>
      simp [Norm.applies, hf, hu]
  fixes := rfl

/-- Over every situation the search finds nothing, which proves the two never collide. -/
theorem demo_exception_empty : collisions [generalExcept, urgentRule] allCases.all = [] := rfl

theorem demo_exception_no_collision :
    ∀ a ∈ [generalExcept, urgentRule], ∀ b ∈ [generalExcept, urgentRule], ∀ s,
      ¬ Collide a.norm b.norm s :=
  (noCollision_iff _ allCases).1 demo_exception_empty

/-! ## A case skipped by an incomplete enumeration -/

/-- A sample that leaves out the urgent first-instance decision. -/
def sample : List Case := [⟨false, false⟩, ⟨false, true⟩, ⟨true, false⟩]

/-- The search over the sample finds no collision of Art. 7 and Art. 1(1) … -/
theorem skipped_empty : collisions [urgentRule, general] sample = [] := rfl

/-- … and yet they collide in the situation the sample skipped. An empty result over a sample is
not a proof; `noCollision_iff` needs an `Enumeration`. -/
theorem skipped_collision : Collide urgentRule.norm general.norm ⟨true, true⟩ :=
  urgentGeneral.collide

/-- Over the sample Art. 7 is listed as unreachable … -/
theorem skipped_unreachable :
    (unreachable [urgentRule, general] sample).map (·.cite) = ["Art. 7"] := by decide

/-- … though it governs the skipped situation. -/
theorem skipped_reachable : urgentRule.norm.applies ⟨true, true⟩ := urgentGeneral.collide.1

/-! ## Uncovered situations and unreachable rules -/

/-- On the explicit domain of all decisions, the two decisions that are not first-instance are
uncovered by these norms: a gap only relative to the domain chosen, not a finding. -/
theorem demo_uncovered :
    uncovered demoNorms allCases.all (fun _ => true) = [⟨false, false⟩, ⟨false, true⟩] := by
  decide

theorem demo_uncovered_sound : ∀ n ∈ demoNorms, ¬ n.norm.applies ⟨false, true⟩ :=
  (uncovered_sound (ns := demoNorms) (all := allCases.all) (dom := fun _ => true)
    (s := ⟨false, true⟩) (by rw [demo_uncovered]; exact List.Mem.tail _ (List.Mem.head _))).2

/-- On the domain of first-instance decisions nothing is uncovered, a proof that the norms cover it. -/
theorem demo_covered :
    ∀ s : Case, s.firstInstance = true → ∃ n ∈ demoNorms, n.norm.applies s :=
  (covered_iff demoNorms (allCases.onDomain fun s => s.firstInstance)).1 (by decide)

/-- Art. 8: 5 days for urgent matters, except in urgent matters (Art. 8(2)): an exception that takes
out every situation the rule covers. Unreachable, but not a `dead_rule` in the sense of
`docs/method.md` (its own conditions can hold; only the exception empties it). -/
def deadRule : FixingNorm Case Nat where
  norm := { source := lawArt "Art. 8", scope := fun s => s.urgent = true,
            exceptions := [{ source := lawArt "Art. 8(2)", holds := fun s => s.urgent = true }],
            deontic := .duty fun _ c => c = 5 }
  test := fun s => s.urgent && !s.urgent
  value := fun _ => 5
  test_iff := fun s => by cases hu : s.urgent <;> simp [Norm.applies, hu]
  fixes := rfl

theorem demo_unreachable_list :
    (unreachable [general, deadRule] allCases.all).map (·.cite) = ["Art. 8"] := by decide

/-- Over the full enumeration the listed rule is proved to govern no situation. -/
theorem demo_unreachable : ∀ s, ¬ deadRule.norm.applies s :=
  (unreachable_iff (ns := [general, deadRule]) allCases (List.Mem.tail _ (List.Mem.head _))).2 (by
    show deadRule.toDRule ∈ List.filter _ _
    exact List.mem_filter.2 ⟨List.Mem.tail _ (List.Mem.head _), by decide⟩)

/-! ## Permissions in the search (MH-369) -/

/-- A permission without exceptions allowing `v` where `test` holds. -/
def mayFix (src : Source) (test : Case → Bool) (v : Nat) : MixedNorm Case Nat where
  norm := { source := src, scope := fun s => test s = true, deontic := .permission fun _ c => c = v }
  stance := .permission
  test := test
  value := fun _ => v
  test_iff := fun _ => ⟨fun h => ⟨h, fun _ he => nomatch he⟩, fun h => h.1⟩
  fixes := rfl

/-- Art. 9: in an urgent matter the authority may set 3 days to appeal. -/
def mayShorten : MixedNorm Case Nat := mayFix (lawArt "Art. 9") (fun s => s.urgent) 3

/-- Art. 10: in any first-instance matter the authority may set 15 days. -/
def mayExtend : MixedNorm Case Nat := mayFix (lawArt "Art. 10") (fun s => s.firstInstance) 15

def mixedNorms : List (MixedNorm Case Nat) := [general.toMixed, mayShorten]

/-- The permission allows 3 days where Art. 1(1) makes only 8 lawful: urgent first-instance matters. -/
theorem mixed_report : MixedNorm.report mixedNorms allCases.all =
    [(⟨true, true⟩, "Art. 1(1)", "Art. 9"), (⟨true, true⟩, "Art. 9", "Art. 1(1)")] := by decide

theorem mixed_found :
    (⟨true, true⟩, general.toMixed.toDRule, mayShorten.toDRule) ∈
      MixedNorm.collisions mixedNorms allCases.all :=
  MixedNorm.mem_of_collide (List.Mem.head _) (List.Mem.tail _ (List.Mem.head _))
    (allCases.complete _) ((MixedNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

/-- One act, crossing conditions (Art. 9 also covers urgent second-instance matters), no clause on
priority: genuine. -/
theorem mixed_genuine : GenuineConflictAt general.norm mayShorten.norm ⟨true, true⟩ :=
  have h := unsettled_within_act_of_incomparable (a := general.norm) (b := mayShorten.norm) rfl
    (not_moreSpecific_of (t := (⟨true, false⟩ : Case)) rfl (fun h => nomatch h))
    (not_moreSpecific_of (t := (⟨false, true⟩ : Case)) rfl (fun h => nomatch h))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  (Candidate.ofMixedMem mixed_found).genuine h.1 h.2

/-- Two permissions allowing different deadlines, both applicable in urgent first-instance matters:
over every situation the search finds nothing, which proves they never collide. -/
theorem permissions_none : (MixedNorm.collisions [mayShorten, mayExtend] allCases.all).isEmpty := by
  decide

theorem permissions_never_collide :
    ∀ a ∈ [mayShorten, mayExtend], ∀ b ∈ [mayShorten, mayExtend], ∀ s, ¬ Collide a.norm b.norm s :=
  (MixedNorm.noCollision_iff _ allCases).1 (List.isEmpty_iff.1 permissions_none)

end BihLaw.SearchDemo
