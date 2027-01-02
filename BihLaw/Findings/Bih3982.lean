import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3982: re-election of a docent, associate professor and college lecturer 's mogućnošću ponovnog izbora' (Okvirni zakon o visokom obrazovanju čl. 33 st. 1, 3) vs one re-election in Unsko-sanski kanton (Zakon o visokom obrazovanju čl. 96 st. 1 tač. f, g, čl. 97 tač. c)

Formalized in MH-3214, on the reading of the framework of the certified BIH-0325, BIH-0334, BIH-0703 and BIH-0834; the other
reading is proved to remove the collision.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07 with
59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 33 st. 1: 'asistent na period od četiri godine bez mogućnosti
reizbora; viši asistent na period od pet godina s mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg ciklusa; …
docent na period od pet godina s mogućnošću ponovnog izbora; vanredni profesor na period od šest godina s mogućnošću ponovnog
izbora'. St. 3: 'predavač visoke škole na period od pet godina s mogućnošću ponovnog izbora'.

Zakon o visokom obrazovanju na području Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 26/24, in force
26 September 2024; no amending law):
* čl. 96 st. 1: 'e) lektor – … s mogućnošću ponovnog izbora bez ograničavanja broja izbora; f) docent i docent magistar – na
  period od pet godina s mogućnošću jednog ponovnog izbora; g) vanredni profesor i vanredni profesor magistar – na period od
  šest godina s mogućnošću jednog ponovnog izbora'.
* čl. 97: 'c) predavač visoke škole – na period od pet godina s mogućnošću jednog ponovnog izbora'.
* čl. 95 st. 3: whoever is elected to the same title must meet at least half of the conditions for the higher one.
* čl. 139 st. 1: titles held on entry into force are kept until their period ends. St. 2: elections begun are completed under
  the earlier rules. St. 5: those who had begun a re-election under the authentic interpretation 'imaju pravo na još jedan
  ponovni izbor'.

Modelling choices.
* Situation: a docent or associate professor (university) or lecturer (college) whose period ends and who stands for the same
  title: the elections to it already held, the conditions, and whether the election is one of čl. 139 st. 2, 5.
* Conduct: whether the senate elects the person to that title again.
* 'Jednog' is a limit: tač. e of the same list writes 'bez ograničavanja broja izbora' where there is none.
* Čl. 139 st. 2 and 5 are an `Exception` of the limit. The law does not say whether other elections under the earlier law count;
  the witness has both under 26/24.
* The framework reading (`Reading`), on which the result rests: `.possibility`, re-election with no number (the same paragraph
  limits it expressly for the assistant and the senior assistant); `.notExcluded`, the number is left to the canton (čl. 63
  st. 2): then nothing collides.
* Left out: 'docent magistar' and 'vanredni profesor magistar', titles the framework does not know.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog
  zakona'). The cantonal law says that it sets its standards 'u skladu sa relevantnim odredbama i principima Okvirnog
  zakona' (čl. 1 st. 2): a statement of aim, no clause by which a norm of it yields. Two legal orders:
  `unsettled_of_order_ne`. Whether the State could bind the cantons in higher education is a constitutional question this
  module does not decide (as in the certified BIH-0326, BIH-0663 and BIH-0836).
-/

namespace BihLaw.Findings.Bih3982

inductive Title where
  | docent
  | associateProfessor
  | collegeLecturer
  deriving Repr, DecidableEq

/-- A member of the academic staff in Unsko-sanski kanton whose period ends and who stands for the same title. -/
structure Member where
  title : Title
  /-- Elections to that title already held (the first included). -/
  elections : Nat
  /-- Meets the conditions for election to the same title (framework čl. 28; VIS čl. 91, 93, 95 st. 3). -/
  eligible : Bool
  /-- The election is one begun before 26/24, or the further one it gives those persons (VIS čl. 139 st. 2, 5). -/
  transitional : Bool
  /-- The institution is a theological one (framework čl. 65). -/
  theological : Bool
  deriving Repr

/-- How framework čl. 33 's mogućnošću ponovnog izbora' is read. -/
inductive Reading where
  /-- A possibility of re-election with no number. -/
  | possibility
  /-- Re-election is not excluded; the number is left to cantonal law. -/
  | notExcluded
  deriving Repr, DecidableEq

/-- The numbers of earlier elections after which the reading guarantees re-election. -/
def Reading.covers : Reading → Nat → Prop
  | .possibility, n => 1 ≤ n
  | .notExcluded, n => n = 1

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

/-- The cantonal law on higher education (in force 26 September 2024, čl. 145). -/
def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.'
The cantonal laws have no such clause. -/
def theologicalInstitution : Exception Member :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- VIS čl. 139 st. 2 and 5: 'Započeti izbor u zvanje … okončat će se prema tim propisima'; 'imaju pravo na još jedan ponovni
izbor'. -/
def begunEarlier : Exception Member :=
  { source := uskSource "čl. 139 st. 2, 5", holds := fun s => s.transitional = true }

def Title.frameworkArticle : Title → String
  | .collegeLecturer => "čl. 33 st. 3"
  | _ => "čl. 33 st. 1"

def Title.uskArticle : Title → String
  | .docent => "čl. 96 st. 1 tač. f"
  | .associateProfessor => "čl. 96 st. 1 tač. g"
  | .collegeLecturer => "čl. 97 tač. c"

/-- Framework čl. 33 st. 1 or 3 for the title `t`: '… s mogućnošću ponovnog izbora'.

Conditions encoded: the title, its conditions, an earlier election to it. Exception: čl. 65. Allowed: re-election. -/
def framework (r : Reading) (t : Title) : Norm Member Bool :=
  { source := frameworkSource t.frameworkArticle
    scope := fun s => s.title = t ∧ s.eligible = true ∧ r.covers s.elections
    exceptions := [theologicalInstitution]
    deontic := .permission fun _ elected => elected = true }

/-- VIS čl. 96 st. 1 tač. f, g or čl. 97 tač. c for the title `t`: '… s mogućnošću jednog ponovnog izbora'.

Conditions encoded: the title, already elected to it twice. Exception: čl. 139 st. 2, 5. Compliant: not elected again. -/
def uskLimit (t : Title) : Norm Member Bool :=
  { source := uskSource t.uskArticle
    scope := fun s => s.title = t ∧ 2 ≤ s.elections
    exceptions := [begunEarlier]
    deontic := .duty fun _ elected => elected = false }

/-- Witness: elected to the title `t` and re-elected once, both under 26/24, not promoted, the person stands for it again and
meets its conditions. For a docent: elected in 2025 and 2030, standing in 2035. -/
def witness (t : Title) : Member :=
  { title := t, elections := 2, eligible := true, transitional := false, theological := false }

/-- For each of the three titles: the framework gives the possibility of re-election without a number, the cantonal law allows
one and forbids this second one. Two legal orders, no deferring clause: genuine, on the `.possibility` reading. -/
theorem conflict_title (t : Title) : GenuineConflict (framework .possibility t) (uskLimit t) := by
  refine ⟨witness t, ⟨⟨⟨rfl, rfl, show 1 ≤ 2 by decide⟩, ?_⟩, ⟨⟨rfl, show 2 ≤ 2 by decide⟩, ?_⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by change Jurisdiction.state ≠ .canton "Unsko-sanski"; decide) (fun h => h) (fun h => h)⟩
  · intro e h
    cases List.mem_singleton.mp h
    exact Bool.noConfusion
  · intro e h
    cases List.mem_singleton.mp h
    exact Bool.noConfusion

/-- The docent of the witness. -/
theorem conflict : GenuineConflict (framework .possibility .docent) (uskLimit .docent) := conflict_title .docent

/-- On the other reading nothing collides in any situation. -/
theorem no_collision_notExcluded (t : Title) (s : Member) :
    ¬ Collide (framework .notExcluded t) (uskLimit t) s := by
  intro ⟨⟨⟨_, _, h1⟩, _⟩, ⟨⟨_, h2⟩, _⟩, _⟩
  change s.elections = 1 at h1
  omega

/-- Control: the first re-election collides with nothing on either reading. -/
theorem no_collision_first_reelection (r : Reading) (t : Title) :
    ¬ Collide (framework r t) (uskLimit t) { witness t with elections := 1 } := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  exact absurd h (show ¬ 2 ≤ 1 by decide)

/-- Control: the further election of čl. 139 st. 5 is outside the limit. -/
theorem no_collision_transitional (r : Reading) (t : Title) :
    ¬ Collide (framework r t) (uskLimit t) { witness t with transitional := true } := by
  intro ⟨_, ⟨_, h⟩, _⟩
  exact h begunEarlier (List.mem_singleton.mpr rfl) rfl

end BihLaw.Findings.Bih3982
