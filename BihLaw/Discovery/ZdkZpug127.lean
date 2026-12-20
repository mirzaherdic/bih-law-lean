import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZdkZpug127

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zdk-zpug-127.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ZDK Zakon o prostornom uređenju i građenju čl. 114 st. 1 tač. d with st. 2 and čl. 127 st. 1: on which act a montage object or kiosk is placed, by whether it is a temporary montage object, whether its gross area is up to 20 m2, and the days it is to be used from its placing.

* act: Zakon o prostornom uređenju i građenju, Službene novine Zeničko-dobojskog kantona 17/23, 12/26; jurisdiction `canton-zenicko-dobojski`, rank `law`;
  version: the corpus text of 17/23 with the Zakon o dopuni 12/26 applied (not an official consolidated text; 12/26 changed only čl. 9, so čl. 114 and čl. 127 are 17/23 text).
* situation: A montage object or kiosk (montažni objekat, kiosk) to be placed on a parcel, by whether it is a temporary montage object (čl. 127 st. 1; čl. 2 st. 35 names 'montažni objekti tipa ”kiosk” u kojima se privremeno obavlja poslovna djelatnost' among temporary buildings), whether its gross area is up to 20 m2 (čl. 114 st. 1 tač. d), and the whole days it is to be used from its placing.
* measures: dani korištenja od postavljanja (dan; čl. 127 st. 1: "privremeni montažni objekti koji će se koristiti duže od 90 dana od njihovog postavljanja").
* feature `privremeni` (yes/no): privremeni montažni objekat (čl. 127 st. 1: "privremeni montažni objekti").
* feature `do20` (yes/no): montažni objekat ili kiosk bruto površine do 20 m2 (čl. 114 st. 1 tač. d: "montažne objekte i kioske bruto površine do 20 m2").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: neither čl. 114 nor čl. 127 names a domain of montage objects it undertakes to decide in full; the general rule is čl. 113 st. 2 (outside), so a gap search would only list the objects it governs.
* reading: Every situation is a montage object or kiosk, so that is the situation type. Whether it is temporary is a feature: čl. 2 st. 35 defines the temporary building as one of montage-demontage construction placed temporarily, and counts kiosks in which a business is temporarily carried on among them, so a montage object or kiosk may be temporary or not.
* reading: The area is a yes/no feature with the words of čl. 114 st. 1 tač. d ('bruto površine do 20 m2', read as covering both montage objects and kiosks, after both nouns): m2 is not a unit the grid takes. St. 2 attaches its outcome to 'radove iz stava (1)', every item of st. 1, tač. d among them.
* reading: The days are whole calendar days of intended use counted from the placing ('koje će se koristiti duže od 90 dana od njihovog postavljanja'), the only measure čl. 127 st. 1 names; čl. 114 names no duration.
* reading: The outcomes are taken as the words name them: an urban planning consent valid as a building permit (čl. 114 st. 2) and a building permit for temporary buildings (čl. 127 st. 1, 'samo', a prohibition of placing the object on anything else). Whether the first can serve as the second (čl. 114 st. 2 'važi kao odobrenje za građenje'; čl. 80 gives the consent for temporary buildings a limited term and the removal duty that čl. 127 st. 2 asks of the permit) is a reading the grid does not make; each raw collision is reread against it.
* not modelled (unsupported): čl. 127 st. 1, "Građevine za potrebe sajmova i javnih manifestacija": buildings for fairs and public events are another subject than montage objects and kiosks (not in the situation type).
* not modelled (unsupported): čl. 114 st. 1 tač. g, "reklamne panoe površine do 12 m2": advertising panels are not montage objects (another subject); čl. 2 st. 35 names 'slobodnostojeće reklame' among temporary buildings, but čl. 127 st. 1 speaks of temporary montage objects; read by hand.
* not modelled (unsupported): čl. 114 st. 1 tač. m, "AC ili AC/DC punionice montažno-demontažnog tipa za maksimalno dva električna putnička vozila": charging stations are another subject; čl. 2 st. 35 names them among temporary buildings and tač. m calls them of montage-demontage type, so the same pair arises and was read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZdkZpug127

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prostornom uređenju i građenju (Službene novine Zeničko-dobojskog kantona 17/23, 12/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- privremeni montažni objekat (čl. 127 st. 1: "privremeni montažni objekti") -/
  privremeni : Bool
  /-- montažni objekat ili kiosk bruto površine do 20 m2 (čl. 114 st. 1 tač. d: "montažne objekte i kioske bruto površine do 20 m2") -/
  do20 : Bool
  deriving DecidableEq, Repr

/-- privremeni = false, do20 = false -/
def a0 : Features := ⟨false, false⟩
/-- privremeni = false, do20 = true -/
def a1 : Features := ⟨false, true⟩
/-- privremeni = true, do20 = false -/
def a2 : Features := ⟨true, false⟩
/-- privremeni = true, do20 = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the act on which the object is placed: the urban planning consent valid as a building permit (čl. 114 st. 2), or a building permit for temporary buildings (čl. 127 st. 1). -/
inductive Outcome where
  /-- urbanistička saglasnost koja u ovim slučajevima važi kao odobrenje za građenje -/
  | saglasnost
  /-- samo na osnovu odobrenja za građenje za privremene građevine -/
  | odobrenjePrivremene
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "dani korištenja od postavljanja", unit := "dan" }]

/-- čl. 114 st. 2, its own conditions: "Za radove iz stava (1) ovog člana izdaje se urbanistička saglasnost koja u ovim slučajevima važi kao odobrenje za građenje." -/
def c114_2 : FRule Features Outcome :=
  ⟨"čl. 114 st. 2", [⟨fun f => decide (f.do20 = true), .always⟩], Outcome.saglasnost⟩
def g114_2 : FRule Features Outcome := c114_2
/-- čl. 127 st. 1, its own conditions: "Građevine za potrebe sajmova i javnih manifestacija, te privremeni montažni objekti koji će se koristiti duže od 90 dana od njihovog postavljanja, mogu se postavljati samo na osnovu odobrenja za građenje za privremene građevine." -/
def c127_1 : FRule Features Outcome :=
  ⟨"čl. 127 st. 1", [⟨fun f => decide (f.privremeni = true), (.atom (.cmp 0 .gt 90 "dan"))⟩], Outcome.odobrenjePrivremene⟩
def g127_1 : FRule Features Outcome := c127_1

def rules : List (FRule Features Outcome) :=
  [g114_2, g127_1]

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
    .found [([91], "čl. 114 st. 2", "čl. 127 st. 1"),
      ([91], "čl. 127 st. 1", "čl. 114 st. 2")] := by decide

theorem text_reach_c114_2 : Text.g114_2.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g114_2.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c127_1 : Text.g127_1.Holds a2 (Logic.vecFun [91]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g127_1.cond a2) = .found [[91]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A montage object or kiosk (montažni objekat, kiosk) to be placed on a parcel, by whether it is a temporary montage object (čl. 127 st. 1; čl. 2 st. 35 names 'montažni objekti tipa ”kiosk” u kojima se privremeno obavlja poslovna djelatnost' among temporary buildings), whether its gross area is up to 20 m2 (čl. 114 st. 1 tač. d), and the whole days it is to be used from its placing. -/
structure MontageObject where
  /-- privremeni montažni objekat -/
  privremeni : Bool
  /-- montažni objekat ili kiosk bruto površine do 20 m2 -/
  do20 : Bool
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
def feat (s : MontageObject) : Features := ⟨s.privremeni, s.do20⟩

/-- čl. 114 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c114_2 : Norm MontageObject Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 114 st. 2") Text.c114_2 []

/-- čl. 127 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c127_1 : Norm MontageObject Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 127 st. 1") Text.c127_1 []

theorem collide_c114_2_c127_1 : Collide n_c114_2 n_c127_1 ⟨true, true, 91⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 114 st. 2 only, one under čl. 127 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c114_2_c127_1 : GenuineConflictAt n_c114_2 n_c127_1 ⟨true, true, 91⟩ :=
  ⟨collide_c114_2_c127_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false, 91⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.ZdkZpug127
