import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskZoo167

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-zoo-167.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

USK Zakon o osnovnom odgoju i obrazovanju čl. 167 st. 3–4: a school secretary with a IV-level qualification found in the post, by the years of experience on the day the law entered into force.

* act: Zakon o osnovnom odgoju i obrazovanju, Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26; jurisdiction `canton-unsko-sanski`, rank `law`;
  version: the corpus text of 19/23 with 20/24 and 5/26 applied (not an official consolidated text; čl. 167 as published in 19/23).
* situation: A person found in the post of school secretary with a completed IV-level qualification on the day the law entered into force (čl. 167 st. 3–4), by the whole years of work experience 'na ovim poslovima' on that day.
* measures: godine radnog iskustva na ovim poslovima na dan stupanja na snagu ovog Zakona (godina; čl. 167 st. 3: "koja na dan stupanja na snagu ovog Zakona imaju najmanje 30 godina radnog iskustva na ovim poslovima").
* gap domain: every person found in the post of school secretary with a IV-level qualification, whatever the years of experience (st. 3 and st. 4 name the same persons) (čl. 167 st. 4: "Lica zatečena na poslovima sekretara škole sa završenim IV stepenom propisane stručne spreme").
* reading: One measure, whole years of experience 'na ovim poslovima' on the day the law entered into force, as both paragraphs count it; 'najmanje 30 godina' (st. 3) is at least 30, 'nemaju 30 godina' (st. 4) is fewer than 30.
* reading: Two different outcomes for one incumbent is a clash (Outcomes.exact): keeping the post without the prescribed qualification (st. 3) and the duty to acquire it within five years (st. 4) answer the same question for the same persons.
* reading: St. 2 (secretaries with a VI or VII level and at least 20 years on legal or economic work need not take the professional exam) names other persons and another question; it is in `outside`.
* not modelled (unsupported): čl. 167 st. 2, "koja na dan stupanja na snagu ovog Zakona imaju najmanje 20 godina radnog iskustva na pravnim ili ekonomskim poslovima, nisu obavezna polagati stručni ispit": other persons (a VI or VII level) and another question (the professional exam), on experience of another kind: nothing in čl. 167 answers it differently.
* not modelled (unsupported): čl. 167 st. 4, "dužna su u roku od 5 godina steći propisanu stručnu spremu": the five-year period itself: a time limit counted from the entry into force, another measure (read by the impossible_duty and temporal techniques).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskZoo167

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o osnovnom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- what the paragraph says of the incumbent secretary. -/
inductive Outcome where
  /-- mogu ostati na ovim poslovima -/
  | ostati
  /-- dužna su u roku od 5 godina steći propisanu stručnu spremu -/
  | steci
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "godine radnog iskustva na ovim poslovima na dan stupanja na snagu ovog Zakona", unit := "godina" }]

/-- čl. 167 st. 3, its own conditions: "Lica zatečena na poslovima sekretara škole sa završenim IV stepenom propisane stručne spreme, koja na dan stupanja na snagu ovog Zakona imaju najmanje 30 godina radnog iskustva na ovim poslovima, mogu ostati na ovim poslovima." -/
def c167_3 : FRule Features Outcome :=
  ⟨"čl. 167 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .ge 30 "godina"))⟩], Outcome.ostati⟩
def g167_3 : FRule Features Outcome := c167_3
/-- čl. 167 st. 4, its own conditions: "Lica zatečena na poslovima sekretara škole sa završenim IV stepenom propisane stručne spreme, koja na dan stupanja na snagu ovog Zakona nemaju 30 godina radnog iskustva na ovim poslovima dužna su u roku od 5 godina steći propisanu stručnu spremu." -/
def c167_4 : FRule Features Outcome :=
  ⟨"čl. 167 st. 4", [⟨fun _ => true, (.atom (.cmp 0 .lt 30 "godina"))⟩], Outcome.steci⟩
def g167_4 : FRule Features Outcome := c167_4

def rules : List (FRule Features Outcome) :=
  [g167_3, g167_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every person found in the post of school secretary with a IV-level qualification, whatever the years of experience (st. 3 and st. 4 name the same persons). -/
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

theorem text_reach_c167_3 : Text.g167_3.Holds a0 (Logic.vecFun [30]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g167_3.cond a0) = .found [[30]] by decide)
    (List.Mem.head _)

theorem text_reach_c167_4 : Text.g167_4.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g167_4.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.UskZoo167
