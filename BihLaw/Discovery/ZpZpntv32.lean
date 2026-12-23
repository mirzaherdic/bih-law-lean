import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZpZpntv32

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zp-zpntv-32.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ŽP Zakon o plaćama i naknadama u tijelima vlasti čl. 32: sick pay of a civil servant or employee, by the days of sick leave and by injury at work.

* act: Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske, Narodne novine Županije Posavske 9/23, 2/25; jurisdiction `canton-posavski`, rank `law`;
  version: 9/23 with 2/25 applied (corpus/, MH-986).
* situation: One day of sick leave of a civil servant or employee within its first 12 months (čl. 32), by the number of days the leave has lasted and whether an injury at work caused it.
* measures: dani bolovanja (dan; čl. 32 st. 2: "bolovanje preko 42 dana").
* feature `injury` (yes/no): an injury at work caused the absence (čl. 32 st. 3) (čl. 32 st. 3: "ako je do odsutnosti s posla došlo iz razloga povrede na radu").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every day of sick leave in the first 12 months: st. 1 gives the allowance for sick leave, st. 2 for leave over 42 days (čl. 32 st. 1: "Državni službenik i namještenik ima pravo na naknadu plaće za vrijeme privremene spriječenosti za rad (bolovanje)").
* exception read: čl. 32 st. 2 does not apply where injury = true (čl. 32 st. 3: "ako je do odsutnosti s posla došlo iz razloga povrede na radu"): st. 3 gives the full amount where an injury at work caused the absence, to the same persons ('Osobe iz stavka (1)'); it is read as the special rule for that cause, so the 80% of st. 2 covers the other causes
* reading: 'do 42 kalendarska dana' is at most 42 (le), 'preko 42 dana' above 42 (gt); st. 2 takes up the leave of st. 1, so its days are calendar days too.
* reading: 'Full' is the net pay of the previous month in st. 1 and st. 3; the previous pay of st. 2 is read as the same base.
* not modelled (unsupported): čl. 32 st. 2, "a najduže 12 mjeseci": the end after 12 months is counted in months, another unit than days; the situations are limited to the first 12 months, and the limit was compared by hand with the health insurance law.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZpZpntv32

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske (Narodne novine Županije Posavske 9/23, 2/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o plaćama i naknadama u tijelima vlasti Županije Posavske",
    gazette := "Narodne novine Županije Posavske 9/23, 2/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- an injury at work caused the absence (čl. 32 st. 3) (čl. 32 st. 3: "ako je do odsutnosti s posla došlo iz razloga povrede na radu") -/
  injury : Bool
  deriving DecidableEq, Repr

/-- injury = false -/
def a0 : Features := ⟨false⟩
/-- injury = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the share of the previous pay čl. 32 gives. -/
inductive Outcome where
  /-- u punom iznosu -/
  | full
  /-- 80% -/
  | p80
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "dani bolovanja", unit := "dan" }]

/-- čl. 32 st. 1, its own conditions: "Državni službenik i namještenik ima pravo na naknadu plaće za vrijeme privremene spriječenosti za rad (bolovanje) do 42 kalendarska dana u visini njegove neto plaće isplaćene za prethodni mjesec." -/
def c32_1 : FRule Features Outcome :=
  ⟨"čl. 32 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 42 "dan"))⟩], Outcome.full⟩
def g32_1 : FRule Features Outcome := c32_1
/-- čl. 32 st. 2, its own conditions: "Naknada plaće za bolovanje preko 42 dana iz stavka (1) ovog članka isplaćuje se u iznosu od 80% plaće koju je državni službenik i namještenik ostvario prije odsutnosti s posla zbog bolovanja, a najduže 12 mjeseci." -/
def c32_2 : FRule Features Outcome :=
  ⟨"čl. 32 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 42 "dan"))⟩], Outcome.p80⟩
/-- čl. 32 st. 2 as the grid takes it, minus its exceptions (čl. 32 st. 3: "ako je do odsutnosti s posla došlo iz razloga povrede na radu"). -/
def g32_2 : FRule Features Outcome := c32_2.minus [(fun f => decide (f.injury = true))]
/-- čl. 32 st. 3, its own conditions: "Osobe iz stavka (1) ovog članka imaju pravo na naknadu plaće u punom iznosu koju su ostvarili za prethodni mjesec ako je do odsutnosti s posla došlo iz razloga povrede na radu." -/
def c32_3 : FRule Features Outcome :=
  ⟨"čl. 32 st. 3", [⟨fun f => decide (f.injury = true), .always⟩], Outcome.full⟩
def g32_3 : FRule Features Outcome := c32_3

def rules : List (FRule Features Outcome) :=
  [g32_1, g32_2, g32_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every day of sick leave in the first 12 months: st. 1 gives the allowance for sick leave, st. 2 for leave over 42 days. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "dani bolovanja", unit := "dan" }]

/-- čl. 32 st. 1, its own conditions: "Državni službenik i namještenik ima pravo na naknadu plaće za vrijeme privremene spriječenosti za rad (bolovanje) do 42 kalendarska dana u visini njegove neto plaće isplaćene za prethodni mjesec." -/
def c32_1 : FRule Features Outcome :=
  ⟨"čl. 32 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 42 "dan"))⟩], Outcome.full⟩
def g32_1 : FRule Features Outcome := c32_1
/-- čl. 32 st. 2, its own conditions: "Naknada plaće za bolovanje preko 42 dana iz stavka (1) ovog članka isplaćuje se u iznosu od 80% plaće koju je državni službenik i namještenik ostvario prije odsutnosti s posla zbog bolovanja, a najduže 12 mjeseci." -/
def c32_2 : FRule Features Outcome :=
  ⟨"čl. 32 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 42 "dan"))⟩], Outcome.p80⟩
def g32_2 : FRule Features Outcome := c32_2
/-- čl. 32 st. 3, its own conditions: "Osobe iz stavka (1) ovog članka imaju pravo na naknadu plaće u punom iznosu koju su ostvarili za prethodni mjesec ako je do odsutnosti s posla došlo iz razloga povrede na radu." -/
def c32_3 : FRule Features Outcome :=
  ⟨"čl. 32 st. 3", [⟨fun f => decide (f.injury = true), .always⟩], Outcome.full⟩
def g32_3 : FRule Features Outcome := c32_3

def rules : List (FRule Features Outcome) :=
  [g32_1, g32_2, g32_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every day of sick leave in the first 12 months: st. 1 gives the allowance for sick leave, st. 2 for leave over 42 days. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c32_1 : Text.g32_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g32_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c32_2 : Text.g32_2.Holds a0 (Logic.vecFun [43]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g32_2.cond a0) = .found [[43]] by decide)
    (List.Mem.head _)

theorem text_reach_c32_3 : Text.g32_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g32_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([43], "čl. 32 st. 2", "čl. 32 st. 3"),
      ([43], "čl. 32 st. 3", "čl. 32 st. 2")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c32_1 : Noexc.g32_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g32_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c32_2 : Noexc.g32_2.Holds a0 (Logic.vecFun [43]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g32_2.cond a0) = .found [[43]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c32_3 : Noexc.g32_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g32_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One day of sick leave of a civil servant or employee within its first 12 months (čl. 32), by the number of days the leave has lasted and whether an injury at work caused it. -/
structure SickPay where
  /-- an injury at work caused the absence (čl. 32 st. 3) -/
  injury : Bool
  /-- dani bolovanja, in dan -/
  days : Nat
  deriving DecidableEq, Repr

/-- The measures of a `SickPay`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading SickPay where
  measures := Text.measures
  read s _ := s.days
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `SickPay`. -/
def feat (s : SickPay) : Features := ⟨s.injury⟩

/-- čl. 32 st. 2, a duty with its exceptions čl. 32 st. 3. -/
abbrev n_c32_2 : Norm SickPay Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 32 st. 2") Text.c32_2 [(src "čl. 32 st. 3", fun f => decide (f.injury = true))]

/-- čl. 32 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c32_3 : Norm SickPay Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 32 st. 3") Text.c32_3 []

/-- Without the exceptions čl. 32 st. 2 and čl. 32 st. 3 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c32_2_c32_3 : ∀ s, ¬ Collide n_c32_2 n_c32_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.ZpZpntv32
