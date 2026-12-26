import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZoo879

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zoo-879.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o obligacionim odnosima čl. 879 st. 4 and 5: what the traveller who withdraws after an essential change of the programme gets back.

* act: Zakon o obligacionim odnosima, Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11; jurisdiction `fbih`, rank `law`;
  version: SFRJ text to 57/89 (ekavian edition of a Serbian Government body) with FBiH 29/03 and 42/11; the articles RBiH 2/92 and 13/93 or SRJ 31/93 reworded are left out of the corpus.
* situation: A traveller who withdraws because the organiser made essential changes to the travel programme, by the time of the change and whether it had a justified reason.
* measures: .
* feature `unjustified` (yes/no): the change had no justified reason (čl. 879 st. 4: "Ako su u programu putovanja izvršene bitne izmene bez opravdanog razloga, organizator putovanja mora u celini vratiti ono što je primio od putnika koji je zbog toga odustao od putovanja.").
* feature `during` (yes/no): the change was made while the contract was being performed (čl. 879 st. 5: "Ako su bitne izmene u programu učinjene za vreme izvršavanja ugovora, putnik u slučaju odustanka snosi samo stvarne troškove ostvarenih usluga.").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the article names no case in which the traveller withdraws after a justified change made before the journey; čl. 877 and 878 deal with withdrawals in general, so a gap here would be no gap of the act.
* reading: St. 4 names no time and st. 5 no reason, so each is read as covering both values of what it does not name.
* reading: To get everything back and to bear the costs of the services provided exclude each other whenever some service was provided.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZoo879

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the change had no justified reason (čl. 879 st. 4: "Ako su u programu putovanja izvršene bitne izmene bez opravdanog razloga, organizator putovanja mora u celini vratiti ono što je primio od putnika koji je zbog toga odustao od putovanja.") -/
  unjustified : Bool
  /-- the change was made while the contract was being performed (čl. 879 st. 5: "Ako su bitne izmene u programu učinjene za vreme izvršavanja ugovora, putnik u slučaju odustanka snosi samo stvarne troškove ostvarenih usluga.") -/
  during : Bool
  deriving DecidableEq, Repr

/-- unjustified = false, during = false -/
def a0 : Features := ⟨false, false⟩
/-- unjustified = false, during = true -/
def a1 : Features := ⟨false, true⟩
/-- unjustified = true, during = false -/
def a2 : Features := ⟨true, false⟩
/-- unjustified = true, during = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- what the traveller bears. -/
inductive Outcome where
  /-- mora u celini vratiti -/
  | refund
  /-- snosi samo stvarne troškove ostvarenih usluga -/
  | costs
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 879 st. 4, its own conditions: "Ako su u programu putovanja izvršene bitne izmene bez opravdanog razloga, organizator putovanja mora u celini vratiti ono što je primio od putnika koji je zbog toga odustao od putovanja." -/
def c879_4 : FRule Features Outcome :=
  ⟨"čl. 879 st. 4", [⟨fun f => decide (f.unjustified = true), .always⟩], Outcome.refund⟩
def g879_4 : FRule Features Outcome := c879_4
/-- čl. 879 st. 5, its own conditions: "Ako su bitne izmene u programu učinjene za vreme izvršavanja ugovora, putnik u slučaju odustanka snosi samo stvarne troškove ostvarenih usluga." -/
def c879_5 : FRule Features Outcome :=
  ⟨"čl. 879 st. 5", [⟨fun f => decide (f.during = true), .always⟩], Outcome.costs⟩
def g879_5 : FRule Features Outcome := c879_5

def rules : List (FRule Features Outcome) :=
  [g879_4, g879_5]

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
    .found [([], "čl. 879 st. 4", "čl. 879 st. 5"),
      ([], "čl. 879 st. 5", "čl. 879 st. 4")] := by decide

theorem text_reach_c879_4 : Text.g879_4.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g879_4.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c879_5 : Text.g879_5.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g879_5.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A traveller who withdraws because the organiser made essential changes to the travel programme, by the time of the change and whether it had a justified reason. -/
structure ProgrammeChange where
  /-- the change had no justified reason -/
  unjustified : Bool
  /-- the change was made while the contract was being performed -/
  during : Bool
  deriving DecidableEq, Repr

/-- The measures of a `ProgrammeChange`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading ProgrammeChange where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `ProgrammeChange`. -/
def feat (s : ProgrammeChange) : Features := ⟨s.unjustified, s.during⟩

/-- čl. 879 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c879_4 : Norm ProgrammeChange Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 879 st. 4") Text.c879_4 []

/-- čl. 879 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c879_5 : Norm ProgrammeChange Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 879 st. 5") Text.c879_5 []

theorem collide_c879_4_c879_5 : Collide n_c879_4 n_c879_5 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 879 st. 4 only, one under čl. 879 st. 5 only): no
priority rule settles the collision. -/
theorem genuine_c879_4_c879_5 : GenuineConflictAt n_c879_4 n_c879_5 ⟨true, true⟩ :=
  ⟨collide_c879_4_c879_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihZoo879
