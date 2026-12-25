import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihZuio62

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-zuio-62.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Zakon o Upravi za indirektno oporezivanje čl. 62 st. 3: time for ending the first-instance disciplinary procedure, by the class of the breach.

* act: Zakon o Upravi za indirektno oporezivanje, Službeni glasnik BiH 89/05; jurisdiction `state`, rank `law`;
  version: the text of 89/05; no amending act found.
* situation: A first-instance disciplinary procedure started against a staff member of the Indirect Taxation Authority, by the class of the breach.
* measures: .
* feature `breach` (`minor` (lakšu povredu službene dužnosti), `serious` (težu povredu službene dužnosti)): the class of the breach of official duty (čl. 62 st. 3: "Prvostepeni postupak za lakšu povredu službene dužnosti mora se okončati najkasnije u roku od dva mjeseca od dana pokretanja postupka").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every first-instance disciplinary procedure: the law knows two classes of breach (čl. 58 st. 1 and 2) (čl. 58 st. 1: "Lakše povrede službene dužnosti utvrđuju se Pravilnikom iz člana 57. ovog zakona.").
* reading: Each limit runs from the start of the procedure, so the two are comparable; one breach belongs to one class (čl. 58 st. 1 and 2).
* not modelled (unsupported): čl. 62 st. 1, "zastarijeva u roku od 12 mjeseci od dana činjenja": runs from the breach, while st. 2 runs from learning of it: two starting days, not one measure.
* not modelled (unsupported): čl. 62 st. 5, "po isteku roka od dva mjeseca od dana konačnosti odluke": a limit for executing the measure against a fine that itself lasts up to six months (čl. 60 st. 2 tač. a): time against the length of the measure; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihZuio62

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o Upravi za indirektno oporezivanje (Službeni glasnik BiH 89/05). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 89/05", article }

/-- the class of the breach of official duty (čl. 62 st. 3: "Prvostepeni postupak za lakšu povredu službene dužnosti mora se okončati najkasnije u roku od dva mjeseca od dana pokretanja postupka"). -/
inductive BreachClass where
  /-- lakšu povredu službene dužnosti (čl. 62 st. 3) -/
  | minor
  /-- težu povredu službene dužnosti (čl. 62 st. 3) -/
  | serious
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the class of the breach of official duty (čl. 62 st. 3: "Prvostepeni postupak za lakšu povredu službene dužnosti mora se okončati najkasnije u roku od dva mjeseca od dana pokretanja postupka") -/
  breach : BreachClass
  deriving DecidableEq, Repr

/-- breach = minor -/
def a0 : Features := ⟨.minor⟩
/-- breach = serious -/
def a1 : Features := ⟨.serious⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the longest time from the start of the procedure to its end at first instance. -/
inductive Outcome where
  /-- dva mjeseca -/
  | m2
  /-- šest mjeseci -/
  | m6
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 62 st. 3 clause 1, its own conditions: "Prvostepeni postupak za lakšu povredu službene dužnosti mora se okončati najkasnije u roku od dva mjeseca od dana pokretanja postupka" -/
def c62_3_k1 : FRule Features Outcome :=
  ⟨"čl. 62 st. 3 clause 1", [⟨fun f => decide (f.breach = .minor), .always⟩], Outcome.m2⟩
def g62_3_k1 : FRule Features Outcome := c62_3_k1
/-- čl. 62 st. 3 clause 2, its own conditions: "najkasnije u roku od šest mjeseci od dana pokretanja postupka za težu povredu službene dužnosti" -/
def c62_3_k2 : FRule Features Outcome :=
  ⟨"čl. 62 st. 3 clause 2", [⟨fun f => decide (f.breach = .serious), .always⟩], Outcome.m6⟩
def g62_3_k2 : FRule Features Outcome := c62_3_k2

def rules : List (FRule Features Outcome) :=
  [g62_3_k1, g62_3_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every first-instance disciplinary procedure: the law knows two classes of breach (čl. 58 st. 1 and 2). -/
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

theorem text_reach_c62_3_k1 : Text.g62_3_k1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g62_3_k1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c62_3_k2 : Text.g62_3_k2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g62_3_k2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BihZuio62
