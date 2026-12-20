import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata510

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-510.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 5.10.2 and 5.10.3: the account each kind of civil protection charge of tač. 5.10.1 is paid to.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of one of the kinds of revenue of tač. 5.10.1.
* measures: .
* feature `kind` (`r1` (1. Posebna naknada za zaštitu od prirodnih i drugih nesreća gdje je osnovica zbirni iznos neto plaća 722581), `r2` (2. Posebna naknada za zaštitu od prirodnih i drugih nesreća gdje je osnovica zbirni iznos neto primitaka po osnovu druge samostalne djelatnosti i povremenog samostalnog rada 722582), `r3` (3. Naknada za vatrogasne jedinice iz premije osiguranja imovine od požara i prirodnih sila 722583), `r4` (4. Naknada iz funkcionalne premije osiguranja motornih vozila za vatrogasne jedinice 722584), `r5` (5. Naknada za zajedničke profesionalne vatrogasne jedinice iz premije osiguranja imovine od požara i prirodnih sila 722585), `r6` (6. Naknada za zajedničke profesionalne vatrogasne jedinice iz funkcionalne premije osiguranja motornih vozila 722586)): vrsta prihoda iz tačke 5.10.1. (čl. 5.10 st. 1: "5.10.1. Vrste javnih prihoda od naknada iz oblasti civilne zaštite su:").
* the search runs once per feature assignment (6, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 5.10.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 5.10 st. 1: "5.10.1. Vrste javnih prihoda od naknada iz oblasti civilne zaštite su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* reading: Only the payment rules ('uplaćuju se') are rules here; the distribution rules of the section are outside.
* not modelled (unsupported): čl. 5.10 st. 2, "Ove prihode raspoređuje kantonalni trezor: 15% iznosa na račun budžeta Federacije, 25% iznosa na račun budžeta kantona i 60% iznosa na račun budžeta jedinica lokalne samouprave.": a distribution rule, not a payment rule; read under semantic (MH-695: agrees with the Zakon o zaštiti i spašavanju čl. 180).
* not modelled (unsupported): čl. 5.10 st. 3, "5.10.3.1. Kantonalni trezor prihod iz tačke 5.10.1.rbr. 3 i 4. ovog pravilnika raspoređuje": a distribution rule, not a payment rule; read under semantic.
* not modelled (unsupported): čl. 5.10 st. 3, "5.10.3.2. Kantonalni trezor prihod iz tačke 5.10.1.rbr. 5 i 6. ovog pravilnika raspoređuje": a distribution rule, not a payment rule; read under semantic.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata510

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 5.10.1. (čl. 5.10 st. 1: "5.10.1. Vrste javnih prihoda od naknada iz oblasti civilne zaštite su:"). -/
inductive Kind where
  /-- 1. Posebna naknada za zaštitu od prirodnih i drugih nesreća gdje je osnovica zbirni iznos neto plaća 722581 (čl. 5.10 st. 1) -/
  | r1
  /-- 2. Posebna naknada za zaštitu od prirodnih i drugih nesreća gdje je osnovica zbirni iznos neto primitaka po osnovu druge samostalne djelatnosti i povremenog samostalnog rada 722582 (čl. 5.10 st. 1) -/
  | r2
  /-- 3. Naknada za vatrogasne jedinice iz premije osiguranja imovine od požara i prirodnih sila 722583 (čl. 5.10 st. 1) -/
  | r3
  /-- 4. Naknada iz funkcionalne premije osiguranja motornih vozila za vatrogasne jedinice 722584 (čl. 5.10 st. 1) -/
  | r4
  /-- 5. Naknada za zajedničke profesionalne vatrogasne jedinice iz premije osiguranja imovine od požara i prirodnih sila 722585 (čl. 5.10 st. 1) -/
  | r5
  /-- 6. Naknada za zajedničke profesionalne vatrogasne jedinice iz funkcionalne premije osiguranja motornih vozila 722586 (čl. 5.10 st. 1) -/
  | r6
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 5.10.1. (čl. 5.10 st. 1: "5.10.1. Vrste javnih prihoda od naknada iz oblasti civilne zaštite su:") -/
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

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- where the payment rule sends the revenue (the account, or the act it defers to). -/
inductive Outcome where
  /-- javnih prihoda budžeta kantona -/
  | kant
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 5.10 st. 2, its own conditions: "5.10.2. Prihodi iz tačke 5.10.1. rbr.1 i 2. ovog pravilnika uplaćuju se na račune javnih prihoda budžeta kantona u skladu sa Zakonom o zaštiti i spašavanju ljudi i materijalnih dobara od prirodnih i drugih nesreća ("Službene novine Federacije BiH", br. 39/03, 22/06 i 43/10)." | "5.10.2. Prihodi iz tačke 5.10.1. rbr.1 i 2. ovog pravilnika uplaćuju se na račune javnih prihoda budžeta kantona u skladu sa Zakonom o zaštiti i spašavanju ljudi i materijalnih dobara od prirodnih i drugih nesreća ("Službene novine Federacije BiH", br. 39/03, 22/06 i 43/10)." -/
def c5d10_2 : FRule Features Outcome :=
  ⟨"čl. 5.10 st. 2", [⟨fun f => decide (f.kind = .r1), .always⟩, ⟨fun f => decide (f.kind = .r2), .always⟩], Outcome.kant⟩
def g5d10_2 : FRule Features Outcome := c5d10_2
/-- čl. 5.10 st. 3, its own conditions: "5.10.3. Prihodi iz tačke 5.10.1. rbr. 3. do 6. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta kantona, u skladu sa Zakonom o zaštiti od požara i vatrogastvu ("Službene novine Federacije BiH", broj 64/09)." | "5.10.3. Prihodi iz tačke 5.10.1. rbr. 3. do 6. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta kantona, u skladu sa Zakonom o zaštiti od požara i vatrogastvu ("Službene novine Federacije BiH", broj 64/09)." | "5.10.3. Prihodi iz tačke 5.10.1. rbr. 3. do 6. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta kantona, u skladu sa Zakonom o zaštiti od požara i vatrogastvu ("Službene novine Federacije BiH", broj 64/09)." | "5.10.3. Prihodi iz tačke 5.10.1. rbr. 3. do 6. ovog pravilnika uplaćuju se u korist računa javnih prihoda budžeta kantona, u skladu sa Zakonom o zaštiti od požara i vatrogastvu ("Službene novine Federacije BiH", broj 64/09)." -/
def c5d10_3 : FRule Features Outcome :=
  ⟨"čl. 5.10 st. 3", [⟨fun f => decide (f.kind = .r3), .always⟩, ⟨fun f => decide (f.kind = .r4), .always⟩, ⟨fun f => decide (f.kind = .r5), .always⟩, ⟨fun f => decide (f.kind = .r6), .always⟩], Outcome.kant⟩
def g5d10_3 : FRule Features Outcome := c5d10_3

def rules : List (FRule Features Outcome) :=
  [g5d10_2, g5d10_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 5.10.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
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

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c5d10_2 : Text.g5d10_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d10_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d10_3 : Text.g5d10_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d10_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata510
