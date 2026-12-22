import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.HnkOs62

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/hnk-os-62.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

HNK Zakon o osnovnom odgoju i obrazovanju čl. 62 st. 1 and čl. 65 st. 1: moving up with a failing grade or the make-up exam, by the grade band and the number of failed subjects.

* act: Zakon o osnovnom odgoju i obrazovanju, Narodne novine Hercegovačko-neretvanske županije 5/00, 4/04, 5/04, 1/14, 7/16, 7/22; jurisdiction `canton-hercegovacko-neretvanski`, rank `law`;
  version: the unofficial consolidation in corpus (to 7/16, with 7/22 from the Assembly's minutes); no gazette page read.
* situation: A primary-school pupil at the end of the teaching year, by the grade band čl. 62 and 65 name (I–III, IV–IX) and the number of subjects failed.
* measures: broj predmeta s ocjenom nedovoljan na kraju nastavne godine (predmet; čl. 65 st. 1: "imaju ocjenu nedovoljan (I.) iz najviše dva predmeta").
* feature `band` (`g13` (prvog (I.), drugog (II.) i trećeg (III.) razreda), `g49` (čevrtog (IV.) i petog (V.), šestog, sedmog (VII.), osmog (VIII.) i devetog (IX.))): razred koji učenik pohađa (čl. 62 st. 1: "učenici prvog (I.), drugog (II.) i trećeg (III.) razreda").
* outcomes (MH-383): sets of what the end of the teaching year leads to for a pupil with a failing grade, lawful by membership (`PermOutcomes.oneOf`); each rule is a duty or a permission, and the clash is by stance (two duties: no common member; a permission and a duty: a member the duty does not list; two permissions: never). The values: the ways the act gives for a pupil with a failing grade at the end of the teaching year: moving up (čl. 62 st. 1), the make-up exam (čl. 65 st. 1), repeating the grade (čl. 65 st. 2)
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: čl. 62 and 65 name no domain of pupils they undertake to decide in full, and čl. 58 st. 3 and čl. 66 st. 4 leave assessment and the exams to Ministry bylaws that are not in corpus; read by hand: no article names a pupil of grades I–III with two or more failed subjects or of grades IV–IX with three or more.
* reading: Measure: the number of subjects failed at the end of the teaching year, a whole count. 'najviše jednog' is at most one, 'najviše dva' at most two. Both provisions speak of a pupil who has failed something; the lower end (one) is not printed as a count and is left out, which only widens the two rules, so 'no overlap' also holds for the narrower ones.
* reading: 'nisu zadovoljili, odnosno prolazno ocijenjeni iz najviše jednog predmeta' (čl. 62) is read as not satisfying, or not having a passing grade, in at most one subject.
* reading: The bands are the grades the two provisions list; 'čevrtog' is a misprint of 'četvrtog', and 'šestog' is printed without its numeral.
* reading: St. 1 of čl. 65 is a duty ('upućuju se'), st. 1 of čl. 62 a permission ('mogu').
* not modelled (unsupported): čl. 62 st. 2, "ne može prijeći dva puta uzastopno viši razred": a condition on the year before (the same subject failed twice), not a count of failed subjects. Read: an express limit on st. 1.
* not modelled (unsupported): čl. 64 st. 1, "ne ponavljaju razred, već se prevode u viši razred": 'prevode se' is not among the stance words the evidence check reads. Read: pupils with difficulties in grades I–IV move up whatever they failed, the express exception for them to čl. 62 st. 2 and čl. 65 (as MH-212 and MH-230 read the like rules).
* not modelled (unsupported): čl. 65 st. 2, "ne pristupe polaganju popravnog ispita": the result of the make-up exam is not a count; a later step for the pupil of st. 1.
* not modelled (unsupported): čl. 65 st. 5, "ima ocjenu nedovoljan (1) iz jednog predmeta može polagati popravni ispit nakon proteka petnaest (15) dana": a bare count ('iz jednog predmeta', exactly one) with no endpoint word. Read: an earlier sitting of the same exam for a ninth-grader, the special rule to st. 3; the second consolidation says eighth grade here.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.HnkOs62

open BihLaw.Threshold BihLaw.Discovery
open BihLaw.Search (Stance)

/-- The source of a provision of the Zakon o osnovnom odgoju i obrazovanju (Narodne novine Hercegovačko-neretvanske županije 5/00, 4/04, 5/04, 1/14, 7/16, 7/22). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00, 4/04, 5/04, 1/14, 7/16, 7/22", article }

/-- razred koji učenik pohađa (čl. 62 st. 1: "učenici prvog (I.), drugog (II.) i trećeg (III.) razreda"). -/
inductive Band where
  /-- prvog (I.), drugog (II.) i trećeg (III.) razreda (čl. 62 st. 1) -/
  | g13
  /-- čevrtog (IV.) i petog (V.), šestog, sedmog (VII.), osmog (VIII.) i devetog (IX.) (čl. 65 st. 1) -/
  | g49
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- razred koji učenik pohađa (čl. 62 st. 1: "učenici prvog (I.), drugog (II.) i trećeg (III.) razreda") -/
  band : Band
  deriving DecidableEq, Repr

/-- band = g13 -/
def a0 : Features := ⟨.g13⟩
/-- band = g49 -/
def a1 : Features := ⟨.g49⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- what the end of the teaching year leads to for a pupil with a failing grade. -/
inductive Outcome where
  /-- u viši razred mogu prijeći (čl. 62 st. 1: "u viši razred mogu prijeći") -/
  | prelazi
  /-- upućuju se na popravni ispit (čl. 65 st. 1: "upućuju se na popravni ispit") -/
  | popravni
  /-- ponavljaju razred (čl. 65 st. 2: "ponavljaju razred") -/
  | ponavlja
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj predmeta s ocjenom nedovoljan na kraju nastavne godine", unit := "predmet" }]

/-- čl. 62 st. 1, its own conditions: "u viši razred mogu prijeći i učenici prvog (I.), drugog (II.) i trećeg (III.) razreda koji na kraju nastavne godine nisu zadovoljili, odnosno prolazno ocijenjeni iz najviše jednog predmeta." A permission ("mogu prijeći"). -/
def c62_1 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 62 st. 1", [⟨fun f => decide (f.band = .g13), (.atom (.cmp 0 .le 1 "predmet"))⟩], (.permission, [Outcome.prelazi])⟩
def g62_1 : FRule Features (Stance × List Outcome) := c62_1
/-- čl. 65 st. 1, its own conditions: "Učenici čevrtog (IV.) i petog (V.), šestog, sedmog (VII.), osmog (VIII.) i devetog (IX.) koji na kraju nastavne godine imaju ocjenu nedovoljan (I.) iz najviše dva predmeta upućuju se na popravni ispit." A duty ("upućuju se"). -/
def c65_1 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 65 st. 1", [⟨fun f => decide (f.band = .g49), (.atom (.cmp 0 .le 2 "predmet"))⟩], (.duty, [Outcome.popravni])⟩
def g65_1 : FRule Features (Stance × List Outcome) := c65_1

def rules : List (FRule Features (Stance × List Outcome)) :=
  [g62_1, g65_1]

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

theorem text_reach_c62_1 : Text.g62_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g62_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c65_1 : Text.g65_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g65_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.HnkOs62
