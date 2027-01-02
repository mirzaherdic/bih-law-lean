import BihLaw.Findings.Bih4548

/-!
# BIH-4550: whose criteria decide enrolment in the Catholic school centre in Kanton Sarajevo

Titles and gazettes of the law and the decision: `BihLaw/Findings/Bih4548.lean`. Law čl. 11 st. 3, 4 and čl. 66 st. 2, 3: quoted in `BihLaw/Findings/Bih4549.lean`.

* Law čl. 66 st. 2 tač. b, st. 3: the 'kriterije za upis učenika u prvi razred' 'utvrđuje Vlada, na prijedlog Ministarstva'.
* Decision čl. 7 st. 1: 'Kandidati koji konkurišu u Katolički školski centar (Opća-realna gimnazija ili Srednja medicinska škola), a završili su Katolički školski centar
  Osnovnu školu Sarajevo ili su prijavljeni za boravak u Internatu pri Katoličkom školskom centru upisuju se isključivo prema posebnim kriterijima koje donosi osnivač škole
  i iste dostavlja Ministarstvu na uvid.' St. 2: who also applies to any school through EMIS has no right to enrol in the centre.
* Decision čl. 2 st. 5 says the same of a part of the places in the centre and in the Gazi Husrev-begova medresa, without 'isključivo'. The proof uses čl. 7 st. 1.

**Readings.**
* **Čl. 11 st. 3, 4 of the law** leaves to a contract between the Government and the church the 'druga pitanja koja su specifična za ovu vrstu škola', and takes them out of
  the rest of the law. Whether the enrolment of pupils of the church's own primary school and boarders is such a question is an open term. If it is, čl. 66 does not
  apply and nothing collides (`no_collision_if_specific`). The theorem takes as a hypothesis that it is not. For that: the list names organs, hiring, curricula,
  textbooks and public documents, and not enrolment.
* **Criteria by reference.** The Government may be said to have set the criteria by sending to those of the founder; then nothing collides
  (`no_collision_if_by_reference`). Against it: it gets them only 'na uvid', by way of the Ministry, and does not know them when it decides.
-/

namespace BihLaw.Findings.Bih4550

open BihLaw
open BihLaw.Findings.Bih4548 (law decision unsettled)

/-- A candidate for the first grade of a secondary school. -/
structure Candidate where
  /-- Applies to the gymnasium or the medical school of the Catholic school centre. -/
  appliesToCentre : Bool
  /-- Finished the centre's primary school. -/
  finishedCentrePrimary : Bool
  /-- Is registered for the centre's boarding house. -/
  boarder : Bool
  /-- Also applies to a school through EMIS. -/
  alsoThroughEmis : Bool
  /-- The school is a public institution founded by a church or religious community. -/
  churchPublicInstitution : Bool

/-- Whose criteria the school applies to the candidate. -/
structure Criteria where
  founders : Bool
  governments : Bool

/-- Decision čl. 7 st. 1 (quoted above). Exception: st. 2. Compliant: the founder's criteria and no others. -/
def foundersOnly : Norm Candidate Criteria :=
  { source := decision "čl. 7 st. 1"
    scope := fun s => s.appliesToCentre = true ∧ (s.finishedCentrePrimary = true ∨ s.boarder = true)
    exceptions := [{ source := decision "čl. 7 st. 2", holds := fun s => s.alsoThroughEmis = true }]
    deontic := .duty fun _ c => c.founders = true ∧ c.governments = false }

/-- Law čl. 11 st. 3: the questions left to the contract with the church. -/
def specificQuestion : OpenTerm Candidate :=
  { term := "druga pitanja koja su specifična za ovu vrstu škola"
    source := law "čl. 11 st. 3"
    decidedBy := "the Government and the church or religious community in their contract, under court review"
    why := "the law names examples and gives no test for what else is specific to church schools" }

/-- Law čl. 66 st. 2 tač. b, st. 3 (quoted above). Exception: čl. 11 st. 3, 4. Compliant: the criteria the Government has set are applied. -/
def governmentSets : Norm Candidate Criteria :=
  { source := law "čl. 66 st. 2 tač. b, st. 3"
    scope := fun _ => True
    exceptions := [{ source := law "čl. 11 st. 3, 4", holds := fun s => s.churchPublicInstitution = true ∧ specificQuestion.Holds s }]
    deontic := .duty fun _ c => c.governments = true }

/-- Witness: a pupil of the centre's primary school applies to its gymnasium and nowhere else. -/
def witness : Candidate :=
  { appliesToCentre := true, finishedCentrePrimary := true, boarder := false, alsoThroughEmis := false, churchPublicInstitution := true }

theorem founders_apply : foundersOnly.applies witness :=
  ⟨⟨rfl, .inl rfl⟩, fun e he => by
    simp only [foundersOnly, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact fun h => Bool.noConfusion h⟩

/-- If this enrolment is no question 'specific to this kind of school', the school must apply the Government's criteria under the law, and only the founder's under the
decision. -/
theorem conflict (h : ¬ specificQuestion.Holds witness) : GenuineConflict foundersOnly governmentSets := by
  refine ⟨witness, ⟨founders_apply, ⟨trivial, ?_⟩, fun _ ⟨ha, hb⟩ => Bool.noConfusion (ha.2.symm.trans hb)⟩,
    unsettled rfl rfl (fun h => h) (fun h => h)⟩
  intro e he
  simp only [governmentSets, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun hs => h hs.2

/-- Control: if it is such a question, čl. 66 does not apply to a church school that is a public institution. -/
theorem no_collision_if_specific (s : Candidate) (hc : s.churchPublicInstitution = true) (h : specificQuestion.Holds s) :
    ¬ Collide foundersOnly governmentSets s :=
  not_collide_of_defeated_right ⟨_, .head _, hc, h⟩

/-- The law's rule with criteria of the founder, to which the Government's decision sends, counted as set by the Government. -/
def setAlsoByReference : Norm Candidate Criteria :=
  { governmentSets with deontic := .duty fun s c => c.governments = true ∨ (foundersOnly.applies s ∧ c.founders = true) }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_by_reference (s : Candidate) : ¬ Collide foundersOnly setAlsoByReference s :=
  fun ⟨ha, _, hc⟩ => hc { founders := true, governments := false } ⟨⟨rfl, rfl⟩, .inr ⟨ha, rfl⟩⟩

end BihLaw.Findings.Bih4550
