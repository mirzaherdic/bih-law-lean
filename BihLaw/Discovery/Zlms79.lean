import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Zlms79

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zlms-79.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Zakon o lijekovima i medicinskim sredstvima (58/08) čl. 79 st. 1 tač. c and e and st. 2: which laboratory controls a batch of a medicine, by whether the medicine is high-risk and whether a laboratory is authorised.

* act: Zakon o lijekovima i medicinskim sredstvima, Službeni glasnik BiH 58/08; jurisdiction `state`, rank `law`;
  version: 58/08 as published (no amending act found by MH-636).
* situation: One batch of a medicine produced or imported, whose quality is controlled before it is placed on the market, by two yes/no facts: whether it is a high-risk or other specific category of medicine (čl. 79 st. 1 tač. e); whether a laboratory authorised or recognised by the Agency for such controls carries out the control (st. 2). Every batch is a batch of st. 1 tač. c ('svake serije proizvedenog, odnosno uvezenog lijeka'), so that fact is the situation type, not a feature.
* measures: .
* feature `rizicni` (yes/no): serija rizičnog ili druge specifične kategorije lijeka (čl. 79 st. 1 tač. e) (čl. 79 st. 1 tač. e: "kontrola kvaliteta svake serije rizičnih i drugih specifičnih kategorija lijekova").
* feature `ovlastena` (yes/no): kontrolu provodi laboratorija ovlaštena, odnosno priznata za takve kontrole od Agencije (čl. 79 st. 2) (čl. 79 st. 2: "laboratorija ovlaštena, odnosno priznata za takve kontrole od Agencije").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: st. 1 tač. c gives every batch a control by the Agency's laboratory unless st. 2 applies, so every assignment has an outcome.
* exception read: čl. 79 st. 1 tač. c does not apply where ovlastena = true (čl. 79 st. 2: "Izuzetno od stava (1) ovog člana"): st. 2 lets an authorised or recognised laboratory carry out the control of st. 1 tač. c 'Izuzetno od stava (1)': where one does, the Agency's laboratory does not
* reading: The outcome is the laboratory that carries out the control of one batch, read as exclusive values; the lead-in of st. 1 ('Kontrola kvaliteta lijekova koju obavlja Kontrolna laboratorija Agencije je:') gives every control of its list to the Agency's laboratory (the label 'Kontrolna laboratorija Agencije' is in that lead-in, which run.py reads for an item's outcome; the evidence of each item names the control).
* reading: tač. c (every batch) is encoded for batches that are not high-risk, and tač. e (the special control of every batch of high-risk and other specific medicines) for high-risk ones: read as the same control of a batch, tač. e is the narrower case of tač. c for those medicines ('Posebna kontrola kvaliteta, odnosno kontrola kvaliteta svake serije …'). Read as two controls of one batch (both carried out), there is no collision at all.
* reading: st. 2 names only the control of st. 1 tač. c, so for a high-risk batch it gives a laboratory where tač. e gives the Agency's: that is the one collision the grid can show.
* not modelled (unsupported): čl. 79 st. 1 tač. a, "Redovna kontrola kvaliteta svih lijekova koji su u prometu u BiH": the regular, first-batch and extraordinary controls (tač. a, b, d) are other controls than a batch's control before it is placed on the market, all by the Agency's laboratory with no exception; read by hand: no rule gives them another laboratory.
* not modelled (unsupported): čl. 80 st. 1, "Kontrolu kvaliteta lijekova obavlja Kontrolna laboratorija Agencije ili ovlaštena laboratorija": names both laboratories as those who carry out controls on a proposal, without saying which control each may do; read with čl. 79 st. 2, which it does not change.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Zlms79

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o lijekovima i medicinskim sredstvima (Službeni glasnik BiH 58/08). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- serija rizičnog ili druge specifične kategorije lijeka (čl. 79 st. 1 tač. e) (čl. 79 st. 1 tač. e: "kontrola kvaliteta svake serije rizičnih i drugih specifičnih kategorija lijekova") -/
  rizicni : Bool
  /-- kontrolu provodi laboratorija ovlaštena, odnosno priznata za takve kontrole od Agencije (čl. 79 st. 2) (čl. 79 st. 2: "laboratorija ovlaštena, odnosno priznata za takve kontrole od Agencije") -/
  ovlastena : Bool
  deriving DecidableEq, Repr

/-- rizicni = false, ovlastena = false -/
def a0 : Features := ⟨false, false⟩
/-- rizicni = false, ovlastena = true -/
def a1 : Features := ⟨false, true⟩
/-- rizicni = true, ovlastena = false -/
def a2 : Features := ⟨true, false⟩
/-- rizicni = true, ovlastena = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the laboratory that controls the batch. -/
inductive Outcome where
  /-- Kontrolna laboratorija Agencije -/
  | agencijska
  /-- laboratorija ovlaštena -/
  | ovlastena
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 79 st. 1 tač. c, its own conditions: "c) Kontrola kvaliteta svake serije proizvedenog, odnosno uvezenog lijeka i supstance;" -/
def c79_1_c : FRule Features Outcome :=
  ⟨"čl. 79 st. 1 tač. c", [⟨fun f => decide (f.rizicni = false), .always⟩], Outcome.agencijska⟩
/-- čl. 79 st. 1 tač. c as the grid takes it, minus its exceptions (čl. 79 st. 2: "Izuzetno od stava (1) ovog člana"). -/
def g79_1_c : FRule Features Outcome := c79_1_c.minus [(fun f => decide (f.ovlastena = true))]
/-- čl. 79 st. 1 tač. e, its own conditions: "e) Posebna kontrola kvaliteta, odnosno kontrola kvaliteta svake serije rizičnih i drugih specifičnih kategorija lijekova." -/
def c79_1_e : FRule Features Outcome :=
  ⟨"čl. 79 st. 1 tač. e", [⟨fun f => decide (f.rizicni = true), .always⟩], Outcome.agencijska⟩
def g79_1_e : FRule Features Outcome := c79_1_e
/-- čl. 79 st. 2, its own conditions: "Izuzetno od stava (1) ovog člana, kontrolu kvaliteta lijeka iz stava (1) tačka c) ovog člana može provesti laboratorija ovlaštena, odnosno priznata za takve kontrole od Agencije." -/
def c79_2 : FRule Features Outcome :=
  ⟨"čl. 79 st. 2", [⟨fun f => decide (f.ovlastena = true), .always⟩], Outcome.ovlastena⟩
def g79_2 : FRule Features Outcome := c79_2

def rules : List (FRule Features Outcome) :=
  [g79_1_c, g79_1_e, g79_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 79 st. 1 tač. c, its own conditions: "c) Kontrola kvaliteta svake serije proizvedenog, odnosno uvezenog lijeka i supstance;" -/
def c79_1_c : FRule Features Outcome :=
  ⟨"čl. 79 st. 1 tač. c", [⟨fun f => decide (f.rizicni = false), .always⟩], Outcome.agencijska⟩
def g79_1_c : FRule Features Outcome := c79_1_c
/-- čl. 79 st. 1 tač. e, its own conditions: "e) Posebna kontrola kvaliteta, odnosno kontrola kvaliteta svake serije rizičnih i drugih specifičnih kategorija lijekova." -/
def c79_1_e : FRule Features Outcome :=
  ⟨"čl. 79 st. 1 tač. e", [⟨fun f => decide (f.rizicni = true), .always⟩], Outcome.agencijska⟩
def g79_1_e : FRule Features Outcome := c79_1_e
/-- čl. 79 st. 2, its own conditions: "Izuzetno od stava (1) ovog člana, kontrolu kvaliteta lijeka iz stava (1) tačka c) ovog člana može provesti laboratorija ovlaštena, odnosno priznata za takve kontrole od Agencije." -/
def c79_2 : FRule Features Outcome :=
  ⟨"čl. 79 st. 2", [⟨fun f => decide (f.ovlastena = true), .always⟩], Outcome.ovlastena⟩
def g79_2 : FRule Features Outcome := c79_2

def rules : List (FRule Features Outcome) :=
  [g79_1_c, g79_1_e, g79_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 79 st. 1 tač. e", "čl. 79 st. 2"),
      ([], "čl. 79 st. 2", "čl. 79 st. 1 tač. e")] := by decide

theorem text_reach_c79_1_c : Text.g79_1_c.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g79_1_c.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c79_1_e : Text.g79_1_e.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g79_1_e.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c79_2 : Text.g79_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g79_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 79 st. 1 tač. c", "čl. 79 st. 2"),
      ([], "čl. 79 st. 2", "čl. 79 st. 1 tač. c")] := by decide

/-- Noexc, a2: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) = .none := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 79 st. 1 tač. e", "čl. 79 st. 2"),
      ([], "čl. 79 st. 2", "čl. 79 st. 1 tač. e")] := by decide

theorem noexc_reach_c79_1_c : Noexc.g79_1_c.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g79_1_c.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c79_1_e : Noexc.g79_1_e.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g79_1_e.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c79_2 : Noexc.g79_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g79_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One batch of a medicine produced or imported, whose quality is controlled before it is placed on the market, by two yes/no facts: whether it is a high-risk or other specific category of medicine (čl. 79 st. 1 tač. e); whether a laboratory authorised or recognised by the Agency for such controls carries out the control (st. 2). Every batch is a batch of st. 1 tač. c ('svake serije proizvedenog, odnosno uvezenog lijeka'), so that fact is the situation type, not a feature. -/
structure Batch where
  /-- serija rizičnog ili druge specifične kategorije lijeka (čl. 79 st. 1 tač. e) -/
  rizicni : Bool
  /-- kontrolu provodi laboratorija ovlaštena, odnosno priznata za takve kontrole od Agencije (čl. 79 st. 2) -/
  ovlastena : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Batch`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Batch where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Batch`. -/
def feat (s : Batch) : Features := ⟨s.rizicni, s.ovlastena⟩

/-- čl. 79 st. 1 tač. e, a duty with no exception written elsewhere. -/
abbrev n_c79_1_e : Norm Batch Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 79 st. 1 tač. e") Text.c79_1_e []

/-- čl. 79 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c79_2 : Norm Batch Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 79 st. 2") Text.c79_2 []

/-- čl. 79 st. 1 tač. c, a duty with its exceptions čl. 79 st. 2. -/
abbrev n_c79_1_c : Norm Batch Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 79 st. 1 tač. c") Text.c79_1_c [(src "čl. 79 st. 2", fun f => decide (f.ovlastena = true))]

theorem collide_c79_1_e_c79_2 : Collide n_c79_1_e n_c79_2 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 79 st. 1 tač. e only, one under čl. 79 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c79_1_e_c79_2 : GenuineConflictAt n_c79_1_e n_c79_2 ⟨true, true⟩ :=
  ⟨collide_c79_1_e_c79_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 79 st. 1 tač. c and čl. 79 st. 2 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c79_1_c_c79_2 : ∀ s, ¬ Collide n_c79_1_c n_c79_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.Zlms79
