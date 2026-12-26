import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZoo706

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zoo-706.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o obligacionim odnosima čl. 706 and 710 st. 2: may the licensor terminate the licence, by sublicence without permission and first year.

* act: Zakon o obligacionim odnosima, Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11; jurisdiction `fbih`, rank `law`;
  version: SFRJ text to 57/89 (ekavian edition of a Serbian Government body) with FBiH 29/03 and 42/11; the articles RBiH 2/92 and 13/93 or SRJ 31/93 reworded are left out of the corpus.
* situation: A contract of licence of no set duration, with no notice period in it, that the licensor wants to end by notice ('otkaz').
* measures: .
* feature `sublicence` (yes/no): a sublicence was given without the permission that was needed (čl. 706: "Davalac licence može otkazati ugovor o licenci bez otkaznog roka ako je podlicenca data bez njegove dozvole, kad je ova prema zakonu ili prema ugovoru potrebna.").
* feature `firstYear` (yes/no): the contract is in its first year (čl. 710 st. 2: "Ako otkazni rok nije ugovorom određen, iznosi šest meseci, s tim što davalac licence ne može otkazati ugovor tokom prve godine njegovog važenja.").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the schedule asks only whether the permission of čl. 706 and the ban of čl. 710 st. 2 meet; other contracts of licence of no set duration are left to čl. 710 st. 1.
* reading: The situation is limited to a contract of no set duration without an agreed notice period, the only one čl. 710 st. 2 deals with; čl. 706 names every contract of licence and so covers it.
* reading: Both provisions use the same word for the act ('otkazati ugovor'). Čl. 706 lifts only the notice period in words ('bez otkaznog roka'), not the ban of the first year.
* not modelled (unsupported): čl. 710 st. 1, "Ugovor o licenci čije trajanje nije određeno prestaje otkazom koji svaka strana može dati drugoj, poštujući određeni otkazni rok.": the general right of each party to give notice, limited by st. 2 itself; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZoo706

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- a sublicence was given without the permission that was needed (čl. 706: "Davalac licence može otkazati ugovor o licenci bez otkaznog roka ako je podlicenca data bez njegove dozvole, kad je ova prema zakonu ili prema ugovoru potrebna.") -/
  sublicence : Bool
  /-- the contract is in its first year (čl. 710 st. 2: "Ako otkazni rok nije ugovorom određen, iznosi šest meseci, s tim što davalac licence ne može otkazati ugovor tokom prve godine njegovog važenja.") -/
  firstYear : Bool
  deriving DecidableEq, Repr

/-- sublicence = false, firstYear = false -/
def a0 : Features := ⟨false, false⟩
/-- sublicence = false, firstYear = true -/
def a1 : Features := ⟨false, true⟩
/-- sublicence = true, firstYear = false -/
def a2 : Features := ⟨true, false⟩
/-- sublicence = true, firstYear = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- whether the licensor may terminate by notice. -/
inductive Outcome where
  /-- može otkazati -/
  | may
  /-- ne može otkazati -/
  | mayNot
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 706, its own conditions: "Davalac licence može otkazati ugovor o licenci bez otkaznog roka ako je podlicenca data bez njegove dozvole, kad je ova prema zakonu ili prema ugovoru potrebna." -/
def c706 : FRule Features Outcome :=
  ⟨"čl. 706", [⟨fun f => decide (f.sublicence = true), .always⟩], Outcome.may⟩
def g706 : FRule Features Outcome := c706
/-- čl. 710 st. 2, its own conditions: "Ako otkazni rok nije ugovorom određen, iznosi šest meseci, s tim što davalac licence ne može otkazati ugovor tokom prve godine njegovog važenja." -/
def c710_2 : FRule Features Outcome :=
  ⟨"čl. 710 st. 2", [⟨fun f => decide (f.firstYear = true), .always⟩], Outcome.mayNot⟩
def g710_2 : FRule Features Outcome := c710_2

def rules : List (FRule Features Outcome) :=
  [g706, g710_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 706", "čl. 710 st. 2"),
      ([], "čl. 710 st. 2", "čl. 706")] := by decide

theorem text_reach_c706 : Text.g706.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g706.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c710_2 : Text.g710_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g710_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A contract of licence of no set duration, with no notice period in it, that the licensor wants to end by notice ('otkaz'). -/
structure LicenceNotice where
  /-- a sublicence was given without the permission that was needed -/
  sublicence : Bool
  /-- the contract is in its first year -/
  firstYear : Bool
  deriving DecidableEq, Repr

/-- The measures of a `LicenceNotice`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading LicenceNotice where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `LicenceNotice`. -/
def feat (s : LicenceNotice) : Features := ⟨s.sublicence, s.firstYear⟩

/-- čl. 706, a duty with no exception written elsewhere. -/
abbrev n_c706 : Norm LicenceNotice Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 706") Text.c706 []

/-- čl. 710 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c710_2 : Norm LicenceNotice Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 710 st. 2") Text.c710_2 []

theorem collide_c706_c710_2 : Collide n_c706 n_c710_2 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 706 only, one under čl. 710 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c706_c710_2 : GenuineConflictAt n_c706 n_c710_2 ⟨true, true⟩ :=
  ⟨collide_c706_c710_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihZoo706
