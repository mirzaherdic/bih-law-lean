import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoZvo82

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-zvo-82.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Zakon o visokom obrazovanju čl. 82: the grade a student gets, by points.

* act: Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26; jurisdiction `brcko`, rank `law`;
  version: 21/24 consolidated with 4/26 applied (čl. 82 unchanged by 4/26).
* situation: A student's result in an exam, in whole points from 0 to 100.
* measures: bodovi (bod; čl. 82 tač. a: "nosi 95-100 bodova").
* gap domain: every result up to the highest number of points of the scale (čl. 82: "vrednuje se i ocjenjuje sistemom uporedivim sa ECTS sistemom kako slijedi:").
* reading: Whole points: every band ends one point below the next, which leaves nothing between them only if points are whole. The act does not say whether half points may be given; with them 64,5 would fall between two bands. That depends on the scale the institution uses and is not searched.
* reading: A band printed 'nosi 85-94 boda' includes both numbers.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoZvo82

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the grade. -/
inductive Outcome where
  /-- 10 ili A -/
  | g10
  /-- 9 ili B -/
  | g9
  /-- 8 ili C -/
  | g8
  /-- 7 ili D -/
  | g7
  /-- 6 ili E -/
  | g6
  /-- 5 ili F, FX -/
  | g5
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "bodovi", unit := "bod" }]

/-- čl. 82 tač. a, its own conditions: "a) 10 ili A, izuzetan uspjeh bez grešaka ili s neznatnim greškama, nosi 95-100 bodova;" -/
def c82_a : FRule Features Outcome :=
  ⟨"čl. 82 tač. a", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 95 "bod")) (.atom (.cmp 0 .le 100 "bod")))⟩], Outcome.g10⟩
def g82_a : FRule Features Outcome := c82_a
/-- čl. 82 tač. b, its own conditions: "b) 9 ili B, iznad prosjeka, s ponekom greškom, nosi 85-94 boda;" -/
def c82_b : FRule Features Outcome :=
  ⟨"čl. 82 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 85 "bod")) (.atom (.cmp 0 .le 94 "bod")))⟩], Outcome.g9⟩
def g82_b : FRule Features Outcome := c82_b
/-- čl. 82 tač. c, its own conditions: "c) 8 ili C, prosječan, s primjetnim greškama, nosi 75-84 boda;" -/
def c82_c : FRule Features Outcome :=
  ⟨"čl. 82 tač. c", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 75 "bod")) (.atom (.cmp 0 .le 84 "bod")))⟩], Outcome.g8⟩
def g82_c : FRule Features Outcome := c82_c
/-- čl. 82 tač. d, its own conditions: "d) 7 ili D, općenito dobar, ali sa značajnijim nedostacima, nosi 65-74 boda;" -/
def c82_d : FRule Features Outcome :=
  ⟨"čl. 82 tač. d", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 65 "bod")) (.atom (.cmp 0 .le 74 "bod")))⟩], Outcome.g7⟩
def g82_d : FRule Features Outcome := c82_d
/-- čl. 82 tač. e, its own conditions: "e) 6 ili E, zadovoljava minimalne kriterije, nosi 55-64 boda;" -/
def c82_e : FRule Features Outcome :=
  ⟨"čl. 82 tač. e", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 55 "bod")) (.atom (.cmp 0 .le 64 "bod")))⟩], Outcome.g6⟩
def g82_e : FRule Features Outcome := c82_e
/-- čl. 82 tač. f, its own conditions: "f) 5 ili F, FX, ne zadovoljava minimalne kriterije, manje od 55 bodova." -/
def c82_f : FRule Features Outcome :=
  ⟨"čl. 82 tač. f", [⟨fun _ => true, (.atom (.cmp 0 .lt 55 "bod"))⟩], Outcome.g5⟩
def g82_f : FRule Features Outcome := c82_f

def rules : List (FRule Features Outcome) :=
  [g82_a, g82_b, g82_c, g82_d, g82_e, g82_f]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every result up to the highest number of points of the scale. -/
def domain : Condition := (.atom (.cmp 0 .le 100 "bod"))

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

theorem text_reach_c82_a : Text.g82_a.Holds a0 (Logic.vecFun [95]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g82_a.cond a0) = .found [[95]] by decide)
    (List.Mem.head _)

theorem text_reach_c82_b : Text.g82_b.Holds a0 (Logic.vecFun [85]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g82_b.cond a0) = .found [[85]] by decide)
    (List.Mem.head _)

theorem text_reach_c82_c : Text.g82_c.Holds a0 (Logic.vecFun [75]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g82_c.cond a0) = .found [[75]] by decide)
    (List.Mem.head _)

theorem text_reach_c82_d : Text.g82_d.Holds a0 (Logic.vecFun [65]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g82_d.cond a0) = .found [[65]] by decide)
    (List.Mem.head _)

theorem text_reach_c82_e : Text.g82_e.Holds a0 (Logic.vecFun [55]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g82_e.cond a0) = .found [[55]] by decide)
    (List.Mem.head _)

theorem text_reach_c82_f : Text.g82_f.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g82_f.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BrckoZvo82
