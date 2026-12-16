import BihLaw.Threshold

/-!
# BihLaw.Benchmark.Bih0075

MH-354 benchmark case 1: the appeal fee schedule of the Zakon o javnim nabavkama (Službeni glasnik
BiH 39/14, 59/22, 50/24, as rebuilt in `corpus/state/zakon-o-javnim-nabavkama`), čl. 108 st. 1
tač. a–g, encoded afresh into the threshold grid (`BihLaw.Threshold`) from the corpus text, without
the existing modules of BIH-0075 (`BihLaw.Findings.Bih0075`, `…CrossCheck`, `BihLaw.Patterns.Bih0075`).

čl. 108 st. 1: "Žalilac je obavezan platiti naknadu za pokretanje žalbenog postupka u iznosu od:
a) 750,00 KM za procijenjenu vrijednost nabavke do 50.000,00 KM; b) 1.200,00 KM … od 50.001,00 KM
do 80.000,00 KM; c) 3.000,00 KM … od 80.001,00 KM do 250.000,00 KM; d) 5.250,00 KM … od 250.001,00 KM
do 400.000,00 KM; e) 7.500,00 KM … od 400.001,00 KM do 800.000,00 KM; f) 11.250,00 KM … od
800.001,00 KM do 9.000.000,00 KM; g) 15.000,00 KM kada je vrijednost nabavke jednaka ili veća od
9.000.000,00 KM."

Kept explicit:
* scope: an appeal whose estimated value is known; st. 5 (value unknown or not published: 2.000,00
  KM) is another situation, outside the situation type. St. 3 (value of the lots appealed) only
  says which value is read, so it changes nothing here.
* time: one version (the text after 50/24, which rewrote st. 1); jurisdiction: one state act, so
  every pair is within one act (no priority but specialis, which crossing bands never give).
* the reading of the measure: **whole KM** (the bands are written in whole KM) or **fening** (the
  value as a sum of money). The grid answers each reading; it does not choose between them.

Results (each proved below by `decide` on the grid and the soundness theorems of `BihLaw.Threshold`):
* whole KM: one overlap, at 9.000.000 KM, tač. f against tač. g (the known BIH-0075 defect); no gap.
* fening: the same overlap, and five uncovered intervals (50.000,01–50.000,99 KM and the like), a
  reading MH-350 already called open; the grid finds them, it does not make them findings.
* repaired control (tač. g "veća od 9.000.000,00 KM"): no overlap and no gap on whole KM, verified for
  every value.
* certificate: the grid point is a situation in which tač. f and tač. g collide; one act, crossing
  bands: `GenuineConflictAt`, with no hand-chosen witness.
-/

namespace BihLaw.Benchmark.Bih0075

open BihLaw.Threshold

def zjn (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-! ## Reading 1: the estimated value in whole KM -/

def valueKM : Measure := { name := "procijenjena vrijednost nabavke", unit := "KM" }

def ge (k : Nat) : Condition := .atom (.cmp 0 .ge k "KM")
def le (k : Nat) : Condition := .atom (.cmp 0 .le k "KM")
def gt (k : Nat) : Condition := .atom (.cmp 0 .gt k "KM")

/-- The seven bands as written (fees in fening, so 11.250,00 KM is `1125000`). -/
def bands (g : Condition) : List (Rule Nat) :=
  [⟨"čl. 108 st. 1 tač. a", le 50000, .fixed 75000⟩,
   ⟨"čl. 108 st. 1 tač. b", .and (ge 50001) (le 80000), .fixed 120000⟩,
   ⟨"čl. 108 st. 1 tač. c", .and (ge 80001) (le 250000), .fixed 300000⟩,
   ⟨"čl. 108 st. 1 tač. d", .and (ge 250001) (le 400000), .fixed 525000⟩,
   ⟨"čl. 108 st. 1 tač. e", .and (ge 400001) (le 800000), .fixed 750000⟩,
   ⟨"čl. 108 st. 1 tač. f", .and (ge 800001) (le 9000000), .fixed 1125000⟩,
   ⟨"čl. 108 st. 1 tač. g", g, .fixed 1500000⟩]

def scheduleKM : Schedule Nat :=
  { measures := [valueKM], rules := bands (ge 9000000), clash := (Outcomes.exact Nat).clash }

theorem km_overlaps : checkOverlaps scheduleKM =
    .found [([9000000], "čl. 108 st. 1 tač. f", "čl. 108 st. 1 tač. g"),
            ([9000000], "čl. 108 st. 1 tač. g", "čl. 108 st. 1 tač. f")] := by decide

theorem km_inconsistent : ¬ scheduleKM.Consistent :=
  Schedule.not_consistent_of_found km_overlaps (List.Mem.head _)

/-- On whole KM every value has a fee. -/
theorem km_gaps : checkGaps scheduleKM .always = .none := by decide

theorem km_complete : scheduleKM.Complete .always := Schedule.checkGaps_none km_gaps

/-! ## Reading 2: the estimated value in fening (uncovered-interval fixture) -/

def valueFening : Measure := { name := "procijenjena vrijednost nabavke", unit := "fening" }

def geF (k : Nat) : Condition := .atom (.cmp 0 .ge k "fening")
def leF (k : Nat) : Condition := .atom (.cmp 0 .le k "fening")

def scheduleFening : Schedule Nat :=
  { measures := [valueFening], clash := (Outcomes.exact Nat).clash,
    rules :=
      [⟨"čl. 108 st. 1 tač. a", leF 5000000, .fixed 75000⟩,
       ⟨"čl. 108 st. 1 tač. b", .and (geF 5000100) (leF 8000000), .fixed 120000⟩,
       ⟨"čl. 108 st. 1 tač. c", .and (geF 8000100) (leF 25000000), .fixed 300000⟩,
       ⟨"čl. 108 st. 1 tač. d", .and (geF 25000100) (leF 40000000), .fixed 525000⟩,
       ⟨"čl. 108 st. 1 tač. e", .and (geF 40000100) (leF 80000000), .fixed 750000⟩,
       ⟨"čl. 108 st. 1 tač. f", .and (geF 80000100) (leF 900000000), .fixed 1125000⟩,
       ⟨"čl. 108 st. 1 tač. g", geF 900000000, .fixed 1500000⟩] }

theorem fening_overlaps : checkOverlaps scheduleFening =
    .found [([900000000], "čl. 108 st. 1 tač. f", "čl. 108 st. 1 tač. g"),
            ([900000000], "čl. 108 st. 1 tač. g", "čl. 108 st. 1 tač. f")] := by decide

/-- Read in fening, the values strictly between two bands have no fee: 50.000,01 KM and four more.
A gap of the schedule under this reading only; not a finding (MH-350 left it open). -/
theorem fening_gaps : checkGaps scheduleFening .always =
    .found [[5000001], [8000001], [25000001], [40000001], [80000001]] := by decide

theorem fening_gap_witness :
    ∀ r ∈ scheduleFening.rules, ¬ r.when.Holds (Logic.vecFun [5000001]) :=
  (Schedule.checkGaps_found fening_gaps (List.Mem.head _)).2

/-! ## Repaired control -/

/-- Tač. g written "veća od 9.000.000,00 KM": no overlap and no gap on whole KM, for every value. -/
def repaired : Schedule Nat :=
  { measures := [valueKM], rules := bands (gt 9000000), clash := (Outcomes.exact Nat).clash }

theorem repaired_overlaps : checkOverlaps repaired = .none := by decide
theorem repaired_gaps : checkGaps repaired .always = .none := by decide
theorem repaired_consistent : repaired.Consistent := Schedule.checkOverlaps_none repaired_overlaps
theorem repaired_complete : repaired.Complete .always := Schedule.checkGaps_none repaired_gaps

/-! ## Certificate: from the grid point to `GenuineConflictAt` -/

/-- An appeal, by the estimated value in whole KM of what is appealed (st. 2, 3). -/
structure Appeal where
  value : Nat
  deriving DecidableEq, Repr

def appeals : Reading Appeal where
  measures := [valueKM]
  read s _ := s.value
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp at hi; omega
    subst this; rfl

abbrev FeeNorm := ThresholdNorm Appeal Nat Nat (Outcomes.exact Nat) appeals

/-- A band of st. 1 as a duty to pay exactly its fee (no exception applies to a known value). -/
def band (article : String) (when : Condition) (fee : Nat) : FeeNorm where
  norm := { source := zjn article, scope := fun s => when.Holds (appeals.read s),
            deontic := .duty fun _ c => c = fee }
  when := when
  out := fee
  applies_iff _ := ⟨fun h => h.1, fun h => ⟨h, fun _ he => nomatch he⟩⟩
  deontic_eq := rfl

def tacF : FeeNorm := band "čl. 108 st. 1 tač. f" (.and (ge 800001) (le 9000000)) 1125000
def tacG : FeeNorm := band "čl. 108 st. 1 tač. g" (ge 9000000) 1500000

/-- The search on the two norms finds the same point the schedule search found. -/
theorem norms_overlaps : checkOverlaps (schedule _ appeals [tacF, tacG]) =
    .found [([9000000], "čl. 108 st. 1 tač. f", "čl. 108 st. 1 tač. g"),
            ([9000000], "čl. 108 st. 1 tač. g", "čl. 108 st. 1 tač. f")] := by decide

/-- The grid point as a situation: an appeal in a procurement estimated at exactly 9.000.000 KM. -/
theorem collide : Collide tacF.norm tacG.norm ⟨9000000⟩ :=
  (collide_iff tacF tacG _).2 ⟨by decide, by decide, rfl⟩

/-- Crossing bands of one act: neither is narrower, no clause orders them. -/
theorem genuine : GenuineConflictAt tacF.norm tacG.norm ⟨9000000⟩ := by
  refine ⟨collide, unsettled_within_act_of_incomparable rfl ?_ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · exact fun h => absurd (h.1 ⟨800001⟩
      (show (Condition.and (ge 800001) (le 9000000)).Holds (appeals.read ⟨800001⟩) by decide))
      (show ¬ (ge 9000000).Holds (appeals.read ⟨800001⟩) by decide)
  · exact fun h => absurd (h.1 ⟨9000001⟩ (show (ge 9000000).Holds (appeals.read ⟨9000001⟩) by decide))
      (show ¬ (Condition.and (ge 800001) (le 9000000)).Holds (appeals.read ⟨9000001⟩) by decide)

theorem conflict : GenuineConflict tacF.norm tacG.norm := ⟨_, genuine⟩

end BihLaw.Benchmark.Bih0075
