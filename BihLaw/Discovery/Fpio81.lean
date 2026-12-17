import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Fpio81

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fpio-81.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o penzijskom i invalidskom osiguranju čl. 81 st. 2: the floor of the lowest old-age pension, by the years of pensionable service.

* act: Zakon o penzijskom i invalidskom osiguranju, Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26; jurisdiction `fbih`, rank `law`;
  version: the corpus text of 13/18 with its amendments applied (not an official consolidated text; čl. 81 as 6/26 replaced it).
* situation: A beneficiary of an old-age pension whose lowest amount čl. 81 st. 2 fixes, by the years of pensionable service (penzijski staž).
* measures: penzijski staž (godina; čl. 81 st. 2 tač. b: "za 20 godina penzijskog staža i više, a manje od 25 godina").
* gap domain: every old-age pensioner: st. 2 makes the lowest old-age pension depend on the length of pensionable service and gives a floor for each length, from 'manje od 20 godina' to '40 godina … i više' (čl. 81 st. 2: "Najniža starosna penzija zavisi od dužine penzijskog staža").
* reading: Measure: pensionable service in whole years. 'i više' after the count is the lower endpoint, inclusive (MH-525); 'a manje od N godina' the upper, exclusive, so each band is [N, M) and 'za manje od 20 godina' is below 20.
* reading: The outcome is the floor each band fixes for the same pensioner; two bands that met at one length of service would give one pensioner two floors. The search is for an overlap or a gap.
* not modelled (unsupported): čl. 81 st. 1, "Korisniku kome je starosna penzija određena u manjem iznosu od najnižeg iznosa penzije utvrđenog ovim članom isplaćuje se": the payment of the difference up to the lowest amount: no count.
* not modelled (unsupported): čl. 81 st. 3, "Zajamčena penzija pripada osiguraniku koji je ostvario pravo na penziju sa 40 godina staža osiguranja i više": the guaranteed pension, on another measure (staž osiguranja, not penzijski staž) and another outcome (an amount).
* not modelled (unsupported): čl. 81 st. 4, "Korisniku kome je porodična odnosno invalidska penzija određena u manjem iznosu od najnižeg iznosa penzije utvrđenog ovim članom": family and invalidity pensions: another situation.
* not modelled (unsupported): čl. 81 st. 5, "Najviši iznos penzije iznosi 5 (pet) najnižih penzija": the highest pension, a computed amount.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Fpio81

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o penzijskom i invalidskom osiguranju (Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the floor of the lowest old-age pension, as a share of the average pension paid for December of the previous year. -/
inductive Outcome where
  /-- ne može biti niža od 60% -/
  | p60
  /-- ne može biti niža od 65% -/
  | p65
  /-- ne može biti niža od 70% -/
  | p70
  /-- ne može biti niža od 75% -/
  | p75
  /-- ne može biti niža od 85% -/
  | p85
  /-- ne može biti niža od 95% -/
  | p95
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "penzijski staž", unit := "godina" }]

/-- čl. 81 st. 2 tač. a, its own conditions: "a) za manje od 20 godina penzijskog staža ne može biti niža od 60%," -/
def c81_2_a : FRule Features Outcome :=
  ⟨"čl. 81 st. 2 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .lt 20 "godina"))⟩], Outcome.p60⟩
def g81_2_a : FRule Features Outcome := c81_2_a
/-- čl. 81 st. 2 tač. b, its own conditions: "b) za 20 godina penzijskog staža i više, a manje od 25 godina ne može biti niža od 65%," -/
def c81_2_b : FRule Features Outcome :=
  ⟨"čl. 81 st. 2 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 20 "godina")) (.atom (.cmp 0 .lt 25 "godina")))⟩], Outcome.p65⟩
def g81_2_b : FRule Features Outcome := c81_2_b
/-- čl. 81 st. 2 tač. c, its own conditions: "c) za 25 godina penzijskog staža i više, a manje od 30 godina ne može biti niža od 70%," -/
def c81_2_c : FRule Features Outcome :=
  ⟨"čl. 81 st. 2 tač. c", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 25 "godina")) (.atom (.cmp 0 .lt 30 "godina")))⟩], Outcome.p70⟩
def g81_2_c : FRule Features Outcome := c81_2_c
/-- čl. 81 st. 2 tač. d, its own conditions: "d) za 30 godina penzijskog staža i više, a manje od 35 godina ne može biti niža od 75%," -/
def c81_2_d : FRule Features Outcome :=
  ⟨"čl. 81 st. 2 tač. d", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 30 "godina")) (.atom (.cmp 0 .lt 35 "godina")))⟩], Outcome.p75⟩
def g81_2_d : FRule Features Outcome := c81_2_d
/-- čl. 81 st. 2 tač. e, its own conditions: "e) za 35 godina penzijskog staža i više, a manje od 40 godina ne može biti niža od 85%," -/
def c81_2_e : FRule Features Outcome :=
  ⟨"čl. 81 st. 2 tač. e", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 35 "godina")) (.atom (.cmp 0 .lt 40 "godina")))⟩], Outcome.p85⟩
def g81_2_e : FRule Features Outcome := c81_2_e
/-- čl. 81 st. 2 tač. f, its own conditions: "f) za 40 godina penzijskog staža i više, ne može biti niža od 95%." -/
def c81_2_f : FRule Features Outcome :=
  ⟨"čl. 81 st. 2 tač. f", [⟨fun _ => true, (.atom (.cmp 0 .ge 40 "godina"))⟩], Outcome.p95⟩
def g81_2_f : FRule Features Outcome := c81_2_f

def rules : List (FRule Features Outcome) :=
  [g81_2_a, g81_2_b, g81_2_c, g81_2_d, g81_2_e, g81_2_f]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every old-age pensioner: st. 2 makes the lowest old-age pension depend on the length of pensionable service and gives a floor for each length, from 'manje od 20 godina' to '40 godina … i više'. -/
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

theorem text_reach_c81_2_a : Text.g81_2_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g81_2_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c81_2_b : Text.g81_2_b.Holds a0 (Logic.vecFun [20]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g81_2_b.cond a0) = .found [[20]] by decide)
    (List.Mem.head _)

theorem text_reach_c81_2_c : Text.g81_2_c.Holds a0 (Logic.vecFun [25]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g81_2_c.cond a0) = .found [[25]] by decide)
    (List.Mem.head _)

theorem text_reach_c81_2_d : Text.g81_2_d.Holds a0 (Logic.vecFun [30]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g81_2_d.cond a0) = .found [[30]] by decide)
    (List.Mem.head _)

theorem text_reach_c81_2_e : Text.g81_2_e.Holds a0 (Logic.vecFun [35]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g81_2_e.cond a0) = .found [[35]] by decide)
    (List.Mem.head _)

theorem text_reach_c81_2_f : Text.g81_2_f.Holds a0 (Logic.vecFun [40]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g81_2_f.cond a0) = .found [[40]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.Fpio81
