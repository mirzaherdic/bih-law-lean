import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.SbkZvo131

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/sbk-zvo-131.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

SBK Zakon o visokom obrazovanju čl. 131 st. 2 and 3: the national grade an ECTS grade (A to F, FX) is converted to, in the grading system from 1 to 5 and in the one from 5 to 10.

* act: Zakon o visokom obrazovanju, Službene novine Srednjobosanskog kantona 4/13; jurisdiction `canton-srednjobosanski`, rank `law`;
  version: 4/13 as published (no amending act found by MH-193, meta.json).
* situation: One result of an examination or other test of knowledge graded on the ECTS scale (čl. 131 st. 1), at a higher education institution whose statute uses the system from 1 to 5 (st. 2) or the one from 5 to 10 (st. 3) (st. 5: the statute picks one), by the two facts the items of st. 2 and 3 name: the system and the ECTS grade.
* measures: .
* feature `sistem` (`s15` (od 1 (nedovoljan) do 5 (izvrstan)), `s510` (od nedovoljan (5) do izvrstan (10))): sistem ocjenjivanja koji visokoškolska ustanova koristi (čl. 131 st. 5) (čl. 131 st. 5: "Visokoškolska ustanova određuje, svojim statutom, koji se od sistema ocjenjivanja iz stavova (2) ili (3) ovoga člana koristi u ocjenjivanju studenata.").
* feature `ects` (`a` (A), `b` (B), `c` (C), `d` (D), `e` (E), `fx` (FX), `f` (F)): ocjena u skali ECTS-a (čl. 131 st. 1: od A do F; st. 2 tač. e i st. 3 tač. f: FX) (čl. 131 st. 1: "te ECTS skalom ocjenjivanja (ocjenom od A do F) u sistemu ECTS-a").
* the search runs once per feature assignment (14, `assignments`), each a threshold grid.
* gap domain: every result graded on the ECTS scale in either system: čl. 131 st. 1 grades every result in one of the two systems and on the ECTS scale, st. 2 and 3 give the correspondence 'prema sljedećem'; FX is named by st. 2 tač. e and st. 3 tač. f (čl. 131 st. 1: "te ECTS skalom ocjenjivanja (ocjenom od A do F) u sistemu ECTS-a").
* reading: The outcome is the national grade one ECTS grade is converted to, read as exclusive values (Outcomes.exact): a result carries one grade of the system the statute picks (st. 5), and only passing grades go into the index (st. 4).
* reading: Direction: each item is encoded from the ECTS grade to the national grade, the direction 'prevodi se' of tač. d and e (st. 2) and f (st. 3) states; 'i obrnuto' (tač. a–c of st. 2, a–e of st. 3) also maps the national grade back to one letter, which the grid does not search (each national grade of st. 3 names one letter; dovoljan (2) of st. 2 names D in its first clause and takes E by the second, a conversion of E into 2, not a second letter for 2).
* reading: The system is a feature, not a measure: st. 2 and 3 are the two systems st. 1 names ('ili'), and the lead-in of each paragraph gives its items the system ('lead-in' literals).
* reading: st. 3 tač. f prints 'odgovora' for 'odgovara' (a misprint kept in the corpus); it does not change the item's reading.
* not modelled (unsupported): čl. 131 st. 2, "Prolazne ocjene su: izvrstan (5), vrlo dobar (4), dobar (3) i dovoljan (2).": a list of the passing grades of the system, not a rule from the two facts to a grade; read: it agrees with tač. a–e (1 is the only failing grade).
* not modelled (unsupported): čl. 131 st. 3, "Prolazne ocjene su: izvrstan (10), vrlo dobar (9), dobar (8), zadovoljava (7) i dovoljan (6).": as for st. 2: agrees with tač. a–f (5 is the only failing grade).
* not modelled (unsupported): čl. 132 st. 5, "Najmanje potrebno prihvaćeno znanje, vještine i kompetencije studenta za prolazak na predmetu je 55%, a najveće 100%.": a percentage of accepted knowledge, which run.py takes as no measure (only as a share bound in KM); the law gives no band from percentage to grade, read by hand in the leads file.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.SbkZvo131

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o visokom obrazovanju (Službene novine Srednjobosanskog kantona 4/13). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Srednjobosanskog kantona 4/13", article }

/-- sistem ocjenjivanja koji visokoškolska ustanova koristi (čl. 131 st. 5) (čl. 131 st. 5: "Visokoškolska ustanova određuje, svojim statutom, koji se od sistema ocjenjivanja iz stavova (2) ili (3) ovoga člana koristi u ocjenjivanju studenata."). -/
inductive Sistem where
  /-- od 1 (nedovoljan) do 5 (izvrstan) (čl. 131 st. 2) -/
  | s15
  /-- od nedovoljan (5) do izvrstan (10) (čl. 131 st. 3) -/
  | s510
  deriving DecidableEq, Repr

/-- ocjena u skali ECTS-a (čl. 131 st. 1: od A do F; st. 2 tač. e i st. 3 tač. f: FX) (čl. 131 st. 1: "te ECTS skalom ocjenjivanja (ocjenom od A do F) u sistemu ECTS-a"). -/
inductive Ects where
  /-- A (čl. 131 st. 2 tač. a) -/
  | a
  /-- B (čl. 131 st. 2 tač. b) -/
  | b
  /-- C (čl. 131 st. 2 tač. c) -/
  | c
  /-- D (čl. 131 st. 2 tač. d) -/
  | d
  /-- E (čl. 131 st. 2 tač. d) -/
  | e
  /-- FX (čl. 131 st. 2 tač. e) -/
  | fx
  /-- F (čl. 131 st. 2 tač. e) -/
  | f
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- sistem ocjenjivanja koji visokoškolska ustanova koristi (čl. 131 st. 5) (čl. 131 st. 5: "Visokoškolska ustanova određuje, svojim statutom, koji se od sistema ocjenjivanja iz stavova (2) ili (3) ovoga člana koristi u ocjenjivanju studenata.") -/
  sistem : Sistem
  /-- ocjena u skali ECTS-a (čl. 131 st. 1: od A do F; st. 2 tač. e i st. 3 tač. f: FX) (čl. 131 st. 1: "te ECTS skalom ocjenjivanja (ocjenom od A do F) u sistemu ECTS-a") -/
  ects : Ects
  deriving DecidableEq, Repr

/-- sistem = s15, ects = a -/
def a0 : Features := ⟨.s15, .a⟩
/-- sistem = s15, ects = b -/
def a1 : Features := ⟨.s15, .b⟩
/-- sistem = s15, ects = c -/
def a2 : Features := ⟨.s15, .c⟩
/-- sistem = s15, ects = d -/
def a3 : Features := ⟨.s15, .d⟩
/-- sistem = s15, ects = e -/
def a4 : Features := ⟨.s15, .e⟩
/-- sistem = s15, ects = fx -/
def a5 : Features := ⟨.s15, .fx⟩
/-- sistem = s15, ects = f -/
def a6 : Features := ⟨.s15, .f⟩
/-- sistem = s510, ects = a -/
def a7 : Features := ⟨.s510, .a⟩
/-- sistem = s510, ects = b -/
def a8 : Features := ⟨.s510, .b⟩
/-- sistem = s510, ects = c -/
def a9 : Features := ⟨.s510, .c⟩
/-- sistem = s510, ects = d -/
def a10 : Features := ⟨.s510, .d⟩
/-- sistem = s510, ects = e -/
def a11 : Features := ⟨.s510, .e⟩
/-- sistem = s510, ects = fx -/
def a12 : Features := ⟨.s510, .fx⟩
/-- sistem = s510, ects = f -/
def a13 : Features := ⟨.s510, .f⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the grade of the institution's system the ECTS grade is converted to ('odgovara', 'prevodi se'): one result carries one grade. -/
inductive Outcome where
  /-- izvrstan (5) -/
  | o5
  /-- vrlo dobar (4) -/
  | o4
  /-- dobar (3) -/
  | o3
  /-- dovoljan (2) -/
  | o2
  /-- nedovoljan (1) -/
  | o1
  /-- izvrstan (10) -/
  | o10
  /-- vrlo dobar (9) -/
  | o9
  /-- dobar (8) -/
  | o8
  /-- zadovoljava (7) -/
  | o7
  /-- dovoljan (6) -/
  | o6
  /-- nedovoljan (5) -/
  | o5n
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 131 st. 2 tač. a, its own conditions: "ocjena izvrstan (5) odgovara ocjeni A u skali ECTS-a, i obrnuto;" -/
def c131_2_a : FRule Features Outcome :=
  ⟨"čl. 131 st. 2 tač. a", [⟨fun f => decide (f.sistem = .s15) && decide (f.ects = .a), .always⟩], Outcome.o5⟩
def g131_2_a : FRule Features Outcome := c131_2_a
/-- čl. 131 st. 2 tač. b, its own conditions: "ocjena vrlo dobar (4) odgovara ocjeni B u skali ECTS-a, i obrnuto;" -/
def c131_2_b : FRule Features Outcome :=
  ⟨"čl. 131 st. 2 tač. b", [⟨fun f => decide (f.sistem = .s15) && decide (f.ects = .b), .always⟩], Outcome.o4⟩
def g131_2_b : FRule Features Outcome := c131_2_b
/-- čl. 131 st. 2 tač. c, its own conditions: "ocjena dobar (3) odgovara ocjeni C u skali ECTS-a, i obrnuto;" -/
def c131_2_c : FRule Features Outcome :=
  ⟨"čl. 131 st. 2 tač. c", [⟨fun f => decide (f.sistem = .s15) && decide (f.ects = .c), .always⟩], Outcome.o3⟩
def g131_2_c : FRule Features Outcome := c131_2_c
/-- čl. 131 st. 2 tač. d, its own conditions: "ocjena dovoljan (2) odgovara ocjeni D u skali ECTS-a, a ocjene D i E u skali ECTS-a prevodi se u ocjenu dovoljan (2);" | "ocjena dovoljan (2) odgovara ocjeni D u skali ECTS-a, a ocjene D i E u skali ECTS-a prevodi se u ocjenu dovoljan (2);" -/
def c131_2_d : FRule Features Outcome :=
  ⟨"čl. 131 st. 2 tač. d", [⟨fun f => decide (f.sistem = .s15) && decide (f.ects = .d), .always⟩, ⟨fun f => decide (f.sistem = .s15) && decide (f.ects = .e), .always⟩], Outcome.o2⟩
def g131_2_d : FRule Features Outcome := c131_2_d
/-- čl. 131 st. 2 tač. e, its own conditions: "ocjena nedovoljan (1) odgovara ocjeni F u skali ECTS-a, a ocjene F i FX u skali ECTS-a prevode se u ocjenu nedovoljan (1)." | "ocjena nedovoljan (1) odgovara ocjeni F u skali ECTS-a, a ocjene F i FX u skali ECTS-a prevode se u ocjenu nedovoljan (1)." -/
def c131_2_e : FRule Features Outcome :=
  ⟨"čl. 131 st. 2 tač. e", [⟨fun f => decide (f.sistem = .s15) && decide (f.ects = .f), .always⟩, ⟨fun f => decide (f.sistem = .s15) && decide (f.ects = .fx), .always⟩], Outcome.o1⟩
def g131_2_e : FRule Features Outcome := c131_2_e
/-- čl. 131 st. 3 tač. a, its own conditions: "ocjena izvrstan (10) odgovara ocjeni A u skali ECTS-a, i obrnuto;" -/
def c131_3_a : FRule Features Outcome :=
  ⟨"čl. 131 st. 3 tač. a", [⟨fun f => decide (f.sistem = .s510) && decide (f.ects = .a), .always⟩], Outcome.o10⟩
def g131_3_a : FRule Features Outcome := c131_3_a
/-- čl. 131 st. 3 tač. b, its own conditions: "ocjena vrlo dobar (9) odgovara ocjeni B u skali ECTS-a, i obrnuto;" -/
def c131_3_b : FRule Features Outcome :=
  ⟨"čl. 131 st. 3 tač. b", [⟨fun f => decide (f.sistem = .s510) && decide (f.ects = .b), .always⟩], Outcome.o9⟩
def g131_3_b : FRule Features Outcome := c131_3_b
/-- čl. 131 st. 3 tač. c, its own conditions: "ocjena dobar (8) odgovara ocjeni C u skali ECTS-a, i obrnuto;" -/
def c131_3_c : FRule Features Outcome :=
  ⟨"čl. 131 st. 3 tač. c", [⟨fun f => decide (f.sistem = .s510) && decide (f.ects = .c), .always⟩], Outcome.o8⟩
def g131_3_c : FRule Features Outcome := c131_3_c
/-- čl. 131 st. 3 tač. d, its own conditions: "ocjena zadovoljava (7) odgovara ocjeni D u skali ECTS-a, i obrnuto;" -/
def c131_3_d : FRule Features Outcome :=
  ⟨"čl. 131 st. 3 tač. d", [⟨fun f => decide (f.sistem = .s510) && decide (f.ects = .d), .always⟩], Outcome.o7⟩
def g131_3_d : FRule Features Outcome := c131_3_d
/-- čl. 131 st. 3 tač. e, its own conditions: "ocjena dovoljan (6) odgovara ocjeni E u skali ECTS-a, i obrnuto;" -/
def c131_3_e : FRule Features Outcome :=
  ⟨"čl. 131 st. 3 tač. e", [⟨fun f => decide (f.sistem = .s510) && decide (f.ects = .e), .always⟩], Outcome.o6⟩
def g131_3_e : FRule Features Outcome := c131_3_e
/-- čl. 131 st. 3 tač. f, its own conditions: "ocjena nedovoljan (5) odgovora ocjeni F u skali ECTS-a, a ocjene F i FX u skali ECTS-a prevode se u ocjenu nedovoljan (5)." | "ocjena nedovoljan (5) odgovora ocjeni F u skali ECTS-a, a ocjene F i FX u skali ECTS-a prevode se u ocjenu nedovoljan (5)." -/
def c131_3_f : FRule Features Outcome :=
  ⟨"čl. 131 st. 3 tač. f", [⟨fun f => decide (f.sistem = .s510) && decide (f.ects = .f), .always⟩, ⟨fun f => decide (f.sistem = .s510) && decide (f.ects = .fx), .always⟩], Outcome.o5n⟩
def g131_3_f : FRule Features Outcome := c131_3_f

def rules : List (FRule Features Outcome) :=
  [g131_2_a, g131_2_b, g131_2_c, g131_2_d, g131_2_e, g131_3_a, g131_3_b, g131_3_c, g131_3_d, g131_3_e, g131_3_f]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every result graded on the ECTS scale in either system: čl. 131 st. 1 grades every result in one of the two systems and on the ECTS scale, st. 2 and 3 give the correspondence 'prema sljedećem'; FX is named by st. 2 tač. e and st. 3 tač. f. -/
def domain : Condition := .always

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

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: no two rules give different outcomes for any value. -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) = .none := by decide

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

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text, a6: every value of the domain has an outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .none := by decide

/-- Text, a7: every value of the domain has an outcome. -/
theorem text_gaps_7 : checkGaps (Text.schedule.at a7) Text.domain = .none := by decide

/-- Text, a8: every value of the domain has an outcome. -/
theorem text_gaps_8 : checkGaps (Text.schedule.at a8) Text.domain = .none := by decide

/-- Text, a9: every value of the domain has an outcome. -/
theorem text_gaps_9 : checkGaps (Text.schedule.at a9) Text.domain = .none := by decide

/-- Text, a10: every value of the domain has an outcome. -/
theorem text_gaps_10 : checkGaps (Text.schedule.at a10) Text.domain = .none := by decide

/-- Text, a11: every value of the domain has an outcome. -/
theorem text_gaps_11 : checkGaps (Text.schedule.at a11) Text.domain = .none := by decide

/-- Text, a12: every value of the domain has an outcome. -/
theorem text_gaps_12 : checkGaps (Text.schedule.at a12) Text.domain = .none := by decide

/-- Text, a13: every value of the domain has an outcome. -/
theorem text_gaps_13 : checkGaps (Text.schedule.at a13) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c131_2_a : Text.g131_2_a.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g131_2_a.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c131_2_b : Text.g131_2_b.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g131_2_b.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c131_2_c : Text.g131_2_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g131_2_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c131_2_d : Text.g131_2_d.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g131_2_d.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c131_2_e : Text.g131_2_e.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g131_2_e.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c131_3_a : Text.g131_3_a.Holds a7 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g131_3_a.cond a7) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c131_3_b : Text.g131_3_b.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g131_3_b.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c131_3_c : Text.g131_3_c.Holds a9 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g131_3_c.cond a9) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c131_3_d : Text.g131_3_d.Holds a10 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g131_3_d.cond a10) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c131_3_e : Text.g131_3_e.Holds a11 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g131_3_e.cond a11) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c131_3_f : Text.g131_3_f.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g131_3_f.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.SbkZvo131
