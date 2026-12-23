import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZpZop16

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zp-zop-16.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ŽP Zakon o pravobraniteljstvu čl. 16 st. 2–3: whether the attorney's opinion must be obtained before a contract, by the kind of subject and its value.

* act: Zakon o pravobraniteljstvu, Narodne novine Županije Posavske 4/21, 11/25; jurisdiction `canton-posavski`, rank `law`;
  version: 4/21 with 11/25 applied (corpus/, MH-1059; not an official consolidated text).
* situation: One contract of the kinds čl. 16 st. 2 lists, before its conclusion, by the value of its subject and whether the subject is a movable or a property right (st. 3).
* measures: vrijednost predmeta ugovora (fening; čl. 16 st. 3: "čija vrijednost ne prelazi iznos od 5.000,00 KM").
* feature `movable` (yes/no): the subject is a movable or a property right (čl. 16 st. 3) (čl. 16 st. 3: "pokretna stvar ili imovinsko pravo").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every contract of the kinds st. 2 lists, whatever its subject and value (čl. 16 st. 2: "Tijela iz članka 10. ovog Zakona dužna su pribaviti mišljenje pravobraniteljstva prije zaključenja ugovora").
* reading: 'ne prelazi iznos od 5.000,00 KM' is at most 5.000 KM (le), counted in fening.
* reading: St. 2 orders the opinion for every contract it lists; st. 3 says for some 'ugovora iz stavka (2)' that it is not obligatory. The two outcomes exclude each other, so their overlap is a raw collision; st. 3 is the narrower rule and names st. 2.
* not modelled (unsupported): čl. 16 st. 4, "najkasnije u roku 15 dana od dana prijema zahtjeva i potrebne dokumentacije, a u posebno složenim slučajevima u roku od 30 dana": time limits of another duty (the office gives the opinion); 'posebno složeni slučajevi' is an open term.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZpZop16

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o pravobraniteljstvu (Narodne novine Županije Posavske 4/21, 11/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o pravobraniteljstvu",
    gazette := "Narodne novine Županije Posavske 4/21, 11/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the subject is a movable or a property right (čl. 16 st. 3) (čl. 16 st. 3: "pokretna stvar ili imovinsko pravo") -/
  movable : Bool
  deriving DecidableEq, Repr

/-- movable = false -/
def a0 : Features := ⟨false⟩
/-- movable = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether the opinion must be obtained. -/
inductive Outcome where
  /-- dužna su pribaviti mišljenje -/
  | required
  /-- nije obvezno pribavljanje mišljenja -/
  | optional
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "vrijednost predmeta ugovora", unit := "fening" }]

/-- čl. 16 st. 2, its own conditions: "Tijela iz članka 10. ovog Zakona dužna su pribaviti mišljenje pravobraniteljstva prije zaključenja ugovora o kupoprodaji, zamjeni, zakupu, prijenosu na privremeno ili trajno korištenje stvari uz naknadu ili bez naknade, ugovora o koncesiji, ugovora o građenju i udruživanju sredstava za građenje, ugovora o statusnim i ugovornim oblicima povezivanja poduzeća, kao i drugih ugovora kojima se pribavljaju stvari ili raspolaže stvarima, odnosno materijalnim pravima." -/
def c16_2 : FRule Features Outcome :=
  ⟨"čl. 16 st. 2", [⟨fun _ => true, .always⟩], Outcome.required⟩
def g16_2 : FRule Features Outcome := c16_2
/-- čl. 16 st. 3, its own conditions: "Kada je predmet ugovora iz stavka (2) ovog članka pokretna stvar ili imovinsko pravo čija vrijednost ne prelazi iznos od 5.000,00 KM, nije obvezno pribavljanje mišljenja pravobraniteljstva." -/
def c16_3 : FRule Features Outcome :=
  ⟨"čl. 16 st. 3", [⟨fun f => decide (f.movable = true), (.atom (.cmp 0 .le 500000 "fening"))⟩], Outcome.optional⟩
def g16_3 : FRule Features Outcome := c16_3

def rules : List (FRule Features Outcome) :=
  [g16_2, g16_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every contract of the kinds st. 2 lists, whatever its subject and value. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 16 st. 2", "čl. 16 st. 3"),
      ([0], "čl. 16 st. 3", "čl. 16 st. 2")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c16_2 : Text.g16_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_3 : Text.g16_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One contract of the kinds čl. 16 st. 2 lists, before its conclusion, by the value of its subject and whether the subject is a movable or a property right (st. 3). -/
structure Contract where
  /-- the subject is a movable or a property right (čl. 16 st. 3) -/
  movable : Bool
  /-- vrijednost predmeta ugovora, in fening -/
  value : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Contract`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Contract where
  measures := Text.measures
  read s _ := s.value
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Contract`. -/
def feat (s : Contract) : Features := ⟨s.movable⟩

/-- čl. 16 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c16_2 : Norm Contract Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16 st. 2") Text.c16_2 []

/-- čl. 16 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c16_3 : Norm Contract Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16 st. 3") Text.c16_3 []

theorem collide_c16_2_c16_3 : Collide n_c16_2 n_c16_3 ⟨true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 16 st. 3 is strictly narrower than čl. 16 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c16_2_c16_3 : Settled n_c16_3 n_c16_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c16_2_c16_3 : ¬ GenuineConflict n_c16_2 n_c16_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c16_2_c16_3)

end BihLaw.Discovery.ZpZop16
