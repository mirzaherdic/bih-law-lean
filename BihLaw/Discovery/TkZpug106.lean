import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZpug106

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zpug-106.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

TK Zakon o prostornom uređenju i građenju čl. 93 st. 7 and čl. 106 st. 4: whether the main design of a building must be audited, by whether the Ministry issues its building permit, whether it is an auxiliary building, a residential building up to 300 m2 or a simple agricultural building up to 400 m2.

* act: Zakon o prostornom uređenju i građenju, Službene novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23, 7/26; jurisdiction `canton-tuzlanski`, rank `law`;
  version: the corpus text of 6/11 with the eight amending laws applied (not an official consolidated text; čl. 93 st. 7 is 6/11 text; čl. 106 st. 4 with 'pomoćne objekte' as 20/23 čl. 12 inserted it, in force 29. 12. 2023).
* situation: The main (or execution) design of a building for which a building permit is to be issued, by whether the Ministry issues the permit (čl. 62 st. 2, čl. 112), whether the building is an auxiliary building (pomoćni objekt, čl. 2 tač. 43), whether it is a residential building of developed gross area up to 300 m2, and whether it is a simple agricultural building of developed gross area up to 400 m2.
* measures: .
* feature `ministarstvo` (yes/no): odobrenje za građenje izdaje Ministarstvo (čl. 93 st. 7: "projekti za koje odobrenje za građenje izdaje Ministarstvo").
* feature `pomocni` (yes/no): pomoćni objekt (čl. 106 st. 4: "pomoćne objekte").
* feature `stambeni300` (yes/no): stambeni objekt razvijene bruto površine do 300 m2 (čl. 106 st. 4: "stambene objekte razvijene bruto površine do 300 m2").
* feature `poljoprivredni400` (yes/no): jednostavni poljoprivredni objekt razvijene bruto površine do 400 m2 (čl. 106 st. 4: "jednostavne poljoprivredne objekte razvijene bruto površine do 400 m2").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* no gap search: čl. 93 st. 7 and čl. 106 st. 4 each list some designs; neither names a domain of designs it undertakes to decide in full (a design of a kind čl. 93 st. 7 does not list and čl. 106 st. 4 does not exempt is simply not named), so a gap search would only list designs neither provision mentions.
* reading: Every situation is the main or execution design of a building for which a building permit is to be issued (the subject of both paragraphs: 'glavni i izvedbeni projekti', 'Revizija glavnog, odnosno izvedbenog projekta'); designs of the works of čl. 109 st. 1, which need no building permit, are outside the situation type (see outside).
* reading: Whether the Ministry issues the permit is a yes/no feature: the Ministry issues it where it set the preconditions (čl. 112 with čl. 62 st. 2), otherwise the city or municipal service does.
* reading: 'Pomoćni objekt' is read with the definition the same 20/23 inserted (čl. 2 tač. 43: 'Pomoćni objekti (garaže, ljetne kuhinje, ostave i slično) su građevine koje posredno služe određenoj djelatnosti ili namjeni'); nothing in čl. 106 st. 4 limits it by area or by the authority that issues the permit. The areas are yes/no features: m2 is not a unit the grid takes, and both paragraphs name the same two bounds (300 m2 residential, 400 m2 simple agricultural), so no unit is converted and the bounds enter as the words of each paragraph.
* reading: The features are independent: an auxiliary building may be one whose permit the Ministry issues (for instance in the road belt of a main road outside the urban area, čl. 62 st. 2 indent 4, or one the Government finances in full, the last indent), and the residential and agricultural features are false for it unless it is one of those buildings itself.
* reading: The outcomes exclude each other for one design (Outcomes.exact): čl. 93 st. 7 makes the design subject to audit ('podliježu', a duty); čl. 106 st. 4 says the audit is not needed ('nije potrebna', a permission to proceed without it, on which čl. 113 st. 2 fourth indent and čl. 115 st. 4 rely).
* reading: Neither paragraph names the other: čl. 93 st. 7 lists its own exceptions ('izuzev …') and 20/23 added 'pomoćne objekte' only to čl. 106 st. 4; čl. 106 st. 4 does not say 'izuzetno od člana 93.'. Both are provisions of one act, which posterior does not order (docs/method/formalizing.md).
* not modelled (unsupported): čl. 93 st. 7, "svi glavni i izvedbeni projekti stambenih i stambeno-poslovnih objekata, javnih objekata, poslovnih i privrednih objekata": whether an auxiliary building that serves a business or production building (a storage of a factory) is itself a 'poslovni ili privredni objekat' is a reading the text does not settle; only the Ministry branch, which names the permit authority and not the kind of building, is put on the grid.
* not modelled (unsupported): čl. 106 st. 4, "građevinama i zahvatima u prostoru koji su definirani člankom 109. stavak (1) ovog zakona": the works of čl. 109 st. 1 need no building permit (čl. 108 st. 1), so no design of theirs is one 'za koje odobrenje za građenje izdaje Ministarstvo'; they are outside the situation type.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZpug106

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prostornom uređenju i građenju (Službene novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23, 7/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23, 7/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- odobrenje za građenje izdaje Ministarstvo (čl. 93 st. 7: "projekti za koje odobrenje za građenje izdaje Ministarstvo") -/
  ministarstvo : Bool
  /-- pomoćni objekt (čl. 106 st. 4: "pomoćne objekte") -/
  pomocni : Bool
  /-- stambeni objekt razvijene bruto površine do 300 m2 (čl. 106 st. 4: "stambene objekte razvijene bruto površine do 300 m2") -/
  stambeni300 : Bool
  /-- jednostavni poljoprivredni objekt razvijene bruto površine do 400 m2 (čl. 106 st. 4: "jednostavne poljoprivredne objekte razvijene bruto površine do 400 m2") -/
  poljoprivredni400 : Bool
  deriving DecidableEq, Repr

/-- ministarstvo = false, pomocni = false, stambeni300 = false, poljoprivredni400 = false -/
def a0 : Features := ⟨false, false, false, false⟩
/-- ministarstvo = false, pomocni = false, stambeni300 = false, poljoprivredni400 = true -/
def a1 : Features := ⟨false, false, false, true⟩
/-- ministarstvo = false, pomocni = false, stambeni300 = true, poljoprivredni400 = false -/
def a2 : Features := ⟨false, false, true, false⟩
/-- ministarstvo = false, pomocni = false, stambeni300 = true, poljoprivredni400 = true -/
def a3 : Features := ⟨false, false, true, true⟩
/-- ministarstvo = false, pomocni = true, stambeni300 = false, poljoprivredni400 = false -/
def a4 : Features := ⟨false, true, false, false⟩
/-- ministarstvo = false, pomocni = true, stambeni300 = false, poljoprivredni400 = true -/
def a5 : Features := ⟨false, true, false, true⟩
/-- ministarstvo = false, pomocni = true, stambeni300 = true, poljoprivredni400 = false -/
def a6 : Features := ⟨false, true, true, false⟩
/-- ministarstvo = false, pomocni = true, stambeni300 = true, poljoprivredni400 = true -/
def a7 : Features := ⟨false, true, true, true⟩
/-- ministarstvo = true, pomocni = false, stambeni300 = false, poljoprivredni400 = false -/
def a8 : Features := ⟨true, false, false, false⟩
/-- ministarstvo = true, pomocni = false, stambeni300 = false, poljoprivredni400 = true -/
def a9 : Features := ⟨true, false, false, true⟩
/-- ministarstvo = true, pomocni = false, stambeni300 = true, poljoprivredni400 = false -/
def a10 : Features := ⟨true, false, true, false⟩
/-- ministarstvo = true, pomocni = false, stambeni300 = true, poljoprivredni400 = true -/
def a11 : Features := ⟨true, false, true, true⟩
/-- ministarstvo = true, pomocni = true, stambeni300 = false, poljoprivredni400 = false -/
def a12 : Features := ⟨true, true, false, false⟩
/-- ministarstvo = true, pomocni = true, stambeni300 = false, poljoprivredni400 = true -/
def a13 : Features := ⟨true, true, false, true⟩
/-- ministarstvo = true, pomocni = true, stambeni300 = true, poljoprivredni400 = false -/
def a14 : Features := ⟨true, true, true, false⟩
/-- ministarstvo = true, pomocni = true, stambeni300 = true, poljoprivredni400 = true -/
def a15 : Features := ⟨true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- whether the main design is subject to audit (revizija) or the audit is not needed. -/
inductive Outcome where
  /-- podliježu -/
  | revizija
  /-- nije potrebna -/
  | bezRevizije
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 93 st. 7, its own conditions: "Reviziji projekta podliježu svi glavni i izvedbeni projekti stambenih i stambeno-poslovnih objekata, javnih objekata, poslovnih i privrednih objekata, kao i projekti za koje odobrenje za građenje izdaje Ministarstvo, izuzev stambenih objekata razvijene bruto površine do 300m2 i jednostavnih poljoprivrednih objekata razvijene bruto površine do 400 m2" -/
def c93_7 : FRule Features Outcome :=
  ⟨"čl. 93 st. 7", [⟨fun f => decide (f.ministarstvo = true) && decide (f.stambeni300 = false) && decide (f.poljoprivredni400 = false), .always⟩], Outcome.revizija⟩
def g93_7 : FRule Features Outcome := c93_7
/-- čl. 106 st. 4, its own conditions: "Revizija glavnog, odnosno izvedbenog projekta nije potrebna ako se radi o građevinama i zahvatima u prostoru koji su definirani člankom 109. stavak (1) ovog zakona, kao i za stambene objekte razvijene bruto površine do 300 m2, pomoćne objekte i jednostavne poljoprivredne objekte razvijene bruto površine do 400 m2." | "Revizija glavnog, odnosno izvedbenog projekta nije potrebna ako se radi o građevinama i zahvatima u prostoru koji su definirani člankom 109. stavak (1) ovog zakona, kao i za stambene objekte razvijene bruto površine do 300 m2, pomoćne objekte i jednostavne poljoprivredne objekte razvijene bruto površine do 400 m2." | "Revizija glavnog, odnosno izvedbenog projekta nije potrebna ako se radi o građevinama i zahvatima u prostoru koji su definirani člankom 109. stavak (1) ovog zakona, kao i za stambene objekte razvijene bruto površine do 300 m2, pomoćne objekte i jednostavne poljoprivredne objekte razvijene bruto površine do 400 m2." -/
def c106_4 : FRule Features Outcome :=
  ⟨"čl. 106 st. 4", [⟨fun f => decide (f.pomocni = true), .always⟩, ⟨fun f => decide (f.stambeni300 = true), .always⟩, ⟨fun f => decide (f.poljoprivredni400 = true), .always⟩], Outcome.bezRevizije⟩
def g106_4 : FRule Features Outcome := c106_4

def rules : List (FRule Features Outcome) :=
  [g93_7, g106_4]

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

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([], "čl. 93 st. 7", "čl. 106 st. 4"),
      ([], "čl. 106 st. 4", "čl. 93 st. 7")] := by decide

/-- Text, a13: no two rules give different outcomes for any value. -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) = .none := by decide

/-- Text, a14: no two rules give different outcomes for any value. -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) = .none := by decide

/-- Text, a15: no two rules give different outcomes for any value. -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) = .none := by decide

theorem text_reach_c93_7 : Text.g93_7.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g93_7.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c106_4 : Text.g106_4.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g106_4.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The main (or execution) design of a building for which a building permit is to be issued, by whether the Ministry issues the permit (čl. 62 st. 2, čl. 112), whether the building is an auxiliary building (pomoćni objekt, čl. 2 tač. 43), whether it is a residential building of developed gross area up to 300 m2, and whether it is a simple agricultural building of developed gross area up to 400 m2. -/
structure Design where
  /-- odobrenje za građenje izdaje Ministarstvo -/
  ministarstvo : Bool
  /-- pomoćni objekt -/
  pomocni : Bool
  /-- stambeni objekt razvijene bruto površine do 300 m2 -/
  stambeni300 : Bool
  /-- jednostavni poljoprivredni objekt razvijene bruto površine do 400 m2 -/
  poljoprivredni400 : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Design`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Design where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Design`. -/
def feat (s : Design) : Features := ⟨s.ministarstvo, s.pomocni, s.stambeni300, s.poljoprivredni400⟩

/-- čl. 93 st. 7, a duty with no exception written elsewhere. -/
abbrev n_c93_7 : Norm Design Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 93 st. 7") Text.c93_7 []

/-- čl. 106 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c106_4 : Norm Design Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 106 st. 4") Text.c106_4 []

theorem collide_c93_7_c106_4 : Collide n_c93_7 n_c106_4 ⟨true, true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 93 st. 7 only, one under čl. 106 st. 4 only): no
priority rule settles the collision. -/
theorem genuine_c93_7_c106_4 : GenuineConflictAt n_c93_7 n_c106_4 ⟨true, true, false, false⟩ :=
  ⟨collide_c93_7_c106_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.TkZpug106
