import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Fpio140

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fpio-140.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o penzijskom i invalidskom osiguranju čl. 140 st. 2–3: the increase of the statutory pension of earlier beneficiaries, by the date on which they acquired the right.

* act: Zakon o penzijskom i invalidskom osiguranju, Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26; jurisdiction `fbih`, rank `law`;
  version: the corpus text of 13/18 with its amendments applied (not an official consolidated text; čl. 140 st. 2–3 as in 13/18).
* situation: A beneficiary of pension and invalidity insurance who acquired the right under the regulations applied before this law (čl. 140 st. 1), by the date of acquisition.
* measures: dan ostvarivanja prava (dan od 1.1.1990; čl. 140 st. 2: "koji su prava ostvarili do 31.07.1998. godine").
* gap domain: every beneficiary who acquired the right by 31.12.2007 (st. 3's last day); st. 1 keeps every right acquired under the earlier regulations, and st. 2–3 increase the statutory amount of those acquired up to that day (čl. 140 st. 3: "koji su prava ostvarili od 31.07.1998. godine do 31.12.2007. godine").
* reading: A date is a measure in days from 1.1.1990 (31.07.1998 is day 3133, 31.12.2007 day 6573), as docs/method.md requires; 'do' and 'od' are read inclusively, as the words say, so 31.07.1998 is in both paragraphs.
* reading: The two increases are alternative values of one amount (the statutory pension of one beneficiary): 10 % and 5 % cannot both be the increase (Outcomes.exact).
* reading: The domain starts at the epoch: rights acquired before 1.1.1990 are in st. 2 alike ('do 31.07.1998'), so the grid's lower end does not hide a case of st. 3.
* not modelled (unsupported): čl. 140 st. 1, "ta prava se obezbjeđuju i dalje, u dostignutom iznosu posljednje isplaćene penzije": keeps the amount reached (a computed value); st. 2–3 add the increases to it.
* not modelled (unsupported): čl. 140 st. 4, "neće se ponovo određivati po odredbama ovog zakona": a prohibition to redetermine earlier rights: another conduct.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Fpio140

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o penzijskom i invalidskom osiguranju (Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the increase of the statutory pension amount the paragraph fixes. -/
inductive Outcome where
  /-- povećava za 10% -/
  | p10
  /-- povećava za 5% -/
  | p5
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "dan ostvarivanja prava", unit := "dan od 1.1.1990" }]

/-- čl. 140 st. 2, its own conditions: "Korisnicima prava iz penzijskog i invalidskog osiguranja, koji su prava ostvarili do 31.07.1998. godine, zakonski iznos penzije se povećava za 10%" -/
def c140_2 : FRule Features Outcome :=
  ⟨"čl. 140 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 3133 "dan od 1.1.1990"))⟩], Outcome.p10⟩
def g140_2 : FRule Features Outcome := c140_2
/-- čl. 140 st. 3, its own conditions: "Korisnicima prava iz penzijskog i invalidskog osiguranja, koji su prava ostvarili od 31.07.1998. godine do 31.12.2007. godine, zakonski iznos penzije se povećava za 5%" -/
def c140_3 : FRule Features Outcome :=
  ⟨"čl. 140 st. 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 3133 "dan od 1.1.1990")) (.atom (.cmp 0 .le 6573 "dan od 1.1.1990")))⟩], Outcome.p5⟩
def g140_3 : FRule Features Outcome := c140_3

def rules : List (FRule Features Outcome) :=
  [g140_2, g140_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every beneficiary who acquired the right by 31.12.2007 (st. 3's last day); st. 1 keeps every right acquired under the earlier regulations, and st. 2–3 increase the statutory amount of those acquired up to that day. -/
def domain : Condition := (.atom (.cmp 0 .le 6573 "dan od 1.1.1990"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([3133], "čl. 140 st. 2", "čl. 140 st. 3"),
      ([3133], "čl. 140 st. 3", "čl. 140 st. 2")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c140_2 : Text.g140_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g140_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c140_3 : Text.g140_3.Holds a0 (Logic.vecFun [3133]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g140_3.cond a0) = .found [[3133]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A beneficiary of pension and invalidity insurance who acquired the right under the regulations applied before this law (čl. 140 st. 1), by the date of acquisition. -/
structure Beneficiary where
  /-- dan ostvarivanja prava, in dan od 1.1.1990 -/
  acquired : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Beneficiary`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Beneficiary where
  measures := Text.measures
  read s _ := s.acquired
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Beneficiary`. -/
def feat (s : Beneficiary) : Features := ⟨⟩

/-- čl. 140 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c140_2 : Norm Beneficiary Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 140 st. 2") Text.c140_2 []

/-- čl. 140 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c140_3 : Norm Beneficiary Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 140 st. 3") Text.c140_3 []

theorem collide_c140_2_c140_3 : Collide n_c140_2 n_c140_3 ⟨3133⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 140 st. 2 only, one under čl. 140 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c140_2_c140_3 : GenuineConflictAt n_c140_2 n_c140_3 ⟨3133⟩ :=
  ⟨collide_c140_2_c140_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨3134⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.Fpio140
