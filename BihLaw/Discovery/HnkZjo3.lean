import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.HnkZjo3

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/hnk-zjo-3.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Hercegovačko-neretvanski law on gatherings čl. 3: whether a gathering is reported.

* act: Zakon o javnom okupljanju, Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08; jurisdiction `canton-hercegovacko-neretvanski`, rank `law`;
  version: Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08, as read in corpus/.
* situation: A public gathering, by whether it is one of the seven kinds that are not reported.
* measures: .
* feature `vrsta` (`obred` (vjerski obredi), `svecanost` (uobičajene narodne svečanosti), `pogreb` (uobičajene pogrebne povorke), `sastanak` (na kojima pristup nije svakome dopušten), `sindikat` (pitanja sindikalnog organizovanja), `kultura` (uobičajena okupljanja kulturno-zabavnog i sportskog karaktera), `stranka` (registrovanih političkih stranaka i udruženja građana), `drugo` (Javno okupljanje)): vrsta okupljanja (čl. 3 st. 2: "Ne prijavljuju se slijedeća javna okupljanja").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* gap domain: every public gathering (čl. 3 st. 1: "Javno okupljanje mora se prijaviti").
* reading: St. 1 is the general rule; each item is a narrower case, and the items overlap with the same result.
* reading: The seven kinds are written as one list with a residual value, one kind per gathering: a gathering of two freed kinds is freed by both, so nothing is lost.
* reading: The approval for foreigners of čl. 12 is another step than the report and no part of the schedule.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.HnkZjo3

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnom okupljanju (Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08", article }

/-- vrsta okupljanja (čl. 3 st. 2: "Ne prijavljuju se slijedeća javna okupljanja"). -/
inductive GatheringKind where
  /-- vjerski obredi (čl. 3 st. 2 tač. 1) -/
  | obred
  /-- uobičajene narodne svečanosti (čl. 3 st. 2 tač. 2) -/
  | svecanost
  /-- uobičajene pogrebne povorke (čl. 3 st. 2 tač. 3) -/
  | pogreb
  /-- na kojima pristup nije svakome dopušten (čl. 3 st. 2 tač. 4) -/
  | sastanak
  /-- pitanja sindikalnog organizovanja (čl. 3 st. 2 tač. 5) -/
  | sindikat
  /-- uobičajena okupljanja kulturno-zabavnog i sportskog karaktera (čl. 3 st. 2 tač. 6) -/
  | kultura
  /-- registrovanih političkih stranaka i udruženja građana (čl. 3 st. 2 tač. 7) -/
  | stranka
  /-- Javno okupljanje (čl. 3 st. 1) -/
  | drugo
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta okupljanja (čl. 3 st. 2: "Ne prijavljuju se slijedeća javna okupljanja") -/
  vrsta : GatheringKind
  deriving DecidableEq, Repr

/-- vrsta = obred -/
def a0 : Features := ⟨.obred⟩
/-- vrsta = svecanost -/
def a1 : Features := ⟨.svecanost⟩
/-- vrsta = pogreb -/
def a2 : Features := ⟨.pogreb⟩
/-- vrsta = sastanak -/
def a3 : Features := ⟨.sastanak⟩
/-- vrsta = sindikat -/
def a4 : Features := ⟨.sindikat⟩
/-- vrsta = kultura -/
def a5 : Features := ⟨.kultura⟩
/-- vrsta = stranka -/
def a6 : Features := ⟨.stranka⟩
/-- vrsta = drugo -/
def a7 : Features := ⟨.drugo⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether it is reported. -/
inductive Outcome where
  /-- mora se prijaviti -/
  | da
  /-- Ne prijavljuju se -/
  | ne
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 3 st. 1, its own conditions: "Javno okupljanje mora se prijaviti, a prijava mora stići nadležnoj policijskoj upravi (u daljem tekstu: policijska uprava), najkasnije 72 sata prije početka njegovog održavanja." -/
def c3_1 : FRule Features Outcome :=
  ⟨"čl. 3 st. 1", [⟨fun _ => true, .always⟩], Outcome.da⟩
def g3_1 : FRule Features Outcome := c3_1
/-- čl. 3 st. 2 tač. 1, its own conditions: "1) vjerski obredi koji se održavaju u prostorijama ili prostoru koji služi u vjerske svrhe i vjerski obredi koji se na zahtjev vjernika obavljaju u vezi sa porodičnim ili drugim sličnim vjerskim obredima i običajima;" -/
def c3_2_1 : FRule Features Outcome :=
  ⟨"čl. 3 st. 2 tač. 1", [⟨fun f => decide (f.vrsta = .obred), .always⟩], Outcome.ne⟩
def g3_2_1 : FRule Features Outcome := c3_2_1
/-- čl. 3 st. 2 tač. 2, its own conditions: "2) uobičajene narodne svečanosti;" -/
def c3_2_2 : FRule Features Outcome :=
  ⟨"čl. 3 st. 2 tač. 2", [⟨fun f => decide (f.vrsta = .svecanost), .always⟩], Outcome.ne⟩
def g3_2_2 : FRule Features Outcome := c3_2_2
/-- čl. 3 st. 2 tač. 3, its own conditions: "3) uobičajene pogrebne povorke;" -/
def c3_2_3 : FRule Features Outcome :=
  ⟨"čl. 3 st. 2 tač. 3", [⟨fun f => decide (f.vrsta = .pogreb), .always⟩], Outcome.ne⟩
def g3_2_3 : FRule Features Outcome := c3_2_3
/-- čl. 3 st. 2 tač. 4, its own conditions: "4) uobičajeni sastanci i seminari i druga slična okupljanja koja se održavaju u zatvorenom prostoru i na kojima pristup nije svakome dopušten;" -/
def c3_2_4 : FRule Features Outcome :=
  ⟨"čl. 3 st. 2 tač. 4", [⟨fun f => decide (f.vrsta = .sastanak), .always⟩], Outcome.ne⟩
def g3_2_4 : FRule Features Outcome := c3_2_4
/-- čl. 3 st. 2 tač. 5, its own conditions: "5) okupljanja koja se održavaju u prostorijama koje nisu otvorene za javnost ako se na njima razmatraju pitanja sindikalnog organizovanja, odnosno pitanja zaštite privrednih i socijalnih interesa članova sindikalnih organizacija;" -/
def c3_2_5 : FRule Features Outcome :=
  ⟨"čl. 3 st. 2 tač. 5", [⟨fun f => decide (f.vrsta = .sindikat), .always⟩], Outcome.ne⟩
def g3_2_5 : FRule Features Outcome := c3_2_5
/-- čl. 3 st. 2 tač. 6, its own conditions: "6) uobičajena okupljanja kulturno-zabavnog i sportskog karaktera koje organizator u okviru svoje redovne djelatnosti priređuje u zatvorenim prostorima koji su namijenjeni u te svrhe;" -/
def c3_2_6 : FRule Features Outcome :=
  ⟨"čl. 3 st. 2 tač. 6", [⟨fun f => decide (f.vrsta = .kultura), .always⟩], Outcome.ne⟩
def g3_2_6 : FRule Features Outcome := c3_2_6
/-- čl. 3 st. 2 tač. 7, its own conditions: "7) uobičajeni sastanci i okrugli stolovi registrovanih političkih stranaka i udruženja građana, koji se održavaju u zatvorenom prostoru." -/
def c3_2_7 : FRule Features Outcome :=
  ⟨"čl. 3 st. 2 tač. 7", [⟨fun f => decide (f.vrsta = .stranka), .always⟩], Outcome.ne⟩
def g3_2_7 : FRule Features Outcome := c3_2_7

def rules : List (FRule Features Outcome) :=
  [g3_1, g3_2_1, g3_2_2, g3_2_3, g3_2_4, g3_2_5, g3_2_6, g3_2_7]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every public gathering. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([], "čl. 3 st. 1", "čl. 3 st. 2 tač. 1"),
      ([], "čl. 3 st. 2 tač. 1", "čl. 3 st. 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 3 st. 1", "čl. 3 st. 2 tač. 2"),
      ([], "čl. 3 st. 2 tač. 2", "čl. 3 st. 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 3 st. 1", "čl. 3 st. 2 tač. 3"),
      ([], "čl. 3 st. 2 tač. 3", "čl. 3 st. 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 3 st. 1", "čl. 3 st. 2 tač. 4"),
      ([], "čl. 3 st. 2 tač. 4", "čl. 3 st. 1")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([], "čl. 3 st. 1", "čl. 3 st. 2 tač. 5"),
      ([], "čl. 3 st. 2 tač. 5", "čl. 3 st. 1")] := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 3 st. 1", "čl. 3 st. 2 tač. 6"),
      ([], "čl. 3 st. 2 tač. 6", "čl. 3 st. 1")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 3 st. 1", "čl. 3 st. 2 tač. 7"),
      ([], "čl. 3 st. 2 tač. 7", "čl. 3 st. 1")] := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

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

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c3_1 : Text.g3_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g3_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c3_2_1 : Text.g3_2_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g3_2_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c3_2_2 : Text.g3_2_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g3_2_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c3_2_3 : Text.g3_2_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g3_2_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c3_2_4 : Text.g3_2_4.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g3_2_4.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c3_2_5 : Text.g3_2_5.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g3_2_5.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c3_2_6 : Text.g3_2_6.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g3_2_6.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c3_2_7 : Text.g3_2_7.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g3_2_7.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A public gathering, by whether it is one of the seven kinds that are not reported. -/
structure Gathering where
  /-- vrsta okupljanja -/
  vrsta : GatheringKind
  deriving DecidableEq, Repr

/-- The measures of a `Gathering`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Gathering where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.obred⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Gathering`. -/
def feat (s : Gathering) : Features := ⟨s.vrsta⟩

/-- čl. 3 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c3_1 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 3 st. 1") Text.c3_1 []

/-- čl. 3 st. 2 tač. 1, a duty with no exception written elsewhere. -/
abbrev n_c3_2_1 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 3 st. 2 tač. 1") Text.c3_2_1 []

/-- čl. 3 st. 2 tač. 2, a duty with no exception written elsewhere. -/
abbrev n_c3_2_2 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 3 st. 2 tač. 2") Text.c3_2_2 []

/-- čl. 3 st. 2 tač. 3, a duty with no exception written elsewhere. -/
abbrev n_c3_2_3 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 3 st. 2 tač. 3") Text.c3_2_3 []

/-- čl. 3 st. 2 tač. 4, a duty with no exception written elsewhere. -/
abbrev n_c3_2_4 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 3 st. 2 tač. 4") Text.c3_2_4 []

/-- čl. 3 st. 2 tač. 5, a duty with no exception written elsewhere. -/
abbrev n_c3_2_5 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 3 st. 2 tač. 5") Text.c3_2_5 []

/-- čl. 3 st. 2 tač. 6, a duty with no exception written elsewhere. -/
abbrev n_c3_2_6 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 3 st. 2 tač. 6") Text.c3_2_6 []

/-- čl. 3 st. 2 tač. 7, a duty with no exception written elsewhere. -/
abbrev n_c3_2_7 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 3 st. 2 tač. 7") Text.c3_2_7 []

theorem collide_c3_1_c3_2_1 : Collide n_c3_1 n_c3_2_1 ⟨.obred⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 3 st. 2 tač. 1 is strictly narrower than čl. 3 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c3_1_c3_2_1 : Settled n_c3_2_1 n_c3_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.svecanost⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c3_1_c3_2_1 : ¬ GenuineConflict n_c3_1 n_c3_2_1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c3_1_c3_2_1)

theorem collide_c3_1_c3_2_2 : Collide n_c3_1 n_c3_2_2 ⟨.svecanost⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 3 st. 2 tač. 2 is strictly narrower than čl. 3 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c3_1_c3_2_2 : Settled n_c3_2_2 n_c3_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.obred⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c3_1_c3_2_2 : ¬ GenuineConflict n_c3_1 n_c3_2_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c3_1_c3_2_2)

theorem collide_c3_1_c3_2_3 : Collide n_c3_1 n_c3_2_3 ⟨.pogreb⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 3 st. 2 tač. 3 is strictly narrower than čl. 3 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c3_1_c3_2_3 : Settled n_c3_2_3 n_c3_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.obred⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c3_1_c3_2_3 : ¬ GenuineConflict n_c3_1 n_c3_2_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c3_1_c3_2_3)

theorem collide_c3_1_c3_2_4 : Collide n_c3_1 n_c3_2_4 ⟨.sastanak⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 3 st. 2 tač. 4 is strictly narrower than čl. 3 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c3_1_c3_2_4 : Settled n_c3_2_4 n_c3_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.obred⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c3_1_c3_2_4 : ¬ GenuineConflict n_c3_1 n_c3_2_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c3_1_c3_2_4)

theorem collide_c3_1_c3_2_5 : Collide n_c3_1 n_c3_2_5 ⟨.sindikat⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 3 st. 2 tač. 5 is strictly narrower than čl. 3 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c3_1_c3_2_5 : Settled n_c3_2_5 n_c3_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.obred⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c3_1_c3_2_5 : ¬ GenuineConflict n_c3_1 n_c3_2_5 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c3_1_c3_2_5)

theorem collide_c3_1_c3_2_6 : Collide n_c3_1 n_c3_2_6 ⟨.kultura⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 3 st. 2 tač. 6 is strictly narrower than čl. 3 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c3_1_c3_2_6 : Settled n_c3_2_6 n_c3_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.obred⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c3_1_c3_2_6 : ¬ GenuineConflict n_c3_1 n_c3_2_6 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c3_1_c3_2_6)

theorem collide_c3_1_c3_2_7 : Collide n_c3_1 n_c3_2_7 ⟨.stranka⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 3 st. 2 tač. 7 is strictly narrower than čl. 3 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c3_1_c3_2_7 : Settled n_c3_2_7 n_c3_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.obred⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c3_1_c3_2_7 : ¬ GenuineConflict n_c3_1 n_c3_2_7 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c3_1_c3_2_7)

end BihLaw.Discovery.HnkZjo3
