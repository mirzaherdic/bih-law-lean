import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPjs19

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-pjs-19.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH rulebook on applications for entry in the unified system čl. 19 st. 1, 22, 23, 24: the day from which the seven days to deregister run.

* act: Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa, Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26; jurisdiction `fbih`, rank `bylaw`;
  version: 73/09 with the amendments to 86/26.
* situation: The deregistration of a person whose right ended by a decision, by the article of the payer čl. 19 st. 1 names (11: pensioner; 12: unemployed person; 13: benefit recipient, pupil or student; 13a: parent-carer).
* measures: .
* feature `payer` (`pension` (11.), `unemployed` (12.), `cantonal` (13.), `carer` (13a.)): obveznik iz člana (čl. 19 st. 1: "Obveznik uplate doprinosa, iz člana 9. st. 1., 2., 3. i 4. ovog Pravilnika, dužan je da popunjeni obrazac za odjavu osiguranja dostavi najkasnije sa danom prestanka osnova za osiguranje osiguranika, a obveznik uplate doprinosa iz čl. 9a., 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, dužan je da popunjeni obrazac za odjavu osiguranja dostavi u roku od sedam dana od dana prestanka osnova za osiguranje osiguranika.").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the question is which start applies, not whether one does: čl. 19 st. 1 covers every payer listed.
* reading: 'prestanak osnova za osiguranje' (čl. 19) and 'prestanak prava' (čl. 23) are one day: the right to have contributions paid is the ground of the insurance.
* reading: The start days are compared as rules: they can fall on one day in a given case, but nothing makes them do so.
* reading: A parent-carer is left to st. 3 of čl. 24, the special rule against st. 1.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPjs19

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa (Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa",
    gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26", article }

/-- obveznik iz člana (čl. 19 st. 1: "Obveznik uplate doprinosa, iz člana 9. st. 1., 2., 3. i 4. ovog Pravilnika, dužan je da popunjeni obrazac za odjavu osiguranja dostavi najkasnije sa danom prestanka osnova za osiguranje osiguranika, a obveznik uplate doprinosa iz čl. 9a., 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, dužan je da popunjeni obrazac za odjavu osiguranja dostavi u roku od sedam dana od dana prestanka osnova za osiguranje osiguranika."). -/
inductive Payer where
  /-- 11. (čl. 19 st. 1) -/
  | pension
  /-- 12. (čl. 19 st. 1) -/
  | unemployed
  /-- 13. (čl. 19 st. 1) -/
  | cantonal
  /-- 13a. (čl. 19 st. 1) -/
  | carer
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- obveznik iz člana (čl. 19 st. 1: "Obveznik uplate doprinosa, iz člana 9. st. 1., 2., 3. i 4. ovog Pravilnika, dužan je da popunjeni obrazac za odjavu osiguranja dostavi najkasnije sa danom prestanka osnova za osiguranje osiguranika, a obveznik uplate doprinosa iz čl. 9a., 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, dužan je da popunjeni obrazac za odjavu osiguranja dostavi u roku od sedam dana od dana prestanka osnova za osiguranje osiguranika.") -/
  payer : Payer
  deriving DecidableEq, Repr

/-- payer = pension -/
def a0 : Features := ⟨.pension⟩
/-- payer = unemployed -/
def a1 : Features := ⟨.unemployed⟩
/-- payer = cantonal -/
def a2 : Features := ⟨.cantonal⟩
/-- payer = carer -/
def a3 : Features := ⟨.carer⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the day from which the seven days run. -/
inductive Outcome where
  /-- od dana prestanka osnova -/
  | ended
  /-- od dana otpreme rješenja -/
  | dispatch
  /-- od dana donošenja rješenja -/
  | issue
  /-- od dana pravosnažnosti rješenja -/
  | finality
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 19 st. 1, its own conditions: "Obveznik uplate doprinosa, iz člana 9. st. 1., 2., 3. i 4. ovog Pravilnika, dužan je da popunjeni obrazac za odjavu osiguranja dostavi najkasnije sa danom prestanka osnova za osiguranje osiguranika, a obveznik uplate doprinosa iz čl. 9a., 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, dužan je da popunjeni obrazac za odjavu osiguranja dostavi u roku od sedam dana od dana prestanka osnova za osiguranje osiguranika." | "Obveznik uplate doprinosa, iz člana 9. st. 1., 2., 3. i 4. ovog Pravilnika, dužan je da popunjeni obrazac za odjavu osiguranja dostavi najkasnije sa danom prestanka osnova za osiguranje osiguranika, a obveznik uplate doprinosa iz čl. 9a., 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, dužan je da popunjeni obrazac za odjavu osiguranja dostavi u roku od sedam dana od dana prestanka osnova za osiguranje osiguranika." | "Obveznik uplate doprinosa, iz člana 9. st. 1., 2., 3. i 4. ovog Pravilnika, dužan je da popunjeni obrazac za odjavu osiguranja dostavi najkasnije sa danom prestanka osnova za osiguranje osiguranika, a obveznik uplate doprinosa iz čl. 9a., 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, dužan je da popunjeni obrazac za odjavu osiguranja dostavi u roku od sedam dana od dana prestanka osnova za osiguranje osiguranika." | "Obveznik uplate doprinosa, iz člana 9. st. 1., 2., 3. i 4. ovog Pravilnika, dužan je da popunjeni obrazac za odjavu osiguranja dostavi najkasnije sa danom prestanka osnova za osiguranje osiguranika, a obveznik uplate doprinosa iz čl. 9a., 10., 11., 12., 13., 13a. i 14. ovog Pravilnika, dužan je da popunjeni obrazac za odjavu osiguranja dostavi u roku od sedam dana od dana prestanka osnova za osiguranje osiguranika." -/
def c19_1 : FRule Features Outcome :=
  ⟨"čl. 19 st. 1", [⟨fun f => decide (f.payer = .pension), .always⟩, ⟨fun f => decide (f.payer = .unemployed), .always⟩, ⟨fun f => decide (f.payer = .cantonal), .always⟩, ⟨fun f => decide (f.payer = .carer), .always⟩], Outcome.ended⟩
def g19_1 : FRule Features Outcome := c19_1
/-- čl. 22 st. 3, its own conditions: "Odjava osiguranja dostavlja se u roku sedam dana od dana otpreme rješenja o prestanku prava na mirovinu, odnosno prestanku prava na isplatu penzije." -/
def c22_3 : FRule Features Outcome :=
  ⟨"čl. 22 st. 3", [⟨fun f => decide (f.payer = .pension), .always⟩], Outcome.dispatch⟩
def g22_3 : FRule Features Outcome := c22_3
/-- čl. 23 st. 1, its own conditions: "U slučaju prestanka prava na uplatu doprinosa za zdravstveno osiguranje i/ili doprinosa za penzijsko i invalidsko osiguranje nezaposlenom licu za koje je kantonalna služba za zapošljavanje obveznik uplate doprinosa, Federalni zavod za zapošljavanje je dužan u roku od sedam dana od dana prestanka prava dostaviti Poreznoj upravi elektronskim putem odjavu osiguranja ." -/
def c23_1 : FRule Features Outcome :=
  ⟨"čl. 23 st. 1", [⟨fun f => decide (f.payer = .unemployed), .always⟩], Outcome.ended⟩
def g23_1 : FRule Features Outcome := c23_1
/-- čl. 24 st. 1, its own conditions: "Organ uprave kantona nadležan za poslove socijalne i dječje zaštite, odnosno Centar za socijalni rad kada, u skladu sa zakonom, prestane uplaćivati doprinose korisniku naknade za kojeg je obveznik uplate doprinosa, dužan je o tome obavijestiti Poreznu upravu. Odjava osiguranja za korisnika naknade dostavlja se elektronskim putem u roku od sedam dana od dana donošenja rješenja organa uprave kantona nadležnog za poslove socijalne i dječje zaštite, odnosno Centra za socijalni rad." -/
def c24_1 : FRule Features Outcome :=
  ⟨"čl. 24 st. 1", [⟨fun f => decide (f.payer = .cantonal), .always⟩], Outcome.issue⟩
def g24_1 : FRule Features Outcome := c24_1
/-- čl. 24 st. 2, its own conditions: "Organ uprave kantona nadležan za obrazovanje kada, u skladu sa zakonom, prestane uplaćivati doprinose za učenike, odnosno studente koji nisu osigurani po drugom osnovu, a za koje je obveznik uplate doprinosa, dužan je o tome obavijestiti Poreznu upravu. Odjava osiguranja za učenike i studente dostavlja se elektronskim putem u roku od sedam dana od dana donošenja rješenja organa uprave kantona nadležnog za obrazovanje." -/
def c24_2 : FRule Features Outcome :=
  ⟨"čl. 24 st. 2", [⟨fun f => decide (f.payer = .cantonal), .always⟩], Outcome.issue⟩
def g24_2 : FRule Features Outcome := c24_2
/-- čl. 24 st. 3, its own conditions: "Centar za socijalni rad, odnosno općinska služba za socijalnu zaštitu, podnosi odjavu osiguranja za roditelja njegovatelja, u roku od sedam dana od dana pravosnažnosti rješenja o prestanku prava na naknadu i uplatu pripadajućih doprinosa." -/
def c24_3 : FRule Features Outcome :=
  ⟨"čl. 24 st. 3", [⟨fun f => decide (f.payer = .carer), .always⟩], Outcome.finality⟩
def g24_3 : FRule Features Outcome := c24_3

def rules : List (FRule Features Outcome) :=
  [g19_1, g22_3, g23_1, g24_1, g24_2, g24_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([], "čl. 19 st. 1", "čl. 22 st. 3"),
      ([], "čl. 22 st. 3", "čl. 19 st. 1")] := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 19 st. 1", "čl. 24 st. 1"),
      ([], "čl. 19 st. 1", "čl. 24 st. 2"),
      ([], "čl. 24 st. 1", "čl. 19 st. 1"),
      ([], "čl. 24 st. 2", "čl. 19 st. 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 19 st. 1", "čl. 24 st. 3"),
      ([], "čl. 24 st. 3", "čl. 19 st. 1")] := by decide

theorem text_reach_c19_1 : Text.g19_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c22_3 : Text.g22_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c23_1 : Text.g23_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g23_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c24_1 : Text.g24_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g24_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c24_2 : Text.g24_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g24_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c24_3 : Text.g24_3.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g24_3.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The deregistration of a person whose right ended by a decision, by the article of the payer čl. 19 st. 1 names (11: pensioner; 12: unemployed person; 13: benefit recipient, pupil or student; 13a: parent-carer). -/
structure Exit where
  /-- obveznik iz člana -/
  payer : Payer
  deriving DecidableEq, Repr

/-- The measures of a `Exit`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Exit where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.pension⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Exit`. -/
def feat (s : Exit) : Features := ⟨s.payer⟩

/-- čl. 19 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c19_1 : Norm Exit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 19 st. 1") Text.c19_1 []

/-- čl. 22 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c22_3 : Norm Exit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 22 st. 3") Text.c22_3 []

/-- čl. 24 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c24_1 : Norm Exit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 24 st. 1") Text.c24_1 []

/-- čl. 24 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c24_2 : Norm Exit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 24 st. 2") Text.c24_2 []

/-- čl. 24 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c24_3 : Norm Exit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 24 st. 3") Text.c24_3 []

theorem collide_c19_1_c22_3 : Collide n_c19_1 n_c22_3 ⟨.pension⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 22 st. 3 is strictly narrower than čl. 19 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c19_1_c22_3 : Settled n_c22_3 n_c19_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.unemployed⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c19_1_c22_3 : ¬ GenuineConflict n_c19_1 n_c22_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c19_1_c22_3)

theorem collide_c19_1_c24_1 : Collide n_c19_1 n_c24_1 ⟨.cantonal⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 24 st. 1 is strictly narrower than čl. 19 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c19_1_c24_1 : Settled n_c24_1 n_c19_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.pension⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c19_1_c24_1 : ¬ GenuineConflict n_c19_1 n_c24_1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c19_1_c24_1)

theorem collide_c19_1_c24_2 : Collide n_c19_1 n_c24_2 ⟨.cantonal⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 24 st. 2 is strictly narrower than čl. 19 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c19_1_c24_2 : Settled n_c24_2 n_c19_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.pension⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c19_1_c24_2 : ¬ GenuineConflict n_c19_1 n_c24_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c19_1_c24_2)

theorem collide_c19_1_c24_3 : Collide n_c19_1 n_c24_3 ⟨.carer⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 24 st. 3 is strictly narrower than čl. 19 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c19_1_c24_3 : Settled n_c24_3 n_c19_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.pension⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c19_1_c24_3 : ¬ GenuineConflict n_c19_1 n_c24_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c19_1_c24_3)

end BihLaw.Discovery.FbihPjs19
