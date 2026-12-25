import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKz387

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kz-387.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Krivični zakon čl. 387: careless work in service, by the damage and the violation of a right.

* act: Krivični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25; jurisdiction `fbih`, rank `law`;
  version: 36/03 with every amending act to 58/25 applied here (no official consolidated text).
* situation: One careless performance of duty by an official or responsible person, by the property damage and whether another's right is gravely violated.
* measures: imovinska šteta (KM; čl. 387 st. 1: "imovinska šteta koja prelazi 1.000 KM").
* feature `right` (yes/no): teško povrijeđeno pravo drugog (čl. 387 st. 1: "pravo drugog bude teško povrijeđeno").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: Careless work without a violated right or damage over 1.000 KM is no offence of čl. 387; the act does not say that it governs it..
* reading: The outcome is the penalty band as printed. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: 'Ili' joins two different facts, a violated right and an amount of damage; each suffices alone.
* reading: The act (careless breach of duty) is assumed in every situation.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKz387

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- teško povrijeđeno pravo drugog (čl. 387 st. 1: "pravo drugog bude teško povrijeđeno") -/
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

/-- čl. 387 st. 1, its own conditions: "Službena ili odgovorna osoba u Federaciji koja povredom zakona, drugog propisa ili općeg akta ili propuštanjem dužnosti nadzora, očito nesavjesno postupi u vršenju dužnosti, pa zbog toga pravo drugog bude teško povrijeđeno ili nastupi imovinska šteta koja prelazi 1.000 KM, kaznit će se kaznom zatvora od tri mjeseca do pet godina." | "Službena ili odgovorna osoba u Federaciji koja povredom zakona, drugog propisa ili općeg akta ili propuštanjem dužnosti nadzora, očito nesavjesno postupi u vršenju dužnosti, pa zbog toga pravo drugog bude teško povrijeđeno ili nastupi imovinska šteta koja prelazi 1.000 KM, kaznit će se kaznom zatvora od tri mjeseca do pet godina." -/
def c387_1 : FRule Features Outcome :=
  ⟨"čl. 387 st. 1", [⟨fun f => decide (f.right = true), .always⟩, ⟨fun _ => true, (.atom (.cmp 0 .gt 1000 "KM"))⟩], Outcome.m3to5⟩
def g387_1 : FRule Features Outcome := c387_1
/-- čl. 387 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana teško povrijeđeno pravo drugog ili nastupi imovinska šteta koja prelazi 10.000 KM, učinitelj će se kazniti kaznom zatvora od jedne do deset godina." | "Ako je krivičnim djelom iz stava 1. ovog člana teško povrijeđeno pravo drugog ili nastupi imovinska šteta koja prelazi 10.000 KM, učinitelj će se kazniti kaznom zatvora od jedne do deset godina." -/
def c387_2 : FRule Features Outcome :=
  ⟨"čl. 387 st. 2", [⟨fun f => decide (f.right = true), .always⟩, ⟨fun _ => true, (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to10⟩
def g387_2 : FRule Features Outcome := c387_2

def rules : List (FRule Features Outcome) :=
  [g387_1, g387_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([10001], "čl. 387 st. 1", "čl. 387 st. 2"),
      ([10001], "čl. 387 st. 2", "čl. 387 st. 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 387 st. 1", "čl. 387 st. 2"),
      ([0], "čl. 387 st. 2", "čl. 387 st. 1"),
      ([1001], "čl. 387 st. 1", "čl. 387 st. 2"),
      ([1001], "čl. 387 st. 2", "čl. 387 st. 1"),
      ([10001], "čl. 387 st. 1", "čl. 387 st. 2"),
      ([10001], "čl. 387 st. 2", "čl. 387 st. 1")] := by decide

theorem text_reach_c387_1 : Text.g387_1.Holds a0 (Logic.vecFun [1001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g387_1.cond a0) = .found [[1001]] by decide)
    (List.Mem.head _)

theorem text_reach_c387_2 : Text.g387_2.Holds a0 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g387_2.cond a0) = .found [[10001]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One careless performance of duty by an official or responsible person, by the property damage and whether another's right is gravely violated. -/
structure CarelessWork where
  /-- teško povrijeđeno pravo drugog -/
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

/-- čl. 387 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c387_1 : Norm CarelessWork Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 387 st. 1") Text.c387_1 []

/-- čl. 387 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c387_2 : Norm CarelessWork Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 387 st. 2") Text.c387_2 []

theorem collide_c387_1_c387_2 : Collide n_c387_1 n_c387_2 ⟨false, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 387 st. 2 is strictly narrower than čl. 387 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c387_1_c387_2 : Settled n_c387_2 n_c387_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 1001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c387_1_c387_2 : ¬ GenuineConflict n_c387_1 n_c387_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c387_1_c387_2)

end BihLaw.Discovery.FbihKz387
