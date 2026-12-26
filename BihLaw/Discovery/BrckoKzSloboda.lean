import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoKzSloboda

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-kz-sloboda.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Krivični zakon čl. 176 and 177: imprisonment for unlawful deprivation of liberty, by its length, purpose and outcome.

* act: Krivični zakon Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24; jurisdiction `brcko`, rank `law`;
  version: 19/20 (consolidated by the Assembly's Legislative Commission) with 3/24 and 14/24 applied here.
* situation: An unlawful deprivation of liberty of an adult by one private person, by its length in days, its purpose and whether the victim died of it.
* measures: trajanje lišenja slobode (dan; čl. 176 st. 2: "trajalo duže od trideset dana").
* feature `coerce` (yes/no): cilj prisiljavanja (čl. 177 st. 1: "s ciljem da njega ili koga drugog prisili da što učini, ne učini ili trpi").
* feature `death` (yes/no): smrt osobe (čl. 176 st. 3: "izgubilo život").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every unlawful deprivation of liberty (čl. 176 st. 1: "Ko drugoga protivpravno zatvori, drži zatvorena ili mu na drugi način protivpravno oduzme slobodu kretanja,").
* reading: Two different ranges are different outcomes (Outcomes.exact): the grid says only that the ranges differ. Whether a sentence exists that fits both (3–10 years fits 1–10 and 3–12) is read afterwards from the ranges, not searched.
* reading: čl. 177 st. 1 adds the purpose of coercion to the act of čl. 176 st. 1, čl. 176 st. 2 and 3 add length and death: st. 1 of čl. 176 is narrower than none, and the other two cross with čl. 177.
* not modelled (unsupported): čl. 177 st. 2, "Ko krivično djelo iz stava 1 ovoga člana učini prema djetetu": a child, a threat to kill the hostage or a group: outside the situation type (one to ten years).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoKzSloboda

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- cilj prisiljavanja (čl. 177 st. 1: "s ciljem da njega ili koga drugog prisili da što učini, ne učini ili trpi") -/
  coerce : Bool
  /-- smrt osobe (čl. 176 st. 3: "izgubilo život") -/
  death : Bool
  deriving DecidableEq, Repr

/-- coerce = false, death = false -/
def a0 : Features := ⟨false, false⟩
/-- coerce = false, death = true -/
def a1 : Features := ⟨false, true⟩
/-- coerce = true, death = false -/
def a2 : Features := ⟨true, false⟩
/-- coerce = true, death = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the range of imprisonment laid down for the act. -/
inductive Outcome where
  /-- novčanom kaznom ili kaznom zatvora do tri godine. -/
  | upto3
  /-- od dvije do osam godina. -/
  | p2_8
  /-- najmanje pet godina. -/
  | p5
  /-- od šest mjeseci do pet godina. -/
  | m6_5
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje lišenja slobode", unit := "dan" }]

/-- čl. 176 st. 1, its own conditions: "Ko drugoga protivpravno zatvori, drži zatvorena ili mu na drugi način protivpravno oduzme slobodu kretanja, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine." -/
def c176_1 : FRule Features Outcome :=
  ⟨"čl. 176 st. 1", [⟨fun _ => true, .always⟩], Outcome.upto3⟩
def g176_1 : FRule Features Outcome := c176_1
/-- čl. 176 st. 2, its own conditions: "Ako je protivpravno oduzimanje slobode trajalo duže od trideset dana ili je počinjeno na svirep način ili je licu kome je protivpravno oduzeta sloboda zbog toga teško narušeno zdravlje ili su nastupile druge teške posljedice, učinilac će se kazniti kaznom zatvora od dvije do osam godina." -/
def c176_2 : FRule Features Outcome :=
  ⟨"čl. 176 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "dan"))⟩], Outcome.p2_8⟩
def g176_2 : FRule Features Outcome := c176_2
/-- čl. 176 st. 3, its own conditions: "Ako je zbog krivičnog djela iz stava 1 ovoga člana lice kome je protivpravno oduzeta sloboda izgubilo život, učinilac će se kazniti kaznom zatvora najmanje pet godina." -/
def c176_3 : FRule Features Outcome :=
  ⟨"čl. 176 st. 3", [⟨fun f => decide (f.death = true), .always⟩], Outcome.p5⟩
def g176_3 : FRule Features Outcome := c176_3
/-- čl. 177 st. 1, its own conditions: "Ko drugog protivpravno zatvori, drži zatvorena ili mu na drugi način oduzme ili ograniči slobodu kretanja s ciljem da njega ili koga drugog prisili da što učini, ne učini ili trpi, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c177_1 : FRule Features Outcome :=
  ⟨"čl. 177 st. 1", [⟨fun f => decide (f.coerce = true), .always⟩], Outcome.m6_5⟩
def g177_1 : FRule Features Outcome := c177_1

def rules : List (FRule Features Outcome) :=
  [g176_1, g176_2, g176_3, g177_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every unlawful deprivation of liberty. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([31], "čl. 176 st. 1", "čl. 176 st. 2"),
      ([31], "čl. 176 st. 2", "čl. 176 st. 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 176 st. 1", "čl. 176 st. 3"),
      ([0], "čl. 176 st. 3", "čl. 176 st. 1"),
      ([31], "čl. 176 st. 1", "čl. 176 st. 2"),
      ([31], "čl. 176 st. 1", "čl. 176 st. 3"),
      ([31], "čl. 176 st. 2", "čl. 176 st. 1"),
      ([31], "čl. 176 st. 2", "čl. 176 st. 3"),
      ([31], "čl. 176 st. 3", "čl. 176 st. 1"),
      ([31], "čl. 176 st. 3", "čl. 176 st. 2")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([0], "čl. 176 st. 1", "čl. 177 st. 1"),
      ([0], "čl. 177 st. 1", "čl. 176 st. 1"),
      ([31], "čl. 176 st. 1", "čl. 176 st. 2"),
      ([31], "čl. 176 st. 1", "čl. 177 st. 1"),
      ([31], "čl. 176 st. 2", "čl. 176 st. 1"),
      ([31], "čl. 176 st. 2", "čl. 177 st. 1"),
      ([31], "čl. 177 st. 1", "čl. 176 st. 1"),
      ([31], "čl. 177 st. 1", "čl. 176 st. 2")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([0], "čl. 176 st. 1", "čl. 176 st. 3"),
      ([0], "čl. 176 st. 1", "čl. 177 st. 1"),
      ([0], "čl. 176 st. 3", "čl. 176 st. 1"),
      ([0], "čl. 176 st. 3", "čl. 177 st. 1"),
      ([0], "čl. 177 st. 1", "čl. 176 st. 1"),
      ([0], "čl. 177 st. 1", "čl. 176 st. 3"),
      ([31], "čl. 176 st. 1", "čl. 176 st. 2"),
      ([31], "čl. 176 st. 1", "čl. 176 st. 3"),
      ([31], "čl. 176 st. 1", "čl. 177 st. 1"),
      ([31], "čl. 176 st. 2", "čl. 176 st. 1"),
      ([31], "čl. 176 st. 2", "čl. 176 st. 3"),
      ([31], "čl. 176 st. 2", "čl. 177 st. 1"),
      ([31], "čl. 176 st. 3", "čl. 176 st. 1"),
      ([31], "čl. 176 st. 3", "čl. 176 st. 2"),
      ([31], "čl. 176 st. 3", "čl. 177 st. 1"),
      ([31], "čl. 177 st. 1", "čl. 176 st. 1"),
      ([31], "čl. 177 st. 1", "čl. 176 st. 2"),
      ([31], "čl. 177 st. 1", "čl. 176 st. 3")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c176_1 : Text.g176_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g176_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c176_2 : Text.g176_2.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g176_2.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

theorem text_reach_c176_3 : Text.g176_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g176_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c177_1 : Text.g177_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g177_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An unlawful deprivation of liberty of an adult by one private person, by its length in days, its purpose and whether the victim died of it. -/
structure Deprivation where
  /-- cilj prisiljavanja -/
  coerce : Bool
  /-- smrt osobe -/
  death : Bool
  /-- trajanje lišenja slobode, in dan -/
  days : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Deprivation`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Deprivation where
  measures := Text.measures
  read s _ := s.days
  build x := ⟨false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Deprivation`. -/
def feat (s : Deprivation) : Features := ⟨s.coerce, s.death⟩

/-- čl. 176 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c176_1 : Norm Deprivation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 176 st. 1") Text.c176_1 []

/-- čl. 176 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c176_2 : Norm Deprivation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 176 st. 2") Text.c176_2 []

/-- čl. 176 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c176_3 : Norm Deprivation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 176 st. 3") Text.c176_3 []

/-- čl. 177 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c177_1 : Norm Deprivation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 177 st. 1") Text.c177_1 []

theorem collide_c176_1_c176_2 : Collide n_c176_1 n_c176_2 ⟨false, false, 31⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 176 st. 2 is strictly narrower than čl. 176 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c176_1_c176_2 : Settled n_c176_2 n_c176_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c176_1_c176_2 : ¬ GenuineConflict n_c176_1 n_c176_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c176_1_c176_2)

theorem collide_c176_1_c176_3 : Collide n_c176_1 n_c176_3 ⟨false, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 176 st. 3 is strictly narrower than čl. 176 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c176_1_c176_3 : Settled n_c176_3 n_c176_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c176_1_c176_3 : ¬ GenuineConflict n_c176_1 n_c176_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c176_1_c176_3)

theorem collide_c176_2_c176_3 : Collide n_c176_2 n_c176_3 ⟨false, true, 31⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 176 st. 2 only, one under čl. 176 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c176_2_c176_3 : GenuineConflictAt n_c176_2 n_c176_3 ⟨false, true, 31⟩ :=
  ⟨collide_c176_2_c176_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, 31⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c176_1_c177_1 : Collide n_c176_1 n_c177_1 ⟨true, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 177 st. 1 is strictly narrower than čl. 176 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c176_1_c177_1 : Settled n_c177_1 n_c176_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c176_1_c177_1 : ¬ GenuineConflict n_c176_1 n_c177_1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c176_1_c177_1)

theorem collide_c176_2_c177_1 : Collide n_c176_2 n_c177_1 ⟨true, false, 31⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 176 st. 2 only, one under čl. 177 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c176_2_c177_1 : GenuineConflictAt n_c176_2 n_c177_1 ⟨true, false, 31⟩ :=
  ⟨collide_c176_2_c177_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, 31⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c176_3_c177_1 : Collide n_c176_3 n_c177_1 ⟨true, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 176 st. 3 only, one under čl. 177 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c176_3_c177_1 : GenuineConflictAt n_c176_3 n_c177_1 ⟨true, true, 0⟩ :=
  ⟨collide_c176_3_c177_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BrckoKzSloboda
