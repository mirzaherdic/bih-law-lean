import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPls19

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-pls-19.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH law on the principles of local self-government čl. 19, 20, 21: whether an adopted municipal budget is executed while a procedure about it runs.

* act: Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 49/06, 51/09; jurisdiction `fbih`, rank `law`;
  version: 49/06 with 51/09 applied.
* situation: One adopted budget of a unit of local self-government on a day on which every procedure asked for about it still runs.
* measures: .
* feature `arbitration` (yes/no): arbitration on the budget was asked for and no decision is taken yet (čl. 19 st. 4: "Do donošenja arbitražne odluke budžet se izvršava.").
* feature `unlawful` (yes/no): the other organ asked for a review of the act as unconstitutional or unlawful and was not yet told the outcome (čl. 20 st. 1: "preispita odluku ili akt koji smatra neustavnim ili nezakonitim").
* feature `harmful` (yes/no): the other organ asked for a review of the act as harmful and it has not yet taken place (čl. 21 st. 1: "preispita odluku, ili akt koji smatra štetnim po jednicu lokalne samouprave").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* gap domain: every adopted budget; the case without any procedure has its rule in čl. 18 st. 4 (in force after publication) (čl. 18 st. 4: "Budžet stupa na snagu nakon objavljivanja u službenom glasilu jedinice lokalne samouprave.").
* reading: The budget is a decision of the council (čl. 13 st. 2 alineja 2, čl. 18 st. 1), so čl. 20 and 21 reach it by their words 'odluku ili akt'; neither excepts it.
* reading: The three procedures can run on one day: arbitration is asked for within seven days, a review within three days of the decision; arbitration lasts up to a month, a review up to 30 days or 15 days.
* reading: The case with no procedure pending is no gap: the budget is in force after publication (čl. 18 st. 4) and is executed (čl. 15 st. 1 alineja 5).
* not modelled (unsupported): čl. 20 st. 3, "Kada vijeće, odnosno načelnik/ca potvrdi svoju odluku, odnosno akt, vijeće, odnosno načelnik/ca može u roku od 15 dana pokrenuti postupak preispitivanja odluke, odnosno akta pred nadležnim organom u skladu sa ustavom i zakonom.": a further procedure under other acts; the paragraph says nothing on execution.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPls19

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 49/06, 51/09). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- arbitration on the budget was asked for and no decision is taken yet (čl. 19 st. 4: "Do donošenja arbitražne odluke budžet se izvršava.") -/
  arbitration : Bool
  /-- the other organ asked for a review of the act as unconstitutional or unlawful and was not yet told the outcome (čl. 20 st. 1: "preispita odluku ili akt koji smatra neustavnim ili nezakonitim") -/
  unlawful : Bool
  /-- the other organ asked for a review of the act as harmful and it has not yet taken place (čl. 21 st. 1: "preispita odluku, ili akt koji smatra štetnim po jednicu lokalne samouprave") -/
  harmful : Bool
  deriving DecidableEq, Repr

/-- arbitration = false, unlawful = false, harmful = false -/
def a0 : Features := ⟨false, false, false⟩
/-- arbitration = false, unlawful = false, harmful = true -/
def a1 : Features := ⟨false, false, true⟩
/-- arbitration = false, unlawful = true, harmful = false -/
def a2 : Features := ⟨false, true, false⟩
/-- arbitration = false, unlawful = true, harmful = true -/
def a3 : Features := ⟨false, true, true⟩
/-- arbitration = true, unlawful = false, harmful = false -/
def a4 : Features := ⟨true, false, false⟩
/-- arbitration = true, unlawful = false, harmful = true -/
def a5 : Features := ⟨true, false, true⟩
/-- arbitration = true, unlawful = true, harmful = false -/
def a6 : Features := ⟨true, true, false⟩
/-- arbitration = true, unlawful = true, harmful = true -/
def a7 : Features := ⟨true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- whether the act is executed meanwhile. -/
inductive Outcome where
  /-- budžet se izvršava -/
  | executed
  /-- se taj akt neće izvršiti -/
  | suspended
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 19 st. 4, its own conditions: "Do donošenja arbitražne odluke budžet se izvršava." -/
def c19_4 : FRule Features Outcome :=
  ⟨"čl. 19 st. 4", [⟨fun f => decide (f.arbitration = true), .always⟩], Outcome.executed⟩
def g19_4 : FRule Features Outcome := c19_4
/-- čl. 20 st. 2, its own conditions: "U slučaju iz prethodnog stava nadležni organ dužan je preispitati svoju odluku, odnosno akt u roku od 30 dana i obavijestiti vijeće, odnosno načelnika o svojoj odluci do kada se taj akt neće izvršiti." -/
def c20_2 : FRule Features Outcome :=
  ⟨"čl. 20 st. 2", [⟨fun f => decide (f.unlawful = true), .always⟩], Outcome.suspended⟩
def g20_2 : FRule Features Outcome := c20_2
/-- čl. 21 st. 2, its own conditions: "Organ koji je donio odluku preispitat će je nakon 15 dana do kada se ona ne primjenjuje." -/
def c21_2 : FRule Features Outcome :=
  ⟨"čl. 21 st. 2", [⟨fun f => decide (f.harmful = true), .always⟩], Outcome.suspended⟩
def g21_2 : FRule Features Outcome := c21_2

def rules : List (FRule Features Outcome) :=
  [g19_4, g20_2, g21_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every adopted budget; the case without any procedure has its rule in čl. 18 st. 4 (in force after publication). -/
def domain : Condition := .always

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

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 19 st. 4", "čl. 21 st. 2"),
      ([], "čl. 21 st. 2", "čl. 19 st. 4")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 19 st. 4", "čl. 20 st. 2"),
      ([], "čl. 20 st. 2", "čl. 19 st. 4")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 19 st. 4", "čl. 20 st. 2"),
      ([], "čl. 19 st. 4", "čl. 21 st. 2"),
      ([], "čl. 20 st. 2", "čl. 19 st. 4"),
      ([], "čl. 21 st. 2", "čl. 19 st. 4")] := by decide

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[]] := by decide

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

theorem text_reach_c19_4 : Text.g19_4.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_4.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_2 : Text.g20_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c21_2 : Text.g21_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g21_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One adopted budget of a unit of local self-government on a day on which every procedure asked for about it still runs. -/
structure BudgetUnderReview where
  /-- arbitration on the budget was asked for and no decision is taken yet -/
  arbitration : Bool
  /-- the other organ asked for a review of the act as unconstitutional or unlawful and was not yet told the outcome -/
  unlawful : Bool
  /-- the other organ asked for a review of the act as harmful and it has not yet taken place -/
  harmful : Bool
  deriving DecidableEq, Repr

/-- The measures of a `BudgetUnderReview`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading BudgetUnderReview where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `BudgetUnderReview`. -/
def feat (s : BudgetUnderReview) : Features := ⟨s.arbitration, s.unlawful, s.harmful⟩

/-- čl. 19 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c19_4 : Norm BudgetUnderReview Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 19 st. 4") Text.c19_4 []

/-- čl. 21 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c21_2 : Norm BudgetUnderReview Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 21 st. 2") Text.c21_2 []

/-- čl. 20 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c20_2 : Norm BudgetUnderReview Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 20 st. 2") Text.c20_2 []

theorem collide_c19_4_c21_2 : Collide n_c19_4 n_c21_2 ⟨true, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 19 st. 4 only, one under čl. 21 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c19_4_c21_2 : GenuineConflictAt n_c19_4 n_c21_2 ⟨true, false, true⟩ :=
  ⟨collide_c19_4_c21_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c19_4_c20_2 : Collide n_c19_4 n_c20_2 ⟨true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 19 st. 4 only, one under čl. 20 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c19_4_c20_2 : GenuineConflictAt n_c19_4 n_c20_2 ⟨true, true, false⟩ :=
  ⟨collide_c19_4_c20_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihPls19
