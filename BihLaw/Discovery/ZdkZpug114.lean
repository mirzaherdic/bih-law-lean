import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZdkZpug114

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zdk-zpug-114.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ZDK Zakon o prostornom uređenju i građenju čl. 114 st. 1 tač. c with st. 2 and čl. 114 st. 8 tač. b and c: whether a fence or retaining wall toward neighbours needs an urban planning consent, by whether it is one of the auxiliary works of st. 1 tač. c (height above 1,0 m up to 3,0 m, on a family house's permitted parcel), whether its height is up to 1,6 m, whether it is the yard of a permitted family residential building and whether the parcel is privately owned.

* act: Zakon o prostornom uređenju i građenju, Službene novine Zeničko-dobojskog kantona 17/23, 12/26; jurisdiction `canton-zenicko-dobojski`, rank `law`;
  version: the corpus text of 17/23 with the Zakon o dopuni 12/26 applied (not an official consolidated text; 12/26 changed only čl. 9, so čl. 114 and čl. 127 are 17/23 text).
* situation: A fence or retaining wall toward the neighbours (ograda, potporni zid prema susjedima) to be built at a family house, by whether it is one of the auxiliary works of čl. 114 st. 1 tač. c (a fence or retaining wall of a height above 1,0 m up to 3,0 m from the ground, on a parcel with a building permit or an urban planning consent valid as one, for the regular use of the family house), whether its height is up to 1,6 m from the ground, whether it is part of the yard of a family residential building for which a building permit was issued (čl. 114 st. 8 tač. b) and whether the parcel is privately owned (čl. 114 st. 8 tač. c).
* measures: .
* feature `pomocna` (yes/no): ograda ili potporni zid prema susjedima iz čl. 114 st. 1 tač. c (visine iznad 1,0 m do 3,0 m) (čl. 114 st. 1 tač. c: "ograda i potpornih zidova prema susjedima visine iznad 1,0 m do 3,0 m od nivoa tla").
* feature `do16` (yes/no): visina do 1,6 m od nivoa tla (čl. 114 st. 8 tač. c: "ograda prema susjedima visine do 1,6 m od nivoa tla").
* feature `okucnica` (yes/no): okućnica porodičnog stambenog objekta za koji je izdato odobrenje za građenje (čl. 114 st. 8 tač. b: "uređenje okućnice porodičnog stambenog objekta za koji je izdato odobrenje za građenje").
* feature `privatno` (yes/no): parcela u privatnom vlasništvu (čl. 114 st. 8 tač. c: "na parcelama koje se nalaze u privatnom vlasništvu").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* no gap search: čl. 114 lists works by kind; it names no domain of fences it undertakes to decide in full (fences outside st. 1 tač. c and st. 8 fall under the general rule of čl. 113 st. 2 and čl. 144 st. 1, outside), so a gap search would only list fences the general rule governs.
* reading: Every situation is a fence or retaining wall toward the neighbours at a family house, so that is the situation type. The height is not a measure: metres are not a unit the grid takes, and units are never converted. The two height bands enter as yes/no features with each paragraph's own words: 'visine iznad 1,0 m do 3,0 m od nivoa tla' (st. 1 tač. c, together with its other conditions: a parcel with a building permit or an urban planning consent valid as one, the regular use of the family house) and 'visine do 1,6 m od nivoa tla' (st. 8 tač. b and c). Both hold of one fence exactly when its height is above 1,0 m and up to 1,6 m; the grid treats the features as independent, and every assignment it reports with both true is such a fence.
* reading: St. 2 attaches its outcome to 'radove iz stava (1)', every item of st. 1, so to the fences and retaining walls of st. 1 tač. c: for them an urban planning consent is issued which is valid as the building permit. Read with čl. 113 st. 2 ('Investitor i izvođač može pristupiti građenju građevine na osnovu odobrenja za građenje, osim u slučajevima iz člana 114. ovog zakona, kada se građenje građevine može vršiti na osnovu izdate urbanističke saglasnosti koja važi kao odobrenje za građenje'), čl. 144 st. 1 ('Građenje građevine bez odobrenja za građenje nije dozvoljeno') and the offence of čl. 172 st. 1 tač. d ('pristupi građenju bez … urbanističke saglasnosti, (član 114. stav (2))'), such a fence may be built only on that consent.
* reading: St. 8 says that neither a building permit nor an urban planning consent nor a location information is needed for the works it lists ('Odobrenje za građenje, kao ni urbanistička saglasnost, odnosno lokacijska informacija nisu potrebni za sljedeće zahvate:'): tač. b names fences toward the neighbours and retaining walls up to 1,6 m in the yard of a family residential building with a building permit, tač. c fences toward the neighbours up to 1,6 m on privately owned parcels.
* reading: The outcomes exclude each other for one fence (Outcomes.exact): built only on a consent, or built without any act. Neither paragraph names the other as its exception; st. 8 begins with no 'izuzetno', and the bands overlap without either containing the other.
* not modelled (unsupported): čl. 114 st. 1 tač. c, "garaže za osobna vozila, spremišta, drvarnice i nadstrešnice bruto površine do 25 m2 i visine do 3m": other auxiliary buildings than fences and retaining walls (another subject); their bounds are m2 and m, not units the grid takes.
* not modelled (unsupported): čl. 114 st. 8 tač. b, "staza ili platoa, vrtnog bazena ili ribnjaka površine do 20 m2, vrtnog ognjišta površine do 3,0 m2 i visine do 3 m": other yard works than fences and retaining walls (another subject); no rule of st. 1 names them.
* not modelled (unsupported): čl. 144 st. 1, "Građenje građevine bez odobrenja za građenje nije dozvoljeno.": the general duty to build on a building permit, with čl. 114 as its exception (čl. 113 st. 2); its outcome is a building permit, not a value of this schedule.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZdkZpug114

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prostornom uređenju i građenju (Službene novine Zeničko-dobojskog kantona 17/23, 12/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- ograda ili potporni zid prema susjedima iz čl. 114 st. 1 tač. c (visine iznad 1,0 m do 3,0 m) (čl. 114 st. 1 tač. c: "ograda i potpornih zidova prema susjedima visine iznad 1,0 m do 3,0 m od nivoa tla") -/
  pomocna : Bool
  /-- visina do 1,6 m od nivoa tla (čl. 114 st. 8 tač. c: "ograda prema susjedima visine do 1,6 m od nivoa tla") -/
  do16 : Bool
  /-- okućnica porodičnog stambenog objekta za koji je izdato odobrenje za građenje (čl. 114 st. 8 tač. b: "uređenje okućnice porodičnog stambenog objekta za koji je izdato odobrenje za građenje") -/
  okucnica : Bool
  /-- parcela u privatnom vlasništvu (čl. 114 st. 8 tač. c: "na parcelama koje se nalaze u privatnom vlasništvu") -/
  privatno : Bool
  deriving DecidableEq, Repr

/-- pomocna = false, do16 = false, okucnica = false, privatno = false -/
def a0 : Features := ⟨false, false, false, false⟩
/-- pomocna = false, do16 = false, okucnica = false, privatno = true -/
def a1 : Features := ⟨false, false, false, true⟩
/-- pomocna = false, do16 = false, okucnica = true, privatno = false -/
def a2 : Features := ⟨false, false, true, false⟩
/-- pomocna = false, do16 = false, okucnica = true, privatno = true -/
def a3 : Features := ⟨false, false, true, true⟩
/-- pomocna = false, do16 = true, okucnica = false, privatno = false -/
def a4 : Features := ⟨false, true, false, false⟩
/-- pomocna = false, do16 = true, okucnica = false, privatno = true -/
def a5 : Features := ⟨false, true, false, true⟩
/-- pomocna = false, do16 = true, okucnica = true, privatno = false -/
def a6 : Features := ⟨false, true, true, false⟩
/-- pomocna = false, do16 = true, okucnica = true, privatno = true -/
def a7 : Features := ⟨false, true, true, true⟩
/-- pomocna = true, do16 = false, okucnica = false, privatno = false -/
def a8 : Features := ⟨true, false, false, false⟩
/-- pomocna = true, do16 = false, okucnica = false, privatno = true -/
def a9 : Features := ⟨true, false, false, true⟩
/-- pomocna = true, do16 = false, okucnica = true, privatno = false -/
def a10 : Features := ⟨true, false, true, false⟩
/-- pomocna = true, do16 = false, okucnica = true, privatno = true -/
def a11 : Features := ⟨true, false, true, true⟩
/-- pomocna = true, do16 = true, okucnica = false, privatno = false -/
def a12 : Features := ⟨true, true, false, false⟩
/-- pomocna = true, do16 = true, okucnica = false, privatno = true -/
def a13 : Features := ⟨true, true, false, true⟩
/-- pomocna = true, do16 = true, okucnica = true, privatno = false -/
def a14 : Features := ⟨true, true, true, false⟩
/-- pomocna = true, do16 = true, okucnica = true, privatno = true -/
def a15 : Features := ⟨true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- whether the fence may be built only on an urban planning consent (valid as a building permit), or without a building permit, an urban planning consent or a location information. -/
inductive Outcome where
  /-- izdaje se urbanistička saglasnost -/
  | saglasnost
  /-- nisu potrebni -/
  | nistaNePotrebno
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 114 st. 2, its own conditions: "Za radove iz stava (1) ovog člana izdaje se urbanistička saglasnost koja u ovim slučajevima važi kao odobrenje za građenje." -/
def c114_2 : FRule Features Outcome :=
  ⟨"čl. 114 st. 2", [⟨fun f => decide (f.pomocna = true), .always⟩], Outcome.saglasnost⟩
def g114_2 : FRule Features Outcome := c114_2
/-- čl. 114 st. 8 tač. b, its own conditions: "uređenje okućnice porodičnog stambenog objekta za koji je izdato odobrenje za građenje, što podrazumijeva građenje: ograda prema susjedima i potpornih zidova visine do 1,6 m od nivoa tla" -/
def c114_8_b : FRule Features Outcome :=
  ⟨"čl. 114 st. 8 tač. b", [⟨fun f => decide (f.okucnica = true) && decide (f.do16 = true), .always⟩], Outcome.nistaNePotrebno⟩
def g114_8_b : FRule Features Outcome := c114_8_b
/-- čl. 114 st. 8 tač. c, its own conditions: "ograda prema susjedima visine do 1,6 m od nivoa tla na parcelama koje se nalaze u privatnom vlasništvu" -/
def c114_8_c : FRule Features Outcome :=
  ⟨"čl. 114 st. 8 tač. c", [⟨fun f => decide (f.do16 = true) && decide (f.privatno = true), .always⟩], Outcome.nistaNePotrebno⟩
def g114_8_c : FRule Features Outcome := c114_8_c

def rules : List (FRule Features Outcome) :=
  [g114_2, g114_8_b, g114_8_c]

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
    .found [([], "čl. 114 st. 2", "čl. 114 st. 8 tač. c"),
      ([], "čl. 114 st. 8 tač. c", "čl. 114 st. 2")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 114 st. 2", "čl. 114 st. 8 tač. b"),
      ([], "čl. 114 st. 8 tač. b", "čl. 114 st. 2")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 114 st. 2", "čl. 114 st. 8 tač. b"),
      ([], "čl. 114 st. 2", "čl. 114 st. 8 tač. c"),
      ([], "čl. 114 st. 8 tač. b", "čl. 114 st. 2"),
      ([], "čl. 114 st. 8 tač. c", "čl. 114 st. 2")] := by decide

theorem text_reach_c114_2 : Text.g114_2.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g114_2.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c114_8_b : Text.g114_8_b.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g114_8_b.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c114_8_c : Text.g114_8_c.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g114_8_c.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A fence or retaining wall toward the neighbours (ograda, potporni zid prema susjedima) to be built at a family house, by whether it is one of the auxiliary works of čl. 114 st. 1 tač. c (a fence or retaining wall of a height above 1,0 m up to 3,0 m from the ground, on a parcel with a building permit or an urban planning consent valid as one, for the regular use of the family house), whether its height is up to 1,6 m from the ground, whether it is part of the yard of a family residential building for which a building permit was issued (čl. 114 st. 8 tač. b) and whether the parcel is privately owned (čl. 114 st. 8 tač. c). -/
structure NeighbourFence where
  /-- ograda ili potporni zid prema susjedima iz čl. 114 st. 1 tač. c (visine iznad 1,0 m do 3,0 m) -/
  pomocna : Bool
  /-- visina do 1,6 m od nivoa tla -/
  do16 : Bool
  /-- okućnica porodičnog stambenog objekta za koji je izdato odobrenje za građenje -/
  okucnica : Bool
  /-- parcela u privatnom vlasništvu -/
  privatno : Bool
  deriving DecidableEq, Repr

/-- The measures of a `NeighbourFence`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading NeighbourFence where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `NeighbourFence`. -/
def feat (s : NeighbourFence) : Features := ⟨s.pomocna, s.do16, s.okucnica, s.privatno⟩

/-- čl. 114 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c114_2 : Norm NeighbourFence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 114 st. 2") Text.c114_2 []

/-- čl. 114 st. 8 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c114_8_c : Norm NeighbourFence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 114 st. 8 tač. c") Text.c114_8_c []

/-- čl. 114 st. 8 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c114_8_b : Norm NeighbourFence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 114 st. 8 tač. b") Text.c114_8_b []

theorem collide_c114_2_c114_8_c : Collide n_c114_2 n_c114_8_c ⟨true, true, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 114 st. 2 only, one under čl. 114 st. 8 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c114_2_c114_8_c : GenuineConflictAt n_c114_2 n_c114_8_c ⟨true, true, false, true⟩ :=
  ⟨collide_c114_2_c114_8_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c114_2_c114_8_b : Collide n_c114_2 n_c114_8_b ⟨true, true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 114 st. 2 only, one under čl. 114 st. 8 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c114_2_c114_8_b : GenuineConflictAt n_c114_2 n_c114_8_b ⟨true, true, true, false⟩ :=
  ⟨collide_c114_2_c114_8_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.ZdkZpug114
