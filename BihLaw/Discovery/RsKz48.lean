import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsKz48

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-kz-48.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Krivični zakonik čl. 48 st. 1 and 2: revoking conditional release, by the new sentence.

* act: Krivični zakonik Republike Srpske, Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23; jurisdiction `rs`, rank `law`;
  version: 64/17 with every amending act to 78/26 and the court decisions applied here (no official consolidated text).
* situation: every sentence of imprisonment for an offence committed during conditional release, by its length in whole years
* measures: kazna zatvora za novo djelo (godina; čl. 48 st. 1: "preko jedne godine").
* gap domain: every sentence of imprisonment for an offence committed during conditional release, by its length in whole years (čl. 48 st. 1: "Sud će opozvati uslovni otpust").
* reading: The two paragraphs split the sentences at one length; a fine falls under the second by its own words.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsKz48

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- whether the court must revoke. -/
inductive Outcome where
  /-- Sud će opozvati uslovni otpust -/
  | must
  /-- Sud može opozvati uslovni otpust -/
  | decides
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "kazna zatvora za novo djelo", unit := "godina" }]

/-- čl. 48 st. 1, its own conditions: "Sud će opozvati uslovni otpust ako osuđeni dok je na uslovnom otpustu učini jedno ili više krivičnih djela za koje je izrečena kazna zatvora preko jedne godine." -/
def c48_1 : FRule Features Outcome :=
  ⟨"čl. 48 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 1 "godina"))⟩], Outcome.must⟩
def g48_1 : FRule Features Outcome := c48_1
/-- čl. 48 st. 2 sentence 1, its own conditions: "Sud može opozvati uslovni otpust ako uslovno otpušteni učini jedno ili više krivičnih djela za koje je izrečena kazna zatvora do jedne godine." -/
def c48_2_s1 : FRule Features Outcome :=
  ⟨"čl. 48 st. 2 sentence 1", [⟨fun _ => true, (.atom (.cmp 0 .le 1 "godina"))⟩], Outcome.decides⟩
def g48_2_s1 : FRule Features Outcome := c48_2_s1

def rules : List (FRule Features Outcome) :=
  [g48_1, g48_2_s1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every sentence of imprisonment for an offence committed during conditional release, by its length in whole years. -/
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

theorem text_reach_c48_1 : Text.g48_1.Holds a0 (Logic.vecFun [2]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g48_1.cond a0) = .found [[2]] by decide)
    (List.Mem.head _)

theorem text_reach_c48_2_s1 : Text.g48_2_s1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g48_2_s1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsKz48
