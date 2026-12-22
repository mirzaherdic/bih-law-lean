import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhZssoo29

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-zssoo-29.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ZZH Zakon o srednjem strukovnom obrazovanju i obuci čl. 29: who concludes the contract on practical training for a pupil, by age.

* act: Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj, Narodne novine Županije Zapadnohercegovačke 2/25; jurisdiction `canton-zapadnohercegovacki`, rank `law`;
  version: as published, no amendment found (corpus meta.json).
* situation: The contract on one pupil's practical training at a business entity (čl. 29 st. 5), by the pupil's age in completed years.
* measures: godine života polaznika (godina; čl. 29 st. 5: "Ugovorima koje zaključuje ustanova za srednje strukovno obrazovanje i obuku, poslovni subjekt i polaznik stariji od 18 godina života, odnosno ustanova, poslovni subjekt i roditelj/skrbnik polaznika mlađeg od 18 godina života, uređuju se prava i obveze ustanove za srednje strukovno obrazovanje i obuku, učenika i poslovnog subjekta iz provedbe praktične nastave, vježbi i ferijalne prakse.").
* gap domain: every pupil in practical training at a business entity (čl. 29 st. 5: "Ugovorima koje zaključuje ustanova za srednje strukovno obrazovanje i obuku, poslovni subjekt i polaznik stariji od 18 godina života, odnosno ustanova, poslovni subjekt i roditelj/skrbnik polaznika mlađeg od 18 godina života, uređuju se prava i obveze ustanove za srednje strukovno obrazovanje i obuku, učenika i poslovnog subjekta iz provedbe praktične nastave, vježbi i ferijalne prakse.").
* reading: 'stariji od 18 godina' is above 18 (gt) and 'mlađi od 18 godina' below 18 (lt), as the words are; on completed years the grid therefore leaves 18 itself without a rule. Read in ordinary usage a person is 'stariji od 18 godina' from the day after the eighteenth birthday, so the point is at most the birthday itself, and an adult concludes his own contracts by the general law; the raw gap is a lead that was reread and dropped (documentation/leads/mh-862-zzh-vocational.md).
* reading: st. 5 joins two cases with ', odnosno ': each is cited as a clause of the paragraph.
* not modelled (unsupported): čl. 29 st. 6, "polaznik stariji od 18 godina života ili roditelj/skrbnik polaznika mlađeg od 18 godina života može zaključiti ugovor o obavljanju praktične nastave s više poslovnih subjekata": two cases by age joined by 'ili' in one sentence, which a citation cannot split; read by hand: the same persons as st. 5, so nothing collides.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhZssoo29

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 2/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 2/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- who concludes the contract beside the school and the business entity. -/
inductive Outcome where
  /-- polaznik -/
  | pupil
  /-- roditelj/skrbnik -/
  | parent
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "godine života polaznika", unit := "godina" }]

/-- čl. 29 st. 5 clause 1, its own conditions: "polaznik stariji od 18 godina života" -/
def c29_5_k1 : FRule Features Outcome :=
  ⟨"čl. 29 st. 5 clause 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 18 "godina"))⟩], Outcome.pupil⟩
def g29_5_k1 : FRule Features Outcome := c29_5_k1
/-- čl. 29 st. 5 clause 2, its own conditions: "roditelj/skrbnik polaznika mlađeg od 18 godina života" -/
def c29_5_k2 : FRule Features Outcome :=
  ⟨"čl. 29 st. 5 clause 2", [⟨fun _ => true, (.atom (.cmp 0 .lt 18 "godina"))⟩], Outcome.parent⟩
def g29_5_k2 : FRule Features Outcome := c29_5_k2

def rules : List (FRule Features Outcome) :=
  [g29_5_k1, g29_5_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every pupil in practical training at a business entity. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[18]] := by decide

theorem text_reach_c29_5_k1 : Text.g29_5_k1.Holds a0 (Logic.vecFun [19]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_5_k1.cond a0) = .found [[19]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_5_k2 : Text.g29_5_k2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_5_k2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.ZzhZssoo29
