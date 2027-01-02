import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkJrm9

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-jrm-9.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK public order law čl. 9 st. 2 and 3: a ban on the activity, by an earlier punishment within two years.

* act: Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде, Službene novine Bosansko-podrinjskog kantona Goražde 11/14; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: Službene novine Bosansko-podrinjskog kantona Goražde 11/14, as read in corpus/.
* situation: A person running a business is punished for an offence that both paragraphs list, by whether they were finally punished for one of them in the last two years.
* measures: .
* feature `again` (yes/no): kažnjen u posljednje dvije godine (čl. 9 st. 3: "у току посљедње двије године било кажњено правоснажном одлуком").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every such punishment of a person running a business (čl. 9 st. 2: "(2) Предузећу или другом правном лицу или имаоцу радње која се бави угоститељском дјелатношћу, њиховом одговорном лицу или лицу коме је повјерено вођење радње, за прекршаје из члана 7. став (3) тачка х), став (4) тачке а) и ц) и члана 8. став (4) овог Закона може се изрећи заштитна мјера забране вршења угоститељске дјелатности у периоду до шест мјесеци.").
* reading: The outcome is whether the ban may or must be imposed. A raw collision is the written rule for repeated offences beside the general one, both of one article.
* reading: The two lists of offences are the same.
* reading: The same ban against čl. 32 of the FBiH misdemeanour law is another legal order: no part of the schedule.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkJrm9

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде (Službene novine Bosansko-podrinjskog kantona Goražde 11/14). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/14", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- kažnjen u posljednje dvije godine (čl. 9 st. 3: "у току посљедње двије године било кажњено правоснажном одлуком") -/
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
  /-- може се изрећи -/
  | may
  /-- обавезно изрећи -/
  | must
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 9 st. 2, its own conditions: "(2) Предузећу или другом правном лицу или имаоцу радње која се бави угоститељском дјелатношћу, њиховом одговорном лицу или лицу коме је повјерено вођење радње, за прекршаје из члана 7. став (3) тачка х), став (4) тачке а) и ц) и члана 8. став (4) овог Закона може се изрећи заштитна мјера забране вршења угоститељске дјелатности у периоду до шест мјесеци." -/
def c9_2 : FRule Features Outcome :=
  ⟨"čl. 9 st. 2", [⟨fun _ => true, .always⟩], Outcome.may⟩
def g9_2 : FRule Features Outcome := c9_2
/-- čl. 9 st. 3, its own conditions: "(3) Ако се приликом изрицања казни за прекршаје из члана 7. став (3) тачка х), став (4) тачке а) и ц) и члана 8. став (4) овог Закона утврди да је лице из става (2) овог члана у току посљедње двије године било кажњено правоснажном одлуком за неки од прекршаја предвиђен у наведеним члановима, том лицу ће се обавезно изрећи заштитна мјера из става (2) овог члана." -/
def c9_3 : FRule Features Outcome :=
  ⟨"čl. 9 st. 3", [⟨fun f => decide (f.again = true), .always⟩], Outcome.must⟩
def g9_3 : FRule Features Outcome := c9_3

def rules : List (FRule Features Outcome) :=
  [g9_2, g9_3]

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
    .found [([], "čl. 9 st. 2", "čl. 9 st. 3"),
      ([], "čl. 9 st. 3", "čl. 9 st. 2")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c9_2 : Text.g9_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c9_3 : Text.g9_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9_3.cond a1) = .found [[]] by decide)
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

/-- čl. 9 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c9_2 : Norm Ban Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 9 st. 2") Text.c9_2 []

/-- čl. 9 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c9_3 : Norm Ban Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 9 st. 3") Text.c9_3 []

theorem collide_c9_2_c9_3 : Collide n_c9_2 n_c9_3 ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 9 st. 3 is strictly narrower than čl. 9 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c9_2_c9_3 : Settled n_c9_3 n_c9_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c9_2_c9_3 : ¬ GenuineConflict n_c9_2 n_c9_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c9_2_c9_3)

end BihLaw.Discovery.BpkJrm9
