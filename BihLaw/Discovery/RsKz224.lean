import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsKz224

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-kz-224.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Krivični zakonik čl. 224 and 226: penalty bands of theft and aggravated theft, by the value and the way it was done.

* act: Krivični zakonik Republike Srpske, Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23; jurisdiction `rs`, rank `law`;
  version: 64/17 with every amending act to 78/26 and the court decisions applied here (no official consolidated text).
* situation: One completed theft of a movable thing, by its value and whether it was done in a way čl. 226 st. 1 lists.
* measures: vrijednost ukradene stvari (KM; čl. 226 st. 2: "vrijednost ukradene stvari prelazi iznos od 10.000 KM").
* feature `breaking` (yes/no): teška krađa provaljivanjem (čl. 226 st. 1 tač. 1) (čl. 226 st. 1: "obijanjem ili provaljivanjem").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: Each paragraph is compared as an offence of its own; the chapter has other forms of theft outside these articles..
* reading: The outcome is the penalty band as printed, without a fine beside it. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: A paragraph for a higher amount is strictly narrower than the one for a lower amount or none of the same article: lex specialis, not a lead.
* reading: Čl. 224 st. 2 and čl. 226 st. 4 also ask for the intention to take a thing of such value; it is left out of the rules and only makes the paragraphs narrower.
* reading: Breaking stands for the four ways čl. 226 st. 4 names; the other three ways of st. 1 (a weapon, a disaster, the helplessness of a person) have no milder form there.
* not modelled (unsupported): čl. 226 st. 1, "Učinilac će se kazniti kaznom zatvora od jedne do osam godina ako je krađa izvršena": the penalty stands in the opening words and the ways in the items, so no single quote holds both; read by hand: narrower than čl. 224 st. 1, and st. 4 takes its small cases.
* not modelled (unsupported): čl. 226 st. 3, "posebnog istorijskog, naučnog ili kulturnog značaja": the amount is one alternative beside a fact; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsKz224

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- teška krađa provaljivanjem (čl. 226 st. 1 tač. 1) (čl. 226 st. 1: "obijanjem ili provaljivanjem") -/
  breaking : Bool
  deriving DecidableEq, Repr

/-- breaking = false -/
def a0 : Features := ⟨false⟩
/-- breaking = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the range of imprisonment laid down. -/
inductive Outcome where
  /-- kaznom zatvora do tri godine -/
  | upto3
  /-- kaznom zatvora do jedne godine -/
  | upto1
  /-- kaznom zatvora od dvije do deset godina -/
  | y2to10
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "vrijednost ukradene stvari", unit := "KM" }]

/-- čl. 224 st. 1, its own conditions: "Ko oduzme tuđu pokretnu stvar u namjeri da je protivpravno prisvoji, kazniće se novčanom kaznom ili kaznom zatvora do tri godine." -/
def c224_1 : FRule Features Outcome :=
  ⟨"čl. 224 st. 1", [⟨fun _ => true, .always⟩], Outcome.upto3⟩
def g224_1 : FRule Features Outcome := c224_1
/-- čl. 224 st. 2, its own conditions: "Ako vrijednost oduzete stvari ne prelazi iznos od 300 KM, a učinilac je imao namjeru da prisvoji stvar takve vrijednosti, kazniće se novčanom kaznom ili kaznom zatvora do jedne godine." -/
def c224_2 : FRule Features Outcome :=
  ⟨"čl. 224 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 300 "KM"))⟩], Outcome.upto1⟩
def g224_2 : FRule Features Outcome := c224_2
/-- čl. 226 st. 2, its own conditions: "Ako vrijednost ukradene stvari prelazi iznos od 10.000 KM, učinilac će se kazniti kaznom zatvora od dvije do deset godina." -/
def c226_2 : FRule Features Outcome :=
  ⟨"čl. 226 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y2to10⟩
def g226_2 : FRule Features Outcome := c226_2
/-- čl. 226 st. 4, its own conditions: "Ako su ostvarena obilježja teške krađe iz stava 1. t. 1), 2), 4) i 7) ovog člana, ali vrijednost ukradene stvari ne prelazi iznos od 300 KM, a učinilac je imao namjeru da prisvoji stvar takve vrijednosti, kazniće se novčanom kaznom ili kaznom zatvora do tri godine." -/
def c226_4 : FRule Features Outcome :=
  ⟨"čl. 226 st. 4", [⟨fun f => decide (f.breaking = true), (.atom (.cmp 0 .le 300 "KM"))⟩], Outcome.upto3⟩
def g226_4 : FRule Features Outcome := c226_4

def rules : List (FRule Features Outcome) :=
  [g224_1, g224_2, g226_2, g226_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([0], "čl. 224 st. 1", "čl. 224 st. 2"),
      ([0], "čl. 224 st. 2", "čl. 224 st. 1"),
      ([10001], "čl. 224 st. 1", "čl. 226 st. 2"),
      ([10001], "čl. 226 st. 2", "čl. 224 st. 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 224 st. 1", "čl. 224 st. 2"),
      ([0], "čl. 224 st. 2", "čl. 224 st. 1"),
      ([0], "čl. 224 st. 2", "čl. 226 st. 4"),
      ([0], "čl. 226 st. 4", "čl. 224 st. 2"),
      ([10001], "čl. 224 st. 1", "čl. 226 st. 2"),
      ([10001], "čl. 226 st. 2", "čl. 224 st. 1")] := by decide

theorem text_reach_c224_1 : Text.g224_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g224_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c224_2 : Text.g224_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g224_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c226_2 : Text.g226_2.Holds a0 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g226_2.cond a0) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c226_4 : Text.g226_4.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g226_4.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One completed theft of a movable thing, by its value and whether it was done in a way čl. 226 st. 1 lists. -/
structure Theft where
  /-- teška krađa provaljivanjem (čl. 226 st. 1 tač. 1) -/
  breaking : Bool
  /-- vrijednost ukradene stvari, in KM -/
  amount : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Theft`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Theft where
  measures := Text.measures
  read s _ := s.amount
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Theft`. -/
def feat (s : Theft) : Features := ⟨s.breaking⟩

/-- čl. 224 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c224_1 : Norm Theft Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 224 st. 1") Text.c224_1 []

/-- čl. 224 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c224_2 : Norm Theft Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 224 st. 2") Text.c224_2 []

/-- čl. 226 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c226_2 : Norm Theft Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 226 st. 2") Text.c226_2 []

/-- čl. 226 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c226_4 : Norm Theft Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 226 st. 4") Text.c226_4 []

theorem collide_c224_1_c224_2 : Collide n_c224_1 n_c224_2 ⟨false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 224 st. 2 is strictly narrower than čl. 224 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c224_1_c224_2 : Settled n_c224_2 n_c224_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 301⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c224_1_c224_2 : ¬ GenuineConflict n_c224_1 n_c224_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c224_1_c224_2)

theorem collide_c224_1_c226_2 : Collide n_c224_1 n_c226_2 ⟨false, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 226 st. 2 is strictly narrower than čl. 224 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c224_1_c226_2 : Settled n_c226_2 n_c224_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c224_1_c226_2 : ¬ GenuineConflict n_c224_1 n_c226_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c224_1_c226_2)

theorem collide_c224_2_c226_4 : Collide n_c224_2 n_c226_4 ⟨true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 226 st. 4 is strictly narrower than čl. 224 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c224_2_c226_4 : Settled n_c226_4 n_c224_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c224_2_c226_4 : ¬ GenuineConflict n_c224_2 n_c226_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c224_2_c226_4)

end BihLaw.Discovery.RsKz224
