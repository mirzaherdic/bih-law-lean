import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZpJrm8Roditelj

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zp-jrm-8-roditelj.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ŽP public order law čl. 8 st. 4 tač. e and st. 5 tač. k: the fine of a parent whose child committed an offence, by the age of the child and the hour.

* act: Zakon o prekršajima protiv javnog reda i mira, Narodne novine Županije Posavske 2/16, 18/21; jurisdiction `canton-posavski`, rank `law`;
  version: Narodne novine Županije Posavske 2/16, 18/21, as read in corpus/.
* situation: A parent whose want of supervision led to an offence of their child, by the age of the child in completed years and whether the offence was committed between 23.00 and 06.00.
* measures: dob maloljetnika (navršene godine života) (godina; čl. 8 st. 5 tač. k: "djeteta koje nije navršilo 14 godina").
* feature `night` (yes/no): prekršaj učinjen od 23,00 do 06,00 sati (čl. 8 st. 5 tač. k: "u periodu od 23,00 do 06,00 sati").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every offence of a minor that follows from want of supervision (čl. 8 st. 4 tač. e: "roditelj, usvojitelj, odnosno staratelj maloljetnika koji je učinio prekršaj protiv javnog reda i mira propisan ovim zakonom, ako je izvršenje prekršaja posljedica njegovog propuštanja dužnog staranja o maloljetniku").
* reading: The outcome is the fine range as printed. Two different ranges may overlap: a raw collision means that some fine is allowed by one and forbidden by the other, not that no fine meets both.
* reading: The hours are a yes/no feature (inside or outside the printed hours), not a threshold: clock times are no count the grid takes.
* reading: 'Maloljetnik' in st. 4 is read as anyone under 18, the children of st. 5 included; the situations are those of minors.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZpJrm8Roditelj

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prekršajima protiv javnog reda i mira (Narodne novine Županije Posavske 2/16, 18/21). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o prekršajima protiv javnog reda i mira",
    gazette := "Narodne novine Županije Posavske 2/16, 18/21", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- prekršaj učinjen od 23,00 do 06,00 sati (čl. 8 st. 5 tač. k: "u periodu od 23,00 do 06,00 sati") -/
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
  /-- od 250,00 do 750,00 KM -/
  | f250
  /-- od 300,00 do 900,00 -/
  | f300
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "dob maloljetnika (navršene godine života)", unit := "godina" }]

/-- čl. 8 st. 4 tač. e, its own conditions: "roditelj, usvojitelj, odnosno staratelj maloljetnika koji je učinio prekršaj protiv javnog reda i mira propisan ovim zakonom, ako je izvršenje prekršaja posljedica njegovog propuštanja dužnog staranja o maloljetniku" -/
def c8_4_e : FRule Features Outcome :=
  ⟨"čl. 8 st. 4 tač. e", [⟨fun _ => true, .always⟩], Outcome.f250⟩
def g8_4_e : FRule Features Outcome := c8_4_e
/-- čl. 8 st. 5 tač. k, its own conditions: "roditelj, usvojitelj i staratelj djeteta koje nije navršilo 14 godina, koje je u periodu od 23,00 do 06,00 sati učinilo prekršaj protiv javnog reda i mira propisan ovim zakonom" -/
def c8_5_k : FRule Features Outcome :=
  ⟨"čl. 8 st. 5 tač. k", [⟨fun f => decide (f.night = true), (.atom (.cmp 0 .lt 14 "godina"))⟩], Outcome.f300⟩
def g8_5_k : FRule Features Outcome := c8_5_k

def rules : List (FRule Features Outcome) :=
  [g8_4_e, g8_5_k]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every offence of a minor that follows from want of supervision. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 8 st. 4 tač. e", "čl. 8 st. 5 tač. k"),
      ([0], "čl. 8 st. 5 tač. k", "čl. 8 st. 4 tač. e")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c8_4_e : Text.g8_4_e.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_4_e.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_5_k : Text.g8_5_k.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_5_k.cond a1) = .found [[0]] by decide)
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

/-- čl. 8 st. 4 tač. e, a duty with no exception written elsewhere. -/
abbrev n_c8_4_e : Norm ParentFine Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 8 st. 4 tač. e") Text.c8_4_e []

/-- čl. 8 st. 5 tač. k, a duty with no exception written elsewhere. -/
abbrev n_c8_5_k : Norm ParentFine Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 8 st. 5 tač. k") Text.c8_5_k []

theorem collide_c8_4_e_c8_5_k : Collide n_c8_4_e n_c8_5_k ⟨true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 8 st. 5 tač. k is strictly narrower than čl. 8 st. 4 tač. e for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c8_4_e_c8_5_k : Settled n_c8_5_k n_c8_4_e :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c8_4_e_c8_5_k : ¬ GenuineConflict n_c8_4_e n_c8_5_k :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c8_4_e_c8_5_k)

end BihLaw.Discovery.ZpJrm8Roditelj
