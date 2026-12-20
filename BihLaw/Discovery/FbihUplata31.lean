import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata31

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-31.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 3.1.3 and 3.1.4: the account each kind of profit-tax revenue of tač. 3.1.2 is paid to.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of profit tax on one of the kinds of revenue of tač. 3.1.2.
* measures: .
* feature `kind` (`r1` (1. Porez na dobit banaka 711911), `r2` (2. Porez na dobit mikrokreditnih organizacija 711912), `r3` (3. Porez na dobit društava za osiguranje imovine i lica 711913), `r4` (4. Porez na dobit društava za reosiguranje imovine i lica 711914), `r5` (5. Porez na dobit pravnih lica iz oblasti elektroprivrede 711915), `r6` (6. Porez na dobit pravnih lica iz oblasti pošte i telekomunikacija 711916), `r7` (7. Porez na dobit pravnih lica iz oblasti igara na sreću 711917), `r8` (8. Porez po odbitku 711918), `r9` (9. Ostali porez na dobit 711919), `r10` (10. Porez na dobit 711211), `r11` (11. Porez po odbitku 711212)): vrsta prihoda iz tačke 3.1.2. (čl. 3.1 st. 2: "3.1.2. Vrste javnih prihoda od poreza na dobit su:").
* the search runs once per feature assignment (11, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 3.1.2.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 3.1 st. 2: "3.1.2. Vrste javnih prihoda od poreza na dobit su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* reading: Only the payment rules ('uplaćuju se') are rules here; the distribution rules of the section are outside.
* not modelled (unsupported): čl. 3.1 st. 5, "uplaćuju pravna lica koja su u skladu sa Klasifikacijom djelatnosti Bosne i Hercegovine 2010 razvrstana prema sljedećim djelatnostima koje obavljaju:": says which legal persons pay the kinds of 3.1.3 by their activity class, not where a kind is paid; read under semantic (BIH-0611; with the Zakon o pripadnosti javnih prihoda čl. 4 tač. b, BIH-0617).
* not modelled (unsupported): čl. 3.1 st. 6, "Prihode iz tačke 3.1.4. ovog pravilnika raspoređuje kantonalni trezor": a distribution rule, not a payment rule; read under semantic.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata31

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 3.1.2. (čl. 3.1 st. 2: "3.1.2. Vrste javnih prihoda od poreza na dobit su:"). -/
inductive Kind where
  /-- 1. Porez na dobit banaka 711911 (čl. 3.1 st. 2) -/
  | r1
  /-- 2. Porez na dobit mikrokreditnih organizacija 711912 (čl. 3.1 st. 2) -/
  | r2
  /-- 3. Porez na dobit društava za osiguranje imovine i lica 711913 (čl. 3.1 st. 2) -/
  | r3
  /-- 4. Porez na dobit društava za reosiguranje imovine i lica 711914 (čl. 3.1 st. 2) -/
  | r4
  /-- 5. Porez na dobit pravnih lica iz oblasti elektroprivrede 711915 (čl. 3.1 st. 2) -/
  | r5
  /-- 6. Porez na dobit pravnih lica iz oblasti pošte i telekomunikacija 711916 (čl. 3.1 st. 2) -/
  | r6
  /-- 7. Porez na dobit pravnih lica iz oblasti igara na sreću 711917 (čl. 3.1 st. 2) -/
  | r7
  /-- 8. Porez po odbitku 711918 (čl. 3.1 st. 2) -/
  | r8
  /-- 9. Ostali porez na dobit 711919 (čl. 3.1 st. 2) -/
  | r9
  /-- 10. Porez na dobit 711211 (čl. 3.1 st. 2) -/
  | r10
  /-- 11. Porez po odbitku 711212 (čl. 3.1 st. 2) -/
  | r11
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 3.1.2. (čl. 3.1 st. 2: "3.1.2. Vrste javnih prihoda od poreza na dobit su:") -/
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

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- where the payment rule sends the revenue (the account, or the act it defers to). -/
inductive Outcome where
  /-- računa budžeta Federacije -/
  | fed
  /-- računa javnih prihoda kantonalnog budžeta -/
  | kant
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 3.1 st. 3, its own conditions: "3.1.3. Prihodi iz tačke 3.1.2. rbr od 1. do 9. ovog pravilnika uplaćuju se u korist računa budžeta Federacije." | "3.1.3. Prihodi iz tačke 3.1.2. rbr od 1. do 9. ovog pravilnika uplaćuju se u korist računa budžeta Federacije." | "3.1.3. Prihodi iz tačke 3.1.2. rbr od 1. do 9. ovog pravilnika uplaćuju se u korist računa budžeta Federacije." | "3.1.3. Prihodi iz tačke 3.1.2. rbr od 1. do 9. ovog pravilnika uplaćuju se u korist računa budžeta Federacije." | "3.1.3. Prihodi iz tačke 3.1.2. rbr od 1. do 9. ovog pravilnika uplaćuju se u korist računa budžeta Federacije." | "3.1.3. Prihodi iz tačke 3.1.2. rbr od 1. do 9. ovog pravilnika uplaćuju se u korist računa budžeta Federacije." | "3.1.3. Prihodi iz tačke 3.1.2. rbr od 1. do 9. ovog pravilnika uplaćuju se u korist računa budžeta Federacije." | "3.1.3. Prihodi iz tačke 3.1.2. rbr od 1. do 9. ovog pravilnika uplaćuju se u korist računa budžeta Federacije." | "3.1.3. Prihodi iz tačke 3.1.2. rbr od 1. do 9. ovog pravilnika uplaćuju se u korist računa budžeta Federacije." -/
def c3d1_3 : FRule Features Outcome :=
  ⟨"čl. 3.1 st. 3", [⟨fun f => decide (f.kind = .r1), .always⟩, ⟨fun f => decide (f.kind = .r2), .always⟩, ⟨fun f => decide (f.kind = .r3), .always⟩, ⟨fun f => decide (f.kind = .r4), .always⟩, ⟨fun f => decide (f.kind = .r5), .always⟩, ⟨fun f => decide (f.kind = .r6), .always⟩, ⟨fun f => decide (f.kind = .r7), .always⟩, ⟨fun f => decide (f.kind = .r8), .always⟩, ⟨fun f => decide (f.kind = .r9), .always⟩], Outcome.fed⟩
def g3d1_3 : FRule Features Outcome := c3d1_3
/-- čl. 3.1 st. 4, its own conditions: "3.1.4. Prihodi iz tačke 3.1.2. rbr 10. i 11. ovog pravilnika uplaćuju se u korist računa javnih prihoda kantonalnog budžeta, a u platni nalog se unosi šifra općine prema sjedištu pravnog lica." | "3.1.4. Prihodi iz tačke 3.1.2. rbr 10. i 11. ovog pravilnika uplaćuju se u korist računa javnih prihoda kantonalnog budžeta, a u platni nalog se unosi šifra općine prema sjedištu pravnog lica." -/
def c3d1_4 : FRule Features Outcome :=
  ⟨"čl. 3.1 st. 4", [⟨fun f => decide (f.kind = .r10), .always⟩, ⟨fun f => decide (f.kind = .r11), .always⟩], Outcome.kant⟩
def g3d1_4 : FRule Features Outcome := c3d1_4

def rules : List (FRule Features Outcome) :=
  [g3d1_3, g3d1_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 3.1.2.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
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

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c3d1_3 : Text.g3d1_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g3d1_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c3d1_4 : Text.g3d1_4.Holds a9 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g3d1_4.cond a9) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata31
