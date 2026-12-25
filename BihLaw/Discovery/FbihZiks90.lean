import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZiks90

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-ziks-90.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH law on the execution of sanctions čl. 90 st. 1 and 2: part of the sentence to be served before benefits outside the prison, by the sentence, the offence and the person.

* act: Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24; jurisdiction `fbih`, rank `law`;
  version: 44/98 with 42/99, 12/09, 42/11 and 39/24 applied here (no official consolidated text).
* situation: A prisoner who asks for a benefit used outside the prison (not čl. 89 tač. d), by the length of the sentence in years, the offence and the person.
* measures: trajanje kazne zatvora (godina; čl. 90 st. 2: "(2) Osobama osuđenim na kaznu zatvora od pet do deset godina, koje nisu počinile krivična djela iz stava (1), tačaka a) i b) ovog člana i koje nisu višestruki povratnici, alkoholičari ili ovisnici o drogama, može se odobriti pogodnost koja se koristi van kruga ustanove, nakon izdržane jedne trećine zatvorske kazne.").
* feature `listed` (yes/no): krivično djelo iz stava (1) tačka a) (čl. 90 st. 1 tač. a: "za krivično djelo genocida, zločina protiv čovječnosti, ratnog zločina, terorizma").
* feature `risk` (yes/no): alkoholičar, ovisnik o drogama ili višestruki povratnik (čl. 90 st. 1 tač. c: "alkoholičarima, ovisnicima o drogama ili višestrukim povratnicima").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: čl. 90 st. 3 is a residual rule ('Drugim osuđenicima', after a quarter) and takes every case the first two paragraphs leave.
* reading: 'od pet do deset godina' includes both ends; st. 1 tač. a) says 'do deset', tač. b) 'dužu od deset'.
* reading: 'krivična djela iz stava (1), tačaka a) i b)': tač. b) names a length and no offence, so only the offences of tač. a) are meant.
* not modelled (unsupported): čl. 90 st. 3, "Drugim osuđenicima može se odobriti pogodnost koja se koristi van kruga ustanove nakon izdržane jedne četvrtine zatvorske kazne.": 'Drugim osuđenicima': a residual rule without a condition of its own.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZiks90

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- krivično djelo iz stava (1) tačka a) (čl. 90 st. 1 tač. a: "za krivično djelo genocida, zločina protiv čovječnosti, ratnog zločina, terorizma") -/
  listed : Bool
  /-- alkoholičar, ovisnik o drogama ili višestruki povratnik (čl. 90 st. 1 tač. c: "alkoholičarima, ovisnicima o drogama ili višestrukim povratnicima") -/
  risk : Bool
  deriving DecidableEq, Repr

/-- listed = false, risk = false -/
def a0 : Features := ⟨false, false⟩
/-- listed = false, risk = true -/
def a1 : Features := ⟨false, true⟩
/-- listed = true, risk = false -/
def a2 : Features := ⟨true, false⟩
/-- listed = true, risk = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the part of the sentence before which no benefit is granted. -/
inductive Outcome where
  /-- jedne polovine -/
  | half
  /-- jedne trećine -/
  | third
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje kazne zatvora", unit := "godina" }]

/-- čl. 90 st. 1 tač. a, its own conditions: "osobama osuđenim na kaznu zatvora u trajanju do deset godina za krivično djelo genocida, zločina protiv čovječnosti, ratnog zločina, terorizma" -/
def c90_1_a : FRule Features Outcome :=
  ⟨"čl. 90 st. 1 tač. a", [⟨fun f => decide (f.listed = true), (.atom (.cmp 0 .le 10 "godina"))⟩], Outcome.half⟩
def g90_1_a : FRule Features Outcome := c90_1_a
/-- čl. 90 st. 1 tač. b, its own conditions: "svim osobama osuđenim na kaznu zatvora dužu od deset godina, bez obzira na vrstu krivičnog djela" -/
def c90_1_b : FRule Features Outcome :=
  ⟨"čl. 90 st. 1 tač. b", [⟨fun _ => true, (.atom (.cmp 0 .gt 10 "godina"))⟩], Outcome.half⟩
def g90_1_b : FRule Features Outcome := c90_1_b
/-- čl. 90 st. 1 tač. c, its own conditions: "alkoholičarima, ovisnicima o drogama ili višestrukim povratnicima" -/
def c90_1_c : FRule Features Outcome :=
  ⟨"čl. 90 st. 1 tač. c", [⟨fun f => decide (f.risk = true), .always⟩], Outcome.half⟩
def g90_1_c : FRule Features Outcome := c90_1_c
/-- čl. 90 st. 2, its own conditions: "(2) Osobama osuđenim na kaznu zatvora od pet do deset godina, koje nisu počinile krivična djela iz stava (1), tačaka a) i b) ovog člana i koje nisu višestruki povratnici, alkoholičari ili ovisnici o drogama, može se odobriti pogodnost koja se koristi van kruga ustanove, nakon izdržane jedne trećine zatvorske kazne." -/
def c90_2 : FRule Features Outcome :=
  ⟨"čl. 90 st. 2", [⟨fun f => decide (f.listed = false) && decide (f.risk = false), (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.third⟩
def g90_2 : FRule Features Outcome := c90_2

def rules : List (FRule Features Outcome) :=
  [g90_1_a, g90_1_b, g90_1_c, g90_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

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

theorem text_reach_c90_1_a : Text.g90_1_a.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g90_1_a.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c90_1_b : Text.g90_1_b.Holds a0 (Logic.vecFun [11]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g90_1_b.cond a0) = .found [[11]] by decide)
    (List.Mem.head _)

theorem text_reach_c90_1_c : Text.g90_1_c.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g90_1_c.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c90_2 : Text.g90_2.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g90_2.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihZiks90
