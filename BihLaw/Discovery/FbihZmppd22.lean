import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZmppd22

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zmppd-22.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH law on support to families with children čl. 22: which body decides the appeal, by the right claimed.

* act: Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 52/22, 58/24; jurisdiction `fbih`, rank `law`;
  version: 52/22 with 58/24 applied here (no official consolidated text).
* situation: An appeal against a first-instance decision on a right of the Law, by the right it is about.
* measures: .
* feature `right` (`childAllowance` (Dječji dodatak), `motherAid` (Novčana pomoć nezaposlenoj porodilji)): the right the decision is about (čl. 10 st. 1: "Prava koja, u smislu ovog zakona, ostvaruje porodica s djecom su:").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every appeal on one of the two rights of čl. 10 st. 1 (čl. 10 st. 2: "Prava iz stava (1) ovoga člana ostvaruju se pod uslovima, na način i po postupku utvrđenim ovim zakonom.").
* reading: Čl. 10 st. 1 lists two rights and čl. 22 names them by their items; the additional rights a canton may give (čl. 10 st. 3) are rights of cantonal law and are left out.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZmppd22

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 52/22, 58/24). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article }

/-- the right the decision is about (čl. 10 st. 1: "Prava koja, u smislu ovog zakona, ostvaruje porodica s djecom su:"). -/
inductive FamilyRight where
  /-- Dječji dodatak (čl. 10 st. 1 tač. a) -/
  | childAllowance
  /-- Novčana pomoć nezaposlenoj porodilji (čl. 10 st. 1 tač. b) -/
  | motherAid
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the right the decision is about (čl. 10 st. 1: "Prava koja, u smislu ovog zakona, ostvaruje porodica s djecom su:") -/
  right : FamilyRight
  deriving DecidableEq, Repr

/-- right = childAllowance -/
def a0 : Features := ⟨.childAllowance⟩
/-- right = motherAid -/
def a1 : Features := ⟨.motherAid⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the body that decides the appeal. -/
inductive Outcome where
  /-- Federalno ministarstvo rada i socijalne politike -/
  | federal
  /-- kantonalno ministarstvo nadležno za oblast socijalne i dječje zaštite -/
  | cantonal
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 22 st. 1, its own conditions: "O pravu iz člana 10. stav (1) tačka a) ovoga zakona u prvom stepenu odlučuje nadležni centar za socijalni rad, odnosno opštinska služba socijalne zaštite prema mjestu prebivališta djeteta, a o žalbama protiv odluka donesenih u prvom stepenu odlučuje Federalno ministarstvo rada i socijalne politike" -/
def c22_1 : FRule Features Outcome :=
  ⟨"čl. 22 st. 1", [⟨fun f => decide (f.right = .childAllowance), .always⟩], Outcome.federal⟩
def g22_1 : FRule Features Outcome := c22_1
/-- čl. 22 st. 2, its own conditions: "O pravu iz člana 10. stav (1) tačka b) ovoga zakona u prvom stepenu odlučuje nadležni centar za socijalni rad, odnosno opštinska služba socijalne zaštite prema mjestu prebivališta nezaposlene porodilje u skladu s ovim zakonom i kantonalnim propisima, a o žalbama protiv odluka donesenih u prvom stepenu odlučuje kantonalno ministarstvo nadležno za oblast socijalne i dječje zaštite" -/
def c22_2 : FRule Features Outcome :=
  ⟨"čl. 22 st. 2", [⟨fun f => decide (f.right = .motherAid), .always⟩], Outcome.cantonal⟩
def g22_2 : FRule Features Outcome := c22_2

def rules : List (FRule Features Outcome) :=
  [g22_1, g22_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every appeal on one of the two rights of čl. 10 st. 1. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c22_1 : Text.g22_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c22_2 : Text.g22_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihZmppd22
