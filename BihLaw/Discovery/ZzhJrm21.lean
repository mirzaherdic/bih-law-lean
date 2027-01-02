import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhJrm21

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-jrm-21.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ŽZH public order law čl. 21 st. 1 and 2: a ban on the activity, by an earlier punishment within two years.

* act: Zakon o javnom redu i miru, Narodne novine Županije Zapadnohercegovačke 4/09; jurisdiction `canton-zapadnohercegovacki`, rank `law`;
  version: Narodne novine Županije Zapadnohercegovačke 4/09, as read in corpus/.
* situation: A person running a business is punished for an offence that both paragraphs list, by whether they were finally punished for one of them in the last two years.
* measures: .
* feature `again` (yes/no): kažnjen u posljednje dvije godine (čl. 21 st. 2: "u tijeku posljednje dvije godine bila kažnjena pravomoćnom odlukom").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every such punishment of a person running a business (čl. 21 st. 1: "(1) Gospodarskom društvu ili drugoj pravnoj osobi osoba, odgovornoj osobi u pravnoj osobi, osobi koja obavlja samostalnu poslovnu djelatnost i osobi kojoj je povjereno vođenje radnje za prekršaje iz članka 10. stavka (1) točke h). članka 11. stavka (1) točke a), b), članka 12. stavka (1) točke a), f), članka 14. i članka 18. ovog Zakona može se izreći zaštitna mjera zabrane vršenja poziva, djelatnosti ili dužnosti u razdoblju do šest mjeseci.").
* reading: The outcome is whether the ban may or must be imposed. A raw collision is the written rule for repeated offences beside the general one, both of one article.
* reading: The two lists of offences are the same.
* reading: The same ban against čl. 32 of the FBiH misdemeanour law is another legal order: no part of the schedule.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhJrm21

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnom redu i miru (Narodne novine Županije Zapadnohercegovačke 4/09). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- kažnjen u posljednje dvije godine (čl. 21 st. 2: "u tijeku posljednje dvije godine bila kažnjena pravomoćnom odlukom") -/
  again : Bool
  deriving DecidableEq, Repr

/-- again = false -/
def a0 : Features := ⟨false⟩
/-- again = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether the ban is left to the court or ordered. -/
inductive Outcome where
  /-- može se izreći -/
  | may
  /-- obvezno izreći -/
  | must
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 21 st. 1, its own conditions: "(1) Gospodarskom društvu ili drugoj pravnoj osobi osoba, odgovornoj osobi u pravnoj osobi, osobi koja obavlja samostalnu poslovnu djelatnost i osobi kojoj je povjereno vođenje radnje za prekršaje iz članka 10. stavka (1) točke h). članka 11. stavka (1) točke a), b), članka 12. stavka (1) točke a), f), članka 14. i članka 18. ovog Zakona može se izreći zaštitna mjera zabrane vršenja poziva, djelatnosti ili dužnosti u razdoblju do šest mjeseci." -/
def c21_1 : FRule Features Outcome :=
  ⟨"čl. 21 st. 1", [⟨fun _ => true, .always⟩], Outcome.may⟩
def g21_1 : FRule Features Outcome := c21_1
/-- čl. 21 st. 2, its own conditions: "(2) Ako se prilikom izricanja kazni za prekršaje iz članka 10. stavka (1) točke h). članka 11. stavka (1) točke a), b), članka 12. stavka (1) točke a), f), članka 14. i članka 18. ovog Zakona utvrdi da je osoba iz stavka (1) ovog članka u tijeku posljednje dvije godine bila kažnjena pravomoćnom odlukom za neki od prekršaja predviđenih u navedenim člancima, toj osobi će se obvezno izreći zaštitna mjera iz stavka (1) ovog članka." -/
def c21_2 : FRule Features Outcome :=
  ⟨"čl. 21 st. 2", [⟨fun f => decide (f.again = true), .always⟩], Outcome.must⟩
def g21_2 : FRule Features Outcome := c21_2

def rules : List (FRule Features Outcome) :=
  [g21_1, g21_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every such punishment of a person running a business. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 21 st. 1", "čl. 21 st. 2"),
      ([], "čl. 21 st. 2", "čl. 21 st. 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c21_1 : Text.g21_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g21_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c21_2 : Text.g21_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g21_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A person running a business is punished for an offence that both paragraphs list, by whether they were finally punished for one of them in the last two years. -/
structure Ban where
  /-- kažnjen u posljednje dvije godine -/
  again : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Ban`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Ban where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Ban`. -/
def feat (s : Ban) : Features := ⟨s.again⟩

/-- čl. 21 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c21_1 : Norm Ban Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 21 st. 1") Text.c21_1 []

/-- čl. 21 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c21_2 : Norm Ban Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 21 st. 2") Text.c21_2 []

theorem collide_c21_1_c21_2 : Collide n_c21_1 n_c21_2 ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 21 st. 2 is strictly narrower than čl. 21 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c21_1_c21_2 : Settled n_c21_2 n_c21_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c21_1_c21_2 : ¬ GenuineConflict n_c21_1 n_c21_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c21_1_c21_2)

end BihLaw.Discovery.ZzhJrm21
