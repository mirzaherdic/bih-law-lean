import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata81

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-81.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 8.1.2-8.1.5: the account each kind of fines under federal regulations of tač. 8.1.1 is paid to.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of one of the kinds of revenue of tač. 8.1.1 (fines under federal regulations).
* measures: .
* feature `kind` (`r1` (1. Novčane kazne za prekršaje koji su registrovani u registru novčanih kazni i troškovi prekršajnog postupka), `r2` (2. Novčane kazne za krivična djela koje pripadaju Federaciji 723113), `r3` (3. Novčane kazne koje su propisane u članu 16. Zakona o sukobu interesa u organima vlasti u Federaciji Bosne i Hercegovine), `r4` (4. Novčana sredstva po osnovu primjene Zakona o oduzimanju nezakonito stečene imovine krivičnim djelom u Federaciji BiH), `r5` (5. Prihodi od imovinske koristi pribavljeni krivičnim djelom, oduzeti u skladu sa članom 115. Krivičnog zakona Federacije Bosne i Hercegovine), `r6` (6. Prihodi od prodaje oduzete robe po postupku Porezne uprave 723118), `r7` (7. Prihodi od prodaje oduzete robe po pravosnažnim rješenjima 723119)): vrsta prihoda iz tačke 8.1.1. (čl. 8.1 st. 1: "8.1.1. Vrste javnih prihoda od novčanih kazni po federalnim propisima su:").
* the search runs once per feature assignment (7, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 8.1.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 8.1 st. 1: "8.1.1. Vrste javnih prihoda od novčanih kazni po federalnim propisima su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* not modelled (unsupported): čl. 8.1 st. 6, "u platnom nalogu se u polje 14 - Općina unosi šifra općine na čijoj teritoriji je učinjen prekršaj": a rule on field 14 (the municipality code), not on the account; read under semantic.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata81

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 8.1.1. (čl. 8.1 st. 1: "8.1.1. Vrste javnih prihoda od novčanih kazni po federalnim propisima su:"). -/
inductive Kind where
  /-- 1. Novčane kazne za prekršaje koji su registrovani u registru novčanih kazni i troškovi prekršajnog postupka (čl. 8.1 st. 1) -/
  | r1
  /-- 2. Novčane kazne za krivična djela koje pripadaju Federaciji 723113 (čl. 8.1 st. 1) -/
  | r2
  /-- 3. Novčane kazne koje su propisane u članu 16. Zakona o sukobu interesa u organima vlasti u Federaciji Bosne i Hercegovine (čl. 8.1 st. 1) -/
  | r3
  /-- 4. Novčana sredstva po osnovu primjene Zakona o oduzimanju nezakonito stečene imovine krivičnim djelom u Federaciji BiH (čl. 8.1 st. 1) -/
  | r4
  /-- 5. Prihodi od imovinske koristi pribavljeni krivičnim djelom, oduzeti u skladu sa članom 115. Krivičnog zakona Federacije Bosne i Hercegovine (čl. 8.1 st. 1) -/
  | r5
  /-- 6. Prihodi od prodaje oduzete robe po postupku Porezne uprave 723118 (čl. 8.1 st. 1) -/
  | r6
  /-- 7. Prihodi od prodaje oduzete robe po pravosnažnim rješenjima 723119 (čl. 8.1 st. 1) -/
  | r7
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 8.1.1. (čl. 8.1 st. 1: "8.1.1. Vrste javnih prihoda od novčanih kazni po federalnim propisima su:") -/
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

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- where the payment rule sends the revenue (the account, or the act it defers to). -/
inductive Outcome where
  /-- računa javnih prihoda budžeta Federacije -/
  | fed
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 8.1 st. 2, its own conditions: "8.1.2. Prihodi iz tačke 8.1.1.rbr.1 ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije, jednim nalogom za iznos novčane kazne i troškova prekršajnog postupka, u skladu sa Zakonom o prekršajima ("Službene novine Federacije BiH'', br. 63/14)." -/
def c8d1_2 : FRule Features Outcome :=
  ⟨"čl. 8.1 st. 2", [⟨fun f => decide (f.kind = .r1), .always⟩], Outcome.fed⟩
def g8d1_2 : FRule Features Outcome := c8d1_2
/-- čl. 8.1 st. 3, its own conditions: "8.1.3. Prihodi iz tačke 8.1.1. rbr. 2. i 5. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije, jednim nalogom za iznos novčane kazne i troškova krivičnog postupka, u skladu sa Krivičnim zakonom ("Službene novine Federacije BiH'', br. 6/03, 21/04 - ispr., 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16 i 75/17)." | "8.1.3. Prihodi iz tačke 8.1.1. rbr. 2. i 5. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije, jednim nalogom za iznos novčane kazne i troškova krivičnog postupka, u skladu sa Krivičnim zakonom ("Službene novine Federacije BiH'', br. 6/03, 21/04 - ispr., 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16 i 75/17)." -/
def c8d1_3 : FRule Features Outcome :=
  ⟨"čl. 8.1 st. 3", [⟨fun f => decide (f.kind = .r2), .always⟩, ⟨fun f => decide (f.kind = .r5), .always⟩], Outcome.fed⟩
def g8d1_3 : FRule Features Outcome := c8d1_3
/-- čl. 8.1 st. 4, its own conditions: "8.1.4. Prihodi iz tačke 8.1.1. rbr. 3. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije, jednim nalogom za iznos novčane kazne i troškova postupka u skladu sa Zakonom o sukobu interesa u organima vlasti u Federaciji Bosne i Hercegovine ("Službene novine Federacije BiH", broj 70/08)." -/
def c8d1_4 : FRule Features Outcome :=
  ⟨"čl. 8.1 st. 4", [⟨fun f => decide (f.kind = .r3), .always⟩], Outcome.fed⟩
def g8d1_4 : FRule Features Outcome := c8d1_4
/-- čl. 8.1 st. 5, its own conditions: "8.1.5. Prihodi iz tačke 8.1.1. rbr. 4. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije, u skladu sa Zakonom o oduzimanju nezakonito stečene imovine krivičnim djelom u Federaciji Bosne i Hercegovine ("Službene novine Federacije BiH", broj 71/14)." -/
def c8d1_5 : FRule Features Outcome :=
  ⟨"čl. 8.1 st. 5", [⟨fun f => decide (f.kind = .r4), .always⟩], Outcome.fed⟩
def g8d1_5 : FRule Features Outcome := c8d1_5

def rules : List (FRule Features Outcome) :=
  [g8d1_2, g8d1_3, g8d1_4, g8d1_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 8.1.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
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

/-- Text, a5: values of the domain with no outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .found [[]] := by decide

/-- Text, a6: values of the domain with no outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .found [[]] := by decide

theorem text_reach_c8d1_2 : Text.g8d1_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8d1_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8d1_3 : Text.g8d1_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8d1_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8d1_4 : Text.g8d1_4.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8d1_4.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8d1_5 : Text.g8d1_5.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8d1_5.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata81
