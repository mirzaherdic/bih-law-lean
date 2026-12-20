import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZdkOs53

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zdk-os-53.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ZDK Zakon o osnovnoj školi čl. 53 st. 2, 3, 5, 6, 7: whether a pupil of grades II–IX moves up, repeats or completes elsewhere, by grade and number of failing grades at the end of the second half-year.

* act: Zakon o osnovnoj školi, Službene novine Zeničko-dobojskog kantona 3/18; jurisdiction `canton-zenicko-dobojski`, rank `law`;
  version: 3/18 as published (never amended, meta.json).
* situation: A pupil of a regular primary school in grades II to IX (numerical grading, čl. 50 st. 2 and 4) at the end of the teaching year, i.e. of the second half-year (čl. 30), by the band of grades the paragraphs of čl. 53 name and the number of failing grades ('nedovoljan (1)').
* measures: broj nedovoljnih ocjena na kraju drugog polugodišta (nedovoljna ocjena; čl. 53 st. 5: "Učenik koji na kraju drugog polugodišta ima tri i više nedovoljnih ocjena").
* feature `grade` (`g23` (II i III razreda), `g45` (IV i V razreda), `g68` (od VI do VIII razreda), `g9` (devetog razreda)): razred koji učenik pohađa (II–IX) (čl. 50 st. 4: "Ocjenjivanje od II do IX razreda je brojčano.").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: čl. 53 states no domain of its own; a gap search would list the pupils of grades VI–IX with one or two failing grades, whom st. 1 sends to the make-up exam (a step before the decision, outside the grid; st. 5 second limb then decides), and pupils with no failing grade, whose moving up čl. 53 does not address; neither is a defect of the article.
* reading: Measure: the number of failing grades ('nedovoljan (1)', 'nedovoljne ocjene', 'nedovoljne zaključne brojčane ocjene': the final numerical grades of the year, čl. 50 st. 2) at the end of the teaching year, a whole count. 'jednu ili više' is at least one (ge 1), 'jednu ili dvije' one to two (ge 1, le 2: a whole count that is one or two), 'tri i više' at least three (ge 3), 'više od dvije' above two (gt 2).
* reading: 'Na kraju nastavne godine' (st. 2) and 'na kraju drugog polugodišta' (st. 3, 5) are one moment: the teaching year ends with the second half-year (čl. 30). St. 6 and 7 name no moment; they speak of the final grades of grade IX, read at the same moment.
* reading: Grade bands: the feature takes the bands the paragraphs name (II–III, IV–V, VI–VIII, IX). Grade I is left out of the situation for every rule alike: its assessment is descriptive and it has no numerical failing grades (čl. 50 st. 3), so st. 5 cannot reach it and st. 2 reaches it by another condition ('postignuća … nisu zadovoljavajuća').
* reading: The outcome is the decision at the end of the year: moving up (st. 2, 3), repeating (st. 5), or not repeating and completing by exams under the Zakon o obrazovanju odraslih (st. 6, 7). Two different decisions for one pupil clash (Outcomes.exact). St. 6 and 7 are read as special rules for grade IX with an express negation of repeating ('ne ponavlja razred'); whether such a collision with st. 5 is settled is the grid's priority verdict (a strictly narrower condition).
* not modelled (unsupported): čl. 53 st. 1, "upućuje se na popravni ispit u augustovskom ispitnom roku": the make-up exam is a step before the decision, not a decision of the outcome type; a pupil who fails it is sent to repeat by st. 5 second limb (outside too), or by st. 6 for grade IX.
* not modelled (unsupported): čl. 53 st. 4, "koji po treći put stekne uslov za prevođenje u naredni razred ponavlja razred koji je posljednji pohađao": an ordinal ('po treći put'), how many times the pupil has met the condition of st. 2 or 3, not a count of failing grades; read: it takes the third-time pupil out of st. 2 and 3 and sends it to repeat, the outcome st. 5 also gives, so it removes no collision for a pupil who meets the condition for the first time.
* not modelled (unsupported): čl. 53 st. 5, "učenik koji ne položi popravni ispit upućuje se da ponovi razred": the result of the make-up exam is not a count; the second limb of st. 5.
* not modelled (unsupported): čl. 53 st. 8, "imaju nedovoljnu ocjenu iz glavnog predmeta (instrumenta) ne mogu nastaviti dalje školovanje u školi": parallel music schools: a failing grade in one named subject, not a count; another kind of school.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZdkOs53

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o osnovnoj školi (Službene novine Zeničko-dobojskog kantona 3/18). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Zeničko-dobojskog kantona 3/18", article }

/-- razred koji učenik pohađa (II–IX) (čl. 50 st. 4: "Ocjenjivanje od II do IX razreda je brojčano."). -/
inductive Grade where
  /-- II i III razreda (čl. 53 st. 2) -/
  | g23
  /-- IV i V razreda (čl. 53 st. 3) -/
  | g45
  /-- od VI do VIII razreda (čl. 53 st. 1) -/
  | g68
  /-- devetog razreda (čl. 53 st. 6) -/
  | g9
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- razred koji učenik pohađa (II–IX) (čl. 50 st. 4: "Ocjenjivanje od II do IX razreda je brojčano.") -/
  grade : Grade
  deriving DecidableEq, Repr

/-- grade = g23 -/
def a0 : Features := ⟨.g23⟩
/-- grade = g45 -/
def a1 : Features := ⟨.g45⟩
/-- grade = g68 -/
def a2 : Features := ⟨.g68⟩
/-- grade = g9 -/
def a3 : Features := ⟨.g9⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- what happens to the pupil at the end of the second half-year: moves up, repeats the grade, or does not repeat and completes the education begun by exams under the Zakon o obrazovanju odraslih. -/
inductive Outcome where
  /-- u naredni razred -/
  | prevodi
  /-- upućuje se da ponovi razred -/
  | ponavlja
  /-- završava započeto obrazovanje -/
  | zavrsava
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj nedovoljnih ocjena na kraju drugog polugodišta", unit := "nedovoljna ocjena" }]

/-- čl. 53 st. 2, its own conditions: "učenici II i III razreda koji na kraju nastavne godine imaju jednu ili više ocjena nedovoljan (1) prevode se u naredni razred." -/
def c53_2 : FRule Features Outcome :=
  ⟨"čl. 53 st. 2", [⟨fun f => decide (f.grade = .g23), (.atom (.cmp 0 .ge 1 "nedovoljna ocjena"))⟩], Outcome.prevodi⟩
def g53_2 : FRule Features Outcome := c53_2
/-- čl. 53 st. 3, its own conditions: "Učenik IV i V razreda koji na kraju drugog polugodišta ima jednu ili dvije ocjene nedovoljan (1) prevodi se u naredni razred." -/
def c53_3 : FRule Features Outcome :=
  ⟨"čl. 53 st. 3", [⟨fun f => decide (f.grade = .g45), (.and (.atom (.cmp 0 .ge 1 "nedovoljna ocjena")) (.atom (.cmp 0 .le 2 "nedovoljna ocjena")))⟩], Outcome.prevodi⟩
def g53_3 : FRule Features Outcome := c53_3
/-- čl. 53 st. 5, its own conditions: "Učenik koji na kraju drugog polugodišta ima tri i više nedovoljnih ocjena i učenik koji ne položi popravni ispit upućuje se da ponovi razred." -/
def c53_5 : FRule Features Outcome :=
  ⟨"čl. 53 st. 5", [⟨fun _ => true, (.atom (.cmp 0 .ge 3 "nedovoljna ocjena"))⟩], Outcome.ponavlja⟩
def g53_5 : FRule Features Outcome := c53_5
/-- čl. 53 st. 6, its own conditions: "Učenik devetog razreda koji ima jednu ili dvije nedovoljne zaključne brojčane ocjene ili ne položi popravni ispit, odnosno ne pristupi popravnom ispitu, ne ponavlja razred već završava započeto obrazovanje u istoj školi" -/
def c53_6 : FRule Features Outcome :=
  ⟨"čl. 53 st. 6", [⟨fun f => decide (f.grade = .g9), (.and (.atom (.cmp 0 .ge 1 "nedovoljna ocjena")) (.atom (.cmp 0 .le 2 "nedovoljna ocjena")))⟩], Outcome.zavrsava⟩
def g53_6 : FRule Features Outcome := c53_6
/-- čl. 53 st. 7, its own conditions: "Učenik devetog razreda koji ima više od dvije nedovoljne zaključne brojčane ocjene ne ponavlja razred, već završava započeto obrazovanje u istoj školi" -/
def c53_7 : FRule Features Outcome :=
  ⟨"čl. 53 st. 7", [⟨fun f => decide (f.grade = .g9), (.atom (.cmp 0 .gt 2 "nedovoljna ocjena"))⟩], Outcome.zavrsava⟩
def g53_7 : FRule Features Outcome := c53_7

def rules : List (FRule Features Outcome) :=
  [g53_2, g53_3, g53_5, g53_6, g53_7]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([3], "čl. 53 st. 2", "čl. 53 st. 5"),
      ([3], "čl. 53 st. 5", "čl. 53 st. 2")] := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([3], "čl. 53 st. 5", "čl. 53 st. 7"),
      ([3], "čl. 53 st. 7", "čl. 53 st. 5")] := by decide

theorem text_reach_c53_2 : Text.g53_2.Holds a0 (Logic.vecFun [1]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g53_2.cond a0) = .found [[1]] by decide)
    (List.Mem.head _)

theorem text_reach_c53_3 : Text.g53_3.Holds a1 (Logic.vecFun [1]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g53_3.cond a1) = .found [[1]] by decide)
    (List.Mem.head _)

theorem text_reach_c53_5 : Text.g53_5.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g53_5.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c53_6 : Text.g53_6.Holds a3 (Logic.vecFun [1]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g53_6.cond a3) = .found [[1]] by decide)
    (List.Mem.head _)

theorem text_reach_c53_7 : Text.g53_7.Holds a3 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g53_7.cond a3) = .found [[3]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A pupil of a regular primary school in grades II to IX (numerical grading, čl. 50 st. 2 and 4) at the end of the teaching year, i.e. of the second half-year (čl. 30), by the band of grades the paragraphs of čl. 53 name and the number of failing grades ('nedovoljan (1)'). -/
structure Pupil where
  /-- razred koji učenik pohađa (II–IX) -/
  grade : Grade
  /-- broj nedovoljnih ocjena na kraju drugog polugodišta, in nedovoljna ocjena -/
  fails : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Pupil`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Pupil where
  measures := Text.measures
  read s _ := s.fails
  build x := ⟨.g23, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Pupil`. -/
def feat (s : Pupil) : Features := ⟨s.grade⟩

/-- čl. 53 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c53_2 : Norm Pupil Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 53 st. 2") Text.c53_2 []

/-- čl. 53 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c53_5 : Norm Pupil Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 53 st. 5") Text.c53_5 []

/-- čl. 53 st. 7, a duty with no exception written elsewhere. -/
abbrev n_c53_7 : Norm Pupil Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 53 st. 7") Text.c53_7 []

theorem collide_c53_2_c53_5 : Collide n_c53_2 n_c53_5 ⟨.g23, 3⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 53 st. 2 only, one under čl. 53 st. 5 only): no
priority rule settles the collision. -/
theorem genuine_c53_2_c53_5 : GenuineConflictAt n_c53_2 n_c53_5 ⟨.g23, 3⟩ :=
  ⟨collide_c53_2_c53_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.g23, 1⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.g45, 3⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c53_5_c53_7 : Collide n_c53_5 n_c53_7 ⟨.g9, 3⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 53 st. 7 is strictly narrower than čl. 53 st. 5 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c53_5_c53_7 : Settled n_c53_7 n_c53_5 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.g23, 3⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c53_5_c53_7 : ¬ GenuineConflict n_c53_5 n_c53_7 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c53_5_c53_7)

end BihLaw.Discovery.ZdkOs53
