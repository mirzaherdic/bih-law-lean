import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihVstv23

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-vstv-23.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State law on the High Judicial and Prosecutorial Council čl. 23–32: term of the presidents of courts and of chief prosecutors and their deputies.

* act: Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine, Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24; jurisdiction `state`, rank `law`;
  version: unofficial consolidated text of the Parliamentary Assembly, January 2025.
* situation: The appointment by the Council of a president of a court, a chief prosecutor or a deputy chief prosecutor, by office. Judges and prosecutors without a term, constitutional courts, additional and lay judges are left out.
* measures: .
* feature `office` (`sudBih` (Predsjednik Suda Bosne i Hercegovine), `vrhovni` (Predsjednik vrhovnog suda), `apelacioni` (Predsjednik Apelacionog suda), `okruzni` (Predsjednik okružnog, odnosno kantonalnog suda), `osnovni` (Predsjednik osnovnog, odnosno općinskog suda), `tuzilacBih` (Glavni tužilac i zamjenici glavnog tužioca Tužilaštva Bosne i Hercegovine), `tuzilacEnt` (Glavni tužilac Republike Srpske, glavni tužilac Federacije Bosne i Hercegovine, zamjenici glavnog tužioca Republike Srpske i zamjenici glavnog tužioca Federacije Bosne i Hercegovine), `tuzilacKan` (Okružni i kantonalni glavni tužioci, kao i zamjenici glavnog tužioca), `tuzilacBrcko` (Glavni tužilac i zamjenik glavnog tužioca)): the office filled (čl. 23 st. 2: "Predsjednik Suda Bosne i Hercegovine").
* the search runs once per feature assignment (9, `assignments`), each a threshold grid.
* gap domain: every office of a president of a court, a chief prosecutor or a deputy that the Council fills under čl. 17 tač. 1 and 2 (čl. 1 st. 1: "uslovi i mandat za vršenje sudijske i tužilačke funkcije").
* reading: The end of the term by resignation, retirement or dismissal (čl. 88) and its prolongation until a successor is appointed (čl. 89) do not change the term itself.
* not modelled (unsupported): čl. 11 st. 2, "Mandat predsjednika Vijeća traje četiri (4) godine ili do isteka ili prestanka njegovog mandata iz drugih razloga": the earlier of two dates, one of them the end of another term: a computed value.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihVstv23

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine (Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- the office filled (čl. 23 st. 2: "Predsjednik Suda Bosne i Hercegovine"). -/
inductive PresidingOffice where
  /-- Predsjednik Suda Bosne i Hercegovine (čl. 23 st. 2) -/
  | sudBih
  /-- Predsjednik vrhovnog suda (čl. 25 st. 2) -/
  | vrhovni
  /-- Predsjednik Apelacionog suda (čl. 26 st. 2) -/
  | apelacioni
  /-- Predsjednik okružnog, odnosno kantonalnog suda (čl. 27 st. 2) -/
  | okruzni
  /-- Predsjednik osnovnog, odnosno općinskog suda (čl. 28 st. 2) -/
  | osnovni
  /-- Glavni tužilac i zamjenici glavnog tužioca Tužilaštva Bosne i Hercegovine (čl. 29 st. 1) -/
  | tuzilacBih
  /-- Glavni tužilac Republike Srpske, glavni tužilac Federacije Bosne i Hercegovine, zamjenici glavnog tužioca Republike Srpske i zamjenici glavnog tužioca Federacije Bosne i Hercegovine (čl. 30 st. 1) -/
  | tuzilacEnt
  /-- Okružni i kantonalni glavni tužioci, kao i zamjenici glavnog tužioca (čl. 31 st. 2) -/
  | tuzilacKan
  /-- Glavni tužilac i zamjenik glavnog tužioca (čl. 32 st. 2) -/
  | tuzilacBrcko
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the office filled (čl. 23 st. 2: "Predsjednik Suda Bosne i Hercegovine") -/
  office : PresidingOffice
  deriving DecidableEq, Repr

/-- office = sudBih -/
def a0 : Features := ⟨.sudBih⟩
/-- office = vrhovni -/
def a1 : Features := ⟨.vrhovni⟩
/-- office = apelacioni -/
def a2 : Features := ⟨.apelacioni⟩
/-- office = okruzni -/
def a3 : Features := ⟨.okruzni⟩
/-- office = osnovni -/
def a4 : Features := ⟨.osnovni⟩
/-- office = tuzilacBih -/
def a5 : Features := ⟨.tuzilacBih⟩
/-- office = tuzilacEnt -/
def a6 : Features := ⟨.tuzilacEnt⟩
/-- office = tuzilacKan -/
def a7 : Features := ⟨.tuzilacKan⟩
/-- office = tuzilacBrcko -/
def a8 : Features := ⟨.tuzilacBrcko⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the term of office. -/
inductive Outcome where
  /-- četiri (4) godine -/
  | y4
  /-- pet (5) godina -/
  | y5
  /-- šest (6) godina -/
  | y6
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 23 st. 2, its own conditions: "Predsjednik Suda Bosne i Hercegovine jedan je od sudija imenovanih u Sud Bosne i Hercegovine, koji ima dokazane rukovodne i organizacione sposobnosti bitne za rad tog suda.
Predsjednik se imenuje na mandat od šest (6) godina i može biti ponovno imenovan." -/
def c23_2 : FRule Features Outcome :=
  ⟨"čl. 23 st. 2", [⟨fun f => decide (f.office = .sudBih), .always⟩], Outcome.y6⟩
def g23_2 : FRule Features Outcome := c23_2
/-- čl. 25 st. 2, its own conditions: "Predsjednik vrhovnog suda jedan je od sudija imenovanih u vrhovni sud, koji posjeduje dokazane rukovodne i organizacione sposobnosti bitne za rad tog suda. Predsjednik se imenuje na mandat od šest (6) godina i može biti ponovo imenovan." -/
def c25_2 : FRule Features Outcome :=
  ⟨"čl. 25 st. 2", [⟨fun f => decide (f.office = .vrhovni), .always⟩], Outcome.y6⟩
def g25_2 : FRule Features Outcome := c25_2
/-- čl. 26 st. 2, its own conditions: "Predsjednik Apelacionog suda jedan je od sudija imenovanih u Apelacioni sud, koji ima dokazane rukovodne i organizacijske sposobnosti bitne za rad tog suda. Predsjednik se imenuje na mandat od šest (6) godina i može biti ponovo imenovan." -/
def c26_2 : FRule Features Outcome :=
  ⟨"čl. 26 st. 2", [⟨fun f => decide (f.office = .apelacioni), .always⟩], Outcome.y6⟩
def g26_2 : FRule Features Outcome := c26_2
/-- čl. 27 st. 2, its own conditions: "Predsjednik okružnog, odnosno kantonalnog suda jedan je od sudija imenovanih u taj sud, koji ima dokazane rukovodne i organizacione sposobnosti bitne za rad tog suda. Predsjednik se imenuje na mandat od šest (6) godina i može biti ponovo imenovan." -/
def c27_2 : FRule Features Outcome :=
  ⟨"čl. 27 st. 2", [⟨fun f => decide (f.office = .okruzni), .always⟩], Outcome.y6⟩
def g27_2 : FRule Features Outcome := c27_2
/-- čl. 28 st. 2, its own conditions: "Predsjednik osnovnog, odnosno općinskog suda jedan je od sudija imenovanih u taj sud, koji ima dokazane rukovodne i organizacione sposobnosti bitne za rad tog suda. Predsjednik se imenuje na mandat od četiri (4) godine i može biti ponovo imenovan." -/
def c28_2 : FRule Features Outcome :=
  ⟨"čl. 28 st. 2", [⟨fun f => decide (f.office = .osnovni), .always⟩], Outcome.y4⟩
def g28_2 : FRule Features Outcome := c28_2
/-- čl. 29 st. 1, its own conditions: "Glavni tužilac i zamjenici glavnog tužioca Tužilaštva Bosne i Hercegovine moraju imati najmanje osam (8) godina iskustva u radu kao sudije, tužioci, advokati ili drugo relevantno pravno iskustvo, nakon položenog pravosudnog ispita, kao i dokazane rukovodne i organizacijske sposobnosti bitne za rad tog tužilaštva. Glavni tužilac i zamjenici glavnog tužioca imenuju se na mandat od šest (6) godina" -/
def c29_1 : FRule Features Outcome :=
  ⟨"čl. 29 st. 1", [⟨fun f => decide (f.office = .tuzilacBih), .always⟩], Outcome.y6⟩
def g29_1 : FRule Features Outcome := c29_1
/-- čl. 30 st. 1, its own conditions: "Glavni tužilac Republike Srpske, glavni tužilac Federacije Bosne i Hercegovine, zamjenici glavnog tužioca Republike Srpske i zamjenici glavnog tužioca Federacije Bosne i Hercegovine moraju imati najmanje osam (8) godina iskustva u radu kao sudije, tužioci, advokati ili drugo relevantno pravno iskustvo, nakon položenog pravosudnog ispita, kao i dokazane rukovodne i organizacijske sposobnosti bitne za rad tog tužilaštva. Glavni tužilac i zamjenici glavnog tužioca imenuju se na mandat od šest (6) godina" -/
def c30_1 : FRule Features Outcome :=
  ⟨"čl. 30 st. 1", [⟨fun f => decide (f.office = .tuzilacEnt), .always⟩], Outcome.y6⟩
def g30_1 : FRule Features Outcome := c30_1
/-- čl. 31 st. 2, its own conditions: "Okružni i kantonalni glavni tužioci, kao i zamjenici glavnog tužioca moraju imati dokazane rukovodne i organizacijske sposobnosti bitne za rad ovih tužilaštava. Glavni tužilac i zamjenici glavnog tužioca imenuju se na mandat od pet (5) godina" -/
def c31_2 : FRule Features Outcome :=
  ⟨"čl. 31 st. 2", [⟨fun f => decide (f.office = .tuzilacKan), .always⟩], Outcome.y5⟩
def g31_2 : FRule Features Outcome := c31_2
/-- čl. 32 st. 2, its own conditions: "Glavni tužilac i zamjenik glavnog tužioca imenuju se na mandat od pet (5) godina" -/
def c32_2 : FRule Features Outcome :=
  ⟨"čl. 32 st. 2", [⟨fun f => decide (f.office = .tuzilacBrcko), .always⟩], Outcome.y5⟩
def g32_2 : FRule Features Outcome := c32_2

def rules : List (FRule Features Outcome) :=
  [g23_2, g25_2, g26_2, g27_2, g28_2, g29_1, g30_1, g31_2, g32_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every office of a president of a court, a chief prosecutor or a deputy that the Council fills under čl. 17 tač. 1 and 2. -/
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

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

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

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text, a6: every value of the domain has an outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .none := by decide

/-- Text, a7: every value of the domain has an outcome. -/
theorem text_gaps_7 : checkGaps (Text.schedule.at a7) Text.domain = .none := by decide

/-- Text, a8: every value of the domain has an outcome. -/
theorem text_gaps_8 : checkGaps (Text.schedule.at a8) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c23_2 : Text.g23_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g23_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c25_2 : Text.g25_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g25_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_2 : Text.g26_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_2 : Text.g27_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c28_2 : Text.g28_2.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g28_2.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_1 : Text.g29_1.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_1.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c30_1 : Text.g30_1.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g30_1.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c31_2 : Text.g31_2.Holds a7 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g31_2.cond a7) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c32_2 : Text.g32_2.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g32_2.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BihVstv23
