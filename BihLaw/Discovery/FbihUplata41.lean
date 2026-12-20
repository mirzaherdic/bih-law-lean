import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata41

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-41.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 4.1.2-4.1.4: the account each kind of administrative fee of tač. 4.1.1 is paid to.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of one of the kinds of revenue of tač. 4.1.1.
* measures: .
* feature `kind` (`r1` (1. Federalne administrativne takse 722112), `r2` (2. Prihodi od prodaje taksenih maraka 722633), `r3` (3. Kantonalne administrativne takse 722121), `r4` (4. Općinske administrativne takse 722131), `r5` (5. Takse za držanje pasa 722132), `r6` (6. Takse za ovjeravanje dokumenata 722133), `r7` (7. Takse za vjenčanja i druge civilne registracije 722134), `r8` (8. Druge općinske administrativne takse 722135)): vrsta prihoda iz tačke 4.1.1. (čl. 4.1 st. 1: "4.1.1. Vrste javnih prihoda od administrativnih taksi su:").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 4.1.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 4.1 st. 1: "4.1.1. Vrste javnih prihoda od administrativnih taksi su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* reading: Only the payment rules ('uplaćuju se') are rules here; the distribution rules of the section are outside.
* reading: The table of cantonal acts printed after 4.1.3 names the act each canton's fee is set by; it does not change the account.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata41

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 4.1.1. (čl. 4.1 st. 1: "4.1.1. Vrste javnih prihoda od administrativnih taksi su:"). -/
inductive Kind where
  /-- 1. Federalne administrativne takse 722112 (čl. 4.1 st. 1) -/
  | r1
  /-- 2. Prihodi od prodaje taksenih maraka 722633 (čl. 4.1 st. 1) -/
  | r2
  /-- 3. Kantonalne administrativne takse 722121 (čl. 4.1 st. 1) -/
  | r3
  /-- 4. Općinske administrativne takse 722131 (čl. 4.1 st. 1) -/
  | r4
  /-- 5. Takse za držanje pasa 722132 (čl. 4.1 st. 1) -/
  | r5
  /-- 6. Takse za ovjeravanje dokumenata 722133 (čl. 4.1 st. 1) -/
  | r6
  /-- 7. Takse za vjenčanja i druge civilne registracije 722134 (čl. 4.1 st. 1) -/
  | r7
  /-- 8. Druge općinske administrativne takse 722135 (čl. 4.1 st. 1) -/
  | r8
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 4.1.1. (čl. 4.1 st. 1: "4.1.1. Vrste javnih prihoda od administrativnih taksi su:") -/
  kind : Kind
  deriving DecidableEq, Repr

/-- kind = r1 -/
def a0 : Features := ⟨.r1⟩
/-- kind = r2 -/
def a1 : Features := ⟨.r2⟩
/-- kind = r3 -/
def a2 : Features := ⟨.r3⟩
/-- kind = r4 -/
def a3 : Features := ⟨.r4⟩
/-- kind = r5 -/
def a4 : Features := ⟨.r5⟩
/-- kind = r6 -/
def a5 : Features := ⟨.r6⟩
/-- kind = r7 -/
def a6 : Features := ⟨.r7⟩
/-- kind = r8 -/
def a7 : Features := ⟨.r8⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- where the payment rule sends the revenue (the account, or the act it defers to). -/
inductive Outcome where
  /-- računa javnih prihoda budžeta Federacije -/
  | fed
  /-- računa javnih prihoda budžeta kantona -/
  | kant
  /-- računa jedinica lokalne samouprave -/
  | jls
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 4.1 st. 2, its own conditions: "4.1.2. Prihodi iz tačke 4.1.1. rbr. 1. i 2. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije, u skladu sa Zakonom o federalnim administrativnim taksama i Tarifi federalnih upravnih taksi ("Službene novine Federacije BiH'', br. 6/98, 8/00, 45/10, 43/13 i 98/17)." | "4.1.2. Prihodi iz tačke 4.1.1. rbr. 1. i 2. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije, u skladu sa Zakonom o federalnim administrativnim taksama i Tarifi federalnih upravnih taksi ("Službene novine Federacije BiH'', br. 6/98, 8/00, 45/10, 43/13 i 98/17)." -/
def c4d1_2 : FRule Features Outcome :=
  ⟨"čl. 4.1 st. 2", [⟨fun f => decide (f.kind = .r1), .always⟩, ⟨fun f => decide (f.kind = .r2), .always⟩], Outcome.fed⟩
def g4d1_2 : FRule Features Outcome := c4d1_2
/-- čl. 4.1 st. 3, its own conditions: "4.1.3. Prihodi iz tačke 4.1.1. rbr. 3. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta kantona u skladu sa kantonalnim propisima kako slijedi:" -/
def c4d1_3 : FRule Features Outcome :=
  ⟨"čl. 4.1 st. 3", [⟨fun f => decide (f.kind = .r3), .always⟩], Outcome.kant⟩
def g4d1_3 : FRule Features Outcome := c4d1_3
/-- čl. 4.1 st. 4, its own conditions: "4.1.4. Prihodi iz tačke 4.1.1.rbr. 4. do 8. ovog pravilnika uplaćuju se u korist računa jedinica lokalne samouprave u skladu sa propisima jedinica lokalne samouprave." | "4.1.4. Prihodi iz tačke 4.1.1.rbr. 4. do 8. ovog pravilnika uplaćuju se u korist računa jedinica lokalne samouprave u skladu sa propisima jedinica lokalne samouprave." | "4.1.4. Prihodi iz tačke 4.1.1.rbr. 4. do 8. ovog pravilnika uplaćuju se u korist računa jedinica lokalne samouprave u skladu sa propisima jedinica lokalne samouprave." | "4.1.4. Prihodi iz tačke 4.1.1.rbr. 4. do 8. ovog pravilnika uplaćuju se u korist računa jedinica lokalne samouprave u skladu sa propisima jedinica lokalne samouprave." | "4.1.4. Prihodi iz tačke 4.1.1.rbr. 4. do 8. ovog pravilnika uplaćuju se u korist računa jedinica lokalne samouprave u skladu sa propisima jedinica lokalne samouprave." -/
def c4d1_4 : FRule Features Outcome :=
  ⟨"čl. 4.1 st. 4", [⟨fun f => decide (f.kind = .r4), .always⟩, ⟨fun f => decide (f.kind = .r5), .always⟩, ⟨fun f => decide (f.kind = .r6), .always⟩, ⟨fun f => decide (f.kind = .r7), .always⟩, ⟨fun f => decide (f.kind = .r8), .always⟩], Outcome.jls⟩
def g4d1_4 : FRule Features Outcome := c4d1_4

def rules : List (FRule Features Outcome) :=
  [g4d1_2, g4d1_3, g4d1_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 4.1.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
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

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c4d1_2 : Text.g4d1_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4d1_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c4d1_3 : Text.g4d1_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4d1_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c4d1_4 : Text.g4d1_4.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4d1_4.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata41
