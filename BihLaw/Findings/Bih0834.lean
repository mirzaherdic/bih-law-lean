import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0834: re-election of a docent, associate professor and college lecturer: 's mogućnošću ponovnog izbora', no number (Okvirni zakon o visokom obrazovanju čl. 33 st. 1, 3) vs 's mogućnošću jednog ponovnog izbora u isto zvanje' (Kanton Sarajevo Zakon o visokom obrazovanju čl. 117 st. 1 tač. e, f, st. 2 tač. b)

Formalized in MH-816, on the framework reading of the certified BIH-0325 and BIH-0334; on the other reading the
collision is proved to disappear.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 33:
* st. 1: '… asistent na period od četiri godine bez mogućnosti reizbora; - viši asistent na period od pet godina s
  mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg ciklusa; … - docent na period od pet godina s
  mogućnošću ponovnog izbora; - vanredni profesor na period od šest godina s mogućnošću ponovnog izbora; …'
* st. 3: '… - predavač visoke škole na period od pet godina s mogućnošću ponovnog izbora; …'.

Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25; 28/25 applied to 36/22 in corpus, it did
not touch the articles used here):
* čl. 117 st. 1: '… d) lektor na period od pet godina s mogućnošću ponovnog izbora …; e) docent na period od pet godina s
  mogućnošću jednog ponovnog izbora u isto zvanje; f) vanredni profesor se bira na period od šest godina s mogućnošću
  jednog ponovnog izbora u isto zvanje; …'; st. 2: '… b) predavač visoke škole na period od pet godina s mogućnošću jednog
  ponovnog izbora u isto zvanje; …'.
* čl. 125 st. 2: the senate decides on election or non-election; čl. 127 st. 1: a member not elected again 'u isto ili više
  zvanje' is offered work that needs no academic title before the contract is terminated.
* čl. 176 st. 1: 'Svi članovi akademskog osoblja koji su izabrani u akademsko zvanje prema odredbama zakona koji prestaje
  da važi stupanjem na snagu ovog zakona zadržavaju pravo da budu izabrani u isto ili više akademsko zvanje prema uslovima
  propisanim ranijim zakonom.' st. 2: the right holds for one election period only.

Modelling choices.
* Situation: a docent, associate professor or college lecturer in the canton whose period ends and who stands for the
  same title: the elections to it so far, whether its conditions are met, whether the one election under the earlier law
  (čl. 176) is still open, and whether the institution is theological.
* Conduct: whether the senate elects the person to the same title again (`Bool`).
* KS reading: 'jednog' allows one re-election and excludes a further one. The same list writes 's mogućnošću ponovnog
  izbora' without a number for the lector (tač. d), so the number is meant. Encoded as a prohibition.
* Framework reading (`Reading`): `.possibility`, a re-election with no number, since the same paragraph limits it where it
  means to (the conflict rests on it); `.notExcluded`, the number left to cantonal law (`no_collision_notExcluded`).
* čl. 176 is an `Exception` of the cantonal limit. Its 'uslovi' may not include the number of re-elections; the exception
  is the wider reading and only narrows the cantonal norm. The witness has all elections under 36/22, so the finding does
  not depend on whether earlier elections count.
* The framework does not bind theological faculties (čl. 65): an `Exception`. The KS law has no such clause.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the cantons in higher education is a constitutional
  question this module does not decide. Two legal orders, no clause by which either norm yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0834

/-- The titles both laws give a possibility of re-election, with a number only in the cantonal law. -/
inductive Title where
  | docent
  | associateProfessor
  | collegeLecturer
  deriving Repr, DecidableEq

/-- A member of the academic staff in Kanton Sarajevo whose period ends and who stands for the same title. -/
structure Member where
  /-- The title held and stood for again. -/
  title : Title
  /-- Elections to that title so far (the first included). -/
  elections : Nat
  /-- Meets the conditions for election to the title. -/
  eligible : Bool
  /-- Elected under the earlier law and has not yet used the one election čl. 176 st. 1–2 keeps open. -/
  earlierLawElectionOpen : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  deriving Repr

/-- How framework čl. 33 's mogućnošću ponovnog izbora' is read. -/
inductive Reading where
  /-- A possibility of re-election with no number, which cantonal law may not cut. -/
  | possibility
  /-- Re-election is not excluded; the number is left to cantonal law (at least one re-election). -/
  | notExcluded
  deriving Repr, DecidableEq

/-- The number of elections so far after which the reading guarantees a further one: any, or only the first. -/
def Reading.covers : Reading → Nat → Prop
  | .possibility, n => 1 ≤ n
  | .notExcluded, n => n = 1

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25",
    article := article }

/-- Framework čl. 65: the law does not apply to theological faculties, schools and academies. -/
def frameworkTheological : Exception Member :=
  { source := frameworkSource "čl. 65", holds := fun s => s.theological = true }

/-- KS čl. 176 st. 1, 2: staff elected under the earlier law keep, for one election, the right to be elected 'prema
uslovima propisanim ranijim zakonom'. -/
def earlierLaw : Exception Member :=
  { source := ksSource "čl. 176 st. 1, 2", holds := fun s => s.earlierLawElectionOpen = true }

/-- Framework čl. 33 st. 1, indents 4 and 5, and st. 3, indent 2: '… s mogućnošću ponovnog izbora'.

Conditions encoded: a docent, associate professor or college lecturer (the situation type) who meets the conditions of
the title and has been elected to it before (the elections the reading covers). Exception: čl. 65. Allowed: re-election. -/
def framework (r : Reading) : Norm Member Bool :=
  { source := frameworkSource "čl. 33 st. 1, 3"
    scope := fun s => s.eligible = true ∧ r.covers s.elections
    exceptions := [frameworkTheological]
    deontic := .permission fun _ reelected => reelected = true }

/-- KS čl. 117 st. 1 tač. e, f and st. 2 tač. b: '… s mogućnošću jednog ponovnog izbora u isto zvanje'.

Conditions encoded: already elected twice to the title (once and once again). Exception: čl. 176. Compliant: not elected
to it again. -/
def ksLimit : Norm Member Bool :=
  { source := ksSource "čl. 117 st. 1 tač. e, f, st. 2 tač. b"
    scope := fun s => 2 ≤ s.elections
    exceptions := [earlierLaw]
    deontic := .duty fun _ reelected => reelected = false }

/-- Both norms govern every eligible member already re-elected once whose elections fall under 36/22. -/
theorem collide {s : Member} (he : s.eligible = true) (hn : 2 ≤ s.elections)
    (hl : s.earlierLawElectionOpen = false) (ht : s.theological = false) :
    Collide (framework .possibility) ksLimit s := by
  refine ⟨⟨⟨he, Nat.le_trans (by decide) hn⟩, ?_⟩, ⟨hn, ?_⟩, ⟨true, rfl, Bool.noConfusion⟩⟩
  · intro e h
    cases List.mem_singleton.mp h
    intro (h' : s.theological = true)
    exact Bool.noConfusion (ht.symm.trans h')
  · intro e h
    cases List.mem_singleton.mp h
    intro (h' : s.earlierLawElectionOpen = true)
    exact Bool.noConfusion (hl.symm.trans h')

/-- Witness: a docent of a faculty of the University of Sarajevo, first elected in October 2022 under 36/22 and re-elected
in October 2027, who in 2032 meets the conditions for docent but not for associate professor and stands for docent. -/
def witness : Member :=
  { title := .docent, elections := 2, eligible := true, earlierLawElectionOpen := false, theological := false }

/-- The witness in words: the framework lets the senate re-elect the docent a second time, for it sets no number; KS
čl. 117 st. 1 tač. e allows one re-election, already used, so electing the docent again is unlawful there and čl. 127 st. 1
leads to the end of the contract. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict (framework .possibility) ksLimit :=
  ⟨witness, collide rfl (by decide) rfl rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for an associate professor (tač. f) and a college lecturer (st. 2 tač. b): the title plays no part. -/
theorem conflict_every_title (t : Title) :
    GenuineConflictAt (framework .possibility) ksLimit { witness with title := t } :=
  ⟨collide rfl (show 2 ≤ 2 by decide) rfl rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `.notExcluded` reading there is no collision in any situation: the framework then guarantees only the first
re-election, which the cantonal law allows. -/
theorem no_collision_notExcluded (s : Member) : ¬ Collide (framework .notExcluded) ksLimit s := by
  intro ⟨⟨⟨_, h1⟩, _⟩, ⟨h2, _⟩, _⟩
  change s.elections = 1 at h1
  change 2 ≤ s.elections at h2
  omega

/-- Control: the first re-election collides with nothing on either reading. -/
theorem no_collision_first_reelection (r : Reading) :
    ¬ Collide (framework r) ksLimit { witness with elections := 1 } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact absurd h (show ¬ 2 ≤ 1 by decide)

/-- Control: while the one election of čl. 176 is open the cantonal limit is not applied. -/
theorem no_collision_earlierLaw (r : Reading) :
    ¬ Collide (framework r) ksLimit { witness with earlierLawElectionOpen := true } :=
  not_collide_of_defeated_right ⟨earlierLaw, List.mem_singleton.mpr rfl, rfl⟩

end BihLaw.Findings.Bih0834
