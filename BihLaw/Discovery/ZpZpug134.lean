import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZpZpug134

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zp-zpug-134.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Posavski Zakon o prostornom uređenju i građenju čl. 121 st. 1 and čl. 134 st. 1: whether a montage object needs a building permit, by whether it is temporary, whether its area is up to 12 m2, and the days it is to be used from its placing.

* act: Zakon o prostornom uređenju i građenju Županije Posavske, Narodne novine Županije Posavske 6/16, 10/19, 9/24; jurisdiction `canton-posavski`, rank `law`;
  version: the corpus text of 6/16 with 10/19 and 9/24 applied (not an official consolidated text; čl. 121 st. 1 is 6/16 text, 9/24 čl. 2 changed only st. 4 of čl. 121; čl. 134 st. 1 is 6/16 text).
* situation: A montage object (montažni objekt, a kiosk of finished construction among them) to be placed on a plot for which the conditions of čl. 121 st. 2 are met (property relations settled, location information or urban planning consent obtained, a design with the staking study, staking done), by whether it is a temporary montage object, whether its area is up to 12 m2, and the whole days it is to be used from its placing.
* measures: dani korištenja od postavljanja (dan; čl. 134 st. 1: "privremeni montažni objekti koji će se koristiti duže od 90 dana od njihovog postavljanja").
* feature `privremeni` (yes/no): privremeni montažni objekt (čl. 134 st. 1: "privremeni montažni objekti").
* feature `do12` (yes/no): montažni objekt ili kiosk gotove konstrukcije površine do 12 m2 (čl. 121 st. 1: "montažne objekte i kioske gotove konstrukcije i površine do 12 m2").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the general rule for building without a permit is čl. 120 st. 1 (outside); neither čl. 121 nor čl. 134 names a domain of montage objects it undertakes to decide in full, so a gap search here would only list the objects čl. 120 st. 1 governs.
* reading: Every situation is a montage object (the subject both rules share: 'montažne objekte i kioske gotove konstrukcije', 'privremeni montažni objekti'), so that is the situation type, not a feature; a kiosk of finished construction is taken with the montage objects, as čl. 121 st. 1 names them together.
* reading: The area is a yes/no feature, not a measure: m2 is not a unit the grid takes, and of these rules only čl. 121 st. 1 names an area, one bound ('površine do 12 m2', read as covering both montage objects and kiosks: 'gotove konstrukcije i površine do 12 m2' follows both nouns). No unit is converted.
* reading: The situation type is restricted to objects for which the conditions of čl. 121 st. 2 are met ('mogu se izvoditi bez odobrenja za građenje jedino ako su prethodno riješeni imovinsko-pravni odnosi …'): without them čl. 121 st. 1 allows nothing. The restriction applies to every rule alike.
* reading: The days are whole calendar days of intended use counted from the placing ('koji će se koristiti duže od 90 dana od njihovog postavljanja'), the only measure čl. 134 st. 1 names; čl. 121 st. 1 names no duration, so it reaches objects of any intended use.
* reading: The outcomes exclude each other for one object (Outcomes.exact): čl. 121 st. 1 says the building permit is not needed (the object may be placed without one); čl. 134 st. 1 says the object may be placed only on the basis of a building permit for temporary buildings ('samo', a prohibition of placing it without one).
* reading: Neither rule names the other as its exception: čl. 120 st. 1 excepts čl. 121 from the duty to have a building permit for 'građenju nove i rekonstrukciji postojeće građevine', but čl. 134 names no exception, and čl. 121 st. 1 names no exception for temporary objects.
* not modelled (unsupported): čl. 134 st. 1, "Građevine za potrebe sajmova i javnih manifestacija": buildings for fairs and public events are another subject than montage objects (not in the situation type).
* not modelled (unsupported): čl. 120 st. 1, "Građenju nove i rekonstrukciji postojeće građevine može se pristupiti samo na temelju pravomoćnog odobrenja za građenje": the general duty to have a building permit, with čl. 121 as its express exception ('osim u slučajevima iz članka 121. ovog Zakona'); its outcome is a building permit, not the permit for temporary buildings of čl. 134, so it is not a value of this schedule.
* not modelled (unsupported): čl. 121 st. 1, "reklamne panoe površine do 12 m2": advertising panels are not montage objects; čl. 134 st. 3 leaves their placing to the municipalities' decisions.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZpZpug134

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prostornom uređenju i građenju Županije Posavske (Narodne novine Županije Posavske 6/16, 10/19, 9/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- privremeni montažni objekt (čl. 134 st. 1: "privremeni montažni objekti") -/
  privremeni : Bool
  /-- montažni objekt ili kiosk gotove konstrukcije površine do 12 m2 (čl. 121 st. 1: "montažne objekte i kioske gotove konstrukcije i površine do 12 m2") -/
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
  /-- samo na temelju odobrenja za građenje za privremene građevine -/
  | odobrenjePrivremene
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "dani korištenja od postavljanja", unit := "dan" }]

/-- čl. 121 st. 1, its own conditions: "Odobrenje za građenje nije potrebno za: – pomoćne građevine namijenjene redovnoj uporabi individualnog stambenog objekta, koje se grade na parceli za koju je izdano odobrenje za građenje, što podrazumijeva: individualne garaže, spremišta, drvarnice bruto površine do 30 m2 i visine sljemena do 5 m, nastrešnice, – bunare za vodu, cisternu za vodu zapremine do 10 m3 i septičke jame zapremine do 10 m3 ; – staklenike za bilje bruto tlocrtne površine do 30 m2 i visine vijenca do 4 m od nivoa okolnog terena; – montažne objekte i kioske gotove konstrukcije i površine do 12 m2" -/
def c121_1 : FRule Features Outcome :=
  ⟨"čl. 121 st. 1", [⟨fun f => decide (f.do12 = true), .always⟩], Outcome.bezOdobrenja⟩
def g121_1 : FRule Features Outcome := c121_1
/-- čl. 134 st. 1, its own conditions: "Građevine za potrebe sajmova i javnih manifestacija, te privremeni montažni objekti koji će se koristiti duže od 90 dana od njihovog postavljanja, mogu se postavljati samo na temelju odobrenja za građenje za privremene građevine." -/
def c134_1 : FRule Features Outcome :=
  ⟨"čl. 134 st. 1", [⟨fun f => decide (f.privremeni = true), (.atom (.cmp 0 .gt 90 "dan"))⟩], Outcome.odobrenjePrivremene⟩
def g134_1 : FRule Features Outcome := c134_1

def rules : List (FRule Features Outcome) :=
  [g121_1, g134_1]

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
    .found [([91], "čl. 121 st. 1", "čl. 134 st. 1"),
      ([91], "čl. 134 st. 1", "čl. 121 st. 1")] := by decide

theorem text_reach_c121_1 : Text.g121_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g121_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c134_1 : Text.g134_1.Holds a2 (Logic.vecFun [91]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g134_1.cond a2) = .found [[91]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A montage object (montažni objekt, a kiosk of finished construction among them) to be placed on a plot for which the conditions of čl. 121 st. 2 are met (property relations settled, location information or urban planning consent obtained, a design with the staking study, staking done), by whether it is a temporary montage object, whether its area is up to 12 m2, and the whole days it is to be used from its placing. -/
structure MontageObject where
  /-- privremeni montažni objekt -/
  privremeni : Bool
  /-- montažni objekt ili kiosk gotove konstrukcije površine do 12 m2 -/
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

/-- čl. 121 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c121_1 : Norm MontageObject Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 121 st. 1") Text.c121_1 []

/-- čl. 134 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c134_1 : Norm MontageObject Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 134 st. 1") Text.c134_1 []

theorem collide_c121_1_c134_1 : Collide n_c121_1 n_c134_1 ⟨true, true, 91⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 121 st. 1 only, one under čl. 134 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c121_1_c134_1 : GenuineConflictAt n_c121_1 n_c134_1 ⟨true, true, 91⟩ :=
  ⟨collide_c121_1_c134_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false, 91⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.ZpZpug134
