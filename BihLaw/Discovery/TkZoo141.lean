import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZoo141

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zoo-141.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

TK Zakon o osnovnom odgoju i obrazovanju čl. 141 st. 3–4: whether a music-school teacher with secondary schooling found in the post may go on teaching, by years of teaching.

* act: Закон о основном одгоју и образовању, Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25; jurisdiction `canton-tuzlanski`, rank `law`;
  version: 10/20 (consolidated text) with the amendments to 5/25 applied (not an official consolidated text as a whole).
* situation: A person with a secondary music school found as a teacher of an instrument in a primary music school for an indefinite term, with the group of subjects and the professional exam that both paragraphs ask, by completed years of teaching on the day the law 9/15 entered into force.
* measures: radno iskustvo neposredno u nastavi (godina; čl. 141 st. 3: "најмање 20 година радног искуства непосредно у настави").
* gap domain: every such teacher found in the post: st. 3 and 4 name the same persons and split them by years of teaching (čl. 141 st. 3: "Лице са завршеном средњом музичком школом инструменталне наставе, затечено на пословима наставника инструменталне наставе").
* reading: 'Најмање 20 година' is 20 or more, 'мање од 20 година' fewer than 20, in completed years on the same day.
* reading: The conditions other than the years are word for word the same in both paragraphs and are left out of both alike.
* not modelled (not a case): čl. 141 st. 1, "најмање 30 година радног искуства непосредно у настави": class teachers from a teacher-training secondary school: other persons, one threshold.
* not modelled (not a case): čl. 141 st. 2, "имало 20 година радног искуства непосредно у настави": teachers of music or art as a subject: other persons, one count.
* not modelled (unsupported): čl. 141 st. 6, "30 и више година радног стажа од чега најмање 15 година на пословима секретара школе": school secretaries: two measures, one a part of the other; st. 7 takes everyone who does not meet st. 6 by its own words, so the two can neither overlap nor leave a gap.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZoo141

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о основном одгоју и образовању (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о основном одгоју и образовању",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 8/21, 11/21, 22/21, 5/22, 6/22 – presuda Ustavnog suda FBiH U-31/21, 10/22, 11/22, 9/23 – presuda Ustavnog suda FBiH U-25/22, 12/23, 5/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- on what terms the person may go on teaching. -/
inductive Outcome where
  /-- може и даље изводити инструменталну наставу -/
  | free
  /-- уз услов да најкасније до краја школске 2019/2020. године -/
  | conditional
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "radno iskustvo neposredno u nastavi", unit := "godina" }]

/-- čl. 141 st. 3, its own conditions: "Лице са завршеном средњом музичком школом инструменталне наставе, затечено на пословима наставника инструменталне наставе у основној музичкој школи на неодређено вријеме, које је положило педагошко-методичко-дидактичку групу предмета и које на дан ступања на снагу Закона о основном одгоју и образовању („Службене новине Тузланског кантона“, број: 9/15) има најмање 20 година радног искуства непосредно у настави и положен стручни испит, може и даље изводити инструменталну наставу у основној музичкој школи." -/
def c141_3 : FRule Features Outcome :=
  ⟨"čl. 141 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .ge 20 "godina"))⟩], Outcome.free⟩
def g141_3 : FRule Features Outcome := c141_3
/-- čl. 141 st. 4, its own conditions: "Лице са завршеном средњом музичком школом инструменталне наставе, затечено на пословима наставника инструменталне наставе у основној музичкој школи на неодређено вријеме, које је положило педагошко-методичко-дидактичку групу предмета и које на дан ступања на снагу Закона о основном одгоју и образовању („Службене новине Тузланског кантона“, број: 9/15) има мање од 20 година радног искуства непосредно у настави и положен стручни испит, може и даље изводити инструменталну наставу у основној музичкој школи, уз услов да најкасније до краја школске 2019/2020. године стекне одговарајући профил и стручну спрему." -/
def c141_4 : FRule Features Outcome :=
  ⟨"čl. 141 st. 4", [⟨fun _ => true, (.atom (.cmp 0 .lt 20 "godina"))⟩], Outcome.conditional⟩
def g141_4 : FRule Features Outcome := c141_4

def rules : List (FRule Features Outcome) :=
  [g141_3, g141_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every such teacher found in the post: st. 3 and 4 name the same persons and split them by years of teaching. -/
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

theorem text_reach_c141_3 : Text.g141_3.Holds a0 (Logic.vecFun [20]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g141_3.cond a0) = .found [[20]] by decide)
    (List.Mem.head _)

theorem text_reach_c141_4 : Text.g141_4.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g141_4.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.TkZoo141
