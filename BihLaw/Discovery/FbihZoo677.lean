import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZoo677

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zoo-677.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o obligacionim odnosima čl. 677 st. 3 and 678: liability of several carriers one after another.

* act: Zakon o obligacionim odnosima, Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11; jurisdiction `fbih`, rank `law`;
  version: SFRJ text to 57/89 (ekavian edition of a Serbian Government body) with FBiH 29/03 and 42/11; the articles RBiH 2/92 and 13/93 or SRJ 31/93 reworded are left out of the corpus.
* situation: Several carriers who carry one consignment one after another, by whether they undertook it by one contract and whether the consignor chose them.
* measures: .
* feature `oneContract` (yes/no): the carriers undertook the carriage by one and the same contract (čl. 677 st. 3: "Isto važi i kad se za izvršenje prevoza neke pošiljke obaveže jednim istim ugovorom više prevozilaca koji će učestvovati u prevozu jedan za drugim.").
* feature `chosen` (yes/no): the carriers were chosen by the consignor (čl. 678: "Kad u izvršenju prevoza iste pošiljke učestvuju jedan za drugim nekoliko prevozilaca koje je odredio pošiljalac, svaki od njih odgovara samo za svoj deo prevoza.").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: carriers neither chosen by the consignor nor bound by one contract fall under čl. 677 st. 1 and 2 (the first carrier stays liable, the second joins by taking over the consignment note); read by hand.
* reading: 'Isto važi' in čl. 677 st. 3 takes over st. 2: each carrier is a party 'sa pravima i dužnostima solidarnog dužnika', liable for the whole.
* reading: That the consignor chose the carriers does not exclude that they bound themselves by one contract; čl. 678 does not say so.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZoo677

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the carriers undertook the carriage by one and the same contract (čl. 677 st. 3: "Isto važi i kad se za izvršenje prevoza neke pošiljke obaveže jednim istim ugovorom više prevozilaca koji će učestvovati u prevozu jedan za drugim.") -/
  oneContract : Bool
  /-- the carriers were chosen by the consignor (čl. 678: "Kad u izvršenju prevoza iste pošiljke učestvuju jedan za drugim nekoliko prevozilaca koje je odredio pošiljalac, svaki od njih odgovara samo za svoj deo prevoza.") -/
  chosen : Bool
  deriving DecidableEq, Repr

/-- oneContract = false, chosen = false -/
def a0 : Features := ⟨false, false⟩
/-- oneContract = false, chosen = true -/
def a1 : Features := ⟨false, true⟩
/-- oneContract = true, chosen = false -/
def a2 : Features := ⟨true, false⟩
/-- oneContract = true, chosen = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- for what each carrier is liable. -/
inductive Outcome where
  /-- Isto važi -/
  | joint
  /-- samo za svoj deo prevoza -/
  | ownPart
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 677 st. 3, its own conditions: "Isto važi i kad se za izvršenje prevoza neke pošiljke obaveže jednim istim ugovorom više prevozilaca koji će učestvovati u prevozu jedan za drugim." -/
def c677_3 : FRule Features Outcome :=
  ⟨"čl. 677 st. 3", [⟨fun f => decide (f.oneContract = true), .always⟩], Outcome.joint⟩
def g677_3 : FRule Features Outcome := c677_3
/-- čl. 678, its own conditions: "Kad u izvršenju prevoza iste pošiljke učestvuju jedan za drugim nekoliko prevozilaca koje je odredio pošiljalac, svaki od njih odgovara samo za svoj deo prevoza." -/
def c678 : FRule Features Outcome :=
  ⟨"čl. 678", [⟨fun f => decide (f.chosen = true), .always⟩], Outcome.ownPart⟩
def g678 : FRule Features Outcome := c678

def rules : List (FRule Features Outcome) :=
  [g677_3, g678]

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
    .found [([], "čl. 677 st. 3", "čl. 678"),
      ([], "čl. 678", "čl. 677 st. 3")] := by decide

theorem text_reach_c677_3 : Text.g677_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g677_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c678 : Text.g678.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g678.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- Several carriers who carry one consignment one after another, by whether they undertook it by one contract and whether the consignor chose them. -/
structure SuccessiveCarriers where
  /-- the carriers undertook the carriage by one and the same contract -/
  oneContract : Bool
  /-- the carriers were chosen by the consignor -/
  chosen : Bool
  deriving DecidableEq, Repr

/-- The measures of a `SuccessiveCarriers`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading SuccessiveCarriers where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `SuccessiveCarriers`. -/
def feat (s : SuccessiveCarriers) : Features := ⟨s.oneContract, s.chosen⟩

/-- čl. 677 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c677_3 : Norm SuccessiveCarriers Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 677 st. 3") Text.c677_3 []

/-- čl. 678, a duty with no exception written elsewhere. -/
abbrev n_c678 : Norm SuccessiveCarriers Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 678") Text.c678 []

theorem collide_c677_3_c678 : Collide n_c677_3 n_c678 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 677 st. 3 only, one under čl. 678 only): no
priority rule settles the collision. -/
theorem genuine_c677_3_c678 : GenuineConflictAt n_c677_3 n_c678 ⟨true, true⟩ :=
  ⟨collide_c677_3_c678, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihZoo677
