import BihLaw.Defeasible

/-!
# BIH-0871, cross-check (MH-3697): the split of a subject's 100 points between teaching and the final exam

Kanton 10, Zakon o visokom obrazovanju (9/09) čl. 138 st. 4 against st. 5, with st. 7. Written without opening the
first formalization.
-/

namespace BihLaw.Findings.Bih0871CrossCheck

open BihLaw

/-- A subject of a study programme, when the programme sets how its points are earned. -/
structure Subject where
  /-- the programme is of a theological faculty, school or academy: outside the law (čl. 163) -/
  theological : Bool
  /-- a programme that students enrolled before the law finish under the old rules (čl. 160 st. 3, 4) -/
  oldProgramme : Bool

/-- The points a subject gives for work during teaching and at the final exam. -/
structure Split where
  teaching : Nat
  exam : Nat
  deriving DecidableEq

def source (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o visokom obrazovanju"
    gazette := "Narodne novine Hercegbosanske županije 9/09"
    article := article }

/-- The law governs the subject (čl. 1, 160, 163). Neither paragraph adds a condition: st. 4 speaks of the study
programme without exception, st. 5 of 'svaki predmet'. -/
def Covered (s : Subject) : Prop := s.theological = false ∧ s.oldProgramme = false

/-- Čl. 138 st. 4: 'Studij skim programom utvrđuje se odnos bodova stečenih u predispitnim obvezama i na ispitu, s tim
da predispitne obveze ne mogu iznositi manje od 30 ni više od 70 bodova.' The programme chooses within the range; the
total of 100 is taken from st. 5, so that the two do not differ on it. -/
def programmeChooses : Norm Subject Split :=
  { source := source "čl. 138 st. 4", enacted := 20091128, scope := Covered
    deontic := .permission fun _ c => c.teaching + c.exam = 100 ∧ 30 ≤ c.teaching ∧ c.teaching ≤ 70 }

/-- Čl. 138 st. 5: 'Svaki predmet ukupno nosi 100 obrazovnih bodova, koje student kroz aktivnost tijekom nastave
ostvaruje 70, a na završnom ispitu 30 obrazovnih bodova'. -/
def fixedSplit : Norm Subject Split :=
  { source := source "čl. 138 st. 5", enacted := 20091128, scope := Covered
    deontic := .duty fun _ c => c.teaching = 70 ∧ c.exam = 30 }

/-- One act, the same conditions, and no clause on priority in either paragraph. -/
theorem unsettled : ¬ Settled programmeChooses fixedSplit ∧ ¬ Settled fixedSplit programmeChooses :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A subject of a new programme of a faculty under the law. -/
def witness : Subject := { theological := false, oldProgramme := false }

/-- **Conflict.** The programme gives the subject 50 points for work during teaching and 50 for the exam. St. 4 leaves
that ratio to it (50 is between 30 and 70); under st. 5 every subject has 70 and 30. -/
theorem conflict : GenuineConflict programmeChooses fixedSplit :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨50, 50⟩, ⟨by decide, by decide, by decide⟩, by simp⟩, unsettled⟩

/-- Every choice st. 4 leaves, except its upper limit, breaks st. 5. -/
theorem only_upper_limit_keeps_both {c : Split} (ht : c.teaching + c.exam = 100) :
    (c.teaching = 70 ∧ c.exam = 30) ↔ c.teaching = 70 := by
  omega

/-! ## St. 7 -/

/-- St. 7: 'na obvezni završni ispit izlazi student koji je tijekom nastave ostvario od 40.0 do 70.0 %', one point being
one per cent (st. 6). -/
def AdmittedToExam (earned : Nat) : Prop := 40 ≤ earned ∧ earned ≤ 70

/-- St. 7 is written for the split of st. 5: where the programme gives teaching fewer than 40 points, as st. 4 allows,
no student could reach the exam. -/
theorem nobody_admitted_below_40 {c : Split} (h : c.teaching < 40) {earned : Nat} (he : earned ≤ c.teaching) :
    ¬ AdmittedToExam earned := by
  intro ⟨h1, _⟩
  omega

/-! ## Controls -/

/-- St. 5 read as the rule for programmes that set nothing else would give way to st. 4. It has no such words, and
says 'svaki predmet'. -/
theorem settled_if_default :
    Settled programmeChooses { fixedSplit with yields := fun src => src.article = "čl. 138 st. 4" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact h.2.2.2.elim fun _ ⟨h1, h2⟩ => h2 h1
  | posterior => exact h.2.2.1 rfl
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h

/-- St. 4 read only as two limits (a duty, with no choice given to the programme) is met by the split of st. 5, and
nothing collides. Its first words, 'Studijskim programom utvrđuje se odnos bodova', would then have no content. -/
theorem no_collision_if_only_limits (s : Subject) :
    ¬ Collide { programmeChooses with
      deontic := .duty fun _ c => c.teaching + c.exam = 100 ∧ 30 ≤ c.teaching ∧ c.teaching ≤ 70 } fixedSplit s :=
  fun h => h.2.2 ⟨70, 30⟩ ⟨⟨by decide, by decide, by decide⟩, rfl, rfl⟩

end BihLaw.Findings.Bih0871CrossCheck
