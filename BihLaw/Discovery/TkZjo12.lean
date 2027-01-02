import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZjo12

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zjo-12.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Tuzlanski law on gatherings čl. 10 st. 1 and 12: whether a peaceful assembly is reported.

* act: Zakon o javnom okupljanju, Službene novine Tuzlanskog kantona 1/12, 11/15; jurisdiction `canton-tuzlanski`, rank `law`;
  version: Službene novine Tuzlanskog kantona 1/12, 11/15, as read in corpus/.
* situation: A peaceful assembly outside elections, by the kinds freed from the report.
* measures: .
* feature `poziv` (yes/no): uobičajeni sastanak u zatvorenom prostoru po pozivu (čl. 12 st. 1 tač. a: "na kojima pristup imaju osobe po pozivu").
* feature `org` (yes/no): okupljanje stranke ili sindikata u zatvorenom prostoru (čl. 12 st. 1 tač. b: "koja se održavaju u zatvorenom prostoru").
* feature `sam` (yes/no): protest pojedinca (čl. 12 st. 3: "protesti pojedinaca").
* feature `neorg` (yes/no): neorganizirano okupljanje (čl. 8 st. 3: "Mirna okupljanja iz stavka (2)").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* gap domain: every peaceful assembly outside elections (čl. 10 st. 1: "dužan je prijaviti").
* reading: The general duty is the rule of every assembly; each freed kind is a narrower case.
* reading: Assemblies in elections (st. 2) follow the Izborni zakon BiH, another act. St. 4 orders the organiser to tell the police when special security measures are needed: another duty, with its own fine, not the report of this schedule.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZjo12

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnom okupljanju (Službene novine Tuzlanskog kantona 1/12, 11/15). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Tuzlanskog kantona 1/12, 11/15", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- uobičajeni sastanak u zatvorenom prostoru po pozivu (čl. 12 st. 1 tač. a: "na kojima pristup imaju osobe po pozivu") -/
  poziv : Bool
  /-- okupljanje stranke ili sindikata u zatvorenom prostoru (čl. 12 st. 1 tač. b: "koja se održavaju u zatvorenom prostoru") -/
  org : Bool
  /-- protest pojedinca (čl. 12 st. 3: "protesti pojedinaca") -/
  sam : Bool
  /-- neorganizirano okupljanje (čl. 8 st. 3: "Mirna okupljanja iz stavka (2)") -/
  neorg : Bool
  deriving DecidableEq, Repr

/-- poziv = false, org = false, sam = false, neorg = false -/
def a0 : Features := ⟨false, false, false, false⟩
/-- poziv = false, org = false, sam = false, neorg = true -/
def a1 : Features := ⟨false, false, false, true⟩
/-- poziv = false, org = false, sam = true, neorg = false -/
def a2 : Features := ⟨false, false, true, false⟩
/-- poziv = false, org = false, sam = true, neorg = true -/
def a3 : Features := ⟨false, false, true, true⟩
/-- poziv = false, org = true, sam = false, neorg = false -/
def a4 : Features := ⟨false, true, false, false⟩
/-- poziv = false, org = true, sam = false, neorg = true -/
def a5 : Features := ⟨false, true, false, true⟩
/-- poziv = false, org = true, sam = true, neorg = false -/
def a6 : Features := ⟨false, true, true, false⟩
/-- poziv = false, org = true, sam = true, neorg = true -/
def a7 : Features := ⟨false, true, true, true⟩
/-- poziv = true, org = false, sam = false, neorg = false -/
def a8 : Features := ⟨true, false, false, false⟩
/-- poziv = true, org = false, sam = false, neorg = true -/
def a9 : Features := ⟨true, false, false, true⟩
/-- poziv = true, org = false, sam = true, neorg = false -/
def a10 : Features := ⟨true, false, true, false⟩
/-- poziv = true, org = false, sam = true, neorg = true -/
def a11 : Features := ⟨true, false, true, true⟩
/-- poziv = true, org = true, sam = false, neorg = false -/
def a12 : Features := ⟨true, true, false, false⟩
/-- poziv = true, org = true, sam = false, neorg = true -/
def a13 : Features := ⟨true, true, false, true⟩
/-- poziv = true, org = true, sam = true, neorg = false -/
def a14 : Features := ⟨true, true, true, false⟩
/-- poziv = true, org = true, sam = true, neorg = true -/
def a15 : Features := ⟨true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- whether it is reported. -/
inductive Outcome where
  /-- dužan je prijaviti -/
  | da
  /-- oslobođene su -/
  | ne
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 10 st. 1, its own conditions: "(1) Organizator ili njegov zastupnik dužan je prijaviti održavanje mirnog okupljanja, sukladno ovom zakonu. Prijava za mirno okupljanje podnosi se policijskoj stanici Ministarstva unutarnjih poslova Tuzlanskog kantona (u daljem tekstu: policijska stanica), u općini na čijem se području mirno okupljanje namjerava održati." -/
def c10_1 : FRule Features Outcome :=
  ⟨"čl. 10 st. 1", [⟨fun _ => true, .always⟩], Outcome.da⟩
def g10_1 : FRule Features Outcome := c10_1
/-- čl. 12 st. 1 tač. a, its own conditions: "a) uobičajeni sastanci ili seminari ili druga slična okupljanja, koja se održavaju u zatvorenom prostoru, na kojima pristup imaju osobe po pozivu;" -/
def c12_1_a : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 tač. a", [⟨fun f => decide (f.poziv = true), .always⟩], Outcome.ne⟩
def g12_1_a : FRule Features Outcome := c12_1_a
/-- čl. 12 st. 1 tač. b, its own conditions: "b) uobičajena okupljanja, sastanci, tribine, okrugli stolovi ili okupljanja registriranih političkih stranaka, sindikalna okupljanja, koja se održavaju u zatvorenom prostoru." -/
def c12_1_b : FRule Features Outcome :=
  ⟨"čl. 12 st. 1 tač. b", [⟨fun f => decide (f.org = true), .always⟩], Outcome.ne⟩
def g12_1_b : FRule Features Outcome := c12_1_b
/-- čl. 12 st. 3, its own conditions: "(3) Ne prijavljuju se protesti pojedinaca." -/
def c12_3 : FRule Features Outcome :=
  ⟨"čl. 12 st. 3", [⟨fun f => decide (f.sam = true), .always⟩], Outcome.ne⟩
def g12_3 : FRule Features Outcome := c12_3
/-- čl. 8 st. 3, its own conditions: "(3) Mirna okupljanja iz stavka (2) ovog članka, ne prijavljuju se." -/
def c8_3 : FRule Features Outcome :=
  ⟨"čl. 8 st. 3", [⟨fun f => decide (f.neorg = true), .always⟩], Outcome.ne⟩
def g8_3 : FRule Features Outcome := c8_3

def rules : List (FRule Features Outcome) :=
  [g10_1, g12_1_a, g12_1_b, g12_3, g8_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every peaceful assembly outside elections. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 10 st. 1", "čl. 8 st. 3"),
      ([], "čl. 8 st. 3", "čl. 10 st. 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 3"),
      ([], "čl. 12 st. 3", "čl. 10 st. 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 3"),
      ([], "čl. 10 st. 1", "čl. 8 st. 3"),
      ([], "čl. 12 st. 3", "čl. 10 st. 1"),
      ([], "čl. 8 st. 3", "čl. 10 st. 1")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 1 tač. b", "čl. 10 st. 1")] := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 10 st. 1", "čl. 8 st. 3"),
      ([], "čl. 12 st. 1 tač. b", "čl. 10 st. 1"),
      ([], "čl. 8 st. 3", "čl. 10 st. 1")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 10 st. 1", "čl. 12 st. 3"),
      ([], "čl. 12 st. 1 tač. b", "čl. 10 st. 1"),
      ([], "čl. 12 st. 3", "čl. 10 st. 1")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 10 st. 1", "čl. 12 st. 3"),
      ([], "čl. 10 st. 1", "čl. 8 st. 3"),
      ([], "čl. 12 st. 1 tač. b", "čl. 10 st. 1"),
      ([], "čl. 12 st. 3", "čl. 10 st. 1"),
      ([], "čl. 8 st. 3", "čl. 10 st. 1")] := by decide

/-- Text, a8: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 12 st. 1 tač. a", "čl. 10 st. 1")] := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 10 st. 1", "čl. 8 st. 3"),
      ([], "čl. 12 st. 1 tač. a", "čl. 10 st. 1"),
      ([], "čl. 8 st. 3", "čl. 10 st. 1")] := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 10 st. 1", "čl. 12 st. 3"),
      ([], "čl. 12 st. 1 tač. a", "čl. 10 st. 1"),
      ([], "čl. 12 st. 3", "čl. 10 st. 1")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 10 st. 1", "čl. 12 st. 3"),
      ([], "čl. 10 st. 1", "čl. 8 st. 3"),
      ([], "čl. 12 st. 1 tač. a", "čl. 10 st. 1"),
      ([], "čl. 12 st. 3", "čl. 10 st. 1"),
      ([], "čl. 8 st. 3", "čl. 10 st. 1")] := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 10 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 12 st. 1 tač. a", "čl. 10 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 10 st. 1")] := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 10 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 10 st. 1", "čl. 8 st. 3"),
      ([], "čl. 12 st. 1 tač. a", "čl. 10 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 10 st. 1"),
      ([], "čl. 8 st. 3", "čl. 10 st. 1")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 10 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 10 st. 1", "čl. 12 st. 3"),
      ([], "čl. 12 st. 1 tač. a", "čl. 10 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 10 st. 1"),
      ([], "čl. 12 st. 3", "čl. 10 st. 1")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 10 st. 1", "čl. 12 st. 1 tač. a"),
      ([], "čl. 10 st. 1", "čl. 12 st. 1 tač. b"),
      ([], "čl. 10 st. 1", "čl. 12 st. 3"),
      ([], "čl. 10 st. 1", "čl. 8 st. 3"),
      ([], "čl. 12 st. 1 tač. a", "čl. 10 st. 1"),
      ([], "čl. 12 st. 1 tač. b", "čl. 10 st. 1"),
      ([], "čl. 12 st. 3", "čl. 10 st. 1"),
      ([], "čl. 8 st. 3", "čl. 10 st. 1")] := by decide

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

/-- Text, a6: every value of the domain has an outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .none := by decide

/-- Text, a7: every value of the domain has an outcome. -/
theorem text_gaps_7 : checkGaps (Text.schedule.at a7) Text.domain = .none := by decide

/-- Text, a8: every value of the domain has an outcome. -/
theorem text_gaps_8 : checkGaps (Text.schedule.at a8) Text.domain = .none := by decide

/-- Text, a9: every value of the domain has an outcome. -/
theorem text_gaps_9 : checkGaps (Text.schedule.at a9) Text.domain = .none := by decide

/-- Text, a10: every value of the domain has an outcome. -/
theorem text_gaps_10 : checkGaps (Text.schedule.at a10) Text.domain = .none := by decide

/-- Text, a11: every value of the domain has an outcome. -/
theorem text_gaps_11 : checkGaps (Text.schedule.at a11) Text.domain = .none := by decide

/-- Text, a12: every value of the domain has an outcome. -/
theorem text_gaps_12 : checkGaps (Text.schedule.at a12) Text.domain = .none := by decide

/-- Text, a13: every value of the domain has an outcome. -/
theorem text_gaps_13 : checkGaps (Text.schedule.at a13) Text.domain = .none := by decide

/-- Text, a14: every value of the domain has an outcome. -/
theorem text_gaps_14 : checkGaps (Text.schedule.at a14) Text.domain = .none := by decide

/-- Text, a15: every value of the domain has an outcome. -/
theorem text_gaps_15 : checkGaps (Text.schedule.at a15) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c10_1 : Text.g10_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_1_a : Text.g12_1_a.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1_a.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_1_b : Text.g12_1_b.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1_b.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_3 : Text.g12_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_3 : Text.g8_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A peaceful assembly outside elections, by the kinds freed from the report. -/
structure Assembly where
  /-- uobičajeni sastanak u zatvorenom prostoru po pozivu -/
  poziv : Bool
  /-- okupljanje stranke ili sindikata u zatvorenom prostoru -/
  org : Bool
  /-- protest pojedinca -/
  sam : Bool
  /-- neorganizirano okupljanje -/
  neorg : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Assembly`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Assembly where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Assembly`. -/
def feat (s : Assembly) : Features := ⟨s.poziv, s.org, s.sam, s.neorg⟩

/-- čl. 10 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c10_1 : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 st. 1") Text.c10_1 []

/-- čl. 8 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c8_3 : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 8 st. 3") Text.c8_3 []

/-- čl. 12 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c12_3 : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 3") Text.c12_3 []

/-- čl. 12 st. 1 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c12_1_b : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1 tač. b") Text.c12_1_b []

/-- čl. 12 st. 1 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c12_1_a : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1 tač. a") Text.c12_1_a []

theorem collide_c10_1_c8_3 : Collide n_c10_1 n_c8_3 ⟨false, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 8 st. 3 is strictly narrower than čl. 10 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c10_1_c8_3 : Settled n_c8_3 n_c10_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c10_1_c8_3 : ¬ GenuineConflict n_c10_1 n_c8_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c10_1_c8_3)

theorem collide_c10_1_c12_3 : Collide n_c10_1 n_c12_3 ⟨false, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 12 st. 3 is strictly narrower than čl. 10 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c10_1_c12_3 : Settled n_c12_3 n_c10_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c10_1_c12_3 : ¬ GenuineConflict n_c10_1 n_c12_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c10_1_c12_3)

theorem collide_c10_1_c12_1_b : Collide n_c10_1 n_c12_1_b ⟨false, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 12 st. 1 tač. b is strictly narrower than čl. 10 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c10_1_c12_1_b : Settled n_c12_1_b n_c10_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c10_1_c12_1_b : ¬ GenuineConflict n_c10_1 n_c12_1_b :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c10_1_c12_1_b)

theorem collide_c10_1_c12_1_a : Collide n_c10_1 n_c12_1_a ⟨true, false, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 12 st. 1 tač. a is strictly narrower than čl. 10 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c10_1_c12_1_a : Settled n_c12_1_a n_c10_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c10_1_c12_1_a : ¬ GenuineConflict n_c10_1 n_c12_1_a :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c10_1_c12_1_a)

end BihLaw.Discovery.TkZjo12
