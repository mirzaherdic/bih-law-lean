import BihLaw.Threshold

/-!
# BihLaw.ThresholdDemo

**Fictional** controls for the threshold-grid search (`BihLaw.Threshold`, MH-351). Nothing here
cites a real act or is a finding; every schedule and act is a `DEMO` one, and all amounts are in
fening (1 KM = 100 fening) so that "1.000 KM" is the whole number `100000`.

* Two adjacent fee intervals ("below 1.000 KM" / "1.000 KM or more"): verified, no overlap and no
  gap for any value.
* An endpoint gap ("below 1.000 KM" / "above 1.000 KM"): the gap at exactly 1.000 KM is found and
  proved; the repaired schedule is the adjacent one.
* Incompatible outcomes ("up to 1.000 KM" / "1.000 KM or more", two fees): the overlap at exactly
  1.000 KM is found and proved; the repaired schedule is the adjacent one.
* Two compatible bounds over two measures (a deadline of at most 30 days and one of at least 15
  days): no clash, verified; with "at least 45 days" the clash is found at a grid point.
* Gaps are relative to an explicit domain: a capped schedule has a gap above the cap on all values
  and none on the domain the schedule is meant for.
* Unsupported input gets no result: a measure against a measure, a computed outcome, a threshold
  in another unit (KM for fening, working for calendar days), a dense measure, date arithmetic, an
  open term. An oversized grid gets `tooLarge` before anything is built.
* BiH norms: a grid entry between a law and a rulebook is a genuine conflict; one between two
  articles of one act that *lex specialis* settles is not; an exception, applied before the search,
  leaves nothing to find.
* Permissions (MH-369): a permission against a prohibition at a shared endpoint is found and proved
  genuine; with adjacent thresholds it is verified clean for every value; two permissions never clash,
  even where both apply; the bounds test (`PermOutcomes.bounds`) tells a permitted range inside a
  required one from one that reaches outside it.
-/

namespace BihLaw.ThresholdDemo

open BihLaw.Threshold

/-- The value of the claim, in fening. -/
def value : Measure := { name := "value of the claim", unit := "fening" }

def ge (i k : Nat) (u : String) : Condition := .atom (.cmp i .ge k u)
def gt (i k : Nat) (u : String) : Condition := .atom (.cmp i .gt k u)
def lt (i k : Nat) (u : String) : Condition := .atom (.cmp i .lt k u)
def le (i k : Nat) (u : String) : Condition := .atom (.cmp i .le k u)

/-- A fee schedule over the value of the claim; fees are fixed amounts in fening. -/
def fees (rules : List (Rule Nat)) : Schedule Nat :=
  { measures := [value], rules, clash := (Outcomes.exact Nat).clash }

/-! ## Two adjacent fee intervals (positive control) -/

/-- Tariff 1: below 1.000 KM, 20 KM. Tariff 2: 1.000 KM or more, 50 KM. -/
def adjacent : Schedule Nat :=
  fees [⟨"Tariff 1", lt 0 100000 "fening", .fixed 2000⟩, ⟨"Tariff 2", ge 0 100000 "fening", .fixed 5000⟩]

theorem adjacent_check : checkOverlaps adjacent = .none := by decide
theorem adjacent_consistent : adjacent.Consistent := Schedule.checkOverlaps_none adjacent_check

theorem adjacent_gaps : checkGaps adjacent .always = .none := by decide
theorem adjacent_complete : adjacent.Complete .always := Schedule.checkGaps_none adjacent_gaps

/-! ## Endpoint gap and its repair -/

/-- Tariff 2 written "above 1.000 KM": exactly 1.000 KM has no fee. -/
def endpointGap : Schedule Nat :=
  fees [⟨"Tariff 1", lt 0 100000 "fening", .fixed 2000⟩, ⟨"Tariff 2", gt 0 100000 "fening", .fixed 5000⟩]

theorem endpointGap_check : checkGaps endpointGap .always = .found [[100000]] := by decide

/-- The counterexample, proved: exactly 1.000 KM is in the domain and no tariff applies. -/
theorem endpointGap_witness :
    Condition.Holds (Logic.vecFun [100000]) .always ∧
      ∀ r ∈ endpointGap.rules, ¬ r.when.Holds (Logic.vecFun [100000]) :=
  Schedule.checkGaps_found endpointGap_check (List.Mem.head _)

theorem endpointGap_incomplete : ¬ endpointGap.Complete .always :=
  Schedule.not_complete_of_found endpointGap_check (List.Mem.head _)

/-- No overlap, though: the gap is the only defect. -/
theorem endpointGap_overlaps : checkOverlaps endpointGap = .none := by decide

/-! ## Incompatible outcomes and their repair -/

/-- Tariff 1 written "up to 1.000 KM" (inclusive): at exactly 1.000 KM both tariffs apply. -/
def overlapping : Schedule Nat :=
  fees [⟨"Tariff 1", le 0 100000 "fening", .fixed 2000⟩, ⟨"Tariff 2", ge 0 100000 "fening", .fixed 5000⟩]

theorem overlapping_check : checkOverlaps overlapping =
    .found [([100000], "Tariff 1", "Tariff 2"), ([100000], "Tariff 2", "Tariff 1")] := by decide

theorem overlapping_inconsistent : ¬ overlapping.Consistent :=
  Schedule.not_consistent_of_found overlapping_check (List.Mem.head _)

/-- Both tariffs apply at 1.000 KM and their fees clash. -/
theorem overlapping_witness :
    ∃ r₁ ∈ overlapping.rules, ∃ r₂ ∈ overlapping.rules, ∃ o₁ o₂, r₁.cite = "Tariff 1" ∧
      r₂.cite = "Tariff 2" ∧ r₁.out = .fixed o₁ ∧ r₂.out = .fixed o₂ ∧
        r₁.when.Holds (Logic.vecFun [100000]) ∧ r₂.when.Holds (Logic.vecFun [100000]) ∧
          overlapping.clash o₁ o₂ = true :=
  Schedule.checkOverlaps_found overlapping_check (List.Mem.head _)

/-- The same two tariffs with the same fee do not clash: overlap of coverage alone is no defect. -/
theorem overlapping_same_fee : checkOverlaps
    (fees [⟨"Tariff 1", le 0 100000 "fening", .fixed 2000⟩,
      ⟨"Tariff 2", ge 0 100000 "fening", .fixed 2000⟩]) = .none := by decide

/-! ## Two compatible bounds over two measures -/

def employees : Measure := { name := "employees", unit := "person" }
def turnover : Measure := { name := "annual turnover", unit := "fening" }

/-- Art. A: an employer with 50 or more employees reports within at most 30 days. Art. B: one with
an annual turnover above 4.000.000 KM reports no earlier than 15 days. Values are days. -/
def bounds (bLo : Nat) : Schedule Bound :=
  { measures := [employees, turnover],
    rules := [⟨"Art. A", ge 0 50 "person", .fixed { hi := some 30 }⟩,
              ⟨"Art. B", gt 1 400000000 "fening", .fixed { lo := bLo }⟩],
    clash := Outcomes.bounds.clash }

/-- From 15 to 30 days honours both: no clash for any number of employees and any turnover. -/
theorem bounds_compatible : checkOverlaps (bounds 15) = .none := by decide

theorem bounds_compatible_consistent : (bounds 15).Consistent :=
  Schedule.checkOverlaps_none bounds_compatible

/-- With "at least 45 days" no day honours both, found at 50 employees and 4.000.000,01 KM. -/
theorem bounds_incompatible : checkOverlaps (bounds 45) =
    .found [([50, 400000001], "Art. A", "Art. B"), ([50, 400000001], "Art. B", "Art. A")] := by
  decide

/-! ## Gaps need an explicit domain -/

/-- Tariff 2 capped at 10.000 KM. -/
def capped : Schedule Nat :=
  fees [⟨"Tariff 1", lt 0 100000 "fening", .fixed 2000⟩,
        ⟨"Tariff 2", .and (ge 0 100000 "fening") (le 0 1000000 "fening"), .fixed 5000⟩]

/-- On every value, the claims above 10.000 KM have no fee … -/
theorem capped_all : checkGaps capped .always = .found [[1000001]] := by decide

/-- … but the schedule is complete on the domain it is meant for (claims up to 10.000 KM). A gap claim
is a claim about a stated domain, never about "all values" by default. -/
theorem capped_domain : checkGaps capped (le 0 1000000 "fening") = .none := by decide

theorem capped_domain_complete : capped.Complete (le 0 1000000 "fening") :=
  Schedule.checkGaps_none capped_domain

/-! ## Unsupported input: no result -/

def paid : Measure := { name := "amount paid", unit := "fening" }

/-- Paid below the amount due compares two measures: not a threshold. -/
theorem unsupported_measures : checkOverlaps
    { measures := [value, paid], clash := (Outcomes.exact Nat).clash,
      rules := [⟨"Art. 1", .atom (.measures 1 .lt 0), .fixed 1⟩] } =
    .unsupported [.measureVsMeasure 1 0] := by decide

/-- A fee of 2 % of the value is computed from the case. -/
theorem unsupported_outcome : checkOverlaps
    (fees [⟨"Tariff 3", ge 0 1000000 "fening", .computed "2 % of the value"⟩]) =
    .unsupported [.computedOutcome "Tariff 3" "2 % of the value"] := by decide

/-- A threshold in KM on a measure in fening: no conversion is assumed. -/
theorem unsupported_unit : checkOverlaps (fees [⟨"Tariff 1", lt 0 1000 "KM", .fixed 2000⟩]) =
    .unsupported [.unitMismatch "value of the claim" "fening" "KM"] := by decide

/-- A deadline in calendar days with a threshold in working days: not the same unit. -/
theorem unsupported_working_days : checkGaps
    { measures := [{ name := "days since service", unit := "calendar day" }],
      clash := (Outcomes.exact Nat).clash,
      rules := [⟨"Art. 9", le 0 8 "working day", .fixed 1⟩] } .always =
    .unsupported [.unitMismatch "days since service" "calendar day" "working day"] := by decide

/-- A rate with decimals is a dense quantity. -/
theorem unsupported_dense : checkOverlaps
    { measures := [{ name := "interest rate", unit := "percent", scale := .dense }],
      clash := (Outcomes.exact Nat).clash, rules := [⟨"Art. 2", gt 0 5 "percent", .fixed 1⟩] } =
    .unsupported [.notWhole "interest rate"] := by decide

/-- "Within 15 days of service" needs date arithmetic, and "justified reasons" a body's decision. -/
theorem unsupported_date_open : checkOverlaps
    (fees [⟨"Art. 4", .and (.atom (.computed "date of service + 15 days"))
      (.atom (.openTerm "opravdani razlozi")), .fixed 1⟩]) =
    .unsupported [.computed "date of service + 15 days", .openTerm "opravdani razlozi"] := by decide

/-- A threshold on a measure the schedule does not declare. -/
theorem unsupported_unknown : checkOverlaps (fees [⟨"Art. 5", ge 3 1 "fening", .fixed 1⟩]) =
    .unsupported [.unknownMeasure 3] := by decide

/-! ## Oversized grid: refused before it is built -/

/-- Four measures with 20 thresholds each: `21 ^ 4 = 194481` points, above the default bound. -/
def oversized : Schedule Nat :=
  { measures := (List.range 4).map fun _ => { name := "m", unit := "u" },
    clash := (Outcomes.exact Nat).clash,
    rules := (List.range 4).flatMap fun i =>
      (List.range 20).map fun j => ⟨"r", ge i (j + 1) "u", .fixed 0⟩ }

set_option maxRecDepth 4000 in
theorem oversized_check : checkOverlaps oversized = .tooLarge 194481 100000 := by decide

set_option maxRecDepth 4000 in
/-- The size is computed from the thresholds alone, without building the grid. -/
theorem oversized_size : oversized.overlapGridSize = 194481 := by decide

/-! ## BiH norms: priority and exceptions are kept -/

/-- A claim before a court, by its value in fening. -/
structure Claim where
  value : Nat
  deriving DecidableEq, Repr

def claims : Reading Claim where
  measures := [value]
  read s _ := s.value
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp at hi; omega
    subst this; rfl

def lawArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "DEMO Law on Court Fees",
    gazette := "fictional", article }

def rulebookArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "DEMO Tariff Rulebook",
    gazette := "fictional", article }

abbrev FeeNorm := ThresholdNorm Claim Nat Nat (Outcomes.exact Nat) claims

/-- A norm without exceptions fixing `fee` where `when` holds. -/
def plain (src : Source) (when : Condition) (fee : Nat) : FeeNorm where
  norm := { source := src, scope := fun s => when.Holds (claims.read s),
            deontic := .duty fun _ c => c = fee }
  when := when
  out := fee
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

/-- Law Art. 10: 50 KM for a claim of 1.000 KM or more. -/
def art10 : FeeNorm := plain (lawArt "Art. 10") (ge 0 100000 "fening") 5000

/-- Law Art. 11: 30 KM for a claim from 1.000 KM to 2.000 KM (narrower than Art. 10). -/
def art11 : FeeNorm :=
  plain (lawArt "Art. 11") (.and (ge 0 100000 "fening") (le 0 200000 "fening")) 3000

/-- Rulebook Art. 3: 40 KM for a claim of 500 KM or more. -/
def rule3 : FeeNorm := plain (rulebookArt "Art. 3") (ge 0 50000 "fening") 4000

/-- Law vs rulebook: found at 1.000 KM. -/
theorem law_rulebook_check : checkOverlaps (schedule _ claims [art10, rule3]) =
    .found [([100000], "Art. 10", "Art. 3"), ([100000], "Art. 3", "Art. 10")] := by decide

/-- The grid point as a situation: both norms govern it and fix different fees. -/
theorem law_rulebook_collide : Collide art10.norm rule3.norm ⟨100000⟩ :=
  (collide_iff art10 rule3 _).2 ⟨by decide, by decide, rfl⟩

def lawRulebook : BihLaw.Search.Candidate art10.norm rule3.norm := ⟨⟨100000⟩, law_rulebook_collide⟩

/-- Different ranks and no `yields` clause: genuine (the rulebook is unlawful where it collides). -/
theorem law_rulebook_genuine : GenuineConflictAt art10.norm rule3.norm lawRulebook.situation :=
  lawRulebook.genuine
    (unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)).1
    (unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)).2

/-- Art. 11 vs Art. 10: the grid finds a raw collision at 1.000 KM … -/
theorem specialis_check : checkOverlaps (schedule _ claims [art11, art10]) =
    .found [([100000], "Art. 11", "Art. 10"), ([100000], "Art. 10", "Art. 11")] := by decide

/-- … but Art. 11 is strictly narrower in the same act: settled, so no genuine conflict anywhere. -/
theorem specialis_settled : Settled art11.norm art10.norm :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨⟨300000⟩, (Condition.eval_compile _ _).1 rfl, by
      show ¬ (Condition.and (ge 0 100000 "fening") (le 0 200000 "fening")).Holds
        (claims.read ⟨300000⟩)
      decide⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem specialis_not_genuine : ¬ GenuineConflict art11.norm art10.norm :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl specialis_settled)

/-- Law Art. 12: 80 KM above 2.000 KM. -/
def art12 : FeeNorm := plain (lawArt "Art. 12") (gt 0 200000 "fening") 8000

/-- Art. 10 with Art. 10(2), "except claims above 2.000 KM": the exception is part of `when`. -/
def art10except : FeeNorm where
  norm := { source := lawArt "Art. 10", scope := fun s => 100000 ≤ s.value,
            exceptions := [{ source := lawArt "Art. 10(2)", holds := fun s => 200000 < s.value }],
            deontic := .duty fun _ c => c = 5000 }
  when := .and (ge 0 100000 "fening") (.not (gt 0 200000 "fening"))
  out := 5000
  applies_iff _ := by
    simp [Norm.applies, Condition.Holds, Atom.Holds, Cmp.Holds, claims]
  deontic_eq := rfl

/-- Without the exception, Art. 10 and Art. 12 collide above 2.000 KM … -/
theorem exception_missing : checkOverlaps (schedule _ claims [art10, art12]) =
    .found [([200001], "Art. 10", "Art. 12"), ([200001], "Art. 12", "Art. 10")] := by decide

/-- … with it, the search finds nothing, which proves they never collide, for any value. -/
theorem exception_check : checkOverlaps (schedule _ claims [art10except, art12]) = .none := by
  decide

theorem exception_no_collision :
    ∀ a ∈ [art10except, art12], ∀ b ∈ [art10except, art12], ∀ s, ¬ Collide a.norm b.norm s :=
  noCollision exception_check

/-! ## Permissions on the grid (MH-369) -/

/-- A seller and the cash payment it receives, in fening. -/
structure Sale where
  cash : Nat
  deriving DecidableEq, Repr

def cash : Measure := { name := "cash payment", unit := "fening" }

def sales : Reading Sale where
  measures := [cash]
  read s _ := s.cash
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp at hi; omega
    subst this; rfl

def cashArt (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "DEMO Law on Cash Payments",
    gazette := "fictional", article }

/-- Conduct: the seller receives the payment in cash (`true`) or not. -/
abbrev CashO := PermOutcomes.exact Bool

/-- A permission without exceptions: receiving cash is allowed where `when` holds. -/
def mayReceive (src : Source) (when : Condition) : PermissionNorm Sale Bool Bool CashO sales where
  norm := { source := src, scope := fun s => when.Holds (sales.read s),
            deontic := .permission fun _ c => c = true }
  when := when
  out := true
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

/-- A prohibition without exceptions: receiving cash is forbidden where `when` holds. -/
def mayNotReceive (src : Source) (when : Condition) : ThresholdNorm Sale Bool Bool CashO.toOutcomes sales where
  norm := { source := src, scope := fun s => when.Holds (sales.read s),
            deontic := .duty fun _ c => c = false }
  when := when
  out := false
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

/-- Art. 20: cash may be received up to 10.000 KM (inclusive). -/
def art20 : PermissionNorm Sale Bool Bool CashO sales := mayReceive (cashArt "Art. 20") (le 0 1000000 "fening")

/-- Art. 21: cash may not be received from 10.000 KM on. -/
def art21 : ThresholdNorm Sale Bool Bool CashO.toOutcomes sales :=
  mayNotReceive (cashArt "Art. 21") (ge 0 1000000 "fening")

def permProhib : List (MixedThresholdNorm Sale Bool Bool CashO sales) := [art20.toMixed, art21.toMixed]

/-- The shared endpoint: exactly 10.000 KM is both allowed and forbidden. -/
theorem permission_prohibition_check : checkOverlaps (mixedSchedule CashO sales permProhib) =
    .found [([1000000], "Art. 20", "Art. 21"), ([1000000], "Art. 21", "Art. 20")] := by decide

/-- The grid entry, carried by the library to a collision of the two norms. -/
theorem permission_prohibition_collide : Collide art20.norm art21.norm ⟨1000000⟩ := by
  obtain ⟨a, ha, b, hb, ea, eb, hc⟩ :=
    MixedThresholdNorm.collide_of_found permission_prohibition_check (List.Mem.head _)
  simp only [permProhib, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at ha hb
  rcases ha with rfl | rfl <;> rcases hb with rfl | rfl <;>
    first | exact hc | (exfalso; revert ea eb; decide)

/-- One act, crossing conditions (Art. 20 also covers 0 KM, Art. 21 also 20.000 KM), no clause on
priority: genuine. -/
theorem permission_prohibition_genuine : GenuineConflictAt art20.norm art21.norm ⟨1000000⟩ :=
  have h := unsettled_within_act_of_incomparable (a := art20.norm) (b := art21.norm) rfl
    (not_moreSpecific_of (t := (⟨0⟩ : Sale))
      (show (le 0 1000000 "fening").Holds (sales.read ⟨0⟩) by decide)
      (show ¬ (ge 0 1000000 "fening").Holds (sales.read ⟨0⟩) by decide))
    (not_moreSpecific_of (t := (⟨2000000⟩ : Sale))
      (show (ge 0 1000000 "fening").Holds (sales.read ⟨2000000⟩) by decide)
      (show ¬ (le 0 1000000 "fening").Holds (sales.read ⟨2000000⟩) by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  BihLaw.Search.Candidate.genuine ⟨⟨1000000⟩, permission_prohibition_collide⟩ h.1 h.2

/-- Repaired: Art. 20 written "below 10.000 KM", adjacent to Art. 21. -/
def art20Repaired : PermissionNorm Sale Bool Bool CashO sales :=
  mayReceive (cashArt "Art. 20 (repaired)") (lt 0 1000000 "fening")

def permProhibRepaired : List (MixedThresholdNorm Sale Bool Bool CashO sales) :=
  [art20Repaired.toMixed, art21.toMixed]

theorem permission_prohibition_repaired_check :
    checkOverlaps (mixedSchedule CashO sales permProhibRepaired) = .none := by decide

/-- Verified for every amount: the repaired permission and the prohibition never collide. -/
theorem permission_prohibition_repaired :
    ∀ a ∈ permProhibRepaired, ∀ b ∈ permProhibRepaired, ∀ s, ¬ Collide a.norm b.norm s :=
  MixedThresholdNorm.noCollision permission_prohibition_repaired_check

/-- Art. 22: cash may be received from 5.000 KM on (overlapping Art. 20 from 5.000 to 10.000 KM). -/
def art22 : PermissionNorm Sale Bool Bool CashO sales := mayReceive (cashArt "Art. 22") (ge 0 500000 "fening")

def twoPermissions : List (MixedThresholdNorm Sale Bool Bool CashO sales) := [art20.toMixed, art22.toMixed]

/-- Both permissions govern 5.000 to 10.000 KM, yet nothing clashes … -/
theorem permissions_check : checkOverlaps (mixedSchedule CashO sales twoPermissions) = .none := by decide

theorem permissions_both_apply : art20.norm.applies ⟨700000⟩ ∧ art22.norm.applies ⟨700000⟩ :=
  ⟨(art20.applies_iff _).2 (by decide), (art22.applies_iff _).2 (by decide)⟩

/-- … and two permissions never collide, whatever their conditions (`not_collide_of_permissions`). -/
theorem permissions_never_clash : ∀ s, ¬ Collide art20.norm art22.norm s :=
  MixedThresholdNorm.not_collide_of_permissions (a := art20.toMixed) (b := art22.toMixed) rfl rfl

/-! ### Bounds: a permitted range against a required one -/

/-- A permission allowing 0 to 30 days stays inside a duty of "at most 30 days": no clash. Allowing up
to 45 days escapes it (31 days are allowed and unlawful); allowing 10 to 20 days stays inside a duty of
"at least 5 days". -/
theorem bounds_escapes :
    Bound.escapes { hi := some 30 } { hi := some 30 } = false ∧
    Bound.escapes { hi := some 45 } { hi := some 30 } = true ∧
    Bound.escapes { lo := 10, hi := some 20 } { lo := 5 } = false ∧
    Bound.escapes { lo := 0 } { lo := 5 } = true := by decide

/-- The 45-day permission against the 30-day duty: 31 days is the conduct that escapes. -/
theorem bounds_escape_witness :
    ∃ v, Bound.Allows { hi := some 45 } v ∧ ¬ Bound.Allows { hi := some 30 } v :=
  (Bound.escapes_iff _ _).1 rfl

end BihLaw.ThresholdDemo
