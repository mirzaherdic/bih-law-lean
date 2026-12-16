import BihLaw.Threshold
import BihLaw.Search

/-!
# BihLaw.Discovery.Core

MH-355 (Lexifina 9): the pieces the deterministic discovery pilot adds on top of the threshold grid
(`BihLaw.Threshold`, MH-351). The pilot's schedules are written as structured data
(`scripts/discovery/schedules/*.json`, each field linked to a verbatim quote of the article), and
`scripts/discovery/run.py` generates one module per schedule (`BihLaw/Discovery/<Id>.lean`) in which
every search answer is a theorem proved by `decide`. This module holds what those modules share:

* **unreachable rules** and **inclusion between conditions**, both decided on the grid by asking for
  the gaps of a probe schedule: a condition `c` no value meets has no gap in the schedule with no rules
  (`unreachable_of_none`); `c` implies `d` for every value when the one-rule schedule `[d]` has no gap
  on `c` (`implies_of_none`). The second gives *lex specialis* (`MoreSpecific`) between two norms of
  one act without a hand-chosen proof; a gap point refutes it (`not_moreSpecific_of_witness`).
* `plain`: a duty with no exceptions written elsewhere whose conditions are one threshold condition,
  as a `ThresholdNorm` (the generated modules use it for every rule they model).

Nothing here is a finding. A grid entry stays a `Candidate`; certification still needs the
independent cross-check (`docs/method.md`, "Threshold-grid search", "Deterministic discovery").
-/

namespace BihLaw.Discovery

open BihLaw.Threshold

/-- A schedule used only to ask the grid a question: the given measures and rules, no outcomes that
clash. -/
def probe (ms : List Measure) (rules : List Condition) : Schedule Unit :=
  ⟨ms, rules.map fun c => ⟨"", c, .fixed ()⟩, fun _ _ => false⟩

/-- **Unreachable for every value.** If the schedule with no rules has no gap on `c`, no value of the
measures meets `c`. -/
theorem unreachable_of_none {ms : List Measure} {c : Condition} {limit : Nat}
    (h : checkGaps (probe ms []) c limit = .none) : ∀ x, ¬ c.Holds x := by
  intro x hx
  obtain ⟨r, hr, _⟩ := Schedule.checkGaps_none h x hx
  cases hr

/-- **Reachable.** A gap point of the schedule with no rules meets `c`. -/
theorem reachable_of_found {ms : List Measure} {c : Condition} {limit : Nat} {vs : List (List Nat)}
    (h : checkGaps (probe ms []) c limit = .found vs) {v : List Nat} (hv : v ∈ vs) :
    c.Holds (Logic.vecFun v) :=
  (Schedule.checkGaps_found h hv).1

/-- **Inclusion for every value.** If the one-rule schedule `[d]` has no gap on `c`, every value that
meets `c` meets `d`. -/
theorem implies_of_none {ms : List Measure} {c d : Condition} {limit : Nat}
    (h : checkGaps (probe ms [d]) c limit = .none) : ∀ x, c.Holds x → d.Holds x := by
  intro x hx
  obtain ⟨r, hr, _, _, hw⟩ := Schedule.checkGaps_none h x hx
  simp only [probe, List.map_cons, List.map_nil, List.mem_singleton] at hr
  subst hr
  exact hw

/-- **Not included.** A gap point of the one-rule schedule `[d]` on `c` meets `c` and not `d`. -/
theorem not_implies_of_found {ms : List Measure} {c d : Condition} {limit : Nat}
    {vs : List (List Nat)} (h : checkGaps (probe ms [d]) c limit = .found vs) {v : List Nat}
    (hv : v ∈ vs) : c.Holds (Logic.vecFun v) ∧ ¬ d.Holds (Logic.vecFun v) := by
  obtain ⟨hc, hn⟩ := Schedule.checkGaps_found h hv
  exact ⟨hc, hn ⟨"", d, .fixed ()⟩ (by simp [probe])⟩

section Norms

variable {S C Out : Type}

/-- A duty of one article whose conditions are exactly the threshold condition `when` on the measures
`R` reads, with no exception written elsewhere, making lawful what the outcome `out` allows. -/
def plain (O : Outcomes Out C) (R : Reading S) (src : Source) (when : Condition) (out : Out) :
    ThresholdNorm S C Out O R where
  norm := { source := src, scope := fun s => when.Holds (R.read s),
            deontic := .duty fun _ c => O.lawful out c }
  when := when
  out := out
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

variable {O : Outcomes Out C} {R : Reading S}

/-- *Lex specialis* from the grid: if `a`'s condition implies `b`'s for every value, and some
situation meets `b`'s and not `a`'s, then `a` is more specific. -/
theorem moreSpecific_of_grid {src₁ src₂ : Source} {c d : Condition} {o₁ o₂ : Out}
    (hin : ∀ x, c.Holds x → d.Holds x) (t : S) (ht : d.Holds (R.read t)) (hnt : ¬ c.Holds (R.read t)) :
    MoreSpecific (plain O R src₁ c o₁).norm (plain O R src₂ d o₂).norm :=
  ⟨fun _ h => hin _ h, t, ht, hnt⟩

/-- A situation that meets `a`'s condition and not `b`'s: `a` is not more specific than `b`. -/
theorem not_moreSpecific_of_witness {src₁ src₂ : Source} {c d : Condition} {o₁ o₂ : Out}
    (t : S) (ht : c.Holds (R.read t)) (hnt : ¬ d.Holds (R.read t)) :
    ¬ MoreSpecific (plain O R src₁ c o₁).norm (plain O R src₂ d o₂).norm :=
  fun h => hnt (h.1 t ht)

end Norms

/-! ## Answers as JSON (read by `scripts/discovery/run.py` from a probe file outside `BihLaw/`) -/

private def jsonStr (s : String) : String :=
  "\"" ++ (s.replace "\\" "\\\\").replace "\"" "\\\"" ++ "\""

private def jsonVec (v : List Nat) : String := "[" ++ ",".intercalate (v.map toString) ++ "]"

def overlapsJson : Overlaps → String
  | .none => "{\"result\":\"none\"}"
  | .found es => "{\"result\":\"found\",\"entries\":[" ++
      ",".intercalate (es.map fun e => "[" ++ jsonVec e.1 ++ "," ++ jsonStr e.2.1 ++ "," ++ jsonStr e.2.2 ++ "]") ++ "]}"
  | .tooLarge p l => "{\"result\":\"tooLarge\",\"points\":" ++ toString p ++ ",\"limit\":" ++ toString l ++ "}"
  | .unsupported why => "{\"result\":\"unsupported\",\"why\":" ++ jsonStr (toString (repr why)) ++ "}"

def gapsJson : Gaps → String
  | .none => "{\"result\":\"none\"}"
  | .found vs => "{\"result\":\"found\",\"points\":[" ++ ",".intercalate (vs.map jsonVec) ++ "]}"
  | .tooLarge p l => "{\"result\":\"tooLarge\",\"points\":" ++ toString p ++ ",\"limit\":" ++ toString l ++ "}"
  | .unsupported why => "{\"result\":\"unsupported\",\"why\":" ++ jsonStr (toString (repr why)) ++ "}"

end BihLaw.Discovery
