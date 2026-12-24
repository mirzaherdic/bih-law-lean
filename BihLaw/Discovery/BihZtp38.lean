import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihZtp38

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-ztp-38.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Zakon o zaštiti tajnih podataka čl. 38 and 43: the kind of security check by level of secrecy.

* act: Zakon o zaštiti tajnih podataka, Službeni glasnik BiH 54/05, 12/09; jurisdiction `state`, rank `law`;
  version: 54/05 with 12/09 applied (corpus/).
* situation: A request for a clearance (čl. 38, 43), by the level of secrecy of the data the person is to have access to.
* measures: .
* feature `level` (`conf` (POVJERLJIVO), `secret` (TAJNO), `top` (VRLO TAJNO)): the level of secrecy the clearance is for (čl. 38: "Zavisno od karaktera tajnih podataka kojima će određena osoba imati pristup prije izdavanja dozvole, ovlašteni zvaničnik osigurat će provođenje").
* the search runs once per feature assignment (3, `assignments`), each a threshold grid.
* gap domain: every request for a clearance: the three levels for which čl. 38 knows a clearance (čl. 38: "Zavisno od karaktera tajnih podataka kojima će određena osoba imati pristup prije izdavanja dozvole, ovlašteni zvaničnik osigurat će provođenje").
* reading: One clearance rests on one kind of check, so two different kinds for one level clash.
* reading: Čl. 43 is read as saying which check the clearance of each level follows: the authority issues it 'nakon provedene' check of that kind.
* reading: INTERNO is left out: čl. 34 st. 1 and 38 know no clearance for it.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihZtp38

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o zaštiti tajnih podataka (Službeni glasnik BiH 54/05, 12/09). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti tajnih podataka",
    gazette := "Službeni glasnik BiH 54/05, 12/09", article }

/-- the level of secrecy the clearance is for (čl. 38: "Zavisno od karaktera tajnih podataka kojima će određena osoba imati pristup prije izdavanja dozvole, ovlašteni zvaničnik osigurat će provođenje"). -/
inductive SecrecyLevel where
  /-- POVJERLJIVO (čl. 38 tač. a) -/
  | conf
  /-- TAJNO (čl. 38 tač. b) -/
  | secret
  /-- VRLO TAJNO (čl. 38 tač. c) -/
  | top
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the level of secrecy the clearance is for (čl. 38: "Zavisno od karaktera tajnih podataka kojima će određena osoba imati pristup prije izdavanja dozvole, ovlašteni zvaničnik osigurat će provođenje") -/
  level : SecrecyLevel
  deriving DecidableEq, Repr

/-- level = conf -/
def a0 : Features := ⟨.conf⟩
/-- level = secret -/
def a1 : Features := ⟨.secret⟩
/-- level = top -/
def a2 : Features := ⟨.top⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the kind of security check that leads to the clearance. -/
inductive Outcome where
  /-- osnovne sigurnosne provjere -/
  | basic
  /-- proširene sigurnosne provjere -/
  | extended
  /-- proširene sigurnosne provjere sa sigurnosnim istraživanjem -/
  | research
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 38 tač. a, its own conditions: "osnovne sigurnosne provjere za imenovanje na dužnost ili zasnivanje radnog odnosa u organu i izdavanje dozvole za pristup podacima stepena POVJERLJIVO," -/
def c38_a : FRule Features Outcome :=
  ⟨"čl. 38 tač. a", [⟨fun f => decide (f.level = .conf), .always⟩], Outcome.basic⟩
def g38_a : FRule Features Outcome := c38_a
/-- čl. 38 tač. b, its own conditions: "proširene sigurnosne provjere za izdavanje dozvole za pristup podacima stepena TAJNO, i" -/
def c38_b : FRule Features Outcome :=
  ⟨"čl. 38 tač. b", [⟨fun f => decide (f.level = .secret), .always⟩], Outcome.extended⟩
def g38_b : FRule Features Outcome := c38_b
/-- čl. 38 tač. c, its own conditions: "proširene sigurnosne provjere sa sigurnosnim istraživanjem za izdavanje dozvole za pristup podacima stepena VRLO TAJNO." -/
def c38_c : FRule Features Outcome :=
  ⟨"čl. 38 tač. c", [⟨fun f => decide (f.level = .top), .always⟩], Outcome.research⟩
def g38_c : FRule Features Outcome := c38_c
/-- čl. 43 tač. a, its own conditions: "osnovne sigurnosne provjere, ako nisu utvrđene sigurnosne smetnje, izdaju dozvolu za pristup tajnim podacima stepena POVJERLJIVO," -/
def c43_a : FRule Features Outcome :=
  ⟨"čl. 43 tač. a", [⟨fun f => decide (f.level = .conf), .always⟩], Outcome.basic⟩
def g43_a : FRule Features Outcome := c43_a
/-- čl. 43 tač. b, its own conditions: "proširene sigurnosne provjere, ako nisu utvrđene sigurnosne smetnje, izdaju dozvolu za pristup tajnim podacima stepena TAJNO," -/
def c43_b : FRule Features Outcome :=
  ⟨"čl. 43 tač. b", [⟨fun f => decide (f.level = .secret), .always⟩], Outcome.extended⟩
def g43_b : FRule Features Outcome := c43_b
/-- čl. 43 tač. c, its own conditions: "proširene sigurnosne provjere sa sigurnosnim istraživanjem, ako nisu utvrđene sigurnosne smetnje, izdaju dozvolu za pristup tajnim podacima stepena VRLO TAJNO." -/
def c43_c : FRule Features Outcome :=
  ⟨"čl. 43 tač. c", [⟨fun f => decide (f.level = .top), .always⟩], Outcome.research⟩
def g43_c : FRule Features Outcome := c43_c

def rules : List (FRule Features Outcome) :=
  [g38_a, g38_b, g38_c, g43_a, g43_b, g43_c]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every request for a clearance: the three levels for which čl. 38 knows a clearance. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c38_a : Text.g38_a.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g38_a.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c38_b : Text.g38_b.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g38_b.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c38_c : Text.g38_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g38_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c43_a : Text.g43_a.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g43_a.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c43_b : Text.g43_b.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g43_b.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c43_c : Text.g43_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g43_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BihZtp38
