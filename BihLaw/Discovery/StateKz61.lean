import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.StateKz61

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/state-kz-61.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Krivični zakon čl. 61 st. 1 and 2: revoking a suspended sentence, by the new sentence.

* act: Krivični zakon Bosne i Hercegovine, Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23; jurisdiction `state`, rank `law`;
  version: 37/03 with every amending act to 47/23 applied here (no official consolidated text).
* situation: every sentence of imprisonment for an offence committed during the probation period, by its length in whole years
* measures: kazna zatvora za novo djelo (godina; čl. 61 st. 1: "zatvora od dvije godine").
* gap domain: every sentence of imprisonment for an offence committed during the probation period, by its length in whole years (čl. 61 st. 1: "Sud će opozvati uvjetnu osudu").
* reading: The two paragraphs split the sentences at one length; a fine falls under the second by its own words.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.StateKz61

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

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
  /-- Sud će opozvati uvjetnu osudu -/
  | must
  /-- odlučiti hoće li opozvati uvjetnu osudu -/
  | decides
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "kazna zatvora za novo djelo", unit := "godina" }]

/-- čl. 61 st. 1, its own conditions: "Sud će opozvati uvjetnu osudu ako osuđeni u toku vremena provjeravanja učini jedno ili više krivičnih djela za koja je izrečena kazna zatvora od dvije godine ili teža kazna." -/
def c61_1 : FRule Features Outcome :=
  ⟨"čl. 61 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .ge 2 "godina"))⟩], Outcome.must⟩
def g61_1 : FRule Features Outcome := c61_1
/-- čl. 61 st. 2 sentence 1, its own conditions: "Ako osuđeni u vrijeme provjeravanja učini jedno ili više krivičnih djela za koja je izrečena kazna zatvora u trajanju kraćem od dvije godine ili novčana kazna, sud će, pošto ocijeni sve okolnosti koje se odnose na učinjena krivična djela i učinioca, a posebno srodnost učinjenih krivičnih djela, njihov značaj i pobude iz kojih su učinjena, odlučiti hoće li opozvati uvjetnu osudu." -/
def c61_2_s1 : FRule Features Outcome :=
  ⟨"čl. 61 st. 2 sentence 1", [⟨fun _ => true, (.atom (.cmp 0 .lt 2 "godina"))⟩], Outcome.decides⟩
def g61_2_s1 : FRule Features Outcome := c61_2_s1

def rules : List (FRule Features Outcome) :=
  [g61_1, g61_2_s1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every sentence of imprisonment for an offence committed during the probation period, by its length in whole years. -/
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

theorem text_reach_c61_1 : Text.g61_1.Holds a0 (Logic.vecFun [2]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g61_1.cond a0) = .found [[2]] by decide)
    (List.Mem.head _)

theorem text_reach_c61_2_s1 : Text.g61_2_s1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g61_2_s1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.StateKz61
