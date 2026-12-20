import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata43

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-43.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 4.3.2 and 4.3.3: the account each kind of communal fee of tač. 4.3.1 is paid to.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of one of the kinds of revenue of tač. 4.3.1.
* measures: .
* feature `kind` (`r1` (1. Kantonalne komunalne takse 722311), `r2` (2. Općinske komunalne takse 722321), `r3` (3. Općinske komunalne naknade za istaknutu firmu 722322), `r4` (4. Ostale općinske komunalne naknade i takse 722329), `r5` (5. Općinske komunalne naknade u skladu sa kantonalnim propisima za posebne namjene 722441)): vrsta prihoda iz tačke 4.3.1. (čl. 4.3 st. 1: "4.3.1. Vrste javnih prihoda od komunalnih taksi su:").
* the search runs once per feature assignment (5, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 4.3.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 4.3 st. 1: "4.3.1. Vrste javnih prihoda od komunalnih taksi su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* reading: Only the payment rules ('uplaćuju se') are rules here; the distribution rules of the section are outside.
* reading: The table of cantonal acts printed after 4.3.2 names the acts of six cantons; it does not change the account.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata43

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 4.3.1. (čl. 4.3 st. 1: "4.3.1. Vrste javnih prihoda od komunalnih taksi su:"). -/
inductive Kind where
  /-- 1. Kantonalne komunalne takse 722311 (čl. 4.3 st. 1) -/
  | r1
  /-- 2. Općinske komunalne takse 722321 (čl. 4.3 st. 1) -/
  | r2
  /-- 3. Općinske komunalne naknade za istaknutu firmu 722322 (čl. 4.3 st. 1) -/
  | r3
  /-- 4. Ostale općinske komunalne naknade i takse 722329 (čl. 4.3 st. 1) -/
  | r4
  /-- 5. Općinske komunalne naknade u skladu sa kantonalnim propisima za posebne namjene 722441 (čl. 4.3 st. 1) -/
  | r5
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 4.3.1. (čl. 4.3 st. 1: "4.3.1. Vrste javnih prihoda od komunalnih taksi su:") -/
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

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- where the payment rule sends the revenue (the account, or the act it defers to). -/
inductive Outcome where
  /-- račune budžeta kantona -/
  | kant
  /-- račune jedinica lokalne samouprave -/
  | jls
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 4.3 st. 2, its own conditions: "4.3.2. Prihodi iz tačke 4.3.1. rbr. 1 ovog pravilnika uplaćuju se na račune budžeta kantona u skladu sa kantonalnim zakonima kako slijedi:" -/
def c4d3_2 : FRule Features Outcome :=
  ⟨"čl. 4.3 st. 2", [⟨fun f => decide (f.kind = .r1), .always⟩], Outcome.kant⟩
def g4d3_2 : FRule Features Outcome := c4d3_2
/-- čl. 4.3 st. 3, its own conditions: "4.3.3. Prihodi iz tačke 4.3.1. rbr. 2 do 5. ovog pravilnika uplaćuju se u skladu sa propisima kantona i jedinica lokalne samouprave na račune jedinica lokalne samouprave." | "4.3.3. Prihodi iz tačke 4.3.1. rbr. 2 do 5. ovog pravilnika uplaćuju se u skladu sa propisima kantona i jedinica lokalne samouprave na račune jedinica lokalne samouprave." | "4.3.3. Prihodi iz tačke 4.3.1. rbr. 2 do 5. ovog pravilnika uplaćuju se u skladu sa propisima kantona i jedinica lokalne samouprave na račune jedinica lokalne samouprave." | "4.3.3. Prihodi iz tačke 4.3.1. rbr. 2 do 5. ovog pravilnika uplaćuju se u skladu sa propisima kantona i jedinica lokalne samouprave na račune jedinica lokalne samouprave." -/
def c4d3_3 : FRule Features Outcome :=
  ⟨"čl. 4.3 st. 3", [⟨fun f => decide (f.kind = .r2), .always⟩, ⟨fun f => decide (f.kind = .r3), .always⟩, ⟨fun f => decide (f.kind = .r4), .always⟩, ⟨fun f => decide (f.kind = .r5), .always⟩], Outcome.jls⟩
def g4d3_3 : FRule Features Outcome := c4d3_3

def rules : List (FRule Features Outcome) :=
  [g4d3_2, g4d3_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 4.3.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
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

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c4d3_2 : Text.g4d3_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4d3_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c4d3_3 : Text.g4d3_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4d3_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata43
