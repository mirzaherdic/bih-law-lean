import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.StateZpp362

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/state-zpp-362.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Zakon o parničnom postupku pred Sudom BiH čl. 362, 363, 365: small claims procedure or the ordinary one, by the amount claimed.

* act: Zakon o parničnom postupku pred Sudom Bosne i Hercegovine, Službeni glasnik BiH 36/04, 84/07, 58/13, 94/16, 34/21; jurisdiction `state`, rank `law`;
  version: 36/04, 84/07, 58/13, 94/16, 34/21 applied by hand (not an official consolidation).
* situation: A money claim as it stands in the first-instance proceedings, by its amount and by whether the dispute is one of those čl. 363 leaves out.
* measures: iznos tužbenog zahtjeva (KM; čl. 362 st. 1: "sporovi u kojima se tužbeni zahtjev odnosi na potraživanje u novcu koje ne prelazi iznos od 10.000 KM").
* feature `excluded` (yes/no): spor o nekretnini, iz radnih odnosa ili zbog smetanja posjeda (čl. 363: "Ne smatraju se sporovima male vrijednosti, u smislu odredbi ovog zakona, sporovi o nekretninama, sporovi iz radnih odnosa i sporovi zbog smetanja posjeda.").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: that a claim above 10.000 KM from the start follows the ordinary procedure is said by no article of the chapter and follows from čl. 361; a domain would assume it.
* exception read: čl. 362 st. 1 does not apply where excluded = true (čl. 363: "Ne smatraju se sporovima male vrijednosti"): čl. 363 takes these disputes out of the small claims whatever their value
* exception read: čl. 365 st. 2 does not apply where excluded = true (čl. 363: "Ne smatraju se sporovima male vrijednosti"): čl. 363 takes these disputes out of the small claims whatever their value
* reading: Čl. 365 speaks of a change of the claim; the amount is the one after the change.
* reading: Čl. 363 has no words on the ordinary procedure; that it follows is the reading of "ne smatraju se".

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.StateZpp362

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o parničnom postupku pred Sudom Bosne i Hercegovine (Službeni glasnik BiH 36/04, 84/07, 58/13, 94/16, 34/21). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o parničnom postupku pred Sudom Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 36/04, 84/07, 58/13, 94/16, 34/21", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- spor o nekretnini, iz radnih odnosa ili zbog smetanja posjeda (čl. 363: "Ne smatraju se sporovima male vrijednosti, u smislu odredbi ovog zakona, sporovi o nekretninama, sporovi iz radnih odnosa i sporovi zbog smetanja posjeda.") -/
  excluded : Bool
  deriving DecidableEq, Repr

/-- excluded = false -/
def a0 : Features := ⟨false⟩
/-- excluded = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the procedure that applies. -/
inductive Outcome where
  /-- male vrijednosti -/
  | small
  /-- redovnom postupku -/
  | ordinary
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "iznos tužbenog zahtjeva", unit := "KM" }]

/-- čl. 362 st. 1, its own conditions: "Sporovi male vrijednosti, u smislu odredbi ovog zakona, jesu sporovi u kojima se tužbeni zahtjev odnosi na potraživanje u novcu koje ne prelazi iznos od 10.000 KM." -/
def c362_1 : FRule Features Outcome :=
  ⟨"čl. 362 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 10000 "KM"))⟩], Outcome.small⟩
/-- čl. 362 st. 1 as the grid takes it, minus its exceptions (čl. 363: "Ne smatraju se sporovima male vrijednosti"). -/
def g362_1 : FRule Features Outcome := c362_1.minus [(fun f => decide (f.excluded = true))]
/-- čl. 363, its own conditions: "Ne smatraju se sporovima male vrijednosti, u smislu odredbi ovog zakona, sporovi o nekretninama, sporovi iz radnih odnosa i sporovi zbog smetanja posjeda." -/
def c363 : FRule Features Outcome :=
  ⟨"čl. 363", [⟨fun f => decide (f.excluded = true), .always⟩], Outcome.ordinary⟩
def g363 : FRule Features Outcome := c363
/-- čl. 365 st. 1, its own conditions: "Ako tužilac preinači tužbeni zahtjev tako da vrijednost predmeta spora prelazi iznos od 10.000 KM, postupak će se dovršiti prema odredbama ovog zakona o redovnom postupku." -/
def c365_1 : FRule Features Outcome :=
  ⟨"čl. 365 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.ordinary⟩
def g365_1 : FRule Features Outcome := c365_1
/-- čl. 365 st. 2, its own conditions: "smanji tužbeni zahtjev tako da više ne prelazi iznos od 10.000 KM, dalji postupak provest će se prema odredbama ovog zakona o postupku u sporovima male vrijednosti." -/
def c365_2 : FRule Features Outcome :=
  ⟨"čl. 365 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 10000 "KM"))⟩], Outcome.small⟩
/-- čl. 365 st. 2 as the grid takes it, minus its exceptions (čl. 363: "Ne smatraju se sporovima male vrijednosti"). -/
def g365_2 : FRule Features Outcome := c365_2.minus [(fun f => decide (f.excluded = true))]

def rules : List (FRule Features Outcome) :=
  [g362_1, g363, g365_1, g365_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "iznos tužbenog zahtjeva", unit := "KM" }]

/-- čl. 362 st. 1, its own conditions: "Sporovi male vrijednosti, u smislu odredbi ovog zakona, jesu sporovi u kojima se tužbeni zahtjev odnosi na potraživanje u novcu koje ne prelazi iznos od 10.000 KM." -/
def c362_1 : FRule Features Outcome :=
  ⟨"čl. 362 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 10000 "KM"))⟩], Outcome.small⟩
def g362_1 : FRule Features Outcome := c362_1
/-- čl. 363, its own conditions: "Ne smatraju se sporovima male vrijednosti, u smislu odredbi ovog zakona, sporovi o nekretninama, sporovi iz radnih odnosa i sporovi zbog smetanja posjeda." -/
def c363 : FRule Features Outcome :=
  ⟨"čl. 363", [⟨fun f => decide (f.excluded = true), .always⟩], Outcome.ordinary⟩
def g363 : FRule Features Outcome := c363
/-- čl. 365 st. 1, its own conditions: "Ako tužilac preinači tužbeni zahtjev tako da vrijednost predmeta spora prelazi iznos od 10.000 KM, postupak će se dovršiti prema odredbama ovog zakona o redovnom postupku." -/
def c365_1 : FRule Features Outcome :=
  ⟨"čl. 365 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.ordinary⟩
def g365_1 : FRule Features Outcome := c365_1
/-- čl. 365 st. 2, its own conditions: "smanji tužbeni zahtjev tako da više ne prelazi iznos od 10.000 KM, dalji postupak provest će se prema odredbama ovog zakona o postupku u sporovima male vrijednosti." -/
def c365_2 : FRule Features Outcome :=
  ⟨"čl. 365 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 10000 "KM"))⟩], Outcome.small⟩
def g365_2 : FRule Features Outcome := c365_2

def rules : List (FRule Features Outcome) :=
  [g362_1, g363, g365_1, g365_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c362_1 : Text.g362_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g362_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c363 : Text.g363.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g363.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c365_1 : Text.g365_1.Holds a0 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g365_1.cond a0) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c365_2 : Text.g365_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g365_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([0], "čl. 362 st. 1", "čl. 363"),
      ([0], "čl. 363", "čl. 362 st. 1"),
      ([0], "čl. 363", "čl. 365 st. 2"),
      ([0], "čl. 365 st. 2", "čl. 363")] := by decide

theorem noexc_reach_c362_1 : Noexc.g362_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g362_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c363 : Noexc.g363.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g363.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c365_1 : Noexc.g365_1.Holds a0 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g365_1.cond a0) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c365_2 : Noexc.g365_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g365_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A money claim as it stands in the first-instance proceedings, by its amount and by whether the dispute is one of those čl. 363 leaves out. -/
structure MoneyClaim where
  /-- spor o nekretnini, iz radnih odnosa ili zbog smetanja posjeda -/
  excluded : Bool
  /-- iznos tužbenog zahtjeva, in KM -/
  amount : Nat
  deriving DecidableEq, Repr

/-- The measures of a `MoneyClaim`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading MoneyClaim where
  measures := Text.measures
  read s _ := s.amount
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `MoneyClaim`. -/
def feat (s : MoneyClaim) : Features := ⟨s.excluded⟩

/-- čl. 362 st. 1, a duty with its exceptions čl. 363. -/
abbrev n_c362_1 : Norm MoneyClaim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 362 st. 1") Text.c362_1 [(src "čl. 363", fun f => decide (f.excluded = true))]

/-- čl. 363, a duty with no exception written elsewhere. -/
abbrev n_c363 : Norm MoneyClaim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 363") Text.c363 []

/-- čl. 365 st. 2, a duty with its exceptions čl. 363. -/
abbrev n_c365_2 : Norm MoneyClaim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 365 st. 2") Text.c365_2 [(src "čl. 363", fun f => decide (f.excluded = true))]

/-- Without the exceptions čl. 362 st. 1 and čl. 363 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c362_1_c363 : ∀ s, ¬ Collide n_c362_1 n_c363 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 363 and čl. 365 st. 2 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c363_c365_2 : ∀ s, ¬ Collide n_c363 n_c365_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.StateZpp362
