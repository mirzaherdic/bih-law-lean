import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata72

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-72.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 7.2.3 and 7.2.4: the account each kind of arrears of tourist membership fees and sojourn tax of tač. 7.2.2 is paid to.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of one of the kinds of revenue of tač. 7.2.2.
* measures: .
* feature `kind` (`r3` (3. Članarine turističkih zajednica 722592), `r4` (4. Boravišna taksa 722593)): vrsta prihoda iz tačke 7.2.2. (čl. 7.2 st. 2: "7.2.2. Zaostale uplate javnih prihoda od turističkih članarina i boravišne takse su:").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 7.2.2.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 7.2 st. 2: "7.2.2. Zaostale uplate javnih prihoda od turističkih članarina i boravišne takse su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* reading: Only the payment rules ('uplaćuju se') are rules here; the distribution rules of the section are outside.
* reading: The table of 7.2.2 is numbered 3 and 4 (as printed); the kinds are those two rows.
* not modelled (unsupported): čl. 7.2 st. 4, "koji od ukupno prikupljenih sredstava raspoređuje 20% na račun javnih prihoda Budžeta Federacije": a distribution rule, not a payment rule; read under semantic.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata72

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 7.2.2. (čl. 7.2 st. 2: "7.2.2. Zaostale uplate javnih prihoda od turističkih članarina i boravišne takse su:"). -/
inductive Kind where
  /-- 3. Članarine turističkih zajednica 722592 (čl. 7.2 st. 2) -/
  | r3
  /-- 4. Boravišna taksa 722593 (čl. 7.2 st. 2) -/
  | r4
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 7.2.2. (čl. 7.2 st. 2: "7.2.2. Zaostale uplate javnih prihoda od turističkih članarina i boravišne takse su:") -/
  kind : Kind
  deriving DecidableEq, Repr

/-- kind = r3 -/
def a0 : Features := ⟨.r3⟩
/-- kind = r4 -/
def a1 : Features := ⟨.r4⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- where the payment rule sends the revenue (the account, or the act it defers to). -/
inductive Outcome where
  /-- u korist računa javnih prihoda kantonalnih turističkih zajednica, odnosno budžeta kantona u omjeru 80% i u korist računa javnih prihoda Budžeta Federacije u omjeru 20% -/
  | s8020
  /-- u korist računa javnih prihoda kantonalnih turističkih zajednica, odnosno budžeta kantona, -/
  | tz
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 7.2 st. 3, its own conditions: "7.2.3. Prihodi iz tačke 7.2.2. rbr. 3. ovog pravilnika uplaćuju se u korist računa javnih prihoda kantonalnih turističkih zajednica, odnosno budžeta kantona u omjeru 80% i u korist računa javnih prihoda Budžeta Federacije u omjeru 20%." -/
def c7d2_3 : FRule Features Outcome :=
  ⟨"čl. 7.2 st. 3", [⟨fun f => decide (f.kind = .r3), .always⟩], Outcome.s8020⟩
def g7d2_3 : FRule Features Outcome := c7d2_3
/-- čl. 7.2 st. 4, its own conditions: "7.2.4. Prihodi iz tačke 7.2.2. rbr. 4. ovog pravilnika uplaćuju se u korist računa javnih prihoda kantonalnih turističkih zajednica, odnosno budžeta kantona," -/
def c7d2_4 : FRule Features Outcome :=
  ⟨"čl. 7.2 st. 4", [⟨fun f => decide (f.kind = .r4), .always⟩], Outcome.tz⟩
def g7d2_4 : FRule Features Outcome := c7d2_4

def rules : List (FRule Features Outcome) :=
  [g7d2_3, g7d2_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 7.2.2.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
def domain : Condition := .always

end Text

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

theorem text_reach_c7d2_3 : Text.g7d2_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g7d2_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c7d2_4 : Text.g7d2_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g7d2_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata72
