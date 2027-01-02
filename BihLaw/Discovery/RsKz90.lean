import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsKz90

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-kz-90.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Krivični zakonik čl. 90 st. 2 tač. 3–6 and čl. 91 st. 1: deleting a conviction from the criminal records, by the sentence.

* act: Krivični zakonik Republike Srpske, Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23; jurisdiction `rs`, rank `law`;
  version: 64/17 with every amending act to 78/26 and the court decisions applied here (no official consolidated text).
* situation: A conviction to imprisonment, by its length in whole years.
* measures: izrečena kazna zatvora (godina; čl. 91 st. 1: "preko deset godina").
* gap domain: every conviction to imprisonment for a term (čl. 90 st. 4: "Osuda će se smatrati brisanom u momentu kada su ispunjeni uslovi propisani ovim članom").
* reading: No new offence in the period is assumed in every item.
* reading: Life imprisonment is no length of this grid; čl. 91 says only 'preko deset godina'.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsKz90

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- when and by whom the conviction is deleted. -/
inductive Outcome where
  /-- proteknu tri godine -/
  | i3
  /-- protekne pet godina -/
  | i4
  /-- protekne deset godina -/
  | i5
  /-- protekne petnaest godina -/
  | i6
  /-- proteklo dvadeset godina -/
  | court
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "izrečena kazna zatvora", unit := "godina" }]

/-- čl. 90 st. 2 tač. 3, its own conditions: "osuda na novčanu kaznu, kaznu oduzimanja vozačke dozvole ili kaznu zatvora do jedne godine brišu se iz kaznene evidencije kad proteknu tri godine od dana izvršene, izdržane, oproštene ili zastarjele kazne – pod uslovom da osuđeni za to vrijeme ne učini novo krivično djelo" -/
def c90_2_3 : FRule Features Outcome :=
  ⟨"čl. 90 st. 2 tač. 3", [⟨fun _ => true, (.atom (.cmp 0 .le 1 "godina"))⟩], Outcome.i3⟩
def g90_2_3 : FRule Features Outcome := c90_2_3
/-- čl. 90 st. 2 tač. 4, its own conditions: "osude na kaznu zatvora preko jedne do tri godine brišu se iz kaznene evidencije kad protekne pet godina od dana izvršene, izdržane, oproštene ili zastarjele kazne – pod uslovom da osuđeni za to vrijeme ne učini novo krivično djelo" -/
def c90_2_4 : FRule Features Outcome :=
  ⟨"čl. 90 st. 2 tač. 4", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 1 "godina")) (.atom (.cmp 0 .le 3 "godina")))⟩], Outcome.i4⟩
def g90_2_4 : FRule Features Outcome := c90_2_4
/-- čl. 90 st. 2 tač. 5, its own conditions: "osude na kaznu zatvora preko tri do pet godina brišu se iz kaznene evidencije kad protekne deset godina od dana izvršene, izdržane, oproštene ili zastarjele kazne – pod uslovom da osuđeni za to vrijeme ne učini novo krivično djelo" -/
def c90_2_5 : FRule Features Outcome :=
  ⟨"čl. 90 st. 2 tač. 5", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 3 "godina")) (.atom (.cmp 0 .le 5 "godina")))⟩], Outcome.i5⟩
def g90_2_5 : FRule Features Outcome := c90_2_5
/-- čl. 90 st. 2 tač. 6, its own conditions: "osuda na kaznu zatvora preko pet do deset godina briše se iz kaznene evidencije kad protekne petnaest godina od dana izdržane, oproštene ili zastarjele kazne – pod uslovom da osuđeni za to vrijeme ne izvrši novo krivično djelo." -/
def c90_2_6 : FRule Features Outcome :=
  ⟨"čl. 90 st. 2 tač. 6", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 5 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.i6⟩
def g90_2_6 : FRule Features Outcome := c90_2_6
/-- čl. 91 st. 1, its own conditions: "Sud može, na molbu osuđenog, odrediti da se iz kaznene evidencije briše osuda na kaznu zatvora preko deset godina, ako je proteklo dvadeset godina od dana izdržane, oproštene ili zastarjele kazne, a u tom vremenu osuđeni nije izvršio novo krivično djelo." -/
def c91_1 : FRule Features Outcome :=
  ⟨"čl. 91 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 10 "godina"))⟩], Outcome.court⟩
def g91_1 : FRule Features Outcome := c91_1

def rules : List (FRule Features Outcome) :=
  [g90_2_3, g90_2_4, g90_2_5, g90_2_6, g91_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every conviction to imprisonment for a term. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c90_2_3 : Text.g90_2_3.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g90_2_3.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c90_2_4 : Text.g90_2_4.Holds a0 (Logic.vecFun [2]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g90_2_4.cond a0) = .found [[2]] by decide)
    (List.Mem.head _)

theorem text_reach_c90_2_5 : Text.g90_2_5.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g90_2_5.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

theorem text_reach_c90_2_6 : Text.g90_2_6.Holds a0 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g90_2_6.cond a0) = .found [[6]] by decide)
    (List.Mem.head _)

theorem text_reach_c91_1 : Text.g91_1.Holds a0 (Logic.vecFun [11]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g91_1.cond a0) = .found [[11]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsKz90
