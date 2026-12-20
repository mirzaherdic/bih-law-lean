import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZpug123

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zpug-123.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Zakon o prostornom uređenju i građenju čl. 109 st. 1 tač. b and čl. 123 st. 1: whether a montage object needs a building permit, by whether it is temporary, whether its area is up to 12 m2, and the days it is to be used from its placing.

* act: Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde, Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: the corpus text of the official consolidated text 7/13 with 16/13, 6/15, 7/17, 8/22, 11/24 and 7/26 applied (čl. 109 as 7/26 replaced it, in force 12. 6. 2026; čl. 123 st. 1 is 7/13 text, no amending law touched it).
* situation: A montage object (montažni objekat, a kiosk of finished construction among them) to be placed on a parcel for which the conditions of čl. 109 st. 2 are met (property relations settled, location information or urban planning consent obtained, a design with the staking study, staking done by the authorised body), by whether it is a temporary montage object, whether its area is up to 12 m2, and the whole days it is to be used from its placing.
* measures: dani korištenja od postavljanja (dan; čl. 123 st. 1: "privremeni montažni objekti koji će se koristiti duže od 90 dana od njihovog postavljanja").
* feature `privremeni` (yes/no): privremeni montažni objekat (čl. 123 st. 1: "privremeni montažni objekti").
* feature `do12` (yes/no): montažni objekat ili kiosk gotove konstrukcije površine do 12 m2 (čl. 109 st. 1 tač. b: "postavljanje montažnih objekata i kioska gotove konstrukcije površine do 12 m2").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the general rule for building without a permit is čl. 108 st. 1 (outside); neither čl. 109 nor čl. 123 names a domain of montage objects it undertakes to decide in full, so a gap search here would only list the objects čl. 108 st. 1 governs.
* reading: Every situation is a montage object (the subject both rules share: 'montažnih objekata i kioska gotove konstrukcije', 'privremeni montažni objekti'), so that is the situation type, not a feature; a kiosk of finished construction is taken with the montage objects, as čl. 109 st. 1 tač. b names them together.
* reading: The area is a yes/no feature, not a measure: m2 is not a unit the grid takes, and of these rules only čl. 109 st. 1 tač. b names an area, one bound ('gotove konstrukcije površine do 12 m2', read as covering both montage objects and kiosks). No unit is converted.
* reading: The situation type is restricted to objects for which the conditions of čl. 109 st. 2 are met ('Radovi iz prethodnog stava mogu se izvoditi bez odobrenja za građenje jedino ako su prethodno riješeni imovinsko-pravni odnosi …'): without them čl. 109 st. 1 allows nothing. The restriction applies to every rule alike.
* reading: The days are whole calendar days of intended use counted from the placing ('koji će se koristiti duže od 90 dana od njihovog postavljanja'), the only measure čl. 123 st. 1 names; čl. 109 st. 1 tač. b names no duration, so it reaches objects of any intended use.
* reading: The outcomes exclude each other for one object (Outcomes.exact): čl. 109 st. 1 tač. b says the building permit is not needed (the object may be placed without one); čl. 123 st. 1 says the object may be placed only on the basis of a building permit for temporary buildings ('samo', a prohibition of placing it without one).
* reading: Neither rule names the other as its exception: čl. 108 st. 1 excepts the cases of čl. 109 from the duty to have a building permit for 'Građenju nove i rekonstrukciji postojeće građevine', but čl. 123 st. 1 names no exception, and čl. 109 st. 1 tač. b names no exception for temporary objects. The urban planning consent čl. 109 st. 2 requires is not said to be valid as a building permit (unlike ZDK čl. 114 st. 2, schedule zdk-zpug-127).
* not modelled (unsupported): čl. 123 st. 1, "Građevine za potrebe sajmova i javnih manifestacija": buildings for fairs and public events are another subject than montage objects (not in the situation type); read by hand against čl. 109 st. 5 tač. e (up to 90 days, no permit), see the MH-191 leads file.
* not modelled (unsupported): čl. 108 st. 1, "Građenju nove i rekonstrukciji postojeće građevine može se pristupiti samo na osnovu pravosnažnog odobrenja za građenje": the general duty to have a building permit, with čl. 109 as its express exception ('osim u slučajevima iz člana 109. ovog Zakona'); its outcome is a building permit, not the permit for temporary buildings of čl. 123, so it is not a value of this schedule.
* not modelled (unsupported): čl. 109 st. 5 tač. j, "reklamnog panoa površine do 12 m2": advertising panels are not montage objects; čl. 123 st. 3 leaves the approval of 'postavljanje reklamnih panoa' to the local self-government units' decisions.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZpug123

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- privremeni montažni objekat (čl. 123 st. 1: "privremeni montažni objekti") -/
  privremeni : Bool
  /-- montažni objekat ili kiosk gotove konstrukcije površine do 12 m2 (čl. 109 st. 1 tač. b: "postavljanje montažnih objekata i kioska gotove konstrukcije površine do 12 m2") -/
  do12 : Bool
  deriving DecidableEq, Repr

/-- privremeni = false, do12 = false -/
def a0 : Features := ⟨false, false⟩
/-- privremeni = false, do12 = true -/
def a1 : Features := ⟨false, true⟩
/-- privremeni = true, do12 = false -/
def a2 : Features := ⟨true, false⟩
/-- privremeni = true, do12 = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- whether the object may be placed without a building permit, or only on the basis of a building permit for temporary buildings. -/
inductive Outcome where
  /-- nije potrebno -/
  | bezOdobrenja
  /-- samo na osnovu odobrenja za građenje za privremene građevine -/
  | odobrenjePrivremene
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "dani korištenja od postavljanja", unit := "dan" }]

/-- čl. 109 st. 1 tač. b, its own conditions: "b) postavljanje montažnih objekata i kioska gotove konstrukcije površine do 12 m2." -/
def c109_1_b : FRule Features Outcome :=
  ⟨"čl. 109 st. 1 tač. b", [⟨fun f => decide (f.do12 = true), .always⟩], Outcome.bezOdobrenja⟩
def g109_1_b : FRule Features Outcome := c109_1_b
/-- čl. 123 st. 1, its own conditions: "Građevine za potrebe sajmova i javnih manifestacija, te privremeni montažni objekti koji će se koristiti duže od 90 dana od njihovog postavljanja, mogu se postavljati samo na osnovu odobrenja za građenje za privremene građevine." -/
def c123_1 : FRule Features Outcome :=
  ⟨"čl. 123 st. 1", [⟨fun f => decide (f.privremeni = true), (.atom (.cmp 0 .gt 90 "dan"))⟩], Outcome.odobrenjePrivremene⟩
def g123_1 : FRule Features Outcome := c123_1

def rules : List (FRule Features Outcome) :=
  [g109_1_b, g123_1]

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
    .found [([91], "čl. 109 st. 1 tač. b", "čl. 123 st. 1"),
      ([91], "čl. 123 st. 1", "čl. 109 st. 1 tač. b")] := by decide

theorem text_reach_c109_1_b : Text.g109_1_b.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g109_1_b.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c123_1 : Text.g123_1.Holds a2 (Logic.vecFun [91]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g123_1.cond a2) = .found [[91]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A montage object (montažni objekat, a kiosk of finished construction among them) to be placed on a parcel for which the conditions of čl. 109 st. 2 are met (property relations settled, location information or urban planning consent obtained, a design with the staking study, staking done by the authorised body), by whether it is a temporary montage object, whether its area is up to 12 m2, and the whole days it is to be used from its placing. -/
structure MontageObject where
  /-- privremeni montažni objekat -/
  privremeni : Bool
  /-- montažni objekat ili kiosk gotove konstrukcije površine do 12 m2 -/
  do12 : Bool
  /-- dani korištenja od postavljanja, in dan -/
  dani : Nat
  deriving DecidableEq, Repr

/-- The measures of a `MontageObject`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading MontageObject where
  measures := Text.measures
  read s _ := s.dani
  build x := ⟨false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `MontageObject`. -/
def feat (s : MontageObject) : Features := ⟨s.privremeni, s.do12⟩

/-- čl. 109 st. 1 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c109_1_b : Norm MontageObject Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 109 st. 1 tač. b") Text.c109_1_b []

/-- čl. 123 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c123_1 : Norm MontageObject Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 123 st. 1") Text.c123_1 []

theorem collide_c109_1_b_c123_1 : Collide n_c109_1_b n_c123_1 ⟨true, true, 91⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 109 st. 1 tač. b only, one under čl. 123 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c109_1_b_c123_1 : GenuineConflictAt n_c109_1_b n_c123_1 ⟨true, true, 91⟩ :=
  ⟨collide_c109_1_b_c123_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false, 91⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BpkZpug123
