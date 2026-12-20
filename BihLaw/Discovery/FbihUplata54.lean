import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata54

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-54.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 5.4.2-5.4.7: the account each kind of water transport charge of tač. 5.4.1 is paid to.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of one of the kinds of revenue of tač. 5.4.1.
* measures: .
* feature `kind` (`r1` (1. Naknada za sigurnost plovidbe koju plaćaju inostrana plovila i naknada za odobrenje za plovidbu inostranih plovila u teritorijalnim vodama Bosne i Hercegovine 722519), `r2` (2. Naknada za korištenje objekata sigurnosti u unutrašnjim i teritorijalnim vodama Bosne i Hercegovine 722562), `r3` (3. Naknada domaćih i inostranih brodova za prijevoz putnika preko morskog akvatorija Neum-Klek 722563), `r4` (4. Naknade za obrasce koje izdaju kapetanije 722594), `r5` (5. Naknade za baždarenje čamaca 722595), `r6` (6. Naknade za pregled čamaca 722596), `r7` (7. Naknada za korištenje objekata sigurnosti plovidbe na unutrašnjim i pomorskim plovnim putevima 722491)): vrsta prihoda iz tačke 5.4.1. (čl. 5.4 st. 1: "5.4.1. Vrste javnih prihoda od naknada iz oblasti vodenog prijevoza su:").
* the search runs once per feature assignment (7, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 5.4.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 5.4 st. 1: "5.4.1. Vrste javnih prihoda od naknada iz oblasti vodenog prijevoza su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* reading: Only the payment rules ('uplaćuju se') are rules here; the distribution rules of the section are outside.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata54

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 5.4.1. (čl. 5.4 st. 1: "5.4.1. Vrste javnih prihoda od naknada iz oblasti vodenog prijevoza su:"). -/
inductive Kind where
  /-- 1. Naknada za sigurnost plovidbe koju plaćaju inostrana plovila i naknada za odobrenje za plovidbu inostranih plovila u teritorijalnim vodama Bosne i Hercegovine 722519 (čl. 5.4 st. 1) -/
  | r1
  /-- 2. Naknada za korištenje objekata sigurnosti u unutrašnjim i teritorijalnim vodama Bosne i Hercegovine 722562 (čl. 5.4 st. 1) -/
  | r2
  /-- 3. Naknada domaćih i inostranih brodova za prijevoz putnika preko morskog akvatorija Neum-Klek 722563 (čl. 5.4 st. 1) -/
  | r3
  /-- 4. Naknade za obrasce koje izdaju kapetanije 722594 (čl. 5.4 st. 1) -/
  | r4
  /-- 5. Naknade za baždarenje čamaca 722595 (čl. 5.4 st. 1) -/
  | r5
  /-- 6. Naknade za pregled čamaca 722596 (čl. 5.4 st. 1) -/
  | r6
  /-- 7. Naknada za korištenje objekata sigurnosti plovidbe na unutrašnjim i pomorskim plovnim putevima 722491 (čl. 5.4 st. 1) -/
  | r7
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 5.4.1. (čl. 5.4 st. 1: "5.4.1. Vrste javnih prihoda od naknada iz oblasti vodenog prijevoza su:") -/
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
  /-- računa budžeta Federacije -/
  | fed
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 5.4 st. 2, its own conditions: "5.4.2. Prihodi iz tačke 5.4.1. rbr. 1. ovog pravilnika uplaćuju se u korist računa budžeta Federacije, u skladu sa Zakonom o unutrašnjoj i pomorskoj plovidbi ("Službene novine Federacije BiH", broj 73/05) i Odlukom o visini naknade za sigurnost plovidbe, koju plaćaju inostrana plovila u teritorijalnim vodama Bosne i Hercegovine ("Službene novine Federacije BiH", broj 44/07)." -/
def c5d4_2 : FRule Features Outcome :=
  ⟨"čl. 5.4 st. 2", [⟨fun f => decide (f.kind = .r1), .always⟩], Outcome.fed⟩
def g5d4_2 : FRule Features Outcome := c5d4_2
/-- čl. 5.4 st. 3, its own conditions: "5.4.3. Prihodi iz tačke 5.4.1. rbr. 2. ovog pravilnika uplaćuju se u korist računa budžeta Federacije, u skladu sa Zakonom o unutrašnjoj i pomorskoj plovidbi ("Službene novine Federacije BiH", broj 73/05) i Odlukom o visini naknade koju plaćaju brodovi za usluge korištenja objekata sigurnosti plovidbe u unutrašnjim i teritorijalnim vodama BiH ("Službene novine Federacije BiH", broj 82/09)." -/
def c5d4_3 : FRule Features Outcome :=
  ⟨"čl. 5.4 st. 3", [⟨fun f => decide (f.kind = .r2), .always⟩], Outcome.fed⟩
def g5d4_3 : FRule Features Outcome := c5d4_3
/-- čl. 5.4 st. 4, its own conditions: "5.4.4. Prihodi iz tačke 5.4.1. rbr. 3. ovog pravilnika uplaćuju se u korist računa budžeta Federacije, u skladu sa Zakonom o unutrašnjoj i pomorskoj plovidbi ("Službene novine Federacije BiH", broj 73/05) i Odlukom o visini naknade domaćih i stranih brodova za prijevoz putnika preko morskog akvatorija Neum-Klek ("Službene novine Federacije BiH", broj 82/09)." -/
def c5d4_4 : FRule Features Outcome :=
  ⟨"čl. 5.4 st. 4", [⟨fun f => decide (f.kind = .r3), .always⟩], Outcome.fed⟩
def g5d4_4 : FRule Features Outcome := c5d4_4
/-- čl. 5.4 st. 5, its own conditions: "5.4.5. Prihodi iz tačke 5.4.1. rbr. 4. i 5. ovog pravilnika uplaćuju se u korist računa budžeta Federacije, u skladu sa Zakonom o unutrašnjoj i pomorskoj plovidbi ("Službene novine Federacije BiH", broj 73/05) i Pravilnikom o načinu baždarenja čamaca, visini naknade za baždarenje i obrascima kapetanije ("Službene novine Federacije BiH", broj 13/07)." | "5.4.5. Prihodi iz tačke 5.4.1. rbr. 4. i 5. ovog pravilnika uplaćuju se u korist računa budžeta Federacije, u skladu sa Zakonom o unutrašnjoj i pomorskoj plovidbi ("Službene novine Federacije BiH", broj 73/05) i Pravilnikom o načinu baždarenja čamaca, visini naknade za baždarenje i obrascima kapetanije ("Službene novine Federacije BiH", broj 13/07)." -/
def c5d4_5 : FRule Features Outcome :=
  ⟨"čl. 5.4 st. 5", [⟨fun f => decide (f.kind = .r4), .always⟩, ⟨fun f => decide (f.kind = .r5), .always⟩], Outcome.fed⟩
def g5d4_5 : FRule Features Outcome := c5d4_5
/-- čl. 5.4 st. 6, its own conditions: "5.4.6. Prihodi iz tačke 5.4.1. rbr. 6. ovog pravilnika uplaćuju se u korist računa budžeta Federacije, u skladu sa Zakonom o unutrašnjoj i pomorskoj plovidbi ("Službene novine Federacije BiH", broj 73/05) i Pravilnikom o visini naknade za utvrđivanje sposobnosti čamaca za plovidbu ("Službene novine Federacije BiH", broj 13/07)." -/
def c5d4_6 : FRule Features Outcome :=
  ⟨"čl. 5.4 st. 6", [⟨fun f => decide (f.kind = .r6), .always⟩], Outcome.fed⟩
def g5d4_6 : FRule Features Outcome := c5d4_6
/-- čl. 5.4 st. 7, its own conditions: "5.4.7. Prihodi iz tačke 5.4.1. rbr. 7. ovog pravilnika uplaćuju se u skladu sa Zakonom o unutrašnjoj i pomorskoj plovidbi ("Službene novine Federacije BiH", broj 73/05) i Pravilnikom o naknadi za korištenje objekata za sigurnost plovidbe na plovnom putu ("Službene novine Federacije BiH", broj 44/07) na račun Budžeta Federacije." -/
def c5d4_7 : FRule Features Outcome :=
  ⟨"čl. 5.4 st. 7", [⟨fun f => decide (f.kind = .r7), .always⟩], Outcome.fed⟩
def g5d4_7 : FRule Features Outcome := c5d4_7

def rules : List (FRule Features Outcome) :=
  [g5d4_2, g5d4_3, g5d4_4, g5d4_5, g5d4_6, g5d4_7]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 5.4.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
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

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text, a6: every value of the domain has an outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c5d4_2 : Text.g5d4_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d4_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d4_3 : Text.g5d4_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d4_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d4_4 : Text.g5d4_4.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d4_4.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d4_5 : Text.g5d4_5.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d4_5.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d4_6 : Text.g5d4_6.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d4_6.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d4_7 : Text.g5d4_7.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d4_7.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata54
