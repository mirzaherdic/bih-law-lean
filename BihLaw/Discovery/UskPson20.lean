import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskPson20

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-pson-20.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

USK Pedagoški standardi i normativi za osnovno obrazovanje čl. 20 st. 4: the share of a teaching aids operator's post recognised to a primary school, by the number of pupils.

* act: Pedagoški standardi i normativi za osnovno obrazovanje, Službeni glasnik Unsko-sanskog kantona 20/24; jurisdiction `canton-unsko-sanski`, rank `bylaw`;
  version: 20/24 as published (no amending act found, BIH-0270).
* situation: A primary school, by its number of pupils.
* measures: broj učenika (učenik; čl. 20 st. 4: "Škola koja ima do 250 učenika").
* gap domain: every primary school: st. 4 sorts schools from 'do 250' to 'preko 750' pupils (čl. 20 st. 4: "Škola koja ima do 250 učenika, priznaje joj se 0,25 izvršioca").
* reading: Measure: the school's number of pupils, a whole number. 'do 250' includes 250, because the next clause starts at 251; both ends of 'od 251-500' and 'od 501-750' are included; 'preko 750' is above 750 (MH-3020).
* reading: The paragraph is one sentence whose four clauses each start 'škola koja ima'; they are cited as rows of the declared run.
* not modelled (unsupported): čl. 20 st. 5, "Škola može zaposliti rukovaoca nastavnom tehnikom uz prethodno pribavljenu saglasnost ministra": the minister's consent: no count.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskPson20

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pedagoški standardi i normativi za osnovno obrazovanje (Službeni glasnik Unsko-sanskog kantona 20/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := "Pedagoški standardi i normativi za osnovno obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 20/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the share of a teaching aids operator's post recognised to the school. -/
inductive Outcome where
  /-- 0,25 izvršioca -/
  | r25
  /-- 0,50 izvršioca -/
  | r50
  /-- 0,75 izvršioca -/
  | r75
  /-- 1 izvršioc -/
  | r100
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj učenika", unit := "učenik" }]

/-- čl. 20 st. 4 row 1, its own conditions: "Škola koja ima do 250 učenika, priznaje joj se 0,25 izvršioca" -/
def c20_4_r1 : FRule Features Outcome :=
  ⟨"čl. 20 st. 4 row 1", [⟨fun _ => true, (.atom (.cmp 0 .le 250 "učenik"))⟩], Outcome.r25⟩
def g20_4_r1 : FRule Features Outcome := c20_4_r1
/-- čl. 20 st. 4 row 2, its own conditions: "škola koja ima od 251-500 učenika, priznaje joj se 0,50 izvršioca" -/
def c20_4_r2 : FRule Features Outcome :=
  ⟨"čl. 20 st. 4 row 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 251 "učenik")) (.atom (.cmp 0 .le 500 "učenik")))⟩], Outcome.r50⟩
def g20_4_r2 : FRule Features Outcome := c20_4_r2
/-- čl. 20 st. 4 row 3, its own conditions: "škola koja ima od 501-750 učenika, priznaje joj se 0,75 izvršioca" -/
def c20_4_r3 : FRule Features Outcome :=
  ⟨"čl. 20 st. 4 row 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 501 "učenik")) (.atom (.cmp 0 .le 750 "učenik")))⟩], Outcome.r75⟩
def g20_4_r3 : FRule Features Outcome := c20_4_r3
/-- čl. 20 st. 4 row 4, its own conditions: "škola koja ima preko 750 učenika, priznaje joj se 1 izvršioc" -/
def c20_4_r4 : FRule Features Outcome :=
  ⟨"čl. 20 st. 4 row 4", [⟨fun _ => true, (.atom (.cmp 0 .gt 750 "učenik"))⟩], Outcome.r100⟩
def g20_4_r4 : FRule Features Outcome := c20_4_r4

def rules : List (FRule Features Outcome) :=
  [g20_4_r1, g20_4_r2, g20_4_r3, g20_4_r4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every primary school: st. 4 sorts schools from 'do 250' to 'preko 750' pupils. -/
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

theorem text_reach_c20_4_r1 : Text.g20_4_r1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_4_r1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_4_r2 : Text.g20_4_r2.Holds a0 (Logic.vecFun [251]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_4_r2.cond a0) = .found [[251]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_4_r3 : Text.g20_4_r3.Holds a0 (Logic.vecFun [501]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_4_r3.cond a0) = .found [[501]] by decide)
    (List.Mem.head _)

theorem text_reach_c20_4_r4 : Text.g20_4_r4.Holds a0 (Logic.vecFun [751]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_4_r4.cond a0) = .found [[751]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.UskPson20
