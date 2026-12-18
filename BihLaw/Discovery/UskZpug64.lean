import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskZpug64

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-zpug-64.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

USK Zakon o prostornom uređenju i građenju čl. 64 st. 3–4: which body receives the request for a location information for a building of significance for the Canton or with a considerable effect on its environment (tač. a, c), and for the part in one municipality of transport, communal or energy infrastructure over two or more municipalities (st. 4).

* act: Zakon o prostornom uređenju i građenju, Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26; jurisdiction `canton-unsko-sanski`, rank `law`;
  version: the corpus text of the official consolidated text 8/25 with 8/26 applied (čl. 64 is 8/25 text, unchanged by 8/26).
* situation: A request for a location information (lokacijska informacija, čl. 63) for one building or intervention in space in the Canton, by the yes/no features čl. 64 st. 3 and 4 name.
* measures: .
* feature `kanton` (yes/no): građevina ili zahvat od značaja za Kanton (čl. 64 st. 3 tač. a: "izgradnju građevina i vršenje drugih zahvata od značaja za Kanton").
* feature `opcine` (yes/no): građevina ili zahvat na područjima dvije ili više općina (čl. 64 st. 3 tač. b: "izgradnju građevina i vršenje drugih zahvata koji će se vršiti na područjima dvije ili više općina").
* feature `okolis` (yes/no): građevina ili zahvat koji može u znatnoj mjeri uticati na okoliš Kantona, a nije obuhvaćen federalnom Uredbom (čl. 64 st. 3 tač. c: "izgradnju građevina i vršenje drugih zahvata koji mogu u znatnoj mjeri uticati na okoliš Kantona, a koji nisu obuhvaćeni Uredbom").
* feature `infra` (yes/no): građevina saobraćajne, komunalne ili energetske infrastrukture (čl. 64 st. 4: "za građevine saobraćajne, komunalne i energetske infrastrukture").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* no gap search: čl. 64 st. 1 sends the request to the municipal authority 'odnosno Ministarstvu, zavisno od nivoa nadležnosti' and states no default of its own, so the act gives no express domain against which a case outside st. 3 and 4 would be a gap; the municipal authority's general competence for the other cases is a reading of st. 1, not a rule this schedule could quote.
* reading: No measure: the provisions sort requests by yes/no features only. Which buildings are of significance for the Canton or may affect its environment considerably (tač. a, c) the Government determines by a regulation (st. 6); the features take its answer as given.
* reading: st. 3 tač. a and c are one rule with two alternatives (the lead-in 'podnosi se Ministarstvu za:' is common to both); st. 4 is a rule of its own (it states where the request is filed) whose cases are the tač. b cases ('od odredbi stava (3) tačka b)': two or more municipalities) of transport, communal and energy infrastructure. St. 4 names tač. b as what it departs from, not tač. a or c; whether it also reaches a building that falls under tač. a or c as well is what the search asks.
* reading: The outcome is the body the request is filed with and that issues the location information (st. 5, st. 7); the two values exclude each other for one request (Outcomes.exact). St. 4 speaks of 'dio infrastrukture koji se odnosi na područje te općine': the situation is the request for that part, which keeps the features of the whole building.
* not modelled (unsupported): čl. 64 st. 3 tač. b, "izgradnju građevina i vršenje drugih zahvata koji će se vršiti na područjima dvije ili više općina": tač. b shares the paragraph and its lead-in with tač. a and c, and a schedule takes one rule per citation, so tač. b is not a rule here; its relation to st. 4 is the express exception 'Iznimno, od odredbi stava (3) tačka b) ovoga člana' and was read: for transport, communal and energy infrastructure over two or more municipalities st. 4 displaces tač. b, so the two never collide.
* not modelled (unsupported): čl. 64 st. 3 tač. c, "a koji nisu obuhvaćeni Uredbom o građevinama i zahvatima od značaja za Federaciju BiH": the buildings the federal Uredba covers get their location information from the Federal Ministry, outside this act; the feature 'okolis' is read for the other buildings only, as tač. c says.
* not modelled (unsupported): čl. 71 st. 4, "ako ista čini zasebnu funkcionalnu cjelinu": the same structure for the urban planning consent (čl. 71 st. 3 with čl. 64 st. 3, and the exception of st. 4 with the further condition of a separate functional unit) is not in this schedule: čl. 71 st. 3 names the cases only by reference ('definisane članom 64. stav (3)'), so its quote holds no feature words; it was read by hand against the result of this schedule.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskZpug64

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prostornom uređenju i građenju (Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- građevina ili zahvat od značaja za Kanton (čl. 64 st. 3 tač. a: "izgradnju građevina i vršenje drugih zahvata od značaja za Kanton") -/
  kanton : Bool
  /-- građevina ili zahvat na područjima dvije ili više općina (čl. 64 st. 3 tač. b: "izgradnju građevina i vršenje drugih zahvata koji će se vršiti na područjima dvije ili više općina") -/
  opcine : Bool
  /-- građevina ili zahvat koji može u znatnoj mjeri uticati na okoliš Kantona, a nije obuhvaćen federalnom Uredbom (čl. 64 st. 3 tač. c: "izgradnju građevina i vršenje drugih zahvata koji mogu u znatnoj mjeri uticati na okoliš Kantona, a koji nisu obuhvaćeni Uredbom") -/
  okolis : Bool
  /-- građevina saobraćajne, komunalne ili energetske infrastrukture (čl. 64 st. 4: "za građevine saobraćajne, komunalne i energetske infrastrukture") -/
  infra : Bool
  deriving DecidableEq, Repr

/-- kanton = false, opcine = false, okolis = false, infra = false -/
def a0 : Features := ⟨false, false, false, false⟩
/-- kanton = false, opcine = false, okolis = false, infra = true -/
def a1 : Features := ⟨false, false, false, true⟩
/-- kanton = false, opcine = false, okolis = true, infra = false -/
def a2 : Features := ⟨false, false, true, false⟩
/-- kanton = false, opcine = false, okolis = true, infra = true -/
def a3 : Features := ⟨false, false, true, true⟩
/-- kanton = false, opcine = true, okolis = false, infra = false -/
def a4 : Features := ⟨false, true, false, false⟩
/-- kanton = false, opcine = true, okolis = false, infra = true -/
def a5 : Features := ⟨false, true, false, true⟩
/-- kanton = false, opcine = true, okolis = true, infra = false -/
def a6 : Features := ⟨false, true, true, false⟩
/-- kanton = false, opcine = true, okolis = true, infra = true -/
def a7 : Features := ⟨false, true, true, true⟩
/-- kanton = true, opcine = false, okolis = false, infra = false -/
def a8 : Features := ⟨true, false, false, false⟩
/-- kanton = true, opcine = false, okolis = false, infra = true -/
def a9 : Features := ⟨true, false, false, true⟩
/-- kanton = true, opcine = false, okolis = true, infra = false -/
def a10 : Features := ⟨true, false, true, false⟩
/-- kanton = true, opcine = false, okolis = true, infra = true -/
def a11 : Features := ⟨true, false, true, true⟩
/-- kanton = true, opcine = true, okolis = false, infra = false -/
def a12 : Features := ⟨true, true, false, false⟩
/-- kanton = true, opcine = true, okolis = false, infra = true -/
def a13 : Features := ⟨true, true, false, true⟩
/-- kanton = true, opcine = true, okolis = true, infra = false -/
def a14 : Features := ⟨true, true, true, false⟩
/-- kanton = true, opcine = true, okolis = true, infra = true -/
def a15 : Features := ⟨true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- the body with which the request for the location information is filed (and which issues it). -/
inductive Outcome where
  /-- podnosi se Ministarstvu -/
  | ministarstvo
  /-- se podnosi općinskom organu uprave -/
  | opcina
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 64 st. 3, its own conditions: "Zahtjev za izdavanje lokacijske informacije podnosi se Ministarstvu za: a) izgradnju građevina i vršenje drugih zahvata od značaja za Kanton, b) izgradnju građevina i vršenje drugih zahvata koji će se vršiti na područjima dvije ili više općina, c) izgradnju građevina i vršenje drugih zahvata koji mogu u znatnoj mjeri uticati na okoliš Kantona" | "Zahtjev za izdavanje lokacijske informacije podnosi se Ministarstvu za: a) izgradnju građevina i vršenje drugih zahvata od značaja za Kanton, b) izgradnju građevina i vršenje drugih zahvata koji će se vršiti na područjima dvije ili više općina, c) izgradnju građevina i vršenje drugih zahvata koji mogu u znatnoj mjeri uticati na okoliš Kantona" -/
def c64_3 : FRule Features Outcome :=
  ⟨"čl. 64 st. 3", [⟨fun f => decide (f.kanton = true), .always⟩, ⟨fun f => decide (f.okolis = true), .always⟩], Outcome.ministarstvo⟩
def g64_3 : FRule Features Outcome := c64_3
/-- čl. 64 st. 4, its own conditions: "Iznimno, od odredbi stava (3) tačka b) ovoga člana za građevine saobraćajne, komunalne i energetske infrastrukture zahtjev za izdavanje lokacijske informacije se podnosi općinskom organu uprave nadležnom za poslove prostornog uređenja za dio infrastrukture koji se odnosi na područje te općine." -/
def c64_4 : FRule Features Outcome :=
  ⟨"čl. 64 st. 4", [⟨fun f => decide (f.opcine = true) && decide (f.infra = true), .always⟩], Outcome.opcina⟩
def g64_4 : FRule Features Outcome := c64_4

def rules : List (FRule Features Outcome) :=
  [g64_3, g64_4]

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

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 64 st. 3", "čl. 64 st. 4"),
      ([], "čl. 64 st. 4", "čl. 64 st. 3")] := by decide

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
    .found [([], "čl. 64 st. 3", "čl. 64 st. 4"),
      ([], "čl. 64 st. 4", "čl. 64 st. 3")] := by decide

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 64 st. 3", "čl. 64 st. 4"),
      ([], "čl. 64 st. 4", "čl. 64 st. 3")] := by decide

theorem text_reach_c64_3 : Text.g64_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g64_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c64_4 : Text.g64_4.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g64_4.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A request for a location information (lokacijska informacija, čl. 63) for one building or intervention in space in the Canton, by the yes/no features čl. 64 st. 3 and 4 name. -/
structure LocationRequest where
  /-- građevina ili zahvat od značaja za Kanton -/
  kanton : Bool
  /-- građevina ili zahvat na područjima dvije ili više općina -/
  opcine : Bool
  /-- građevina ili zahvat koji može u znatnoj mjeri uticati na okoliš Kantona, a nije obuhvaćen federalnom Uredbom -/
  okolis : Bool
  /-- građevina saobraćajne, komunalne ili energetske infrastrukture -/
  infra : Bool
  deriving DecidableEq, Repr

/-- The measures of a `LocationRequest`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading LocationRequest where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `LocationRequest`. -/
def feat (s : LocationRequest) : Features := ⟨s.kanton, s.opcine, s.okolis, s.infra⟩

/-- čl. 64 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c64_3 : Norm LocationRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 64 st. 3") Text.c64_3 []

/-- čl. 64 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c64_4 : Norm LocationRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 64 st. 4") Text.c64_4 []

theorem collide_c64_3_c64_4 : Collide n_c64_3 n_c64_4 ⟨false, true, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 64 st. 3 only, one under čl. 64 st. 4 only): no
priority rule settles the collision. -/
theorem genuine_c64_3_c64_4 : GenuineConflictAt n_c64_3 n_c64_4 ⟨false, true, true, true⟩ :=
  ⟨collide_c64_3_c64_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.UskZpug64
