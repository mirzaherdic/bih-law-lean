import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata513

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-513.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 5.13.2-5.13.12: the account each kind of 'ostale naknade po federalnim propisima' of tač. 5.13.1 is paid to.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of one of the kinds of revenue of tač. 5.13.1 (other charges under federal regulations).
* measures: .
* feature `kind` (`r1` (1. Naknade troškova branilaca po službenoj dužnosti 722414), `r2` (2. Naknade ostalih troškova krivičnog postupka 722415), `r3` (3. Naknada od prisilnog izvršenja putem drugog lica o trošku subjekta nadzora - FUZIP), `r4` (4. Prihodi po osnovu "Dječije nedelje" 722425), `r5` (5. Naknada za korištenje podataka izmjere katastra 722515), `r6` (6. Naknada za vršenje usluga iz oblasti premjera i katastra 722516), `r7` (7. Naknada za troškove postupka distribucije bilateralnih transportnih dozvola dodijeljenih domaćim prijevoznicima), `r8` (8. Naknade po osnovu tehničkih pregleda građevina i po osnovu stručnih ispita), `r9` (9. Prihodi Crvenog križa/Crvenog krsta od naknada organiziranja manifestacija Crvenog križa/krsta "Tjedan/Nedjelja Crvenog križa" i "Tjedan/Nedjelja borbe protiv tuberkuloze"), `r10` (10. Naknade za privremeno obustavljanje održavanja polaska ili reda vožnje), `r11` (11. Sredstva za poticanje rehabilitacije i zapošljavanja lica sa invaliditetom koja plaćaju subjekti u državnim organima), `r12` (12. Sredstva za poticanje rehabilitacije i zapošljavanja lica sa invaliditetom koja plaćaju privredni i drugi subjekti), `r13` (13. Naknada za polaganje stručnih ispita 722591), `r14` (14. Federalna naknada od izdatih licenci, uvjerenja, certifikata i stručnih publikacija)): vrsta prihoda iz tačke 5.13.1. (čl. 5.13 st. 1: "5.13.1. Vrste javnih prihoda od ostalih naknada po federalnim propisima su:").
* the search runs once per feature assignment (14, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 5.13.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 5.13 st. 1: "5.13.1. Vrste javnih prihoda od ostalih naknada po federalnim propisima su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* reading: Tač. 5.13.7 cites 'tačke 5.4.1. rbr. 7.' and is kept outside as written (see outside); the gap search shows what that leaves.
* not modelled (unsupported): čl. 5.13 st. 7, "Prihodi iz tačke 5.4.1. rbr. 7. ovog pravilnika uplaćuju se u korist računa budžeta Federacije": names a kind of another table (5.4.1 rbr. 7, which 5.4.7 also sends to the Federation budget), not a kind of 5.13.1; read as written it is no rule of this schedule, and whether it was meant for 5.13.1 rbr. 7 (the bilateral transport permits its Pravilnik concerns) is a reading, under gap.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata513

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 5.13.1. (čl. 5.13 st. 1: "5.13.1. Vrste javnih prihoda od ostalih naknada po federalnim propisima su:"). -/
inductive Kind where
  /-- 1. Naknade troškova branilaca po službenoj dužnosti 722414 (čl. 5.13 st. 1) -/
  | r1
  /-- 2. Naknade ostalih troškova krivičnog postupka 722415 (čl. 5.13 st. 1) -/
  | r2
  /-- 3. Naknada od prisilnog izvršenja putem drugog lica o trošku subjekta nadzora - FUZIP (čl. 5.13 st. 1) -/
  | r3
  /-- 4. Prihodi po osnovu "Dječije nedelje" 722425 (čl. 5.13 st. 1) -/
  | r4
  /-- 5. Naknada za korištenje podataka izmjere katastra 722515 (čl. 5.13 st. 1) -/
  | r5
  /-- 6. Naknada za vršenje usluga iz oblasti premjera i katastra 722516 (čl. 5.13 st. 1) -/
  | r6
  /-- 7. Naknada za troškove postupka distribucije bilateralnih transportnih dozvola dodijeljenih domaćim prijevoznicima (čl. 5.13 st. 1) -/
  | r7
  /-- 8. Naknade po osnovu tehničkih pregleda građevina i po osnovu stručnih ispita (čl. 5.13 st. 1) -/
  | r8
  /-- 9. Prihodi Crvenog križa/Crvenog krsta od naknada organiziranja manifestacija Crvenog križa/krsta "Tjedan/Nedjelja Crvenog križa" i "Tjedan/Nedjelja borbe protiv tuberkuloze" (čl. 5.13 st. 1) -/
  | r9
  /-- 10. Naknade za privremeno obustavljanje održavanja polaska ili reda vožnje (čl. 5.13 st. 1) -/
  | r10
  /-- 11. Sredstva za poticanje rehabilitacije i zapošljavanja lica sa invaliditetom koja plaćaju subjekti u državnim organima (čl. 5.13 st. 1) -/
  | r11
  /-- 12. Sredstva za poticanje rehabilitacije i zapošljavanja lica sa invaliditetom koja plaćaju privredni i drugi subjekti (čl. 5.13 st. 1) -/
  | r12
  /-- 13. Naknada za polaganje stručnih ispita 722591 (čl. 5.13 st. 1) -/
  | r13
  /-- 14. Federalna naknada od izdatih licenci, uvjerenja, certifikata i stručnih publikacija (čl. 5.13 st. 1) -/
  | r14
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 5.13.1. (čl. 5.13 st. 1: "5.13.1. Vrste javnih prihoda od ostalih naknada po federalnim propisima su:") -/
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

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- where the payment rule sends the revenue (the account, or the act it defers to). -/
inductive Outcome where
  /-- budžeta Federacije -/
  | fed
  /-- budžeta kantona -/
  | kant
  /-- Odlukom o naknadama za korištenje podataka premjera i katastra -/
  | katastar
  /-- na račun organizacije Crvenog križa/Crvenog krsta -/
  | crveni
  /-- zavisno koji organ provodi postupak -/
  | organ
  /-- Fonda za profesionalnu rehabilitaciju i zapošljavanje lica sa invaliditetom -/
  | fond
  /-- u skladu sa instrukcijama ministarstava finansija -/
  | instr
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 5.13 st. 2, its own conditions: "5.13.2. Prihodi iz tačke 5.13.1.rbr. 1. ovog pravilnika uplaćuju se na račun javnih prihoda budžeta Federacije u skladu sa Zakonom o advokaturi Federacije Bosne i Hercegovine ("Službene novine Federacije BiH", br." -/
def c5d13_2 : FRule Features Outcome :=
  ⟨"čl. 5.13 st. 2", [⟨fun f => decide (f.kind = .r1), .always⟩], Outcome.fed⟩
def g5d13_2 : FRule Features Outcome := c5d13_2
/-- čl. 5.13 st. 3, its own conditions: "5.13.3. Prihodi iz tačke 5.13.1.rbr. 2. ovog pravilnika uplaćuju se na račun javnih prihoda budžeta Federacije u skladu sa Zakonom o krivičnom postupku Federacije Bosne i Hercegovine ("Službene novine Federacije BiH", br. 35/03, 37/03, 56/03, 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13 i 59/14)." -/
def c5d13_3 : FRule Features Outcome :=
  ⟨"čl. 5.13 st. 3", [⟨fun f => decide (f.kind = .r2), .always⟩], Outcome.fed⟩
def g5d13_3 : FRule Features Outcome := c5d13_3
/-- čl. 5.13 st. 4, its own conditions: "5.13.4. Prihodi iz tačke 5.13.1.rbr. 3. ovog pravilnika uplaćuju se na račun javnih prihoda budžeta Federacije u skladu sa Zakonom o inspekcijama FBiH ("Službene novine Federacije BiH", broj 73/14)." -/
def c5d13_4 : FRule Features Outcome :=
  ⟨"čl. 5.13 st. 4", [⟨fun f => decide (f.kind = .r3), .always⟩], Outcome.fed⟩
def g5d13_4 : FRule Features Outcome := c5d13_4
/-- čl. 5.13 st. 5, its own conditions: "5.13.5. Prihodi iz tačke 5.13.1.rbr. 4. ovog pravilnika uplaćuju se na račune javnih prihoda budžeta kantona u skladu sa Zakonom o osnovama socijalne zaštite, zaštite civilnih žrtava rata, zaštite porodice sa djecom ("Službene novine Federacije BiH", br. 36/99, 54/04, 26/06, 14/09 i 45/16) a na osnovu kojeg Vlada Federacije Bosne i Hercegovine svake godine donosi "Odluku o utvrđivanju novčanih iznosa koji će se naplaćivati tokom mjeseca oktobra na teritoriji FBiH za Dječiju nedelju"." -/
def c5d13_5 : FRule Features Outcome :=
  ⟨"čl. 5.13 st. 5", [⟨fun f => decide (f.kind = .r4), .always⟩], Outcome.kant⟩
def g5d13_5 : FRule Features Outcome := c5d13_5
/-- čl. 5.13 st. 6, its own conditions: "5.13.6. Prihodi iz tačke 5.13.1.rbr. 5. i 6. ovog pravilnika uplaćuju se u skladu sa Odlukom o naknadama za korištenje podataka premjera i katastra ("Službene novine Federacije BiH", broj 49/15) i Odlukom o naknadama za vršenje usluga iz oblasti premjera i katastra ("Službene novine Federacije BiH", broj 49/15)." | "5.13.6. Prihodi iz tačke 5.13.1.rbr. 5. i 6. ovog pravilnika uplaćuju se u skladu sa Odlukom o naknadama za korištenje podataka premjera i katastra ("Službene novine Federacije BiH", broj 49/15) i Odlukom o naknadama za vršenje usluga iz oblasti premjera i katastra ("Službene novine Federacije BiH", broj 49/15)." -/
def c5d13_6 : FRule Features Outcome :=
  ⟨"čl. 5.13 st. 6", [⟨fun f => decide (f.kind = .r5), .always⟩, ⟨fun f => decide (f.kind = .r6), .always⟩], Outcome.katastar⟩
def g5d13_6 : FRule Features Outcome := c5d13_6
/-- čl. 5.13 st. 8, its own conditions: "5.13.8. Prihodi iz tačke 5.13.1.rbr. 8. ovog pravilnika uplaćuju se na račun javnih prihoda budžeta Federacije u skladu sa Zakonom o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine (Službene novine Federacije BiH, br. 2/06, 72/07, 32/08, 4/10, 13/10, 45/10)." -/
def c5d13_8 : FRule Features Outcome :=
  ⟨"čl. 5.13 st. 8", [⟨fun f => decide (f.kind = .r8), .always⟩], Outcome.fed⟩
def g5d13_8 : FRule Features Outcome := c5d13_8
/-- čl. 5.13 st. 9, its own conditions: "5.13.9. Prihodi iz tačke 5.13.1.rbr. 9. ovog pravilnika uplaćuju se u skladu sa Zakonom o Crvenom križu/krstu Federacije Bosne i Hercegovine ("Službene novine Federacije BiH", broj 28/06) na račun organizacije Crvenog križa/Crvenog krsta." -/
def c5d13_9 : FRule Features Outcome :=
  ⟨"čl. 5.13 st. 9", [⟨fun f => decide (f.kind = .r9), .always⟩], Outcome.crveni⟩
def g5d13_9 : FRule Features Outcome := c5d13_9
/-- čl. 5.13 st. 10, its own conditions: "5.13.10. Prihodi iz tačke 5.13.1.rbr. 10. ovog pravilnika uplaćuju se na račune javnih prihoda budžeta Federacije, kantona i jedinica lokalne samouprave, zavisno koji organ provodi postupak, u skladu sa članom 8. Pravilnika o načinu, uslovima, postupku i kriterijima utvrđivanja i trajanja privremenog obustavljanja održavanja polaska ili reda vožnje uslijed više sile ili vanrednog slučaja ("Službene novine Federacije BiH", broj 19/10)." -/
def c5d13_10 : FRule Features Outcome :=
  ⟨"čl. 5.13 st. 10", [⟨fun f => decide (f.kind = .r10), .always⟩], Outcome.organ⟩
def g5d13_10 : FRule Features Outcome := c5d13_10
/-- čl. 5.13 st. 11, its own conditions: "5.13.11. Prihodi iz tačke 5.13.1.rbr. 11. i 12. ovog pravilnika uplaćuju se u korist računa javnih prihoda Fonda za profesionalnu rehabilitaciju i zapošljavanje lica sa invaliditetom jednim nalogom u skladu sa Zakonom o profesionalnoj rehabilitaciji, osposobljavanju i zapošljavanju lica sa invaliditetom ("Službene novine Federacije BiH", broj 9/10)." | "5.13.11. Prihodi iz tačke 5.13.1.rbr. 11. i 12. ovog pravilnika uplaćuju se u korist računa javnih prihoda Fonda za profesionalnu rehabilitaciju i zapošljavanje lica sa invaliditetom jednim nalogom u skladu sa Zakonom o profesionalnoj rehabilitaciji, osposobljavanju i zapošljavanju lica sa invaliditetom ("Službene novine Federacije BiH", broj 9/10)." -/
def c5d13_11 : FRule Features Outcome :=
  ⟨"čl. 5.13 st. 11", [⟨fun f => decide (f.kind = .r11), .always⟩, ⟨fun f => decide (f.kind = .r12), .always⟩], Outcome.fond⟩
def g5d13_11 : FRule Features Outcome := c5d13_11
/-- čl. 5.13 st. 12, its own conditions: "5.13.12. Prihodi iz tačke 5.13.1. rbr. 13. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije i korist računa javnih prihoda budžeta kantona u skladu sa instrukcijama ministarstava finansija." -/
def c5d13_12 : FRule Features Outcome :=
  ⟨"čl. 5.13 st. 12", [⟨fun f => decide (f.kind = .r13), .always⟩], Outcome.instr⟩
def g5d13_12 : FRule Features Outcome := c5d13_12

def rules : List (FRule Features Outcome) :=
  [g5d13_2, g5d13_3, g5d13_4, g5d13_5, g5d13_6, g5d13_8, g5d13_9, g5d13_10, g5d13_11, g5d13_12]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 5.13.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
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

/-- Text, a6: values of the domain with no outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .found [[]] := by decide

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

/-- Text, a13: values of the domain with no outcome. -/
theorem text_gaps_13 : checkGaps (Text.schedule.at a13) Text.domain = .found [[]] := by decide

theorem text_reach_c5d13_2 : Text.g5d13_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d13_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d13_3 : Text.g5d13_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d13_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d13_4 : Text.g5d13_4.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d13_4.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d13_5 : Text.g5d13_5.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d13_5.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d13_6 : Text.g5d13_6.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d13_6.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d13_8 : Text.g5d13_8.Holds a7 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d13_8.cond a7) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d13_9 : Text.g5d13_9.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d13_9.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d13_10 : Text.g5d13_10.Holds a9 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d13_10.cond a9) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d13_11 : Text.g5d13_11.Holds a10 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d13_11.cond a10) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d13_12 : Text.g5d13_12.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d13_12.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata513
