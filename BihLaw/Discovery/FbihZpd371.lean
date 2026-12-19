import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZpd371

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zpd-37-1.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o porezu na dohodak čl. 37 st. 1, 2 and 7: where income tax on salary is paid, by the taxpayer's residence category (čl. 2 st. 3, čl. 2 st. 4), foreign nationality and income from several different sources.

* act: Zakon o porezu na dohodak, Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13; jurisdiction `fbih`, rank `law`;
  version: the corpus text (the Tax Administration's unofficial consolidation compared with and corrected to the Government register's texts of 10/08 … 65/13, MH-291; not an official consolidated text).
* situation: The income tax on one taxpayer's income from employment (nesamostalna djelatnost, čl. 4 tač. 1) for one tax period, by four yes/no facts: the taxpayer is a resident under čl. 2 st. 3, a resident under čl. 2 st. 4, a foreign national (čl. 37 st. 2), and the tax stems from income from several different sources (čl. 37 st. 7). Restricted to income from employment, for every rule alike; the other kinds are in fbih-zpd-37-2. Independent here; which combinations occur is read by hand.
* measures: .
* feature `rez23` (yes/no): rezident Federacije iz čl. 2 st. 3 (čl. 2 st. 3: "Rezidentom Federacije, u smislu ovog Zakona, smatra se fizičko lice koje").
* feature `rez24` (yes/no): rezident Federacije iz čl. 2 st. 4 (čl. 2 st. 4: "Izuzetno, rezidentima Federacije smatraju se i").
* feature `stranac` (yes/no): strani državljanin (čl. 37 st. 2: "strani državljani").
* feature `vise` (yes/no): porez potiče od prihoda ostvarenih iz više različitih izvora (čl. 37 st. 7: "prihoda ostvarenih iz više različitih izvora").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* no gap search: čl. 37 does not say it gives a place for every tax (čl. 36 st. 1 refers to 'mjestu plaćanja poreza na dohodak utvrđenom u članu 37.'); a non-resident who is not a foreign national (a citizen of Bosnia and Herzegovina resident in the RS or Brčko working for an employer seated outside the Federation, čl. 2 st. 1 tač. 3) is named by none of st. 1 and 2 and is read by hand in the record.
* reading: The outcomes are places of payment, read as exclusive (Outcomes.exact): one tax is paid at one place. The place names are kept apart as the text writes them, so two names that point to the same office in a given case (the place of residence and the employer's seat in one municipality) still count as different.
* reading: St. 2's 'rezidenti Federacije iz člana 2. stav (4) ovoga Zakona i strani državljani' are two groups, each on its own (written as `or`); 'sjedište poslodavca, odnosno isplatioca naknade za rad' is one place (the employer's, or for pay not from an employer the payer's seat).
* reading: The categories are yes/no features, not one category, because the question is whether st. 1 and st. 2 reach one taxpayer twice: a foreign national resident under čl. 2 st. 3 (183 days' stay), and a person resident in the RS or Brčko working for a Federation employer who also stays 183 days in the Federation (čl. 2 st. 3 tač. 2 and st. 4). Each such collision is reread with čl. 2 st. 4 ('Izuzetno … i') and the Pravilnik o primjeni čl. 28 st. 4 ('Ukoliko porezni obveznik nema prebivalište u Federaciji, uplata akontacije … vrši se prema sjedištu poslodavca').
* reading: St. 7 ('Porez na dohodak koji potiče od prihoda ostvarenih iz više različitih izvora') is written as one rule on the feature 'vise' with no other condition; whether it governs the tax the other paragraphs name (the tax 'utvrđen u skladu sa članom 27.' or 'sa čl. 29., 30. i 31.', withheld or paid in advance during the period) or only the tax on the income of several sources assessed in the annual return (čl. 35, 36) is read by hand for each raw collision.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZpd371

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o porezu na dohodak (Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 10/08, 9/10, 44/11, 7/13, 65/13", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- rezident Federacije iz čl. 2 st. 3 (čl. 2 st. 3: "Rezidentom Federacije, u smislu ovog Zakona, smatra se fizičko lice koje") -/
  rez23 : Bool
  /-- rezident Federacije iz čl. 2 st. 4 (čl. 2 st. 4: "Izuzetno, rezidentima Federacije smatraju se i") -/
  rez24 : Bool
  /-- strani državljanin (čl. 37 st. 2: "strani državljani") -/
  stranac : Bool
  /-- porez potiče od prihoda ostvarenih iz više različitih izvora (čl. 37 st. 7: "prihoda ostvarenih iz više različitih izvora") -/
  vise : Bool
  deriving DecidableEq, Repr

/-- rez23 = false, rez24 = false, stranac = false, vise = false -/
def a0 : Features := ⟨false, false, false, false⟩
/-- rez23 = false, rez24 = false, stranac = false, vise = true -/
def a1 : Features := ⟨false, false, false, true⟩
/-- rez23 = false, rez24 = false, stranac = true, vise = false -/
def a2 : Features := ⟨false, false, true, false⟩
/-- rez23 = false, rez24 = false, stranac = true, vise = true -/
def a3 : Features := ⟨false, false, true, true⟩
/-- rez23 = false, rez24 = true, stranac = false, vise = false -/
def a4 : Features := ⟨false, true, false, false⟩
/-- rez23 = false, rez24 = true, stranac = false, vise = true -/
def a5 : Features := ⟨false, true, false, true⟩
/-- rez23 = false, rez24 = true, stranac = true, vise = false -/
def a6 : Features := ⟨false, true, true, false⟩
/-- rez23 = false, rez24 = true, stranac = true, vise = true -/
def a7 : Features := ⟨false, true, true, true⟩
/-- rez23 = true, rez24 = false, stranac = false, vise = false -/
def a8 : Features := ⟨true, false, false, false⟩
/-- rez23 = true, rez24 = false, stranac = false, vise = true -/
def a9 : Features := ⟨true, false, false, true⟩
/-- rez23 = true, rez24 = false, stranac = true, vise = false -/
def a10 : Features := ⟨true, false, true, false⟩
/-- rez23 = true, rez24 = false, stranac = true, vise = true -/
def a11 : Features := ⟨true, false, true, true⟩
/-- rez23 = true, rez24 = true, stranac = false, vise = false -/
def a12 : Features := ⟨true, true, false, false⟩
/-- rez23 = true, rez24 = true, stranac = false, vise = true -/
def a13 : Features := ⟨true, true, false, true⟩
/-- rez23 = true, rez24 = true, stranac = true, vise = false -/
def a14 : Features := ⟨true, true, true, false⟩
/-- rez23 = true, rez24 = true, stranac = true, vise = true -/
def a15 : Features := ⟨true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- the place by which the income tax on the salary is paid (čl. 37). -/
inductive Outcome where
  /-- prema mjestu prebivališta -/
  | prebivaliste
  /-- sjedište poslodavca -/
  | sjediste
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 37 st. 1, its own conditions: "Porez na dohodak od nesamostalne djelatnosti koji ostvare rezidenti iz člana 2. stav (3) ovoga Zakona, a koji je utvrđen u skladu sa članom 27. ovog Zakona, plaća se prema mjestu prebivališta poreznog obveznika." -/
def c37_1 : FRule Features Outcome :=
  ⟨"čl. 37 st. 1", [⟨fun f => decide (f.rez23 = true), .always⟩], Outcome.prebivaliste⟩
def g37_1 : FRule Features Outcome := c37_1
/-- čl. 37 st. 2, its own conditions: "Porez na dohodak od nesamostalne djelatnosti koji ostvare rezidenti Federacije iz člana 2. stav (4) ovoga Zakona i strani državljani, a koji je utvrđen u skladu sa članom 27. ovog Zakona, plaća se prema mjestu gdje se nalazi sjedište poslodavca, odnosno isplatioca naknade za rad." | "Porez na dohodak od nesamostalne djelatnosti koji ostvare rezidenti Federacije iz člana 2. stav (4) ovoga Zakona i strani državljani, a koji je utvrđen u skladu sa članom 27. ovog Zakona, plaća se prema mjestu gdje se nalazi sjedište poslodavca, odnosno isplatioca naknade za rad." -/
def c37_2 : FRule Features Outcome :=
  ⟨"čl. 37 st. 2", [⟨fun f => decide (f.rez24 = true), .always⟩, ⟨fun f => decide (f.stranac = true), .always⟩], Outcome.sjediste⟩
def g37_2 : FRule Features Outcome := c37_2
/-- čl. 37 st. 7, its own conditions: "Porez na dohodak koji potiče od prihoda ostvarenih iz više različitih izvora plaća se prema mjestu prebivališta poreznog obveznika." -/
def c37_7 : FRule Features Outcome :=
  ⟨"čl. 37 st. 7", [⟨fun f => decide (f.vise = true), .always⟩], Outcome.prebivaliste⟩
def g37_7 : FRule Features Outcome := c37_7

def rules : List (FRule Features Outcome) :=
  [g37_1, g37_2, g37_7]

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
    .found [([], "čl. 37 st. 2", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 2")] := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 37 st. 2", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 2")] := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 37 st. 2", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 2")] := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 37 st. 1", "čl. 37 st. 2"),
      ([], "čl. 37 st. 2", "čl. 37 st. 1")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 37 st. 1", "čl. 37 st. 2"),
      ([], "čl. 37 st. 2", "čl. 37 st. 1"),
      ([], "čl. 37 st. 2", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 2")] := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([], "čl. 37 st. 1", "čl. 37 st. 2"),
      ([], "čl. 37 st. 2", "čl. 37 st. 1")] := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 37 st. 1", "čl. 37 st. 2"),
      ([], "čl. 37 st. 2", "čl. 37 st. 1"),
      ([], "čl. 37 st. 2", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 2")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 37 st. 1", "čl. 37 st. 2"),
      ([], "čl. 37 st. 2", "čl. 37 st. 1")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 37 st. 1", "čl. 37 st. 2"),
      ([], "čl. 37 st. 2", "čl. 37 st. 1"),
      ([], "čl. 37 st. 2", "čl. 37 st. 7"),
      ([], "čl. 37 st. 7", "čl. 37 st. 2")] := by decide

theorem text_reach_c37_1 : Text.g37_1.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_1.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c37_2 : Text.g37_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c37_7 : Text.g37_7.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_7.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The income tax on one taxpayer's income from employment (nesamostalna djelatnost, čl. 4 tač. 1) for one tax period, by four yes/no facts: the taxpayer is a resident under čl. 2 st. 3, a resident under čl. 2 st. 4, a foreign national (čl. 37 st. 2), and the tax stems from income from several different sources (čl. 37 st. 7). Restricted to income from employment, for every rule alike; the other kinds are in fbih-zpd-37-2. Independent here; which combinations occur is read by hand. -/
structure SalaryTax where
  /-- rezident Federacije iz čl. 2 st. 3 -/
  rez23 : Bool
  /-- rezident Federacije iz čl. 2 st. 4 -/
  rez24 : Bool
  /-- strani državljanin -/
  stranac : Bool
  /-- porez potiče od prihoda ostvarenih iz više različitih izvora -/
  vise : Bool
  deriving DecidableEq, Repr

/-- The measures of a `SalaryTax`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading SalaryTax where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `SalaryTax`. -/
def feat (s : SalaryTax) : Features := ⟨s.rez23, s.rez24, s.stranac, s.vise⟩

/-- čl. 37 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c37_2 : Norm SalaryTax Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 37 st. 2") Text.c37_2 []

/-- čl. 37 st. 7, a duty with no exception written elsewhere. -/
abbrev n_c37_7 : Norm SalaryTax Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 37 st. 7") Text.c37_7 []

/-- čl. 37 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c37_1 : Norm SalaryTax Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 37 st. 1") Text.c37_1 []

theorem collide_c37_2_c37_7 : Collide n_c37_2 n_c37_7 ⟨false, false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 37 st. 2 only, one under čl. 37 st. 7 only): no
priority rule settles the collision. -/
theorem genuine_c37_2_c37_7 : GenuineConflictAt n_c37_2 n_c37_7 ⟨false, false, true, true⟩ :=
  ⟨collide_c37_2_c37_7, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c37_1_c37_2 : Collide n_c37_1 n_c37_2 ⟨true, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 37 st. 1 only, one under čl. 37 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c37_1_c37_2 : GenuineConflictAt n_c37_1 n_c37_2 ⟨true, false, true, false⟩ :=
  ⟨collide_c37_1_c37_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihZpd371
