import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsZozo73

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-zozo-73.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Zakon o obaveznom zdravstvenom osiguranju čl. 73 st. 1 tač. 1–2: the longest leave to nurse a sick child, by the child's age.

* act: Zakon o obaveznom zdravstvenom osiguranju, Službeni glasnik Republike Srpske 93/22, 132/22, 67/26; jurisdiction `rs`, rank `law`;
  version: the corpus text of 93/22 with 132/22 and 67/26 applied (not an official consolidated text; čl. 73 as 67/26 čl. 32 replaced it).
* situation: A sick child of an insured person whose need of nursing is established, by the child's age in years; the children of tač. 3 (a need of nursing established by a tertiary-level institution for a severe condition) are left out of every rule alike.
* measures: uzrast djeteta (godina; čl. 73 st. 1 tač. 1: "za svako dijete mlađe od 15 godina").
* gap domain: every child: st. 1 sets the prescribed duration of the leave 'za svako dijete', by age, so each child's leave has a duration (čl. 73 st. 1: "odsustvo sa rada se osiguraniku može odobriti neprekidno ili po potrebi sa prekidima u toku kalendarske godine u propisanom trajanju, i to:").
* reading: Measure: the child's age in whole years, as both items count it ('15 godina'). 'mlađe od 15 godina' is below 15 and 'starije od 15 godina' above 15, as the words say ('mlađi od' lt, 'stariji od' gt, MH-525); the same paragraph writes 'do navršenih 18 godina' (tač. 3) where it means an inclusive bound. Counted in days the hole is the 15th birthday; counted in completed years it is the child's sixteenth year of life. Either way it is the single value of exactly 15 years that both items leave out.
* reading: The outcome is the prescribed duration of one leave for one child: tač. 1 and 2 answer the same question and only one applies. The search here is for a gap; an overlap is impossible by the endpoints.
* reading: Tač. 3 (a child up to 18 whose need of nursing a tertiary institution established, up to four months) is a special case for other children and is left out of the situation; tač. 4 names spouses and parents, not children.
* not modelled (unsupported): čl. 73 st. 1 tač. 3, "za svako dijete do navršenih 18 godina kod kojeg je zdravstvena ustanova tercijarnog nivoa zdravstvene zaštite u Republici utvrdila potrebu njege": another category of child (a severe condition established by a tertiary institution), left out of the situation; the words 'do navršenih 18' put 'navršenih' before the count, which the evidence check does not take.
* not modelled (unsupported): čl. 73 st. 1 tač. 4, "za bračnog ili vanbračnog supružnika ili roditelja – najduže do sedam dana ukupno": another person nursed (a spouse or parent): another situation.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsZozo73

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o obaveznom zdravstvenom osiguranju (Službeni glasnik Republike Srpske 93/22, 132/22, 67/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the longest leave from work that may be approved in a calendar year to nurse the child. -/
inductive Outcome where
  /-- najduže do 30 dana -/
  | d30
  /-- najduže do 14 dana -/
  | d14
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "uzrast djeteta", unit := "godina" }]

/-- čl. 73 st. 1 tač. 1, its own conditions: "1) za svako dijete mlađe od 15 godina – najduže do 30 dana," -/
def c73_1_1 : FRule Features Outcome :=
  ⟨"čl. 73 st. 1 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .lt 15 "godina"))⟩], Outcome.d30⟩
def g73_1_1 : FRule Features Outcome := c73_1_1
/-- čl. 73 st. 1 tač. 2, its own conditions: "2) za svako dijete starije od 15 godina – najduže do 14 dana," -/
def c73_1_2 : FRule Features Outcome :=
  ⟨"čl. 73 st. 1 tač. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 15 "godina"))⟩], Outcome.d14⟩
def g73_1_2 : FRule Features Outcome := c73_1_2

def rules : List (FRule Features Outcome) :=
  [g73_1_1, g73_1_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every child: st. 1 sets the prescribed duration of the leave 'za svako dijete', by age, so each child's leave has a duration. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[15]] := by decide

theorem text_reach_c73_1_1 : Text.g73_1_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g73_1_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c73_1_2 : Text.g73_1_2.Holds a0 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g73_1_2.cond a0) = .found [[16]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsZozo73
