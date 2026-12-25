import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKzDijeteSila

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kz-dijete-sila.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Krivični zakon čl. 203 st. 3 and 5, čl. 210c st. 1 and 3: imprisonment for forced sexual intercourse with a child, by age and weapon.

* act: Krivični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25; jurisdiction `fbih`, rank `law`;
  version: 36/03 with the amendments to 58/25 applied here (no official consolidated text).
* situation: A completed sexual intercourse with a child as victim, by the age of the child, the use of force and the use of a weapon.
* measures: dob djeteta (godina; čl. 210d st. 2: "s djetetom starijim od 15 godina").
* feature `force` (yes/no): upotreba sile ili prijetnje (čl. 203 st. 3: "upotrebom sile").
* feature `weapon` (yes/no): upotreba oružja ili opasnog oruđa (čl. 203 st. 4: "uz upotrebu oružja ili opasnog oruđa").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every sexual intercourse or equal act with a child (čl. 2 st. 12: "Dijete je osoba koja nije navršila 18 godina života.").
* reading: Two different ranges are different outcomes (Outcomes.exact): the grid says only that the ranges differ. Whether a sentence exists that fits both (3–10 years fits 1–10 and 3–12) is read afterwards from the ranges, not searched.
* reading: The victim is a child (čl. 2 st. 12, under 18). The grid value 15 is the 15th birthday; every age after it, a day or two years, sorts as above 15 ('starijem od 15 godina'). Only the order against the threshold is used.
* reading: čl. 203 st. 5 takes the circumstances of st. 4; the weapon stands here for the circumstances čl. 210c st. 3 does not name. A child older than 15 is itself such a circumstance and is left out of the rule: its range is the same, and for a child under 15 it does not matter.
* reading: 'Prijetnja' in čl. 210c st. 3 is wider than the threat to life or body of čl. 203 st. 3; the feature is the force both name.
* not modelled (unsupported): čl. 210c st. 4, "Ako je djelo iz stava (2) ovog člana učinjeno upotrebom sile": the relative as perpetrator is not a feature here; its minimum (five years) equals that of čl. 203 st. 5.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKzDijeteSila

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- upotreba sile ili prijetnje (čl. 203 st. 3: "upotrebom sile") -/
  force : Bool
  /-- upotreba oružja ili opasnog oruđa (čl. 203 st. 4: "uz upotrebu oružja ili opasnog oruđa") -/
  weapon : Bool
  deriving DecidableEq, Repr

/-- force = false, weapon = false -/
def a0 : Features := ⟨false, false⟩
/-- force = false, weapon = true -/
def a1 : Features := ⟨false, true⟩
/-- force = true, weapon = false -/
def a2 : Features := ⟨true, false⟩
/-- force = true, weapon = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the range of imprisonment laid down for the act. -/
inductive Outcome where
  /-- od jedne do deset godina -/
  | p1_10
  /-- od pet do 15 godina -/
  | p5_15
  /-- najmanje tri godine -/
  | p3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "dob djeteta", unit := "godina" }]

/-- čl. 203 st. 3, its own conditions: "Ko drugu osobu upotrebom sile ili prijetnje da će izravno napasti na njezin život ili tijelo ili na život ili tijelo njoj bliske osobe prisili na spolni odnošaj ili s njim izjednačenu spolnu radnju, na spolni odnošaj ili s njim izjednačenu spolnu radnju s trećom osobom ili da nad samom sobom izvrši spolni odnošaj ili s njim izjednačenu spolnu radnju, kaznit će se kaznom zatvora od jedne do deset godina." -/
def c203_3 : FRule Features Outcome :=
  ⟨"čl. 203 st. 3", [⟨fun f => decide (f.force = true), .always⟩], Outcome.p1_10⟩
def g203_3 : FRule Features Outcome := c203_3
/-- čl. 203 st. 5, its own conditions: "Ko krivično djelo iz stava (3) ovog člana učini pod okolnostima iz stava (4) ovog člana, kaznit će se kaznom zatvora od pet do 15 godina." -/
def c203_5 : FRule Features Outcome :=
  ⟨"čl. 203 st. 5", [⟨fun f => decide (f.force = true) && decide (f.weapon = true), .always⟩], Outcome.p5_15⟩
def g203_5 : FRule Features Outcome := c203_5
/-- čl. 210c st. 1, its own conditions: "Ko izvrši spolni odnošaj ili s njim izjednačenu spolnu radnju s djetetom mlađim od 15 godina ili ga navede da izvrši spolni odnošaj ili s njim izjednačenu spolnu radnju s trećom osobom ili da nad samim sobom izvrši sa spolnim odnošajem izjednačenu spolnu radnju, kaznit će se kaznom zatvora od jedne do deset godina." -/
def c210c_1 : FRule Features Outcome :=
  ⟨"čl. 210c st. 1", [⟨fun _ => true, (.atom (.cmp 0 .lt 15 "godina"))⟩], Outcome.p1_10⟩
def g210c_1 : FRule Features Outcome := c210c_1
/-- čl. 210c st. 3, its own conditions: "Ako je djelo iz stava (1) ovog člana učinjeno upotrebom sile ili prijetnje ili iskorištavanjem duševne poremećenosti ili nemoćnog stanja djeteta ili na naročito svirep ili ponižavajući način ili od strane više osoba ili je uslijed djela nastupila teška tjelesna povreda, teško narušavanje zdravlja ili trudnoća osobe prema kojoj je djelo učinjeno, učinitelj će se kazniti kaznom zatvora najmanje tri godine." -/
def c210c_3 : FRule Features Outcome :=
  ⟨"čl. 210c st. 3", [⟨fun f => decide (f.force = true), (.atom (.cmp 0 .lt 15 "godina"))⟩], Outcome.p3⟩
def g210c_3 : FRule Features Outcome := c210c_3

def rules : List (FRule Features Outcome) :=
  [g203_3, g203_5, g210c_1, g210c_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every sexual intercourse or equal act with a child. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([0], "čl. 203 st. 3", "čl. 210c st. 3"),
      ([0], "čl. 210c st. 1", "čl. 210c st. 3"),
      ([0], "čl. 210c st. 3", "čl. 203 st. 3"),
      ([0], "čl. 210c st. 3", "čl. 210c st. 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([0], "čl. 203 st. 3", "čl. 203 st. 5"),
      ([0], "čl. 203 st. 3", "čl. 210c st. 3"),
      ([0], "čl. 203 st. 5", "čl. 203 st. 3"),
      ([0], "čl. 203 st. 5", "čl. 210c st. 1"),
      ([0], "čl. 203 st. 5", "čl. 210c st. 3"),
      ([0], "čl. 210c st. 1", "čl. 203 st. 5"),
      ([0], "čl. 210c st. 1", "čl. 210c st. 3"),
      ([0], "čl. 210c st. 3", "čl. 203 st. 3"),
      ([0], "čl. 210c st. 3", "čl. 203 st. 5"),
      ([0], "čl. 210c st. 3", "čl. 210c st. 1"),
      ([15], "čl. 203 st. 3", "čl. 203 st. 5"),
      ([15], "čl. 203 st. 5", "čl. 203 st. 3")] := by decide

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[15]] := by decide

/-- Text, a1: values of the domain with no outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .found [[15]] := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

theorem text_reach_c203_3 : Text.g203_3.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g203_3.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c203_5 : Text.g203_5.Holds a3 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g203_5.cond a3) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c210c_1 : Text.g210c_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g210c_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c210c_3 : Text.g210c_3.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g210c_3.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A completed sexual intercourse with a child as victim, by the age of the child, the use of force and the use of a weapon. -/
structure ForcedChildVictim where
  /-- upotreba sile ili prijetnje -/
  force : Bool
  /-- upotreba oružja ili opasnog oruđa -/
  weapon : Bool
  /-- dob djeteta, in godina -/
  age : Nat
  deriving DecidableEq, Repr

/-- The measures of a `ForcedChildVictim`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading ForcedChildVictim where
  measures := Text.measures
  read s _ := s.age
  build x := ⟨false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `ForcedChildVictim`. -/
def feat (s : ForcedChildVictim) : Features := ⟨s.force, s.weapon⟩

/-- čl. 203 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c203_3 : Norm ForcedChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 203 st. 3") Text.c203_3 []

/-- čl. 210c st. 3, a duty with no exception written elsewhere. -/
abbrev n_c210c_3 : Norm ForcedChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 210c st. 3") Text.c210c_3 []

/-- čl. 210c st. 1, a duty with no exception written elsewhere. -/
abbrev n_c210c_1 : Norm ForcedChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 210c st. 1") Text.c210c_1 []

/-- čl. 203 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c203_5 : Norm ForcedChildVictim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 203 st. 5") Text.c203_5 []

theorem collide_c203_3_c210c_3 : Collide n_c203_3 n_c210c_3 ⟨true, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 210c st. 3 is strictly narrower than čl. 203 st. 3 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c203_3_c210c_3 : Settled n_c210c_3 n_c203_3 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, 15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c203_3_c210c_3 : ¬ GenuineConflict n_c203_3 n_c210c_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c203_3_c210c_3)

theorem collide_c210c_1_c210c_3 : Collide n_c210c_1 n_c210c_3 ⟨true, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 210c st. 3 is strictly narrower than čl. 210c st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c210c_1_c210c_3 : Settled n_c210c_3 n_c210c_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c210c_1_c210c_3 : ¬ GenuineConflict n_c210c_1 n_c210c_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c210c_1_c210c_3)

theorem collide_c203_3_c203_5 : Collide n_c203_3 n_c203_5 ⟨true, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 203 st. 5 is strictly narrower than čl. 203 st. 3 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c203_3_c203_5 : Settled n_c203_5 n_c203_3 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c203_3_c203_5 : ¬ GenuineConflict n_c203_3 n_c203_5 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c203_3_c203_5)

theorem collide_c203_5_c210c_1 : Collide n_c203_5 n_c210c_1 ⟨true, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 203 st. 5 only, one under čl. 210c st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c203_5_c210c_1 : GenuineConflictAt n_c203_5 n_c210c_1 ⟨true, true, 0⟩ :=
  ⟨collide_c203_5_c210c_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, true, 15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c203_5_c210c_3 : Collide n_c203_5 n_c210c_3 ⟨true, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 203 st. 5 only, one under čl. 210c st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c203_5_c210c_3 : GenuineConflictAt n_c203_5 n_c210c_3 ⟨true, true, 0⟩ :=
  ⟨collide_c203_5_c210c_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, true, 15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihKzDijeteSila
