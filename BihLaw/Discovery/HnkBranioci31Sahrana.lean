import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.HnkBranioci31Sahrana

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/hnk-branioci-31-sahrana.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

HNK veterans law čl. 31: whose budget pays the funeral costs, by the status of the deceased.

* act: Zakon o dopunskim pravima branilaca i članova njihovih porodica u Hercegovačko-neretvanskom kantonu, Službene novine Hercegovačko-neretvanskog kantona 6/18, 4/21, 7/22, 11/23; jurisdiction `canton-hercegovacko-neretvanski`, rank `law`;
  version: Službene novine Hercegovačko-neretvanskog kantona 6/18, 4/21, 7/22, 11/23, as read in corpus/.
* situation: The death of a person whose funeral costs are covered under čl. 30 st. 1, by the statuses the person had; one person may have several.
* measures: starost djeteta (godina; čl. 31 st. 1: "a koje nije starije od 40 godina").
* feature `rvi` (yes/no): ratni vojni invalid (čl. 31 st. 2: "ratnog vojnog invalida").
* feature `demob` (yes/no): nezaposleni demobilisani branilac (čl. 31 st. 2: "nezaposlenog demobilisanog branioca").
* feature `dobitnik` (yes/no): dobitnik ratnih priznanja i odlikovanja (čl. 31 st. 1: "dobitnika ratnih priznanja i odlikovanja").
* feature `clan` (yes/no): član porodice, korisnik porodične invalidnine (čl. 31 st. 1: "umrlog člana porodice poginulog šehida/branioca korisnika porodične invalidnine").
* feature `dijete` (yes/no): dijete poginulog branioca koje nije korisnik porodične invalidnine (čl. 31 st. 1: "djeteta poginulog branioca koji nije korisnik porodične invalidnine").
* the search runs once per feature assignment (32, `assignments`), each a threshold grid.
* no gap search: the persons of čl. 30 are the domain, and the grid cannot leave out a case with none of the statuses; what čl. 31 does not name falls under čl. 52, read by hand.
* reading: Each paragraph lists persons joined by 'i', 'kao i': each listed status is enough. The law does not say that the statuses exclude each other, and čl. 3 and 24 treat them as separate statuses of veterans.
* reading: No gap is searched: čl. 30 st. 2 (burial after exhumation) has no paragraph of its own in čl. 31 and is read under čl. 52.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.HnkBranioci31Sahrana

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o dopunskim pravima branilaca i članova njihovih porodica u Hercegovačko-neretvanskom kantonu (Službene novine Hercegovačko-neretvanskog kantona 6/18, 4/21, 7/22, 11/23). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica u Hercegovačko-neretvanskom kantonu",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 6/18, 4/21, 7/22, 11/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- ratni vojni invalid (čl. 31 st. 2: "ratnog vojnog invalida") -/
  rvi : Bool
  /-- nezaposleni demobilisani branilac (čl. 31 st. 2: "nezaposlenog demobilisanog branioca") -/
  demob : Bool
  /-- dobitnik ratnih priznanja i odlikovanja (čl. 31 st. 1: "dobitnika ratnih priznanja i odlikovanja") -/
  dobitnik : Bool
  /-- član porodice, korisnik porodične invalidnine (čl. 31 st. 1: "umrlog člana porodice poginulog šehida/branioca korisnika porodične invalidnine") -/
  clan : Bool
  /-- dijete poginulog branioca koje nije korisnik porodične invalidnine (čl. 31 st. 1: "djeteta poginulog branioca koji nije korisnik porodične invalidnine") -/
  dijete : Bool
  deriving DecidableEq, Repr

/-- rvi = false, demob = false, dobitnik = false, clan = false, dijete = false -/
def a0 : Features := ⟨false, false, false, false, false⟩
/-- rvi = false, demob = false, dobitnik = false, clan = false, dijete = true -/
def a1 : Features := ⟨false, false, false, false, true⟩
/-- rvi = false, demob = false, dobitnik = false, clan = true, dijete = false -/
def a2 : Features := ⟨false, false, false, true, false⟩
/-- rvi = false, demob = false, dobitnik = false, clan = true, dijete = true -/
def a3 : Features := ⟨false, false, false, true, true⟩
/-- rvi = false, demob = false, dobitnik = true, clan = false, dijete = false -/
def a4 : Features := ⟨false, false, true, false, false⟩
/-- rvi = false, demob = false, dobitnik = true, clan = false, dijete = true -/
def a5 : Features := ⟨false, false, true, false, true⟩
/-- rvi = false, demob = false, dobitnik = true, clan = true, dijete = false -/
def a6 : Features := ⟨false, false, true, true, false⟩
/-- rvi = false, demob = false, dobitnik = true, clan = true, dijete = true -/
def a7 : Features := ⟨false, false, true, true, true⟩
/-- rvi = false, demob = true, dobitnik = false, clan = false, dijete = false -/
def a8 : Features := ⟨false, true, false, false, false⟩
/-- rvi = false, demob = true, dobitnik = false, clan = false, dijete = true -/
def a9 : Features := ⟨false, true, false, false, true⟩
/-- rvi = false, demob = true, dobitnik = false, clan = true, dijete = false -/
def a10 : Features := ⟨false, true, false, true, false⟩
/-- rvi = false, demob = true, dobitnik = false, clan = true, dijete = true -/
def a11 : Features := ⟨false, true, false, true, true⟩
/-- rvi = false, demob = true, dobitnik = true, clan = false, dijete = false -/
def a12 : Features := ⟨false, true, true, false, false⟩
/-- rvi = false, demob = true, dobitnik = true, clan = false, dijete = true -/
def a13 : Features := ⟨false, true, true, false, true⟩
/-- rvi = false, demob = true, dobitnik = true, clan = true, dijete = false -/
def a14 : Features := ⟨false, true, true, true, false⟩
/-- rvi = false, demob = true, dobitnik = true, clan = true, dijete = true -/
def a15 : Features := ⟨false, true, true, true, true⟩
/-- rvi = true, demob = false, dobitnik = false, clan = false, dijete = false -/
def a16 : Features := ⟨true, false, false, false, false⟩
/-- rvi = true, demob = false, dobitnik = false, clan = false, dijete = true -/
def a17 : Features := ⟨true, false, false, false, true⟩
/-- rvi = true, demob = false, dobitnik = false, clan = true, dijete = false -/
def a18 : Features := ⟨true, false, false, true, false⟩
/-- rvi = true, demob = false, dobitnik = false, clan = true, dijete = true -/
def a19 : Features := ⟨true, false, false, true, true⟩
/-- rvi = true, demob = false, dobitnik = true, clan = false, dijete = false -/
def a20 : Features := ⟨true, false, true, false, false⟩
/-- rvi = true, demob = false, dobitnik = true, clan = false, dijete = true -/
def a21 : Features := ⟨true, false, true, false, true⟩
/-- rvi = true, demob = false, dobitnik = true, clan = true, dijete = false -/
def a22 : Features := ⟨true, false, true, true, false⟩
/-- rvi = true, demob = false, dobitnik = true, clan = true, dijete = true -/
def a23 : Features := ⟨true, false, true, true, true⟩
/-- rvi = true, demob = true, dobitnik = false, clan = false, dijete = false -/
def a24 : Features := ⟨true, true, false, false, false⟩
/-- rvi = true, demob = true, dobitnik = false, clan = false, dijete = true -/
def a25 : Features := ⟨true, true, false, false, true⟩
/-- rvi = true, demob = true, dobitnik = false, clan = true, dijete = false -/
def a26 : Features := ⟨true, true, false, true, false⟩
/-- rvi = true, demob = true, dobitnik = false, clan = true, dijete = true -/
def a27 : Features := ⟨true, true, false, true, true⟩
/-- rvi = true, demob = true, dobitnik = true, clan = false, dijete = false -/
def a28 : Features := ⟨true, true, true, false, false⟩
/-- rvi = true, demob = true, dobitnik = true, clan = false, dijete = true -/
def a29 : Features := ⟨true, true, true, false, true⟩
/-- rvi = true, demob = true, dobitnik = true, clan = true, dijete = false -/
def a30 : Features := ⟨true, true, true, true, false⟩
/-- rvi = true, demob = true, dobitnik = true, clan = true, dijete = true -/
def a31 : Features := ⟨true, true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15, a16, a17, a18, a19, a20, a21, a22, a23, a24, a25, a26, a27, a28, a29, a30, a31], fun f => by cases f with | mk x0 x1 x2 x3 x4 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> cases x4 <;> decide⟩

/-- the budget that secures the funds. -/
inductive Outcome where
  /-- Budžetu Kantona -/
  | kanton
  /-- Budžetu jedinica lokalne samouprave -/
  | jls
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "starost djeteta", unit := "godina" }]

/-- čl. 31 st. 1, its own conditions: "Novčana sredstva za pokrivanje troškova sahrane/dženaze umrlog člana porodice poginulog šehida/branioca korisnika porodične invalidnine, kao i u slučaju smrti djeteta poginulog branioca koji nije korisnik porodične invalidnine, a koje nije starije od 40 godina i dobitnika ratnih priznanja i odlikovanja osiguravaju se u Budžetu Kantona." | "Novčana sredstva za pokrivanje troškova sahrane/dženaze umrlog člana porodice poginulog šehida/branioca korisnika porodične invalidnine, kao i u slučaju smrti djeteta poginulog branioca koji nije korisnik porodične invalidnine, a koje nije starije od 40 godina i dobitnika ratnih priznanja i odlikovanja osiguravaju se u Budžetu Kantona." | "Novčana sredstva za pokrivanje troškova sahrane/dženaze umrlog člana porodice poginulog šehida/branioca korisnika porodične invalidnine, kao i u slučaju smrti djeteta poginulog branioca koji nije korisnik porodične invalidnine, a koje nije starije od 40 godina i dobitnika ratnih priznanja i odlikovanja osiguravaju se u Budžetu Kantona." -/
def c31_1 : FRule Features Outcome :=
  ⟨"čl. 31 st. 1", [⟨fun f => decide (f.clan = true), .always⟩, ⟨fun f => decide (f.dijete = true), (.atom (.cmp 0 .le 40 "godina"))⟩, ⟨fun f => decide (f.dobitnik = true), .always⟩], Outcome.kanton⟩
def g31_1 : FRule Features Outcome := c31_1
/-- čl. 31 st. 2, its own conditions: "Novčana sredstva za pokrivanje troškova sahrane/dženaze umrlog ratnog vojnog invalida i nezaposlenog demobilisanog branioca, osiguravaju se u Budžetu jedinica lokalne samouprave." | "Novčana sredstva za pokrivanje troškova sahrane/dženaze umrlog ratnog vojnog invalida i nezaposlenog demobilisanog branioca, osiguravaju se u Budžetu jedinica lokalne samouprave." -/
def c31_2 : FRule Features Outcome :=
  ⟨"čl. 31 st. 2", [⟨fun f => decide (f.rvi = true), .always⟩, ⟨fun f => decide (f.demob = true), .always⟩], Outcome.jls⟩
def g31_2 : FRule Features Outcome := c31_2

def rules : List (FRule Features Outcome) :=
  [g31_1, g31_2]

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

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1"),
      ([41], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([41], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1"),
      ([41], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([41], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1"),
      ([41], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([41], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a16: no two rules give different outcomes for any value. -/
theorem text_overlaps_16 : checkOverlaps (Text.schedule.at a16) = .none := by decide

/-- Text, a17: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_17 : checkOverlaps (Text.schedule.at a17) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a18: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_18 : checkOverlaps (Text.schedule.at a18) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a19: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_19 : checkOverlaps (Text.schedule.at a19) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1"),
      ([41], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([41], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a20: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_20 : checkOverlaps (Text.schedule.at a20) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a21: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_21 : checkOverlaps (Text.schedule.at a21) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1"),
      ([41], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([41], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a22: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_22 : checkOverlaps (Text.schedule.at a22) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a23: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_23 : checkOverlaps (Text.schedule.at a23) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1"),
      ([41], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([41], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a24: no two rules give different outcomes for any value. -/
theorem text_overlaps_24 : checkOverlaps (Text.schedule.at a24) = .none := by decide

/-- Text, a25: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_25 : checkOverlaps (Text.schedule.at a25) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a26: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_26 : checkOverlaps (Text.schedule.at a26) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a27: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_27 : checkOverlaps (Text.schedule.at a27) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1"),
      ([41], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([41], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a28: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_28 : checkOverlaps (Text.schedule.at a28) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a29: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_29 : checkOverlaps (Text.schedule.at a29) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1"),
      ([41], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([41], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a30: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_30 : checkOverlaps (Text.schedule.at a30) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

/-- Text, a31: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_31 : checkOverlaps (Text.schedule.at a31) =
    .found [([0], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([0], "čl. 31 st. 2", "čl. 31 st. 1"),
      ([41], "čl. 31 st. 1", "čl. 31 st. 2"),
      ([41], "čl. 31 st. 2", "čl. 31 st. 1")] := by decide

theorem text_reach_c31_1 : Text.g31_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g31_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c31_2 : Text.g31_2.Holds a8 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g31_2.cond a8) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The death of a person whose funeral costs are covered under čl. 30 st. 1, by the statuses the person had; one person may have several. -/
structure Case where
  /-- ratni vojni invalid -/
  rvi : Bool
  /-- nezaposleni demobilisani branilac -/
  demob : Bool
  /-- dobitnik ratnih priznanja i odlikovanja -/
  dobitnik : Bool
  /-- član porodice, korisnik porodične invalidnine -/
  clan : Bool
  /-- dijete poginulog branioca koje nije korisnik porodične invalidnine -/
  dijete : Bool
  /-- starost djeteta, in godina -/
  godine : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Case`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Case where
  measures := Text.measures
  read s _ := s.godine
  build x := ⟨false, false, false, false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Case`. -/
def feat (s : Case) : Features := ⟨s.rvi, s.demob, s.dobitnik, s.clan, s.dijete⟩

/-- čl. 31 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c31_1 : Norm Case Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 31 st. 1") Text.c31_1 []

/-- čl. 31 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c31_2 : Norm Case Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 31 st. 2") Text.c31_2 []

theorem collide_c31_1_c31_2 : Collide n_c31_1 n_c31_2 ⟨false, true, false, false, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 31 st. 1 only, one under čl. 31 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c31_1_c31_2 : GenuineConflictAt n_c31_1 n_c31_2 ⟨false, true, false, false, true, 0⟩ :=
  ⟨collide_c31_1_c31_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, false, true, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.HnkBranioci31Sahrana
