import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPz249

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-pz-249.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Porodični zakon čl. 249 and 376: interim maintenance ordered ex officio or only on a proposal, by who claims it.

* act: Porodični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH); jurisdiction `fbih`, rank `law`;
  version: 35/05 with 31/14 and the judgment U-22/16 (32/19) applied here; the correction 41/05 was not read.
* situation: A claim for maintenance in which an interim measure is considered, by whether the claimant is a minor child, an adult child under continued parental care (čl. 158), or an adult child unable to work without means (čl. 216 st. 2).
* measures: .
* feature `minor` (yes/no): the claimant is a minor child (čl. 249 st. 1: "maloljetnog djeteta").
* feature `care` (yes/no): an adult child over whom the parents exercise parental care (čl. 249 st. 1: "punoljetnog djeteta nad kojim roditelji ostvaruju roditeljsko staranje").
* feature `unable` (yes/no): an adult child of čl. 216 st. 2 (unable to work, without sufficient means) (čl. 376 st. 1: "punoljetnog djeteta iz stava 2. član 216. ovog Zakona").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* gap domain: every proceeding for maintenance (čl. 249 st. 2: "U ostalim parnicama za izdržavanje sud će odrediti privremene mjere radi davanja izdržavanja samo na prijedlog osobe koja traži izdržavanje.").
* reading: 'Privremene mjere radi davanja izdržavanja' (čl. 249) and 'privremene mjere osiguranja radi izdržavanja' (čl. 376) are read as the same measure: čl. 373 st. 1 and 2 know one interim measure for maintenance.
* reading: A person who is both a minor and an adult child does not exist; the assignments with both flags add nothing, because every rule treats a minor alike.
* not modelled (unsupported): čl. 276 st. 1, "sud može, po službenoj dužnosti, rješenjem odrediti privremene mjere radi davanja izdržavanja maloljetnoj djeci": only minors in marital and parentage disputes, where čl. 249 st. 1 and 376 st. 1 say the same.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPz249

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Porodični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the claimant is a minor child (čl. 249 st. 1: "maloljetnog djeteta") -/
  minor : Bool
  /-- an adult child over whom the parents exercise parental care (čl. 249 st. 1: "punoljetnog djeteta nad kojim roditelji ostvaruju roditeljsko staranje") -/
  care : Bool
  /-- an adult child of čl. 216 st. 2 (unable to work, without sufficient means) (čl. 376 st. 1: "punoljetnog djeteta iz stava 2. član 216. ovog Zakona") -/
  unable : Bool
  deriving DecidableEq, Repr

/-- minor = false, care = false, unable = false -/
def a0 : Features := ⟨false, false, false⟩
/-- minor = false, care = false, unable = true -/
def a1 : Features := ⟨false, false, true⟩
/-- minor = false, care = true, unable = false -/
def a2 : Features := ⟨false, true, false⟩
/-- minor = false, care = true, unable = true -/
def a3 : Features := ⟨false, true, true⟩
/-- minor = true, care = false, unable = false -/
def a4 : Features := ⟨true, false, false⟩
/-- minor = true, care = false, unable = true -/
def a5 : Features := ⟨true, false, true⟩
/-- minor = true, care = true, unable = false -/
def a6 : Features := ⟨true, true, false⟩
/-- minor = true, care = true, unable = true -/
def a7 : Features := ⟨true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- on whose initiative the court orders the measure. -/
inductive Outcome where
  /-- po službenoj dužnosti -/
  | exOfficio
  /-- samo na prijedlog -/
  | onProposal
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 249 st. 1, its own conditions: "U postupku za izdržavanje maloljetnog djeteta ili punoljetnog djeteta nad kojim roditelji ostvaruju roditeljsko staranje, sud može po službenoj dužnosti odrediti privremene mjere radi davanja izdržavanja." | "U postupku za izdržavanje maloljetnog djeteta ili punoljetnog djeteta nad kojim roditelji ostvaruju roditeljsko staranje, sud može po službenoj dužnosti odrediti privremene mjere radi davanja izdržavanja." -/
def c249_1 : FRule Features Outcome :=
  ⟨"čl. 249 st. 1", [⟨fun f => decide (f.minor = true), .always⟩, ⟨fun f => decide (f.care = true), .always⟩], Outcome.exOfficio⟩
def g249_1 : FRule Features Outcome := c249_1
/-- čl. 249 st. 2, its own conditions: "U ostalim parnicama za izdržavanje sud će odrediti privremene mjere radi davanja izdržavanja samo na prijedlog osobe koja traži izdržavanje." -/
def c249_2 : FRule Features Outcome :=
  ⟨"čl. 249 st. 2", [⟨fun f => decide (f.minor = false) && decide (f.care = false), .always⟩], Outcome.onProposal⟩
def g249_2 : FRule Features Outcome := c249_2
/-- čl. 376 st. 1, its own conditions: "Privremene mjere osiguranja radi izdržavanja maloljetnog djeteta ili punoljetnog djeteta iz stava 2. član 216. ovog Zakona sud će, ako za to postoji potreba, odrediti i provesti po službenoj dužnosti." | "Privremene mjere osiguranja radi izdržavanja maloljetnog djeteta ili punoljetnog djeteta iz stava 2. član 216. ovog Zakona sud će, ako za to postoji potreba, odrediti i provesti po službenoj dužnosti." -/
def c376_1 : FRule Features Outcome :=
  ⟨"čl. 376 st. 1", [⟨fun f => decide (f.minor = true), .always⟩, ⟨fun f => decide (f.unable = true), .always⟩], Outcome.exOfficio⟩
def g376_1 : FRule Features Outcome := c376_1
/-- čl. 376 st. 2, its own conditions: "U drugim slučajevima mjere osiguranja radi izdržavanja sud može odrediti samo na prijedlog povjerioca izdržavanja." -/
def c376_2 : FRule Features Outcome :=
  ⟨"čl. 376 st. 2", [⟨fun f => decide (f.minor = false) && decide (f.unable = false), .always⟩], Outcome.onProposal⟩
def g376_2 : FRule Features Outcome := c376_2

def rules : List (FRule Features Outcome) :=
  [g249_1, g249_2, g376_1, g376_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every proceeding for maintenance. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 249 st. 2", "čl. 376 st. 1"),
      ([], "čl. 376 st. 1", "čl. 249 st. 2")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 249 st. 1", "čl. 376 st. 2"),
      ([], "čl. 376 st. 2", "čl. 249 st. 1")] := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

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

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c249_1 : Text.g249_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g249_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c249_2 : Text.g249_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g249_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c376_1 : Text.g376_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g376_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c376_2 : Text.g376_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g376_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A claim for maintenance in which an interim measure is considered, by whether the claimant is a minor child, an adult child under continued parental care (čl. 158), or an adult child unable to work without means (čl. 216 st. 2). -/
structure InterimMaintenance where
  /-- the claimant is a minor child -/
  minor : Bool
  /-- an adult child over whom the parents exercise parental care -/
  care : Bool
  /-- an adult child of čl. 216 st. 2 (unable to work, without sufficient means) -/
  unable : Bool
  deriving DecidableEq, Repr

/-- The measures of a `InterimMaintenance`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading InterimMaintenance where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `InterimMaintenance`. -/
def feat (s : InterimMaintenance) : Features := ⟨s.minor, s.care, s.unable⟩

/-- čl. 249 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c249_2 : Norm InterimMaintenance Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 249 st. 2") Text.c249_2 []

/-- čl. 376 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c376_1 : Norm InterimMaintenance Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 376 st. 1") Text.c376_1 []

/-- čl. 249 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c249_1 : Norm InterimMaintenance Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 249 st. 1") Text.c249_1 []

/-- čl. 376 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c376_2 : Norm InterimMaintenance Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 376 st. 2") Text.c376_2 []

theorem collide_c249_2_c376_1 : Collide n_c249_2 n_c376_1 ⟨false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 249 st. 2 only, one under čl. 376 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c249_2_c376_1 : GenuineConflictAt n_c249_2 n_c376_1 ⟨false, false, true⟩ :=
  ⟨collide_c249_2_c376_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c249_1_c376_2 : Collide n_c249_1 n_c376_2 ⟨false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 249 st. 1 only, one under čl. 376 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c249_1_c376_2 : GenuineConflictAt n_c249_1 n_c376_2 ⟨false, true, false⟩ :=
  ⟨collide_c249_1_c376_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, true⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihPz249
