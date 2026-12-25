import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZiks23

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-ziks-23.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH law on the execution of sanctions čl. 23 st. 8: who decides on an absence from house arrest, by its length.

* act: Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24; jurisdiction `fbih`, rank `law`;
  version: 44/98 with 42/99, 12/09, 42/11 and 39/24 applied here (no official consolidated text).
* situation: A request of a person in house arrest with electronic monitoring to be absent, by the length of the absence in hours.
* measures: trajanje odsustvovanja (sat; čl. 23 st. 8: "O zahtjevu za odsustvovanje u trajanju do 24 sata odlučuje direktor ustanove na čijem teritoriju osuđenik izdržava kućni zatvor sa elektronskim nadzorom, a o odsustvovanju u trajanju dužem od 24 sata odlučuje nadležni sud na zahtjev osuđene osobe.").
* gap domain: every request for absence (čl. 23 st. 7: "Na zahtjev osuđene osobe posebnom odlukom može joj se odobriti odsustvovanje iz prostorija u kojima stanuje za određeni vremenski period u opravdanim slučajevima.").

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZiks23

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- who decides on the request. -/
inductive Outcome where
  /-- direktor ustanove -/
  | director
  /-- nadležni sud -/
  | court
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje odsustvovanja", unit := "sat" }]

/-- čl. 23 st. 8 clause 1, its own conditions: "O zahtjevu za odsustvovanje u trajanju do 24 sata odlučuje direktor ustanove" -/
def c23_8_k1 : FRule Features Outcome :=
  ⟨"čl. 23 st. 8 clause 1", [⟨fun _ => true, (.atom (.cmp 0 .le 24 "sat"))⟩], Outcome.director⟩
def g23_8_k1 : FRule Features Outcome := c23_8_k1
/-- čl. 23 st. 8 clause 2, its own conditions: "o odsustvovanju u trajanju dužem od 24 sata odlučuje nadležni sud" -/
def c23_8_k2 : FRule Features Outcome :=
  ⟨"čl. 23 st. 8 clause 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 24 "sat"))⟩], Outcome.court⟩
def g23_8_k2 : FRule Features Outcome := c23_8_k2

def rules : List (FRule Features Outcome) :=
  [g23_8_k1, g23_8_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every request for absence. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c23_8_k1 : Text.g23_8_k1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g23_8_k1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c23_8_k2 : Text.g23_8_k2.Holds a0 (Logic.vecFun [25]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g23_8_k2.cond a0) = .found [[25]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihZiks23
