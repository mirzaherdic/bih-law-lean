import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZoo625

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zoo-625.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o obligacionim odnosima čl. 625 and 626: who bears the risk of the thing made, by who gave the material.

* act: Zakon o obligacionim odnosima, Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11; jurisdiction `fbih`, rank `law`;
  version: SFRJ text to 57/89 (ekavian edition of a Serbian Government body) with FBiH 29/03 and 42/11; the articles RBiH 2/92 and 13/93 or SRJ 31/93 reworded are left out of the corpus.
* situation: A thing made under a contract for work and destroyed or damaged by chance before the handover, by who gave the material and whether the customer was in delay in receiving it.
* measures: .
* feature `material` (`worker` (poslenik dao materijal), `customer` (on dao materijal), `both` (bitan deo materijala)): who gave the material (čl. 625 st. 1: "U slučaju kad je poslenik dao materijal za izradu stvari a stvar bude oštećena ili propadne iz ma kog uzroka pre predaje naručiocu, rizik snosi poslenik").
* feature `delay` (yes/no): the customer is in delay in receiving the thing (čl. 625 st. 3: "Ako je naručilac pao u docnju zbog neprimanja ponuđene stvari, rizik slučajne propasti ili oštećenja stvari prelazi na njega.").
* the search runs once per feature assignment (6, `assignments`), each a threshold grid.
* gap domain: every thing made under a contract for work and destroyed or damaged by chance before the handover, whoever gave the material (čl. 626 st. 1: "Rizik slučajne propasti ili oštećenja stvari snosi naručilac ako je on dao materijal za izradu.").
* exception read: čl. 625 st. 1 does not apply where delay = true (čl. 625 st. 3: "Ako je naručilac pao u docnju zbog neprimanja ponuđene stvari"): st. 3 moves the risk of st. 1 to the customer in delay ('prelazi na njega'), so it is an exception to st. 1
* reading: 'Dao materijal' is read as also met by a party that gave a part of the material: čl. 601 st. 2 names contracts for work in which the customer gives 'bitan deo materijala', so the rest comes from the contractor, and neither čl. 625 nor 626 says 'all the material'. The collision at 'both' rests on this reading.
* not modelled (unsupported): čl. 625 st. 2, "Ako je naručilac pregledao izvršeni rad i odobrio ga, smatra se da mu je stvar predata": the approved thing counts as handed over, so it is outside the situation (before the handover).
* not modelled (unsupported): čl. 626 st. 2, "poslenik ima pravo na naknadu samo ako je stvar propala ili bila oštećena posle dolaska naručioca u docnju": the remuneration, another outcome than the risk; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZoo625

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- who gave the material (čl. 625 st. 1: "U slučaju kad je poslenik dao materijal za izradu stvari a stvar bude oštećena ili propadne iz ma kog uzroka pre predaje naručiocu, rizik snosi poslenik"). -/
inductive MaterialFrom where
  /-- poslenik dao materijal (čl. 625 st. 1) -/
  | worker
  /-- on dao materijal (čl. 626 st. 1) -/
  | customer
  /-- bitan deo materijala (čl. 601 st. 2) -/
  | both
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- who gave the material (čl. 625 st. 1: "U slučaju kad je poslenik dao materijal za izradu stvari a stvar bude oštećena ili propadne iz ma kog uzroka pre predaje naručiocu, rizik snosi poslenik") -/
  material : MaterialFrom
  /-- the customer is in delay in receiving the thing (čl. 625 st. 3: "Ako je naručilac pao u docnju zbog neprimanja ponuđene stvari, rizik slučajne propasti ili oštećenja stvari prelazi na njega.") -/
  delay : Bool
  deriving DecidableEq, Repr

/-- material = worker, delay = false -/
def a0 : Features := ⟨.worker, false⟩
/-- material = worker, delay = true -/
def a1 : Features := ⟨.worker, true⟩
/-- material = customer, delay = false -/
def a2 : Features := ⟨.customer, false⟩
/-- material = customer, delay = true -/
def a3 : Features := ⟨.customer, true⟩
/-- material = both, delay = false -/
def a4 : Features := ⟨.both, false⟩
/-- material = both, delay = true -/
def a5 : Features := ⟨.both, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- who bears the risk of accidental destruction or damage. -/
inductive Outcome where
  /-- rizik snosi poslenik -/
  | contractor
  /-- snosi naručilac -/
  | customer
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 625 st. 1, its own conditions: "U slučaju kad je poslenik dao materijal za izradu stvari a stvar bude oštećena ili propadne iz ma kog uzroka pre predaje naručiocu, rizik snosi poslenik" | "U slučaju kad je poslenik dao materijal za izradu stvari a stvar bude oštećena ili propadne iz ma kog uzroka pre predaje naručiocu, rizik snosi poslenik" -/
def c625_1 : FRule Features Outcome :=
  ⟨"čl. 625 st. 1", [⟨fun f => decide (f.material = .worker), .always⟩, ⟨fun f => decide (f.material = .both), .always⟩], Outcome.contractor⟩
/-- čl. 625 st. 1 as the grid takes it, minus its exceptions (čl. 625 st. 3: "Ako je naručilac pao u docnju zbog neprimanja ponuđene stvari"). -/
def g625_1 : FRule Features Outcome := c625_1.minus [(fun f => decide (f.delay = true))]
/-- čl. 625 st. 3, its own conditions: "Ako je naručilac pao u docnju zbog neprimanja ponuđene stvari, rizik slučajne propasti ili oštećenja stvari prelazi na njega." -/
def c625_3 : FRule Features Outcome :=
  ⟨"čl. 625 st. 3", [⟨fun f => decide (f.delay = true), .always⟩], Outcome.customer⟩
def g625_3 : FRule Features Outcome := c625_3
/-- čl. 626 st. 1, its own conditions: "Rizik slučajne propasti ili oštećenja stvari snosi naručilac ako je on dao materijal za izradu." | "Rizik slučajne propasti ili oštećenja stvari snosi naručilac ako je on dao materijal za izradu." -/
def c626_1 : FRule Features Outcome :=
  ⟨"čl. 626 st. 1", [⟨fun f => decide (f.material = .customer), .always⟩, ⟨fun f => decide (f.material = .both), .always⟩], Outcome.customer⟩
def g626_1 : FRule Features Outcome := c626_1

def rules : List (FRule Features Outcome) :=
  [g625_1, g625_3, g626_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every thing made under a contract for work and destroyed or damaged by chance before the handover, whoever gave the material. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 625 st. 1, its own conditions: "U slučaju kad je poslenik dao materijal za izradu stvari a stvar bude oštećena ili propadne iz ma kog uzroka pre predaje naručiocu, rizik snosi poslenik" | "U slučaju kad je poslenik dao materijal za izradu stvari a stvar bude oštećena ili propadne iz ma kog uzroka pre predaje naručiocu, rizik snosi poslenik" -/
def c625_1 : FRule Features Outcome :=
  ⟨"čl. 625 st. 1", [⟨fun f => decide (f.material = .worker), .always⟩, ⟨fun f => decide (f.material = .both), .always⟩], Outcome.contractor⟩
def g625_1 : FRule Features Outcome := c625_1
/-- čl. 625 st. 3, its own conditions: "Ako je naručilac pao u docnju zbog neprimanja ponuđene stvari, rizik slučajne propasti ili oštećenja stvari prelazi na njega." -/
def c625_3 : FRule Features Outcome :=
  ⟨"čl. 625 st. 3", [⟨fun f => decide (f.delay = true), .always⟩], Outcome.customer⟩
def g625_3 : FRule Features Outcome := c625_3
/-- čl. 626 st. 1, its own conditions: "Rizik slučajne propasti ili oštećenja stvari snosi naručilac ako je on dao materijal za izradu." | "Rizik slučajne propasti ili oštećenja stvari snosi naručilac ako je on dao materijal za izradu." -/
def c626_1 : FRule Features Outcome :=
  ⟨"čl. 626 st. 1", [⟨fun f => decide (f.material = .customer), .always⟩, ⟨fun f => decide (f.material = .both), .always⟩], Outcome.customer⟩
def g626_1 : FRule Features Outcome := c626_1

def rules : List (FRule Features Outcome) :=
  [g625_1, g625_3, g626_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every thing made under a contract for work and destroyed or damaged by chance before the handover, whoever gave the material. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([], "čl. 625 st. 1", "čl. 626 st. 1"),
      ([], "čl. 626 st. 1", "čl. 625 st. 1")] := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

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

theorem text_reach_c625_1 : Text.g625_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g625_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c625_3 : Text.g625_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g625_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c626_1 : Text.g626_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g626_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 625 st. 1", "čl. 625 st. 3"),
      ([], "čl. 625 st. 3", "čl. 625 st. 1")] := by decide

/-- Noexc, a2: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) = .none := by decide

/-- Noexc, a3: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) = .none := by decide

/-- Noexc, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) =
    .found [([], "čl. 625 st. 1", "čl. 626 st. 1"),
      ([], "čl. 626 st. 1", "čl. 625 st. 1")] := by decide

/-- Noexc, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) =
    .found [([], "čl. 625 st. 1", "čl. 625 st. 3"),
      ([], "čl. 625 st. 1", "čl. 626 st. 1"),
      ([], "čl. 625 st. 3", "čl. 625 st. 1"),
      ([], "čl. 626 st. 1", "čl. 625 st. 1")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc, a2: every value of the domain has an outcome. -/
theorem noexc_gaps_2 : checkGaps (Noexc.schedule.at a2) Noexc.domain = .none := by decide

/-- Noexc, a3: every value of the domain has an outcome. -/
theorem noexc_gaps_3 : checkGaps (Noexc.schedule.at a3) Noexc.domain = .none := by decide

/-- Noexc, a4: every value of the domain has an outcome. -/
theorem noexc_gaps_4 : checkGaps (Noexc.schedule.at a4) Noexc.domain = .none := by decide

/-- Noexc, a5: every value of the domain has an outcome. -/
theorem noexc_gaps_5 : checkGaps (Noexc.schedule.at a5) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c625_1 : Noexc.g625_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g625_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c625_3 : Noexc.g625_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g625_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c626_1 : Noexc.g626_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g626_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A thing made under a contract for work and destroyed or damaged by chance before the handover, by who gave the material and whether the customer was in delay in receiving it. -/
structure ThingMade where
  /-- who gave the material -/
  material : MaterialFrom
  /-- the customer is in delay in receiving the thing -/
  delay : Bool
  deriving DecidableEq, Repr

/-- The measures of a `ThingMade`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading ThingMade where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.worker, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `ThingMade`. -/
def feat (s : ThingMade) : Features := ⟨s.material, s.delay⟩

/-- čl. 625 st. 1, a duty with its exceptions čl. 625 st. 3. -/
abbrev n_c625_1 : Norm ThingMade Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 625 st. 1") Text.c625_1 [(src "čl. 625 st. 3", fun f => decide (f.delay = true))]

/-- čl. 626 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c626_1 : Norm ThingMade Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 626 st. 1") Text.c626_1 []

/-- čl. 625 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c625_3 : Norm ThingMade Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 625 st. 3") Text.c625_3 []

theorem collide_c625_1_c626_1 : Collide n_c625_1 n_c626_1 ⟨.both, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 625 st. 1 only, one under čl. 626 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c625_1_c626_1 : GenuineConflictAt n_c625_1 n_c626_1 ⟨.both, false⟩ :=
  ⟨collide_c625_1_c626_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.worker, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.customer, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 625 st. 1 and čl. 625 st. 3 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c625_1_c625_3 : ∀ s, ¬ Collide n_c625_1 n_c625_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.FbihZoo625
