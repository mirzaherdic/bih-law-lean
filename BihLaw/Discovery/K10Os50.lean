import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.K10Os50

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/k10-os-50.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton 10 Zakon o osnovnom školstvu čl. 50 st. 1 and čl. 51 st. 1: moving up with a failing grade or the make-up exam, by the grade band and the number of subjects graded 'nedovoljan (1)' at the end of the teaching year.

* act: Zakon o osnovnom školstvu, Narodne novine Hercegbosanske županije 12/04, 12/08; jurisdiction `canton-10`, rank `law`;
  version: the corpus text of 12/04 with the Zakon o izmjenama i dopunama 12/08 applied (čl. 50 st. 1 as 12/08 widened it from I.–IV. to I.–V. razreda).
* situation: A primary-school pupil at the end of the teaching year, by the grade band (class teaching I–V or subject teaching VI–IX) and the number of subjects graded 'nedovoljan (1)'.
* measures: broj nastavnih predmeta s ocjenom nedovoljan (1) na kraju nastavne godine (predmet; čl. 51 st. 1: "imaju ocjenu nedovoljan (1) iz najviše dva nastavna predmeta").
* feature `band` (`razredna` (od I. do V. razreda), `predmetna` (predmetna)): razredna (I.–V.) ili predmetna (VI.–IX.) nastava (čl. 34 st. 2: "Za učenike od I. do V. razreda nastava se organizira kao razredna, a za učenike od VI. do IX. razreda kao predmetna.").
* outcomes (MH-383): sets of what the end of the teaching year leads to for a pupil with a failing grade, lawful by membership (`PermOutcomes.oneOf`); each rule is a duty or a permission, and the clash is by stance (two duties: no common member; a permission and a duty: a member the duty does not list; two permissions: never). The values: the ways the act gives for a pupil with a failing grade at the end of the teaching year: moving up to the higher grade notwithstanding the grade (čl. 50 st. 1) or being sent to the make-up exam (čl. 51 st. 1); repeating follows the make-up exam (čl. 51 st. 2) or the absence of positive grades in every subject (čl. 48), which counts nothing, and is read outside the grid.
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: čl. 50 and 51 name no domain of pupils they undertake to decide in full; a pupil of grades I.–V. with two or more failing grades does not move up under čl. 48 (positive grades in every subject), which counts nothing, so a gap search over the count would only find that pupil.
* reading: Measure: the number of subjects graded 'nedovoljan (1)' at the end of the teaching year, a whole count. 'iz najviše jednog nastavnog predmeta' is at most one (le 1), 'iz najviše dva nastavna predmeta' at most two (le 2). Both presuppose at least one failing grade; at the point 0 the grid applies them, which is read as the pupil with positive grades in every subject who moves up under čl. 48.
* reading: Grade bands: čl. 34 st. 2 makes grades I.–V. class teaching and VI.–IX. subject teaching; čl. 50 st. 1 names 'od I. do V. razreda' (12/08 widened it from I.–IV.), čl. 51 st. 1 'Učenici predmetne nastave'. Grade I is graded descriptively (čl. 45 st. 1) and cannot repeat (čl. 50 st. 2); it stays in the class-teaching band, as čl. 50 st. 1 names it.
* reading: 'Iznimno od odredbe članka 46.' in čl. 50 st. 1 is read as the exception to the positive-grades rule of čl. 48 (the 12/04 numbering of the cross-reference is mechanical, not searched here). Čl. 50 st. 1 is a permission ('mogu prijeći', decided by the teachers' council, st. 3); čl. 51 st. 1 a duty ('upućuju se'). A permission clashes with a duty where it allows a conduct the duty does not make lawful.
* not modelled (unsupported): čl. 48, "Učenici koji na kraju školske godine imaju pozitivne ocjene iz svakog nastavnog predmeta prelaze u viši razred.": no count is written (positive grades in every subject); read: it is the case of no failing grade, which neither rule of the grid governs once their presupposition is read.
* not modelled (unsupported): čl. 50 st. 5, "Učenici od I. do V. razreda s teškoćama u razvoju ne ponavljaju razred": pupils with developmental difficulties on an adapted programme, a condition the grid does not count; within the class-teaching band it gives moving up, the outcome čl. 50 st. 1 permits.
* not modelled (unsupported): čl. 51 st. 2, "Učenici koji ne pristupe polaganju popravnog ispita ili ne polože popravni ispit ponavljaju razred.": the result of the make-up exam is not a count; it follows st. 1.
* not modelled (unsupported): čl. 51 st. 5, "Učenik završenog razreda koji na kraju nastavne godine ima ocjenu nedovoljan (1) iz jednog predmeta može polagati popravni ispit nakon proteka 15 dana od dana kada mu je priopćen opći uspjeh.": a date counted from the notice of general success (a computed date) for a pupil of the final grade; within the subject-teaching band it gives the make-up exam, the outcome of st. 1.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.K10Os50

open BihLaw.Threshold BihLaw.Discovery
open BihLaw.Search (Stance)

/-- The source of a provision of the Zakon o osnovnom školstvu (Narodne novine Hercegbosanske županije 12/04, 12/08). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08", article }

/-- razredna (I.–V.) ili predmetna (VI.–IX.) nastava (čl. 34 st. 2: "Za učenike od I. do V. razreda nastava se organizira kao razredna, a za učenike od VI. do IX. razreda kao predmetna."). -/
inductive Band where
  /-- od I. do V. razreda (čl. 34 st. 2) -/
  | razredna
  /-- predmetna (čl. 34 st. 2) -/
  | predmetna
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- razredna (I.–V.) ili predmetna (VI.–IX.) nastava (čl. 34 st. 2: "Za učenike od I. do V. razreda nastava se organizira kao razredna, a za učenike od VI. do IX. razreda kao predmetna.") -/
  band : Band
  deriving DecidableEq, Repr

/-- band = razredna -/
def a0 : Features := ⟨.razredna⟩
/-- band = predmetna -/
def a1 : Features := ⟨.predmetna⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- what the end of the teaching year leads to for a pupil with a failing grade. -/
inductive Outcome where
  /-- u viši razred mogu prijeći (čl. 50 st. 1: "u viši razred mogu prijeći i učenici od I. do V. razreda.") -/
  | prelazi
  /-- upućuju se na popravni ispit (čl. 51 st. 1: "upućuju se na popravni ispit") -/
  | popravni
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj nastavnih predmeta s ocjenom nedovoljan (1) na kraju nastavne godine", unit := "predmet" }]

/-- čl. 50 st. 1, its own conditions: "Iznimno od odredbe članka 46. ovog Zakona u viši razred mogu prijeći i učenici od I. do V. razreda. koji na kraju nastavne godine iz najviše jednog nastavnog predmeta imaju ocjenu nedovoljan (1)." A permission ("mogu prijeći"). -/
def c50_1 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 50 st. 1", [⟨fun f => decide (f.band = .razredna), (.atom (.cmp 0 .le 1 "predmet"))⟩], (.permission, [Outcome.prelazi])⟩
def g50_1 : FRule Features (Stance × List Outcome) := c50_1
/-- čl. 51 st. 1, its own conditions: "Učenici predmetne nastave koji na kraju nastavne godine imaju ocjenu nedovoljan (1) iz najviše dva nastavna predmeta upućuju se na popravni ispit." A duty ("upućuju se"). -/
def c51_1 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 51 st. 1", [⟨fun f => decide (f.band = .predmetna), (.atom (.cmp 0 .le 2 "predmet"))⟩], (.duty, [Outcome.popravni])⟩
def g51_1 : FRule Features (Stance × List Outcome) := c51_1

def rules : List (FRule Features (Stance × List Outcome)) :=
  [g50_1, g51_1]

def schedule : FSchedule Features (Stance × List Outcome) :=
  { measures := measures, rules := rules, clash := (PermOutcomes.oneOf Outcome).clashS }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c50_1 : Text.g50_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g50_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c51_1 : Text.g51_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g51_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.K10Os50
