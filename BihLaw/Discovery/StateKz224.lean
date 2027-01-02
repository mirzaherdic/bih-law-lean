import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.StateKz224

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/state-kz-224.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Krivični zakon čl. 224: careless work in service, by the damage and the violation of a right.

* act: Krivični zakon Bosne i Hercegovine, Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23; jurisdiction `state`, rank `law`;
  version: 37/03 with every amending act to 47/23 applied here (no official consolidated text).
* situation: One careless performance of duty by an official or responsible person, by the property damage and whether another's right is gravely violated.
* measures: imovinska šteta (KM; čl. 224 st. 1: "imovinska šteta koja prelazi iznos od 1.000 KM").
* feature `right` (yes/no): teška povreda prava drugog (čl. 224 st. 2: "teške povrede prava drugog").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: Careless work without a violated right or damage over 1.000 KM is no offence of čl. 224..
* reading: The outcome is the penalty band as printed, without a fine beside it. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: 'Ili' joins two different facts, a violated right and an amount of damage; each suffices alone.
* reading: St. 1 asks for a 'teža', st. 2 for a 'teška' violation of a right. The schedule takes both for the same fact; whether the two words differ is the question read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.StateKz224

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- teška povreda prava drugog (čl. 224 st. 2: "teške povrede prava drugog") -/
  right : Bool
  deriving DecidableEq, Repr

/-- right = false -/
def a0 : Features := ⟨false⟩
/-- right = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the penalty band. -/
inductive Outcome where
  /-- kaznom zatvora od tri mjeseca do pet godina -/
  | m3to5
  /-- kaznom zatvora od jedne do deset godina -/
  | y1to10
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "imovinska šteta", unit := "KM" }]

/-- čl. 224 st. 1, its own conditions: "Službena ili odgovorna osoba u institucijama Bosne i Hercegovine koja svjesnim kršenjem zakona, drugih propisa ili općeg akta ili propuštanjem dužnosti nadzora, očigledno nesavjesno postupi u vršenju dužnosti, pa usljed toga nastupi teža povreda prava drugog ili imovinska šteta koja prelazi iznos od 1.000 KM, kaznit će se kaznom zatvora od tri mjeseca do pet godina." | "Službena ili odgovorna osoba u institucijama Bosne i Hercegovine koja svjesnim kršenjem zakona, drugih propisa ili općeg akta ili propuštanjem dužnosti nadzora, očigledno nesavjesno postupi u vršenju dužnosti, pa usljed toga nastupi teža povreda prava drugog ili imovinska šteta koja prelazi iznos od 1.000 KM, kaznit će se kaznom zatvora od tri mjeseca do pet godina." -/
def c224_1 : FRule Features Outcome :=
  ⟨"čl. 224 st. 1", [⟨fun f => decide (f.right = true), .always⟩, ⟨fun _ => true, (.atom (.cmp 0 .gt 1000 "KM"))⟩], Outcome.m3to5⟩
def g224_1 : FRule Features Outcome := c224_1
/-- čl. 224 st. 2, its own conditions: "Ako je usljed krivičnog djela iz stava 1. ovog člana došlo do teške povrede prava drugog ili je nastupila imovinska šteta koja prelazi iznos od 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do deset godina." | "Ako je usljed krivičnog djela iz stava 1. ovog člana došlo do teške povrede prava drugog ili je nastupila imovinska šteta koja prelazi iznos od 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do deset godina." -/
def c224_2 : FRule Features Outcome :=
  ⟨"čl. 224 st. 2", [⟨fun f => decide (f.right = true), .always⟩, ⟨fun _ => true, (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to10⟩
def g224_2 : FRule Features Outcome := c224_2

def rules : List (FRule Features Outcome) :=
  [g224_1, g224_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([10001], "čl. 224 st. 1", "čl. 224 st. 2"),
      ([10001], "čl. 224 st. 2", "čl. 224 st. 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 224 st. 1", "čl. 224 st. 2"),
      ([0], "čl. 224 st. 2", "čl. 224 st. 1"),
      ([1001], "čl. 224 st. 1", "čl. 224 st. 2"),
      ([1001], "čl. 224 st. 2", "čl. 224 st. 1"),
      ([10001], "čl. 224 st. 1", "čl. 224 st. 2"),
      ([10001], "čl. 224 st. 2", "čl. 224 st. 1")] := by decide

theorem text_reach_c224_1 : Text.g224_1.Holds a0 (Logic.vecFun [1001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g224_1.cond a0) = .found [[1001]] by decide)
    (List.Mem.head _)

theorem text_reach_c224_2 : Text.g224_2.Holds a0 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g224_2.cond a0) = .found [[10001]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One careless performance of duty by an official or responsible person, by the property damage and whether another's right is gravely violated. -/
structure CarelessWork where
  /-- teška povreda prava drugog -/
  right : Bool
  /-- imovinska šteta, in KM -/
  amount : Nat
  deriving DecidableEq, Repr

/-- The measures of a `CarelessWork`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading CarelessWork where
  measures := Text.measures
  read s _ := s.amount
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `CarelessWork`. -/
def feat (s : CarelessWork) : Features := ⟨s.right⟩

/-- čl. 224 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c224_1 : Norm CarelessWork Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 224 st. 1") Text.c224_1 []

/-- čl. 224 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c224_2 : Norm CarelessWork Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 224 st. 2") Text.c224_2 []

theorem collide_c224_1_c224_2 : Collide n_c224_1 n_c224_2 ⟨false, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 224 st. 2 is strictly narrower than čl. 224 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c224_1_c224_2 : Settled n_c224_2 n_c224_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 1001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c224_1_c224_2 : ¬ GenuineConflict n_c224_1 n_c224_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c224_1_c224_2)

end BihLaw.Discovery.StateKz224
