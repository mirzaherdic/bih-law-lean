import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsKzSloboda

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-kz-sloboda.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Krivični zakonik čl. 142 and 143: imprisonment for kidnapping and unlawful deprivation of liberty, by length, purpose and outcome.

* act: Krivični zakonik Republike Srpske, Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23; jurisdiction `rs`, rank `law`;
  version: 64/17 with every amending act to 78/26 and the court decisions applied here (no official consolidated text).
* situation: An unlawful deprivation of liberty of an adult by one private person, by its length in days, its purpose and whether the victim died of it.
* measures: trajanje lišenja slobode (dan; čl. 143 st. 3: "trajalo duže od petnaest dana").
* feature `coerce` (yes/no): namjera iznude ili prinude (čl. 142 st. 1: "u namjeri da od njega ili drugog lica iznudi novac").
* feature `death` (yes/no): smrt lica (čl. 143 st. 4: "nastupila smrt lica").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every unlawful deprivation of liberty (čl. 143 st. 1: "Ko drugog protivpravno zatvori, drži zatvorenog ili mu na drugi način protivpravno oduzme ili ograniči slobodu kretanja").
* reading: The outcome is the penalty band as printed, without a fine beside it. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: Kidnapping (čl. 142) adds the purpose of extortion or coercion to the deprivation of liberty of čl. 143.
* not modelled (unsupported): čl. 142 st. 3, "zadržano duže od petnaest dana": its range is printed in st. 2 only (one to ten years); read by hand beside čl. 143 st. 3.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsKzSloboda

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- namjera iznude ili prinude (čl. 142 st. 1: "u namjeri da od njega ili drugog lica iznudi novac") -/
  coerce : Bool
  /-- smrt lica (čl. 143 st. 4: "nastupila smrt lica") -/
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

/-- the range of imprisonment laid down. -/
inductive Outcome where
  /-- kaznom zatvora od jedne do osam godina -/
  | y1to8
  /-- kaznom zatvora od dvije do petnaest godina -/
  | y2to15
  /-- kaznom zatvora do jedne godine -/
  | upto1
  /-- kaznom zatvora od jedne do pet godina -/
  | y1to5
  /-- kaznom zatvora od dvije do dvanaest godina -/
  | y2to12
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje lišenja slobode", unit := "dan" }]

/-- čl. 142 st. 1, its own conditions: "Ko silom, prijetnjom, obmanom ili na drugi način odvede ili zadrži neko lice u namjeri da od njega ili drugog lica iznudi novac ili neku drugu imovinsku korist ili da njega ili koga drugog prinudi da nešto učini, ne učini ili trpi, kazniće se kaznom zatvora od jedne do osam godina." -/
def c142_1 : FRule Features Outcome :=
  ⟨"čl. 142 st. 1", [⟨fun f => decide (f.coerce = true), .always⟩], Outcome.y1to8⟩
def g142_1 : FRule Features Outcome := c142_1
/-- čl. 142 st. 4, its own conditions: "Ako je usljed djela iz st. 1, 2. i 3. ovog člana nastupila smrt otetog lica, učinilac će se kazniti kaznom zatvora od dvije do petnaest godina." -/
def c142_4 : FRule Features Outcome :=
  ⟨"čl. 142 st. 4", [⟨fun f => decide (f.coerce = true) && decide (f.death = true), .always⟩], Outcome.y2to15⟩
def g142_4 : FRule Features Outcome := c142_4
/-- čl. 143 st. 1, its own conditions: "Ko drugog protivpravno zatvori, drži zatvorenog ili mu na drugi način protivpravno oduzme ili ograniči slobodu kretanja, kazniće se novčanom kaznom ili kaznom zatvora do jedne godine." -/
def c143_1 : FRule Features Outcome :=
  ⟨"čl. 143 st. 1", [⟨fun _ => true, .always⟩], Outcome.upto1⟩
def g143_1 : FRule Features Outcome := c143_1
/-- čl. 143 st. 3, its own conditions: "Ako je protivpravno lišenje slobode iz st. 1. i 2. ovog člana učinjeno prema djetetu, ili je trajalo duže od petnaest dana, ili je izvršeno na svirep način, ili je licu koje je protivpravno lišeno slobode usljed toga teško narušeno zdravlje ili su nastupile druge teške posljedice, učinilac će se kazniti kaznom zatvora od jedne do pet godina." -/
def c143_3 : FRule Features Outcome :=
  ⟨"čl. 143 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .gt 15 "dan"))⟩], Outcome.y1to5⟩
def g143_3 : FRule Features Outcome := c143_3
/-- čl. 143 st. 4, its own conditions: "Ako je usljed djela iz st. 1, 2. i 3. ovog člana nastupila smrt lica koje je bilo protivpravno lišeno slobode, učinilac će se kazniti kaznom zatvora od dvije do dvanaest godina." -/
def c143_4 : FRule Features Outcome :=
  ⟨"čl. 143 st. 4", [⟨fun f => decide (f.death = true), .always⟩], Outcome.y2to12⟩
def g143_4 : FRule Features Outcome := c143_4

def rules : List (FRule Features Outcome) :=
  [g142_1, g142_4, g143_1, g143_3, g143_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every unlawful deprivation of liberty. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([16], "čl. 143 st. 1", "čl. 143 st. 3"),
      ([16], "čl. 143 st. 3", "čl. 143 st. 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 143 st. 1", "čl. 143 st. 4"),
      ([0], "čl. 143 st. 4", "čl. 143 st. 1"),
      ([16], "čl. 143 st. 1", "čl. 143 st. 3"),
      ([16], "čl. 143 st. 1", "čl. 143 st. 4"),
      ([16], "čl. 143 st. 3", "čl. 143 st. 1"),
      ([16], "čl. 143 st. 3", "čl. 143 st. 4"),
      ([16], "čl. 143 st. 4", "čl. 143 st. 1"),
      ([16], "čl. 143 st. 4", "čl. 143 st. 3")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([0], "čl. 142 st. 1", "čl. 143 st. 1"),
      ([0], "čl. 143 st. 1", "čl. 142 st. 1"),
      ([16], "čl. 142 st. 1", "čl. 143 st. 1"),
      ([16], "čl. 142 st. 1", "čl. 143 st. 3"),
      ([16], "čl. 143 st. 1", "čl. 142 st. 1"),
      ([16], "čl. 143 st. 1", "čl. 143 st. 3"),
      ([16], "čl. 143 st. 3", "čl. 142 st. 1"),
      ([16], "čl. 143 st. 3", "čl. 143 st. 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([0], "čl. 142 st. 1", "čl. 142 st. 4"),
      ([0], "čl. 142 st. 1", "čl. 143 st. 1"),
      ([0], "čl. 142 st. 1", "čl. 143 st. 4"),
      ([0], "čl. 142 st. 4", "čl. 142 st. 1"),
      ([0], "čl. 142 st. 4", "čl. 143 st. 1"),
      ([0], "čl. 142 st. 4", "čl. 143 st. 4"),
      ([0], "čl. 143 st. 1", "čl. 142 st. 1"),
      ([0], "čl. 143 st. 1", "čl. 142 st. 4"),
      ([0], "čl. 143 st. 1", "čl. 143 st. 4"),
      ([0], "čl. 143 st. 4", "čl. 142 st. 1"),
      ([0], "čl. 143 st. 4", "čl. 142 st. 4"),
      ([0], "čl. 143 st. 4", "čl. 143 st. 1"),
      ([16], "čl. 142 st. 1", "čl. 142 st. 4"),
      ([16], "čl. 142 st. 1", "čl. 143 st. 1"),
      ([16], "čl. 142 st. 1", "čl. 143 st. 3"),
      ([16], "čl. 142 st. 1", "čl. 143 st. 4"),
      ([16], "čl. 142 st. 4", "čl. 142 st. 1"),
      ([16], "čl. 142 st. 4", "čl. 143 st. 1"),
      ([16], "čl. 142 st. 4", "čl. 143 st. 3"),
      ([16], "čl. 142 st. 4", "čl. 143 st. 4"),
      ([16], "čl. 143 st. 1", "čl. 142 st. 1"),
      ([16], "čl. 143 st. 1", "čl. 142 st. 4"),
      ([16], "čl. 143 st. 1", "čl. 143 st. 3"),
      ([16], "čl. 143 st. 1", "čl. 143 st. 4"),
      ([16], "čl. 143 st. 3", "čl. 142 st. 1"),
      ([16], "čl. 143 st. 3", "čl. 142 st. 4"),
      ([16], "čl. 143 st. 3", "čl. 143 st. 1"),
      ([16], "čl. 143 st. 3", "čl. 143 st. 4"),
      ([16], "čl. 143 st. 4", "čl. 142 st. 1"),
      ([16], "čl. 143 st. 4", "čl. 142 st. 4"),
      ([16], "čl. 143 st. 4", "čl. 143 st. 1"),
      ([16], "čl. 143 st. 4", "čl. 143 st. 3")] := by decide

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

theorem text_reach_c142_1 : Text.g142_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g142_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c142_4 : Text.g142_4.Holds a3 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g142_4.cond a3) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c143_1 : Text.g143_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g143_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c143_3 : Text.g143_3.Holds a0 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g143_3.cond a0) = .found [[16]] by decide)
    (List.Mem.head _)

theorem text_reach_c143_4 : Text.g143_4.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g143_4.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An unlawful deprivation of liberty of an adult by one private person, by its length in days, its purpose and whether the victim died of it. -/
structure Deprivation where
  /-- namjera iznude ili prinude -/
  coerce : Bool
  /-- smrt lica -/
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

/-- čl. 143 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c143_1 : Norm Deprivation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 143 st. 1") Text.c143_1 []

/-- čl. 143 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c143_3 : Norm Deprivation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 143 st. 3") Text.c143_3 []

/-- čl. 143 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c143_4 : Norm Deprivation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 143 st. 4") Text.c143_4 []

/-- čl. 142 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c142_1 : Norm Deprivation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 142 st. 1") Text.c142_1 []

/-- čl. 142 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c142_4 : Norm Deprivation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 142 st. 4") Text.c142_4 []

theorem collide_c143_1_c143_3 : Collide n_c143_1 n_c143_3 ⟨false, false, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 143 st. 3 is strictly narrower than čl. 143 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c143_1_c143_3 : Settled n_c143_3 n_c143_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c143_1_c143_3 : ¬ GenuineConflict n_c143_1 n_c143_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c143_1_c143_3)

theorem collide_c143_1_c143_4 : Collide n_c143_1 n_c143_4 ⟨false, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 143 st. 4 is strictly narrower than čl. 143 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c143_1_c143_4 : Settled n_c143_4 n_c143_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c143_1_c143_4 : ¬ GenuineConflict n_c143_1 n_c143_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c143_1_c143_4)

theorem collide_c143_3_c143_4 : Collide n_c143_3 n_c143_4 ⟨false, true, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 143 st. 3 only, one under čl. 143 st. 4 only): no
priority rule settles the collision. -/
theorem genuine_c143_3_c143_4 : GenuineConflictAt n_c143_3 n_c143_4 ⟨false, true, 16⟩ :=
  ⟨collide_c143_3_c143_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, 16⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c142_1_c143_1 : Collide n_c142_1 n_c143_1 ⟨true, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 142 st. 1 is strictly narrower than čl. 143 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c142_1_c143_1 : Settled n_c142_1 n_c143_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c142_1_c143_1 : ¬ GenuineConflict n_c142_1 n_c143_1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c142_1_c143_1)

theorem collide_c142_1_c143_3 : Collide n_c142_1 n_c143_3 ⟨true, false, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 142 st. 1 only, one under čl. 143 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c142_1_c143_3 : GenuineConflictAt n_c142_1 n_c143_3 ⟨true, false, 16⟩ :=
  ⟨collide_c142_1_c143_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, 16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c142_1_c142_4 : Collide n_c142_1 n_c142_4 ⟨true, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 142 st. 4 is strictly narrower than čl. 142 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c142_1_c142_4 : Settled n_c142_4 n_c142_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c142_1_c142_4 : ¬ GenuineConflict n_c142_1 n_c142_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c142_1_c142_4)

theorem collide_c142_1_c143_4 : Collide n_c142_1 n_c143_4 ⟨true, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 142 st. 1 only, one under čl. 143 st. 4 only): no
priority rule settles the collision. -/
theorem genuine_c142_1_c143_4 : GenuineConflictAt n_c142_1 n_c143_4 ⟨true, true, 0⟩ :=
  ⟨collide_c142_1_c143_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c142_4_c143_1 : Collide n_c142_4 n_c143_1 ⟨true, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 142 st. 4 is strictly narrower than čl. 143 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c142_4_c143_1 : Settled n_c142_4 n_c143_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c142_4_c143_1 : ¬ GenuineConflict n_c142_4 n_c143_1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c142_4_c143_1)

theorem collide_c142_4_c143_4 : Collide n_c142_4 n_c143_4 ⟨true, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 142 st. 4 is strictly narrower than čl. 143 st. 4 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c142_4_c143_4 : Settled n_c142_4 n_c143_4 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c142_4_c143_4 : ¬ GenuineConflict n_c142_4 n_c143_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c142_4_c143_4)

theorem collide_c142_4_c143_3 : Collide n_c142_4 n_c143_3 ⟨true, true, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 142 st. 4 only, one under čl. 143 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c142_4_c143_3 : GenuineConflictAt n_c142_4 n_c143_3 ⟨true, true, 16⟩ :=
  ⟨collide_c142_4_c143_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, true, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, 16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.RsKzSloboda
