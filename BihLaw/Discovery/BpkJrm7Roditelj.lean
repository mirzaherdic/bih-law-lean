import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkJrm7Roditelj

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-jrm-7-roditelj.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK public order law čl. 7 st. 4 tač. g and st. 5 tač. k: the fine of a parent whose child committed an offence, by the age of the child and the hour.

* act: Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде, Službene novine Bosansko-podrinjskog kantona Goražde 11/14; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: Službene novine Bosansko-podrinjskog kantona Goražde 11/14, as read in corpus/.
* situation: A parent whose want of supervision led to an offence of their child, by the age of the child in completed years and whether the offence was committed between 23.00 and 06.00.
* measures: dob maloljetnika (navršene godine života) (godina; čl. 7 st. 5 tač. k: "малољетника млађег од 16 година").
* feature `night` (yes/no): prekršaj učinjen od 23,00 do 06,00 sati (čl. 7 st. 5 tač. k: "у периоду од 23,00 до 06,00 сати").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every offence of a minor under 16 that follows from want of supervision (čl. 7 st. 4 tač. g: "родитељ, усвојилац, односно старалац малољетника који у вријеме извршења прекршаја није навршио 16 година живота (млађи малољетник), који је учинио прекршај против јавног реда и мира прописан овим Законом").
* reading: The outcome is the fine range as printed. Two different ranges may overlap: a raw collision means that some fine is allowed by one and forbidden by the other, not that no fine meets both.
* reading: The hours are a yes/no feature (inside or outside the printed hours), not a threshold: clock times are no count the grid takes.
* reading: The domain is the offences of minors under 16. For a minor of 16 or 17 the law fines no parent: that is silence, and FBiH Zakon o prekršajima čl. 40 st. 7, 8 have the outcome.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkJrm7Roditelj

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде (Službene novine Bosansko-podrinjskog kantona Goražde 11/14). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о прекршајима против јавног реда и мира у Босанско-подрињском кантону Горажде",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/14", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- prekršaj učinjen od 23,00 do 06,00 sati (čl. 7 st. 5 tač. k: "у периоду од 23,00 до 06,00 сати") -/
  night : Bool
  deriving DecidableEq, Repr

/-- night = false -/
def a0 : Features := ⟨false⟩
/-- night = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the fine range. -/
inductive Outcome where
  /-- од 250,00 до 1.000,00 КМ -/
  | f250
  /-- од 300,00 до 1.500,00 КМ -/
  | f300
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "dob maloljetnika (navršene godine života)", unit := "godina" }]

/-- čl. 7 st. 4 tač. g, its own conditions: "родитељ, усвојилац, односно старалац малољетника који у вријеме извршења прекршаја није навршио 16 година живота (млађи малољетник), који је учинио прекршај против јавног реда и мира прописан овим Законом" -/
def c7_4_g : FRule Features Outcome :=
  ⟨"čl. 7 st. 4 tač. g", [⟨fun _ => true, (.atom (.cmp 0 .lt 16 "godina"))⟩], Outcome.f250⟩
def g7_4_g : FRule Features Outcome := c7_4_g
/-- čl. 7 st. 5 tač. k, its own conditions: "родитељ, усвојилац и старалац малољетника млађег од 16 година, који је у периоду од 23,00 до 06,00 сати учинио прекршај против јавног реда и мира прописан овим Законом" -/
def c7_5_k : FRule Features Outcome :=
  ⟨"čl. 7 st. 5 tač. k", [⟨fun f => decide (f.night = true), (.atom (.cmp 0 .lt 16 "godina"))⟩], Outcome.f300⟩
def g7_5_k : FRule Features Outcome := c7_5_k

def rules : List (FRule Features Outcome) :=
  [g7_4_g, g7_5_k]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every offence of a minor under 16 that follows from want of supervision. -/
def domain : Condition := (.atom (.cmp 0 .lt 16 "godina"))

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 7 st. 4 tač. g", "čl. 7 st. 5 tač. k"),
      ([0], "čl. 7 st. 5 tač. k", "čl. 7 st. 4 tač. g")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c7_4_g : Text.g7_4_g.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g7_4_g.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c7_5_k : Text.g7_5_k.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g7_5_k.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A parent whose want of supervision led to an offence of their child, by the age of the child in completed years and whether the offence was committed between 23.00 and 06.00. -/
structure ParentFine where
  /-- prekršaj učinjen od 23,00 do 06,00 sati -/
  night : Bool
  /-- dob maloljetnika (navršene godine života), in godina -/
  age : Nat
  deriving DecidableEq, Repr

/-- The measures of a `ParentFine`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading ParentFine where
  measures := Text.measures
  read s _ := s.age
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `ParentFine`. -/
def feat (s : ParentFine) : Features := ⟨s.night⟩

/-- čl. 7 st. 4 tač. g, a duty with no exception written elsewhere. -/
abbrev n_c7_4_g : Norm ParentFine Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 7 st. 4 tač. g") Text.c7_4_g []

/-- čl. 7 st. 5 tač. k, a duty with no exception written elsewhere. -/
abbrev n_c7_5_k : Norm ParentFine Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 7 st. 5 tač. k") Text.c7_5_k []

theorem collide_c7_4_g_c7_5_k : Collide n_c7_4_g n_c7_5_k ⟨true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 7 st. 5 tač. k is strictly narrower than čl. 7 st. 4 tač. g for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c7_4_g_c7_5_k : Settled n_c7_5_k n_c7_4_g :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c7_4_g_c7_5_k : ¬ GenuineConflict n_c7_4_g n_c7_5_k :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c7_4_g_c7_5_k)

end BihLaw.Discovery.BpkJrm7Roditelj
