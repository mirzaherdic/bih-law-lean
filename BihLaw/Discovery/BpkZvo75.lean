import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZvo75

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zvo-75.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Goražde Zakon o visokom obrazovanju čl. 75: the period for which academic staff are elected, by title and whether an extension was asked for.

* act: Закон о високом образовању, Službene novine Bosansko-podrinjskog kantona Goražde 3/26; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: 3/26 as published (Serbian edition, Cyrillic).
* situation: A member of the academic staff elected to a title, and whether the conditions for a higher title are not met and an extension was asked for.
* measures: .
* feature `title` (`asU` (асистент), `vas` (виши асистент), `lek` (лектор), `doc` (доцент), `van` (ванредни професор), `red` (редовни професор), `asV` (асистент), `pre` (предавач високе школе), `prv` (професор високе школе)): zvanje (čl. 74 st. 1: "Универзитет додјељује научно-наставна и умјетничка звања").
* feature `extended` (yes/no): an extension asked for without the conditions for a higher title (čl. 75 st. 5: "на његов захтјев").
* the search runs once per feature assignment (18, `assignments`), each a threshold grid.
* gap domain: every title of čl. 74 (čl. 74 st. 1: "Универзитет додјељује научно-наставна и умјетничка звања").
* reading: Titles are the nine of čl. 74; 'асистент' at a university and at a high school are two values, since čl. 75 st. 1 and st. 3 treat them apart. St. 5 names the assistant without the institution and reaches both.
* reading: An extension comes on top of the first period, so st. 5 and 6 answer a later question than st. 1 and 3; they are searched as different values and the overlap is read afterwards. The grid calls the assistant's pairs genuine only because st. 5 covers two kinds of institution at once; an extension of 'период на који је изабран' presupposes the first period and does not contradict it.
* not modelled (unsupported): čl. 78 st. 4, "уколико је провео у настави најмање три године након избора у звање асистента": one lower bound for one title; three years end before the four of čl. 75, so the early election can happen.
* not modelled (unsupported): čl. 78 st. 5, "уколико је провео у настави најмање три године након избора у звање вишег асистента": one lower bound for another title; three years end before the five of čl. 75.
* not modelled (unsupported): čl. 75 st. 4, "узимају се у обзир и раније испуњени услови": no period; against the framework law it is BIH-0737.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZvo75

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о високом образовању (Službene novine Bosansko-podrinjskog kantona Goražde 3/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о високом образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26", article }

/-- zvanje (čl. 74 st. 1: "Универзитет додјељује научно-наставна и умјетничка звања"). -/
inductive Title where
  /-- асистент (čl. 74 st. 1 tač. f) -/
  | asU
  /-- виши асистент (čl. 74 st. 1 tač. e) -/
  | vas
  /-- лектор (čl. 74 st. 1 tač. d) -/
  | lek
  /-- доцент (čl. 74 st. 1 tač. c) -/
  | doc
  /-- ванредни професор (čl. 74 st. 1 tač. b) -/
  | van
  /-- редовни професор (čl. 74 st. 1 tač. a) -/
  | red
  /-- асистент (čl. 74 st. 2 tač. c) -/
  | asV
  /-- предавач високе школе (čl. 74 st. 2 tač. b) -/
  | pre
  /-- професор високе школе (čl. 74 st. 2 tač. a) -/
  | prv
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- zvanje (čl. 74 st. 1: "Универзитет додјељује научно-наставна и умјетничка звања") -/
  title : Title
  /-- an extension asked for without the conditions for a higher title (čl. 75 st. 5: "на његов захтјев") -/
  extended : Bool
  deriving DecidableEq, Repr

/-- title = asU, extended = false -/
def a0 : Features := ⟨.asU, false⟩
/-- title = asU, extended = true -/
def a1 : Features := ⟨.asU, true⟩
/-- title = vas, extended = false -/
def a2 : Features := ⟨.vas, false⟩
/-- title = vas, extended = true -/
def a3 : Features := ⟨.vas, true⟩
/-- title = lek, extended = false -/
def a4 : Features := ⟨.lek, false⟩
/-- title = lek, extended = true -/
def a5 : Features := ⟨.lek, true⟩
/-- title = doc, extended = false -/
def a6 : Features := ⟨.doc, false⟩
/-- title = doc, extended = true -/
def a7 : Features := ⟨.doc, true⟩
/-- title = van, extended = false -/
def a8 : Features := ⟨.van, false⟩
/-- title = van, extended = true -/
def a9 : Features := ⟨.van, true⟩
/-- title = red, extended = false -/
def a10 : Features := ⟨.red, false⟩
/-- title = red, extended = true -/
def a11 : Features := ⟨.red, true⟩
/-- title = asV, extended = false -/
def a12 : Features := ⟨.asV, false⟩
/-- title = asV, extended = true -/
def a13 : Features := ⟨.asV, true⟩
/-- title = pre, extended = false -/
def a14 : Features := ⟨.pre, false⟩
/-- title = pre, extended = true -/
def a15 : Features := ⟨.pre, true⟩
/-- title = prv, extended = false -/
def a16 : Features := ⟨.prv, false⟩
/-- title = prv, extended = true -/
def a17 : Features := ⟨.prv, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the period, or the extension of it. -/
inductive Outcome where
  /-- на период од четири године -/
  | y4
  /-- на период од пет година -/
  | y5
  /-- на период од шест година -/
  | y6
  /-- трајно -/
  | perm
  /-- продужити за двије године -/
  | plus2
  /-- продужити за пет година -/
  | plus5
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 75 st. 1 tač. a, its own conditions: "асистент на период од четири године без могућности реизбора" -/
def c75_1_a : FRule Features Outcome :=
  ⟨"čl. 75 st. 1 tač. a", [⟨fun f => decide (f.title = .asU), .always⟩], Outcome.y4⟩
def g75_1_a : FRule Features Outcome := c75_1_a
/-- čl. 75 st. 1 tač. b, its own conditions: "виши асистент на период од пет година с могућношћу поновног избора ако постигне степен трећег циклуса" -/
def c75_1_b : FRule Features Outcome :=
  ⟨"čl. 75 st. 1 tač. b", [⟨fun f => decide (f.title = .vas), .always⟩], Outcome.y5⟩
def g75_1_b : FRule Features Outcome := c75_1_b
/-- čl. 75 st. 1 tač. c, its own conditions: "лектор на период од пет година без могућности реизбора" -/
def c75_1_c : FRule Features Outcome :=
  ⟨"čl. 75 st. 1 tač. c", [⟨fun f => decide (f.title = .lek), .always⟩], Outcome.y5⟩
def g75_1_c : FRule Features Outcome := c75_1_c
/-- čl. 75 st. 1 tač. d, its own conditions: "доцент на период од пет година с могућношћу поновног избора" -/
def c75_1_d : FRule Features Outcome :=
  ⟨"čl. 75 st. 1 tač. d", [⟨fun f => decide (f.title = .doc), .always⟩], Outcome.y5⟩
def g75_1_d : FRule Features Outcome := c75_1_d
/-- čl. 75 st. 1 tač. e, its own conditions: "ванредни професор на период од шест година с могућношћу поновног избора" -/
def c75_1_e : FRule Features Outcome :=
  ⟨"čl. 75 st. 1 tač. e", [⟨fun f => decide (f.title = .van), .always⟩], Outcome.y6⟩
def g75_1_e : FRule Features Outcome := c75_1_e
/-- čl. 75 st. 1 tač. f, its own conditions: "редовни професор трајно" -/
def c75_1_f : FRule Features Outcome :=
  ⟨"čl. 75 st. 1 tač. f", [⟨fun f => decide (f.title = .red), .always⟩], Outcome.perm⟩
def g75_1_f : FRule Features Outcome := c75_1_f
/-- čl. 75 st. 3 tač. a, its own conditions: "асистент на период од четири године без могућности реизбора" -/
def c75_3_a : FRule Features Outcome :=
  ⟨"čl. 75 st. 3 tač. a", [⟨fun f => decide (f.title = .asV), .always⟩], Outcome.y4⟩
def g75_3_a : FRule Features Outcome := c75_3_a
/-- čl. 75 st. 3 tač. b, its own conditions: "предавач високе школе на период од пет година с могућношћу поновног избора" -/
def c75_3_b : FRule Features Outcome :=
  ⟨"čl. 75 st. 3 tač. b", [⟨fun f => decide (f.title = .pre), .always⟩], Outcome.y5⟩
def g75_3_b : FRule Features Outcome := c75_3_b
/-- čl. 75 st. 3 tač. c, its own conditions: "професор високе школе трајно" -/
def c75_3_c : FRule Features Outcome :=
  ⟨"čl. 75 st. 3 tač. c", [⟨fun f => decide (f.title = .prv), .always⟩], Outcome.perm⟩
def g75_3_c : FRule Features Outcome := c75_3_c
/-- čl. 75 st. 5, its own conditions: "Ако није стекао услове за избор у више звање, асистенту ће се, на његов захтјев, период на који је изабран продужити за двије године." | "Ако није стекао услове за избор у више звање, асистенту ће се, на његов захтјев, период на који је изабран продужити за двије године." -/
def c75_5 : FRule Features Outcome :=
  ⟨"čl. 75 st. 5", [⟨fun f => decide (f.title = .asU) && decide (f.extended = true), .always⟩, ⟨fun f => decide (f.title = .asV) && decide (f.extended = true), .always⟩], Outcome.plus2⟩
def g75_5 : FRule Features Outcome := c75_5
/-- čl. 75 st. 6, its own conditions: "Ако није стекао услове за избор у више звање, вишем асистенту ће се, на његов захтјев, период на који је изабран продужити за пет година." -/
def c75_6 : FRule Features Outcome :=
  ⟨"čl. 75 st. 6", [⟨fun f => decide (f.title = .vas) && decide (f.extended = true), .always⟩], Outcome.plus5⟩
def g75_6 : FRule Features Outcome := c75_6

def rules : List (FRule Features Outcome) :=
  [g75_1_a, g75_1_b, g75_1_c, g75_1_d, g75_1_e, g75_1_f, g75_3_a, g75_3_b, g75_3_c, g75_5, g75_6]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every title of čl. 74. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 75 st. 1 tač. a", "čl. 75 st. 5"),
      ([], "čl. 75 st. 5", "čl. 75 st. 1 tač. a")] := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 75 st. 1 tač. b", "čl. 75 st. 6"),
      ([], "čl. 75 st. 6", "čl. 75 st. 1 tač. b")] := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 75 st. 3 tač. a", "čl. 75 st. 5"),
      ([], "čl. 75 st. 5", "čl. 75 st. 3 tač. a")] := by decide

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: no two rules give different outcomes for any value. -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) = .none := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: no two rules give different outcomes for any value. -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) = .none := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text, a6: every value of the domain has an outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .none := by decide

/-- Text, a7: every value of the domain has an outcome. -/
theorem text_gaps_7 : checkGaps (Text.schedule.at a7) Text.domain = .none := by decide

/-- Text, a8: every value of the domain has an outcome. -/
theorem text_gaps_8 : checkGaps (Text.schedule.at a8) Text.domain = .none := by decide

/-- Text, a9: every value of the domain has an outcome. -/
theorem text_gaps_9 : checkGaps (Text.schedule.at a9) Text.domain = .none := by decide

/-- Text, a10: every value of the domain has an outcome. -/
theorem text_gaps_10 : checkGaps (Text.schedule.at a10) Text.domain = .none := by decide

/-- Text, a11: every value of the domain has an outcome. -/
theorem text_gaps_11 : checkGaps (Text.schedule.at a11) Text.domain = .none := by decide

/-- Text, a12: every value of the domain has an outcome. -/
theorem text_gaps_12 : checkGaps (Text.schedule.at a12) Text.domain = .none := by decide

/-- Text, a13: every value of the domain has an outcome. -/
theorem text_gaps_13 : checkGaps (Text.schedule.at a13) Text.domain = .none := by decide

/-- Text, a14: every value of the domain has an outcome. -/
theorem text_gaps_14 : checkGaps (Text.schedule.at a14) Text.domain = .none := by decide

/-- Text, a15: every value of the domain has an outcome. -/
theorem text_gaps_15 : checkGaps (Text.schedule.at a15) Text.domain = .none := by decide

/-- Text, a16: every value of the domain has an outcome. -/
theorem text_gaps_16 : checkGaps (Text.schedule.at a16) Text.domain = .none := by decide

/-- Text, a17: every value of the domain has an outcome. -/
theorem text_gaps_17 : checkGaps (Text.schedule.at a17) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c75_1_a : Text.g75_1_a.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g75_1_a.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c75_1_b : Text.g75_1_b.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g75_1_b.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c75_1_c : Text.g75_1_c.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g75_1_c.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c75_1_d : Text.g75_1_d.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g75_1_d.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c75_1_e : Text.g75_1_e.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g75_1_e.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c75_1_f : Text.g75_1_f.Holds a10 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g75_1_f.cond a10) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c75_3_a : Text.g75_3_a.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g75_3_a.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c75_3_b : Text.g75_3_b.Holds a14 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g75_3_b.cond a14) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c75_3_c : Text.g75_3_c.Holds a16 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g75_3_c.cond a16) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c75_5 : Text.g75_5.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g75_5.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c75_6 : Text.g75_6.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g75_6.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A member of the academic staff elected to a title, and whether the conditions for a higher title are not met and an extension was asked for. -/
structure Election where
  /-- zvanje -/
  title : Title
  /-- an extension asked for without the conditions for a higher title -/
  extended : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Election`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Election where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.asU, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Election`. -/
def feat (s : Election) : Features := ⟨s.title, s.extended⟩

/-- čl. 75 st. 1 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c75_1_a : Norm Election Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 75 st. 1 tač. a") Text.c75_1_a []

/-- čl. 75 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c75_5 : Norm Election Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 75 st. 5") Text.c75_5 []

/-- čl. 75 st. 1 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c75_1_b : Norm Election Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 75 st. 1 tač. b") Text.c75_1_b []

/-- čl. 75 st. 6, a duty with no exception written elsewhere. -/
abbrev n_c75_6 : Norm Election Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 75 st. 6") Text.c75_6 []

/-- čl. 75 st. 3 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c75_3_a : Norm Election Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 75 st. 3 tač. a") Text.c75_3_a []

theorem collide_c75_1_a_c75_5 : Collide n_c75_1_a n_c75_5 ⟨.asU, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 75 st. 1 tač. a only, one under čl. 75 st. 5 only): no
priority rule settles the collision. -/
theorem genuine_c75_1_a_c75_5 : GenuineConflictAt n_c75_1_a n_c75_5 ⟨.asU, true⟩ :=
  ⟨collide_c75_1_a_c75_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.asU, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.asV, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c75_1_b_c75_6 : Collide n_c75_1_b n_c75_6 ⟨.vas, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 75 st. 6 is strictly narrower than čl. 75 st. 1 tač. b for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c75_1_b_c75_6 : Settled n_c75_6 n_c75_1_b :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.vas, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c75_1_b_c75_6 : ¬ GenuineConflict n_c75_1_b n_c75_6 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c75_1_b_c75_6)

theorem collide_c75_3_a_c75_5 : Collide n_c75_3_a n_c75_5 ⟨.asV, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 75 st. 3 tač. a only, one under čl. 75 st. 5 only): no
priority rule settles the collision. -/
theorem genuine_c75_3_a_c75_5 : GenuineConflictAt n_c75_3_a n_c75_5 ⟨.asV, true⟩ :=
  ⟨collide_c75_3_a_c75_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.asV, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.asU, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BpkZvo75
