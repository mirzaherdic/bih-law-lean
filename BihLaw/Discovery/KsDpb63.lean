import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsDpb63

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-dpb-63.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton Sarajevo Zakon o dopunskim pravima boraca – branitelja čl. 63 st. 3: the payment for personal assistance as a share of the base, by degree of care.

* act: Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine, Službene novine Kantona Sarajevo 31/22, 8/24, 13/25; jurisdiction `canton-sarajevo`, rank `law`;
  version: 31/22 with 8/24 and 13/25 applied (not an official consolidated text).
* situation: A war military invalid with the right to the allowance for care by another person, by the degree of care.
* measures: .
* feature `degree` (`i` (I stepenom tuđe njege), `ii` (II stepenom tuđe njege), `iii` (III stepenom tuđe njege)): stepen tuđe njege (čl. 63 st. 1: "ratni vojni invalidi kojima je priznato pravo na dodatak za njegu i pomoć od drugog lica").
* the search runs once per feature assignment (3, `assignments`), each a threshold grid.
* gap domain: every war military invalid of one of the three degrees of care (čl. 63 st. 1: "ostvaruju pravo na mjesečna novčana primanja za personalnu asistenciju").
* reading: The three degrees are those of the federal law on the rights of veterans; a paraplegic (st. 1) is taken by his degree of care, since st. 3 names no other share.
* reading: Rounding to a whole number is left out: it is the same for the three degrees.
* not modelled (unsupported): čl. 63 st. 2, "uz primjenu koeficijenta za obračun": the Government's coefficient, a value computed from the budget.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsDpb63

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine (Službene novine Kantona Sarajevo 31/22, 8/24, 13/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o dopunskim pravima boraca – branitelja Bosne i Hercegovine",
    gazette := "Službene novine Kantona Sarajevo 31/22, 8/24, 13/25", article }

/-- stepen tuđe njege (čl. 63 st. 1: "ratni vojni invalidi kojima je priznato pravo na dodatak za njegu i pomoć od drugog lica"). -/
inductive CareDegree where
  /-- I stepenom tuđe njege (čl. 63 st. 3) -/
  | i
  /-- II stepenom tuđe njege (čl. 63 st. 3) -/
  | ii
  /-- III stepenom tuđe njege (čl. 63 st. 3) -/
  | iii
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- stepen tuđe njege (čl. 63 st. 1: "ratni vojni invalidi kojima je priznato pravo na dodatak za njegu i pomoć od drugog lica") -/
  degree : CareDegree
  deriving DecidableEq, Repr

/-- degree = i -/
def a0 : Features := ⟨.i⟩
/-- degree = ii -/
def a1 : Features := ⟨.ii⟩
/-- degree = iii -/
def a2 : Features := ⟨.iii⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the payment as a share of the base of st. 2. -/
inductive Outcome where
  /-- 40% od osnovice -/
  | p40
  /-- 28% od osnovice -/
  | p28
  /-- 20% od osnovice -/
  | p20
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 63 st. 3 sentence 1, its own conditions: "Za ratne vojne invalide sa I stepenom tuđe njege mjesečna novčana primanja ostvaruju se u iznosu 40% od osnovice iz stava (2) ovog člana, zaokružen na cijeli broj." -/
def c63_3_s1 : FRule Features Outcome :=
  ⟨"čl. 63 st. 3 sentence 1", [⟨fun f => decide (f.degree = .i), .always⟩], Outcome.p40⟩
def g63_3_s1 : FRule Features Outcome := c63_3_s1
/-- čl. 63 st. 3 sentence 2, its own conditions: "Za ratne vojne invalide sa II stepenom tuđe njege mjesečna novčana primanja ostvaruju se u iznosu 28% od osnovice iz stava (2) ovog člana, zaokružen na cijeli broj." -/
def c63_3_s2 : FRule Features Outcome :=
  ⟨"čl. 63 st. 3 sentence 2", [⟨fun f => decide (f.degree = .ii), .always⟩], Outcome.p28⟩
def g63_3_s2 : FRule Features Outcome := c63_3_s2
/-- čl. 63 st. 3 sentence 3, its own conditions: "Za ratne vojne invalide sa III stepenom tuđe njege mjesečna novčana primanja ostvaruju se u iznosu 20% od osnovice iz stava (2) ovog člana, zaokružen na cijeli broj." -/
def c63_3_s3 : FRule Features Outcome :=
  ⟨"čl. 63 st. 3 sentence 3", [⟨fun f => decide (f.degree = .iii), .always⟩], Outcome.p20⟩
def g63_3_s3 : FRule Features Outcome := c63_3_s3

def rules : List (FRule Features Outcome) :=
  [g63_3_s1, g63_3_s2, g63_3_s3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every war military invalid of one of the three degrees of care. -/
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

theorem text_reach_c63_3_s1 : Text.g63_3_s1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g63_3_s1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c63_3_s2 : Text.g63_3_s2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g63_3_s2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c63_3_s3 : Text.g63_3_s3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g63_3_s3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.KsDpb63
