import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsPosn16

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-posn-16.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Pravilnik o osnovama standarda i normativa zdravstvene zaštite čl. 16 st. 1, 5, 9: insured persons per dental team, by age.

* act: Правилник о основама стандарда и норматива здравствене заштите из обавезног здравственог осигурања, Službeni glasnik Republike Srpske 48/24; jurisdiction `rs`, rank `bylaw`;
  version: 48/24 as published (no amendment in the corpus).
* situation: An insured person, by age in years, as counted into the population one dental team serves.
* measures: узраст осигураног лица (godina; čl. 16 st. 9: "осигураних лица од 18 и више година").
* gap domain: every insured person: st. 1, 5 and 9 divide the insured into age groups, each with its dental team (čl. 16 st. 9: "Стоматолошку здравствену заштиту осигураних лица од 18 и више година обезбјеђује један радни тим на 18.000 осигураних лица ове популационе групе.").
* reading: The words are put on the grid as printed, 'од X до Y' inclusive at both ends, so age 18 lies in st. 5 and st. 9. Read as reaching the age ('до осамнаест' until the 18th birthday), the groups meet without an overlap.
* reading: The outcome is a staffing ratio for a population group, not a treatment of one person: a person counted in two groups does not stop either ratio from being met. A raw collision here has to be reread against that.
* not modelled (not a case): čl. 16 st. 13, "Ортодонцију за дјецу до 18 година обезбјеђује један радни тим за 18.000 осигураних лица ове популационе групе.": another service (orthodontics) with its own team.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsPosn16

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Правилник о основама стандарда и норматива здравствене заштите из обавезног здравственог осигурања (Službeni glasnik Republike Srpske 48/24). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о основама стандарда и норматива здравствене заштите из обавезног здравственог осигурања",
    gazette := "Službeni glasnik Republike Srpske 48/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- insured persons of the population group per dental team. -/
inductive Outcome where
  /-- 2.500 осигураних лица -/
  | n2500
  /-- 18.000 осигураних лица -/
  | n18000
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "узраст осигураног лица", unit := "godina" }]

/-- čl. 16 st. 1, its own conditions: "Стоматолошку здравствену заштиту дјеце до навршених седам година обезбјеђује један радни тим на 2.500 осигураних лица ове популационе групе." -/
def c16_1 : FRule Features Outcome :=
  ⟨"čl. 16 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 7 "godina"))⟩], Outcome.n2500⟩
def g16_1 : FRule Features Outcome := c16_1
/-- čl. 16 st. 5, its own conditions: "Стоматолошку здравствену заштиту дјеце од седам до осамнаест година обезбјеђује један радни тим на 2.500 осигураних лица ове популационе групе." -/
def c16_5 : FRule Features Outcome :=
  ⟨"čl. 16 st. 5", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 7 "godina")) (.atom (.cmp 0 .le 18 "godina")))⟩], Outcome.n2500⟩
def g16_5 : FRule Features Outcome := c16_5
/-- čl. 16 st. 9, its own conditions: "Стоматолошку здравствену заштиту осигураних лица од 18 и више година обезбјеђује један радни тим на 18.000 осигураних лица ове популационе групе." -/
def c16_9 : FRule Features Outcome :=
  ⟨"čl. 16 st. 9", [⟨fun _ => true, (.atom (.cmp 0 .ge 18 "godina"))⟩], Outcome.n18000⟩
def g16_9 : FRule Features Outcome := c16_9

def rules : List (FRule Features Outcome) :=
  [g16_1, g16_5, g16_9]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every insured person: st. 1, 5 and 9 divide the insured into age groups, each with its dental team. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([18], "čl. 16 st. 5", "čl. 16 st. 9"),
      ([18], "čl. 16 st. 9", "čl. 16 st. 5")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c16_1 : Text.g16_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_5 : Text.g16_5.Holds a0 (Logic.vecFun [7]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_5.cond a0) = .found [[7]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_9 : Text.g16_9.Holds a0 (Logic.vecFun [18]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_9.cond a0) = .found [[18]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An insured person, by age in years, as counted into the population one dental team serves. -/
structure InsuredPerson where
  /-- узраст осигураног лица, in godina -/
  age : Nat
  deriving DecidableEq, Repr

/-- The measures of a `InsuredPerson`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading InsuredPerson where
  measures := Text.measures
  read s _ := s.age
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `InsuredPerson`. -/
def feat (s : InsuredPerson) : Features := ⟨⟩

/-- čl. 16 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c16_5 : Norm InsuredPerson Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16 st. 5") Text.c16_5 []

/-- čl. 16 st. 9, a duty with no exception written elsewhere. -/
abbrev n_c16_9 : Norm InsuredPerson Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16 st. 9") Text.c16_9 []

theorem collide_c16_5_c16_9 : Collide n_c16_5 n_c16_9 ⟨18⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 16 st. 5 only, one under čl. 16 st. 9 only): no
priority rule settles the collision. -/
theorem genuine_c16_5_c16_9 : GenuineConflictAt n_c16_5 n_c16_9 ⟨18⟩ :=
  ⟨collide_c16_5_c16_9, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨7⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨19⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.RsPosn16
