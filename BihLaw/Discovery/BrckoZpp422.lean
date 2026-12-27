import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoZpp422

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-zpp-422.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Zakon o parničnom postupku čl. 422, 423, 425: small claims procedure or the ordinary one, by the amount claimed.

* act: Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 28/18, 6/21; jurisdiction `brcko`, rank `law`;
  version: distrikta BiH 28/18, 6/21 applied by hand (not an official consolidation).
* situation: A money claim as it stands in the first-instance proceedings, by its amount and by whether the dispute is one of those čl. 423 leaves out.
* measures: iznos tužbenog zahtjeva (KM; čl. 422 st. 1: "sporovi u kojima se tužbeni zahtjev odnosi na potraživanje u novcu koje ne prelazi iznos od 5.000,00 KM").
* feature `excluded` (yes/no): spor o nekretnini, iz radnih odnosa ili zbog smetanja posjeda (čl. 423: "Ne smatraju se sporovima male vrijednosti, u smislu odredaba ovog zakona, sporovi o nekretninama, sporovi iz radnih odnosa i sporovi zbog smetanja posjeda.").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: that a claim above 5.000,00 KM from the start follows the ordinary procedure is said by no article of the chapter and follows from čl. 421; a domain would assume it.
* exception read: čl. 422 st. 1 does not apply where excluded = true (čl. 423: "Ne smatraju se sporovima male vrijednosti"): čl. 423 takes these disputes out of the small claims whatever their value
* exception read: čl. 425 st. 2 does not apply where excluded = true (čl. 423: "Ne smatraju se sporovima male vrijednosti"): čl. 423 takes these disputes out of the small claims whatever their value
* reading: Čl. 425 speaks of a change of the claim; the amount is the one after the change.
* reading: Čl. 423 has no words on the ordinary procedure; that it follows is the reading of "ne smatraju se".

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoZpp422

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 28/18, 6/21). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o parničnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 28/18, 6/21", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- spor o nekretnini, iz radnih odnosa ili zbog smetanja posjeda (čl. 423: "Ne smatraju se sporovima male vrijednosti, u smislu odredaba ovog zakona, sporovi o nekretninama, sporovi iz radnih odnosa i sporovi zbog smetanja posjeda.") -/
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

/-- čl. 422 st. 1, its own conditions: "Sporovi male vrijednosti, u smislu odredaba ovog zakona, jesu sporovi u kojima se tužbeni zahtjev odnosi na potraživanje u novcu koje ne prelazi iznos od 5.000,00 KM." -/
def c422_1 : FRule Features Outcome :=
  ⟨"čl. 422 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 5000 "KM"))⟩], Outcome.small⟩
/-- čl. 422 st. 1 as the grid takes it, minus its exceptions (čl. 423: "Ne smatraju se sporovima male vrijednosti"). -/
def g422_1 : FRule Features Outcome := c422_1.minus [(fun f => decide (f.excluded = true))]
/-- čl. 423, its own conditions: "Ne smatraju se sporovima male vrijednosti, u smislu odredaba ovog zakona, sporovi o nekretninama, sporovi iz radnih odnosa i sporovi zbog smetanja posjeda." -/
def c423 : FRule Features Outcome :=
  ⟨"čl. 423", [⟨fun f => decide (f.excluded = true), .always⟩], Outcome.ordinary⟩
def g423 : FRule Features Outcome := c423
/-- čl. 425 st. 1, its own conditions: "Ako tužilac preinači tužbeni zahtjev tako da vrijednost predmeta spora prelazi iznos od 5.000,00 KM, postupak će se dovršiti prema odredbama ovog zakona o redovnom postupku." -/
def c425_1 : FRule Features Outcome :=
  ⟨"čl. 425 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 5000 "KM"))⟩], Outcome.ordinary⟩
def g425_1 : FRule Features Outcome := c425_1
/-- čl. 425 st. 2, its own conditions: "smanji tužbeni zahtjev tako da više ne prelazi iznos od 5.000,00 KM, dalji postupak sprovest će se prema odredbama ovog zakona o postupku u sporovima male vrijednosti." -/
def c425_2 : FRule Features Outcome :=
  ⟨"čl. 425 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 5000 "KM"))⟩], Outcome.small⟩
/-- čl. 425 st. 2 as the grid takes it, minus its exceptions (čl. 423: "Ne smatraju se sporovima male vrijednosti"). -/
def g425_2 : FRule Features Outcome := c425_2.minus [(fun f => decide (f.excluded = true))]

def rules : List (FRule Features Outcome) :=
  [g422_1, g423, g425_1, g425_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "iznos tužbenog zahtjeva", unit := "KM" }]

/-- čl. 422 st. 1, its own conditions: "Sporovi male vrijednosti, u smislu odredaba ovog zakona, jesu sporovi u kojima se tužbeni zahtjev odnosi na potraživanje u novcu koje ne prelazi iznos od 5.000,00 KM." -/
def c422_1 : FRule Features Outcome :=
  ⟨"čl. 422 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 5000 "KM"))⟩], Outcome.small⟩
def g422_1 : FRule Features Outcome := c422_1
/-- čl. 423, its own conditions: "Ne smatraju se sporovima male vrijednosti, u smislu odredaba ovog zakona, sporovi o nekretninama, sporovi iz radnih odnosa i sporovi zbog smetanja posjeda." -/
def c423 : FRule Features Outcome :=
  ⟨"čl. 423", [⟨fun f => decide (f.excluded = true), .always⟩], Outcome.ordinary⟩
def g423 : FRule Features Outcome := c423
/-- čl. 425 st. 1, its own conditions: "Ako tužilac preinači tužbeni zahtjev tako da vrijednost predmeta spora prelazi iznos od 5.000,00 KM, postupak će se dovršiti prema odredbama ovog zakona o redovnom postupku." -/
def c425_1 : FRule Features Outcome :=
  ⟨"čl. 425 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 5000 "KM"))⟩], Outcome.ordinary⟩
def g425_1 : FRule Features Outcome := c425_1
/-- čl. 425 st. 2, its own conditions: "smanji tužbeni zahtjev tako da više ne prelazi iznos od 5.000,00 KM, dalji postupak sprovest će se prema odredbama ovog zakona o postupku u sporovima male vrijednosti." -/
def c425_2 : FRule Features Outcome :=
  ⟨"čl. 425 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 5000 "KM"))⟩], Outcome.small⟩
def g425_2 : FRule Features Outcome := c425_2

def rules : List (FRule Features Outcome) :=
  [g422_1, g423, g425_1, g425_2]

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

theorem text_reach_c422_1 : Text.g422_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g422_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c423 : Text.g423.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g423.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c425_1 : Text.g425_1.Holds a0 (Logic.vecFun [5001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g425_1.cond a0) = .found [[5001]] by decide)
    (List.Mem.head _)

theorem text_reach_c425_2 : Text.g425_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g425_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([0], "čl. 422 st. 1", "čl. 423"),
      ([0], "čl. 423", "čl. 422 st. 1"),
      ([0], "čl. 423", "čl. 425 st. 2"),
      ([0], "čl. 425 st. 2", "čl. 423")] := by decide

theorem noexc_reach_c422_1 : Noexc.g422_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g422_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c423 : Noexc.g423.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g423.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c425_1 : Noexc.g425_1.Holds a0 (Logic.vecFun [5001]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g425_1.cond a0) = .found [[5001]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c425_2 : Noexc.g425_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g425_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A money claim as it stands in the first-instance proceedings, by its amount and by whether the dispute is one of those čl. 423 leaves out. -/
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

/-- čl. 422 st. 1, a duty with its exceptions čl. 423. -/
abbrev n_c422_1 : Norm MoneyClaim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 422 st. 1") Text.c422_1 [(src "čl. 423", fun f => decide (f.excluded = true))]

/-- čl. 423, a duty with no exception written elsewhere. -/
abbrev n_c423 : Norm MoneyClaim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 423") Text.c423 []

/-- čl. 425 st. 2, a duty with its exceptions čl. 423. -/
abbrev n_c425_2 : Norm MoneyClaim Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 425 st. 2") Text.c425_2 [(src "čl. 423", fun f => decide (f.excluded = true))]

/-- Without the exceptions čl. 422 st. 1 and čl. 423 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c422_1_c423 : ∀ s, ¬ Collide n_c422_1 n_c423 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 423 and čl. 425 st. 2 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c423_c425_2 : ∀ s, ¬ Collide n_c423 n_c425_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.BrckoZpp422
