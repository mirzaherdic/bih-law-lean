import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZadv73

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zadv-73.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o advokaturi čl. 43, 73, 86 and 99: which bar association decides that a lawyer, legal associate or trainee is deleted.

* act: Zakon o advokaturi Federacije Bosne i Hercegovine, Službene novine Federacije BiH 1/25; jurisdiction `fbih`, rank `law`;
  version: 1/25 as adopted (Parliament's text, not compared with the gazette pages).
* situation: The end of the status of a person entered in a register of the Bar Association, by the kind of person.
* measures: .
* feature `status` (`lawyer` (advokatske djelatnosti), `associate` (Advokatski stručni saradnici), `trainee` (advokatskog pripravnika)): svojstvo upisane osobe (čl. 99 st. 1 tač. d: "donosi odluke o sticanju i prestanku prava na obavljanje advokatske djelatnosti, djelatnosti advokatskog stručnog saradnika i advokatskog pripravnika").
* the search runs once per feature assignment (3, `assignments`), each a threshold grid.
* gap domain: the end of the status of every lawyer, legal associate and trainee (čl. 99 st. 1 tač. d: "donosi odluke o sticanju i prestanku prava na obavljanje advokatske djelatnosti, djelatnosti advokatskog stručnog saradnika i advokatskog pripravnika").
* reading: The decision on the end of the right (čl. 43, 99) and the decision on deletion (čl. 73, 86) are taken as one decision, as čl. 43 st. 2 does for lawyers.
* reading: Čl. 73 st. 2 speaks of the deletion of st. 1, which is that of legal associates.
* reading: Čl. 86 st. 3 covers two grounds only (the bar exam passed, two years run out); the grounds are not modelled, so its collision stands for those grounds.
* not modelled (unsupported): čl. 42 st. 6, "shodno se primjenjuju i na advokatske stručne saradnike i advokatske pripravnike": a reference 'shodno': whether the deletion by the regional bar association (st. 3) carries over to associates is a question of interpretation; read by hand.
* not modelled (unsupported): čl. 43 st. 2, "Advokatska komora je ovlaštena neposredno donijeti rješenje": a power in default of the regional body, an exception by its own words.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZadv73

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o advokaturi Federacije Bosne i Hercegovine (Službene novine Federacije BiH 1/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o advokaturi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/25", article }

/-- svojstvo upisane osobe (čl. 99 st. 1 tač. d: "donosi odluke o sticanju i prestanku prava na obavljanje advokatske djelatnosti, djelatnosti advokatskog stručnog saradnika i advokatskog pripravnika"). -/
inductive Status73 where
  /-- advokatske djelatnosti (čl. 43 st. 1) -/
  | lawyer
  /-- Advokatski stručni saradnici (čl. 73 st. 1) -/
  | associate
  /-- advokatskog pripravnika (čl. 86 st. 3) -/
  | trainee
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- svojstvo upisane osobe (čl. 99 st. 1 tač. d: "donosi odluke o sticanju i prestanku prava na obavljanje advokatske djelatnosti, djelatnosti advokatskog stručnog saradnika i advokatskog pripravnika") -/
  status : Status73
  deriving DecidableEq, Repr

/-- status = lawyer -/
def a0 : Features := ⟨.lawyer⟩
/-- status = associate -/
def a1 : Features := ⟨.associate⟩
/-- status = trainee -/
def a2 : Features := ⟨.trainee⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the body that decides. -/
inductive Outcome where
  /-- Regionalna komora -/
  | regional
  /-- Advokatska komora -/
  | central
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 99 st. 1 tač. d, its own conditions: "donosi odluke o sticanju i prestanku prava na obavljanje advokatske djelatnosti, djelatnosti advokatskog stručnog saradnika i advokatskog pripravnika" -/
def c99_1_d : FRule Features Outcome :=
  ⟨"čl. 99 st. 1 tač. d", [⟨fun _ => true, .always⟩], Outcome.regional⟩
def g99_1_d : FRule Features Outcome := c99_1_d
/-- čl. 43 st. 1, its own conditions: "O prestanku prava na obavljanje advokatske djelatnosti odluku donosi nadležni organ regionalne komore" -/
def c43_1 : FRule Features Outcome :=
  ⟨"čl. 43 st. 1", [⟨fun f => decide (f.status = .lawyer), .always⟩], Outcome.regional⟩
def g43_1 : FRule Features Outcome := c43_1
/-- čl. 73 st. 2, its own conditions: "Rješenje o brisanju iz stava (1) ovog člana donosi nadležni organ Advokatske komore." -/
def c73_2 : FRule Features Outcome :=
  ⟨"čl. 73 st. 2", [⟨fun f => decide (f.status = .associate), .always⟩], Outcome.central⟩
def g73_2 : FRule Features Outcome := c73_2
/-- čl. 86 st. 3, its own conditions: "Advokatska komora donosi rješenje o brisanju advokatskog pripravnika iz Imenika advokatskih pripravnika" -/
def c86_3 : FRule Features Outcome :=
  ⟨"čl. 86 st. 3", [⟨fun f => decide (f.status = .trainee), .always⟩], Outcome.central⟩
def g86_3 : FRule Features Outcome := c86_3

def rules : List (FRule Features Outcome) :=
  [g99_1_d, g43_1, g73_2, g86_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: the end of the status of every lawyer, legal associate and trainee. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 99 st. 1 tač. d", "čl. 73 st. 2"),
      ([], "čl. 73 st. 2", "čl. 99 st. 1 tač. d")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 99 st. 1 tač. d", "čl. 86 st. 3"),
      ([], "čl. 86 st. 3", "čl. 99 st. 1 tač. d")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c99_1_d : Text.g99_1_d.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g99_1_d.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c43_1 : Text.g43_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g43_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c73_2 : Text.g73_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g73_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c86_3 : Text.g86_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g86_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The end of the status of a person entered in a register of the Bar Association, by the kind of person. -/
structure Deletion where
  /-- svojstvo upisane osobe -/
  status : Status73
  deriving DecidableEq, Repr

/-- The measures of a `Deletion`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Deletion where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.lawyer⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Deletion`. -/
def feat (s : Deletion) : Features := ⟨s.status⟩

/-- čl. 99 st. 1 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c99_1_d : Norm Deletion Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 99 st. 1 tač. d") Text.c99_1_d []

/-- čl. 73 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c73_2 : Norm Deletion Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 73 st. 2") Text.c73_2 []

/-- čl. 86 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c86_3 : Norm Deletion Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 86 st. 3") Text.c86_3 []

theorem collide_c99_1_d_c73_2 : Collide n_c99_1_d n_c73_2 ⟨.associate⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 73 st. 2 is strictly narrower than čl. 99 st. 1 tač. d for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c99_1_d_c73_2 : Settled n_c73_2 n_c99_1_d :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.lawyer⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c99_1_d_c73_2 : ¬ GenuineConflict n_c99_1_d n_c73_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c99_1_d_c73_2)

theorem collide_c99_1_d_c86_3 : Collide n_c99_1_d n_c86_3 ⟨.trainee⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 86 st. 3 is strictly narrower than čl. 99 st. 1 tač. d for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c99_1_d_c86_3 : Settled n_c86_3 n_c99_1_d :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.lawyer⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c99_1_d_c86_3 : ¬ GenuineConflict n_c99_1_d n_c86_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c99_1_d_c86_3)

end BihLaw.Discovery.FbihZadv73
