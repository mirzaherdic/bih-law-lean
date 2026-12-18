import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskZpug161

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-zpug-161.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

USK Zakon o prostornom uređenju i građenju čl. 140 st. 1–2 and čl. 161 st. 1 tač. a: a building used without a use permit, by whether it is a building of čl. 140 st. 1 (built 1974–1991 with a building permit) and whether it has the certificate that it is not unlawfully built (čl. 140 st. 2).

* act: Zakon o prostornom uređenju i građenju, Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26; jurisdiction `canton-unsko-sanski`, rank `law`;
  version: the corpus text of the official consolidated text 8/25 with 8/26 applied (čl. 140 and 161 are 8/25 text, unchanged by 8/26).
* situation: A building in use for which no use permit (odobrenje za upotrebu) has been obtained, by two yes/no features: whether it is a building of čl. 140 st. 1 and whether it has the certificate of čl. 140 st. 2.
* measures: .
* feature `clan1401` (yes/no): građevina iz člana 140. stav (1): izgrađena poslije 23.05.1974. a do 31.12.1991. godine, s odobrenjem za građenje (čl. 140 st. 1: "Za građevine izgrađene poslije 23.05.1974. godine, a do 31.12.1991. godine, uz uslov da posjeduju odobrenje za građenje").
* feature `uvjerenje` (yes/no): za građevinu je izdato uvjerenje nadležne službe da se ne smatra bespravno izgrađenom, uz dokaz o pravu građenja (čl. 140 st. 2: "Za građevine za koje je izdato uvjerenje nadležne službe da se ne smatraju bespravno izgrađenim, uz posjedovanje dokaza o pravu građenja za predmetnu parcelu").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the act names no domain of buildings in use without a use permit that it undertakes to govern; čl. 129 st. 1 (no use before the use permit) is the general rule for the other buildings, and a gap search here would only list it.
* reading: The situation is a building in use with no use permit obtained, the condition of čl. 161 st. 1 tač. a ('da nije pribavljeno odobrenje za upotrebu'), so that condition holds in every situation of the schedule; st. 1 tač. b and c (danger, trial run) are other grounds and are left out (outside).
* reading: čl. 161 st. 1 tač. a names its one exception in its own words ('osim za građevine iz člana 140. stav (1) ovog Zakona'), so it is written as the test clan1401 = false of the rule, not as an exception from another provision. It names no exception for the buildings of čl. 140 st. 2.
* reading: The outcomes exclude each other for one building (Outcomes.exact): čl. 140 says no use permit is to be issued for the building (it may be used without one); čl. 161 st. 1 makes the inspector order its use prohibited because it has none ('ima pravo i dužnost', a duty).
* not modelled (unsupported): čl. 161 st. 1 tač. b, "ukoliko je upotreba građevine opasna po život i zdravlje ljudi": a ground of its own (danger), an open term decided by the inspector, not tied to the use permit; not in the situation type.
* not modelled (unsupported): čl. 129 st. 1, "Izgrađena građevina može se početi koristiti, odnosno staviti u pogon, te izdati rješenje za obavljanje djelatnosti po posebnom propisu, tek nakon što organ uprave nadležan za poslove građenja izda odobrenje za njenu upotrebu": the general prohibition of use before the use permit, of which čl. 140 st. 1 and 2 are the special cases (read: lex specialis, the same act); its outcome is written in other words than either value here, so it is not a rule of this schedule.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskZpug161

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prostornom uređenju i građenju (Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- građevina iz člana 140. stav (1): izgrađena poslije 23.05.1974. a do 31.12.1991. godine, s odobrenjem za građenje (čl. 140 st. 1: "Za građevine izgrađene poslije 23.05.1974. godine, a do 31.12.1991. godine, uz uslov da posjeduju odobrenje za građenje") -/
  clan1401 : Bool
  /-- za građevinu je izdato uvjerenje nadležne službe da se ne smatra bespravno izgrađenom, uz dokaz o pravu građenja (čl. 140 st. 2: "Za građevine za koje je izdato uvjerenje nadležne službe da se ne smatraju bespravno izgrađenim, uz posjedovanje dokaza o pravu građenja za predmetnu parcelu") -/
  uvjerenje : Bool
  deriving DecidableEq, Repr

/-- clan1401 = false, uvjerenje = false -/
def a0 : Features := ⟨false, false⟩
/-- clan1401 = false, uvjerenje = true -/
def a1 : Features := ⟨false, true⟩
/-- clan1401 = true, uvjerenje = false -/
def a2 : Features := ⟨true, false⟩
/-- clan1401 = true, uvjerenje = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- what the act says of the building's use without a use permit: no use permit is needed, or the inspector orders the use prohibited. -/
inductive Outcome where
  /-- niti donositi odobrenje za upotrebu -/
  | bezOdobrenja
  /-- narediti zabranu upotrebe -/
  | zabrana
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 140 st. 1, its own conditions: "Za građevine izgrađene poslije 23.05.1974. godine, a do 31.12.1991. godine, uz uslov da posjeduju odobrenje za građenje, nije potrebno vršiti tehnički pregled, niti donositi odobrenje za upotrebu." -/
def c140_1 : FRule Features Outcome :=
  ⟨"čl. 140 st. 1", [⟨fun f => decide (f.clan1401 = true), .always⟩], Outcome.bezOdobrenja⟩
def g140_1 : FRule Features Outcome := c140_1
/-- čl. 140 st. 2, its own conditions: "Za građevine za koje je izdato uvjerenje nadležne službe da se ne smatraju bespravno izgrađenim, uz posjedovanje dokaza o pravu građenja za predmetnu parcelu, nije potrebno vršiti tehnički pregled, niti donositi odobrenje za upotrebu." -/
def c140_2 : FRule Features Outcome :=
  ⟨"čl. 140 st. 2", [⟨fun f => decide (f.uvjerenje = true), .always⟩], Outcome.bezOdobrenja⟩
def g140_2 : FRule Features Outcome := c140_2
/-- čl. 161 st. 1, its own conditions: "Inspektor ima pravo i dužnost rješenjem narediti zabranu upotrebe građevine ili njenog dijela u slučaju: a) da nije pribavljeno odobrenje za upotrebu za građevinu ili njen dio, osim za građevine iz člana 140. stav (1) ovog Zakona," -/
def c161_1 : FRule Features Outcome :=
  ⟨"čl. 161 st. 1", [⟨fun f => decide (f.clan1401 = false), .always⟩], Outcome.zabrana⟩
def g161_1 : FRule Features Outcome := c161_1

def rules : List (FRule Features Outcome) :=
  [g140_1, g140_2, g161_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 140 st. 2", "čl. 161 st. 1"),
      ([], "čl. 161 st. 1", "čl. 140 st. 2")] := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

theorem text_reach_c140_1 : Text.g140_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g140_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c140_2 : Text.g140_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g140_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c161_1 : Text.g161_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g161_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A building in use for which no use permit (odobrenje za upotrebu) has been obtained, by two yes/no features: whether it is a building of čl. 140 st. 1 and whether it has the certificate of čl. 140 st. 2. -/
structure UseWithoutPermit where
  /-- građevina iz člana 140. stav (1): izgrađena poslije 23.05.1974. a do 31.12.1991. godine, s odobrenjem za građenje -/
  clan1401 : Bool
  /-- za građevinu je izdato uvjerenje nadležne službe da se ne smatra bespravno izgrađenom, uz dokaz o pravu građenja -/
  uvjerenje : Bool
  deriving DecidableEq, Repr

/-- The measures of a `UseWithoutPermit`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading UseWithoutPermit where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `UseWithoutPermit`. -/
def feat (s : UseWithoutPermit) : Features := ⟨s.clan1401, s.uvjerenje⟩

/-- čl. 140 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c140_2 : Norm UseWithoutPermit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 140 st. 2") Text.c140_2 []

/-- čl. 161 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c161_1 : Norm UseWithoutPermit Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 161 st. 1") Text.c161_1 []

theorem collide_c140_2_c161_1 : Collide n_c140_2 n_c161_1 ⟨false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 140 st. 2 only, one under čl. 161 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c140_2_c161_1 : GenuineConflictAt n_c140_2 n_c161_1 ⟨false, true⟩ :=
  ⟨collide_c140_2_c161_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, true⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.UskZpug161
