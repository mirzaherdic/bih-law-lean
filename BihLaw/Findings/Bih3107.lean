import BihLaw.Defeasible

/-!
# BIH-3107: at least one written check in every subject (čl. 10 st. 1) vs written checks only where the curriculum prescribes them (čl. 23 st. 1)

Formalized in MH-3030. The two provisions stand in one rulebook of the Ministry, "Pravilnik o praćenju napredovanja, provjeravanju i ocjenjivanju učenika u osnovnoj školi":

* čl. 10 st. 1 ("the minimum"): 'Učenikov uspjeh u svakome predmetu ocjenjuje se, prema elementima iz članka 9. ovoga Pravilnika, najmanje kroz jedno pisano i jedno usmeno provjeravanje i ocjenjivanje,
  u pojedinom polugodištu, ako nastavnim planom i programom nije propisano drugačije.'
* čl. 23 st. 1 ("the limit"): 'Učenika se provjerava pisanim oblikom i ocjenjuje samo iz onih nastavnih predmeta za koje su nastavnim planom i programom propisani pisani oblici provjeravanja.'
* čl. 23 st. 3: 'Ako nastavnim planom i programom nisu propisani pisani oblici provjeravanja, usvojenost nastavnih sadržaja i razvijenost vještina i sposobnosti može se u jednom polugodištu provjeravati
  ovisno o godišnjem broju sati', once to four times; st. 4: 'Iznimno od stavka (3) ovoga članka, učenike mlađe školske dobi može se i češće provjeravati pisanim oblikom.'
* čl. 23 st. 5: 'Iznimno od stavka (1) ovoga članka, učenici s teškoćama mogu se pisanim oblikom provjeravati i ocjenjivati iz svih nastavnih predmeta.'
* čl. 2 st. 5: 'Svako praćenje napredovanja i provjeravanje ne mora nužno završiti ocjenjivanjem.' So st. 3 and 4, which say 'provjeravati' and not 'ocjenjivati', have a use without a grade
  (čl. 22: the initial test; čl. 27: short checks for monitoring only).
* čl. 13 st. 1, 2: the curricula prescribe the forms of checking; 'Ako oblici … nisu propisani, određuje ih samostalno učitelj odnosno nastavnik sukladno … odredbama ovoga Pravilnika.'
* čl. 30: pupils with difficulties on programmes for independent living get no numerical grade; the witness is not one of them.

Readings taken, each with the other one proved as a control:

1. **A curriculum that says nothing of written forms "prescribes" nothing otherwise.** Čl. 13 st. 2 and čl. 23 st. 3 treat a curriculum that leaves the forms open as one where they 'nisu propisani'. An inference.
2. **The proviso 'ako nastavnim planom i programom nije propisano drugačije' is a condition of the minimum**, written in its own sentence, so it stands in `scope`.
   The conditions then cross: the limit also covers subjects whose curriculum excludes written forms, the minimum also those with prescribed ones. Taken as an exception
   of a rule for every subject, the limit is the narrower rule and prevails (`settled_if_proviso_is_exception`). No words of the rulebook decide between the two.
3. **čl. 23 st. 3 does not allow graded written checks.** It has the same condition the limit is about (no prescribed written forms), so as an exception it would leave the limit no
   case at all (`limit_empty_if_st3_allows`), and čl. 23 st. 5 would allow pupils with difficulties what everyone could already be given. An inference.
-/

namespace BihLaw.Findings.Bih3107

/-- What the subject's curriculum says about written forms of checking. -/
inductive Curriculum where
  /-- It prescribes them. -/
  | prescribed
  /-- It says nothing of them. -/
  | silent
  /-- It prescribes otherwise: no written checks in this subject. -/
  | excluded
  deriving DecidableEq

/-- One subject, one pupil who attends it, one half-year. -/
structure HalfYear where
  curriculum : Curriculum
  /-- 'učenici s teškoćama' -/
  pupilWithDifficulties : Bool

/-- How the teacher checks the pupil in the half-year. -/
structure Checks where
  gradedWritten : Nat
  ungradedWritten : Nat
  gradedOral : Nat

def act : String := "Pravilnik o praćenju napredovanja, provjeravanju i ocjenjivanju učenika u osnovnoj školi"

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := act,
    gazette := "Službene novine Srednjobosanskog kantona 5/10, 7/16, 7/20", article := article }

/-- The minimum, čl. 10 st. 1. Conditions: 'u svakom(e) predmetu', 'u pojedinom polugodištu', 'ako nastavnim planom i programom nije propisano drugačije'.
Content: at least one written and one oral check, each graded ('provjeravanje i ocjenjivanje'). -/
def minimum : Norm HalfYear Checks where
  source := src "čl. 10 st. 1"
  scope s := s.curriculum ≠ .excluded
  deontic := .duty fun _ c => 1 ≤ c.gradedWritten ∧ 1 ≤ c.gradedOral

/-- čl. 23 st. 5: 'Iznimno od' st. 1, pupils with difficulties may be checked and graded in writing in all subjects. -/
def difficulties : Exception HalfYear where
  source := src "čl. 23 st. 5"
  holds s := s.pupilWithDifficulties = true

/-- The limit, čl. 23 st. 1: written checking and grading 'samo iz onih nastavnih predmeta za koje su nastavnim planom i programom propisani pisani oblici provjeravanja'.
So where the curriculum prescribes none, no graded written check. An ungraded one is not caught ('provjerava pisanim oblikom i ocjenjuje'). -/
def limit : Norm HalfYear Checks where
  source := src "čl. 23 st. 1"
  scope s := s.curriculum ≠ .prescribed
  exceptions := [difficulties]
  deontic := .duty fun _ c => c.gradedWritten = 0

/-- Neither provision is settled over the other: one act, conditions that cross, no clause on priority. -/
theorem unsettled : ¬ Settled minimum limit ∧ ¬ Settled limit minimum :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨.prescribed, false⟩) (fun h => Curriculum.noConfusion h) (fun h => h rfl))
    (not_moreSpecific_of (t := ⟨.excluded, false⟩) (fun h => Curriculum.noConfusion h) (fun h => h rfl))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A subject whose curriculum is silent on written forms, a pupil without difficulties (third grade or later, so that grades are numerical). -/
def witness : HalfYear := ⟨.silent, false⟩

theorem limit_applies : limit.applies witness := by
  refine ⟨fun h => Curriculum.noConfusion h, ?_⟩
  intro e he
  rw [List.mem_singleton.1 he]
  exact fun h => Bool.noConfusion h

theorem minimum_applies : minimum.applies witness := by
  refine ⟨fun h => Curriculum.noConfusion h, ?_⟩
  intro e he
  cases he

/-- The witness in words: the curriculum of the subject says nothing of written forms. It prescribes nothing otherwise, so čl. 10 st. 1 asks for a graded written check in the half-year;
it prescribes no written forms, so čl. 23 st. 1 forbids one. The pupil has no difficulties that would bring in čl. 23 st. 5. -/
theorem conflict : GenuineConflict minimum limit :=
  ⟨witness, ⟨minimum_applies, limit_applies, fun c h => by
    have h1 : 1 ≤ c.gradedWritten := h.1.1
    have h2 : c.gradedWritten = 0 := h.2
    omega⟩, unsettled⟩

/-! ## Controls -/

/-- The minimum if a curriculum without written forms already prescribes otherwise. -/
def minimumIfSilenceCounts : Norm HalfYear Checks :=
  { minimum with scope := fun s => s.curriculum = .prescribed }

/-- Then the two never meet. -/
theorem not_genuine_if_silence_counts : ¬ GenuineConflict minimumIfSilenceCounts limit :=
  fun ⟨_, hc, _⟩ => hc.2.1.1 hc.1.1

/-- 'ako nastavnim planom i programom nije propisano drugačije', taken as an exception. -/
def proviso : Exception HalfYear where
  source := src "čl. 10 st. 1"
  holds s := s.curriculum = .excluded

/-- The minimum as a rule for every subject, with the proviso as its exception. -/
def minimumForAll : Norm HalfYear Checks :=
  { minimum with scope := fun _ => True, exceptions := proviso :: minimum.exceptions }

/-- Then the limit is the narrower rule of the same act and prevails: no defect. -/
theorem settled_if_proviso_is_exception : Settled limit minimumForAll :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨.prescribed, false⟩, trivial, fun h => h rfl⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The limit if čl. 23 st. 3 allowed graded written checks where the curriculum prescribes none. -/
def limitIfSt3Allows : Norm HalfYear Checks :=
  { limit with exceptions := [difficulties, { source := src "čl. 23 st. 3", holds := fun s => s.curriculum ≠ .prescribed }] }

/-- On that reading the limit governs nothing at all, which speaks against the reading. -/
theorem limit_empty_if_st3_allows (s : HalfYear) : ¬ limitIfSt3Allows.applies s :=
  fun h => h.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) h.1

/-- Nothing collides for a pupil with difficulties. -/
theorem no_collision_with_difficulties (s : HalfYear) (h : s.pupilWithDifficulties = true) : ¬ Collide minimum limit s :=
  not_collide_of_defeated_right ⟨difficulties, List.mem_singleton.2 rfl, h⟩

/-- The minimum if an ungraded written check were enough beside a graded oral one. -/
def minimumUngraded : Norm HalfYear Checks :=
  { minimum with deontic := .duty fun _ c => 1 ≤ c.gradedWritten + c.ungradedWritten ∧ 1 ≤ c.gradedOral }

/-- Then one ungraded written check and one oral grade keep both. Against it: 'pisano … provjeravanje i ocjenjivanje'. -/
theorem no_collision_if_ungraded_suffices (s : HalfYear) : ¬ Collide minimumUngraded limit s :=
  fun h => h.2.2 ⟨0, 1, 1⟩ ⟨⟨by decide, by decide⟩, rfl⟩

end BihLaw.Findings.Bih3107
