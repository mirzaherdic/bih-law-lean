import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihZus19

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-zus-19.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State law on administrative disputes čl. 19 st. 2, 4 and 5: time limit for the action, by the act challenged.

* act: Zakon o upravnim sporovima Bosne i Hercegovine, Službeni glasnik BiH 19/02, 88/07, 83/08, 74/10; jurisdiction `state`, rank `law`;
  version: consolidated by the project (MH-1778).
* situation: An action against a final administrative act, by the kind of act challenged.
* measures: .
* feature `act` (`alien` (stavljanju stranca pod nadzor), `asylumRefused` (odbijanja zahtjeva za međunarodnom zaštitom kao neosnovanog), `asylumOther` (predmetima povodom zahtjeva za međunarodnom zaštitom), `other` (konačni upravni akt)): pobijani akt (čl. 19 st. 2: "Tužba se podnosi u roku od 60 dana od dana kada je podnosilac tužbe obaviješten, odnosno kada je primio pobijani konačni upravni akt ili rješenje").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every action against a final administrative act of čl. 8 (čl. 19 st. 1: "Upravni spor pokreće se tužbom.").
* exception read: čl. 19 st. 2 does not apply where act = alien (čl. 19 st. 4: "Izuzetno od stava 1. ovog člana, tužba protiv rješenja o stavljanju stranca pod nadzor"): st. 4 and 5 open with 'Izuzetno od stava 1.', a wrong number for st. 2, the only paragraph with a time limit; each sets its own limit for its acts and is the exception
* exception read: čl. 19 st. 2 does not apply where act = asylumOther (čl. 19 st. 5: "Izuzetno od stava 1. ovog člana, tužba protiv rješenja ili zaključka u predmetima povodom zahtjeva za međunarodnom zaštitom"): st. 4 and 5 open with 'Izuzetno od stava 1.', a wrong number for st. 2, the only paragraph with a time limit; each sets its own limit for its acts and is the exception
* exception read: čl. 19 st. 2 does not apply where act = asylumRefused (čl. 19 st. 5: "u slučaju odbijanja zahtjeva za međunarodnom zaštitom kao neosnovanog u roku od osam dana"): st. 4 and 5 open with 'Izuzetno od stava 1.', a wrong number for st. 2, the only paragraph with a time limit; each sets its own limit for its acts and is the exception
* reading: One action has one time limit, so the values exclude each other.
* reading: A refusal of international protection as unfounded is taken out of the 15 days by the words 'a u slučaju odbijanja'; 'asylumOther' is every other act on such a request.
* not modelled (unsupported): čl. 21 st. 1, "stranka može pokrenuti upravni spor kao da joj je žalba odbijena": silence of the institution: no act and no time limit for the action; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihZus19

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o upravnim sporovima Bosne i Hercegovine (Službeni glasnik BiH 19/02, 88/07, 83/08, 74/10). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnim sporovima Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 19/02, 88/07, 83/08, 74/10", article }

/-- pobijani akt (čl. 19 st. 2: "Tužba se podnosi u roku od 60 dana od dana kada je podnosilac tužbe obaviješten, odnosno kada je primio pobijani konačni upravni akt ili rješenje"). -/
inductive Challenged where
  /-- stavljanju stranca pod nadzor (čl. 19 st. 4) -/
  | alien
  /-- odbijanja zahtjeva za međunarodnom zaštitom kao neosnovanog (čl. 19 st. 5) -/
  | asylumRefused
  /-- predmetima povodom zahtjeva za međunarodnom zaštitom (čl. 19 st. 5) -/
  | asylumOther
  /-- konačni upravni akt (čl. 19 st. 2) -/
  | other
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- pobijani akt (čl. 19 st. 2: "Tužba se podnosi u roku od 60 dana od dana kada je podnosilac tužbe obaviješten, odnosno kada je primio pobijani konačni upravni akt ili rješenje") -/
  act : Challenged
  deriving DecidableEq, Repr

/-- act = alien -/
def a0 : Features := ⟨.alien⟩
/-- act = asylumRefused -/
def a1 : Features := ⟨.asylumRefused⟩
/-- act = asylumOther -/
def a2 : Features := ⟨.asylumOther⟩
/-- act = other -/
def a3 : Features := ⟨.other⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the time limit for the action. -/
inductive Outcome where
  /-- 60 dana -/
  | d60
  /-- 24 sata -/
  | h24
  /-- 15 dana -/
  | d15
  /-- osam dana -/
  | d8
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 19 st. 2, its own conditions: "Tužba se podnosi u roku od 60 dana od dana kada je podnosilac tužbe obaviješten, odnosno kada je primio pobijani konačni upravni akt ili rješenje" -/
def c19_2 : FRule Features Outcome :=
  ⟨"čl. 19 st. 2", [⟨fun _ => true, .always⟩], Outcome.d60⟩
/-- čl. 19 st. 2 as the grid takes it, minus its exceptions (čl. 19 st. 4: "Izuzetno od stava 1. ovog člana, tužba protiv rješenja o stavljanju stranca pod nadzor"; čl. 19 st. 5: "Izuzetno od stava 1. ovog člana, tužba protiv rješenja ili zaključka u predmetima povodom zahtjeva za međunarodnom zaštitom"; čl. 19 st. 5: "u slučaju odbijanja zahtjeva za međunarodnom zaštitom kao neosnovanog u roku od osam dana"). -/
def g19_2 : FRule Features Outcome := c19_2.minus [(fun f => decide (f.act = .alien)), (fun f => decide (f.act = .asylumOther)), (fun f => decide (f.act = .asylumRefused))]
/-- čl. 19 st. 4, its own conditions: "Izuzetno od stava 1. ovog člana, tužba protiv rješenja o stavljanju stranca pod nadzor podnosi se u roku od 24 sata od uručenja" -/
def c19_4 : FRule Features Outcome :=
  ⟨"čl. 19 st. 4", [⟨fun f => decide (f.act = .alien), .always⟩], Outcome.h24⟩
def g19_4 : FRule Features Outcome := c19_4
/-- čl. 19 st. 5 clause 1, its own conditions: "Izuzetno od stava 1. ovog člana, tužba protiv rješenja ili zaključka u predmetima povodom zahtjeva za međunarodnom zaštitom, uključujući i ograničenje kretanja podnosioca zahtjeva i predmetima koji se odnose na prestanak važenja međunarodne zaštite podnosi se u roku od 15 dana od dana dostave pobijanog konačnog upravnog akta" -/
def c19_5_k1 : FRule Features Outcome :=
  ⟨"čl. 19 st. 5 clause 1", [⟨fun f => decide (f.act = .asylumOther), .always⟩], Outcome.d15⟩
def g19_5_k1 : FRule Features Outcome := c19_5_k1
/-- čl. 19 st. 5 clause 2, its own conditions: "u slučaju odbijanja zahtjeva za međunarodnom zaštitom kao neosnovanog u roku od osam dana od dana dostave rješenja" -/
def c19_5_k2 : FRule Features Outcome :=
  ⟨"čl. 19 st. 5 clause 2", [⟨fun f => decide (f.act = .asylumRefused), .always⟩], Outcome.d8⟩
def g19_5_k2 : FRule Features Outcome := c19_5_k2

def rules : List (FRule Features Outcome) :=
  [g19_2, g19_4, g19_5_k1, g19_5_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every action against a final administrative act of čl. 8. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 19 st. 2, its own conditions: "Tužba se podnosi u roku od 60 dana od dana kada je podnosilac tužbe obaviješten, odnosno kada je primio pobijani konačni upravni akt ili rješenje" -/
def c19_2 : FRule Features Outcome :=
  ⟨"čl. 19 st. 2", [⟨fun _ => true, .always⟩], Outcome.d60⟩
def g19_2 : FRule Features Outcome := c19_2
/-- čl. 19 st. 4, its own conditions: "Izuzetno od stava 1. ovog člana, tužba protiv rješenja o stavljanju stranca pod nadzor podnosi se u roku od 24 sata od uručenja" -/
def c19_4 : FRule Features Outcome :=
  ⟨"čl. 19 st. 4", [⟨fun f => decide (f.act = .alien), .always⟩], Outcome.h24⟩
def g19_4 : FRule Features Outcome := c19_4
/-- čl. 19 st. 5 clause 1, its own conditions: "Izuzetno od stava 1. ovog člana, tužba protiv rješenja ili zaključka u predmetima povodom zahtjeva za međunarodnom zaštitom, uključujući i ograničenje kretanja podnosioca zahtjeva i predmetima koji se odnose na prestanak važenja međunarodne zaštite podnosi se u roku od 15 dana od dana dostave pobijanog konačnog upravnog akta" -/
def c19_5_k1 : FRule Features Outcome :=
  ⟨"čl. 19 st. 5 clause 1", [⟨fun f => decide (f.act = .asylumOther), .always⟩], Outcome.d15⟩
def g19_5_k1 : FRule Features Outcome := c19_5_k1
/-- čl. 19 st. 5 clause 2, its own conditions: "u slučaju odbijanja zahtjeva za međunarodnom zaštitom kao neosnovanog u roku od osam dana od dana dostave rješenja" -/
def c19_5_k2 : FRule Features Outcome :=
  ⟨"čl. 19 st. 5 clause 2", [⟨fun f => decide (f.act = .asylumRefused), .always⟩], Outcome.d8⟩
def g19_5_k2 : FRule Features Outcome := c19_5_k2

def rules : List (FRule Features Outcome) :=
  [g19_2, g19_4, g19_5_k1, g19_5_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every action against a final administrative act of čl. 8. -/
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

theorem text_reach_c19_2 : Text.g19_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c19_4 : Text.g19_4.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_4.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c19_5_k1 : Text.g19_5_k1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_5_k1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c19_5_k2 : Text.g19_5_k2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_5_k2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) =
    .found [([], "čl. 19 st. 2", "čl. 19 st. 4"),
      ([], "čl. 19 st. 4", "čl. 19 st. 2")] := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 19 st. 2", "čl. 19 st. 5 clause 2"),
      ([], "čl. 19 st. 5 clause 2", "čl. 19 st. 2")] := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 19 st. 2", "čl. 19 st. 5 clause 1"),
      ([], "čl. 19 st. 5 clause 1", "čl. 19 st. 2")] := by decide

/-- Noexc, a3: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) = .none := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc, a2: every value of the domain has an outcome. -/
theorem noexc_gaps_2 : checkGaps (Noexc.schedule.at a2) Noexc.domain = .none := by decide

/-- Noexc, a3: every value of the domain has an outcome. -/
theorem noexc_gaps_3 : checkGaps (Noexc.schedule.at a3) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c19_2 : Noexc.g19_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g19_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c19_4 : Noexc.g19_4.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g19_4.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c19_5_k1 : Noexc.g19_5_k1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g19_5_k1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c19_5_k2 : Noexc.g19_5_k2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g19_5_k2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An action against a final administrative act, by the kind of act challenged. -/
structure Action where
  /-- pobijani akt -/
  act : Challenged
  deriving DecidableEq, Repr

/-- The measures of a `Action`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Action where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.alien⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Action`. -/
def feat (s : Action) : Features := ⟨s.act⟩

/-- čl. 19 st. 2, a duty with its exceptions čl. 19 st. 4, čl. 19 st. 5, čl. 19 st. 5. -/
abbrev n_c19_2 : Norm Action Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 19 st. 2") Text.c19_2 [(src "čl. 19 st. 4", fun f => decide (f.act = .alien)), (src "čl. 19 st. 5", fun f => decide (f.act = .asylumOther)), (src "čl. 19 st. 5", fun f => decide (f.act = .asylumRefused))]

/-- čl. 19 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c19_4 : Norm Action Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 19 st. 4") Text.c19_4 []

/-- čl. 19 st. 5 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c19_5_k2 : Norm Action Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 19 st. 5 clause 2") Text.c19_5_k2 []

/-- čl. 19 st. 5 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c19_5_k1 : Norm Action Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 19 st. 5 clause 1") Text.c19_5_k1 []

/-- Without the exceptions čl. 19 st. 2 and čl. 19 st. 4 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c19_2_c19_4 : ∀ s, ¬ Collide n_c19_2 n_c19_4 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 19 st. 2 and čl. 19 st. 5 clause 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c19_2_c19_5_k2 : ∀ s, ¬ Collide n_c19_2 n_c19_5_k2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 19 st. 2 and čl. 19 st. 5 clause 1 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c19_2_c19_5_k1 : ∀ s, ¬ Collide n_c19_2 n_c19_5_k1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.BihZus19
