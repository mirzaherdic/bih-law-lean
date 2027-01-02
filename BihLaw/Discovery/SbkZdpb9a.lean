import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.SbkZdpb9a

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/sbk-zdpb-9a.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

SBK veterans law čl. 9a: amount for personal assistance, by the ground and degree of the care supplement.

* act: Zakon o dopunskim pravima branilaca, Službene novine Srednjobosanskog kantona 7/16 (prečišćeni tekst of 9/14, 12/14 and 4/16), 6/26; jurisdiction `canton-srednjobosanski`, rank `law`;
  version: 7/16 (consolidated) with 6/26 applied, as read in corpus/.
* situation: A veteran with a care supplement, by who recognised it and in which degree.
* measures: .
* feature `njega` (`prvi` (ratne vojne invalide sa I stepenom tuđe njege), `drugi` (ratne vojne invalide sa II stepenom tuđe njege), `treci` (ratne vojne invalide sa III stepenom tuđe njege), `centar` (rješenjem centara za socijalni rad)): osnov i stepen dodatka za njegu (čl. 9a st. 1: "Ratni vojni invalidi kojima je priznato pravo na dodatak za njegu i pomoć od drugog lica").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every veteran with one of the four care supplements named in čl. 9a (čl. 9a st. 1: "Ratni vojni invalidi kojima je priznato pravo na dodatak za njegu i pomoć od drugog lica").
* reading: The number is the outcome, not a threshold. One recipient has one care supplement: the federal law on veterans čl. 33 makes an invalid who meets two laws choose one.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.SbkZdpb9a

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o dopunskim pravima branilaca (Službene novine Srednjobosanskog kantona 7/16 (prečišćeni tekst of 9/14, 12/14 and 4/16), 6/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o dopunskim pravima branilaca",
    gazette := "Službene novine Srednjobosanskog kantona 7/16 (prečišćeni tekst of 9/14, 12/14 and 4/16), 6/26", article }

/-- osnov i stepen dodatka za njegu (čl. 9a st. 1: "Ratni vojni invalidi kojima je priznato pravo na dodatak za njegu i pomoć od drugog lica"). -/
inductive CareGround where
  /-- ratne vojne invalide sa I stepenom tuđe njege (čl. 9a st. 1 tač. a) -/
  | prvi
  /-- ratne vojne invalide sa II stepenom tuđe njege (čl. 9a st. 1 tač. b) -/
  | drugi
  /-- ratne vojne invalide sa III stepenom tuđe njege (čl. 9a st. 1 tač. c) -/
  | treci
  /-- rješenjem centara za socijalni rad (čl. 9a st. 2) -/
  | centar
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- osnov i stepen dodatka za njegu (čl. 9a st. 1: "Ratni vojni invalidi kojima je priznato pravo na dodatak za njegu i pomoć od drugog lica") -/
  njega : CareGround
  deriving DecidableEq, Repr

/-- njega = prvi -/
def a0 : Features := ⟨.prvi⟩
/-- njega = drugi -/
def a1 : Features := ⟨.drugi⟩
/-- njega = treci -/
def a2 : Features := ⟨.treci⟩
/-- njega = centar -/
def a3 : Features := ⟨.centar⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the share of the base of čl. 9b. -/
inductive Outcome where
  /-- 40 % -/
  | p40
  /-- 28 % -/
  | p28
  /-- 20 % -/
  | p20
  /-- 10% -/
  | p10
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 9a st. 1 tač. a, its own conditions: "Mjesečna novčana primanja za personalnu asistenciju za ratne vojne invalide sa I stepenom tuđe njege ostvaruju se u iznosu 40 % od osnovice" -/
def c9a_1_a : FRule Features Outcome :=
  ⟨"čl. 9a st. 1 tač. a", [⟨fun f => decide (f.njega = .prvi), .always⟩], Outcome.p40⟩
def g9a_1_a : FRule Features Outcome := c9a_1_a
/-- čl. 9a st. 1 tač. b, its own conditions: "Mjesečna novčana primanja za personalnu asistenciju za ratne vojne invalide sa II stepenom tuđe njege ostvaruju se u iznosu 28 % od osnovice" -/
def c9a_1_b : FRule Features Outcome :=
  ⟨"čl. 9a st. 1 tač. b", [⟨fun f => decide (f.njega = .drugi), .always⟩], Outcome.p28⟩
def g9a_1_b : FRule Features Outcome := c9a_1_b
/-- čl. 9a st. 1 tač. c, its own conditions: "Mjesečna novčana primanja za personalnu asistenciju za ratne vojne invalide sa III stepenom tuđe njege ostvaruju se u iznosu 20 % od osnovice" -/
def c9a_1_c : FRule Features Outcome :=
  ⟨"čl. 9a st. 1 tač. c", [⟨fun f => decide (f.njega = .treci), .always⟩], Outcome.p20⟩
def g9a_1_c : FRule Features Outcome := c9a_1_c
/-- čl. 9a st. 2, its own conditions: "Branioci kojima je rješenjem centara za socijalni rad priznato pravo na dodatak za njegu i pomoć od drugog lica I stepena ostvaruju pravo na mjesečna novčana primanja za personalnu asistenciju u cilju njihovog uključivanja u normalne životne aktivnosti i vraćanje narušenog dostojanstva u iznosu 10% od osnovice" -/
def c9a_2 : FRule Features Outcome :=
  ⟨"čl. 9a st. 2", [⟨fun f => decide (f.njega = .centar), .always⟩], Outcome.p10⟩
def g9a_2 : FRule Features Outcome := c9a_2

def rules : List (FRule Features Outcome) :=
  [g9a_1_a, g9a_1_b, g9a_1_c, g9a_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every veteran with one of the four care supplements named in čl. 9a. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c9a_1_a : Text.g9a_1_a.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9a_1_a.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c9a_1_b : Text.g9a_1_b.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9a_1_b.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c9a_1_c : Text.g9a_1_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9a_1_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c9a_2 : Text.g9a_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9a_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.SbkZdpb9a
