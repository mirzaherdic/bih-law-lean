import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPjs9

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-pjs-9.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH rulebook on applications for entry in the unified system čl. 9 st. 3–5: the tax office for an employee of an employer seated outside the Federation.

* act: Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa, Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26; jurisdiction `fbih`, rank `bylaw`;
  version: 73/09 with the amendments to 86/26.
* situation: The application for one employee of an employer seated outside the Federation, by the employer's seat, whether it has a business unit in the Federation, the employee's residence, and whether the employee chose the federal pension institute.
* measures: .
* feature `seat` (`rs` (Republike Srpske), `brcko` (Brčko Distrikta), `abroad` (izvan teritorije Bosne i Hercegovine)): sjedište obveznika uplate doprinosa (čl. 9 st. 3: "Obveznici uplate doprinosa sa sjedištem na teritoriji Republike Srpske, Brčko Distrikta i obveznici uplate doprinosa čije sjedište je izvan teritorije Bosne i Hercegovine, a poslovnice imaju na teritoriji Federacije, za zaposlenike sa prebivalištem u Federaciji kao i za zaposlenike koji imaju prebivalište izvan teritorije Federacije podnose prijavu prema sjedištu te poslovne jedinice u Federaciji.").
* feature `branch` (yes/no): poslovnica na teritoriji Federacije (čl. 9 st. 3: "Obveznici uplate doprinosa sa sjedištem na teritoriji Republike Srpske, Brčko Distrikta i obveznici uplate doprinosa čije sjedište je izvan teritorije Bosne i Hercegovine, a poslovnice imaju na teritoriji Federacije, za zaposlenike sa prebivalištem u Federaciji kao i za zaposlenike koji imaju prebivalište izvan teritorije Federacije podnose prijavu prema sjedištu te poslovne jedinice u Federaciji.").
* feature `residentFed` (yes/no): zaposlenik ima prebivalište u Federaciji (čl. 9 st. 4: "Obveznici uplate doprinosa sa sjedištem na teritoriji Republike Srpske i Brčko Distrikta za zaposlenike koji imaju prebivalište u Federaciji podnose prijavu prema prebivalištu zaposlenika.").
* feature `choseFed` (yes/no): zaposlenik se opredijelio za Federalni zavod PIO (čl. 9 st. 5: "Obveznik uplate doprinosa sa sjedištem na teritoriji Brčko Distrikta za zaposlenike koji su se opredjelili za uplatu doprinosa i korištenje prava kod Federalnog zavoda za penzijsko i invalidsko osiguranje, prijavu iz stava 1. ovog člana, podnosi Poreznoj ispostavi Orašje.").
* the search runs once per feature assignment (24, `assignments`), each a threshold grid.
* no gap search: the paragraphs do not claim every employee of an employer seated outside the Federation (one who lives and works in Republika Srpska is not entered here), so a full domain would assume what is in question; read by hand (documentation/leads/mh-1555-contributions-applications.md).
* reading: 'a poslovnice imaju na teritoriji Federacije' is read with all three seats of st. 3; read with the last one only, st. 3 would cover every employer of RS and the Brčko District.
* reading: One application is filed at one office, so the three offices exclude each other (Outcomes.exact); an employee whose residence is in the area of the Orašje office is the exception in fact.
* reading: st. 1 and 2 are left out: st. 1 has the rule of st. 3 for business units, and st. 2 (institutions of BiH) is a special rule for another employer.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPjs9

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa (Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa",
    gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26", article }

/-- sjedište obveznika uplate doprinosa (čl. 9 st. 3: "Obveznici uplate doprinosa sa sjedištem na teritoriji Republike Srpske, Brčko Distrikta i obveznici uplate doprinosa čije sjedište je izvan teritorije Bosne i Hercegovine, a poslovnice imaju na teritoriji Federacije, za zaposlenike sa prebivalištem u Federaciji kao i za zaposlenike koji imaju prebivalište izvan teritorije Federacije podnose prijavu prema sjedištu te poslovne jedinice u Federaciji."). -/
inductive Seat where
  /-- Republike Srpske (čl. 9 st. 3) -/
  | rs
  /-- Brčko Distrikta (čl. 9 st. 3) -/
  | brcko
  /-- izvan teritorije Bosne i Hercegovine (čl. 9 st. 3) -/
  | abroad
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- sjedište obveznika uplate doprinosa (čl. 9 st. 3: "Obveznici uplate doprinosa sa sjedištem na teritoriji Republike Srpske, Brčko Distrikta i obveznici uplate doprinosa čije sjedište je izvan teritorije Bosne i Hercegovine, a poslovnice imaju na teritoriji Federacije, za zaposlenike sa prebivalištem u Federaciji kao i za zaposlenike koji imaju prebivalište izvan teritorije Federacije podnose prijavu prema sjedištu te poslovne jedinice u Federaciji.") -/
  seat : Seat
  /-- poslovnica na teritoriji Federacije (čl. 9 st. 3: "Obveznici uplate doprinosa sa sjedištem na teritoriji Republike Srpske, Brčko Distrikta i obveznici uplate doprinosa čije sjedište je izvan teritorije Bosne i Hercegovine, a poslovnice imaju na teritoriji Federacije, za zaposlenike sa prebivalištem u Federaciji kao i za zaposlenike koji imaju prebivalište izvan teritorije Federacije podnose prijavu prema sjedištu te poslovne jedinice u Federaciji.") -/
  branch : Bool
  /-- zaposlenik ima prebivalište u Federaciji (čl. 9 st. 4: "Obveznici uplate doprinosa sa sjedištem na teritoriji Republike Srpske i Brčko Distrikta za zaposlenike koji imaju prebivalište u Federaciji podnose prijavu prema prebivalištu zaposlenika.") -/
  residentFed : Bool
  /-- zaposlenik se opredijelio za Federalni zavod PIO (čl. 9 st. 5: "Obveznik uplate doprinosa sa sjedištem na teritoriji Brčko Distrikta za zaposlenike koji su se opredjelili za uplatu doprinosa i korištenje prava kod Federalnog zavoda za penzijsko i invalidsko osiguranje, prijavu iz stava 1. ovog člana, podnosi Poreznoj ispostavi Orašje.") -/
  choseFed : Bool
  deriving DecidableEq, Repr

/-- seat = rs, branch = false, residentFed = false, choseFed = false -/
def a0 : Features := ⟨.rs, false, false, false⟩
/-- seat = rs, branch = false, residentFed = false, choseFed = true -/
def a1 : Features := ⟨.rs, false, false, true⟩
/-- seat = rs, branch = false, residentFed = true, choseFed = false -/
def a2 : Features := ⟨.rs, false, true, false⟩
/-- seat = rs, branch = false, residentFed = true, choseFed = true -/
def a3 : Features := ⟨.rs, false, true, true⟩
/-- seat = rs, branch = true, residentFed = false, choseFed = false -/
def a4 : Features := ⟨.rs, true, false, false⟩
/-- seat = rs, branch = true, residentFed = false, choseFed = true -/
def a5 : Features := ⟨.rs, true, false, true⟩
/-- seat = rs, branch = true, residentFed = true, choseFed = false -/
def a6 : Features := ⟨.rs, true, true, false⟩
/-- seat = rs, branch = true, residentFed = true, choseFed = true -/
def a7 : Features := ⟨.rs, true, true, true⟩
/-- seat = brcko, branch = false, residentFed = false, choseFed = false -/
def a8 : Features := ⟨.brcko, false, false, false⟩
/-- seat = brcko, branch = false, residentFed = false, choseFed = true -/
def a9 : Features := ⟨.brcko, false, false, true⟩
/-- seat = brcko, branch = false, residentFed = true, choseFed = false -/
def a10 : Features := ⟨.brcko, false, true, false⟩
/-- seat = brcko, branch = false, residentFed = true, choseFed = true -/
def a11 : Features := ⟨.brcko, false, true, true⟩
/-- seat = brcko, branch = true, residentFed = false, choseFed = false -/
def a12 : Features := ⟨.brcko, true, false, false⟩
/-- seat = brcko, branch = true, residentFed = false, choseFed = true -/
def a13 : Features := ⟨.brcko, true, false, true⟩
/-- seat = brcko, branch = true, residentFed = true, choseFed = false -/
def a14 : Features := ⟨.brcko, true, true, false⟩
/-- seat = brcko, branch = true, residentFed = true, choseFed = true -/
def a15 : Features := ⟨.brcko, true, true, true⟩
/-- seat = abroad, branch = false, residentFed = false, choseFed = false -/
def a16 : Features := ⟨.abroad, false, false, false⟩
/-- seat = abroad, branch = false, residentFed = false, choseFed = true -/
def a17 : Features := ⟨.abroad, false, false, true⟩
/-- seat = abroad, branch = false, residentFed = true, choseFed = false -/
def a18 : Features := ⟨.abroad, false, true, false⟩
/-- seat = abroad, branch = false, residentFed = true, choseFed = true -/
def a19 : Features := ⟨.abroad, false, true, true⟩
/-- seat = abroad, branch = true, residentFed = false, choseFed = false -/
def a20 : Features := ⟨.abroad, true, false, false⟩
/-- seat = abroad, branch = true, residentFed = false, choseFed = true -/
def a21 : Features := ⟨.abroad, true, false, true⟩
/-- seat = abroad, branch = true, residentFed = true, choseFed = false -/
def a22 : Features := ⟨.abroad, true, true, false⟩
/-- seat = abroad, branch = true, residentFed = true, choseFed = true -/
def a23 : Features := ⟨.abroad, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- the branch office of the Tax Administration where the application is filed. -/
inductive Outcome where
  /-- prema sjedištu te poslovne jedinice -/
  | unitSeat
  /-- prema prebivalištu zaposlenika -/
  | residence
  /-- Poreznoj ispostavi Orašje -/
  | orasje
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 9 st. 3, its own conditions: "Obveznici uplate doprinosa sa sjedištem na teritoriji Republike Srpske, Brčko Distrikta i obveznici uplate doprinosa čije sjedište je izvan teritorije Bosne i Hercegovine, a poslovnice imaju na teritoriji Federacije, za zaposlenike sa prebivalištem u Federaciji kao i za zaposlenike koji imaju prebivalište izvan teritorije Federacije podnose prijavu prema sjedištu te poslovne jedinice u Federaciji." | "Obveznici uplate doprinosa sa sjedištem na teritoriji Republike Srpske, Brčko Distrikta i obveznici uplate doprinosa čije sjedište je izvan teritorije Bosne i Hercegovine, a poslovnice imaju na teritoriji Federacije, za zaposlenike sa prebivalištem u Federaciji kao i za zaposlenike koji imaju prebivalište izvan teritorije Federacije podnose prijavu prema sjedištu te poslovne jedinice u Federaciji." | "Obveznici uplate doprinosa sa sjedištem na teritoriji Republike Srpske, Brčko Distrikta i obveznici uplate doprinosa čije sjedište je izvan teritorije Bosne i Hercegovine, a poslovnice imaju na teritoriji Federacije, za zaposlenike sa prebivalištem u Federaciji kao i za zaposlenike koji imaju prebivalište izvan teritorije Federacije podnose prijavu prema sjedištu te poslovne jedinice u Federaciji." -/
def c9_3 : FRule Features Outcome :=
  ⟨"čl. 9 st. 3", [⟨fun f => decide (f.seat = .rs) && decide (f.branch = true), .always⟩, ⟨fun f => decide (f.seat = .brcko) && decide (f.branch = true), .always⟩, ⟨fun f => decide (f.seat = .abroad) && decide (f.branch = true), .always⟩], Outcome.unitSeat⟩
def g9_3 : FRule Features Outcome := c9_3
/-- čl. 9 st. 4, its own conditions: "Obveznici uplate doprinosa sa sjedištem na teritoriji Republike Srpske i Brčko Distrikta za zaposlenike koji imaju prebivalište u Federaciji podnose prijavu prema prebivalištu zaposlenika." | "Obveznici uplate doprinosa sa sjedištem na teritoriji Republike Srpske i Brčko Distrikta za zaposlenike koji imaju prebivalište u Federaciji podnose prijavu prema prebivalištu zaposlenika." -/
def c9_4 : FRule Features Outcome :=
  ⟨"čl. 9 st. 4", [⟨fun f => decide (f.seat = .rs) && decide (f.residentFed = true), .always⟩, ⟨fun f => decide (f.seat = .brcko) && decide (f.residentFed = true), .always⟩], Outcome.residence⟩
def g9_4 : FRule Features Outcome := c9_4
/-- čl. 9 st. 5, its own conditions: "Obveznik uplate doprinosa sa sjedištem na teritoriji Brčko Distrikta za zaposlenike koji su se opredjelili za uplatu doprinosa i korištenje prava kod Federalnog zavoda za penzijsko i invalidsko osiguranje, prijavu iz stava 1. ovog člana, podnosi Poreznoj ispostavi Orašje." -/
def c9_5 : FRule Features Outcome :=
  ⟨"čl. 9 st. 5", [⟨fun f => decide (f.seat = .brcko) && decide (f.choseFed = true), .always⟩], Outcome.orasje⟩
def g9_5 : FRule Features Outcome := c9_5

def rules : List (FRule Features Outcome) :=
  [g9_3, g9_4, g9_5]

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

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 9 st. 3", "čl. 9 st. 4"),
      ([], "čl. 9 st. 4", "čl. 9 st. 3")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 9 st. 3", "čl. 9 st. 4"),
      ([], "čl. 9 st. 4", "čl. 9 st. 3")] := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 9 st. 4", "čl. 9 st. 5"),
      ([], "čl. 9 st. 5", "čl. 9 st. 4")] := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 9 st. 3", "čl. 9 st. 5"),
      ([], "čl. 9 st. 5", "čl. 9 st. 3")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 9 st. 3", "čl. 9 st. 4"),
      ([], "čl. 9 st. 4", "čl. 9 st. 3")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 9 st. 3", "čl. 9 st. 4"),
      ([], "čl. 9 st. 3", "čl. 9 st. 5"),
      ([], "čl. 9 st. 4", "čl. 9 st. 3"),
      ([], "čl. 9 st. 4", "čl. 9 st. 5"),
      ([], "čl. 9 st. 5", "čl. 9 st. 3"),
      ([], "čl. 9 st. 5", "čl. 9 st. 4")] := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: no two rules give different outcomes for any value. -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) = .none := by decide

/-- Text, a18: no two rules give different outcomes for any value. -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) = .none := by decide

/-- Text, a19: no two rules give different outcomes for any value. -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) = .none := by decide

/-- Text, a20: no two rules give different outcomes for any value. -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) = .none := by decide

/-- Text, a21: no two rules give different outcomes for any value. -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) = .none := by decide

/-- Text, a22: no two rules give different outcomes for any value. -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) = .none := by decide

/-- Text, a23: no two rules give different outcomes for any value. -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) = .none := by decide

theorem text_reach_c9_3 : Text.g9_3.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9_3.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c9_4 : Text.g9_4.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9_4.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c9_5 : Text.g9_5.Holds a9 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9_5.cond a9) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The application for one employee of an employer seated outside the Federation, by the employer's seat, whether it has a business unit in the Federation, the employee's residence, and whether the employee chose the federal pension institute. -/
structure Filing where
  /-- sjedište obveznika uplate doprinosa -/
  seat : Seat
  /-- poslovnica na teritoriji Federacije -/
  branch : Bool
  /-- zaposlenik ima prebivalište u Federaciji -/
  residentFed : Bool
  /-- zaposlenik se opredijelio za Federalni zavod PIO -/
  choseFed : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Filing`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Filing where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.rs, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Filing`. -/
def feat (s : Filing) : Features := ⟨s.seat, s.branch, s.residentFed, s.choseFed⟩

/-- čl. 9 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c9_3 : Norm Filing Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 9 st. 3") Text.c9_3 []

/-- čl. 9 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c9_4 : Norm Filing Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 9 st. 4") Text.c9_4 []

/-- čl. 9 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c9_5 : Norm Filing Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 9 st. 5") Text.c9_5 []

theorem collide_c9_3_c9_4 : Collide n_c9_3 n_c9_4 ⟨.rs, true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 9 st. 3 only, one under čl. 9 st. 4 only): no
priority rule settles the collision. -/
theorem genuine_c9_3_c9_4 : GenuineConflictAt n_c9_3 n_c9_4 ⟨.rs, true, true, false⟩ :=
  ⟨collide_c9_3_c9_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.rs, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.rs, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c9_4_c9_5 : Collide n_c9_4 n_c9_5 ⟨.brcko, false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 9 st. 4 only, one under čl. 9 st. 5 only): no
priority rule settles the collision. -/
theorem genuine_c9_4_c9_5 : GenuineConflictAt n_c9_4 n_c9_5 ⟨.brcko, false, true, true⟩ :=
  ⟨collide_c9_4_c9_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.rs, false, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.brcko, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c9_3_c9_5 : Collide n_c9_3 n_c9_5 ⟨.brcko, true, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 9 st. 3 only, one under čl. 9 st. 5 only): no
priority rule settles the collision. -/
theorem genuine_c9_3_c9_5 : GenuineConflictAt n_c9_3 n_c9_5 ⟨.brcko, true, false, true⟩ :=
  ⟨collide_c9_3_c9_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.rs, true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.brcko, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihPjs9
