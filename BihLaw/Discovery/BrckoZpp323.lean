import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoZpp323

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-zpp-323.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Zakon o parničnom postupku čl. 323, 415, 419, 426: the time limit for an appeal against a judgment of first instance.

* act: Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 28/18, 6/21; jurisdiction `brcko`, rank `law`;
  version: distrikta BiH 28/18, 6/21 applied by hand (not an official consolidation).
* situation: An appeal against a first-instance decision on the claim, by the kinds of dispute that have their own time limit.
* measures: .
* feature `bill` (yes/no): mjenični ili čekovni spor (čl. 323 st. 2: "U mjeničnim i čekovnim sporovima rok za izjavljivanje žalbe je 15 dana.").
* feature `labour` (yes/no): parnica iz radnih odnosa (čl. 415: "Rok za izjavljivanje žalbe na presudu, odnosno rješenje iz radnih odnosa je 15 dana.").
* feature `possession` (yes/no): parnica zbog smetanja posjeda (čl. 419 st. 4: "Protiv rješenja donesenih u parnicama zbog smetanja posjeda revizija nije dozvoljena.").
* feature `small` (yes/no): spor male vrijednosti (čl. 426 st. 1: "Presuda ili rješenje kojim se završava spor male vrijednosti").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* no gap search: every first-instance judgment falls under čl. 323 st. 1 unless a shorter limit is set, so no kind of dispute can be without one; read by hand.
* exception read: čl. 323 st. 1 does not apply where bill = true (čl. 323 st. 2: "U mjeničnim i čekovnim sporovima rok za izjavljivanje žalbe je 15 dana."): čl. 323 st. 1 gives way to another time limit of this law
* exception read: čl. 323 st. 1 does not apply where labour = true (čl. 415: "Rok za izjavljivanje žalbe na presudu, odnosno rješenje iz radnih odnosa je 15 dana."): čl. 323 st. 1 gives way to another time limit of this law
* exception read: čl. 323 st. 1 does not apply where possession = true (čl. 419 st. 2: "Rok za izjavljivanje žalbe je 15 dana."): čl. 323 st. 1 gives way to another time limit of this law
* exception read: čl. 323 st. 1 does not apply where small = true (čl. 426 st. 3: "stranke mogu izjaviti žalbu u roku od 15 dana"): čl. 323 st. 1 gives way to another time limit of this law
* reading: Čl. 419 st. 2 stands in chapter XXVIII, on suits for disturbance of possession, so its limit is for those suits.
* reading: The kinds may meet (a small claim on a bill of exchange); čl. 423 keeps labour and possession suits out of the small claims, which the grid does not assume.
* reading: The limits are compared as limits, whatever day starts them (čl. 323 st. 1).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoZpp323

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 28/18, 6/21). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 28/18, 6/21", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- mjenični ili čekovni spor (čl. 323 st. 2: "U mjeničnim i čekovnim sporovima rok za izjavljivanje žalbe je 15 dana.") -/
  bill : Bool
  /-- parnica iz radnih odnosa (čl. 415: "Rok za izjavljivanje žalbe na presudu, odnosno rješenje iz radnih odnosa je 15 dana.") -/
  labour : Bool
  /-- parnica zbog smetanja posjeda (čl. 419 st. 4: "Protiv rješenja donesenih u parnicama zbog smetanja posjeda revizija nije dozvoljena.") -/
  possession : Bool
  /-- spor male vrijednosti (čl. 426 st. 1: "Presuda ili rješenje kojim se završava spor male vrijednosti") -/
  small : Bool
  deriving DecidableEq, Repr

/-- bill = false, labour = false, possession = false, small = false -/
def a0 : Features := ⟨false, false, false, false⟩
/-- bill = false, labour = false, possession = false, small = true -/
def a1 : Features := ⟨false, false, false, true⟩
/-- bill = false, labour = false, possession = true, small = false -/
def a2 : Features := ⟨false, false, true, false⟩
/-- bill = false, labour = false, possession = true, small = true -/
def a3 : Features := ⟨false, false, true, true⟩
/-- bill = false, labour = true, possession = false, small = false -/
def a4 : Features := ⟨false, true, false, false⟩
/-- bill = false, labour = true, possession = false, small = true -/
def a5 : Features := ⟨false, true, false, true⟩
/-- bill = false, labour = true, possession = true, small = false -/
def a6 : Features := ⟨false, true, true, false⟩
/-- bill = false, labour = true, possession = true, small = true -/
def a7 : Features := ⟨false, true, true, true⟩
/-- bill = true, labour = false, possession = false, small = false -/
def a8 : Features := ⟨true, false, false, false⟩
/-- bill = true, labour = false, possession = false, small = true -/
def a9 : Features := ⟨true, false, false, true⟩
/-- bill = true, labour = false, possession = true, small = false -/
def a10 : Features := ⟨true, false, true, false⟩
/-- bill = true, labour = false, possession = true, small = true -/
def a11 : Features := ⟨true, false, true, true⟩
/-- bill = true, labour = true, possession = false, small = false -/
def a12 : Features := ⟨true, true, false, false⟩
/-- bill = true, labour = true, possession = false, small = true -/
def a13 : Features := ⟨true, true, false, true⟩
/-- bill = true, labour = true, possession = true, small = false -/
def a14 : Features := ⟨true, true, true, false⟩
/-- bill = true, labour = true, possession = true, small = true -/
def a15 : Features := ⟨true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- the time limit for the appeal. -/
inductive Outcome where
  /-- 30 dana -/
  | thirtyDays
  /-- 15 dana -/
  | fifteenDays
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 323 st. 1, its own conditions: "Protiv presude donesene u prvom stepenu stranke mogu izjaviti žalbu u roku od 30 dana od dana prijema prepisa presude, ako u ovom zakonu nije određen drugi rok" -/
def c323_1 : FRule Features Outcome :=
  ⟨"čl. 323 st. 1", [⟨fun _ => true, .always⟩], Outcome.thirtyDays⟩
/-- čl. 323 st. 1 as the grid takes it, minus its exceptions (čl. 323 st. 2: "U mjeničnim i čekovnim sporovima rok za izjavljivanje žalbe je 15 dana."; čl. 415: "Rok za izjavljivanje žalbe na presudu, odnosno rješenje iz radnih odnosa je 15 dana."; čl. 419 st. 2: "Rok za izjavljivanje žalbe je 15 dana."; čl. 426 st. 3: "stranke mogu izjaviti žalbu u roku od 15 dana"). -/
def g323_1 : FRule Features Outcome := c323_1.minus [(fun f => decide (f.bill = true)), (fun f => decide (f.labour = true)), (fun f => decide (f.possession = true)), (fun f => decide (f.small = true))]
/-- čl. 323 st. 2, its own conditions: "U mjeničnim i čekovnim sporovima rok za izjavljivanje žalbe je 15 dana." -/
def c323_2 : FRule Features Outcome :=
  ⟨"čl. 323 st. 2", [⟨fun f => decide (f.bill = true), .always⟩], Outcome.fifteenDays⟩
def g323_2 : FRule Features Outcome := c323_2
/-- čl. 415, its own conditions: "Rok za izjavljivanje žalbe na presudu, odnosno rješenje iz radnih odnosa je 15 dana." -/
def c415 : FRule Features Outcome :=
  ⟨"čl. 415", [⟨fun f => decide (f.labour = true), .always⟩], Outcome.fifteenDays⟩
def g415 : FRule Features Outcome := c415
/-- čl. 419 st. 2, its own conditions: "Rok za izjavljivanje žalbe je 15 dana." -/
def c419_2 : FRule Features Outcome :=
  ⟨"čl. 419 st. 2", [⟨fun f => decide (f.possession = true), .always⟩], Outcome.fifteenDays⟩
def g419_2 : FRule Features Outcome := c419_2
/-- čl. 426 st. 3, its own conditions: "Protiv prvostepene presude, odnosno rješenja iz stava 1 ovog člana, stranke mogu izjaviti žalbu u roku od 15 dana." -/
def c426_3 : FRule Features Outcome :=
  ⟨"čl. 426 st. 3", [⟨fun f => decide (f.small = true), .always⟩], Outcome.fifteenDays⟩
def g426_3 : FRule Features Outcome := c426_3

def rules : List (FRule Features Outcome) :=
  [g323_1, g323_2, g415, g419_2, g426_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 323 st. 1, its own conditions: "Protiv presude donesene u prvom stepenu stranke mogu izjaviti žalbu u roku od 30 dana od dana prijema prepisa presude, ako u ovom zakonu nije određen drugi rok" -/
def c323_1 : FRule Features Outcome :=
  ⟨"čl. 323 st. 1", [⟨fun _ => true, .always⟩], Outcome.thirtyDays⟩
def g323_1 : FRule Features Outcome := c323_1
/-- čl. 323 st. 2, its own conditions: "U mjeničnim i čekovnim sporovima rok za izjavljivanje žalbe je 15 dana." -/
def c323_2 : FRule Features Outcome :=
  ⟨"čl. 323 st. 2", [⟨fun f => decide (f.bill = true), .always⟩], Outcome.fifteenDays⟩
def g323_2 : FRule Features Outcome := c323_2
/-- čl. 415, its own conditions: "Rok za izjavljivanje žalbe na presudu, odnosno rješenje iz radnih odnosa je 15 dana." -/
def c415 : FRule Features Outcome :=
  ⟨"čl. 415", [⟨fun f => decide (f.labour = true), .always⟩], Outcome.fifteenDays⟩
def g415 : FRule Features Outcome := c415
/-- čl. 419 st. 2, its own conditions: "Rok za izjavljivanje žalbe je 15 dana." -/
def c419_2 : FRule Features Outcome :=
  ⟨"čl. 419 st. 2", [⟨fun f => decide (f.possession = true), .always⟩], Outcome.fifteenDays⟩
def g419_2 : FRule Features Outcome := c419_2
/-- čl. 426 st. 3, its own conditions: "Protiv prvostepene presude, odnosno rješenja iz stava 1 ovog člana, stranke mogu izjaviti žalbu u roku od 15 dana." -/
def c426_3 : FRule Features Outcome :=
  ⟨"čl. 426 st. 3", [⟨fun f => decide (f.small = true), .always⟩], Outcome.fifteenDays⟩
def g426_3 : FRule Features Outcome := c426_3

def rules : List (FRule Features Outcome) :=
  [g323_1, g323_2, g415, g419_2, g426_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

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

/-- Text, a13: no two rules give different outcomes for any value. -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) = .none := by decide

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: no two rules give different outcomes for any value. -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c323_1 : Text.g323_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g323_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c323_2 : Text.g323_2.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g323_2.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c415 : Text.g415.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g415.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c419_2 : Text.g419_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g419_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c426_3 : Text.g426_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g426_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 323 st. 1", "čl. 426 st. 3"),
      ([], "čl. 426 st. 3", "čl. 323 st. 1")] := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 323 st. 1", "čl. 419 st. 2"),
      ([], "čl. 419 st. 2", "čl. 323 st. 1")] := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 323 st. 1", "čl. 419 st. 2"),
      ([], "čl. 323 st. 1", "čl. 426 st. 3"),
      ([], "čl. 419 st. 2", "čl. 323 st. 1"),
      ([], "čl. 426 st. 3", "čl. 323 st. 1")] := by decide

/-- Noexc, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) =
    .found [([], "čl. 323 st. 1", "čl. 415"),
      ([], "čl. 415", "čl. 323 st. 1")] := by decide

/-- Noexc, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) =
    .found [([], "čl. 323 st. 1", "čl. 415"),
      ([], "čl. 323 st. 1", "čl. 426 st. 3"),
      ([], "čl. 415", "čl. 323 st. 1"),
      ([], "čl. 426 st. 3", "čl. 323 st. 1")] := by decide

/-- Noexc, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) =
    .found [([], "čl. 323 st. 1", "čl. 415"),
      ([], "čl. 323 st. 1", "čl. 419 st. 2"),
      ([], "čl. 415", "čl. 323 st. 1"),
      ([], "čl. 419 st. 2", "čl. 323 st. 1")] := by decide

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 323 st. 1", "čl. 415"),
      ([], "čl. 323 st. 1", "čl. 419 st. 2"),
      ([], "čl. 323 st. 1", "čl. 426 st. 3"),
      ([], "čl. 415", "čl. 323 st. 1"),
      ([], "čl. 419 st. 2", "čl. 323 st. 1"),
      ([], "čl. 426 st. 3", "čl. 323 st. 1")] := by decide

/-- Noexc, a8: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_8 : checkOverlaps (Noexc.schedule.at a8) =
    .found [([], "čl. 323 st. 1", "čl. 323 st. 2"),
      ([], "čl. 323 st. 2", "čl. 323 st. 1")] := by decide

/-- Noexc, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) =
    .found [([], "čl. 323 st. 1", "čl. 323 st. 2"),
      ([], "čl. 323 st. 1", "čl. 426 st. 3"),
      ([], "čl. 323 st. 2", "čl. 323 st. 1"),
      ([], "čl. 426 st. 3", "čl. 323 st. 1")] := by decide

/-- Noexc, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_10 : checkOverlaps (Noexc.schedule.at a10) =
    .found [([], "čl. 323 st. 1", "čl. 323 st. 2"),
      ([], "čl. 323 st. 1", "čl. 419 st. 2"),
      ([], "čl. 323 st. 2", "čl. 323 st. 1"),
      ([], "čl. 419 st. 2", "čl. 323 st. 1")] := by decide

/-- Noexc, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_11 : checkOverlaps (Noexc.schedule.at a11) =
    .found [([], "čl. 323 st. 1", "čl. 323 st. 2"),
      ([], "čl. 323 st. 1", "čl. 419 st. 2"),
      ([], "čl. 323 st. 1", "čl. 426 st. 3"),
      ([], "čl. 323 st. 2", "čl. 323 st. 1"),
      ([], "čl. 419 st. 2", "čl. 323 st. 1"),
      ([], "čl. 426 st. 3", "čl. 323 st. 1")] := by decide

/-- Noexc, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_12 : checkOverlaps (Noexc.schedule.at a12) =
    .found [([], "čl. 323 st. 1", "čl. 323 st. 2"),
      ([], "čl. 323 st. 1", "čl. 415"),
      ([], "čl. 323 st. 2", "čl. 323 st. 1"),
      ([], "čl. 415", "čl. 323 st. 1")] := by decide

/-- Noexc, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_13 : checkOverlaps (Noexc.schedule.at a13) =
    .found [([], "čl. 323 st. 1", "čl. 323 st. 2"),
      ([], "čl. 323 st. 1", "čl. 415"),
      ([], "čl. 323 st. 1", "čl. 426 st. 3"),
      ([], "čl. 323 st. 2", "čl. 323 st. 1"),
      ([], "čl. 415", "čl. 323 st. 1"),
      ([], "čl. 426 st. 3", "čl. 323 st. 1")] := by decide

/-- Noexc, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_14 : checkOverlaps (Noexc.schedule.at a14) =
    .found [([], "čl. 323 st. 1", "čl. 323 st. 2"),
      ([], "čl. 323 st. 1", "čl. 415"),
      ([], "čl. 323 st. 1", "čl. 419 st. 2"),
      ([], "čl. 323 st. 2", "čl. 323 st. 1"),
      ([], "čl. 415", "čl. 323 st. 1"),
      ([], "čl. 419 st. 2", "čl. 323 st. 1")] := by decide

/-- Noexc, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_15 : checkOverlaps (Noexc.schedule.at a15) =
    .found [([], "čl. 323 st. 1", "čl. 323 st. 2"),
      ([], "čl. 323 st. 1", "čl. 415"),
      ([], "čl. 323 st. 1", "čl. 419 st. 2"),
      ([], "čl. 323 st. 1", "čl. 426 st. 3"),
      ([], "čl. 323 st. 2", "čl. 323 st. 1"),
      ([], "čl. 415", "čl. 323 st. 1"),
      ([], "čl. 419 st. 2", "čl. 323 st. 1"),
      ([], "čl. 426 st. 3", "čl. 323 st. 1")] := by decide

theorem noexc_reach_c323_1 : Noexc.g323_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g323_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c323_2 : Noexc.g323_2.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g323_2.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c415 : Noexc.g415.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g415.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c419_2 : Noexc.g419_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g419_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c426_3 : Noexc.g426_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g426_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An appeal against a first-instance decision on the claim, by the kinds of dispute that have their own time limit. -/
structure Appeal where
  /-- mjenični ili čekovni spor -/
  bill : Bool
  /-- parnica iz radnih odnosa -/
  labour : Bool
  /-- parnica zbog smetanja posjeda -/
  possession : Bool
  /-- spor male vrijednosti -/
  small : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Appeal`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Appeal where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Appeal`. -/
def feat (s : Appeal) : Features := ⟨s.bill, s.labour, s.possession, s.small⟩

/-- čl. 323 st. 1, a duty with its exceptions čl. 323 st. 2, čl. 415, čl. 419 st. 2, čl. 426 st. 3. -/
abbrev n_c323_1 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 323 st. 1") Text.c323_1 [(src "čl. 323 st. 2", fun f => decide (f.bill = true)), (src "čl. 415", fun f => decide (f.labour = true)), (src "čl. 419 st. 2", fun f => decide (f.possession = true)), (src "čl. 426 st. 3", fun f => decide (f.small = true))]

/-- čl. 426 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c426_3 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 426 st. 3") Text.c426_3 []

/-- čl. 419 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c419_2 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 419 st. 2") Text.c419_2 []

/-- čl. 415, a duty with no exception written elsewhere. -/
abbrev n_c415 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 415") Text.c415 []

/-- čl. 323 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c323_2 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 323 st. 2") Text.c323_2 []

/-- Without the exceptions čl. 323 st. 1 and čl. 426 st. 3 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c323_1_c426_3 : ∀ s, ¬ Collide n_c323_1 n_c426_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 323 st. 1 and čl. 419 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c323_1_c419_2 : ∀ s, ¬ Collide n_c323_1 n_c419_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 323 st. 1 and čl. 415 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c323_1_c415 : ∀ s, ¬ Collide n_c323_1 n_c415 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 323 st. 1 and čl. 323 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c323_1_c323_2 : ∀ s, ¬ Collide n_c323_1 n_c323_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.BrckoZpp323
