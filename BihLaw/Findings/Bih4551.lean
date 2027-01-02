import BihLaw.Findings.Bih4548

/-!
# BIH-4551: a pupil from outside Kanton Sarajevo who has no external matura

Titles and gazettes of the law and the decision: `BihLaw/Findings/Bih4548.lean`.

* Law čl. 68 st. 1: 'Učenici državljani BiH koji su završili osnovnu školu u BiH izvan Kantona upisuju se pod istim uvjetima kao i učenici s područja Kantona.' St. 2:
  children of returnees and of families back from the diaspora 'mogu biti upisana pod povoljnijim uslovima na osnovu odluke Vlade' (so also decision čl. 22 st. 2).
* Decision čl. 18 st. 3: 'Učeniku koji je završio osnovnu školu u Bosni i Hercegovini izvan Kantona Sarajevo, a nije polagao maturu ili nema položenu maturu, može se
  omogućiti upis u školu za koju ispunjava kriterije iz člana 17. ove odluke i uz uslov da ima jednak ili veći broj bodova od učenika koji je bio posljednji na rang listi, a
  koji je ostvario pravo na upis u toj školi.'
* Decision čl. 18 st. 4: 'Ukoliko kandidat sa područja Kantona Sarajevo iz opravdanih razloga ne pristupi polaganju ispita ili ukoliko se ne organizuje eksterna matura u
  Kantonu Sarajevo, određuje se ekvivalent bodova za eksternu maturu …', the marks of VI to IX grade in the mother tongue, the first foreign language and mathematics
  times 0,50. St. 2: an equivalent too for schools abroad and for schools in BiH with foreign programmes.
* Points, čl. 12: a) the four yearly averages times 2,60; b) the marks of VIII and IX grade in three subjects times 0,80; c) the points of the matura times 0,80. Čl. 17
  st. 4: at least 78 points for a gymnasium.

**What follows.** Without matura points the best possible pupil has 52 + 24 = 76 points, two short of the minimum of a gymnasium. The equivalent would give 24 more.

**Readings.**
* 'Pod istim uvjetima': the pupil from outside, where no matura was held, is treated as a pupil of the Canton when none is held there, so gets the equivalent. If the words
  only ask for one formula for all, with nothing for an examination not taken, nothing collides (`no_collision_if_same_formula`). Against it: the decision does not use one
  formula; it gives the pupil of the Canton the equivalent.
* Decision čl. 22 st. 1 repeats the law's sentence. If it gave the equivalent of čl. 18 st. 4 to pupils from outside as well, nothing would collide
  (`no_collision_if_art22_gives_equivalent`). Against it: st. 4 says 'kandidat sa područja Kantona Sarajevo', and st. 3 has its own rule for the others.
* The case of a matura missed 'iz opravdanih razloga' is left out: it is for a body to decide, and the witness does not need it.
-/

namespace BihLaw.Findings.Bih4551

open BihLaw
open BihLaw.Findings.Bih4548 (law decision unsettled)

/-- A candidate of the right age for a secondary school of the Canton with a minimum of points, who finished primary school in BiH. Points are in thousandths. -/
structure Candidate where
  citizen : Bool
  /-- Finished primary school in BiH outside the Canton. -/
  outsideCanton : Bool
  /-- The primary school has a foreign programme (čl. 18 st. 2). -/
  foreignProgramme : Bool
  /-- Did not sit the matura or did not pass it. -/
  noMatura : Bool
  /-- No external matura was held where the pupil finished school. -/
  notOrganised : Bool
  /-- A decision of the Government gives this child more favourable conditions (law čl. 68 st. 2, decision čl. 22 st. 2). -/
  ownDecision : Bool
  /-- The sum of the four yearly averages, VI to IX grade, in hundredths (at most 2000). -/
  averages : Nat
  /-- The sum of the marks of VIII and IX grade in the three subjects that count for the school (at most 30). -/
  subjectMarks : Nat
  /-- The sum of the marks of VI to IX grade in the mother tongue, the first foreign language and mathematics (at most 60). -/
  maturaSubjectMarks : Nat
  /-- All other points: čl. 13 to 15, and the matura where one was passed. -/
  otherPoints : Nat
  /-- The minimum of čl. 17 for the school. -/
  minimum : Nat
  /-- The points of the last candidate on the list with a right to enrol. -/
  lastOnList : Nat

/-- Points without an equivalent. -/
def Candidate.points (s : Candidate) : Nat := s.averages * 26 + s.subjectMarks * 800 + s.otherPoints

/-- The equivalent of čl. 18 st. 4 after the coefficient of čl. 12 c): marks × 0,50 × 0,80. -/
def Candidate.equivalent (s : Candidate) : Nat := if s.noMatura = true ∧ s.notOrganised = true then s.maturaSubjectMarks * 400 else 0

/-- So many points reach the minimum and the last candidate on the list. -/
def Candidate.enough (s : Candidate) (points : Nat) : Prop := s.minimum ≤ points ∧ s.lastOnList ≤ points

/-- Decision čl. 18 st. 3, with a parameter for the points that count. Conditions: primary school in BiH outside the Canton, not with a foreign programme, no matura.
Exception: čl. 22 st. 2. Conduct: whether the pupil is enrolled. Compliant: only with enough points. -/
def outsiderRule (counted : Candidate → Nat) : Norm Candidate Bool :=
  { source := decision "čl. 18 st. 3"
    scope := fun s => s.outsideCanton = true ∧ s.foreignProgramme = false ∧ s.noMatura = true
    exceptions := [{ source := decision "čl. 22 st. 2", holds := fun s => s.ownDecision = true }]
    deontic := .duty fun s enrolled => enrolled = true → s.enough (counted s) }

/-- As written: no equivalent is added. -/
def noEquivalent : Norm Candidate Bool := outsiderRule Candidate.points

/-- Law čl. 68 st. 1, with a parameter for the points a pupil of the Canton would have in the same position. Conditions: a citizen who finished primary school in BiH
outside the Canton. Exception: st. 2. Compliant: who would be enrolled as a pupil of the Canton is enrolled. -/
def equalRule (cantonPupil : Candidate → Nat) : Norm Candidate Bool :=
  { source := law "čl. 68 st. 1"
    scope := fun s => s.citizen = true ∧ s.outsideCanton = true
    exceptions := [{ source := law "čl. 68 st. 2", holds := fun s => s.ownDecision = true }]
    deontic := .duty fun s enrolled => s.enough (cantonPupil s) → enrolled = true }

/-- The reading taken: the same conditions include the equivalent. -/
def sameConditions : Norm Candidate Bool := equalRule fun s => s.points + s.equivalent

/-- Witness: a citizen with top marks in every subject and year, from a place in BiH outside the Canton where no matura was held, applies to a gymnasium (minimum 78 points)
whose last place went to a candidate with 90. Without the equivalent the pupil has 76 points, with it 100. -/
def witness : Candidate :=
  { citizen := true, outsideCanton := true, foreignProgramme := false, noMatura := true, notOrganised := true, ownDecision := false, averages := 2000,
    subjectMarks := 30, maturaSubjectMarks := 60, otherPoints := 0, minimum := 78000, lastOnList := 90000 }

/-- The figures above. -/
theorem figures : witness.points = 76000 ∧ witness.points + witness.equivalent = 100000 := by decide

theorem outsider_applies (f : Candidate → Nat) : (outsiderRule f).applies witness :=
  ⟨⟨rfl, rfl, rfl⟩, fun e he => by
    simp only [outsiderRule, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact fun h => Bool.noConfusion h⟩

theorem equal_applies (f : Candidate → Nat) : (equalRule f).applies witness :=
  ⟨⟨rfl, rfl⟩, fun e he => by
    simp only [equalRule, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact fun h => Bool.noConfusion h⟩

/-- The school may not enrol the pupil under the decision and must under the law, since a pupil of the Canton with the same marks would be enrolled. -/
theorem conflict : GenuineConflict noEquivalent sameConditions := by
  refine ⟨witness, ⟨outsider_applies _, equal_applies _, ?_⟩, unsettled rfl rfl (fun h => h) (fun h => h)⟩
  intro enrolled ⟨hd, hl⟩
  have he : enrolled = true := hl (by unfold Candidate.enough; decide)
  exact absurd (hd he).1 (by decide)

/-- No marks help: without a matura and other points, no pupil reaches the minimum of a gymnasium. -/
theorem gymnasium_out_of_reach (s : Candidate) (ha : s.averages ≤ 2000) (hm : s.subjectMarks ≤ 30) (ho : s.otherPoints = 0) : s.points < 78000 := by
  unfold Candidate.points
  omega

/-- Where both rules count the same points, enrolling exactly those with enough keeps both. -/
theorem no_collision_if_same_points (f : Candidate → Nat) (s : Candidate) : ¬ Collide (outsiderRule f) (equalRule f) s := by
  intro ⟨_, _, h⟩
  by_cases he : s.enough (f s)
  · exact h true ⟨fun _ => he, fun _ => rfl⟩
  · exact h false ⟨fun hf => Bool.noConfusion hf, fun hf => absurd hf he⟩

/-- Control: 'isti uvjeti' as one formula for all, with nothing for an examination not taken. -/
theorem no_collision_if_same_formula (s : Candidate) : ¬ Collide noEquivalent (equalRule Candidate.points) s :=
  no_collision_if_same_points _ s

/-- Control: decision čl. 22 st. 1 read as giving the equivalent to pupils from outside the Canton too. -/
theorem no_collision_if_art22_gives_equivalent (s : Candidate) : ¬ Collide (outsiderRule fun s => s.points + s.equivalent) sameConditions s :=
  no_collision_if_same_points _ s

end BihLaw.Findings.Bih4551
