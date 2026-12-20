import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata58

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-58.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 5.8.3-5.8.8: the account each kind of arrears of forest charges of tač. 5.8.2 is paid to.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of one of the kinds of revenue of tač. 5.8.2.
* measures: .
* feature `kind` (`r1` (1. Naknada za opće korisne funkcije šuma 722451), `r2` (2. Naknada za obavljanje stručnih poslova u privatnim šumama 722452), `r3` (3. Naknada za izdvajanje iz šumsko-privrednog područja 722453), `r4` (4. Naknada za korištenje državnih šuma 722454), `r5` (5. Naknada u postupku promjene namjene šumskog zemljišta (krčenje šuma) 722455), `r6` (6. Naknada po osnovu prava služnosti državnog šumskog zemljišta 722456), `r7` (7. Naknada po osnovu zakupa državnog šumskog zemljišta 722457), `r8` (8. Naknada za eksproprisano državno šumsko zemljište 722458), `r9` (9. Ostali prihodi za korištenje, zaštitu i unapređenje šuma 722459), `r10` (10. Naknada za korištenje opće korisnih funkcija šuma 722541), `r11` (11. Sredstva za proširenu biološku reprodukciju šuma 722542), `r12` (12. Naknada za krčenje šuma 722543), `r13` (13. Naknada za ograničenje korištenja šuma 722544), `r14` (14. Sredstva za jednostavnu biološku reprodukciju šuma 722545), `r15` (15. Sredstva na promet šuma 722546)): vrsta prihoda iz tačke 5.8.2. (čl. 5.8 st. 2: "5.8.2. Vrste zaostalih naknada za šume su:").
* the search runs once per feature assignment (15, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 5.8.2.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 5.8 st. 2: "5.8.2. Vrste zaostalih naknada za šume su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* reading: Only the payment rules ('uplaćuju se') are rules here; the distribution rules of the section are outside.
* reading: The shares of 5.8.6 (1% + 1% + 5% of the amount) are compared with the Zakon o šumama by MH-699 (gap); here only which payment point reaches which kind is searched.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata58

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 5.8.2. (čl. 5.8 st. 2: "5.8.2. Vrste zaostalih naknada za šume su:"). -/
inductive Kind where
  /-- 1. Naknada za opće korisne funkcije šuma 722451 (čl. 5.8 st. 2) -/
  | r1
  /-- 2. Naknada za obavljanje stručnih poslova u privatnim šumama 722452 (čl. 5.8 st. 2) -/
  | r2
  /-- 3. Naknada za izdvajanje iz šumsko-privrednog područja 722453 (čl. 5.8 st. 2) -/
  | r3
  /-- 4. Naknada za korištenje državnih šuma 722454 (čl. 5.8 st. 2) -/
  | r4
  /-- 5. Naknada u postupku promjene namjene šumskog zemljišta (krčenje šuma) 722455 (čl. 5.8 st. 2) -/
  | r5
  /-- 6. Naknada po osnovu prava služnosti državnog šumskog zemljišta 722456 (čl. 5.8 st. 2) -/
  | r6
  /-- 7. Naknada po osnovu zakupa državnog šumskog zemljišta 722457 (čl. 5.8 st. 2) -/
  | r7
  /-- 8. Naknada za eksproprisano državno šumsko zemljište 722458 (čl. 5.8 st. 2) -/
  | r8
  /-- 9. Ostali prihodi za korištenje, zaštitu i unapređenje šuma 722459 (čl. 5.8 st. 2) -/
  | r9
  /-- 10. Naknada za korištenje opće korisnih funkcija šuma 722541 (čl. 5.8 st. 2) -/
  | r10
  /-- 11. Sredstva za proširenu biološku reprodukciju šuma 722542 (čl. 5.8 st. 2) -/
  | r11
  /-- 12. Naknada za krčenje šuma 722543 (čl. 5.8 st. 2) -/
  | r12
  /-- 13. Naknada za ograničenje korištenja šuma 722544 (čl. 5.8 st. 2) -/
  | r13
  /-- 14. Sredstva za jednostavnu biološku reprodukciju šuma 722545 (čl. 5.8 st. 2) -/
  | r14
  /-- 15. Sredstva na promet šuma 722546 (čl. 5.8 st. 2) -/
  | r15
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 5.8.2. (čl. 5.8 st. 2: "5.8.2. Vrste zaostalih naknada za šume su:") -/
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
/-- kind = r9 -/
def a8 : Features := ⟨.r9⟩
/-- kind = r10 -/
def a9 : Features := ⟨.r10⟩
/-- kind = r11 -/
def a10 : Features := ⟨.r11⟩
/-- kind = r12 -/
def a11 : Features := ⟨.r12⟩
/-- kind = r13 -/
def a12 : Features := ⟨.r13⟩
/-- kind = r14 -/
def a13 : Features := ⟨.r14⟩
/-- kind = r15 -/
def a14 : Features := ⟨.r15⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- where the payment rule sends the revenue (the account, or the act it defers to). -/
inductive Outcome where
  /-- 20% iznosa na račun budžeta Federacije i 80% iznosa na račun budžeta kantona -/
  | s2080
  /-- na račun budžeta kantona prema sjedištu obveznika -/
  | kant
  /-- 40% iznosa na račun budžeta Federacije i 60% iznosa na račun budžeta kantona -/
  | s4060
  /-- 1% iznosa na račun budžeta Federacije, 1% iznosa na račun budžeta kantona prema sjedištu obveznika i 5% iznosa na račun budžeta jedinica lokalne samouprave -/
  | s115
  /-- na račun budžeta Federacije. -/
  | fed
  /-- prema Zakonu o šumama -/
  | zos
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 5.8 st. 3, its own conditions: "5.8.3. Prihod iz tačke 5.8.2. rbr. 1. ovog pravilnika uplaćuje se: 20% iznosa na račun budžeta Federacije i 80% iznosa na račun budžeta kantona prema sjedištu obveznika." -/
def c5d8_3 : FRule Features Outcome :=
  ⟨"čl. 5.8 st. 3", [⟨fun f => decide (f.kind = .r1), .always⟩], Outcome.s2080⟩
def g5d8_3 : FRule Features Outcome := c5d8_3
/-- čl. 5.8 st. 4, its own conditions: "5.8.4. Prihod iz tačke 5.8.2. rbr. 2. i 9. ovog pravilnika uplaćuje se na račun budžeta kantona prema sjedištu obveznika." | "5.8.4. Prihod iz tačke 5.8.2. rbr. 2. i 9. ovog pravilnika uplaćuje se na račun budžeta kantona prema sjedištu obveznika." -/
def c5d8_4 : FRule Features Outcome :=
  ⟨"čl. 5.8 st. 4", [⟨fun f => decide (f.kind = .r2), .always⟩, ⟨fun f => decide (f.kind = .r9), .always⟩], Outcome.kant⟩
def g5d8_4 : FRule Features Outcome := c5d8_4
/-- čl. 5.8 st. 5, its own conditions: "5.8.5. Prihodi iz tačke 5.8.2. rbr. 3. i 5. ovog pravilnika uplaćuje se 40% iznosa na račun budžeta Federacije i 60% iznosa na račun budžeta kantona prema sjedištu obveznika." | "5.8.5. Prihodi iz tačke 5.8.2. rbr. 3. i 5. ovog pravilnika uplaćuje se 40% iznosa na račun budžeta Federacije i 60% iznosa na račun budžeta kantona prema sjedištu obveznika." -/
def c5d8_5 : FRule Features Outcome :=
  ⟨"čl. 5.8 st. 5", [⟨fun f => decide (f.kind = .r3), .always⟩, ⟨fun f => decide (f.kind = .r5), .always⟩], Outcome.s4060⟩
def g5d8_5 : FRule Features Outcome := c5d8_5
/-- čl. 5.8 st. 6, its own conditions: "5.8.6. Prihod iz tačke 5.8.2. rbr. 4. ovog pravilnika uplaćuje se 1% iznosa na račun budžeta Federacije, 1% iznosa na račun budžeta kantona prema sjedištu obveznika i 5% iznosa na račun budžeta jedinica lokalne samouprave." -/
def c5d8_6 : FRule Features Outcome :=
  ⟨"čl. 5.8 st. 6", [⟨fun f => decide (f.kind = .r4), .always⟩], Outcome.s115⟩
def g5d8_6 : FRule Features Outcome := c5d8_6
/-- čl. 5.8 st. 7, its own conditions: "5.8.7. Prihod iz tačke 5.8.2. rbr. 6., 7. i 8. ovog pravilnika uplaćuje se na račun budžeta Federacije." | "5.8.7. Prihod iz tačke 5.8.2. rbr. 6., 7. i 8. ovog pravilnika uplaćuje se na račun budžeta Federacije." | "5.8.7. Prihod iz tačke 5.8.2. rbr. 6., 7. i 8. ovog pravilnika uplaćuje se na račun budžeta Federacije." -/
def c5d8_7 : FRule Features Outcome :=
  ⟨"čl. 5.8 st. 7", [⟨fun f => decide (f.kind = .r6), .always⟩, ⟨fun f => decide (f.kind = .r7), .always⟩, ⟨fun f => decide (f.kind = .r8), .always⟩], Outcome.fed⟩
def g5d8_7 : FRule Features Outcome := c5d8_7
/-- čl. 5.8 st. 8, its own conditions: "5.8.8. Prihod iz tačke 5.8.2. rbr. 10. do 15. ovog pravilnika uplaćuje se prema Zakonu o šumama ("Službene novine Federacije BiH", broj 20/02, 29/03 i 37/04)" | "5.8.8. Prihod iz tačke 5.8.2. rbr. 10. do 15. ovog pravilnika uplaćuje se prema Zakonu o šumama ("Službene novine Federacije BiH", broj 20/02, 29/03 i 37/04)" | "5.8.8. Prihod iz tačke 5.8.2. rbr. 10. do 15. ovog pravilnika uplaćuje se prema Zakonu o šumama ("Službene novine Federacije BiH", broj 20/02, 29/03 i 37/04)" | "5.8.8. Prihod iz tačke 5.8.2. rbr. 10. do 15. ovog pravilnika uplaćuje se prema Zakonu o šumama ("Službene novine Federacije BiH", broj 20/02, 29/03 i 37/04)" | "5.8.8. Prihod iz tačke 5.8.2. rbr. 10. do 15. ovog pravilnika uplaćuje se prema Zakonu o šumama ("Službene novine Federacije BiH", broj 20/02, 29/03 i 37/04)" | "5.8.8. Prihod iz tačke 5.8.2. rbr. 10. do 15. ovog pravilnika uplaćuje se prema Zakonu o šumama ("Službene novine Federacije BiH", broj 20/02, 29/03 i 37/04)" -/
def c5d8_8 : FRule Features Outcome :=
  ⟨"čl. 5.8 st. 8", [⟨fun f => decide (f.kind = .r10), .always⟩, ⟨fun f => decide (f.kind = .r11), .always⟩, ⟨fun f => decide (f.kind = .r12), .always⟩, ⟨fun f => decide (f.kind = .r13), .always⟩, ⟨fun f => decide (f.kind = .r14), .always⟩, ⟨fun f => decide (f.kind = .r15), .always⟩], Outcome.zos⟩
def g5d8_8 : FRule Features Outcome := c5d8_8

def rules : List (FRule Features Outcome) :=
  [g5d8_3, g5d8_4, g5d8_5, g5d8_6, g5d8_7, g5d8_8]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 5.8.2.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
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

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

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

/-- Text, a14: every value of the domain has an outcome. -/
theorem text_gaps_14 : checkGaps (Text.schedule.at a14) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c5d8_3 : Text.g5d8_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d8_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d8_4 : Text.g5d8_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d8_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d8_5 : Text.g5d8_5.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d8_5.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d8_6 : Text.g5d8_6.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d8_6.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d8_7 : Text.g5d8_7.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d8_7.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d8_8 : Text.g5d8_8.Holds a9 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d8_8.cond a9) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata58
