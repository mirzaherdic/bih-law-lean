import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKz268

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kz-268.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Krivični zakon čl. 251 and 268: false data for a loan to a legal person, by the value obtained.

* act: Krivični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25; jurisdiction `fbih`, rank `law`;
  version: 36/03 with every amending act to 58/25 applied here (no official consolidated text).
* situation: One deception, by the value obtained through it and whether it meets the basic offence of čl. 251 st. 1 and of čl. 268 st. 1.
* measures: vrijednost pribavljenog kredita, odnosno imovinske koristi (KM; čl. 268 st. 2: "u vrijednosti koja prelazi 10.000 KM").
* feature `credit` (yes/no): neistiniti podaci davatelju kredita radi kredita (čl. 268 st. 1) (čl. 268 st. 1: "s ciljem da za sebe ili drugog pribavi kredit").
* feature `rep` (yes/no): prijevara zastupnika za korist pravne osobe (čl. 251 st. 1) (čl. 251 st. 1: "kao zastupnik ili predstavnik pravne osobe").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: The schedule compares two offences; the act lays down no outcome for every deception..
* reading: The outcome is the penalty band as printed. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: A paragraph for a higher amount ('koja prelazi 50.000 KM') is strictly narrower than the one for a lower amount or none of the same article: lex specialis, not a lead.
* reading: The value of the loan obtained is read as the gain of čl. 251 st. 2 and 3; whether a loan that must be repaid is a gain in its full amount is a question for the court.
* reading: 'Krivičnim djelom iz stava 1. ovog člana' carries the features of st. 1.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKz268

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- neistiniti podaci davatelju kredita radi kredita (čl. 268 st. 1) (čl. 268 st. 1: "s ciljem da za sebe ili drugog pribavi kredit") -/
  credit : Bool
  /-- prijevara zastupnika za korist pravne osobe (čl. 251 st. 1) (čl. 251 st. 1: "kao zastupnik ili predstavnik pravne osobe") -/
  rep : Bool
  deriving DecidableEq, Repr

/-- credit = false, rep = false -/
def a0 : Features := ⟨false, false⟩
/-- credit = false, rep = true -/
def a1 : Features := ⟨false, true⟩
/-- credit = true, rep = false -/
def a2 : Features := ⟨true, false⟩
/-- credit = true, rep = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the penalty band. -/
inductive Outcome where
  /-- kaznom zatvora od šest mjeseci do tri godine -/
  | m6to3
  /-- kaznom zatvora od jedne do pet godina -/
  | y1to5
  /-- kaznom zatvora od dvije do deset godina -/
  | y2to10
  /-- kaznom zatvora od šest mjeseci do pet godina -/
  | m6to5
  /-- kaznom zatvora od jedne do osam godina -/
  | y1to8
  /-- kaznom zatvora od jedne do deset godina -/
  | y1to10
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "vrijednost pribavljenog kredita, odnosno imovinske koristi", unit := "KM" }]

/-- čl. 268 st. 1, its own conditions: "Ko s ciljem da za sebe ili drugog pribavi kredit, ulagačka sredstva, subvencije ili kakvu drugu pogodnost, davatelju kredita ili osobi nadležnoj za odobravanje pogodnosti dade neistinite ili nepotpune podatke o imovinskom stanju ili druge podatke značajne za dobijanje kredita ili druge pogodnosti, kaznit će se kaznom zatvora od šest mjeseci do tri godine." -/
def c268_1 : FRule Features Outcome :=
  ⟨"čl. 268 st. 1", [⟨fun f => decide (f.credit = true), .always⟩], Outcome.m6to3⟩
def g268_1 : FRule Features Outcome := c268_1
/-- čl. 268 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljen kredit ili druge pogodnosti iz stava 1. ovog člana u vrijednosti koja prelazi 10.000 KM, učinitelj će se kazniti kaznom zatvora od jedne do pet godina." -/
def c268_2 : FRule Features Outcome :=
  ⟨"čl. 268 st. 2", [⟨fun f => decide (f.credit = true), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to5⟩
def g268_2 : FRule Features Outcome := c268_2
/-- čl. 268 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljen kredit ili druge pogodnosti iz stava 1. ovog člana u vrijednosti koja prelazi 50.000 KM, učinitelj će se kazniti kaznom zatvora od dvije do deset godina." -/
def c268_3 : FRule Features Outcome :=
  ⟨"čl. 268 st. 3", [⟨fun f => decide (f.credit = true), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y2to10⟩
def g268_3 : FRule Features Outcome := c268_3
/-- čl. 251 st. 1, its own conditions: "Ko kao zastupnik ili predstavnik pravne osobe s ciljem pribavljanja protupravne imovinske koristi toj ili drugoj pravnoj osobi, upotrebom nenaplativih akceptnih naloga, čekova za koje zna da nemaju pokriće ili na drugi način dovede nekoga u zabludu ili ga održava u zabludi i time ga navede da na štetu svoje ili tuđe imovine što učini ili ne učini, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c251_1 : FRule Features Outcome :=
  ⟨"čl. 251 st. 1", [⟨fun f => decide (f.rep = true), .always⟩], Outcome.m6to5⟩
def g251_1 : FRule Features Outcome := c251_1
/-- čl. 251 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist ili je prouzrokovana šteta koja prelazi 10.000 KM, učinitelj će se kazniti kaznom zatvora od jedne do osam godina." -/
def c251_2 : FRule Features Outcome :=
  ⟨"čl. 251 st. 2", [⟨fun f => decide (f.rep = true), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to8⟩
def g251_2 : FRule Features Outcome := c251_2
/-- čl. 251 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist ili je prouzrokovana šteta koja prelazi 50.000 KM, učinitelj će se kazniti kaznom zatvora od jedne do deset godina." -/
def c251_3 : FRule Features Outcome :=
  ⟨"čl. 251 st. 3", [⟨fun f => decide (f.rep = true), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y1to10⟩
def g251_3 : FRule Features Outcome := c251_3

def rules : List (FRule Features Outcome) :=
  [g268_1, g268_2, g268_3, g251_1, g251_2, g251_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([10001], "čl. 251 st. 1", "čl. 251 st. 2"),
      ([10001], "čl. 251 st. 2", "čl. 251 st. 1"),
      ([50001], "čl. 251 st. 1", "čl. 251 st. 2"),
      ([50001], "čl. 251 st. 1", "čl. 251 st. 3"),
      ([50001], "čl. 251 st. 2", "čl. 251 st. 1"),
      ([50001], "čl. 251 st. 2", "čl. 251 st. 3"),
      ([50001], "čl. 251 st. 3", "čl. 251 st. 1"),
      ([50001], "čl. 251 st. 3", "čl. 251 st. 2")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([10001], "čl. 268 st. 1", "čl. 268 st. 2"),
      ([10001], "čl. 268 st. 2", "čl. 268 st. 1"),
      ([50001], "čl. 268 st. 1", "čl. 268 st. 2"),
      ([50001], "čl. 268 st. 1", "čl. 268 st. 3"),
      ([50001], "čl. 268 st. 2", "čl. 268 st. 1"),
      ([50001], "čl. 268 st. 2", "čl. 268 st. 3"),
      ([50001], "čl. 268 st. 3", "čl. 268 st. 1"),
      ([50001], "čl. 268 st. 3", "čl. 268 st. 2")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([0], "čl. 268 st. 1", "čl. 251 st. 1"),
      ([0], "čl. 251 st. 1", "čl. 268 st. 1"),
      ([10001], "čl. 268 st. 1", "čl. 268 st. 2"),
      ([10001], "čl. 268 st. 1", "čl. 251 st. 1"),
      ([10001], "čl. 268 st. 1", "čl. 251 st. 2"),
      ([10001], "čl. 268 st. 2", "čl. 268 st. 1"),
      ([10001], "čl. 268 st. 2", "čl. 251 st. 1"),
      ([10001], "čl. 268 st. 2", "čl. 251 st. 2"),
      ([10001], "čl. 251 st. 1", "čl. 268 st. 1"),
      ([10001], "čl. 251 st. 1", "čl. 268 st. 2"),
      ([10001], "čl. 251 st. 1", "čl. 251 st. 2"),
      ([10001], "čl. 251 st. 2", "čl. 268 st. 1"),
      ([10001], "čl. 251 st. 2", "čl. 268 st. 2"),
      ([10001], "čl. 251 st. 2", "čl. 251 st. 1"),
      ([50001], "čl. 268 st. 1", "čl. 268 st. 2"),
      ([50001], "čl. 268 st. 1", "čl. 268 st. 3"),
      ([50001], "čl. 268 st. 1", "čl. 251 st. 1"),
      ([50001], "čl. 268 st. 1", "čl. 251 st. 2"),
      ([50001], "čl. 268 st. 1", "čl. 251 st. 3"),
      ([50001], "čl. 268 st. 2", "čl. 268 st. 1"),
      ([50001], "čl. 268 st. 2", "čl. 268 st. 3"),
      ([50001], "čl. 268 st. 2", "čl. 251 st. 1"),
      ([50001], "čl. 268 st. 2", "čl. 251 st. 2"),
      ([50001], "čl. 268 st. 2", "čl. 251 st. 3"),
      ([50001], "čl. 268 st. 3", "čl. 268 st. 1"),
      ([50001], "čl. 268 st. 3", "čl. 268 st. 2"),
      ([50001], "čl. 268 st. 3", "čl. 251 st. 1"),
      ([50001], "čl. 268 st. 3", "čl. 251 st. 2"),
      ([50001], "čl. 268 st. 3", "čl. 251 st. 3"),
      ([50001], "čl. 251 st. 1", "čl. 268 st. 1"),
      ([50001], "čl. 251 st. 1", "čl. 268 st. 2"),
      ([50001], "čl. 251 st. 1", "čl. 268 st. 3"),
      ([50001], "čl. 251 st. 1", "čl. 251 st. 2"),
      ([50001], "čl. 251 st. 1", "čl. 251 st. 3"),
      ([50001], "čl. 251 st. 2", "čl. 268 st. 1"),
      ([50001], "čl. 251 st. 2", "čl. 268 st. 2"),
      ([50001], "čl. 251 st. 2", "čl. 268 st. 3"),
      ([50001], "čl. 251 st. 2", "čl. 251 st. 1"),
      ([50001], "čl. 251 st. 2", "čl. 251 st. 3"),
      ([50001], "čl. 251 st. 3", "čl. 268 st. 1"),
      ([50001], "čl. 251 st. 3", "čl. 268 st. 2"),
      ([50001], "čl. 251 st. 3", "čl. 268 st. 3"),
      ([50001], "čl. 251 st. 3", "čl. 251 st. 1"),
      ([50001], "čl. 251 st. 3", "čl. 251 st. 2")] := by decide

theorem text_reach_c268_1 : Text.g268_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g268_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c268_2 : Text.g268_2.Holds a2 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g268_2.cond a2) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c268_3 : Text.g268_3.Holds a2 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g268_3.cond a2) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c251_1 : Text.g251_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g251_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c251_2 : Text.g251_2.Holds a1 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g251_2.cond a1) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c251_3 : Text.g251_3.Holds a1 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g251_3.cond a1) = .found [[50001]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One deception, by the value obtained through it and whether it meets the basic offence of čl. 251 st. 1 and of čl. 268 st. 1. -/
structure Deception where
  /-- neistiniti podaci davatelju kredita radi kredita (čl. 268 st. 1) -/
  credit : Bool
  /-- prijevara zastupnika za korist pravne osobe (čl. 251 st. 1) -/
  rep : Bool
  /-- vrijednost pribavljenog kredita, odnosno imovinske koristi, in KM -/
  amount : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Deception`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Deception where
  measures := Text.measures
  read s _ := s.amount
  build x := ⟨false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Deception`. -/
def feat (s : Deception) : Features := ⟨s.credit, s.rep⟩

/-- čl. 251 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c251_1 : Norm Deception Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 251 st. 1") Text.c251_1 []

/-- čl. 251 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c251_2 : Norm Deception Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 251 st. 2") Text.c251_2 []

/-- čl. 251 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c251_3 : Norm Deception Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 251 st. 3") Text.c251_3 []

/-- čl. 268 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c268_1 : Norm Deception Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 268 st. 1") Text.c268_1 []

/-- čl. 268 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c268_2 : Norm Deception Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 268 st. 2") Text.c268_2 []

/-- čl. 268 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c268_3 : Norm Deception Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 268 st. 3") Text.c268_3 []

theorem collide_c251_1_c251_2 : Collide n_c251_1 n_c251_2 ⟨false, true, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 251 st. 2 is strictly narrower than čl. 251 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c251_1_c251_2 : Settled n_c251_2 n_c251_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c251_1_c251_2 : ¬ GenuineConflict n_c251_1 n_c251_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c251_1_c251_2)

theorem collide_c251_1_c251_3 : Collide n_c251_1 n_c251_3 ⟨false, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 251 st. 3 is strictly narrower than čl. 251 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c251_1_c251_3 : Settled n_c251_3 n_c251_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c251_1_c251_3 : ¬ GenuineConflict n_c251_1 n_c251_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c251_1_c251_3)

theorem collide_c251_2_c251_3 : Collide n_c251_2 n_c251_3 ⟨false, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 251 st. 3 is strictly narrower than čl. 251 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c251_2_c251_3 : Settled n_c251_3 n_c251_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, true, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c251_2_c251_3 : ¬ GenuineConflict n_c251_2 n_c251_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c251_2_c251_3)

theorem collide_c268_1_c268_2 : Collide n_c268_1 n_c268_2 ⟨true, false, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 268 st. 2 is strictly narrower than čl. 268 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c268_1_c268_2 : Settled n_c268_2 n_c268_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c268_1_c268_2 : ¬ GenuineConflict n_c268_1 n_c268_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c268_1_c268_2)

theorem collide_c268_1_c268_3 : Collide n_c268_1 n_c268_3 ⟨true, false, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 268 st. 3 is strictly narrower than čl. 268 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c268_1_c268_3 : Settled n_c268_3 n_c268_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c268_1_c268_3 : ¬ GenuineConflict n_c268_1 n_c268_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c268_1_c268_3)

theorem collide_c268_2_c268_3 : Collide n_c268_2 n_c268_3 ⟨true, false, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 268 st. 3 is strictly narrower than čl. 268 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c268_2_c268_3 : Settled n_c268_3 n_c268_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c268_2_c268_3 : ¬ GenuineConflict n_c268_2 n_c268_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c268_2_c268_3)

theorem collide_c268_1_c251_1 : Collide n_c268_1 n_c251_1 ⟨true, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 268 st. 1 only, one under čl. 251 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c268_1_c251_1 : GenuineConflictAt n_c268_1 n_c251_1 ⟨true, true, 0⟩ :=
  ⟨collide_c268_1_c251_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c268_1_c251_2 : Collide n_c268_1 n_c251_2 ⟨true, true, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 268 st. 1 only, one under čl. 251 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c268_1_c251_2 : GenuineConflictAt n_c268_1 n_c251_2 ⟨true, true, 10001⟩ :=
  ⟨collide_c268_1_c251_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c268_2_c251_1 : Collide n_c268_2 n_c251_1 ⟨true, true, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 268 st. 2 only, one under čl. 251 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c268_2_c251_1 : GenuineConflictAt n_c268_2 n_c251_1 ⟨true, true, 10001⟩ :=
  ⟨collide_c268_2_c251_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 10001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c268_2_c251_2 : Collide n_c268_2 n_c251_2 ⟨true, true, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 268 st. 2 only, one under čl. 251 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c268_2_c251_2 : GenuineConflictAt n_c268_2 n_c251_2 ⟨true, true, 10001⟩ :=
  ⟨collide_c268_2_c251_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 10001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c268_1_c251_3 : Collide n_c268_1 n_c251_3 ⟨true, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 268 st. 1 only, one under čl. 251 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c268_1_c251_3 : GenuineConflictAt n_c268_1 n_c251_3 ⟨true, true, 50001⟩ :=
  ⟨collide_c268_1_c251_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c268_2_c251_3 : Collide n_c268_2 n_c251_3 ⟨true, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 268 st. 2 only, one under čl. 251 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c268_2_c251_3 : GenuineConflictAt n_c268_2 n_c251_3 ⟨true, true, 50001⟩ :=
  ⟨collide_c268_2_c251_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 10001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c268_3_c251_1 : Collide n_c268_3 n_c251_1 ⟨true, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 268 st. 3 only, one under čl. 251 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c268_3_c251_1 : GenuineConflictAt n_c268_3 n_c251_1 ⟨true, true, 50001⟩ :=
  ⟨collide_c268_3_c251_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 50001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c268_3_c251_2 : Collide n_c268_3 n_c251_2 ⟨true, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 268 st. 3 only, one under čl. 251 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c268_3_c251_2 : GenuineConflictAt n_c268_3 n_c251_2 ⟨true, true, 50001⟩ :=
  ⟨collide_c268_3_c251_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 50001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c268_3_c251_3 : Collide n_c268_3 n_c251_3 ⟨true, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 268 st. 3 only, one under čl. 251 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c268_3_c251_3 : GenuineConflictAt n_c268_3 n_c251_3 ⟨true, true, 50001⟩ :=
  ⟨collide_c268_3_c251_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 50001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 50001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihKz268
