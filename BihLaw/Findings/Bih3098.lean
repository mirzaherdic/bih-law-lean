import BihLaw.Defeasible

/-!
# BIH-3098: at least one written test in every subject (čl. 19 st. 1) vs written tests only where the curriculum prescribes them (čl. 15 st. 1)

Formalized in MH-3030. The two provisions stand in one rulebook of the Ministry, "Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj školi":

* čl. 19 st. 1 ("the minimum"): 'Učenikov uspjeh u svakom predmetu ocjenjuje se, prema elementima iz člana 18. ovoga pravilnika, najmanje kroz jedno pisano i jedno usmeno provjeravanje i ocjenjivanje,
  u pojedinom polugodištu, ako nastavnim planom i programom nije propisano drugačije.'
* čl. 15 st. 1 ("the limit"): 'Učenikovo znanje se provjerava pisanim oblikom i ocjenjuje samo iz onih nastavnih predmeta za koje su nastavnim planom i programom propisani pisani oblici provjeravanja.'
* čl. 15 st. 3: 'Ako nastavnim planom i programom nisu propisani pisani oblici provjeravanja, usvojenost nastavnih sadržaja i razvijenost vještina i sposobnosti može se u jednom polugodištu provjeravati
  ovisno o godišnjem broju časova', once to four times.
* čl. 15 st. 4: 'Iznimno od stava (1) ovoga člana, učenici s teškoćama mogu se pisanim oblikom provjeravati i ocjenjivati iz svih nastavnih predmeta.'
* čl. 14 st. 1: 'Pisanim provjeravanjem smatraju se svi pisani oblici provjere koji rezultiraju ocjenom učenikove pisane zadaće.' The initial test of čl. 12 is not graded, so it does not count for čl. 19.
* čl. 17 st. 6: 'U iznimnim situacijama moguće je odgoditi planiranu pisanu provjeru ili odustati od pisanoga provjeravanja utvrđenog "okvirnim vremenskim planom pisanih provjera".'
* čl. 23 st. 1, 2: the curricula prescribe the forms of testing; 'Ako oblici … nisu propisani, određuje ih samostalno nastavnik u skladu sa … odredbama ovoga pravilnika.'
* čl. 10 st. 4: in art schools commissions of those schools determine the ways of assessment; they are left out of the situation type, so from both norms alike.

Readings taken, each with the other one proved as a control:

1. **A curriculum that says nothing of written forms "prescribes" nothing otherwise.** Čl. 23 st. 2 and čl. 15 st. 3 treat a curriculum that leaves the forms open as one where they 'nisu propisani'. An inference.
2. **The proviso 'ako nastavnim planom i programom nije propisano drugačije' is a condition of the minimum**, written in its own sentence, so it stands in `scope`.
   The conditions then cross: the limit also covers subjects whose curriculum excludes written forms, the minimum also those with prescribed ones. Taken as an exception
   of a rule for every subject, the limit is the narrower rule and prevails (`settled_if_proviso_is_exception`). No words of the rulebook decide between the two.
3. **čl. 15 st. 3 does not allow graded written tests.** It has the same condition the limit is about (no prescribed written forms), so as an exception it would leave the limit no
   case at all (`limit_empty_if_st3_allows`), and čl. 15 st. 4 would allow pupils with difficulties what everyone could already be given. An inference.
-/

namespace BihLaw.Findings.Bih3098

/-- What the subject's curriculum says about written forms of testing. -/
inductive Curriculum where
  /-- It prescribes them. -/
  | prescribed
  /-- It says nothing of them. -/
  | silent
  /-- It prescribes otherwise: no written tests in this subject. -/
  | excluded
  deriving DecidableEq

/-- One subject, one pupil who attends it, one half-year, in a secondary school that is not an art school. -/
structure HalfYear where
  curriculum : Curriculum
  /-- 'učenici s teškoćama' -/
  pupilWithDifficulties : Bool
  /-- The planned written test was given up in an exceptional situation under čl. 17 st. 6. -/
  givenUp : Bool

/-- How the teacher tests the pupil in the half-year. -/
structure Checks where
  gradedWritten : Nat
  ungradedWritten : Nat
  gradedOral : Nat

def act : String := "Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj školi"

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := act,
    gazette := "Službene novine Srednjobosanskog kantona 4/13", article := article }

/-- čl. 17 st. 6: 'U iznimnim situacijama moguće je … odustati od pisanoga provjeravanja', decided by the teacher, the pedagogue and the director. -/
def testGivenUp : Exception HalfYear where
  source := src "čl. 17 st. 6"
  holds s := s.givenUp = true

/-- The minimum, čl. 19 st. 1. Conditions: 'u svakom(e) predmetu', 'u pojedinom polugodištu', 'ako nastavnim planom i programom nije propisano drugačije'.
Content: at least one written and one oral test, each graded ('provjeravanje i ocjenjivanje'). Exception: a planned written test given up under čl. 17 st. 6. -/
def minimum : Norm HalfYear Checks where
  source := src "čl. 19 st. 1"
  scope s := s.curriculum ≠ .excluded
  exceptions := [testGivenUp]
  deontic := .duty fun _ c => 1 ≤ c.gradedWritten ∧ 1 ≤ c.gradedOral

/-- čl. 15 st. 4: 'Iznimno od' st. 1, pupils with difficulties may be tested and graded in writing in all subjects. -/
def difficulties : Exception HalfYear where
  source := src "čl. 15 st. 4"
  holds s := s.pupilWithDifficulties = true

/-- The limit, čl. 15 st. 1: written testing and grading 'samo iz onih nastavnih predmeta za koje su nastavnim planom i programom propisani pisani oblici provjeravanja'.
So where the curriculum prescribes none, no graded written test. An ungraded one is not caught ('provjerava pisanim oblikom i ocjenjuje'). -/
def limit : Norm HalfYear Checks where
  source := src "čl. 15 st. 1"
  scope s := s.curriculum ≠ .prescribed
  exceptions := [difficulties]
  deontic := .duty fun _ c => c.gradedWritten = 0

/-- Neither provision is settled over the other: one act, conditions that cross, no clause on priority. -/
theorem unsettled : ¬ Settled minimum limit ∧ ¬ Settled limit minimum :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨.prescribed, false, false⟩) (fun h => Curriculum.noConfusion h) (fun h => h rfl))
    (not_moreSpecific_of (t := ⟨.excluded, false, false⟩) (fun h => Curriculum.noConfusion h) (fun h => h rfl))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A subject whose curriculum is silent on written forms, a pupil without difficulties, no exceptional situation. -/
def witness : HalfYear := ⟨.silent, false, false⟩

theorem limit_applies : limit.applies witness := by
  refine ⟨fun h => Curriculum.noConfusion h, ?_⟩
  intro e he
  rw [List.mem_singleton.1 he]
  exact fun h => Bool.noConfusion h

theorem minimum_applies : minimum.applies witness := by
  refine ⟨fun h => Curriculum.noConfusion h, ?_⟩
  intro e he
  rw [List.mem_singleton.1 he]
  exact fun h => Bool.noConfusion h

/-- The witness in words: the curriculum of the subject says nothing of written forms. It prescribes nothing otherwise, so čl. 19 st. 1 asks for a graded written test in the half-year;
it prescribes no written forms, so čl. 15 st. 1 forbids one. The pupil has no difficulties that would bring in čl. 15 st. 4. -/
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
  source := src "čl. 19 st. 1"
  holds s := s.curriculum = .excluded

/-- The minimum as a rule for every subject, with the proviso as its exception. -/
def minimumForAll : Norm HalfYear Checks :=
  { minimum with scope := fun _ => True, exceptions := proviso :: minimum.exceptions }

/-- Then the limit is the narrower rule of the same act and prevails: no defect. -/
theorem settled_if_proviso_is_exception : Settled limit minimumForAll :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨.prescribed, false, false⟩, trivial, fun h => h rfl⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The limit if čl. 15 st. 3 allowed graded written tests where the curriculum prescribes none. -/
def limitIfSt3Allows : Norm HalfYear Checks :=
  { limit with exceptions := [difficulties, { source := src "čl. 15 st. 3", holds := fun s => s.curriculum ≠ .prescribed }] }

/-- On that reading the limit governs nothing at all, which speaks against the reading. -/
theorem limit_empty_if_st3_allows (s : HalfYear) : ¬ limitIfSt3Allows.applies s :=
  fun h => h.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) h.1

/-- Nothing collides for a pupil with difficulties. -/
theorem no_collision_with_difficulties (s : HalfYear) (h : s.pupilWithDifficulties = true) : ¬ Collide minimum limit s :=
  not_collide_of_defeated_right ⟨difficulties, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih3098
