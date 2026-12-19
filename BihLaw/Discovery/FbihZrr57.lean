import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZrr57

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zrr-57.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o računovodstvu i reviziji čl. 57 st. 2 and st. 7: mandatory audit of medium and large legal persons, and the micro and small legal persons' own decision on an audit, by the classes of čl. 5 a legal person falls in.

* act: Zakon o računovodstvu i reviziji u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 15/21; jurisdiction `fbih`, rank `law`;
  version: 15/21 as published (no amending act found, MH-611).
* situation: A legal person under the act (čl. 3) for one business year, by four yes/no features: whether it falls in the micro (čl. 5 st. 3), small (st. 4), medium (st. 5 and 6) and large (st. 7) class. The features are independent here; which combinations čl. 5 admits is read by hand (readings).
* measures: .
* feature `mikro` (yes/no): pravno lice razvrstano u mikro pravna lica (čl. 5 st. 3) (čl. 5 st. 3: "U mikro pravna lica razvrstavaju se ona pravna lica koja na dan sačinjavanja finansijskih izvještaja ne prelaze granične vrijednosti najmanje dva od sljedećih kriterija").
* feature `malo` (yes/no): pravno lice razvrstano u mala pravna lica (čl. 5 st. 4) (čl. 5 st. 4: "U mala pravna lica razvrstavaju se ona pravna lica koja na dan sačinjavanja finansijskih izvještaja ne prelaze granične vrijednosti najmanje dva od sljedećih kriterija").
* feature `srednje` (yes/no): pravno lice razvrstano u srednja pravna lica (čl. 5 st. 5, i st. 6) (čl. 5 st. 6: "U srednja pravna lica razvrstavaju se i ona koja prelaze graničnu vrijednost jednog od kriterija iz stava (7) ovog člana.").
* feature `veliko` (yes/no): pravno lice razvrstano u velika pravna lica (čl. 5 st. 7) (čl. 5 st. 7: "U velika pravna lica razvrstavaju se ona pravna lica koja na dan sastavljanja finansijskih izvještaja prelaze granične vrijednosti najmanje dva od sljedećih kriterija").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* no gap search: the act gives an audit outcome to every legal person through its class, and the classes cover every combination of the three criteria (čl. 5 st. 4, 5 and 7, read by hand, see the record); an assignment with no class true is not a situation of the act, so a gap search here would only list it.
* reading: The four classes are yes/no features, not one category, because the question is whether čl. 5 puts one legal person in two classes. Read by hand (record mh-618): st. 3 and st. 4 overlap (a micro person does not exceed the small limits either), which čl. 133 st. 2 resolves for micro persons ('smatraju se malim pravnim licima' only until st. 3 applies) and the narrower st. 3 settles; st. 6 adds to the medium class every person that exceeds one large-class limit, with no condition that it is not micro or small, so a person with average business assets above 20.000.000,00 KM, total revenue up to 700.000,00 KM and up to nine employees is micro (st. 3), small (st. 4) and medium (st. 6); a person in the large class (st. 7) exceeds two large limits and so two small and two micro limits, so it is neither micro nor small by st. 3 and 4 (a financial organisation of st. 8 is large 'neovisno od kriterija iz st. (3), (4), (5), (6) i (7)', an express priority).
* reading: The outcomes exclude each other for one legal person's financial statements (Outcomes.exact): st. 2 subjects them to mandatory audit; st. 7 leaves to the micro or small legal person the decision whether they are audited ('mogu odlučiti da se revizija … vrši'), a permission not to have them audited.
* reading: Each rule's two classes are alternatives ('velika i srednja', 'mikro i mala': each class on its own), written as `or`.
* not modelled (unsupported): čl. 57 st. 3, "Ukoliko nisu obuhvaćeni stavom (2) ovog člana, obaveznoj reviziji podliježu i finansijski izvještaji subjekata od javnog interesa": public-interest entities (čl. 2 tač. d) are a feature of their own, not a class of čl. 5; a micro or small public-interest entity is audited by st. 3, the special rule ('Ukoliko nisu obuhvaćeni stavom (2)') that takes it out of st. 7; read by hand.
* not modelled (unsupported): čl. 57 st. 4, "Obaveznoj reviziji podliježu i organizacije, javne institucije i javne ustanove koje nisu obuhvaćene godišnjim planom revizije Ureda za reviziju institucija FBiH.": public institutions not in the annual plan of the Audit Office: a feature outside čl. 5; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZrr57

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o računovodstvu i reviziji u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 15/21). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o računovodstvu i reviziji u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 15/21", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- pravno lice razvrstano u mikro pravna lica (čl. 5 st. 3) (čl. 5 st. 3: "U mikro pravna lica razvrstavaju se ona pravna lica koja na dan sačinjavanja finansijskih izvještaja ne prelaze granične vrijednosti najmanje dva od sljedećih kriterija") -/
  mikro : Bool
  /-- pravno lice razvrstano u mala pravna lica (čl. 5 st. 4) (čl. 5 st. 4: "U mala pravna lica razvrstavaju se ona pravna lica koja na dan sačinjavanja finansijskih izvještaja ne prelaze granične vrijednosti najmanje dva od sljedećih kriterija") -/
  malo : Bool
  /-- pravno lice razvrstano u srednja pravna lica (čl. 5 st. 5, i st. 6) (čl. 5 st. 6: "U srednja pravna lica razvrstavaju se i ona koja prelaze graničnu vrijednost jednog od kriterija iz stava (7) ovog člana.") -/
  srednje : Bool
  /-- pravno lice razvrstano u velika pravna lica (čl. 5 st. 7) (čl. 5 st. 7: "U velika pravna lica razvrstavaju se ona pravna lica koja na dan sastavljanja finansijskih izvještaja prelaze granične vrijednosti najmanje dva od sljedećih kriterija") -/
  veliko : Bool
  deriving DecidableEq, Repr

/-- mikro = false, malo = false, srednje = false, veliko = false -/
def a0 : Features := ⟨false, false, false, false⟩
/-- mikro = false, malo = false, srednje = false, veliko = true -/
def a1 : Features := ⟨false, false, false, true⟩
/-- mikro = false, malo = false, srednje = true, veliko = false -/
def a2 : Features := ⟨false, false, true, false⟩
/-- mikro = false, malo = false, srednje = true, veliko = true -/
def a3 : Features := ⟨false, false, true, true⟩
/-- mikro = false, malo = true, srednje = false, veliko = false -/
def a4 : Features := ⟨false, true, false, false⟩
/-- mikro = false, malo = true, srednje = false, veliko = true -/
def a5 : Features := ⟨false, true, false, true⟩
/-- mikro = false, malo = true, srednje = true, veliko = false -/
def a6 : Features := ⟨false, true, true, false⟩
/-- mikro = false, malo = true, srednje = true, veliko = true -/
def a7 : Features := ⟨false, true, true, true⟩
/-- mikro = true, malo = false, srednje = false, veliko = false -/
def a8 : Features := ⟨true, false, false, false⟩
/-- mikro = true, malo = false, srednje = false, veliko = true -/
def a9 : Features := ⟨true, false, false, true⟩
/-- mikro = true, malo = false, srednje = true, veliko = false -/
def a10 : Features := ⟨true, false, true, false⟩
/-- mikro = true, malo = false, srednje = true, veliko = true -/
def a11 : Features := ⟨true, false, true, true⟩
/-- mikro = true, malo = true, srednje = false, veliko = false -/
def a12 : Features := ⟨true, true, false, false⟩
/-- mikro = true, malo = true, srednje = false, veliko = true -/
def a13 : Features := ⟨true, true, false, true⟩
/-- mikro = true, malo = true, srednje = true, veliko = false -/
def a14 : Features := ⟨true, true, true, false⟩
/-- mikro = true, malo = true, srednje = true, veliko = true -/
def a15 : Features := ⟨true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- what čl. 57 says of the audit of the legal person's financial statements: they are subject to mandatory audit, or the legal person may decide whether they are audited. -/
inductive Outcome where
  /-- Obaveznoj reviziji podliježu -/
  | obavezna
  /-- mogu odlučiti -/
  | poOdluci
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 57 st. 2, its own conditions: "Obaveznoj reviziji podliježu finansijski izvještaji i konsolidovani finansijski izvještaji pravnih lica razvrstanih u velika i srednja pravna lica." | "Obaveznoj reviziji podliježu finansijski izvještaji i konsolidovani finansijski izvještaji pravnih lica razvrstanih u velika i srednja pravna lica." -/
def c57_2 : FRule Features Outcome :=
  ⟨"čl. 57 st. 2", [⟨fun f => decide (f.srednje = true), .always⟩, ⟨fun f => decide (f.veliko = true), .always⟩], Outcome.obavezna⟩
def g57_2 : FRule Features Outcome := c57_2
/-- čl. 57 st. 7, its own conditions: "Pravna lica koja se razvrstavaju, u skladu sa članom 5. ovog zakona u mikro i mala, mogu odlučiti da se revizija njihovih finansijskih izvještaja vrši u skladu sa odredbama ovog zakona." | "Pravna lica koja se razvrstavaju, u skladu sa članom 5. ovog zakona u mikro i mala, mogu odlučiti da se revizija njihovih finansijskih izvještaja vrši u skladu sa odredbama ovog zakona." -/
def c57_7 : FRule Features Outcome :=
  ⟨"čl. 57 st. 7", [⟨fun f => decide (f.mikro = true), .always⟩, ⟨fun f => decide (f.malo = true), .always⟩], Outcome.poOdluci⟩
def g57_7 : FRule Features Outcome := c57_7

def rules : List (FRule Features Outcome) :=
  [g57_2, g57_7]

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
    .found [([], "čl. 57 st. 2", "čl. 57 st. 7"),
      ([], "čl. 57 st. 7", "čl. 57 st. 2")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 57 st. 2", "čl. 57 st. 7"),
      ([], "čl. 57 st. 7", "čl. 57 st. 2")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 57 st. 2", "čl. 57 st. 7"),
      ([], "čl. 57 st. 7", "čl. 57 st. 2")] := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([], "čl. 57 st. 2", "čl. 57 st. 7"),
      ([], "čl. 57 st. 7", "čl. 57 st. 2")] := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 57 st. 2", "čl. 57 st. 7"),
      ([], "čl. 57 st. 7", "čl. 57 st. 2")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 57 st. 2", "čl. 57 st. 7"),
      ([], "čl. 57 st. 7", "čl. 57 st. 2")] := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 57 st. 2", "čl. 57 st. 7"),
      ([], "čl. 57 st. 7", "čl. 57 st. 2")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 57 st. 2", "čl. 57 st. 7"),
      ([], "čl. 57 st. 7", "čl. 57 st. 2")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 57 st. 2", "čl. 57 st. 7"),
      ([], "čl. 57 st. 7", "čl. 57 st. 2")] := by decide

theorem text_reach_c57_2 : Text.g57_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g57_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c57_7 : Text.g57_7.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g57_7.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A legal person under the act (čl. 3) for one business year, by four yes/no features: whether it falls in the micro (čl. 5 st. 3), small (st. 4), medium (st. 5 and 6) and large (st. 7) class. The features are independent here; which combinations čl. 5 admits is read by hand (readings). -/
structure LegalPerson where
  /-- pravno lice razvrstano u mikro pravna lica (čl. 5 st. 3) -/
  mikro : Bool
  /-- pravno lice razvrstano u mala pravna lica (čl. 5 st. 4) -/
  malo : Bool
  /-- pravno lice razvrstano u srednja pravna lica (čl. 5 st. 5, i st. 6) -/
  srednje : Bool
  /-- pravno lice razvrstano u velika pravna lica (čl. 5 st. 7) -/
  veliko : Bool
  deriving DecidableEq, Repr

/-- The measures of a `LegalPerson`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading LegalPerson where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `LegalPerson`. -/
def feat (s : LegalPerson) : Features := ⟨s.mikro, s.malo, s.srednje, s.veliko⟩

/-- čl. 57 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c57_2 : Norm LegalPerson Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 57 st. 2") Text.c57_2 []

/-- čl. 57 st. 7, a duty with no exception written elsewhere. -/
abbrev n_c57_7 : Norm LegalPerson Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 57 st. 7") Text.c57_7 []

theorem collide_c57_2_c57_7 : Collide n_c57_2 n_c57_7 ⟨false, true, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 57 st. 2 only, one under čl. 57 st. 7 only): no
priority rule settles the collision. -/
theorem genuine_c57_2_c57_7 : GenuineConflictAt n_c57_2 n_c57_7 ⟨false, true, false, true⟩ :=
  ⟨collide_c57_2_c57_7, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, false, true⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihZrr57
