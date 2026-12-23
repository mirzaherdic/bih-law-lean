import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.SbkPoc14

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/sbk-poc-14.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

SBK rulebook on assessing teachers čl. 14: the descriptive grade of a teacher or professional associate, by points.

* act: Pravilnik o ocjenjivanju, napredovanju i stjecanju statusa učitelja, nastavnika, profesora i stručnih saradnika u osnovnim i srednjim školama u Srednjobosanskom kantonu, Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25; jurisdiction `canton-srednjobosanski`, rank `bylaw`;
  version: 7/21 with 4/22, 6/23 and 2/25 applied (Bosnian edition).
* situation: The points a teacher or professional associate has under čl. 11 or 12, in whole points from 0 to 30.
* measures: bodovi (bod; čl. 14 tač. a: "ako ima 26 do 30 bodova").
* gap domain: every number of points the six elements of čl. 11 or 12 can give, each valued 0 to 5 (čl. 11 st. 2: "vrednuje se od 0 do 5").
* reading: Whole points: every band ends one point below the next, which leaves nothing between them only if points are whole. The articles do not mention half points; the forms, which are not in articles.jsonl, round each element's mean (meta.json).
* reading: '26 do 30 bodova' includes both numbers.
* reading: The highest total, 30, is six elements (čl. 11 st. 1 a–f, čl. 12 st. 1 a–f) of at most 5 points each. Obrazac 1 – SS prints 0 to 6 for five of them, against čl. 12 st. 2 as amended by 4/22; the domain follows the article.
* not modelled (unsupported): čl. 12 st. 2, "vrednuje se od 0 do 5": the points of one element, not the total; the domain rests on it.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.SbkPoc14

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o ocjenjivanju, napredovanju i stjecanju statusa učitelja, nastavnika, profesora i stručnih saradnika u osnovnim i srednjim školama u Srednjobosanskom kantonu (Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := "Pravilnik o ocjenjivanju, napredovanju i stjecanju statusa učitelja, nastavnika, profesora i stručnih saradnika u osnovnim i srednjim školama u Srednjobosanskom kantonu",
    gazette := "Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the descriptive grade. -/
inductive Outcome where
  /-- izvrstan -/
  | izvrstan
  /-- vrlo uspješan -/
  | vrloUspjesan
  /-- uspješan -/
  | uspjesan
  /-- zadovoljava -/
  | zadovoljava
  /-- ne zadovoljava -/
  | neZadovoljava
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "bodovi", unit := "bod" }]

/-- čl. 14 tač. a, its own conditions: "a) izvrstan (ako ima 26 do 30 bodova);" -/
def c14_a : FRule Features Outcome :=
  ⟨"čl. 14 tač. a", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 26 "bod")) (.atom (.cmp 0 .le 30 "bod")))⟩], Outcome.izvrstan⟩
def g14_a : FRule Features Outcome := c14_a
/-- čl. 14 tač. b, its own conditions: "b) vrlo uspješan (ako ima 21 bod do 25 bodova);" -/
def c14_b : FRule Features Outcome :=
  ⟨"čl. 14 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 21 "bod")) (.atom (.cmp 0 .le 25 "bod")))⟩], Outcome.vrloUspjesan⟩
def g14_b : FRule Features Outcome := c14_b
/-- čl. 14 tač. c, its own conditions: "c) uspješan (ako ima 16 do 20 bodova);" -/
def c14_c : FRule Features Outcome :=
  ⟨"čl. 14 tač. c", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 16 "bod")) (.atom (.cmp 0 .le 20 "bod")))⟩], Outcome.uspjesan⟩
def g14_c : FRule Features Outcome := c14_c
/-- čl. 14 tač. d, its own conditions: "d) zadovoljava (ako ima 12 do 15 bodova);" -/
def c14_d : FRule Features Outcome :=
  ⟨"čl. 14 tač. d", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 12 "bod")) (.atom (.cmp 0 .le 15 "bod")))⟩], Outcome.zadovoljava⟩
def g14_d : FRule Features Outcome := c14_d
/-- čl. 14 tač. e, its own conditions: "e) ne zadovoljava (ako ima 0 do 11 bodova)." -/
def c14_e : FRule Features Outcome :=
  ⟨"čl. 14 tač. e", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 0 "bod")) (.atom (.cmp 0 .le 11 "bod")))⟩], Outcome.neZadovoljava⟩
def g14_e : FRule Features Outcome := c14_e

def rules : List (FRule Features Outcome) :=
  [g14_a, g14_b, g14_c, g14_d, g14_e]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every number of points the six elements of čl. 11 or 12 can give, each valued 0 to 5. -/
def domain : Condition := (.atom (.cmp 0 .le 30 "bod"))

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

theorem text_reach_c14_a : Text.g14_a.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_a.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_b : Text.g14_b.Holds a0 (Logic.vecFun [21]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_b.cond a0) = .found [[21]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_c : Text.g14_c.Holds a0 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_c.cond a0) = .found [[16]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_d : Text.g14_d.Holds a0 (Logic.vecFun [12]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_d.cond a0) = .found [[12]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_e : Text.g14_e.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_e.cond a0) = .found [[0], [0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.SbkPoc14
