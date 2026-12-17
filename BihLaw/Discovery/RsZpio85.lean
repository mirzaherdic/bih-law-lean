import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsZpio85

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-zpio-85.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Zakon o penzijskom i invalidskom osiguranju čl. 85 st. 3: the floor of the lowest old-age and invalidity pension by the length of pension service.

* act: Zakon o penzijskom i invalidskom osiguranju, Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS); jurisdiction `rs`, rank `law`;
  version: the corpus consolidation of 134/11 with the later amendments and Constitutional Court decisions of the gazette list applied (not an official consolidated text); čl. 85 as in force.
* situation: The lowest old-age or invalidity pension on the account of the Republic (čl. 85 st. 3), by the pensioner's pension service in completed years.
* measures: dužina penzijskog staža (godina) (godina; čl. 85 st. 3: "zavisi od dužine penzijskog staža").
* gap domain: every lowest old-age or invalidity pension with 15 or more years of pension service: the bands of st. 3 begin at 15 years (tač. a), and below 15 years only the floor of st. 2 applies (čl. 85 st. 3: "Najniža starosna i invalidska penzija na teret Republike zavisi od dužine penzijskog staža i određuje se u procentu od prosječne penzije na teret Republike isplaćene za decembar prethodne godine:").
* reading: Pension service in completed years. Every band edge is a whole number of years with 'i više' (from) and 'manje od' (below), so counting completed years puts each pension in the same band as counting the days would: x years and some months is in [15, 20) exactly when its completed years are 15 to 19.
* reading: 'za 15 godina penzijskog staža i više a manje od 20 godina': from 15 (ge, the 'i više' after the count) and below 20 (lt).
* reading: The outcome is the band's floor; two different floors for one pension clash (Outcomes.exact). The floors are lower bounds ('ne može biti niža od'), and two lower bounds of one pension are compatible, so a collision here would be a lead to reread, not a duty conflict by itself.
* not modelled (unsupported): čl. 85 st. 2, "Najniža penzija ne može biti niža od 50% od prosječne penzije na teret Republike isplaćene za decembar prethodne godine.": a floor for every lowest pension, below each floor of st. 3: lower bounds of one pension are compatible, so it cannot clash with a band; it is the only floor below 15 years of service, which is why the gap domain starts at 15.
* not modelled (unsupported): čl. 85 st. 1, "Korisniku kome je penzija određena u manjem iznosu od najnižeg iznosa penzije utvrđenog ovim članom isplaćuje se najniža penzija.": the duty to pay the lowest pension where the pension determined is lower: a pension amount compared with a computed floor (a share of an average), which the grid does not take.
* not modelled (unsupported): čl. 85 st. 4, "Vlada donosi akt o određivanju iznosa najniže penzije.": a competence of the Government to set the amounts by an act; no condition on the length of service.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsZpio85

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o penzijskom i invalidskom osiguranju (Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the floor of the lowest pension, as a share of the average pension on the account of the Republic paid for December of the previous year. -/
inductive Outcome where
  /-- ne može biti niža od 60% -/
  | p60
  /-- ne može biti niža od 70% -/
  | p70
  /-- ne može biti niža od 80% -/
  | p80
  /-- ne može biti niža od prosječne penzije -/
  | prosjek
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "dužina penzijskog staža (godina)", unit := "godina" }]

/-- čl. 85 st. 3 tač. a, its own conditions: "za 15 godina penzijskog staža i više a manje od 20 godina ne može biti niža od 60%" -/
def c85_3_a : FRule Features Outcome :=
  ⟨"čl. 85 st. 3 tač. a", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 15 "godina")) (.atom (.cmp 0 .lt 20 "godina")))⟩], Outcome.p60⟩
def g85_3_a : FRule Features Outcome := c85_3_a
/-- čl. 85 st. 3 tač. b, its own conditions: "za 20 godina penzijskog staža i više a manje od 30 godina ne može biti niža od 70%" -/
def c85_3_b : FRule Features Outcome :=
  ⟨"čl. 85 st. 3 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 20 "godina")) (.atom (.cmp 0 .lt 30 "godina")))⟩], Outcome.p70⟩
def g85_3_b : FRule Features Outcome := c85_3_b
/-- čl. 85 st. 3 tač. v, its own conditions: "za 30 godina penzijskog staža i više a manje od 40 godina ne može biti niža od 80%" -/
def c85_3_v : FRule Features Outcome :=
  ⟨"čl. 85 st. 3 tač. v", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 30 "godina")) (.atom (.cmp 0 .lt 40 "godina")))⟩], Outcome.p80⟩
def g85_3_v : FRule Features Outcome := c85_3_v
/-- čl. 85 st. 3 tač. g, its own conditions: "za 40 godina penzijskog staža i više ne može biti niža od prosječne penzije na teret Republike isplaćene za decembar prethodne godine" -/
def c85_3_g : FRule Features Outcome :=
  ⟨"čl. 85 st. 3 tač. g", [⟨fun _ => true, (.atom (.cmp 0 .ge 40 "godina"))⟩], Outcome.prosjek⟩
def g85_3_g : FRule Features Outcome := c85_3_g

def rules : List (FRule Features Outcome) :=
  [g85_3_a, g85_3_b, g85_3_v, g85_3_g]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every lowest old-age or invalidity pension with 15 or more years of pension service: the bands of st. 3 begin at 15 years (tač. a), and below 15 years only the floor of st. 2 applies. -/
def domain : Condition := (.atom (.cmp 0 .ge 15 "godina"))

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

theorem text_reach_c85_3_a : Text.g85_3_a.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g85_3_a.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c85_3_b : Text.g85_3_b.Holds a0 (Logic.vecFun [20]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g85_3_b.cond a0) = .found [[20]] by decide)
    (List.Mem.head _)

theorem text_reach_c85_3_v : Text.g85_3_v.Holds a0 (Logic.vecFun [30]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g85_3_v.cond a0) = .found [[30]] by decide)
    (List.Mem.head _)

theorem text_reach_c85_3_g : Text.g85_3_g.Holds a0 (Logic.vecFun [40]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g85_3_g.cond a0) = .found [[40]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsZpio85
