import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhInsp152

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-insp-152.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ŽZH Zakon o inspekcijama čl. 152 st. 3, čl. 141 st. 7 tač. a–c and čl. 141a st. 4: whether an appeal suspends a temporary ban on work, by the ground of the ban.

* act: Zakon o inspekcijama Županije Zapadnohercegovačke, Narodne novine Županije Zapadnohercegovačke 4/09, 12/25; jurisdiction `canton-zapadnohercegovacki`, rank `law`;
  version: the corpus text of 4/09 with 12/25 applied (in force 11. 6. 2025).
* situation: An appeal against a cantonal inspector's decision temporarily banning work, other than those of čl. 141 st. 7 tač. d, by the three grounds of čl. 141 st. 7 tač. a to c and by whether it is the ban of čl. 141a st. 1 for more than two misdemeanours.
* measures: .
* feature `opasnost` (yes/no): poslovanje dovodi u opasnost život i zdravlje ljudi ili nastanak veće materijalne štete (čl. 141 st. 7 tač. a: "ako bi poslovanje i radnje subjekta nadzora dovele u opasnost život i zdravlje ljudi ili nastanak veće materijalne štete").
* feature `uvjeti` (yes/no): subjekt nadzora ne ispunjava uvjete ili radi bez odobrenja (čl. 141 st. 7 tač. b: "ako subjekt nadzora ne ispunjava uvjete za obavljanje djelatnosti ili obavlja djelatnost bez odobrenja nadležnog tijela").
* feature `promet` (yes/no): nastavak rada ugrožava sigurnost prometa ili transport roba (čl. 141 st. 7 tač. c: "ako bi nastavak rada ugrozio sigurnost prometa odnosno siguran transport roba").
* feature `viseOdDva` (yes/no): zabrana rada zbog više od dva prekršaja (čl. 141a st. 1: "postojanje više od dva prekršaja, izreći će upravnu mjeru privremene zabrane rada").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* no gap search: čl. 152 st. 3 is the general rule for every decision on administrative measures, so every appeal has an effect by it unless an exception applies; a gap search would list no case st. 3 does not reach.
* exception read: čl. 152 st. 3 does not apply where opasnost = true (čl. 141 st. 7 tač. a: "ako bi poslovanje i radnje subjekta nadzora dovele u opasnost život i zdravlje ljudi ili nastanak veće materijalne štete"): čl. 152 st. 3 yields where 'ovim ili posebnim zakonom' provides otherwise; čl. 141 st. 7 does so for this ground
* exception read: čl. 152 st. 3 does not apply where uvjeti = true (čl. 141 st. 7 tač. b: "ako subjekt nadzora ne ispunjava uvjete za obavljanje djelatnosti ili obavlja djelatnost bez odobrenja nadležnog tijela"): čl. 152 st. 3 yields where 'ovim ili posebnim zakonom' provides otherwise; čl. 141 st. 7 does so for this ground
* exception read: čl. 152 st. 3 does not apply where promet = true (čl. 141 st. 7 tač. c: "ako bi nastavak rada ugrozio sigurnost prometa odnosno siguran transport roba"): čl. 152 st. 3 yields where 'ovim ili posebnim zakonom' provides otherwise; čl. 141 st. 7 does so for this ground
* exception read: čl. 152 st. 3 does not apply where viseOdDva = true (čl. 141a st. 4: "Žalba na rješenje iz stavka (1) ovog članka ne odgađa izvršenje rješenja"): čl. 152 st. 3 yields where 'ovim ili posebnim zakonom' provides otherwise; čl. 141a st. 4 does so for the ban of its st. 1
* reading: Every situation is an appeal against a temporary ban on work. The three grounds and the ban of čl. 141a st. 1 are yes/no features in the act's own words; the grid leaves them free to occur together.
* reading: An appeal either suspends execution of the decision or does not (Outcomes.exact).
* reading: The mandatory statement of čl. 142 st. 2 tač. e is about the text of the decision, not the effect of the appeal; it is compared with čl. 152 st. 3 by reading (BIH-1513).
* not modelled (unsupported): čl. 141 st. 7 tač. d, "i u drugim slučajevima propisanim posebnim propisima": refers to unnamed special regulations.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhInsp152

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o inspekcijama Županije Zapadnohercegovačke (Narodne novine Županije Zapadnohercegovačke 4/09, 12/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o inspekcijama Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- poslovanje dovodi u opasnost život i zdravlje ljudi ili nastanak veće materijalne štete (čl. 141 st. 7 tač. a: "ako bi poslovanje i radnje subjekta nadzora dovele u opasnost život i zdravlje ljudi ili nastanak veće materijalne štete") -/
  opasnost : Bool
  /-- subjekt nadzora ne ispunjava uvjete ili radi bez odobrenja (čl. 141 st. 7 tač. b: "ako subjekt nadzora ne ispunjava uvjete za obavljanje djelatnosti ili obavlja djelatnost bez odobrenja nadležnog tijela") -/
  uvjeti : Bool
  /-- nastavak rada ugrožava sigurnost prometa ili transport roba (čl. 141 st. 7 tač. c: "ako bi nastavak rada ugrozio sigurnost prometa odnosno siguran transport roba") -/
  promet : Bool
  /-- zabrana rada zbog više od dva prekršaja (čl. 141a st. 1: "postojanje više od dva prekršaja, izreći će upravnu mjeru privremene zabrane rada") -/
  viseOdDva : Bool
  deriving DecidableEq, Repr

/-- opasnost = false, uvjeti = false, promet = false, viseOdDva = false -/
def a0 : Features := ⟨false, false, false, false⟩
/-- opasnost = false, uvjeti = false, promet = false, viseOdDva = true -/
def a1 : Features := ⟨false, false, false, true⟩
/-- opasnost = false, uvjeti = false, promet = true, viseOdDva = false -/
def a2 : Features := ⟨false, false, true, false⟩
/-- opasnost = false, uvjeti = false, promet = true, viseOdDva = true -/
def a3 : Features := ⟨false, false, true, true⟩
/-- opasnost = false, uvjeti = true, promet = false, viseOdDva = false -/
def a4 : Features := ⟨false, true, false, false⟩
/-- opasnost = false, uvjeti = true, promet = false, viseOdDva = true -/
def a5 : Features := ⟨false, true, false, true⟩
/-- opasnost = false, uvjeti = true, promet = true, viseOdDva = false -/
def a6 : Features := ⟨false, true, true, false⟩
/-- opasnost = false, uvjeti = true, promet = true, viseOdDva = true -/
def a7 : Features := ⟨false, true, true, true⟩
/-- opasnost = true, uvjeti = false, promet = false, viseOdDva = false -/
def a8 : Features := ⟨true, false, false, false⟩
/-- opasnost = true, uvjeti = false, promet = false, viseOdDva = true -/
def a9 : Features := ⟨true, false, false, true⟩
/-- opasnost = true, uvjeti = false, promet = true, viseOdDva = false -/
def a10 : Features := ⟨true, false, true, false⟩
/-- opasnost = true, uvjeti = false, promet = true, viseOdDva = true -/
def a11 : Features := ⟨true, false, true, true⟩
/-- opasnost = true, uvjeti = true, promet = false, viseOdDva = false -/
def a12 : Features := ⟨true, true, false, false⟩
/-- opasnost = true, uvjeti = true, promet = false, viseOdDva = true -/
def a13 : Features := ⟨true, true, false, true⟩
/-- opasnost = true, uvjeti = true, promet = true, viseOdDva = false -/
def a14 : Features := ⟨true, true, true, false⟩
/-- opasnost = true, uvjeti = true, promet = true, viseOdDva = true -/
def a15 : Features := ⟨true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- the effect of the appeal on execution. -/
inductive Outcome where
  /-- odgađa izvršenje rješenja -/
  | odgadja
  /-- ne odlaže izvršenje rješenja -/
  | neOdlaze
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 152 st. 3, its own conditions: "Žalba na rješenje županijskog inspektora o upravnim mjerama odgađa izvršenje rješenja ako ovim ili posebnim zakonom nije drugačije određeno." -/
def c152_3 : FRule Features Outcome :=
  ⟨"čl. 152 st. 3", [⟨fun _ => true, .always⟩], Outcome.odgadja⟩
/-- čl. 152 st. 3 as the grid takes it, minus its exceptions (čl. 141 st. 7 tač. a: "ako bi poslovanje i radnje subjekta nadzora dovele u opasnost život i zdravlje ljudi ili nastanak veće materijalne štete"; čl. 141 st. 7 tač. b: "ako subjekt nadzora ne ispunjava uvjete za obavljanje djelatnosti ili obavlja djelatnost bez odobrenja nadležnog tijela"; čl. 141 st. 7 tač. c: "ako bi nastavak rada ugrozio sigurnost prometa odnosno siguran transport roba"; čl. 141a st. 4: "Žalba na rješenje iz stavka (1) ovog članka ne odgađa izvršenje rješenja"). -/
def g152_3 : FRule Features Outcome := c152_3.minus [(fun f => decide (f.opasnost = true)), (fun f => decide (f.uvjeti = true)), (fun f => decide (f.promet = true)), (fun f => decide (f.viseOdDva = true))]
/-- čl. 141 st. 7 tač. a, its own conditions: "ako bi poslovanje i radnje subjekta nadzora dovele u opasnost život i zdravlje ljudi ili nastanak veće materijalne štete;" -/
def c141_7_a : FRule Features Outcome :=
  ⟨"čl. 141 st. 7 tač. a", [⟨fun f => decide (f.opasnost = true), .always⟩], Outcome.neOdlaze⟩
def g141_7_a : FRule Features Outcome := c141_7_a
/-- čl. 141 st. 7 tač. b, its own conditions: "ako subjekt nadzora ne ispunjava uvjete za obavljanje djelatnosti ili obavlja djelatnost bez odobrenja nadležnog tijela;" -/
def c141_7_b : FRule Features Outcome :=
  ⟨"čl. 141 st. 7 tač. b", [⟨fun f => decide (f.uvjeti = true), .always⟩], Outcome.neOdlaze⟩
def g141_7_b : FRule Features Outcome := c141_7_b
/-- čl. 141 st. 7 tač. c, its own conditions: "ako bi nastavak rada ugrozio sigurnost prometa odnosno siguran transport roba;" -/
def c141_7_c : FRule Features Outcome :=
  ⟨"čl. 141 st. 7 tač. c", [⟨fun f => decide (f.promet = true), .always⟩], Outcome.neOdlaze⟩
def g141_7_c : FRule Features Outcome := c141_7_c
/-- čl. 141a st. 4, its own conditions: "Žalba na rješenje iz stavka (1) ovog članka ne odgađa izvršenje rješenja." -/
def c141a_4 : FRule Features Outcome :=
  ⟨"čl. 141a st. 4", [⟨fun f => decide (f.viseOdDva = true), .always⟩], Outcome.neOdlaze⟩
def g141a_4 : FRule Features Outcome := c141a_4

def rules : List (FRule Features Outcome) :=
  [g152_3, g141_7_a, g141_7_b, g141_7_c, g141a_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 152 st. 3, its own conditions: "Žalba na rješenje županijskog inspektora o upravnim mjerama odgađa izvršenje rješenja ako ovim ili posebnim zakonom nije drugačije određeno." -/
def c152_3 : FRule Features Outcome :=
  ⟨"čl. 152 st. 3", [⟨fun _ => true, .always⟩], Outcome.odgadja⟩
def g152_3 : FRule Features Outcome := c152_3
/-- čl. 141 st. 7 tač. a, its own conditions: "ako bi poslovanje i radnje subjekta nadzora dovele u opasnost život i zdravlje ljudi ili nastanak veće materijalne štete;" -/
def c141_7_a : FRule Features Outcome :=
  ⟨"čl. 141 st. 7 tač. a", [⟨fun f => decide (f.opasnost = true), .always⟩], Outcome.neOdlaze⟩
def g141_7_a : FRule Features Outcome := c141_7_a
/-- čl. 141 st. 7 tač. b, its own conditions: "ako subjekt nadzora ne ispunjava uvjete za obavljanje djelatnosti ili obavlja djelatnost bez odobrenja nadležnog tijela;" -/
def c141_7_b : FRule Features Outcome :=
  ⟨"čl. 141 st. 7 tač. b", [⟨fun f => decide (f.uvjeti = true), .always⟩], Outcome.neOdlaze⟩
def g141_7_b : FRule Features Outcome := c141_7_b
/-- čl. 141 st. 7 tač. c, its own conditions: "ako bi nastavak rada ugrozio sigurnost prometa odnosno siguran transport roba;" -/
def c141_7_c : FRule Features Outcome :=
  ⟨"čl. 141 st. 7 tač. c", [⟨fun f => decide (f.promet = true), .always⟩], Outcome.neOdlaze⟩
def g141_7_c : FRule Features Outcome := c141_7_c
/-- čl. 141a st. 4, its own conditions: "Žalba na rješenje iz stavka (1) ovog članka ne odgađa izvršenje rješenja." -/
def c141a_4 : FRule Features Outcome :=
  ⟨"čl. 141a st. 4", [⟨fun f => decide (f.viseOdDva = true), .always⟩], Outcome.neOdlaze⟩
def g141a_4 : FRule Features Outcome := c141a_4

def rules : List (FRule Features Outcome) :=
  [g152_3, g141_7_a, g141_7_b, g141_7_c, g141a_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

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

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: no two rules give different outcomes for any value. -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c152_3 : Text.g152_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g152_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c141_7_a : Text.g141_7_a.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g141_7_a.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c141_7_b : Text.g141_7_b.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g141_7_b.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c141_7_c : Text.g141_7_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g141_7_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c141a_4 : Text.g141a_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g141a_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 152 st. 3", "čl. 141a st. 4"),
      ([], "čl. 141a st. 4", "čl. 152 st. 3")] := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 152 st. 3", "čl. 141 st. 7 tač. c"),
      ([], "čl. 141 st. 7 tač. c", "čl. 152 st. 3")] := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 152 st. 3", "čl. 141 st. 7 tač. c"),
      ([], "čl. 152 st. 3", "čl. 141a st. 4"),
      ([], "čl. 141 st. 7 tač. c", "čl. 152 st. 3"),
      ([], "čl. 141a st. 4", "čl. 152 st. 3")] := by decide

/-- Noexc, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) =
    .found [([], "čl. 152 st. 3", "čl. 141 st. 7 tač. b"),
      ([], "čl. 141 st. 7 tač. b", "čl. 152 st. 3")] := by decide

/-- Noexc, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) =
    .found [([], "čl. 152 st. 3", "čl. 141 st. 7 tač. b"),
      ([], "čl. 152 st. 3", "čl. 141a st. 4"),
      ([], "čl. 141 st. 7 tač. b", "čl. 152 st. 3"),
      ([], "čl. 141a st. 4", "čl. 152 st. 3")] := by decide

/-- Noexc, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) =
    .found [([], "čl. 152 st. 3", "čl. 141 st. 7 tač. b"),
      ([], "čl. 152 st. 3", "čl. 141 st. 7 tač. c"),
      ([], "čl. 141 st. 7 tač. b", "čl. 152 st. 3"),
      ([], "čl. 141 st. 7 tač. c", "čl. 152 st. 3")] := by decide

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 152 st. 3", "čl. 141 st. 7 tač. b"),
      ([], "čl. 152 st. 3", "čl. 141 st. 7 tač. c"),
      ([], "čl. 152 st. 3", "čl. 141a st. 4"),
      ([], "čl. 141 st. 7 tač. b", "čl. 152 st. 3"),
      ([], "čl. 141 st. 7 tač. c", "čl. 152 st. 3"),
      ([], "čl. 141a st. 4", "čl. 152 st. 3")] := by decide

/-- Noexc, a8: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_8 : checkOverlaps (Noexc.schedule.at a8) =
    .found [([], "čl. 152 st. 3", "čl. 141 st. 7 tač. a"),
      ([], "čl. 141 st. 7 tač. a", "čl. 152 st. 3")] := by decide

/-- Noexc, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_9 : checkOverlaps (Noexc.schedule.at a9) =
    .found [([], "čl. 152 st. 3", "čl. 141 st. 7 tač. a"),
      ([], "čl. 152 st. 3", "čl. 141a st. 4"),
      ([], "čl. 141 st. 7 tač. a", "čl. 152 st. 3"),
      ([], "čl. 141a st. 4", "čl. 152 st. 3")] := by decide

/-- Noexc, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_10 : checkOverlaps (Noexc.schedule.at a10) =
    .found [([], "čl. 152 st. 3", "čl. 141 st. 7 tač. a"),
      ([], "čl. 152 st. 3", "čl. 141 st. 7 tač. c"),
      ([], "čl. 141 st. 7 tač. a", "čl. 152 st. 3"),
      ([], "čl. 141 st. 7 tač. c", "čl. 152 st. 3")] := by decide

/-- Noexc, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_11 : checkOverlaps (Noexc.schedule.at a11) =
    .found [([], "čl. 152 st. 3", "čl. 141 st. 7 tač. a"),
      ([], "čl. 152 st. 3", "čl. 141 st. 7 tač. c"),
      ([], "čl. 152 st. 3", "čl. 141a st. 4"),
      ([], "čl. 141 st. 7 tač. a", "čl. 152 st. 3"),
      ([], "čl. 141 st. 7 tač. c", "čl. 152 st. 3"),
      ([], "čl. 141a st. 4", "čl. 152 st. 3")] := by decide

/-- Noexc, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_12 : checkOverlaps (Noexc.schedule.at a12) =
    .found [([], "čl. 152 st. 3", "čl. 141 st. 7 tač. a"),
      ([], "čl. 152 st. 3", "čl. 141 st. 7 tač. b"),
      ([], "čl. 141 st. 7 tač. a", "čl. 152 st. 3"),
      ([], "čl. 141 st. 7 tač. b", "čl. 152 st. 3")] := by decide

/-- Noexc, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_13 : checkOverlaps (Noexc.schedule.at a13) =
    .found [([], "čl. 152 st. 3", "čl. 141 st. 7 tač. a"),
      ([], "čl. 152 st. 3", "čl. 141 st. 7 tač. b"),
      ([], "čl. 152 st. 3", "čl. 141a st. 4"),
      ([], "čl. 141 st. 7 tač. a", "čl. 152 st. 3"),
      ([], "čl. 141 st. 7 tač. b", "čl. 152 st. 3"),
      ([], "čl. 141a st. 4", "čl. 152 st. 3")] := by decide

/-- Noexc, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_14 : checkOverlaps (Noexc.schedule.at a14) =
    .found [([], "čl. 152 st. 3", "čl. 141 st. 7 tač. a"),
      ([], "čl. 152 st. 3", "čl. 141 st. 7 tač. b"),
      ([], "čl. 152 st. 3", "čl. 141 st. 7 tač. c"),
      ([], "čl. 141 st. 7 tač. a", "čl. 152 st. 3"),
      ([], "čl. 141 st. 7 tač. b", "čl. 152 st. 3"),
      ([], "čl. 141 st. 7 tač. c", "čl. 152 st. 3")] := by decide

/-- Noexc, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_15 : checkOverlaps (Noexc.schedule.at a15) =
    .found [([], "čl. 152 st. 3", "čl. 141 st. 7 tač. a"),
      ([], "čl. 152 st. 3", "čl. 141 st. 7 tač. b"),
      ([], "čl. 152 st. 3", "čl. 141 st. 7 tač. c"),
      ([], "čl. 152 st. 3", "čl. 141a st. 4"),
      ([], "čl. 141 st. 7 tač. a", "čl. 152 st. 3"),
      ([], "čl. 141 st. 7 tač. b", "čl. 152 st. 3"),
      ([], "čl. 141 st. 7 tač. c", "čl. 152 st. 3"),
      ([], "čl. 141a st. 4", "čl. 152 st. 3")] := by decide

theorem noexc_reach_c152_3 : Noexc.g152_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g152_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c141_7_a : Noexc.g141_7_a.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g141_7_a.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c141_7_b : Noexc.g141_7_b.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g141_7_b.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c141_7_c : Noexc.g141_7_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g141_7_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c141a_4 : Noexc.g141a_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g141a_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An appeal against a cantonal inspector's decision temporarily banning work, other than those of čl. 141 st. 7 tač. d, by the three grounds of čl. 141 st. 7 tač. a to c and by whether it is the ban of čl. 141a st. 1 for more than two misdemeanours. -/
structure TemporaryBanAppeal where
  /-- poslovanje dovodi u opasnost život i zdravlje ljudi ili nastanak veće materijalne štete -/
  opasnost : Bool
  /-- subjekt nadzora ne ispunjava uvjete ili radi bez odobrenja -/
  uvjeti : Bool
  /-- nastavak rada ugrožava sigurnost prometa ili transport roba -/
  promet : Bool
  /-- zabrana rada zbog više od dva prekršaja -/
  viseOdDva : Bool
  deriving DecidableEq, Repr

/-- The measures of a `TemporaryBanAppeal`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading TemporaryBanAppeal where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `TemporaryBanAppeal`. -/
def feat (s : TemporaryBanAppeal) : Features := ⟨s.opasnost, s.uvjeti, s.promet, s.viseOdDva⟩

/-- čl. 152 st. 3, a duty with its exceptions čl. 141 st. 7 tač. a, čl. 141 st. 7 tač. b, čl. 141 st. 7 tač. c, čl. 141a st. 4. -/
abbrev n_c152_3 : Norm TemporaryBanAppeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 152 st. 3") Text.c152_3 [(src "čl. 141 st. 7 tač. a", fun f => decide (f.opasnost = true)), (src "čl. 141 st. 7 tač. b", fun f => decide (f.uvjeti = true)), (src "čl. 141 st. 7 tač. c", fun f => decide (f.promet = true)), (src "čl. 141a st. 4", fun f => decide (f.viseOdDva = true))]

/-- čl. 141a st. 4, a duty with no exception written elsewhere. -/
abbrev n_c141a_4 : Norm TemporaryBanAppeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 141a st. 4") Text.c141a_4 []

/-- čl. 141 st. 7 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c141_7_c : Norm TemporaryBanAppeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 141 st. 7 tač. c") Text.c141_7_c []

/-- čl. 141 st. 7 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c141_7_b : Norm TemporaryBanAppeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 141 st. 7 tač. b") Text.c141_7_b []

/-- čl. 141 st. 7 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c141_7_a : Norm TemporaryBanAppeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 141 st. 7 tač. a") Text.c141_7_a []

/-- Without the exceptions čl. 152 st. 3 and čl. 141a st. 4 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c152_3_c141a_4 : ∀ s, ¬ Collide n_c152_3 n_c141a_4 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 152 st. 3 and čl. 141 st. 7 tač. c collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c152_3_c141_7_c : ∀ s, ¬ Collide n_c152_3 n_c141_7_c s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 152 st. 3 and čl. 141 st. 7 tač. b collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c152_3_c141_7_b : ∀ s, ¬ Collide n_c152_3 n_c141_7_b s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 152 st. 3 and čl. 141 st. 7 tač. a collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c152_3_c141_7_a : ∀ s, ¬ Collide n_c152_3 n_c141_7_a s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.ZzhInsp152
