import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZpug122

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zpug-122.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

TK Zakon o prostornom uređenju i građenju čl. 109 st. 1 and čl. 122 st. 1: whether a montage object or kiosk needs a building permit, by whether it is a temporary building, whether its area is up to 12 m2, and the days it is to be used from its placing.

* act: Zakon o prostornom uređenju i građenju, Službene novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23, 7/26; jurisdiction `canton-tuzlanski`, rank `law`;
  version: the corpus text of 6/11 with the eight amending laws applied (not an official consolidated text; čl. 109 st. 1 as 15/13 čl. 18 replaced it, the third indent unchanged by 20/23; čl. 122 st. 1 is 6/11 text).
* situation: A montage object or kiosk (montažni objekt, kiosk) to be placed on a plot for which the conditions of čl. 109 st. 2 are met (property relations settled, location information or urban planning consent obtained), by whether it is a temporary building in the sense of čl. 2 tač. 31, whether its area is up to 12 m2, and the whole days it is to be used from its placing.
* measures: dani korištenja od postavljanja (dan; čl. 122 st. 1: "privremene građevine koje će se koristiti duže od 90 dana od njihovog postavljanja").
* feature `privremena` (yes/no): privremena građevina (čl. 122 st. 1: "privremene građevine").
* feature `do12` (yes/no): montažni objekt ili kiosk površine do 12 m2 (čl. 109 st. 1: "montažne objekte i kioske površine do 12 m2").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the general rule for building without a permit is čl. 108 st. 1 (outside); neither čl. 109 nor čl. 122 names a domain of montage objects it undertakes to decide in full, so a gap search here would only list the objects čl. 108 st. 1 governs.
* reading: Every situation is a montage object or kiosk (the subject of čl. 109 st. 1 third indent), so that is the situation type, not a feature. Whether it is a temporary building is a feature: čl. 2 tač. 31 defines 'privremena građevina' as a building of montage-demontage construction placed temporarily on a location, naming kiosks among its examples ('za druge potrebe sukladno planu (kiosci, telefonske govornice, ljetne bašte, reklamni panoi i sl.)'), so a kiosk or montage object may be temporary or not.
* reading: The area is a yes/no feature, not a measure: m2 is not a unit the grid takes, and of these rules only čl. 109 st. 1 names an area, one bound ('površine do 12 m2', read as covering both montage objects and kiosks, after both nouns). No unit is converted.
* reading: The situation type is restricted to objects for which the conditions of čl. 109 st. 2 are met ('mogu se izvoditi bez odobrenja za građenje jedino ako su prethodno riješeni imovinsko-pravni odnosi i dobivena lokacijska informacija, odnosno urbanistička saglasnost'): without them čl. 109 st. 1 allows nothing. The restriction applies to every rule alike.
* reading: The days are whole calendar days of intended use counted from the placing ('koje će se koristiti duže od 90 dana od njihovog postavljanja'), the only measure čl. 122 st. 1 names; čl. 109 st. 1 names no duration, so it reaches objects of any intended use.
* reading: The outcomes exclude each other for one object (Outcomes.exact): čl. 109 st. 1 says the building permit is not needed (the object may be placed without one); čl. 122 st. 1 says temporary buildings used over 90 days may be placed only on the basis of a building permit for temporary buildings ('samo', a prohibition of placing them without one).
* reading: Neither rule names the other as its exception: čl. 108 st. 1 excepts the cases of čl. 109 from the duty to have a building permit ('osim u slučajevima iz članka 109. ovog zakona'), but čl. 122 names no exception, and čl. 109 st. 1 names no exception for temporary objects.
* not modelled (unsupported): čl. 122 st. 1, "Građevine za potrebe sajmova i javnih manifestacija": buildings for fairs and public events are another subject than montage objects and kiosks (not in the situation type).
* not modelled (unsupported): čl. 108 st. 1, "Investitor može pristupiti građenju građevine samo na temelju odobrenja za građenje, osim u slučajevima iz članka 109. ovog zakona.": the general duty to have a building permit, with čl. 109 as its express exception; its outcome is a building permit, not the permit for temporary buildings of čl. 122, so it is not a value of this schedule.
* not modelled (unsupported): čl. 109 st. 1, "reklamne panoe površine do 12 m2": advertising panels are not montage objects or kiosks (another subject); čl. 2 tač. 31 names them among temporary buildings too, so the same pair arises for a panel of up to 12 m2 used over 90 days: read by hand and named in the finding, not put on this grid.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZpug122

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prostornom uređenju i građenju (Službene novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23, 7/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Tuzlanskog kantona 6/11, 4/13, 15/13, 3/15, 2/16, 4/17, 22/22, 20/23, 7/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- privremena građevina (čl. 122 st. 1: "privremene građevine") -/
  privremena : Bool
  /-- montažni objekt ili kiosk površine do 12 m2 (čl. 109 st. 1: "montažne objekte i kioske površine do 12 m2") -/
  do12 : Bool
  deriving DecidableEq, Repr

/-- privremena = false, do12 = false -/
def a0 : Features := ⟨false, false⟩
/-- privremena = false, do12 = true -/
def a1 : Features := ⟨false, true⟩
/-- privremena = true, do12 = false -/
def a2 : Features := ⟨true, false⟩
/-- privremena = true, do12 = true -/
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

/-- čl. 109 st. 1, its own conditions: "Odobrenje za građenje nije potrebno za: - pomoćne građevine namijenjene redovnoj upotrebi individualnog stambenog objekta, koje se grade na parceli za koju je izdato odobrenje za građenje, što podrazumijeva: individualne garaže, spremišta, drvarnice, bruto površine do 18 m2 i visine sljemena do 3 m, dogradnju ulaznog stepeništa u objekat, nadstrešnice, bunare za vodu, cisterne za vodu zapremine do 10 m3, septičke jame zapremine do 10 m3; - staklenik za bilje bruto površine do 30 m2 i visine vijenca do 4 m od nivoa okolnog terena; - montažne objekte i kioske površine do 12 m2" -/
def c109_1 : FRule Features Outcome :=
  ⟨"čl. 109 st. 1", [⟨fun f => decide (f.do12 = true), .always⟩], Outcome.bezOdobrenja⟩
def g109_1 : FRule Features Outcome := c109_1
/-- čl. 122 st. 1, its own conditions: "Građevine za potrebe sajmova i javnih manifestacija, te privremene građevine koje će se koristiti duže od 90 dana od njihovog postavljanja, mogu se postavljati samo na temelju odobrenja za građenje za privremene građevine." -/
def c122_1 : FRule Features Outcome :=
  ⟨"čl. 122 st. 1", [⟨fun f => decide (f.privremena = true), (.atom (.cmp 0 .gt 90 "dan"))⟩], Outcome.odobrenjePrivremene⟩
def g122_1 : FRule Features Outcome := c122_1

def rules : List (FRule Features Outcome) :=
  [g109_1, g122_1]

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
    .found [([91], "čl. 109 st. 1", "čl. 122 st. 1"),
      ([91], "čl. 122 st. 1", "čl. 109 st. 1")] := by decide

theorem text_reach_c109_1 : Text.g109_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g109_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c122_1 : Text.g122_1.Holds a2 (Logic.vecFun [91]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g122_1.cond a2) = .found [[91]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A montage object or kiosk (montažni objekt, kiosk) to be placed on a plot for which the conditions of čl. 109 st. 2 are met (property relations settled, location information or urban planning consent obtained), by whether it is a temporary building in the sense of čl. 2 tač. 31, whether its area is up to 12 m2, and the whole days it is to be used from its placing. -/
structure MontageObject where
  /-- privremena građevina -/
  privremena : Bool
  /-- montažni objekt ili kiosk površine do 12 m2 -/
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
def feat (s : MontageObject) : Features := ⟨s.privremena, s.do12⟩

/-- čl. 109 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c109_1 : Norm MontageObject Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 109 st. 1") Text.c109_1 []

/-- čl. 122 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c122_1 : Norm MontageObject Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 122 st. 1") Text.c122_1 []

theorem collide_c109_1_c122_1 : Collide n_c109_1 n_c122_1 ⟨true, true, 91⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 109 st. 1 only, one under čl. 122 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c109_1_c122_1 : GenuineConflictAt n_c109_1 n_c122_1 ⟨true, true, 91⟩ :=
  ⟨collide_c109_1_c122_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false, 91⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.TkZpug122
