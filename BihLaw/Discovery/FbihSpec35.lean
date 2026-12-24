import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihSpec35

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-spec-35.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o specijalizacijama čl. 35 st. 1–3 and 5: what follows a specialist examination that was not passed, by the attempt and by whether the candidate stayed away or gave up without a justified reason.

* act: Pravilnik o specijalizacijama i subspecijalizacijama zdravstvenih radnika i zdravstvenih saradnika, Službene novine Federacije BiH 75/20, 99/21, 53/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: 75/20 with 53/26 and 84/26; of 99/21 only čl. 45b and 45c (its čl. 1 and čl. 45a were not available).
* situation: A specialist or subspecialist examination the candidate did not pass, by the attempt (first, second, third) and by whether the candidate did not come or gave up without a justified reason.
* measures: .
* feature `attempt` (`first` (prvi put), `second` (drugi put), `third` (nakon ponovljenog roka iz stava (2))): izlazak na ispit po redu (čl. 35 st. 1: "Kandidat koji nije položio specijalistički, odnosno subspecijalistički ispit prvi put").
* feature `stayedAway` (yes/no): ne pristupi ispitu ili odustane bez opravdanog razloga (čl. 35 st. 5: "Ako kandidat ne pristupi polaganju specijalističkog, odnosno subspecijalističkog ispita ili odustane od započetog ispita bez opravdanog razloga").
* the search runs once per feature assignment (6, `assignments`), each a threshold grid.
* gap domain: every specialist examination that was not passed, on the first, second or third attempt (čl. 35 st. 1: "Kandidat koji nije položio specijalistički, odnosno subspecijalistički ispit prvi put").
* reading: The third attempt is the examination taken in the repeated time limit of st. 2; čl. 35 orders no fourth.
* reading: The next step is one of two: the examination again within at most 90 days (st. 1, 2, 5), or first at least 90 days of additional training (st. 3), after which the examination is taken (čl. 26 st. 1). Since the training comes before the examination and fills at least the whole limit of st. 5, the two exclude each other (Outcomes.exact).
* reading: St. 1 and 2 are permissions of the candidate ('može') and st. 5 a duty ('mora'); they lead to the same step, so the grid's reading of all as fixed outcomes makes no collision among them.
* reading: A stay away or withdrawal without a justified reason counts as a failure of that attempt (st. 5 'smatra se da ispit taj put nije položio'), so st. 1 to 3 cover it too.
* not modelled (unsupported): čl. 35 st. 4, "Troškove dodatnog specijalizantskog, odnosno subspecijalizantskog staža iz stava (3) ovog člana snosi podnositelj zahtjeva": who bears the costs is another outcome than the candidate's next step; compared with čl. 38 st. 3 and čl. 39 st. 2 by reading.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihSpec35

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o specijalizacijama i subspecijalizacijama zdravstvenih radnika i zdravstvenih saradnika (Službene novine Federacije BiH 75/20, 99/21, 53/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o specijalizacijama i subspecijalizacijama zdravstvenih radnika i zdravstvenih saradnika",
    gazette := "Službene novine Federacije BiH 75/20, 99/21, 53/26, 84/26", article }

/-- izlazak na ispit po redu (čl. 35 st. 1: "Kandidat koji nije položio specijalistički, odnosno subspecijalistički ispit prvi put"). -/
inductive Attempt where
  /-- prvi put (čl. 35 st. 1) -/
  | first
  /-- drugi put (čl. 35 st. 2) -/
  | second
  /-- nakon ponovljenog roka iz stava (2) (čl. 35 st. 3) -/
  | third
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- izlazak na ispit po redu (čl. 35 st. 1: "Kandidat koji nije položio specijalistički, odnosno subspecijalistički ispit prvi put") -/
  attempt : Attempt
  /-- ne pristupi ispitu ili odustane bez opravdanog razloga (čl. 35 st. 5: "Ako kandidat ne pristupi polaganju specijalističkog, odnosno subspecijalističkog ispita ili odustane od započetog ispita bez opravdanog razloga") -/
  stayedAway : Bool
  deriving DecidableEq, Repr

/-- attempt = first, stayedAway = false -/
def a0 : Features := ⟨.first, false⟩
/-- attempt = first, stayedAway = true -/
def a1 : Features := ⟨.first, true⟩
/-- attempt = second, stayedAway = false -/
def a2 : Features := ⟨.second, false⟩
/-- attempt = second, stayedAway = true -/
def a3 : Features := ⟨.second, true⟩
/-- attempt = third, stayedAway = false -/
def a4 : Features := ⟨.third, false⟩
/-- attempt = third, stayedAway = true -/
def a5 : Features := ⟨.third, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- what the candidate does next. -/
inductive Outcome where
  /-- ponoviti -/
  | examAgain
  /-- upućuje se na ponovno obavljanje specijalizantskog, odnosno subspecijalizantskog staža -/
  | trainingAgain
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 35 st. 1, its own conditions: "Kandidat koji nije položio specijalistički, odnosno subspecijalistički ispit prvi put, može ga ponoviti u roku koji zapisnički utvrdi ispitna komisija" -/
def c35_1 : FRule Features Outcome :=
  ⟨"čl. 35 st. 1", [⟨fun f => decide (f.attempt = .first), .always⟩], Outcome.examAgain⟩
def g35_1 : FRule Features Outcome := c35_1
/-- čl. 35 st. 2, its own conditions: "Ako kandidat ne položi ispit drugi put, može ga još jednom ponoviti kroz daljih 90 dana." -/
def c35_2 : FRule Features Outcome :=
  ⟨"čl. 35 st. 2", [⟨fun f => decide (f.attempt = .second), .always⟩], Outcome.examAgain⟩
def g35_2 : FRule Features Outcome := c35_2
/-- čl. 35 st. 3, its own conditions: "Ako niti nakon ponovljenog roka iz stava (2) ovog člana, kandidat ne položi ispit, upućuje se na ponovno obavljanje specijalizantskog, odnosno subspecijalizantskog staža" -/
def c35_3 : FRule Features Outcome :=
  ⟨"čl. 35 st. 3", [⟨fun f => decide (f.attempt = .third), .always⟩], Outcome.trainingAgain⟩
def g35_3 : FRule Features Outcome := c35_3
/-- čl. 35 st. 5, its own conditions: "Ako kandidat ne pristupi polaganju specijalističkog, odnosno subspecijalističkog ispita ili odustane od započetog ispita bez opravdanog razloga, smatra se da ispit taj put nije položio i mora ga ponoviti u roku koji odredi ispitna komisija, a koji ne smije biti duži od 90 dana." -/
def c35_5 : FRule Features Outcome :=
  ⟨"čl. 35 st. 5", [⟨fun f => decide (f.stayedAway = true), .always⟩], Outcome.examAgain⟩
def g35_5 : FRule Features Outcome := c35_5

def rules : List (FRule Features Outcome) :=
  [g35_1, g35_2, g35_3, g35_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every specialist examination that was not passed, on the first, second or third attempt. -/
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
    .found [([], "čl. 35 st. 3", "čl. 35 st. 5"),
      ([], "čl. 35 st. 5", "čl. 35 st. 3")] := by decide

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

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c35_1 : Text.g35_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g35_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c35_2 : Text.g35_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g35_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c35_3 : Text.g35_3.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g35_3.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c35_5 : Text.g35_5.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g35_5.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A specialist or subspecialist examination the candidate did not pass, by the attempt (first, second, third) and by whether the candidate did not come or gave up without a justified reason. -/
structure FailedExam where
  /-- izlazak na ispit po redu -/
  attempt : Attempt
  /-- ne pristupi ispitu ili odustane bez opravdanog razloga -/
  stayedAway : Bool
  deriving DecidableEq, Repr

/-- The measures of a `FailedExam`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading FailedExam where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.first, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `FailedExam`. -/
def feat (s : FailedExam) : Features := ⟨s.attempt, s.stayedAway⟩

/-- čl. 35 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c35_3 : Norm FailedExam Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 35 st. 3") Text.c35_3 []

/-- čl. 35 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c35_5 : Norm FailedExam Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 35 st. 5") Text.c35_5 []

theorem collide_c35_3_c35_5 : Collide n_c35_3 n_c35_5 ⟨.third, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 35 st. 3 only, one under čl. 35 st. 5 only): no
priority rule settles the collision. -/
theorem genuine_c35_3_c35_5 : GenuineConflictAt n_c35_3 n_c35_5 ⟨.third, true⟩ :=
  ⟨collide_c35_3_c35_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.third, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.first, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihSpec35
