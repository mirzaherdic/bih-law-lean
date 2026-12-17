import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsZor61

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-zor-61.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Zakon o radu čl. 61 st. 2–3: the yearly ceiling on a worker's overtime hours, and the higher maximum a collective agreement may fix.

* act: Zakon o radu, Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26; jurisdiction `rs`, rank `law`;
  version: the corpus consolidation of 1/16 with the later amendments and Constitutional Court decisions of the gazette list applied (not an official consolidated text).
* situation: Overtime of one worker (čl. 60) in one calendar year, by the hours worked overtime in that year and by whether a collective agreement fixes the maximum of čl. 61 st. 3.
* measures: prekovremeni rad radnika u toku kalendarske godine (časova) (sat; čl. 61 st. 2: "Radnik u toku kalendarske godine ne može raditi prekovremeno više od 180 časova").
* feature `agreement` (yes/no): kolektivni ugovor utvrđuje maksimalno trajanje prekovremenog rada iz stava 3 (čl. 61 st. 3: "kolektivnim ugovorom može se utvrditi maksimalno trajanje prekovremenog rada").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: st. 2 and st. 3 only bound overtime from above; overtime within the bounds rests on čl. 60, whose conditions are open terms ('neplaniranog povećanja obima posla', 'u drugim slučajevima kada je to neophodno'), so a gap search on this schedule would list only the hours below the ceilings, which no rule here has to govern.
* exception read: čl. 61 st. 2 does not apply where agreement = true (čl. 61 st. 3: "Izuzetno od stava 2. ovog člana, kolektivnim ugovorom može se utvrditi"): 'Izuzetno od stava 2. ovog člana' makes st. 3 an express exception to st. 2: where a collective agreement fixes the maximum under st. 3, the 180-hour ceiling of st. 2 does not apply, so st. 2 is read for the other workers only. Read without it, st. 2 forbids and st. 3 allows the hours from 181 to 230 for one worker: the noexc variant shows that collision.
* reading: Measure in whole hours of overtime ('časova') of one worker in one calendar year ('u toku kalendarske godine', 'godišnje'); 'više od 180 časova' strict, 'do 230 časova' inclusive.
* reading: st. 3 is read as allowing the worker's overtime up to the maximum the collective agreement fixes, and the feature 'agreement' as an agreement that fixes it at the 230 hours st. 3 allows; a lower maximum fixed by an agreement would be a measure compared with a measure, which the grid does not take.
* reading: The outcome says whether the hours are allowed: a prohibition (st. 2, 'ne može') and an allowance (st. 3, 'može se utvrditi') of the same hours clash (Outcomes.exact).
* not modelled (unsupported): čl. 61 st. 1, "Prekovremeni rad iz člana 60. ovog zakona ne može trajati više od deset časova sedmično, niti duže od četiri časa dnevno.": weekly and daily ceilings: other measures than the yearly hours this schedule sorts. st. 3 lets the collective agreement raise only the yearly maximum, so it neither widens nor collides with st. 1 (both clauses of st. 1 are prohibitions of the same kind, which cannot clash with each other).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsZor61

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o radu (Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o radu",
    gazette := "Službeni glasnik Republike Srpske 1/16, 66/18, 91/21 (odluka Ustavnog suda RS), 119/21, 112/23, 39/24, 28/26 (odluka Ustavnog suda RS), 59/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- kolektivni ugovor utvrđuje maksimalno trajanje prekovremenog rada iz stava 3 (čl. 61 st. 3: "kolektivnim ugovorom može se utvrditi maksimalno trajanje prekovremenog rada") -/
  agreement : Bool
  deriving DecidableEq, Repr

/-- agreement = false -/
def a0 : Features := ⟨false⟩
/-- agreement = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether the worker's overtime hours are allowed. -/
inductive Outcome where
  /-- ne može raditi prekovremeno -/
  | zabranjen
  /-- može se utvrditi maksimalno trajanje prekovremenog rada -/
  | dopusten
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "prekovremeni rad radnika u toku kalendarske godine (časova)", unit := "sat" }]

/-- čl. 61 st. 2, its own conditions: "Radnik u toku kalendarske godine ne može raditi prekovremeno više od 180 časova." -/
def c61_2 : FRule Features Outcome :=
  ⟨"čl. 61 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 180 "sat"))⟩], Outcome.zabranjen⟩
/-- čl. 61 st. 2 as the grid takes it, minus its exceptions (čl. 61 st. 3: "Izuzetno od stava 2. ovog člana, kolektivnim ugovorom može se utvrditi"). -/
def g61_2 : FRule Features Outcome := c61_2.minus [(fun f => decide (f.agreement = true))]
/-- čl. 61 st. 3, its own conditions: "Izuzetno od stava 2. ovog člana, kolektivnim ugovorom može se utvrditi maksimalno trajanje prekovremenog rada do 230 časova godišnje." -/
def c61_3 : FRule Features Outcome :=
  ⟨"čl. 61 st. 3", [⟨fun f => decide (f.agreement = true), (.atom (.cmp 0 .le 230 "sat"))⟩], Outcome.dopusten⟩
def g61_3 : FRule Features Outcome := c61_3

def rules : List (FRule Features Outcome) :=
  [g61_2, g61_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "prekovremeni rad radnika u toku kalendarske godine (časova)", unit := "sat" }]

/-- čl. 61 st. 2, its own conditions: "Radnik u toku kalendarske godine ne može raditi prekovremeno više od 180 časova." -/
def c61_2 : FRule Features Outcome :=
  ⟨"čl. 61 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 180 "sat"))⟩], Outcome.zabranjen⟩
def g61_2 : FRule Features Outcome := c61_2
/-- čl. 61 st. 3, its own conditions: "Izuzetno od stava 2. ovog člana, kolektivnim ugovorom može se utvrditi maksimalno trajanje prekovremenog rada do 230 časova godišnje." -/
def c61_3 : FRule Features Outcome :=
  ⟨"čl. 61 st. 3", [⟨fun f => decide (f.agreement = true), (.atom (.cmp 0 .le 230 "sat"))⟩], Outcome.dopusten⟩
def g61_3 : FRule Features Outcome := c61_3

def rules : List (FRule Features Outcome) :=
  [g61_2, g61_3]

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

theorem text_reach_c61_2 : Text.g61_2.Holds a0 (Logic.vecFun [181]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g61_2.cond a0) = .found [[181]] by decide)
    (List.Mem.head _)

theorem text_reach_c61_3 : Text.g61_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g61_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([181], "čl. 61 st. 2", "čl. 61 st. 3"),
      ([181], "čl. 61 st. 3", "čl. 61 st. 2")] := by decide

theorem noexc_reach_c61_2 : Noexc.g61_2.Holds a0 (Logic.vecFun [181]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g61_2.cond a0) = .found [[181]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c61_3 : Noexc.g61_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g61_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- Overtime of one worker (čl. 60) in one calendar year, by the hours worked overtime in that year and by whether a collective agreement fixes the maximum of čl. 61 st. 3. -/
structure Overtime where
  /-- kolektivni ugovor utvrđuje maksimalno trajanje prekovremenog rada iz stava 3 -/
  agreement : Bool
  /-- prekovremeni rad radnika u toku kalendarske godine (časova), in sat -/
  hours : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Overtime`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Overtime where
  measures := Text.measures
  read s _ := s.hours
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Overtime`. -/
def feat (s : Overtime) : Features := ⟨s.agreement⟩

/-- čl. 61 st. 2, a duty with its exceptions čl. 61 st. 3. -/
abbrev n_c61_2 : Norm Overtime Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 61 st. 2") Text.c61_2 [(src "čl. 61 st. 3", fun f => decide (f.agreement = true))]

/-- čl. 61 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c61_3 : Norm Overtime Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 61 st. 3") Text.c61_3 []

/-- Without the exceptions čl. 61 st. 2 and čl. 61 st. 3 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c61_2_c61_3 : ∀ s, ¬ Collide n_c61_2 n_c61_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.RsZor61
