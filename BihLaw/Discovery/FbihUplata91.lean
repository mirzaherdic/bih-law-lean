import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUplata91

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uplata-91.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o načinu uplate tač. 9.1.2-9.1.4: where each kind of revenue from financial and intangible property of tač. 9.1.1 is paid.

* act: Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26; jurisdiction `fbih`, rank `bylaw`;
  version: the Tax Administration of FBiH's unofficial consolidation to 84/26 (corpus/).
* situation: A payment of one of the kinds of revenue of tač. 9.1.1.
* measures: .
* feature `kind` (`r1` (1. Prihodi od dividendi i udjela u profitu u državnim preduzećima i finansijskim institucijama 721111), `r2` (2. Prihod od finansijske i nefinansijske imovine – od Civilne avijacije 721113), `r3` (3. Prihodi od davanja prava patenata i autorskih prava 721114), `r4` (4. Ostali prihodi od finansijske i nematerijalne imovine 721119), `r5` (5. Povrat anuiteta od krajnjih korisnika za otplatu kredita 721192), `r6` (6. Prihodi od naplaćenih potraživanja po osnovu aktiviranih garancija uključujući i zatezne kamate 721193), `r7` (7. Prihodi ostvareni prodajom stanova 721232), `r8` (8. Prihodi od prodaje stanova koji su u vlasništvu nadležnih nivoa vlasti 721233), `r9` (9. Ostali prihodi od imovine 721239), `r10` (10. Prihodi od kamate za depozite u banci 721211), `r11` (11. Prihodi od GSM licence 721214), `r12` (12. Prihod po osnovu kamata na investirana javna sredstva 721215), `r13` (13. Ostali prihodi od finansijske i nematerijalne imovine 721219), `r14` (14. Prihodi od mjenica 722632), `r15` (15. Prihodi od prodaje mjeničnih blanketa 722634)): vrsta prihoda iz tačke 9.1.1. (čl. 9.1 st. 1: "9.1.1. Vrste javnih prihoda od finansijske i nematerijalne imovine su:").
* the search runs once per feature assignment (15, `assignments`), each a threshold grid.
* gap domain: every payment of a kind of revenue of tačka 9.1.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues (čl. 9.1 st. 1: "9.1.1. Vrste javnih prihoda od finansijske i nematerijalne imovine su:").
* reading: One payment order names one account (tač. 10.2), so two destinations for one kind clash (Outcomes.exact).
* reading: Only the payment rules ('uplaćuju se') are rules here; the distribution rules of the section are outside.
* reading: Tač. 9.1.2 takes every kind of the table and sends it to the budget or fund of the level it is meant for; 9.1.3 and 9.1.4 name single kinds and defer to the acts they cite. Read as written, the outcomes are different values, so the search reports where both reach a kind; whether they really differ is a reading of the raw collision.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUplata91

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 54/20, 55/20 (ispravka), 63/20, 88/20, 28/21, 56/21, 83/21, 1/22, 34/22, 57/22, 76/22, 93/22, 94/22, 10/23, 37/23, 81/23, 23/24, 36/24, 57/24, 80/24, 99/24, 29/25, 46/25, 74/25, 11/26, 48/26, 84/26", article }

/-- vrsta prihoda iz tačke 9.1.1. (čl. 9.1 st. 1: "9.1.1. Vrste javnih prihoda od finansijske i nematerijalne imovine su:"). -/
inductive Kind where
  /-- 1. Prihodi od dividendi i udjela u profitu u državnim preduzećima i finansijskim institucijama 721111 (čl. 9.1 st. 1) -/
  | r1
  /-- 2. Prihod od finansijske i nefinansijske imovine – od Civilne avijacije 721113 (čl. 9.1 st. 1) -/
  | r2
  /-- 3. Prihodi od davanja prava patenata i autorskih prava 721114 (čl. 9.1 st. 1) -/
  | r3
  /-- 4. Ostali prihodi od finansijske i nematerijalne imovine 721119 (čl. 9.1 st. 1) -/
  | r4
  /-- 5. Povrat anuiteta od krajnjih korisnika za otplatu kredita 721192 (čl. 9.1 st. 1) -/
  | r5
  /-- 6. Prihodi od naplaćenih potraživanja po osnovu aktiviranih garancija uključujući i zatezne kamate 721193 (čl. 9.1 st. 1) -/
  | r6
  /-- 7. Prihodi ostvareni prodajom stanova 721232 (čl. 9.1 st. 1) -/
  | r7
  /-- 8. Prihodi od prodaje stanova koji su u vlasništvu nadležnih nivoa vlasti 721233 (čl. 9.1 st. 1) -/
  | r8
  /-- 9. Ostali prihodi od imovine 721239 (čl. 9.1 st. 1) -/
  | r9
  /-- 10. Prihodi od kamate za depozite u banci 721211 (čl. 9.1 st. 1) -/
  | r10
  /-- 11. Prihodi od GSM licence 721214 (čl. 9.1 st. 1) -/
  | r11
  /-- 12. Prihod po osnovu kamata na investirana javna sredstva 721215 (čl. 9.1 st. 1) -/
  | r12
  /-- 13. Ostali prihodi od finansijske i nematerijalne imovine 721219 (čl. 9.1 st. 1) -/
  | r13
  /-- 14. Prihodi od mjenica 722632 (čl. 9.1 st. 1) -/
  | r14
  /-- 15. Prihodi od prodaje mjeničnih blanketa 722634 (čl. 9.1 st. 1) -/
  | r15
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta prihoda iz tačke 9.1.1. (čl. 9.1 st. 1: "9.1.1. Vrste javnih prihoda od finansijske i nematerijalne imovine su:") -/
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
  /-- u zavisnosti za koji su nivo vlasti namijenjeni -/
  | nivo
  /-- u skladu sa članom 13. Zakona o vraćanju, dodjeli i prodaji stanova -/
  | stanovi
  /-- u skladu sa odredbama Zakona o investiranju javnih sredstava -/
  | invest
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 9.1 st. 2, its own conditions: "9.1.2. Prihodi iz tačke 9.1.1. ovog pravilnika uplaćuju se na račun javnih prihoda federalnog, kantonalnog i općinskog, odnosno gradskog, budžeta i vanbudžetskih fondova, kao i ostalih korisnika javnih prihoda, u zavisnosti za koji su nivo vlasti namijenjeni." | "9.1.2. Prihodi iz tačke 9.1.1. ovog pravilnika uplaćuju se na račun javnih prihoda federalnog, kantonalnog i općinskog, odnosno gradskog, budžeta i vanbudžetskih fondova, kao i ostalih korisnika javnih prihoda, u zavisnosti za koji su nivo vlasti namijenjeni." | "9.1.2. Prihodi iz tačke 9.1.1. ovog pravilnika uplaćuju se na račun javnih prihoda federalnog, kantonalnog i općinskog, odnosno gradskog, budžeta i vanbudžetskih fondova, kao i ostalih korisnika javnih prihoda, u zavisnosti za koji su nivo vlasti namijenjeni." | "9.1.2. Prihodi iz tačke 9.1.1. ovog pravilnika uplaćuju se na račun javnih prihoda federalnog, kantonalnog i općinskog, odnosno gradskog, budžeta i vanbudžetskih fondova, kao i ostalih korisnika javnih prihoda, u zavisnosti za koji su nivo vlasti namijenjeni." | "9.1.2. Prihodi iz tačke 9.1.1. ovog pravilnika uplaćuju se na račun javnih prihoda federalnog, kantonalnog i općinskog, odnosno gradskog, budžeta i vanbudžetskih fondova, kao i ostalih korisnika javnih prihoda, u zavisnosti za koji su nivo vlasti namijenjeni." | "9.1.2. Prihodi iz tačke 9.1.1. ovog pravilnika uplaćuju se na račun javnih prihoda federalnog, kantonalnog i općinskog, odnosno gradskog, budžeta i vanbudžetskih fondova, kao i ostalih korisnika javnih prihoda, u zavisnosti za koji su nivo vlasti namijenjeni." | "9.1.2. Prihodi iz tačke 9.1.1. ovog pravilnika uplaćuju se na račun javnih prihoda federalnog, kantonalnog i općinskog, odnosno gradskog, budžeta i vanbudžetskih fondova, kao i ostalih korisnika javnih prihoda, u zavisnosti za koji su nivo vlasti namijenjeni." | "9.1.2. Prihodi iz tačke 9.1.1. ovog pravilnika uplaćuju se na račun javnih prihoda federalnog, kantonalnog i općinskog, odnosno gradskog, budžeta i vanbudžetskih fondova, kao i ostalih korisnika javnih prihoda, u zavisnosti za koji su nivo vlasti namijenjeni." | "9.1.2. Prihodi iz tačke 9.1.1. ovog pravilnika uplaćuju se na račun javnih prihoda federalnog, kantonalnog i općinskog, odnosno gradskog, budžeta i vanbudžetskih fondova, kao i ostalih korisnika javnih prihoda, u zavisnosti za koji su nivo vlasti namijenjeni." | "9.1.2. Prihodi iz tačke 9.1.1. ovog pravilnika uplaćuju se na račun javnih prihoda federalnog, kantonalnog i općinskog, odnosno gradskog, budžeta i vanbudžetskih fondova, kao i ostalih korisnika javnih prihoda, u zavisnosti za koji su nivo vlasti namijenjeni." | "9.1.2. Prihodi iz tačke 9.1.1. ovog pravilnika uplaćuju se na račun javnih prihoda federalnog, kantonalnog i općinskog, odnosno gradskog, budžeta i vanbudžetskih fondova, kao i ostalih korisnika javnih prihoda, u zavisnosti za koji su nivo vlasti namijenjeni." | "9.1.2. Prihodi iz tačke 9.1.1. ovog pravilnika uplaćuju se na račun javnih prihoda federalnog, kantonalnog i općinskog, odnosno gradskog, budžeta i vanbudžetskih fondova, kao i ostalih korisnika javnih prihoda, u zavisnosti za koji su nivo vlasti namijenjeni." | "9.1.2. Prihodi iz tačke 9.1.1. ovog pravilnika uplaćuju se na račun javnih prihoda federalnog, kantonalnog i općinskog, odnosno gradskog, budžeta i vanbudžetskih fondova, kao i ostalih korisnika javnih prihoda, u zavisnosti za koji su nivo vlasti namijenjeni." | "9.1.2. Prihodi iz tačke 9.1.1. ovog pravilnika uplaćuju se na račun javnih prihoda federalnog, kantonalnog i općinskog, odnosno gradskog, budžeta i vanbudžetskih fondova, kao i ostalih korisnika javnih prihoda, u zavisnosti za koji su nivo vlasti namijenjeni." | "9.1.2. Prihodi iz tačke 9.1.1. ovog pravilnika uplaćuju se na račun javnih prihoda federalnog, kantonalnog i općinskog, odnosno gradskog, budžeta i vanbudžetskih fondova, kao i ostalih korisnika javnih prihoda, u zavisnosti za koji su nivo vlasti namijenjeni." -/
def c9d1_2 : FRule Features Outcome :=
  ⟨"čl. 9.1 st. 2", [⟨fun f => decide (f.kind = .r1), .always⟩, ⟨fun f => decide (f.kind = .r2), .always⟩, ⟨fun f => decide (f.kind = .r3), .always⟩, ⟨fun f => decide (f.kind = .r4), .always⟩, ⟨fun f => decide (f.kind = .r5), .always⟩, ⟨fun f => decide (f.kind = .r6), .always⟩, ⟨fun f => decide (f.kind = .r7), .always⟩, ⟨fun f => decide (f.kind = .r8), .always⟩, ⟨fun f => decide (f.kind = .r9), .always⟩, ⟨fun f => decide (f.kind = .r10), .always⟩, ⟨fun f => decide (f.kind = .r11), .always⟩, ⟨fun f => decide (f.kind = .r12), .always⟩, ⟨fun f => decide (f.kind = .r13), .always⟩, ⟨fun f => decide (f.kind = .r14), .always⟩, ⟨fun f => decide (f.kind = .r15), .always⟩], Outcome.nivo⟩
def g9d1_2 : FRule Features Outcome := c9d1_2
/-- čl. 9.1 st. 3, its own conditions: "9.1.3. Prihodi iz tačke 9.1.1. rbr 7.i 8. ovog pravilnika uplaćuju se u skladu sa članom 13. Zakona o vraćanju, dodjeli i prodaji stanova ("Službene novine Federacije BiH", br. 28/05 i 2/08)." | "9.1.3. Prihodi iz tačke 9.1.1. rbr 7.i 8. ovog pravilnika uplaćuju se u skladu sa članom 13. Zakona o vraćanju, dodjeli i prodaji stanova ("Službene novine Federacije BiH", br. 28/05 i 2/08)." -/
def c9d1_3 : FRule Features Outcome :=
  ⟨"čl. 9.1 st. 3", [⟨fun f => decide (f.kind = .r7), .always⟩, ⟨fun f => decide (f.kind = .r8), .always⟩], Outcome.stanovi⟩
def g9d1_3 : FRule Features Outcome := c9d1_3
/-- čl. 9.1 st. 4, its own conditions: "9.1.4. Prihod iz tačke 9.1.1. rbr 10. ovog pravilnika uplaćuje se u skladu sa odredbama Zakona o investiranju javnih sredstava ("Službene novine Federacije BiH", br. 77/04 i 48/08)." -/
def c9d1_4 : FRule Features Outcome :=
  ⟨"čl. 9.1 st. 4", [⟨fun f => decide (f.kind = .r10), .always⟩], Outcome.invest⟩
def g9d1_4 : FRule Features Outcome := c9d1_4

def rules : List (FRule Features Outcome) :=
  [g9d1_2, g9d1_3, g9d1_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every payment of a kind of revenue of tačka 9.1.1.: the table lists the kinds of the section, and tač. 1.1 says the rulebook prescribes the manner of payment of public revenues. -/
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

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 9.1 st. 2", "čl. 9.1 st. 3"),
      ([], "čl. 9.1 st. 3", "čl. 9.1 st. 2")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 9.1 st. 2", "čl. 9.1 st. 3"),
      ([], "čl. 9.1 st. 3", "čl. 9.1 st. 2")] := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([], "čl. 9.1 st. 2", "čl. 9.1 st. 4"),
      ([], "čl. 9.1 st. 4", "čl. 9.1 st. 2")] := by decide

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

theorem text_reach_c9d1_2 : Text.g9d1_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9d1_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c9d1_3 : Text.g9d1_3.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9d1_3.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c9d1_4 : Text.g9d1_4.Holds a9 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9d1_4.cond a9) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A payment of one of the kinds of revenue of tač. 9.1.1. -/
structure Payment where
  /-- vrsta prihoda iz tačke 9.1.1. -/
  kind : Kind
  deriving DecidableEq, Repr

/-- The measures of a `Payment`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Payment where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.r1⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Payment`. -/
def feat (s : Payment) : Features := ⟨s.kind⟩

/-- čl. 9.1 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c9d1_2 : Norm Payment Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 9.1 st. 2") Text.c9d1_2 []

/-- čl. 9.1 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c9d1_3 : Norm Payment Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 9.1 st. 3") Text.c9d1_3 []

/-- čl. 9.1 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c9d1_4 : Norm Payment Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 9.1 st. 4") Text.c9d1_4 []

theorem collide_c9d1_2_c9d1_3 : Collide n_c9d1_2 n_c9d1_3 ⟨.r7⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 9.1 st. 3 is strictly narrower than čl. 9.1 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c9d1_2_c9d1_3 : Settled n_c9d1_3 n_c9d1_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.r1⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c9d1_2_c9d1_3 : ¬ GenuineConflict n_c9d1_2 n_c9d1_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c9d1_2_c9d1_3)

theorem collide_c9d1_2_c9d1_4 : Collide n_c9d1_2 n_c9d1_4 ⟨.r10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 9.1 st. 4 is strictly narrower than čl. 9.1 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c9d1_2_c9d1_4 : Settled n_c9d1_4 n_c9d1_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.r1⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c9d1_2_c9d1_4 : ¬ GenuineConflict n_c9d1_2 n_c9d1_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c9d1_2_c9d1_4)

end BihLaw.Discovery.FbihUplata91
