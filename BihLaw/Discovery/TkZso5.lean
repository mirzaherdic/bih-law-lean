import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZso5

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zso-5.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

TK Zakon o srednjem obrazovanju i odgoju čl. 5 st. 6, 8 and čl. 69 st. 1–2: regular pupil or adult learner, by age at enrolment and kind of institution.

* act: Закон о средњем образовању и одгоју, Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25; jurisdiction `canton-tuzlanski`, rank `law`;
  version: 10/20 (consolidated text) with the amendments to 18/25 applied (not an official consolidated text as a whole).
* situation: A person who has finished primary school and enrols, by age in completed years and by the institution enrolled in.
* measures: starost u momentu upisa (godina; čl. 5 st. 6: "у моменту уписа у први разред школе није старије од 17 година").
* feature `place` (`ordinary` (први разред школе), `special` (школу за ученике са посебним образовним потребама), `adult` (установи за образовање одраслих)): the institution enrolled in (čl. 5 st. 8: "у установи за образовање одраслих").
* the search runs once per feature assignment (3, `assignments`), each a threshold grid.
* no gap search: the paragraphs define two statuses and set a condition of enrolment; they do not say that everyone has one of them. A person past 17 and not past 18 is not enrolled as a regular pupil (čl. 69 st. 1), and the adult education law governs the rest.
* exception read: čl. 5 st. 6 (a contrario) does not apply where place = special (čl. 69 st. 2: "може се уписати без конкурса као редован ученик"): čl. 69 st. 2 raises the age for schools for pupils with special educational needs; it is the narrower rule
* reading: Age in completed years: 'није старије од 17 година' is at most 17, 'старије од 18 година' above 18. If a person who has turned 17 already counts as older than 17, every bound moves by the same step and the comparison does not change.
* reading: A 'полазник' learns in an institution for adult education and is not a regular pupil, so the second value is 'not a regular pupil', whether the text says 'полазник' or it follows a contrario from st. 6.
* reading: All rules concern persons who finished primary school, as st. 6 and čl. 69 st. 1–2 say; the condition is left out of every rule alike.
* not modelled (not a case): čl. 5 st. 1, "школа за образовање ученика са посебним образовним потребама": the list of kinds of school: why st. 6 also covers a school for pupils with special needs.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZso5

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о средњем образовању и одгоју (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25", article }

/-- the institution enrolled in (čl. 5 st. 8: "у установи за образовање одраслих"). -/
inductive Place where
  /-- први разред школе (čl. 69 st. 1) -/
  | ordinary
  /-- школу за ученике са посебним образовним потребама (čl. 69 st. 2) -/
  | special
  /-- установи за образовање одраслих (čl. 5 st. 8) -/
  | adult
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the institution enrolled in (čl. 5 st. 8: "у установи за образовање одраслих") -/
  place : Place
  deriving DecidableEq, Repr

/-- place = ordinary -/
def a0 : Features := ⟨.ordinary⟩
/-- place = special -/
def a1 : Features := ⟨.special⟩
/-- place = adult -/
def a2 : Features := ⟨.adult⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the status the person gets. -/
inductive Outcome where
  /-- редован ученик -/
  | regular
  /-- Полазник -/
  | notRegular
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "starost u momentu upisa", unit := "godina" }]

/-- čl. 5 st. 6, its own conditions: "Редован ученик је лице које је завршило основну школу и које у моменту уписа у први разред школе није старије од 17 година" | "Редован ученик је лице које је завршило основну школу и које у моменту уписа у први разред школе није старије од 17 година" -/
def c5_6 : FRule Features Outcome :=
  ⟨"čl. 5 st. 6", [⟨fun f => decide (f.place = .ordinary), (.atom (.cmp 0 .le 17 "godina"))⟩, ⟨fun f => decide (f.place = .special), (.atom (.cmp 0 .le 17 "godina"))⟩], Outcome.regular⟩
def g5_6 : FRule Features Outcome := c5_6
/-- čl. 5 st. 6 (a contrario), its own conditions: "Редован ученик је лице које је завршило основну школу и које у моменту уписа у први разред школе није старије од 17 година" -/
def c5_6_ac : FRule Features Outcome :=
  ⟨"čl. 5 st. 6 (a contrario)", [⟨fun _ => true, (.atom (.cmp 0 .gt 17 "godina"))⟩], Outcome.notRegular⟩
/-- čl. 5 st. 6 (a contrario) as the grid takes it, minus its exceptions (čl. 69 st. 2: "може се уписати без конкурса као редован ученик"). -/
def g5_6_ac : FRule Features Outcome := c5_6_ac.minus [(fun f => decide (f.place = .special))]
/-- čl. 5 st. 8, its own conditions: "Полазник је лице које је у моменту уписа старије од 18 година које се, похађањем наставе за одрасле или полагањем испита, оспособљава у установи за образовање одраслих" -/
def c5_8 : FRule Features Outcome :=
  ⟨"čl. 5 st. 8", [⟨fun f => decide (f.place = .adult), (.atom (.cmp 0 .gt 18 "godina"))⟩], Outcome.notRegular⟩
def g5_8 : FRule Features Outcome := c5_8
/-- čl. 69 st. 1, its own conditions: "У први разред школе уписује се лице као редован ученик које је завршило основну школу и које није старије од 17 година" -/
def c69_1 : FRule Features Outcome :=
  ⟨"čl. 69 st. 1", [⟨fun f => decide (f.place = .ordinary), (.atom (.cmp 0 .le 17 "godina"))⟩], Outcome.regular⟩
def g69_1 : FRule Features Outcome := c69_1
/-- čl. 69 st. 2, its own conditions: "Лице које се уписује у школу за ученике са посебним образовним потребама може се уписати без конкурса као редован ученик који је завршио основну школу и који није старији од 19 година" -/
def c69_2 : FRule Features Outcome :=
  ⟨"čl. 69 st. 2", [⟨fun f => decide (f.place = .special), (.atom (.cmp 0 .le 19 "godina"))⟩], Outcome.regular⟩
def g69_2 : FRule Features Outcome := c69_2

def rules : List (FRule Features Outcome) :=
  [g5_6, g5_6_ac, g5_8, g69_1, g69_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "starost u momentu upisa", unit := "godina" }]

/-- čl. 5 st. 6, its own conditions: "Редован ученик је лице које је завршило основну школу и које у моменту уписа у први разред школе није старије од 17 година" | "Редован ученик је лице које је завршило основну школу и које у моменту уписа у први разред школе није старије од 17 година" -/
def c5_6 : FRule Features Outcome :=
  ⟨"čl. 5 st. 6", [⟨fun f => decide (f.place = .ordinary), (.atom (.cmp 0 .le 17 "godina"))⟩, ⟨fun f => decide (f.place = .special), (.atom (.cmp 0 .le 17 "godina"))⟩], Outcome.regular⟩
def g5_6 : FRule Features Outcome := c5_6
/-- čl. 5 st. 6 (a contrario), its own conditions: "Редован ученик је лице које је завршило основну школу и које у моменту уписа у први разред школе није старије од 17 година" -/
def c5_6_ac : FRule Features Outcome :=
  ⟨"čl. 5 st. 6 (a contrario)", [⟨fun _ => true, (.atom (.cmp 0 .gt 17 "godina"))⟩], Outcome.notRegular⟩
def g5_6_ac : FRule Features Outcome := c5_6_ac
/-- čl. 5 st. 8, its own conditions: "Полазник је лице које је у моменту уписа старије од 18 година које се, похађањем наставе за одрасле или полагањем испита, оспособљава у установи за образовање одраслих" -/
def c5_8 : FRule Features Outcome :=
  ⟨"čl. 5 st. 8", [⟨fun f => decide (f.place = .adult), (.atom (.cmp 0 .gt 18 "godina"))⟩], Outcome.notRegular⟩
def g5_8 : FRule Features Outcome := c5_8
/-- čl. 69 st. 1, its own conditions: "У први разред школе уписује се лице као редован ученик које је завршило основну школу и које није старије од 17 година" -/
def c69_1 : FRule Features Outcome :=
  ⟨"čl. 69 st. 1", [⟨fun f => decide (f.place = .ordinary), (.atom (.cmp 0 .le 17 "godina"))⟩], Outcome.regular⟩
def g69_1 : FRule Features Outcome := c69_1
/-- čl. 69 st. 2, its own conditions: "Лице које се уписује у школу за ученике са посебним образовним потребама може се уписати без конкурса као редован ученик који је завршио основну школу и који није старији од 19 година" -/
def c69_2 : FRule Features Outcome :=
  ⟨"čl. 69 st. 2", [⟨fun f => decide (f.place = .special), (.atom (.cmp 0 .le 19 "godina"))⟩], Outcome.regular⟩
def g69_2 : FRule Features Outcome := c69_2

def rules : List (FRule Features Outcome) :=
  [g5_6, g5_6_ac, g5_8, g69_1, g69_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c5_6 : Text.g5_6.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5_6.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c5_6_ac : Text.g5_6_ac.Holds a0 (Logic.vecFun [18]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5_6_ac.cond a0) = .found [[18]] by decide)
    (List.Mem.head _)

theorem text_reach_c5_8 : Text.g5_8.Holds a2 (Logic.vecFun [19]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5_8.cond a2) = .found [[19]] by decide)
    (List.Mem.head _)

theorem text_reach_c69_1 : Text.g69_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g69_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c69_2 : Text.g69_2.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g69_2.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([18], "čl. 5 st. 6 (a contrario)", "čl. 69 st. 2"),
      ([18], "čl. 69 st. 2", "čl. 5 st. 6 (a contrario)")] := by decide

/-- Noexc, a2: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) = .none := by decide

theorem noexc_reach_c5_6 : Noexc.g5_6.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g5_6.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c5_6_ac : Noexc.g5_6_ac.Holds a0 (Logic.vecFun [18]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g5_6_ac.cond a0) = .found [[18]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c5_8 : Noexc.g5_8.Holds a2 (Logic.vecFun [19]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g5_8.cond a2) = .found [[19]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c69_1 : Noexc.g69_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g69_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c69_2 : Noexc.g69_2.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g69_2.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A person who has finished primary school and enrols, by age in completed years and by the institution enrolled in. -/
structure Enrolment where
  /-- the institution enrolled in -/
  place : Place
  /-- starost u momentu upisa, in godina -/
  age : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Enrolment`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Enrolment where
  measures := Text.measures
  read s _ := s.age
  build x := ⟨.ordinary, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Enrolment`. -/
def feat (s : Enrolment) : Features := ⟨s.place⟩

/-- čl. 5 st. 6 (a contrario), a duty with its exceptions čl. 69 st. 2. -/
abbrev n_c5_6_ac : Norm Enrolment Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 5 st. 6 (a contrario)") Text.c5_6_ac [(src "čl. 69 st. 2", fun f => decide (f.place = .special))]

/-- čl. 69 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c69_2 : Norm Enrolment Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 69 st. 2") Text.c69_2 []

/-- Without the exceptions čl. 5 st. 6 (a contrario) and čl. 69 st. 2 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c5_6_ac_c69_2 : ∀ s, ¬ Collide n_c5_6_ac n_c69_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.TkZso5
