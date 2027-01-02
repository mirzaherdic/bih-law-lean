import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsDpb37

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-dpb-37.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton Sarajevo Zakon o dopunskim pravima boraca – branitelja čl. 37 st. 2, 3: the highest amount for housing needs, by the recipient and the purpose.

* act: Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine, Službene novine Kantona Sarajevo 31/22, 8/24, 13/25; jurisdiction `canton-sarajevo`, rank `law`;
  version: 31/22 with 8/24 and 13/25 applied (not an official consolidated text).
* situation: A grant for housing needs, by whether it is one of st. 3 (recipient and purpose together).
* measures: .
* feature `exc` (yes/no): a grant of st. 3: to a holder of a war honour or a family member, for pooling funds to buy a flat (čl. 37 st. 3: "prilikom ostvarivanja prava na udruživanje sredstava za kupovinu stana").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every grant of čl. 37 st. 1 (čl. 37 st. 1: "Za rješavanje stambenih potreba dodjeljuju se jednokratna bespovratna sredstva").
* exception read: čl. 37 st. 2 does not apply where exc = true (čl. 37 st. 3: "Izuzetno od stava (2) ovog člana"): st. 3 calls itself the exception to st. 2
* reading: The two ceilings are compared as the highest amount that applies to a grant, so 15.000 KM and 30.000 KM for one grant would clash.
* reading: Recipient and purpose of st. 3 are one feature: the exception needs both, and a holder of an honour who asks for building material stays under st. 2.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsDpb37

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine (Službene novine Kantona Sarajevo 31/22, 8/24, 13/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine",
    gazette := "Službene novine Kantona Sarajevo 31/22, 8/24, 13/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- a grant of st. 3: to a holder of a war honour or a family member, for pooling funds to buy a flat (čl. 37 st. 3: "prilikom ostvarivanja prava na udruživanje sredstava za kupovinu stana") -/
  exc : Bool
  deriving DecidableEq, Repr

/-- exc = false -/
def a0 : Features := ⟨false⟩
/-- exc = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the highest amount that can be granted. -/
inductive Outcome where
  /-- 15.000 KM -/
  | k15
  /-- 30.000 KM -/
  | k30
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 37 st. 2, its own conditions: "Sredstva iz stava (1) ovog člana mogu se dodijeliti do visine iznosa 15.000 KM." -/
def c37_2 : FRule Features Outcome :=
  ⟨"čl. 37 st. 2", [⟨fun _ => true, .always⟩], Outcome.k15⟩
/-- čl. 37 st. 2 as the grid takes it, minus its exceptions (čl. 37 st. 3: "Izuzetno od stava (2) ovog člana"). -/
def g37_2 : FRule Features Outcome := c37_2.minus [(fun f => decide (f.exc = true))]
/-- čl. 37 st. 3, its own conditions: "Izuzetno od stava (2) ovog člana dobitnicima ratnih priznanja i odlikovanja i članova porodica poginulih, umrlih i nestalih dobitnika ratnih priznanja i odlikovanja prilikom ostvarivanja prava na udruživanje sredstava za kupovinu stana mogu se dodijeliti sredstva do visine iznosa 30.000 KM." -/
def c37_3 : FRule Features Outcome :=
  ⟨"čl. 37 st. 3", [⟨fun f => decide (f.exc = true), .always⟩], Outcome.k30⟩
def g37_3 : FRule Features Outcome := c37_3

def rules : List (FRule Features Outcome) :=
  [g37_2, g37_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every grant of čl. 37 st. 1. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 37 st. 2, its own conditions: "Sredstva iz stava (1) ovog člana mogu se dodijeliti do visine iznosa 15.000 KM." -/
def c37_2 : FRule Features Outcome :=
  ⟨"čl. 37 st. 2", [⟨fun _ => true, .always⟩], Outcome.k15⟩
def g37_2 : FRule Features Outcome := c37_2
/-- čl. 37 st. 3, its own conditions: "Izuzetno od stava (2) ovog člana dobitnicima ratnih priznanja i odlikovanja i članova porodica poginulih, umrlih i nestalih dobitnika ratnih priznanja i odlikovanja prilikom ostvarivanja prava na udruživanje sredstava za kupovinu stana mogu se dodijeliti sredstva do visine iznosa 30.000 KM." -/
def c37_3 : FRule Features Outcome :=
  ⟨"čl. 37 st. 3", [⟨fun f => decide (f.exc = true), .always⟩], Outcome.k30⟩
def g37_3 : FRule Features Outcome := c37_3

def rules : List (FRule Features Outcome) :=
  [g37_2, g37_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every grant of čl. 37 st. 1. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c37_2 : Text.g37_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c37_3 : Text.g37_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 37 st. 2", "čl. 37 st. 3"),
      ([], "čl. 37 st. 3", "čl. 37 st. 2")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c37_2 : Noexc.g37_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g37_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c37_3 : Noexc.g37_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g37_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A grant for housing needs, by whether it is one of st. 3 (recipient and purpose together). -/
structure HousingGrant where
  /-- a grant of st. 3: to a holder of a war honour or a family member, for pooling funds to buy a flat -/
  exc : Bool
  deriving DecidableEq, Repr

/-- The measures of a `HousingGrant`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading HousingGrant where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `HousingGrant`. -/
def feat (s : HousingGrant) : Features := ⟨s.exc⟩

/-- čl. 37 st. 2, a duty with its exceptions čl. 37 st. 3. -/
abbrev n_c37_2 : Norm HousingGrant Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 37 st. 2") Text.c37_2 [(src "čl. 37 st. 3", fun f => decide (f.exc = true))]

/-- čl. 37 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c37_3 : Norm HousingGrant Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 37 st. 3") Text.c37_3 []

/-- Without the exceptions čl. 37 st. 2 and čl. 37 st. 3 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c37_2_c37_3 : ∀ s, ¬ Collide n_c37_2 n_c37_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.KsDpb37
