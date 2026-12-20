import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata56

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-56.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 5.6.3-5.6.10: the account each kind of concession charge of tač. 5.6.2 is paid to.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of one of the kinds of revenue of tač. 5.6.2.
* measures: .
* feature `kind` (`r1` (1. Naknada za korištenje poljoprivrednog zemljišta u nepoljoprivredne svrhe 722422), `r2` (2. Prihodi od zakupa javnog vodnog dobra na površinskim vodama I kategorije 721225), `r3` (3. Prihodi od zakupa javnog vodnog dobra na površinskim vodama II kategorije 721226), `r4` (4. Prihodi od davanja prava na eksploataciju prirodnih resursa 721112), `r5` (5. Naknada za koncesiju za istražni prostor u fazi istraživanja nafte i plina 721221), `r6` (6. Naknada za proizvedenu naftu i plin 721222), `r7` (7. Prihodi od zakupa sportsko-privrednih lovišta 721227), `r8` (8. Prihod od ustupanja ribolovne zone 721228)): vrsta prihoda iz tačke 5.6.2. (čl. 5.6 st. 2: "5.6.2. Vrste javnih prihoda od koncesionih naknada su:").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 5.6.2.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 5.6 st. 2: "5.6.2. Vrste javnih prihoda od koncesionih naknada su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* reading: Only the payment rules ('uplaćuju se') are rules here; the distribution rules of the section are outside.
* reading: The account tables of JP Autoceste printed inside tač. 5.6.1 belong by their content to tač. 5.5.6 and 5.5.7 (a layout slip of the consolidation); they are not payment rules of this section.
* not modelled (unsupported): čl. 5.6 st. 4, "Kantonalni trezor raspoređuje 40% ovog prihoda "Agenciji za vodno područje rijeke Save", odnosno "Agenciji za vodno područje Jadranskog mora", kantonalnom budžetu 45% i Fondu za zaštitu okoliša Federacije Bosne i Hercegovine 15%.": a distribution rule, not a payment rule; read under semantic.
* not modelled (unsupported): čl. 5.6 st. 6, "koje kantonalni trezor raspoređuje u korist kantonalnih i općinskih/gradskih budžeta u omjeru i na način utvrđen kantonalnim propisima": a distribution rule, not a payment rule; read under semantic.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata56

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 5.6.2. (čl. 5.6 st. 2: "5.6.2. Vrste javnih prihoda od koncesionih naknada su:"). -/
inductive Kind where
  /-- 1. Naknada za korištenje poljoprivrednog zemljišta u nepoljoprivredne svrhe 722422 (čl. 5.6 st. 2) -/
  | r1
  /-- 2. Prihodi od zakupa javnog vodnog dobra na površinskim vodama I kategorije 721225 (čl. 5.6 st. 2) -/
  | r2
  /-- 3. Prihodi od zakupa javnog vodnog dobra na površinskim vodama II kategorije 721226 (čl. 5.6 st. 2) -/
  | r3
  /-- 4. Prihodi od davanja prava na eksploataciju prirodnih resursa 721112 (čl. 5.6 st. 2) -/
  | r4
  /-- 5. Naknada za koncesiju za istražni prostor u fazi istraživanja nafte i plina 721221 (čl. 5.6 st. 2) -/
  | r5
  /-- 6. Naknada za proizvedenu naftu i plin 721222 (čl. 5.6 st. 2) -/
  | r6
  /-- 7. Prihodi od zakupa sportsko-privrednih lovišta 721227 (čl. 5.6 st. 2) -/
  | r7
  /-- 8. Prihod od ustupanja ribolovne zone 721228 (čl. 5.6 st. 2) -/
  | r8
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 5.6.2. (čl. 5.6 st. 2: "5.6.2. Vrste javnih prihoda od koncesionih naknada su:") -/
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
  /-- računa javnih prihoda budžeta kantona -/
  | kant
  /-- računa javnih prihoda budžeta Federacije -/
  | fed
  /-- u skladu sa Zakonom o istraživanju i eksploataciji nafte i plina u Federaciji Bosne i Hercegovine -/
  | nafta
  /-- 20% iznosa budžeta Federacije, 60% iznosa u budžet kantona i 20% iznosa u budžet jedinice lokalne samouprave -/
  | lov
  /-- u skladu sa Zakonom o slatkovodnom ribarstvu -/
  | ribe
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 5.6 st. 3, its own conditions: "5.6.3. Prihodi iz tačke 5.6.2. rbr. 1 ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta kantona, u skladu sa Zakonom o poljoprivrednom zemljištu ("Službene novine Federacije BiH", br. 52/09) i kantonalnim zakonima, kako slijedi:" -/
def c5d6_3 : FRule Features Outcome :=
  ⟨"čl. 5.6 st. 3", [⟨fun f => decide (f.kind = .r1), .always⟩], Outcome.kant⟩
def g5d6_3 : FRule Features Outcome := c5d6_3
/-- čl. 5.6 st. 4, its own conditions: "5.6.4. Prihodi iz tačke 5.6.2. rbr. 2. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta kantona, u skladu sa Zakonom o vodama ("Službene novine Federacije BiH", br. 70/06)." -/
def c5d6_4 : FRule Features Outcome :=
  ⟨"čl. 5.6 st. 4", [⟨fun f => decide (f.kind = .r2), .always⟩], Outcome.kant⟩
def g5d6_4 : FRule Features Outcome := c5d6_4
/-- čl. 5.6 st. 5, its own conditions: "5.6.5. Prihodi iz tačke 5.6.2. rbr. 3. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta kantona, u skladu sa Zakonom o vodama ("Službene novine Federacije BiH", br. 70/06)." -/
def c5d6_5 : FRule Features Outcome :=
  ⟨"čl. 5.6 st. 5", [⟨fun f => decide (f.kind = .r3), .always⟩], Outcome.kant⟩
def g5d6_5 : FRule Features Outcome := c5d6_5
/-- čl. 5.6 st. 6, its own conditions: "5.6.6. Prihodi iz tačke 5.6.2. rbr. 4. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta kantona, u skladu sa Zakonom o koncesijama ("Službene novine Federacije BiH", br. 40/02 i 61/06) i kantonalnim zakonima navedenih u tački 5.6.1. ovog pravilnika, koje kantonalni trezor raspoređuje u korist kantonalnih i općinskih/gradskih budžeta u omjeru i na način utvrđen kantonalnim propisima." -/
def c5d6_6 : FRule Features Outcome :=
  ⟨"čl. 5.6 st. 6", [⟨fun f => decide (f.kind = .r4), .always⟩], Outcome.kant⟩
def g5d6_6 : FRule Features Outcome := c5d6_6
/-- čl. 5.6 st. 7, its own conditions: "5.6.7. Prihodi iz tačke 5.6.2. rbr. 5. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta Federacije, u skladu sa Zakonom o istraživanju i eksploataciji nafte i plina u Federaciji Bosne i Hercegovine ("Službene novine Federacije BiH", br. 77/13 i 19/17)." -/
def c5d6_7 : FRule Features Outcome :=
  ⟨"čl. 5.6 st. 7", [⟨fun f => decide (f.kind = .r5), .always⟩], Outcome.fed⟩
def g5d6_7 : FRule Features Outcome := c5d6_7
/-- čl. 5.6 st. 8, its own conditions: "5.6.8. Prihodi iz tačke 5.6.2. rbr. 6. ovog pravilnika uplaćuju se i raspodjeljuju u skladu sa Zakonom o istraživanju i eksploataciji nafte i plina u Federaciji Bosne i Hercegovine ("Službene novine Federacije BiH", br. 77/13 i 19/17)." -/
def c5d6_8 : FRule Features Outcome :=
  ⟨"čl. 5.6 st. 8", [⟨fun f => decide (f.kind = .r6), .always⟩], Outcome.nafta⟩
def g5d6_8 : FRule Features Outcome := c5d6_8
/-- čl. 5.6 st. 9, its own conditions: "5.6.9. Prihodi iz tačke 5.6.2.rbr 7. ovog pravilnika uplaćuju se u korist: 20% iznosa budžeta Federacije, 60% iznosa u budžet kantona i 20% iznosa u budžet jedinice lokalne samouprave u skladu sa Zakonom o lovstvu ("Službene novine Federacije BiH", br. 4/06, 8/10 i 81/14)." -/
def c5d6_9 : FRule Features Outcome :=
  ⟨"čl. 5.6 st. 9", [⟨fun f => decide (f.kind = .r7), .always⟩], Outcome.lov⟩
def g5d6_9 : FRule Features Outcome := c5d6_9
/-- čl. 5.6 st. 10, its own conditions: "5.6.10. Prihodi iz tačke 5.6.2.rbr 8. ovog pravilnika uplaćuju se u skladu sa Zakonom o slatkovodnom ribarstvu ("Službene novine Federacije BiH", broj 64/04)." -/
def c5d6_10 : FRule Features Outcome :=
  ⟨"čl. 5.6 st. 10", [⟨fun f => decide (f.kind = .r8), .always⟩], Outcome.ribe⟩
def g5d6_10 : FRule Features Outcome := c5d6_10

def rules : List (FRule Features Outcome) :=
  [g5d6_3, g5d6_4, g5d6_5, g5d6_6, g5d6_7, g5d6_8, g5d6_9, g5d6_10]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 5.6.2.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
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

theorem text_reach_c5d6_3 : Text.g5d6_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d6_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d6_4 : Text.g5d6_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d6_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d6_5 : Text.g5d6_5.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d6_5.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d6_6 : Text.g5d6_6.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d6_6.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d6_7 : Text.g5d6_7.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d6_7.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d6_8 : Text.g5d6_8.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d6_8.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d6_9 : Text.g5d6_9.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d6_9.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d6_10 : Text.g5d6_10.Holds a7 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d6_10.cond a7) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata56
