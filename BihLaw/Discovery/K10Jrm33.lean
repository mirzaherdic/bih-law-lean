import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.K10Jrm33

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/k10-jrm-33.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton 10 public order law čl. 33 st. 2, 3 and 5: the fine for breaking an order of an authority, by the kind of order and by a group or mask.

* act: Zakon o javnom redu i miru, Narodne novine Hercegbosanske županije 6/23, 7/23; jurisdiction `canton-10`, rank `law`;
  version: Narodne novine Hercegbosanske županije 6/23, 7/23, as read in corpus/.
* situation: Someone breaks an order of an authority, by whether the order limits movement or staying in a place, whether it is a measure against infectious diseases, and whether it is broken in a group or masked.
* measures: .
* feature `place` (yes/no): naredba o kretanju ili zadržavanju (čl. 33 st. 2: "ograničenjem ili zabranom kretanja ili zadržavanja osoba").
* feature `epidemic` (yes/no): mjera zaštite od zaraznih bolesti (čl. 33 st. 3: "mjerama zaštite stanovništva od zaraznih bolesti").
* feature `group` (yes/no): grupa ili maska (čl. 33 st. 5: "u sastavu grupe ili se počinitelj uporabom maske ili drugog predmeta maskirao radi prikrivanja identiteta").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* no gap search: The rules compare fines; the law lays down no outcome for every case of this kind, and an act it does not fine is no misdemeanour (FBiH Zakon o prekršajima čl. 4)..
* reading: The outcome is the fine range as printed. Two different ranges may overlap: a raw collision means that some fine is allowed by one and forbidden by the other, not that no fine meets both.
* reading: One order may both close a place and be a measure against an epidemic.
* reading: St. 5 takes over the order of st. 2 by reference. St. 3 has no graver form for a group.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.K10Jrm33

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnom redu i miru (Narodne novine Hercegbosanske županije 6/23, 7/23). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Hercegbosanske županije 6/23, 7/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- naredba o kretanju ili zadržavanju (čl. 33 st. 2: "ograničenjem ili zabranom kretanja ili zadržavanja osoba") -/
  place : Bool
  /-- mjera zaštite od zaraznih bolesti (čl. 33 st. 3: "mjerama zaštite stanovništva od zaraznih bolesti") -/
  epidemic : Bool
  /-- grupa ili maska (čl. 33 st. 5: "u sastavu grupe ili se počinitelj uporabom maske ili drugog predmeta maskirao radi prikrivanja identiteta") -/
  group : Bool
  deriving DecidableEq, Repr

/-- place = false, epidemic = false, group = false -/
def a0 : Features := ⟨false, false, false⟩
/-- place = false, epidemic = false, group = true -/
def a1 : Features := ⟨false, false, true⟩
/-- place = false, epidemic = true, group = false -/
def a2 : Features := ⟨false, true, false⟩
/-- place = false, epidemic = true, group = true -/
def a3 : Features := ⟨false, true, true⟩
/-- place = true, epidemic = false, group = false -/
def a4 : Features := ⟨true, false, false⟩
/-- place = true, epidemic = false, group = true -/
def a5 : Features := ⟨true, false, true⟩
/-- place = true, epidemic = true, group = false -/
def a6 : Features := ⟨true, true, false⟩
/-- place = true, epidemic = true, group = true -/
def a7 : Features := ⟨true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- the fine range. -/
inductive Outcome where
  /-- od 400,00 KM do 600,00 KM -/
  | f400
  /-- od 800,00 do 1.200,00 KM -/
  | f800
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 33 st. 2, its own conditions: "(2) Tko ne postupi po naredbi ili rješenju nadležnog tijela u svezi sa ograničenjem ili zabranom kretanja ili zadržavanja osoba na određenim javnim mjestima ili područjima, ili tko se ne udalji iz skupine koju je ovlaštena službena osoba upozorila da se raziđe, kaznit će se novčanom kaznom u iznosu od 400,00 KM do 600,00 KM." -/
def c33_2 : FRule Features Outcome :=
  ⟨"čl. 33 st. 2", [⟨fun f => decide (f.place = true), .always⟩], Outcome.f400⟩
def g33_2 : FRule Features Outcome := c33_2
/-- čl. 33 st. 3, its own conditions: "(3) Tko ne postupi po naredbi, odluci ili rješenju nadležnog tijela u svezi sa propisanim mjerama zaštite stanovništva od zaraznih bolesti kaznit će se novčanom kaznom u iznosu od 400,00 KM do 600,00 KM." -/
def c33_3 : FRule Features Outcome :=
  ⟨"čl. 33 st. 3", [⟨fun f => decide (f.epidemic = true), .always⟩], Outcome.f400⟩
def g33_3 : FRule Features Outcome := c33_3
/-- čl. 33 st. 5, its own conditions: "(5) Tko prekršaj iz stavka (2) ovog članka počini u sastavu grupe ili se počinitelj uporabom maske ili drugog predmeta maskirao radi prikrivanja identiteta, kaznit će se novčanom kaznom u iznosu od 800,00 do 1.200,00 KM." -/
def c33_5 : FRule Features Outcome :=
  ⟨"čl. 33 st. 5", [⟨fun f => decide (f.place = true) && decide (f.group = true), .always⟩], Outcome.f800⟩
def g33_5 : FRule Features Outcome := c33_5

def rules : List (FRule Features Outcome) :=
  [g33_2, g33_3, g33_5]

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

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 33 st. 2", "čl. 33 st. 5"),
      ([], "čl. 33 st. 5", "čl. 33 st. 2")] := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 33 st. 2", "čl. 33 st. 5"),
      ([], "čl. 33 st. 3", "čl. 33 st. 5"),
      ([], "čl. 33 st. 5", "čl. 33 st. 2"),
      ([], "čl. 33 st. 5", "čl. 33 st. 3")] := by decide

theorem text_reach_c33_2 : Text.g33_2.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g33_2.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c33_3 : Text.g33_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g33_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c33_5 : Text.g33_5.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g33_5.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- Someone breaks an order of an authority, by whether the order limits movement or staying in a place, whether it is a measure against infectious diseases, and whether it is broken in a group or masked. -/
structure OrderBreach where
  /-- naredba o kretanju ili zadržavanju -/
  place : Bool
  /-- mjera zaštite od zaraznih bolesti -/
  epidemic : Bool
  /-- grupa ili maska -/
  group : Bool
  deriving DecidableEq, Repr

/-- The measures of a `OrderBreach`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading OrderBreach where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `OrderBreach`. -/
def feat (s : OrderBreach) : Features := ⟨s.place, s.epidemic, s.group⟩

/-- čl. 33 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c33_2 : Norm OrderBreach Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 33 st. 2") Text.c33_2 []

/-- čl. 33 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c33_5 : Norm OrderBreach Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 33 st. 5") Text.c33_5 []

/-- čl. 33 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c33_3 : Norm OrderBreach Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 33 st. 3") Text.c33_3 []

theorem collide_c33_2_c33_5 : Collide n_c33_2 n_c33_5 ⟨true, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 33 st. 5 is strictly narrower than čl. 33 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c33_2_c33_5 : Settled n_c33_5 n_c33_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c33_2_c33_5 : ¬ GenuineConflict n_c33_2 n_c33_5 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c33_2_c33_5)

theorem collide_c33_3_c33_5 : Collide n_c33_3 n_c33_5 ⟨true, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 33 st. 3 only, one under čl. 33 st. 5 only): no
priority rule settles the collision. -/
theorem genuine_c33_3_c33_5 : GenuineConflictAt n_c33_3 n_c33_5 ⟨true, true, true⟩ :=
  ⟨collide_c33_3_c33_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.K10Jrm33
