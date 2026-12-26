import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZoo1073

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zoo-1073.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o obligacionim odnosima čl. 1073, 1078 and 1079: whether the bank is bound to the beneficiary of a letter of credit.

* act: Zakon o obligacionim odnosima, Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11; jurisdiction `fbih`, rank `law`;
  version: SFRJ text to 57/89 (ekavian edition of a Serbian Government body) with FBiH 29/03 and 42/11; the articles RBiH 2/92 and 13/93 or SRJ 31/93 reworded are left out of the corpus.
* situation: A documentary letter of credit whose opening was communicated to the beneficiary, by whether it is revocable.
* measures: .
* feature `revocable` (yes/no): the letter of credit is revocable (čl. 1077 st. 1: "Dokumentarni akreditiv može biti opoziv ili neopoziv.").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every documentary letter of credit communicated to the beneficiary (čl. 1077 st. 1: "Dokumentarni akreditiv može biti opoziv ili neopoziv.").
* reading: Čl. 1073 st. 1 is general to all letters of credit, čl. 1078 special to the revocable documentary one.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZoo1073

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the letter of credit is revocable (čl. 1077 st. 1: "Dokumentarni akreditiv može biti opoziv ili neopoziv.") -/
  revocable : Bool
  deriving DecidableEq, Repr

/-- revocable = false -/
def a0 : Features := ⟨false⟩
/-- revocable = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether the bank is bound to the beneficiary. -/
inductive Outcome where
  /-- Banka je obavezna prema korisniku -/
  | bound
  /-- ne vezuje banku prema korisniku -/
  | free
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 1073 st. 1, its own conditions: "Banka je obavezna prema korisniku od dana kada mu je otvaranje akreditiva saopšteno." -/
def c1073_1 : FRule Features Outcome :=
  ⟨"čl. 1073 st. 1", [⟨fun _ => true, .always⟩], Outcome.bound⟩
def g1073_1 : FRule Features Outcome := c1073_1
/-- čl. 1078, its own conditions: "Opozivi dokumentarni akreditiv ne vezuje banku prema korisniku" -/
def c1078 : FRule Features Outcome :=
  ⟨"čl. 1078", [⟨fun f => decide (f.revocable = true), .always⟩], Outcome.free⟩
def g1078 : FRule Features Outcome := c1078
/-- čl. 1079 st. 1, its own conditions: "Neopozivi dokumentari akreditiv sadrži samostalnu i neposrednu obavezu banke prema korisniku." -/
def c1079_1 : FRule Features Outcome :=
  ⟨"čl. 1079 st. 1", [⟨fun f => decide (f.revocable = false), .always⟩], Outcome.bound⟩
def g1079_1 : FRule Features Outcome := c1079_1

def rules : List (FRule Features Outcome) :=
  [g1073_1, g1078, g1079_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every documentary letter of credit communicated to the beneficiary. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 1073 st. 1", "čl. 1078"),
      ([], "čl. 1078", "čl. 1073 st. 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c1073_1 : Text.g1073_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g1073_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c1078 : Text.g1078.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g1078.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c1079_1 : Text.g1079_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g1079_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A documentary letter of credit whose opening was communicated to the beneficiary, by whether it is revocable. -/
structure CreditOpened where
  /-- the letter of credit is revocable -/
  revocable : Bool
  deriving DecidableEq, Repr

/-- The measures of a `CreditOpened`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading CreditOpened where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `CreditOpened`. -/
def feat (s : CreditOpened) : Features := ⟨s.revocable⟩

/-- čl. 1073 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c1073_1 : Norm CreditOpened Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 1073 st. 1") Text.c1073_1 []

/-- čl. 1078, a duty with no exception written elsewhere. -/
abbrev n_c1078 : Norm CreditOpened Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 1078") Text.c1078 []

theorem collide_c1073_1_c1078 : Collide n_c1073_1 n_c1078 ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 1078 is strictly narrower than čl. 1073 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c1073_1_c1078 : Settled n_c1078 n_c1073_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c1073_1_c1078 : ¬ GenuineConflict n_c1073_1 n_c1078 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c1073_1_c1078)

end BihLaw.Discovery.FbihZoo1073
