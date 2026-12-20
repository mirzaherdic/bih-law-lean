import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata59

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-59.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 5.9.3-5.9.7 and 5.9.9: the account each kind of environmental charge of tač. 5.9.1 is paid to.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of one of the kinds of revenue of tač. 5.9.1.
* measures: .
* feature `kind` (`r1` (1. Naknada zagađivača okoliša pravnih i fizičkih lica 722551), `r2` (2. Naknada za plastične kese tregerice stavljene u promet 722552), `r3` (3. Naknada za posebne kategorije otpada (gume i akumulatori) 722553), `r4` (4. Naknada za posebne kategorije otpada (ulja i vozila) 722554), `r5` (5. Naknade za okoliš koje plaćaju pravna lica pri svakoj registraciji motornih vozila 722555), `r6` (6. Naknade za okoliš koje plaćaju fizička lica pri svakoj registraciji motornih vozila 722556), `r7` (7. Naknada za ambalažu i ambalažni otpad, električne i elektronske proizvode 722557), `r8` (8. Opća naknada zagađivača okoliša 722558)): vrsta prihoda iz tačke 5.9.1. (čl. 5.9 st. 1: "5.9.1. Vrste javnih prihoda od naknada za zaštitu okoliša su:").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 5.9.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 5.9 st. 1: "5.9.1. Vrste javnih prihoda od naknada za zaštitu okoliša su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* reading: Only the payment rules ('uplaćuju se') are rules here; the distribution rules of the section are outside.
* reading: The destination compared is the Fund for environmental protection: each account 5.9.3-5.9.7 names is one of the Fund's accounts listed in tač. 5.9.9, so 5.9.9 and the point naming a kind agree; which of the Fund's accounts a kind goes to is read under semantic (5.9.7 sends rbr. 8, the general polluter charge, under the packaging and electrical waste rulebooks to those two accounts).
* not modelled (unsupported): čl. 5.9 st. 2, "uplaćuju se prema sjedištu pravnog lica, odnosno adresi prebivališta fizičkog lica": says by whose seat or residence a payment is made (the municipality code), not to which account; read under semantic.
* not modelled (unsupported): čl. 5.9 st. 8, "5.9.8. Prihodi iz tačke 5.9.1. rbr. 1. do 7. ovog pravilnika raspoređuju se srazmjerno prikupljenim prihodima svakog kantona: 30% iznosa Fondu za zaštitu okoliša Federacije Bosne i Hercegovine i 70% iznosa kantonalnim fondovima za zaštitu okoliša.": a distribution rule, not a payment rule; read under semantic.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata59

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 5.9.1. (čl. 5.9 st. 1: "5.9.1. Vrste javnih prihoda od naknada za zaštitu okoliša su:"). -/
inductive Kind where
  /-- 1. Naknada zagađivača okoliša pravnih i fizičkih lica 722551 (čl. 5.9 st. 1) -/
  | r1
  /-- 2. Naknada za plastične kese tregerice stavljene u promet 722552 (čl. 5.9 st. 1) -/
  | r2
  /-- 3. Naknada za posebne kategorije otpada (gume i akumulatori) 722553 (čl. 5.9 st. 1) -/
  | r3
  /-- 4. Naknada za posebne kategorije otpada (ulja i vozila) 722554 (čl. 5.9 st. 1) -/
  | r4
  /-- 5. Naknade za okoliš koje plaćaju pravna lica pri svakoj registraciji motornih vozila 722555 (čl. 5.9 st. 1) -/
  | r5
  /-- 6. Naknade za okoliš koje plaćaju fizička lica pri svakoj registraciji motornih vozila 722556 (čl. 5.9 st. 1) -/
  | r6
  /-- 7. Naknada za ambalažu i ambalažni otpad, električne i elektronske proizvode 722557 (čl. 5.9 st. 1) -/
  | r7
  /-- 8. Opća naknada zagađivača okoliša 722558 (čl. 5.9 st. 1) -/
  | r8
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 5.9.1. (čl. 5.9 st. 1: "5.9.1. Vrste javnih prihoda od naknada za zaštitu okoliša su:") -/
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
  /-- Fonda za zaštitu okoliša Federacije Bosne i Hercegovine -/
  | fond
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 5.9 st. 3, its own conditions: "5.9.3. Prihodi iz tačke 5.9.1. rbr. 1. ovog pravilnika uplaćuju se u skladu sa Uredbom o vrstama naknada i kriterijima za obračun naknada za zagađivače zraka ("Službene novine Federacije BiH", br. 66/11 i 107/14) na račun Fonda za zaštitu okoliša Federacije Bosne i Hercegovine za uplatu naknada zagađivača zraka." -/
def c5d9_3 : FRule Features Outcome :=
  ⟨"čl. 5.9 st. 3", [⟨fun f => decide (f.kind = .r1), .always⟩], Outcome.fond⟩
def g5d9_3 : FRule Features Outcome := c5d9_3
/-- čl. 5.9 st. 4, its own conditions: "5.9.4. Prihodi iz tačke 5.9.1. rbr. 2. ovog pravilnika uplaćuju se u skladu sa Uredbom o naknadama za plastične kese tregerice ("Službene novine Federacije BiH, broj: 9/14) na račun Fonda za zaštitu okoliša Federacije Bosne i Hercegovine za uplatu naknade za plastične kese tregerice." -/
def c5d9_4 : FRule Features Outcome :=
  ⟨"čl. 5.9 st. 4", [⟨fun f => decide (f.kind = .r2), .always⟩], Outcome.fond⟩
def g5d9_4 : FRule Features Outcome := c5d9_4
/-- čl. 5.9 st. 5, its own conditions: "5.9.5. Prihodi iz tačke 5.9.1. rbr. 3. i 4. ovog pravilnika obračunavaju se i plaćaju u skladu sa Uredbom o proizvodima koji poslije upotrebe postaju kategorije otpada i kriterijima za obračun i način plaćanja naknada ("Službene novine Federacije BiH", broj: 59/21) na račun Fonda za zaštitu okoliša Federacije Bosne i Hercegovine za prikupljanje naknada za posebne kategorije otpada - gume, akumulatori, ulja, maziva i vozila." | "5.9.5. Prihodi iz tačke 5.9.1. rbr. 3. i 4. ovog pravilnika obračunavaju se i plaćaju u skladu sa Uredbom o proizvodima koji poslije upotrebe postaju kategorije otpada i kriterijima za obračun i način plaćanja naknada ("Službene novine Federacije BiH", broj: 59/21) na račun Fonda za zaštitu okoliša Federacije Bosne i Hercegovine za prikupljanje naknada za posebne kategorije otpada - gume, akumulatori, ulja, maziva i vozila." -/
def c5d9_5 : FRule Features Outcome :=
  ⟨"čl. 5.9 st. 5", [⟨fun f => decide (f.kind = .r3), .always⟩, ⟨fun f => decide (f.kind = .r4), .always⟩], Outcome.fond⟩
def g5d9_5 : FRule Features Outcome := c5d9_5
/-- čl. 5.9 st. 6, its own conditions: "5.9.6. Prihodi iz tačke 5.9.1. rbr. 5. i 6. ovog pravilnika, koji se plaćaju pri svakoj registraciji motornih vozila, obračunavaju se i plaćaju u skladu sa Uredbom o posebnim naknadama za okoliš ("Službene novine Federacije BiH", br. 14/11 i 26/11) na račun Fonda za zaštitu okoliša Federacije Bosne i Hercegovine za uplate naknade za okoliš koja se plaća pri registraciji motornih vozila." | "5.9.6. Prihodi iz tačke 5.9.1. rbr. 5. i 6. ovog pravilnika, koji se plaćaju pri svakoj registraciji motornih vozila, obračunavaju se i plaćaju u skladu sa Uredbom o posebnim naknadama za okoliš ("Službene novine Federacije BiH", br. 14/11 i 26/11) na račun Fonda za zaštitu okoliša Federacije Bosne i Hercegovine za uplate naknade za okoliš koja se plaća pri registraciji motornih vozila." -/
def c5d9_6 : FRule Features Outcome :=
  ⟨"čl. 5.9 st. 6", [⟨fun f => decide (f.kind = .r5), .always⟩, ⟨fun f => decide (f.kind = .r6), .always⟩], Outcome.fond⟩
def g5d9_6 : FRule Features Outcome := c5d9_6
/-- čl. 5.9 st. 7, its own conditions: "5.9.7. Prihodi iz tačke 5.9.1. rbr. 7. i 8. ovog pravilnika obračunavaju se i uplaćuju prema Pravilniku o upravljanju ambalažom i ambalažnim otpadom ("Službene novine Federacije BiH", br. 88/11, 28/13, 8/16, 54/16, 103/16, 84/17 i 85/20) na račun Fonda za zaštitu okoliša Federacije Bosne i Hercegovine za prikupljanje naknade za upravljanje ambalažom i ambalažnim otpadom i prema Pravilniku o upravljanju otpadom od električnih i elektronskih proizvoda ("Službene novine Federacije BiH", broj: 87/12, 107/14, 8/16, 79/16 i 12/18) na račun Fonda za prikupljanje naknade za upravljanje otpadom od električnih i elektronskih proizvoda." | "5.9.7. Prihodi iz tačke 5.9.1. rbr. 7. i 8. ovog pravilnika obračunavaju se i uplaćuju prema Pravilniku o upravljanju ambalažom i ambalažnim otpadom ("Službene novine Federacije BiH", br. 88/11, 28/13, 8/16, 54/16, 103/16, 84/17 i 85/20) na račun Fonda za zaštitu okoliša Federacije Bosne i Hercegovine za prikupljanje naknade za upravljanje ambalažom i ambalažnim otpadom i prema Pravilniku o upravljanju otpadom od električnih i elektronskih proizvoda ("Službene novine Federacije BiH", broj: 87/12, 107/14, 8/16, 79/16 i 12/18) na račun Fonda za prikupljanje naknade za upravljanje otpadom od električnih i elektronskih proizvoda." -/
def c5d9_7 : FRule Features Outcome :=
  ⟨"čl. 5.9 st. 7", [⟨fun f => decide (f.kind = .r7), .always⟩, ⟨fun f => decide (f.kind = .r8), .always⟩], Outcome.fond⟩
def g5d9_7 : FRule Features Outcome := c5d9_7
/-- čl. 5.9 st. 9, its own conditions: "5.9.9. Prihodi iz tačke 5.9.1. ovog pravilnika uplaćuju se na sljedeće račune Fonda za zaštitu okoliša Federacije Bosne i Hercegovine" | "5.9.9. Prihodi iz tačke 5.9.1. ovog pravilnika uplaćuju se na sljedeće račune Fonda za zaštitu okoliša Federacije Bosne i Hercegovine" | "5.9.9. Prihodi iz tačke 5.9.1. ovog pravilnika uplaćuju se na sljedeće račune Fonda za zaštitu okoliša Federacije Bosne i Hercegovine" | "5.9.9. Prihodi iz tačke 5.9.1. ovog pravilnika uplaćuju se na sljedeće račune Fonda za zaštitu okoliša Federacije Bosne i Hercegovine" | "5.9.9. Prihodi iz tačke 5.9.1. ovog pravilnika uplaćuju se na sljedeće račune Fonda za zaštitu okoliša Federacije Bosne i Hercegovine" | "5.9.9. Prihodi iz tačke 5.9.1. ovog pravilnika uplaćuju se na sljedeće račune Fonda za zaštitu okoliša Federacije Bosne i Hercegovine" | "5.9.9. Prihodi iz tačke 5.9.1. ovog pravilnika uplaćuju se na sljedeće račune Fonda za zaštitu okoliša Federacije Bosne i Hercegovine" | "5.9.9. Prihodi iz tačke 5.9.1. ovog pravilnika uplaćuju se na sljedeće račune Fonda za zaštitu okoliša Federacije Bosne i Hercegovine" -/
def c5d9_9 : FRule Features Outcome :=
  ⟨"čl. 5.9 st. 9", [⟨fun f => decide (f.kind = .r1), .always⟩, ⟨fun f => decide (f.kind = .r2), .always⟩, ⟨fun f => decide (f.kind = .r3), .always⟩, ⟨fun f => decide (f.kind = .r4), .always⟩, ⟨fun f => decide (f.kind = .r5), .always⟩, ⟨fun f => decide (f.kind = .r6), .always⟩, ⟨fun f => decide (f.kind = .r7), .always⟩, ⟨fun f => decide (f.kind = .r8), .always⟩], Outcome.fond⟩
def g5d9_9 : FRule Features Outcome := c5d9_9

def rules : List (FRule Features Outcome) :=
  [g5d9_3, g5d9_4, g5d9_5, g5d9_6, g5d9_7, g5d9_9]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 5.9.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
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

theorem text_reach_c5d9_3 : Text.g5d9_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d9_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d9_4 : Text.g5d9_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d9_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d9_5 : Text.g5d9_5.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d9_5.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d9_6 : Text.g5d9_6.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d9_6.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d9_7 : Text.g5d9_7.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d9_7.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c5d9_9 : Text.g5d9_9.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g5d9_9.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihUplata59
