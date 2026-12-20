import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata55

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-55.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 5.5.2-5.5.7: the account each kind of road charge of tač. 5.5.1 is paid to.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of one of the kinds of revenue of tač. 5.5.1.
* measures: .
* feature `kind` (`r1` (1. Naknada za vanrednu upotrebu inostranih motornih i priključnih vozila 722534), `r2` (2. Posebna naknada za službu "Pomoć – informacije na cestama" 722535), `r3` (3. Naknada za vanrednu upotrebu motornih i priključnih vozila u zemlji 722536), `r4` (4. Naknade za ceste što se plaćaju za vanrednu upotrebu javnih cesta zbog opterećenja i učestalosti vozila (vanredni prijevoz) 722537), `r5` (5. Naknada za korištenje cestovnog zemljišta 722538), `r6` (6. Naknada za postavljanje reklamnih panoa 722539), `r7` (7. Ostale naknade za ceste po posebnim propisima 722565), `r8` (8. Naknada za upotrebu cesta za vozila pravnih lica 722531), `r9` (9. Naknada za upotrebu cesta za vozila građana 722532), `r10` (10. Naknada za tehnički pregled vozila koja pripada budžetu Federacije 722416), `r11` (11. Naknada za tehnički pregled vozila koja pripada kantonima 722424), `r12` (12. Federalna taksa za korištenje autocesta (cestarina) 722114), `r13` (13. Naknada za korištenje cestovnog zemljišta i obavljanje pratećih djelatnosti uz autoceste i brze ceste u Federaciji BiH 722417)): vrsta prihoda iz tačke 5.5.1. (čl. 5.5 st. 1: "5.5.1. Vrste javnih prihoda od cestovnih naknada su:").
* the search runs once per feature assignment (13, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 5.5.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 5.5 st. 1: "5.5.1. Vrste javnih prihoda od cestovnih naknada su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* reading: Only the payment rules ('uplaćuju se') are rules here; the distribution rules of the section are outside.
* reading: Tač. 5.5.2 is taken by its first clause (the account of JP Ceste); its second clause, which gives the parts concerning regional and local roads to the cantonal and municipal road bodies, is outside.
* not modelled (unsupported): čl. 5.5 st. 2, "a pripadaju kantonalnim organima za ceste u dijelu koji se odnosi na regionalne ceste, općinskom, odnosno gradskom organu u dijelu koji se odnosi na lokalne ceste i ulice u gradovima i uplaćuju na račune nadležnih kantonalnih organa za ceste, i račune nadležnog općinskog odnosno gradskog organa": splits the same kinds (rbr. 1-7) by the category of road a part of the charge concerns; the road category is not a feature of the table and no other rule of the section reaches these kinds, so the grid takes the rule by its first clause; read under semantic.
* not modelled (unsupported): čl. 5.5 st. 4, "5.5.4.1. Kantonalni organi za ceste usmjeravaju 42% iznosa na račun općinskih organa": a distribution rule, not a payment rule; read under semantic.
* not modelled (unsupported): čl. 5.5 st. 4, "5.5.4.2. Do formiranja nadležnih kantonalnih organa za ceste, 60% ukupne obaveze uplaćuje se na račun javnih prihoda kantonalnog budžeta": a temporary destination of the 60% part of the same kinds (rbr. 8 and 9) until cantonal road bodies are formed: a time condition the table does not carry, and no other rule reaches these kinds; read under semantic (MH-695).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata55

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 5.5.1. (čl. 5.5 st. 1: "5.5.1. Vrste javnih prihoda od cestovnih naknada su:"). -/
inductive Kind where
  /-- 1. Naknada za vanrednu upotrebu inostranih motornih i priključnih vozila 722534 (čl. 5.5 st. 1) -/
  | r1
  /-- 2. Posebna naknada za službu "Pomoć – informacije na cestama" 722535 (čl. 5.5 st. 1) -/
  | r2
  /-- 3. Naknada za vanrednu upotrebu motornih i priključnih vozila u zemlji 722536 (čl. 5.5 st. 1) -/
  | r3
  /-- 4. Naknade za ceste što se plaćaju za vanrednu upotrebu javnih cesta zbog opterećenja i učestalosti vozila (vanredni prijevoz) 722537 (čl. 5.5 st. 1) -/
  | r4
  /-- 5. Naknada za korištenje cestovnog zemljišta 722538 (čl. 5.5 st. 1) -/
  | r5
  /-- 6. Naknada za postavljanje reklamnih panoa 722539 (čl. 5.5 st. 1) -/
  | r6
  /-- 7. Ostale naknade za ceste po posebnim propisima 722565 (čl. 5.5 st. 1) -/
  | r7
  /-- 8. Naknada za upotrebu cesta za vozila pravnih lica 722531 (čl. 5.5 st. 1) -/
  | r8
  /-- 9. Naknada za upotrebu cesta za vozila građana 722532 (čl. 5.5 st. 1) -/
  | r9
  /-- 10. Naknada za tehnički pregled vozila koja pripada budžetu Federacije 722416 (čl. 5.5 st. 1) -/
  | r10
  /-- 11. Naknada za tehnički pregled vozila koja pripada kantonima 722424 (čl. 5.5 st. 1) -/
  | r11
  /-- 12. Federalna taksa za korištenje autocesta (cestarina) 722114 (čl. 5.5 st. 1) -/
  | r12
  /-- 13. Naknada za korištenje cestovnog zemljišta i obavljanje pratećih djelatnosti uz autoceste i brze ceste u Federaciji BiH 722417 (čl. 5.5 st. 1) -/
  | r13
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 5.5.1. (čl. 5.5 st. 1: "5.5.1. Vrste javnih prihoda od cestovnih naknada su:") -/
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

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- where the payment rule sends the revenue (the account, or the act it defers to). -/
inductive Outcome where
  /-- računa JP Ceste Federacije Bosne i Hercegovine -/
  | jpceste
  /-- 40% iznosa na račun JP Ceste Federacije Bosne i Hercegovine i 60% iznosa na račun kantonalnih organa za ceste -/
  | split4060
  /-- u skladu sa Pravilnikom o naknadama za tehnički pregled vozila -/
  | tp
  /-- na račun JP Autoceste Federacije Bosne i Hercegovine -/
  | autoceste
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 5.5 st. 2, its own conditions: "5.5.2. Prihodi iz tačke 5.5.1. rbr. 1. do 7. ovog pravilnika uplaćuju se u korist računa JP Ceste Federacije Bosne i Hercegovine, u skladu sa Zakonom o cestama Federacije Bosne i Hercegovine ("Službene novine Federacije BiH", br. 12/10, 16/10, i 66/13)" | "5.5.2. Prihodi iz tačke 5.5.1. rbr. 1. do 7. ovog pravilnika uplaćuju se u korist računa JP Ceste Federacije Bosne i Hercegovine, u skladu sa Zakonom o cestama Federacije Bosne i Hercegovine ("Službene novine Federacije BiH", br. 12/10, 16/10, i 66/13)" | "5.5.2. Prihodi iz tačke 5.5.1. rbr. 1. do 7. ovog pravilnika uplaćuju se u korist računa JP Ceste Federacije Bosne i Hercegovine, u skladu sa Zakonom o cestama Federacije Bosne i Hercegovine ("Službene novine Federacije BiH", br. 12/10, 16/10, i 66/13)" | "5.5.2. Prihodi iz tačke 5.5.1. rbr. 1. do 7. ovog pravilnika uplaćuju se u korist računa JP Ceste Federacije Bosne i Hercegovine, u skladu sa Zakonom o cestama Federacije Bosne i Hercegovine ("Službene novine Federacije BiH", br. 12/10, 16/10, i 66/13)" | "5.5.2. Prihodi iz tačke 5.5.1. rbr. 1. do 7. ovog pravilnika uplaćuju se u korist računa JP Ceste Federacije Bosne i Hercegovine, u skladu sa Zakonom o cestama Federacije Bosne i Hercegovine ("Službene novine Federacije BiH", br. 12/10, 16/10, i 66/13)" | "5.5.2. Prihodi iz tačke 5.5.1. rbr. 1. do 7. ovog pravilnika uplaćuju se u korist računa JP Ceste Federacije Bosne i Hercegovine, u skladu sa Zakonom o cestama Federacije Bosne i Hercegovine ("Službene novine Federacije BiH", br. 12/10, 16/10, i 66/13)" | "5.5.2. Prihodi iz tačke 5.5.1. rbr. 1. do 7. ovog pravilnika uplaćuju se u korist računa JP Ceste Federacije Bosne i Hercegovine, u skladu sa Zakonom o cestama Federacije Bosne i Hercegovine ("Službene novine Federacije BiH", br. 12/10, 16/10, i 66/13)" -/
def c5d5_2 : FRule Features Outcome :=
  ⟨"čl. 5.5 st. 2", [⟨fun f => decide (f.kind = .r1), .always⟩, ⟨fun f => decide (f.kind = .r2), .always⟩, ⟨fun f => decide (f.kind = .r3), .always⟩, ⟨fun f => decide (f.kind = .r4), .always⟩, ⟨fun f => decide (f.kind = .r5), .always⟩, ⟨fun f => decide (f.kind = .r6), .always⟩, ⟨fun f => decide (f.kind = .r7), .always⟩], Outcome.jpceste⟩
def g5d5_2 : FRule Features Outcome := c5d5_2
/-- čl. 5.5 st. 4, its own conditions: "5.5.4. Prihodi iz tačke 5.5.1. rbr. 8. i 9. ovog pravilnika uplaćuju se u skladu sa Zakonom o cestama Federacije Bosne i Hercegovine ("Službene novine Federacije BiH", br. 12/10, 16/10, i 66/13), i to: 40% iznosa na račun JP Ceste Federacije Bosne i Hercegovine i 60% iznosa na račun kantonalnih organa za ceste." | "5.5.4. Prihodi iz tačke 5.5.1. rbr. 8. i 9. ovog pravilnika uplaćuju se u skladu sa Zakonom o cestama Federacije Bosne i Hercegovine ("Službene novine Federacije BiH", br. 12/10, 16/10, i 66/13), i to: 40% iznosa na račun JP Ceste Federacije Bosne i Hercegovine i 60% iznosa na račun kantonalnih organa za ceste." -/
def c5d5_4 : FRule Features Outcome :=
  ⟨"čl. 5.5 st. 4", [⟨fun f => decide (f.kind = .r8), .always⟩, ⟨fun f => decide (f.kind = .r9), .always⟩], Outcome.split4060⟩
def g5d5_4 : FRule Features Outcome := c5d5_4
/-- čl. 5.5 st. 5, its own conditions: "5.5.5. Prihodi iz tačke 5.5.1. rbr. 10 i 11. ovog pravilnika uplaćuju se u skladu sa Pravilnikom o naknadama za tehnički pregled vozila i drugim poslovima koji se obavljaju u stanicama za tehnički pregled ("Službene novine Federacije BiH", br. 51/06, 26/07 i 4/10)." | "5.5.5. Prihodi iz tačke 5.5.1. rbr. 10 i 11. ovog pravilnika uplaćuju se u skladu sa Pravilnikom o naknadama za tehnički pregled vozila i drugim poslovima koji se obavljaju u stanicama za tehnički pregled ("Službene novine Federacije BiH", br. 51/06, 26/07 i 4/10)." -/
def c5d5_5 : FRule Features Outcome :=
  ⟨"čl. 5.5 st. 5", [⟨fun f => decide (f.kind = .r10), .always⟩, ⟨fun f => decide (f.kind = .r11), .always⟩], Outcome.tp⟩
def g5d5_5 : FRule Features Outcome := c5d5_5
/-- čl. 5.5 st. 6, its own conditions: "5.5.6. Prihodi iz tačke 5.5.1. rbr. 12. ovog pravilnika uplaćuju se u skladu sa Zakonom o cestama Federacije Bosne i Hercegovine ("Službene novine Federacije BiH", br. 12/10, 16/10, i 66/13) na račun JP Autoceste Federacije Bosne i Hercegovine i to:" -/
def c5d5_6 : FRule Features Outcome :=
  ⟨"čl. 5.5 st. 6", [⟨fun f => decide (f.kind = .r12), .always⟩], Outcome.autoceste⟩
def g5d5_6 : FRule Features Outcome := c5d5_6
/-- čl. 5.5 st. 7, its own conditions: "5.5.7. Prihodi iz tačke 5.5.1. rbr. 13. ovog pravilnika uplaćuju se u skladu sa Zakonom o cestama Federacije Bosne i Hercegovine ("Službene novine Federacije BiH", br. 12/10, 16/10, i 66/13) na račun JP Autoceste Federacije Bosne i Hercegovine i to:" -/
def c5d5_7 : FRule Features Outcome :=
  ⟨"čl. 5.5 st. 7", [⟨fun f => decide (f.kind = .r13), .always⟩], Outcome.autoceste⟩
def g5d5_7 : FRule Features Outcome := c5d5_7

def rules : List (FRule Features Outcome) :=
  [g5d5_2, g5d5_4, g5d5_5, g5d5_6, g5d5_7]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 5.5.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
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

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c5d5_2 : Text.g5d5_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d5_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d5_4 : Text.g5d5_4.Holds a7 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d5_4.cond a7) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d5_5 : Text.g5d5_5.Holds a9 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d5_5.cond a9) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d5_6 : Text.g5d5_6.Holds a11 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d5_6.cond a11) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d5_7 : Text.g5d5_7.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d5_7.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata55
