import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZoh25

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zoh-25.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH foster care law čl. 25 st. 3, 5 and čl. 50 st. 1, 3: the decision on an applicant with a positive assessment, by kinship and training.

* act: Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 19/17; jurisdiction `fbih`, rank `law`;
  version: 19/17 as published; no amending act found.
* situation: An applicant with a positive expert assessment (čl. 24), by whether he is a kinship carer and whether an educator has given a positive opinion on his training.
* measures: .
* feature `kin` (yes/no): kinship foster carer (čl. 50 st. 3: "centar će srodničkom hranitelju odrediti rok").
* feature `trained` (yes/no): a positive opinion of the educator exists (čl. 25 st. 3: "pozitivnog stručnog mišljenja edukatora").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every applicant with a positive assessment (čl. 25 st. 1: "Nakon dobijanja pozitivne stručne procjene").
* exception read: čl. 25 st. 5 does not apply where kin = true (čl. 50 st. 1: "izuzev srodničkog hranitelja, prije izdavanja rješenja"): čl. 50 st. 1 (and st. 2 in the same words for adults) frees the kinship carer from training before the decision, so its absence cannot yet count against him
* reading: The exception for kinship carers is written in čl. 50 st. 1 and 2, not in čl. 25: the noexc variant shows the collision that arises when čl. 25 st. 5 is read alone.
* reading: čl. 50 st. 3 presupposes that the decision is issued before the training; read as fixing the outcome for a kinship carer who meets the other conditions.
* not modelled (unsupported): čl. 25 st. 1, "i njegov bračni, odnosno vanbračni partner imaju obavezu proći edukaciju": the partner's own duty; no text gives an outcome for its breach; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZoh25

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 19/17). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 19/17", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- kinship foster carer (čl. 50 st. 3: "centar će srodničkom hranitelju odrediti rok") -/
  kin : Bool
  /-- a positive opinion of the educator exists (čl. 25 st. 3: "pozitivnog stručnog mišljenja edukatora") -/
  trained : Bool
  deriving DecidableEq, Repr

/-- kin = false, trained = false -/
def a0 : Features := ⟨false, false⟩
/-- kin = false, trained = true -/
def a1 : Features := ⟨false, true⟩
/-- kin = true, trained = false -/
def a2 : Features := ⟨true, false⟩
/-- kin = true, trained = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the decision of the centre. -/
inductive Outcome where
  /-- rješenje o ispunjavanju uvjeta -/
  | met
  /-- rješenje o ne ispunjavanju uvjeta -/
  | notMet
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 25 st. 3, its own conditions: "U roku osam dana od dana pribavljanja pozitivnog stručnog mišljenja edukatora iz stava (2) ovog člana, centar podnosiocu prijave iz člana 23. stav (1) ovog zakona izdaje rješenje o ispunjavanju uvjeta za obavljanje hraniteljstva." -/
def c25_3 : FRule Features Outcome :=
  ⟨"čl. 25 st. 3", [⟨fun f => decide (f.trained = true), .always⟩], Outcome.met⟩
def g25_3 : FRule Features Outcome := c25_3
/-- čl. 25 st. 5, its own conditions: "Licu iz člana 23. stav (1) ovog zakona koje nije dobilo pozitivnu stručnu procjenu iz člana 24. stav (1) ovog zakona ili nije dobilo pozitivno stručno mišljenje edukatora iz stava (2) ovog člana, centar donosi rješenje o ne ispunjavanju uvjeta za obavljanje hraniteljstva." -/
def c25_5 : FRule Features Outcome :=
  ⟨"čl. 25 st. 5", [⟨fun f => decide (f.trained = false), .always⟩], Outcome.notMet⟩
/-- čl. 25 st. 5 as the grid takes it, minus its exceptions (čl. 50 st. 1: "izuzev srodničkog hranitelja, prije izdavanja rješenja"). -/
def g25_5 : FRule Features Outcome := c25_5.minus [(fun f => decide (f.kin = true))]
/-- čl. 50 st. 3, its own conditions: "Nakon izdavanja rješenja o ispunjavanju uvjeta za obavljanje hraniteljstva centar će srodničkom hranitelju odrediti rok u kojem mora izvršiti osposobljavanje i učestvovanje u edukaciji, odnosno obuci za obavljanje hraniteljstva" -/
def c50_3 : FRule Features Outcome :=
  ⟨"čl. 50 st. 3", [⟨fun f => decide (f.kin = true), .always⟩], Outcome.met⟩
def g50_3 : FRule Features Outcome := c50_3

def rules : List (FRule Features Outcome) :=
  [g25_3, g25_5, g50_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every applicant with a positive assessment. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 25 st. 3, its own conditions: "U roku osam dana od dana pribavljanja pozitivnog stručnog mišljenja edukatora iz stava (2) ovog člana, centar podnosiocu prijave iz člana 23. stav (1) ovog zakona izdaje rješenje o ispunjavanju uvjeta za obavljanje hraniteljstva." -/
def c25_3 : FRule Features Outcome :=
  ⟨"čl. 25 st. 3", [⟨fun f => decide (f.trained = true), .always⟩], Outcome.met⟩
def g25_3 : FRule Features Outcome := c25_3
/-- čl. 25 st. 5, its own conditions: "Licu iz člana 23. stav (1) ovog zakona koje nije dobilo pozitivnu stručnu procjenu iz člana 24. stav (1) ovog zakona ili nije dobilo pozitivno stručno mišljenje edukatora iz stava (2) ovog člana, centar donosi rješenje o ne ispunjavanju uvjeta za obavljanje hraniteljstva." -/
def c25_5 : FRule Features Outcome :=
  ⟨"čl. 25 st. 5", [⟨fun f => decide (f.trained = false), .always⟩], Outcome.notMet⟩
def g25_5 : FRule Features Outcome := c25_5
/-- čl. 50 st. 3, its own conditions: "Nakon izdavanja rješenja o ispunjavanju uvjeta za obavljanje hraniteljstva centar će srodničkom hranitelju odrediti rok u kojem mora izvršiti osposobljavanje i učestvovanje u edukaciji, odnosno obuci za obavljanje hraniteljstva" -/
def c50_3 : FRule Features Outcome :=
  ⟨"čl. 50 st. 3", [⟨fun f => decide (f.kin = true), .always⟩], Outcome.met⟩
def g50_3 : FRule Features Outcome := c50_3

def rules : List (FRule Features Outcome) :=
  [g25_3, g25_5, g50_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every applicant with a positive assessment. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c25_3 : Text.g25_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g25_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c25_5 : Text.g25_5.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g25_5.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c50_3 : Text.g50_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g50_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) = .none := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 25 st. 5", "čl. 50 st. 3"),
      ([], "čl. 50 st. 3", "čl. 25 st. 5")] := by decide

/-- Noexc, a3: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) = .none := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc, a2: every value of the domain has an outcome. -/
theorem noexc_gaps_2 : checkGaps (Noexc.schedule.at a2) Noexc.domain = .none := by decide

/-- Noexc, a3: every value of the domain has an outcome. -/
theorem noexc_gaps_3 : checkGaps (Noexc.schedule.at a3) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c25_3 : Noexc.g25_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g25_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c25_5 : Noexc.g25_5.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g25_5.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c50_3 : Noexc.g50_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g50_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An applicant with a positive expert assessment (čl. 24), by whether he is a kinship carer and whether an educator has given a positive opinion on his training. -/
structure FosterApplicant where
  /-- kinship foster carer -/
  kin : Bool
  /-- a positive opinion of the educator exists -/
  trained : Bool
  deriving DecidableEq, Repr

/-- The measures of a `FosterApplicant`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading FosterApplicant where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `FosterApplicant`. -/
def feat (s : FosterApplicant) : Features := ⟨s.kin, s.trained⟩

/-- čl. 25 st. 5, a duty with its exceptions čl. 50 st. 1. -/
abbrev n_c25_5 : Norm FosterApplicant Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 25 st. 5") Text.c25_5 [(src "čl. 50 st. 1", fun f => decide (f.kin = true))]

/-- čl. 50 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c50_3 : Norm FosterApplicant Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 50 st. 3") Text.c50_3 []

/-- Without the exceptions čl. 25 st. 5 and čl. 50 st. 3 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c25_5_c50_3 : ∀ s, ¬ Collide n_c25_5 n_c50_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.FbihZoh25
