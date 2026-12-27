import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsPrekrsaji213

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-prekrsaji-213.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Zakon o prekršajima čl. 213 st. 2 and 3: single judge or panel on appeal, by the penalty imposed.

* act: Zakon o prekršajima Republike Srpske, Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23; jurisdiction `rs`, rank `law`;
  version: 63/14; čl. 213 never amended; not an official consolidated text.
* situation: An appeal against a decision that imposed a fine or prison, or both (čl. 39 st. 1).
* measures: izrečena novčana kazna (KM; čl. 213 st. 2: "izrečena novčana kazna do 3.000 KM").
* feature `hasFine` (yes/no): izrečena je novčana kazna (čl. 39 st. 1: "koje se mogu izreći i zajedno").
* feature `hasPrison` (yes/no): izrečena je kazna zatvora (čl. 213 st. 3: "izrečena kazna zatvora").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every appeal against a decision that imposed a fine or prison (čl. 213 st. 2: "Po žalbi na rješenje prvostepenog suda").
* reading: Amounts in whole KM; 'do 3.000 KM' inclusive, 'veća od' strict.
* reading: Decisions that imposed neither fine nor prison (a warning, a dismissal) are outside st. 2 and 3; čl. 112 governs them. A gap reported there is not one.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsPrekrsaji213

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prekršajima Republike Srpske (Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- izrečena je novčana kazna (čl. 39 st. 1: "koje se mogu izreći i zajedno") -/
  hasFine : Bool
  /-- izrečena je kazna zatvora (čl. 213 st. 3: "izrečena kazna zatvora") -/
  hasPrison : Bool
  deriving DecidableEq, Repr

/-- hasFine = false, hasPrison = false -/
def a0 : Features := ⟨false, false⟩
/-- hasFine = false, hasPrison = true -/
def a1 : Features := ⟨false, true⟩
/-- hasFine = true, hasPrison = false -/
def a2 : Features := ⟨true, false⟩
/-- hasFine = true, hasPrison = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- who decides the appeal in the second-instance court. -/
inductive Outcome where
  /-- sudija pojedinac -/
  | sudija
  /-- vijeću -/
  | vijece
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "izrečena novčana kazna", unit := "KM" }]

/-- čl. 213 st. 2, its own conditions: "Po žalbi na rješenje prvostepenog suda kojim je izrečena novčana kazna do 3.000 KM odlučuje sudija pojedinac drugostepenog suda" -/
def c213_2 : FRule Features Outcome :=
  ⟨"čl. 213 st. 2", [⟨fun f => decide (f.hasFine = true), (.atom (.cmp 0 .le 3000 "KM"))⟩], Outcome.sudija⟩
def g213_2 : FRule Features Outcome := c213_2
/-- čl. 213 st. 3, its own conditions: "Po žalbama na rješenja prvostepenog suda kojim je izrečena kazna zatvora ili novčana kazna veća od 3.000 KM, drugostepeni sud odlučuje u vijeću sastavljenom od troje sudija" | "Po žalbama na rješenja prvostepenog suda kojim je izrečena kazna zatvora ili novčana kazna veća od 3.000 KM, drugostepeni sud odlučuje u vijeću sastavljenom od troje sudija" -/
def c213_3 : FRule Features Outcome :=
  ⟨"čl. 213 st. 3", [⟨fun f => decide (f.hasPrison = true), .always⟩, ⟨fun f => decide (f.hasFine = true), (.atom (.cmp 0 .gt 3000 "KM"))⟩], Outcome.vijece⟩
def g213_3 : FRule Features Outcome := c213_3

def rules : List (FRule Features Outcome) :=
  [g213_2, g213_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every appeal against a decision that imposed a fine or prison. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([0], "čl. 213 st. 2", "čl. 213 st. 3"),
      ([0], "čl. 213 st. 3", "čl. 213 st. 2")] := by decide

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[0]] := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

theorem text_reach_c213_2 : Text.g213_2.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g213_2.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c213_3 : Text.g213_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g213_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An appeal against a decision that imposed a fine or prison, or both (čl. 39 st. 1). -/
structure Appeal where
  /-- izrečena je novčana kazna -/
  hasFine : Bool
  /-- izrečena je kazna zatvora -/
  hasPrison : Bool
  /-- izrečena novčana kazna, in KM -/
  fine : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Appeal`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Appeal where
  measures := Text.measures
  read s _ := s.fine
  build x := ⟨false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Appeal`. -/
def feat (s : Appeal) : Features := ⟨s.hasFine, s.hasPrison⟩

/-- čl. 213 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c213_2 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 213 st. 2") Text.c213_2 []

/-- čl. 213 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c213_3 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 213 st. 3") Text.c213_3 []

theorem collide_c213_2_c213_3 : Collide n_c213_2 n_c213_3 ⟨true, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 213 st. 2 only, one under čl. 213 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c213_2_c213_3 : GenuineConflictAt n_c213_2 n_c213_3 ⟨true, true, 0⟩ :=
  ⟨collide_c213_2_c213_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.RsPrekrsaji213
