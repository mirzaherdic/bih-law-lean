import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPjs6

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-pjs-6.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH rulebook on applications for entry in the unified system čl. 6 st. 2, 11, 12, 13a: the day from which the seven days to register run.

* act: Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa, Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26; jurisdiction `fbih`, rank `bylaw`;
  version: 73/09 with the amendments to 86/26.
* situation: The application for a person entitled by a decision, by the article of the payer čl. 6 st. 2 names (10: voluntary; 11: pensioner; 12: unemployed person, pension insurance; 13a: parent-carer).
* measures: .
* feature `payer` (`voluntary` (10.), `pension` (11.), `unemployed` (12.), `carer` (13a.)): obveznik iz člana (čl. 6 st. 2: "Obveznik uplate doprinosa iz čl. 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, podnosi prijavu za upis u Jedinstveni sistem u nadležnoj ispostavi Porezne uprave u roku od sedam dana od dana koji je određen rješenjem o utvrđivanju prava na osiguranje.").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the question is which start applies, not whether one does; the payers with no limit of their own (čl. 10, 13) have that of čl. 6 st. 2.
* reading: The start days are compared as rules: they can fall on one day in a given case (a decision dispatched on the day it sets), but nothing makes them do so.
* reading: čl. 12 st. 3 (health insurance of an unemployed person, from registration with the employment service) and čl. 14 (from the day the ground arises) are left out: there a decision that sets a day is not presupposed; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPjs6

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa (Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa",
    gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26", article }

/-- obveznik iz člana (čl. 6 st. 2: "Obveznik uplate doprinosa iz čl. 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, podnosi prijavu za upis u Jedinstveni sistem u nadležnoj ispostavi Porezne uprave u roku od sedam dana od dana koji je određen rješenjem o utvrđivanju prava na osiguranje."). -/
inductive Payer where
  /-- 10. (čl. 6 st. 2) -/
  | voluntary
  /-- 11. (čl. 6 st. 2) -/
  | pension
  /-- 12. (čl. 6 st. 2) -/
  | unemployed
  /-- 13a. (čl. 6 st. 2) -/
  | carer
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- obveznik iz člana (čl. 6 st. 2: "Obveznik uplate doprinosa iz čl. 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, podnosi prijavu za upis u Jedinstveni sistem u nadležnoj ispostavi Porezne uprave u roku od sedam dana od dana koji je određen rješenjem o utvrđivanju prava na osiguranje.") -/
  payer : Payer
  deriving DecidableEq, Repr

/-- payer = voluntary -/
def a0 : Features := ⟨.voluntary⟩
/-- payer = pension -/
def a1 : Features := ⟨.pension⟩
/-- payer = unemployed -/
def a2 : Features := ⟨.unemployed⟩
/-- payer = carer -/
def a3 : Features := ⟨.carer⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the day from which the seven days run. -/
inductive Outcome where
  /-- od dana koji je određen rješenjem -/
  | daySet
  /-- od dana otpreme rješenja -/
  | dispatch
  /-- od dana pravosnažnosti rješenja -/
  | finality
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 6 st. 2, its own conditions: "Obveznik uplate doprinosa iz čl. 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, podnosi prijavu za upis u Jedinstveni sistem u nadležnoj ispostavi Porezne uprave u roku od sedam dana od dana koji je određen rješenjem o utvrđivanju prava na osiguranje." | "Obveznik uplate doprinosa iz čl. 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, podnosi prijavu za upis u Jedinstveni sistem u nadležnoj ispostavi Porezne uprave u roku od sedam dana od dana koji je određen rješenjem o utvrđivanju prava na osiguranje." | "Obveznik uplate doprinosa iz čl. 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, podnosi prijavu za upis u Jedinstveni sistem u nadležnoj ispostavi Porezne uprave u roku od sedam dana od dana koji je određen rješenjem o utvrđivanju prava na osiguranje." | "Obveznik uplate doprinosa iz čl. 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, podnosi prijavu za upis u Jedinstveni sistem u nadležnoj ispostavi Porezne uprave u roku od sedam dana od dana koji je određen rješenjem o utvrđivanju prava na osiguranje." -/
def c6_2 : FRule Features Outcome :=
  ⟨"čl. 6 st. 2", [⟨fun f => decide (f.payer = .voluntary), .always⟩, ⟨fun f => decide (f.payer = .pension), .always⟩, ⟨fun f => decide (f.payer = .unemployed), .always⟩, ⟨fun f => decide (f.payer = .carer), .always⟩], Outcome.daySet⟩
def g6_2 : FRule Features Outcome := c6_2
/-- čl. 11 st. 2, its own conditions: "Prijava za zdravstveno osiguranje dostavlja se elektronskim putem u Bazu podataka Jedinstvenog sistema u roku od sedam dana od dana otpreme rješenja o priznavanju prava na penziju, odnosno priznavanja prava na isplatu penzije." -/
def c11_2 : FRule Features Outcome :=
  ⟨"čl. 11 st. 2", [⟨fun f => decide (f.payer = .pension), .always⟩], Outcome.dispatch⟩
def g11_2 : FRule Features Outcome := c11_2
/-- čl. 12 st. 2, its own conditions: "Prijava za nezaposleno lice za koje je nadležna služba za zapošljavanje obveznik uplate doprinosa za penzijsko i invalidsko osiguranje, podnosi se u roku od sedam dana od dana pravosnažnosti rješenja o utvrđivanju prava." -/
def c12_2 : FRule Features Outcome :=
  ⟨"čl. 12 st. 2", [⟨fun f => decide (f.payer = .unemployed), .always⟩], Outcome.finality⟩
def g12_2 : FRule Features Outcome := c12_2
/-- čl. 13a st. 2, its own conditions: "Prijava osiguranja, za lice iz stava 1. ovog člana, podnosi se u roku od sedam dana od dana pravosnažnosti rješenja o utvrđivanju prava." -/
def c13a_2 : FRule Features Outcome :=
  ⟨"čl. 13a st. 2", [⟨fun f => decide (f.payer = .carer), .always⟩], Outcome.finality⟩
def g13a_2 : FRule Features Outcome := c13a_2

def rules : List (FRule Features Outcome) :=
  [g6_2, g11_2, g12_2, g13a_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 6 st. 2", "čl. 11 st. 2"),
      ([], "čl. 11 st. 2", "čl. 6 st. 2")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 6 st. 2", "čl. 12 st. 2"),
      ([], "čl. 12 st. 2", "čl. 6 st. 2")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 6 st. 2", "čl. 13a st. 2"),
      ([], "čl. 13a st. 2", "čl. 6 st. 2")] := by decide

theorem text_reach_c6_2 : Text.g6_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c11_2 : Text.g11_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c12_2 : Text.g12_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13a_2 : Text.g13a_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13a_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The application for a person entitled by a decision, by the article of the payer čl. 6 st. 2 names (10: voluntary; 11: pensioner; 12: unemployed person, pension insurance; 13a: parent-carer). -/
structure Entry where
  /-- obveznik iz člana -/
  payer : Payer
  deriving DecidableEq, Repr

/-- The measures of a `Entry`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Entry where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.voluntary⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Entry`. -/
def feat (s : Entry) : Features := ⟨s.payer⟩

/-- čl. 6 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c6_2 : Norm Entry Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 6 st. 2") Text.c6_2 []

/-- čl. 11 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c11_2 : Norm Entry Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 11 st. 2") Text.c11_2 []

/-- čl. 12 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c12_2 : Norm Entry Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 2") Text.c12_2 []

/-- čl. 13a st. 2, a duty with no exception written elsewhere. -/
abbrev n_c13a_2 : Norm Entry Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13a st. 2") Text.c13a_2 []

theorem collide_c6_2_c11_2 : Collide n_c6_2 n_c11_2 ⟨.pension⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 11 st. 2 is strictly narrower than čl. 6 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c6_2_c11_2 : Settled n_c11_2 n_c6_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.voluntary⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c6_2_c11_2 : ¬ GenuineConflict n_c6_2 n_c11_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c6_2_c11_2)

theorem collide_c6_2_c12_2 : Collide n_c6_2 n_c12_2 ⟨.unemployed⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 12 st. 2 is strictly narrower than čl. 6 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c6_2_c12_2 : Settled n_c12_2 n_c6_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.voluntary⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c6_2_c12_2 : ¬ GenuineConflict n_c6_2 n_c12_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c6_2_c12_2)

theorem collide_c6_2_c13a_2 : Collide n_c6_2 n_c13a_2 ⟨.carer⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 13a st. 2 is strictly narrower than čl. 6 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c6_2_c13a_2 : Settled n_c13a_2 n_c6_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.voluntary⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c6_2_c13a_2 : ¬ GenuineConflict n_c6_2 n_c13a_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c6_2_c13a_2)

end BihLaw.Discovery.FbihPjs6
