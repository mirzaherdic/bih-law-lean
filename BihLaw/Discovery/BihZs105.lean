import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihZs105

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-zs-105.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Zakon o strancima čl. 105 st. 1, 2: the longest ban on entry and stay, by years and by reasons of security.

* act: Zakon o strancima, Službeni glasnik BiH 88/15, 34/21, 63/23; jurisdiction `state`, rank `law`;
  version: the Parliamentary Assembly's unofficial consolidation of November 2023 (corpus text).
* situation: The period of the ban on entry and stay set with an expulsion, in years, and whether reasons of security or public order require a longer one (čl. 105 st. 2).
* measures: period zabrane ulaska i boravka (godine) (godina; čl. 105 st. 1: "koji ne može biti kraći od jedne ni duži od pet godina").
* feature `security` (yes/no): reasons of security, public order or peace require a longer ban (čl. 105 st. 2: "kada to zahtijevaju razlozi zaštite sigurnosti BiH, javnog poretka, javnog reda i mira").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: the provisions bound the ban and do not say that every length is judged by them; bans of one to five years are what st. 1 leaves free.
* exception read: čl. 105 st. 1 does not apply where security = true (čl. 105 st. 2: "kada to zahtijevaju razlozi zaštite sigurnosti BiH, javnog poretka, javnog reda i mira"): st. 2 says 'Izuzetno od stava (1) ovog člana', so the ceiling of st. 1 covers the other cases
* reading: 'ne može biti … ni duži od pet godina' bars every ban above 5 years (gt); 'može biti duži od pet godina' of st. 2 permits it (gt).
* reading: St. 2 opens with 'Izuzetno od stava (1) ovog člana': an express exception.
* not modelled (unsupported): čl. 105 st. 1, "ne može biti kraći od jedne": the floor meets only st. 3, which lets a ban be shortened and names no length; read by hand: st. 3 is a special rule for a ban already set.
* not modelled (unsupported): čl. 105 st. 3 tač. c, "najmanje 180 dana": the time spent outside BiH, another measure.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihZs105

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o strancima (Službeni glasnik BiH 88/15, 34/21, 63/23). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- reasons of security, public order or peace require a longer ban (čl. 105 st. 2: "kada to zahtijevaju razlozi zaštite sigurnosti BiH, javnog poretka, javnog reda i mira") -/
  security : Bool
  deriving DecidableEq, Repr

/-- security = false -/
def a0 : Features := ⟨false⟩
/-- security = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether a ban of that length may be set. -/
inductive Outcome where
  /-- ne može biti -/
  | barred
  /-- može biti -/
  | allowed
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "period zabrane ulaska i boravka (godine)", unit := "godina" }]

/-- čl. 105 st. 1, its own conditions: "koji ne može biti kraći od jedne ni duži od pet godina" -/
def c105_1 : FRule Features Outcome :=
  ⟨"čl. 105 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 5 "godina"))⟩], Outcome.barred⟩
/-- čl. 105 st. 1 as the grid takes it, minus its exceptions (čl. 105 st. 2: "kada to zahtijevaju razlozi zaštite sigurnosti BiH, javnog poretka, javnog reda i mira"). -/
def g105_1 : FRule Features Outcome := c105_1.minus [(fun f => decide (f.security = true))]
/-- čl. 105 st. 2, its own conditions: "period zabrane ulaska i boravka u BiH može biti duži od pet godina kada to zahtijevaju razlozi zaštite sigurnosti BiH, javnog poretka, javnog reda i mira" -/
def c105_2 : FRule Features Outcome :=
  ⟨"čl. 105 st. 2", [⟨fun f => decide (f.security = true), (.atom (.cmp 0 .gt 5 "godina"))⟩], Outcome.allowed⟩
def g105_2 : FRule Features Outcome := c105_2

def rules : List (FRule Features Outcome) :=
  [g105_1, g105_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "period zabrane ulaska i boravka (godine)", unit := "godina" }]

/-- čl. 105 st. 1, its own conditions: "koji ne može biti kraći od jedne ni duži od pet godina" -/
def c105_1 : FRule Features Outcome :=
  ⟨"čl. 105 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 5 "godina"))⟩], Outcome.barred⟩
def g105_1 : FRule Features Outcome := c105_1
/-- čl. 105 st. 2, its own conditions: "period zabrane ulaska i boravka u BiH može biti duži od pet godina kada to zahtijevaju razlozi zaštite sigurnosti BiH, javnog poretka, javnog reda i mira" -/
def c105_2 : FRule Features Outcome :=
  ⟨"čl. 105 st. 2", [⟨fun f => decide (f.security = true), (.atom (.cmp 0 .gt 5 "godina"))⟩], Outcome.allowed⟩
def g105_2 : FRule Features Outcome := c105_2

def rules : List (FRule Features Outcome) :=
  [g105_1, g105_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c105_1 : Text.g105_1.Holds a0 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g105_1.cond a0) = .found [[6]] by decide)
    (List.Mem.head _)

theorem text_reach_c105_2 : Text.g105_2.Holds a1 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g105_2.cond a1) = .found [[6]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([6], "čl. 105 st. 1", "čl. 105 st. 2"),
      ([6], "čl. 105 st. 2", "čl. 105 st. 1")] := by decide

theorem noexc_reach_c105_1 : Noexc.g105_1.Holds a0 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g105_1.cond a0) = .found [[6]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c105_2 : Noexc.g105_2.Holds a1 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g105_2.cond a1) = .found [[6]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The period of the ban on entry and stay set with an expulsion, in years, and whether reasons of security or public order require a longer one (čl. 105 st. 2). -/
structure EntryBan where
  /-- reasons of security, public order or peace require a longer ban -/
  security : Bool
  /-- period zabrane ulaska i boravka (godine), in godina -/
  years : Nat
  deriving DecidableEq, Repr

/-- The measures of a `EntryBan`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading EntryBan where
  measures := Text.measures
  read s _ := s.years
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `EntryBan`. -/
def feat (s : EntryBan) : Features := ⟨s.security⟩

/-- čl. 105 st. 1, a duty with its exceptions čl. 105 st. 2. -/
abbrev n_c105_1 : Norm EntryBan Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 105 st. 1") Text.c105_1 [(src "čl. 105 st. 2", fun f => decide (f.security = true))]

/-- čl. 105 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c105_2 : Norm EntryBan Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 105 st. 2") Text.c105_2 []

/-- Without the exceptions čl. 105 st. 1 and čl. 105 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c105_1_c105_2 : ∀ s, ¬ Collide n_c105_1 n_c105_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.BihZs105
