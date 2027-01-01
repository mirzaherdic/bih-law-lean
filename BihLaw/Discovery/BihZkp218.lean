import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihZkp218

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-zkp-218.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

state ZKP čl. 218 st. 1 and 3: when the official tells the prosecutor of an offence, by the prescribed prison sentence.

* act: Zakon o krivičnom postupku Bosne i Hercegovine, Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18; jurisdiction `state`, rank `law`;
  version: 3/03 with the amendments to 65/18 (unofficial consolidated text).
* situation: An offence punishable by imprisonment of which an authorised official has learned, by the longest prescribed prison sentence in years.
* measures: prescribed prison sentence, upper end (godina; čl. 218 st. 3: "Ako postoje osnovi sumnje da je izvršeno krivično djelo za koje je zakonom propisana kazna zatvora do pet godina, ovlaštena službena osoba je dužna obavijestiti Tužitelja o svim raspoloživim informacijama, radnjama i mjerama koje je preduzela najkasnije sedam dana").
* gap domain: every offence punishable by imprisonment (čl. 218 st. 3: "Ako postoje osnovi sumnje da je izvršeno krivično djelo za koje je zakonom propisana kazna zatvora do pet godina, ovlaštena službena osoba je dužna obavijestiti Tužitelja o svim raspoloživim informacijama, radnjama i mjerama koje je preduzela najkasnije sedam dana").
* reading: The prescribed sentence is measured by its upper end, as in the schedules on the longest detention.
* reading: An offence punishable only by a fine is outside the domain: neither paragraph names it, and the general duty of officials to report stands in another article.
* reading: Sentences are counted in whole years; a limit of some years and months behaves like the next whole year above the threshold.
* not modelled (unsupported): čl. 218 st. 2, "Ako postoje osnovi sumnje da je izvršeno krivično djelo iz stava 1. ovog člana, ovlaštena": danger in delay is an open term, and the paragraph adds a duty to act to that of st. 1; it sets no other time.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihZkp218

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o krivičnom postupku Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o krivičnom postupku Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the time the official has to inform the prosecutor. -/
inductive Outcome where
  /-- odmah obavijestiti -/
  | atOnce
  /-- najkasnije sedam dana -/
  | sevenDays
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "prescribed prison sentence, upper end", unit := "godina" }]

/-- čl. 218 st. 1, its own conditions: "Ako postoje osnovi sumnje da je izvršeno krivično djelo s propisanom kaznom zatvora preko pet godina, ovlaštena službena osoba je dužna odmah obavijestiti Tužitelja" -/
def c218_1 : FRule Features Outcome :=
  ⟨"čl. 218 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 5 "godina"))⟩], Outcome.atOnce⟩
def g218_1 : FRule Features Outcome := c218_1
/-- čl. 218 st. 3, its own conditions: "Ako postoje osnovi sumnje da je izvršeno krivično djelo za koje je zakonom propisana kazna zatvora do pet godina, ovlaštena službena osoba je dužna obavijestiti Tužitelja o svim raspoloživim informacijama, radnjama i mjerama koje je preduzela najkasnije sedam dana" -/
def c218_3 : FRule Features Outcome :=
  ⟨"čl. 218 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .le 5 "godina"))⟩], Outcome.sevenDays⟩
def g218_3 : FRule Features Outcome := c218_3

def rules : List (FRule Features Outcome) :=
  [g218_1, g218_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every offence punishable by imprisonment. -/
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

theorem text_reach_c218_1 : Text.g218_1.Holds a0 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g218_1.cond a0) = .found [[6]] by decide)
    (List.Mem.head _)

theorem text_reach_c218_3 : Text.g218_3.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g218_3.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BihZkp218
