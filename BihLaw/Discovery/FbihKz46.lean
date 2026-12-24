import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKz46

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kz-46.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Krivični zakon čl. 46 st. 1 and 2: revoking conditional release for a new offence, by the prison imposed for it.

* act: Krivični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25; jurisdiction `fbih`, rank `law`;
  version: 36/03 with every amending act to 58/25 applied here (no official consolidated text).
* situation: A new offence on conditional release for which prison was imposed, by its length.
* measures: izrečena kazna zatvora za novo krivično djelo (godina; čl. 46 st. 1: "izrečena kazna zatvora preko jedne godine").
* gap domain: every prison sentence for an offence committed on conditional release (čl. 46 st. 1: "ako osuđeni za vrijeme uvjetnog otpusta učini jedno ili više krivičnih djela").
* reading: Whole years; 'preko' strict, 'do' inclusive, one threshold.
* reading: 'ili teža kazna' of st. 1 (long-term imprisonment) goes with st. 1 and adds no other band. A new offence punished by a fine is not named and lies outside the domain.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKz46

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- whether the court must or may revoke the release. -/
inductive Outcome where
  /-- Sud će opozvati uvjetni otpust -/
  | must
  /-- Sud može opozvati uvjetni otpust -/
  | may
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "izrečena kazna zatvora za novo krivično djelo", unit := "godina" }]

/-- čl. 46 st. 1, its own conditions: "Sud će opozvati uvjetni otpust ako osuđeni za vrijeme uvjetnog otpusta učini jedno ili više krivičnih djela za koja mu je izrečena kazna zatvora preko jedne godine" -/
def c46_1 : FRule Features Outcome :=
  ⟨"čl. 46 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 1 "godina"))⟩], Outcome.must⟩
def g46_1 : FRule Features Outcome := c46_1
/-- čl. 46 st. 2, its own conditions: "Sud može opozvati uvjetni otpust ako osuđeni na uvjetnom otpustu učini jedno ili više krivičnih djela za koja je izrečena kazna zatvora do jedne godine" -/
def c46_2 : FRule Features Outcome :=
  ⟨"čl. 46 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 1 "godina"))⟩], Outcome.may⟩
def g46_2 : FRule Features Outcome := c46_2

def rules : List (FRule Features Outcome) :=
  [g46_1, g46_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every prison sentence for an offence committed on conditional release. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c46_1 : Text.g46_1.Holds a0 (Logic.vecFun [2]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g46_1.cond a0) = .found [[2]] by decide)
    (List.Mem.head _)

theorem text_reach_c46_2 : Text.g46_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g46_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihKz46
