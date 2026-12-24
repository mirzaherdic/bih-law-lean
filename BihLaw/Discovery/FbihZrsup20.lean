import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZrsup20

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zrsup-20.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o reprezentativnosti čl. 20 st. 6-7 and 21 st. 1-2: which ministry decides on representativeness.

* act: Zakon o reprezentativnosti sindikata i udruženja poslodavaca, Službene novine Federacije BiH 103/21; jurisdiction `fbih`, rank `law`;
  version: the corpus text of 103/21 (no amending act found).
* situation: A request that a ministry establish representativeness, by the level it is asked for.
* measures: .
* feature `nivo` (`fedPoslodavac` (kod poslodavaca u kojima Vlada Federacije Bosne i Hercegovine vrši ovlaštenja), `drugiPoslodavac` (kod svih drugih poslodavaca), `federacija` (na teritoriji Federacije), `kanton` (za područje kantona)): nivo za koji se traži reprezentativnost (čl. 20 st. 5: "o reprezentativnosti sindikata kod poslodavca može, na zahtjev tog sindikata, da odlučuje federalno odnosno kantonalno ministarstvo nadležno za rad").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every level the act establishes representativeness for: an employer (čl. 6, 20), a canton or an activity in it, the Federation or an activity in it (čl. 7-9, 14-16, 21) (čl. 1 st. 1: "Ovim zakonom uređuju se kriteriji, uvjeti i postupak utvrđivanja reprezentativnosti sindikata i udruženja poslodavaca").
* reading: Čl. 20 st. 7 speaks of all other employers, so the two kinds of employer exclude each other by the text.
* reading: At an employer the ministry decides only after the employer did not (čl. 20 st. 5); the first decision is the employer's and is outside this schedule.
* reading: An activity in the Federation goes with the Federation, an activity in a canton with the canton, as čl. 21 st. 1 and 2 join them ('odnosno').
* not modelled (unsupported): čl. 6 st. 1, "ima najmanje 20% članova u odnosu na ukupan broj zaposlenih kod poslodavca": a share of employees is no counted unit of the grid.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZrsup20

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o reprezentativnosti sindikata i udruženja poslodavaca (Službene novine Federacije BiH 103/21). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o reprezentativnosti sindikata i udruženja poslodavaca",
    gazette := "Službene novine Federacije BiH 103/21", article }

/-- nivo za koji se traži reprezentativnost (čl. 20 st. 5: "o reprezentativnosti sindikata kod poslodavca može, na zahtjev tog sindikata, da odlučuje federalno odnosno kantonalno ministarstvo nadležno za rad"). -/
inductive Level where
  /-- kod poslodavaca u kojima Vlada Federacije Bosne i Hercegovine vrši ovlaštenja (čl. 20 st. 6) -/
  | fedPoslodavac
  /-- kod svih drugih poslodavaca (čl. 20 st. 7) -/
  | drugiPoslodavac
  /-- na teritoriji Federacije (čl. 21 st. 1) -/
  | federacija
  /-- za područje kantona (čl. 21 st. 2) -/
  | kanton
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- nivo za koji se traži reprezentativnost (čl. 20 st. 5: "o reprezentativnosti sindikata kod poslodavca može, na zahtjev tog sindikata, da odlučuje federalno odnosno kantonalno ministarstvo nadležno za rad") -/
  nivo : Level
  deriving DecidableEq, Repr

/-- nivo = fedPoslodavac -/
def a0 : Features := ⟨.fedPoslodavac⟩
/-- nivo = drugiPoslodavac -/
def a1 : Features := ⟨.drugiPoslodavac⟩
/-- nivo = federacija -/
def a2 : Features := ⟨.federacija⟩
/-- nivo = kanton -/
def a3 : Features := ⟨.kanton⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the ministry that decides. -/
inductive Outcome where
  /-- federalno ministarstvo nadležno za rad -/
  | federalno
  /-- kantonalno ministarstvo nadležno za rad -/
  | kantonalno
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 20 st. 6, its own conditions: "U slučajevima iz stava (5) ovog člana federalno ministarstvo nadležno za rad odlučuje kada se radi o utvrđivanju reprezentativnosti kod poslodavaca u kojima Vlada Federacije Bosne i Hercegovine vrši ovlaštenja na osnovu državnog kapitala iz nadležnosti Federacije, u federalnim organima uprave, upravnim organizacijama, pravnim licima s javnim ovlaštenjima na teritoriji Federacije, kao i javnim ustanovama i javnim preduzećima čiji je osnivač Federacija." -/
def c20_6 : FRule Features Outcome :=
  ⟨"čl. 20 st. 6", [⟨fun f => decide (f.nivo = .fedPoslodavac), .always⟩], Outcome.federalno⟩
def g20_6 : FRule Features Outcome := c20_6
/-- čl. 20 st. 7, its own conditions: "U slučajevima iz stava (5) ovog člana kantonalno ministarstvo nadležno za rad odlučuje kada se radi o utvrđivanju reprezentativnosti kod svih drugih poslodavaca prema mjestu sjedišta poslodavca." -/
def c20_7 : FRule Features Outcome :=
  ⟨"čl. 20 st. 7", [⟨fun f => decide (f.nivo = .drugiPoslodavac), .always⟩], Outcome.kantonalno⟩
def g20_7 : FRule Features Outcome := c20_7
/-- čl. 21 st. 1, its own conditions: "Reprezentativnost sindikata, odnosno udruženja poslodavaca na teritoriji Federacije, odnosno za područje ili oblast djelatnosti na teritoriji Federacije, na zahtjev sindikata, odnosno udruženja poslodavaca utvrđuje federalno ministarstvo nadležno za rad." -/
def c21_1 : FRule Features Outcome :=
  ⟨"čl. 21 st. 1", [⟨fun f => decide (f.nivo = .federacija), .always⟩], Outcome.federalno⟩
def g21_1 : FRule Features Outcome := c21_1
/-- čl. 21 st. 2, its own conditions: "Reprezentativnost sindikata, odnosno udruženja poslodavaca za područje kantona, odnosno za područje ili oblast djelatnosti na području kantona, na zahtjev sindikata, odnosno udruženja poslodavaca utvrđuje kantonalno ministarstvo nadležno za rad." -/
def c21_2 : FRule Features Outcome :=
  ⟨"čl. 21 st. 2", [⟨fun f => decide (f.nivo = .kanton), .always⟩], Outcome.kantonalno⟩
def g21_2 : FRule Features Outcome := c21_2

def rules : List (FRule Features Outcome) :=
  [g20_6, g20_7, g21_1, g21_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every level the act establishes representativeness for: an employer (čl. 6, 20), a canton or an activity in it, the Federation or an activity in it (čl. 7-9, 14-16, 21). -/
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

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c20_6 : Text.g20_6.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_6.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_7 : Text.g20_7.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_7.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c21_1 : Text.g21_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g21_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c21_2 : Text.g21_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g21_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihZrsup20
