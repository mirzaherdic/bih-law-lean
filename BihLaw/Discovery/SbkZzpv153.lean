import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.SbkZzpv153

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/sbk-zzpv-153.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

SBK Zakon o zaštiti od požara i vatrogastvu čl. 153 st. 1 and čl. 148 st. 1 tač. g: which inspectors supervise fire protection in a protected area of heritage.

* act: Zakon o zaštiti od požara i vatrogastvu Srednjobosanskog kantona, Službene novine Srednjobosanskog kantona 15/12; jurisdiction `canton-srednjobosanski`, rank `law`;
  version: 15/12 as published; no amendment found (corpus/).
* situation: A place where fire protection measures are supervised: by whether it lies in a protected area of natural or cultural heritage and whether it belongs to an institution entrusted with managing such an area.
* measures: .
* feature `inArea` (yes/no): the place lies in a protected area of natural or cultural heritage (čl. 153 st. 1: "u zaštićenim područjima prirodnoga i kulturno-historijskoga naslijeđa").
* feature `managed` (yes/no): the place is held by an institution entrusted with managing such an area (čl. 148 st. 1 tač. g: "kojima je povjereno na upravljanje područje prirodnoga i kulturno-historijskoga naslijeđa").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the act names no class of places that both rules share out: a place outside protected areas and held by nobody who manages one is inspected under the other items of čl. 148.
* reading: Each supervision is read as given to one inspectorate; if both may be competent there is no collision (BIH-3084, doubt 2).
* reading: The supervision 'u pravnim licima' that manage an area is read as taking in both the area they manage and their other premises; čl. 153 st. 1 also takes in areas nobody manages. So neither rule is the narrower one.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.SbkZzpv153

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o zaštiti od požara i vatrogastvu Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 15/12). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o zaštiti od požara i vatrogastvu Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 15/12", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the place lies in a protected area of natural or cultural heritage (čl. 153 st. 1: "u zaštićenim područjima prirodnoga i kulturno-historijskoga naslijeđa") -/
  inArea : Bool
  /-- the place is held by an institution entrusted with managing such an area (čl. 148 st. 1 tač. g: "kojima je povjereno na upravljanje područje prirodnoga i kulturno-historijskoga naslijeđa") -/
  managed : Bool
  deriving DecidableEq, Repr

/-- inArea = false, managed = false -/
def a0 : Features := ⟨false, false⟩
/-- inArea = false, managed = true -/
def a1 : Features := ⟨false, true⟩
/-- inArea = true, managed = false -/
def a2 : Features := ⟨true, false⟩
/-- inArea = true, managed = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the inspectors who supervise the fire protection measures. -/
inductive Outcome where
  /-- inspektori iz te oblasti -/
  | heritage
  /-- Kantonalno Ministarstvo unutrašnjih poslova -/
  | interior
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 153 st. 1, its own conditions: "u zaštićenim područjima prirodnoga i kulturno-historijskoga naslijeđa nadzor obavljaju inspektori iz te oblasti" -/
def c153_1 : FRule Features Outcome :=
  ⟨"čl. 153 st. 1", [⟨fun f => decide (f.inArea = true), .always⟩], Outcome.heritage⟩
def g153_1 : FRule Features Outcome := c153_1
/-- čl. 148 st. 1 tač. g, its own conditions: "u pravnim licima i organima uprave i drugim institucijama kojima je povjereno na upravljanje područje prirodnoga i kulturno-historijskoga naslijeđa značajnog za Kanton i općinu" -/
def c148_1_g : FRule Features Outcome :=
  ⟨"čl. 148 st. 1 tač. g", [⟨fun f => decide (f.managed = true), .always⟩], Outcome.interior⟩
def g148_1_g : FRule Features Outcome := c148_1_g

def rules : List (FRule Features Outcome) :=
  [g153_1, g148_1_g]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 153 st. 1", "čl. 148 st. 1 tač. g"),
      ([], "čl. 148 st. 1 tač. g", "čl. 153 st. 1")] := by decide

theorem text_reach_c153_1 : Text.g153_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g153_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c148_1_g : Text.g148_1_g.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g148_1_g.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A place where fire protection measures are supervised: by whether it lies in a protected area of natural or cultural heritage and whether it belongs to an institution entrusted with managing such an area. -/
structure HeritagePlace where
  /-- the place lies in a protected area of natural or cultural heritage -/
  inArea : Bool
  /-- the place is held by an institution entrusted with managing such an area -/
  managed : Bool
  deriving DecidableEq, Repr

/-- The measures of a `HeritagePlace`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading HeritagePlace where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `HeritagePlace`. -/
def feat (s : HeritagePlace) : Features := ⟨s.inArea, s.managed⟩

/-- čl. 153 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c153_1 : Norm HeritagePlace Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 153 st. 1") Text.c153_1 []

/-- čl. 148 st. 1 tač. g, a duty with no exception written elsewhere. -/
abbrev n_c148_1_g : Norm HeritagePlace Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 148 st. 1 tač. g") Text.c148_1_g []

theorem collide_c153_1_c148_1_g : Collide n_c153_1 n_c148_1_g ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 153 st. 1 only, one under čl. 148 st. 1 tač. g only): no
priority rule settles the collision. -/
theorem genuine_c153_1_c148_1_g : GenuineConflictAt n_c153_1 n_c148_1_g ⟨true, true⟩ :=
  ⟨collide_c153_1_c148_1_g, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.SbkZzpv153
