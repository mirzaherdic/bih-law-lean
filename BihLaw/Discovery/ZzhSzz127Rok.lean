import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhSzz127Rok

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-szz-127-rok.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

West Herzegovina Zakon o socijalnoj zaštiti čl. 32, 127, 167: how soon a beneficiary reports a change, by the benefit.

* act: Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom, Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26; jurisdiction `canton-zapadnohercegovacki`, rank `law`;
  version: the corpus text of 16/01 with the amendments to 8/26 applied.
* situation: A change that bears on a right already in use, by the benefit the person draws.
* measures: .
* feature `benefit` (`permanent` (stalnu novčanu potporu), `otherSocial` (socijalne skrbi), `civilVictim` (Korisnici prava)): the benefit the person draws (čl. 127: "Korisnik socijalne skrbi").
* the search runs once per feature assignment (3, `assignments`), each a threshold grid.
* gap domain: every change that bears on a right in use under chapters II and III (čl. 127: "svaku promjenu koja je od utjecaja za ostvarivanje određenog prava").
* reading: The period is the outcome, not a threshold. 'Korisnik socijalne skrbi' (čl. 127) is every beneficiary of chapter II, so also one who draws the permanent cash support (čl. 32): the two rules overlap there, and čl. 32 is the narrower one.
* reading: 'Korisnici prava' in čl. 167, in the chapter on civilian victims of war, are the beneficiaries of that chapter (čl. 132 st. 1).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhSzz127Rok

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom (Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26", article }

/-- the benefit the person draws (čl. 127: "Korisnik socijalne skrbi"). -/
inductive Benefit where
  /-- stalnu novčanu potporu (čl. 32 st. 1) -/
  | permanent
  /-- socijalne skrbi (čl. 127) -/
  | otherSocial
  /-- Korisnici prava (čl. 167) -/
  | civilVictim
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the benefit the person draws (čl. 127: "Korisnik socijalne skrbi") -/
  benefit : Benefit
  deriving DecidableEq, Repr

/-- benefit = permanent -/
def a0 : Features := ⟨.permanent⟩
/-- benefit = otherSocial -/
def a1 : Features := ⟨.otherSocial⟩
/-- benefit = civilVictim -/
def a2 : Features := ⟨.civilVictim⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the period for reporting the change. -/
inductive Outcome where
  /-- 8 dana -/
  | d8
  /-- 15 dana -/
  | d15
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 32 st. 1, its own conditions: "ostvaruje stalnu novčanu potporu dužan je u roku od 8 dana prijaviti nadležnom centru za socijalni rad svaku promjenu" -/
def c32_1 : FRule Features Outcome :=
  ⟨"čl. 32 st. 1", [⟨fun f => decide (f.benefit = .permanent), .always⟩], Outcome.d8⟩
def g32_1 : FRule Features Outcome := c32_1
/-- čl. 127, its own conditions: "Korisnik socijalne skrbi dužan je u roku od 15 dana prijaviti svaku promjenu koja je od utjecaja za ostvarivanje određenog prava." | "Korisnik socijalne skrbi dužan je u roku od 15 dana prijaviti svaku promjenu koja je od utjecaja za ostvarivanje određenog prava." -/
def c127 : FRule Features Outcome :=
  ⟨"čl. 127", [⟨fun f => decide (f.benefit = .otherSocial), .always⟩, ⟨fun f => decide (f.benefit = .permanent), .always⟩], Outcome.d15⟩
def g127 : FRule Features Outcome := c127
/-- čl. 167, its own conditions: "Korisnici prava dužni su u roku od 15 dana od dana nastale promjene prijaviti nadležnom tijelu svaku promjenu od utjecaja na gubitak prava ili smanjenje obima tog prava." -/
def c167 : FRule Features Outcome :=
  ⟨"čl. 167", [⟨fun f => decide (f.benefit = .civilVictim), .always⟩], Outcome.d15⟩
def g167 : FRule Features Outcome := c167

def rules : List (FRule Features Outcome) :=
  [g32_1, g127, g167]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every change that bears on a right in use under chapters II and III. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([], "čl. 32 st. 1", "čl. 127"),
      ([], "čl. 127", "čl. 32 st. 1")] := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c32_1 : Text.g32_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g32_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c127 : Text.g127.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g127.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c167 : Text.g167.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g167.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A change that bears on a right already in use, by the benefit the person draws. -/
structure Change where
  /-- the benefit the person draws -/
  benefit : Benefit
  deriving DecidableEq, Repr

/-- The measures of a `Change`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Change where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.permanent⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Change`. -/
def feat (s : Change) : Features := ⟨s.benefit⟩

/-- čl. 32 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c32_1 : Norm Change Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 32 st. 1") Text.c32_1 []

/-- čl. 127, a duty with no exception written elsewhere. -/
abbrev n_c127 : Norm Change Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 127") Text.c127 []

theorem collide_c32_1_c127 : Collide n_c32_1 n_c127 ⟨.permanent⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 32 st. 1 is strictly narrower than čl. 127 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c32_1_c127 : Settled n_c32_1 n_c127 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.otherSocial⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c32_1_c127 : ¬ GenuineConflict n_c32_1 n_c127 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c32_1_c127)

end BihLaw.Discovery.ZzhSzz127Rok
