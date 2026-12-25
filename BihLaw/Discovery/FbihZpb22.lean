import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZpb22

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zpb-22.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o pravima branilaca čl. 22 st. 2, 4, 6: the family benefit of both parents of a killed veteran, by whether the veteran was married and which parents have other income.

* act: Zakon o pravima branilaca i članova njihovih porodica, Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26; jurisdiction `fbih`, rank `law`;
  version: the corpus text of 33/04 with every change to 6/26 applied (not an official consolidated text; čl. 22 st. 5 and 6 as 29/22 čl. 11 replaced them).
* situation: Both parents of a killed veteran use the family benefit (porodična invalidnina), by whether the veteran was married (čl. 22 st. 2 against st. 3 and 5) and which of the parents have other monthly income (st. 4, 5). Left out for every rule alike: one parent alone (st. 1, 3, 5) and the married veteran without descendants of st. 7.
* measures: .
* feature `ozenjen` (yes/no): ženjeni poginuli branilac (čl. 22 st. 5: "Za jednog roditelja ženjenog poginulog branioca, koji nema drugih prihoda").
* feature `prihodi` (`oba` (oba roditelja koji imaju druge mjesečne prihode), `jedan` (jednog roditelja ženjenog poginulog branioca koji ostvaruje druge mjesečne prihode), `nijedan` (koji nema drugih prihoda)): drugi mjesečni prihodi roditelja (čl. 22 st. 4: "oba roditelja koji imaju druge mjesečne prihode").
* the search runs once per feature assignment (6, `assignments`), each a threshold grid.
* gap domain: every pair of parents who both use the benefit čl. 20 st. 1 item 3 gives them (čl. 20 st. 1 tač. 3: "roditelji i usvojioci imaju pravo na porodičnu invalidninu").
* reading: Čl. 22 st. 4 is read on its own words: it names no married veteran, unlike st. 3 and 5. Read as going on from st. 3 (parents of a married veteran only), it does not meet st. 2.
* reading: 'Pod uslovima iz stava (5)' takes over both conditions of st. 5: a married veteran and no other income of either parent.
* reading: The value 'jedan' is one parent of the two with other income while both use the benefit; the words are those of st. 3 on that parent.
* not modelled (unsupported): čl. 22 st. 7, "roditeljima ženjenog poginulog, umrlog ili nestalog branioca iza kojeg nije ostalo potomstvo": an express exception ('izuzetno') that sends to st. 1 or 2; its cases are left out of the situation.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZpb22

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o pravima branilaca i članova njihovih porodica (Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica",
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article }

/-- drugi mjesečni prihodi roditelja (čl. 22 st. 4: "oba roditelja koji imaju druge mjesečne prihode"). -/
inductive ParentsIncome where
  /-- oba roditelja koji imaju druge mjesečne prihode (čl. 22 st. 4) -/
  | oba
  /-- jednog roditelja ženjenog poginulog branioca koji ostvaruje druge mjesečne prihode (čl. 22 st. 3) -/
  | jedan
  /-- koji nema drugih prihoda (čl. 22 st. 5) -/
  | nijedan
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- ženjeni poginuli branilac (čl. 22 st. 5: "Za jednog roditelja ženjenog poginulog branioca, koji nema drugih prihoda") -/
  ozenjen : Bool
  /-- drugi mjesečni prihodi roditelja (čl. 22 st. 4: "oba roditelja koji imaju druge mjesečne prihode") -/
  prihodi : ParentsIncome
  deriving DecidableEq, Repr

/-- ozenjen = false, prihodi = oba -/
def a0 : Features := ⟨false, .oba⟩
/-- ozenjen = false, prihodi = jedan -/
def a1 : Features := ⟨false, .jedan⟩
/-- ozenjen = false, prihodi = nijedan -/
def a2 : Features := ⟨false, .nijedan⟩
/-- ozenjen = true, prihodi = oba -/
def a3 : Features := ⟨true, .oba⟩
/-- ozenjen = true, prihodi = jedan -/
def a4 : Features := ⟨true, .jedan⟩
/-- ozenjen = true, prihodi = nijedan -/
def a5 : Features := ⟨true, .nijedan⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the family benefit of the two parents together, as a share of the base of čl. 12 st. 2. -/
inductive Outcome where
  /-- 50% od osnovice -/
  | pedeset
  /-- 15% od osnovice -/
  | petnaest
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 22 st. 2, its own conditions: "Ukoliko porodičnu invalidninu koriste oba roditelja neženjenog poginulog branioca, porodična invalidnina iznosi 50% od osnovice." -/
def c22_2 : FRule Features Outcome :=
  ⟨"čl. 22 st. 2", [⟨fun f => decide (f.ozenjen = false), .always⟩], Outcome.pedeset⟩
def g22_2 : FRule Features Outcome := c22_2
/-- čl. 22 st. 4, its own conditions: "Ukoliko porodičnu invalidninu koriste oba roditelja koji imaju druge mjesečne prihode, porodična invalidnina iznosi 15% od osnovice." -/
def c22_4 : FRule Features Outcome :=
  ⟨"čl. 22 st. 4", [⟨fun f => decide (f.prihodi = .oba), .always⟩], Outcome.petnaest⟩
def g22_4 : FRule Features Outcome := c22_4
/-- čl. 22 st. 6, its own conditions: "Ukoliko porodičnu invalidninu koriste oba roditelja pod uslovima iz stava (5) ovog člana, porodična invalidnina iznosi 50% od osnovice." -/
def c22_6 : FRule Features Outcome :=
  ⟨"čl. 22 st. 6", [⟨fun f => decide (f.ozenjen = true) && decide (f.prihodi = .nijedan), .always⟩], Outcome.pedeset⟩
def g22_6 : FRule Features Outcome := c22_6

def rules : List (FRule Features Outcome) :=
  [g22_2, g22_4, g22_6]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every pair of parents who both use the benefit čl. 20 st. 1 item 3 gives them. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([], "čl. 22 st. 2", "čl. 22 st. 4"),
      ([], "čl. 22 st. 4", "čl. 22 st. 2")] := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text, a4: values of the domain with no outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .found [[]] := by decide

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

theorem text_reach_c22_2 : Text.g22_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c22_4 : Text.g22_4.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_4.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c22_6 : Text.g22_6.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_6.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- Both parents of a killed veteran use the family benefit (porodična invalidnina), by whether the veteran was married (čl. 22 st. 2 against st. 3 and 5) and which of the parents have other monthly income (st. 4, 5). Left out for every rule alike: one parent alone (st. 1, 3, 5) and the married veteran without descendants of st. 7. -/
structure ParentsBenefit where
  /-- ženjeni poginuli branilac -/
  ozenjen : Bool
  /-- drugi mjesečni prihodi roditelja -/
  prihodi : ParentsIncome
  deriving DecidableEq, Repr

/-- The measures of a `ParentsBenefit`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading ParentsBenefit where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, .oba⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `ParentsBenefit`. -/
def feat (s : ParentsBenefit) : Features := ⟨s.ozenjen, s.prihodi⟩

/-- čl. 22 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c22_2 : Norm ParentsBenefit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 22 st. 2") Text.c22_2 []

/-- čl. 22 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c22_4 : Norm ParentsBenefit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 22 st. 4") Text.c22_4 []

theorem collide_c22_2_c22_4 : Collide n_c22_2 n_c22_4 ⟨false, .oba⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 22 st. 2 only, one under čl. 22 st. 4 only): no
priority rule settles the collision. -/
theorem genuine_c22_2_c22_4 : GenuineConflictAt n_c22_2 n_c22_4 ⟨false, .oba⟩ :=
  ⟨collide_c22_2_c22_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, .jedan⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, .oba⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihZpb22
