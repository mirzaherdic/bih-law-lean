import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata514

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-514.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 5.14.2 and 5.14.3: the account each kind of 'ostale naknade po kantonalnim propisima' of tač. 5.14.1 is paid to.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of one of the kinds of revenue of tač. 5.14.1 (other charges under cantonal regulations).
* measures: .
* feature `kind` (`r1` (1. Kantonalne naknade 722421), `r2` (2. Naknada za troškove smještaja korisnika u ustanove socijalne zaštite), `r3` (3. Naknada za parkirališta 722427), `r4` (4. Ostale kantonalne naknade 722429)): vrsta prihoda iz tačke 5.14.1. (čl. 5.14 st. 1: "5.14.1. Vrste javnih prihoda od ostalih naknada po kantonalnim propisima su:").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 5.14.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 5.14 st. 1: "5.14.1. Vrste javnih prihoda od ostalih naknada po kantonalnim propisima su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* reading: The tables of cantonal acts printed after 5.14.2 and 5.14.3 name the cantons whose acts set the charge; they do not change the account.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata514

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 5.14.1. (čl. 5.14 st. 1: "5.14.1. Vrste javnih prihoda od ostalih naknada po kantonalnim propisima su:"). -/
inductive Kind where
  /-- 1. Kantonalne naknade 722421 (čl. 5.14 st. 1) -/
  | r1
  /-- 2. Naknada za troškove smještaja korisnika u ustanove socijalne zaštite (čl. 5.14 st. 1) -/
  | r2
  /-- 3. Naknada za parkirališta 722427 (čl. 5.14 st. 1) -/
  | r3
  /-- 4. Ostale kantonalne naknade 722429 (čl. 5.14 st. 1) -/
  | r4
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 5.14.1. (čl. 5.14 st. 1: "5.14.1. Vrste javnih prihoda od ostalih naknada po kantonalnim propisima su:") -/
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

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- where the payment rule sends the revenue (the account, or the act it defers to). -/
inductive Outcome where
  /-- račune javnih prihoda budžeta kantona -/
  | kant
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 5.14 st. 2, its own conditions: "5.14.2. Prihodi iz tačke 5.14.1. rbr. 2. ovog pravilnika uplaćuju se na račune javnih prihoda budžeta kantona u skladu sa kantonalnim propisima u kojim su isti doneseni i to:" -/
def c5d14_2 : FRule Features Outcome :=
  ⟨"čl. 5.14 st. 2", [⟨fun f => decide (f.kind = .r2), .always⟩], Outcome.kant⟩
def g5d14_2 : FRule Features Outcome := c5d14_2
/-- čl. 5.14 st. 3, its own conditions: "5.14.3. Prihodi iz tačke 5.14.1. rbr. 3. ovog pravilnika uplaćuju se na račune javnih prihoda budžeta kantona u skladu sa kantonalnim propisima u kojim su isti doneseni i to:" -/
def c5d14_3 : FRule Features Outcome :=
  ⟨"čl. 5.14 st. 3", [⟨fun f => decide (f.kind = .r3), .always⟩], Outcome.kant⟩
def g5d14_3 : FRule Features Outcome := c5d14_3

def rules : List (FRule Features Outcome) :=
  [g5d14_2, g5d14_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 5.14.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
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

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[]] := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: values of the domain with no outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .found [[]] := by decide

theorem text_reach_c5d14_2 : Text.g5d14_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d14_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d14_3 : Text.g5d14_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d14_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata514
