import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata44

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-44.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 4.4.2-4.4.5: the account each kind of other fee of tač. 4.4.1 is paid to.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of one of the kinds of revenue of tač. 4.4.1.
* measures: .
* feature `kind` (`r1` (1. Takse za detašmane 722111), `r2` (2. Putničke takse – naknade za unaprjeđenje avio prometa u Federaciji 722113), `r3` (3. Posebna taksa za izmirenje duga za isporuku prirodnog gasa 722115), `r4` (4. Taksa za uspostavu rezervi naftnih derivata 722116)): vrsta prihoda iz tačke 4.4.1. (čl. 4.4 st. 1: "4.4.1. Vrste javnih prihoda od ostalih taksi su:").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 4.4.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 4.4 st. 1: "4.4.1. Vrste javnih prihoda od ostalih taksi su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* reading: Only the payment rules ('uplaćuju se') are rules here; the distribution rules of the section are outside.
* reading: Tač. 4.4.5 defers to the Zakon o naftnim derivatima and its sub-point 4.4.5.1 names the account (the Federation budget); both are read as one payment rule.
* not modelled (unsupported): čl. 4.4 st. 5, "4.4.5.2. Prijenos na poseban namjenski podračun Jedinstvenog računa Trezora Federacije Bosne i Hercegovine, raspolaganje i namjena trošenja ovih sredstava vršit će se u skladu sa procedurama o otvaranju namjenskih podračuna": the transfer to a sub-account of the Treasury after payment, not where a kind is paid; read under semantic.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata44

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 4.4.1. (čl. 4.4 st. 1: "4.4.1. Vrste javnih prihoda od ostalih taksi su:"). -/
inductive Kind where
  /-- 1. Takse za detašmane 722111 (čl. 4.4 st. 1) -/
  | r1
  /-- 2. Putničke takse – naknade za unaprjeđenje avio prometa u Federaciji 722113 (čl. 4.4 st. 1) -/
  | r2
  /-- 3. Posebna taksa za izmirenje duga za isporuku prirodnog gasa 722115 (čl. 4.4 st. 1) -/
  | r3
  /-- 4. Taksa za uspostavu rezervi naftnih derivata 722116 (čl. 4.4 st. 1) -/
  | r4
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 4.4.1. (čl. 4.4 st. 1: "4.4.1. Vrste javnih prihoda od ostalih taksi su:") -/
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
  /-- račun budžeta Federacije -/
  | fed
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 4.4 st. 2, its own conditions: "4.4.2. Prihodi iz tačke 4.4.1.rbr.1 ovog pravilnika uplaćuju se u skladu sa Zakonom o vanjskotrgovinskom poslovanju Federacije Bosne i Hercegovine ("Službene novine Federacije BiH'', br. 2/95) na račun budžeta Federacije." -/
def c4d4_2 : FRule Features Outcome :=
  ⟨"čl. 4.4 st. 2", [⟨fun f => decide (f.kind = .r1), .always⟩], Outcome.fed⟩
def g4d4_2 : FRule Features Outcome := c4d4_2
/-- čl. 4.4 st. 3, its own conditions: "4.4.3. Prihodi iz tačke 4.4.1. rbr. 2. ovog pravilnika uplaćuju se u skladu sa Odlukom o putničkoj taksi – naknadi za razvoj i unapređenje avio prijevoza u Federaciji Bosne i Hercegovine ("Službene novine Federacije BiH", broj 8/05, 35/10, 61/12 i 30/13) na račun budžeta Federacije." -/
def c4d4_3 : FRule Features Outcome :=
  ⟨"čl. 4.4 st. 3", [⟨fun f => decide (f.kind = .r2), .always⟩], Outcome.fed⟩
def g4d4_3 : FRule Features Outcome := c4d4_3
/-- čl. 4.4 st. 4, its own conditions: "4.4.4. Prihodi iz tačke 4.4.1. rbr. 3. ovog pravilnika uplaćuju se u skladu sa Odlukom o posebnoj taksi za izmirenje duga Ruskoj Federaciji za isporuku prirodnog gasa u periodu 1992-1995. godina ("Službene novine Federacije BiH", br. 8/09, 28/09, 16/14 i 42/15) na račun budžeta Federacije." -/
def c4d4_4 : FRule Features Outcome :=
  ⟨"čl. 4.4 st. 4", [⟨fun f => decide (f.kind = .r3), .always⟩], Outcome.fed⟩
def g4d4_4 : FRule Features Outcome := c4d4_4
/-- čl. 4.4 st. 5, its own conditions: "4.4.5. Prihodi iz tačke 4.4.1. rbr. 4. ovog pravilnika uplaćuju se u skladu sa Zakonom o naftnim derivatima u Federaciji BiH ("Službene novine Federacije BiH", broj 52/14). 4.4.5.1. Uplata takse za uspostavu rezervi naftnih derivata vrši se na račun Budžeta Federacije" -/
def c4d4_5 : FRule Features Outcome :=
  ⟨"čl. 4.4 st. 5", [⟨fun f => decide (f.kind = .r4), .always⟩], Outcome.fed⟩
def g4d4_5 : FRule Features Outcome := c4d4_5

def rules : List (FRule Features Outcome) :=
  [g4d4_2, g4d4_3, g4d4_4, g4d4_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 4.4.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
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

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c4d4_2 : Text.g4d4_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4d4_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c4d4_3 : Text.g4d4_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4d4_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c4d4_4 : Text.g4d4_4.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4d4_4.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c4d4_5 : Text.g4d4_5.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4d4_5.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata44
