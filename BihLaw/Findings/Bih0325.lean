import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0325: re-election of a docent, associate professor and college lecturer: 'with the possibility of re-election', no number (Okvirni zakon o visokom obrazovanju čl. 33 st. 1 and 3) vs one re-election, two for the college lecturer (RS Zakon o visokom obrazovanju čl. 88 tač. 1, 2, 4; čl. 98 st. 1)

Formalized in MH-562, on a stated reading of the framework (below); the other reading is proved to remove the
collision.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 33:
* st. 1: 'Period na koji se bira akademsko osoblje na univerzitetu je: asistent na period od četiri godine bez
  mogućnosti reizbora; viši asistent na period od pet godina s mogućnošću ponovnog izbora isključivo ako postigne
  stepen trećeg ciklusa; lektor na period od pet godina bez mogućnosti reizbora; docent na period od pet godina s
  mogućnošću ponovnog izbora; vanredni profesor na period od šest godina s mogućnošću ponovnog izbora; redovni
  profesor trajno.'
* st. 3: 'Period na koji se bira akademsko osoblje na visokoj školi je: … predavač visoke škole na period od pet
  godina s mogućnošću ponovnog izbora; …'.
* st. 4: after the term the institution 'dužna je zaključiti novi ugovor o radu sa svakim članom akademskog osoblja
  koji je izabran u isto ili više akademsko zvanje.'
čl. 63 st. 2: 'Sva pitanja iz oblasti visokog obrazovanja koja nisu regulirana ovim zakonom regulirat će se zakonima na
nivou Republike Srpske i kantona.' Text: 59/07 with 59/09 applied by hand.

Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24):
* čl. 88: '1) docent – na period od pet godina, sa mogućnošću jednog ponovnog izbora, 2) vanredni profesor – na period
  od šest godina, sa mogućnošću jednog ponovnog izbora, … 4) predavač visoke škole – na period od pet godina, sa
  mogućnošću najviše dva ponovna izbora,'.
* čl. 98 st. 1: 'U slučaju da nastavnik ili saradnik ne bude izabran u isto ili više zvanje, prestaje mu radni
  odnos.'
107/24 did not change čl. 88.

Modelling choices.
* Situation: a docent, associate professor (university) or college lecturer (college) in Republika Srpska whose term
  ends and who stands for the same title: the title, how many times he has been elected to it under the current RS
  law (čl. 138 st. 1 keeps titles elected under the earlier law until their terms end and says nothing of counting
  them; the witness has all its elections under 67/20), and whether he meets the conditions for the title.
* Conduct: whether the senate elects him to the same title again (`Bool`).
* RS reading: 'sa mogućnošću jednog ponovnog izbora' allows one re-election and excludes a further one; tač. 4 says
  'najviše dva' for the lecturer, and čl. 98 st. 1 ends the employment of one not elected. Encoded as a prohibition of
  a re-election beyond the number.
* The framework reading (`Reading`), the finding's main doubt:
  - `.possibility` (the reading the conflict rests on): 's mogućnošću ponovnog izbora' grants the possibility of
    re-election with no number. The same paragraph limits re-election expressly where it means to ('bez mogućnosti
    reizbora' for assistant and lector; 'isključivo ako postigne stepen trećeg ciklusa' for senior assistant), so a
    number added by entity law takes away a possibility the framework gives; and čl. 63 st. 2 leaves to RS law only
    what the framework does not regulate, while čl. 33 regulates re-election title by title.
  - `.notExcluded`: the words only say that re-election is not excluded; how often is left to RS law (čl. 63 st. 2).
    Then the framework is honoured by any law that allows at least one re-election, and `no_collision_notExcluded`
    proves there is no collision anywhere.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the entities in higher education at all is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0325

/-- The titles the articles give 'the possibility of re-election'. -/
inductive Title where
  | docent
  | associateProfessor
  | collegeLecturer
  deriving Repr, DecidableEq

/-- A member of the academic staff in Republika Srpska whose term ends and who stands for the same title. -/
structure Member where
  /-- The title he holds and stands for again (docent and associate professor at a university, lecturer at a
  college). -/
  title : Title
  /-- How many times he has been elected to that title so far (first election included). -/
  elections : Nat
  /-- He meets the conditions for election to the title. -/
  eligible : Bool
  deriving Repr

/-- How framework čl. 33 's mogućnošću ponovnog izbora' is read. -/
inductive Reading where
  /-- A possibility of re-election with no number, which entity law may not cut. -/
  | possibility
  /-- Re-election is not excluded; the number is left to entity law (at least one re-election). -/
  | notExcluded
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24",
    article := article }

/-- Re-elections the reading guarantees: any number, or only the first. -/
def Reading.covers : Reading → Nat → Prop
  | .possibility, n => 1 ≤ n
  | .notExcluded, n => n = 1

/-- Framework čl. 33 st. 1 indents 4 and 5 ('docent … vanredni profesor … s mogućnošću ponovnog izbora') and st. 3
indent 2 ('predavač visoke škole … s mogućnošću ponovnog izbora').

Conditions encoded: a docent, associate professor or college lecturer, eligible for the title, elected to it before
(the elections the reading covers). Allowed: re-election. -/
def framework (r : Reading) : Norm Member Bool :=
  ({ source := frameworkSource "čl. 33 st. 1, 3"
     applies := fun s => s.eligible = true ∧ r.covers s.elections
     allows := fun _ c => c = true } : Permission Member Bool).toNorm

/-- The number of elections to the title RS čl. 88 allows: two (one re-election) for docent and associate professor,
three (two re-elections) for the college lecturer. -/
def rsMax : Title → Nat
  | .docent => 2
  | .associateProfessor => 2
  | .collegeLecturer => 3

/-- RS čl. 88 tač. 1, 2 and 4 ('sa mogućnošću jednog ponovnog izbora'; 'sa mogućnošću najviše dva ponovna izbora'),
with čl. 98 st. 1.

Conditions encoded: a member who has already been elected to the title as often as čl. 88 allows. Compliant: he is not
elected again. -/
def rsLimit : Norm Member Bool :=
  (fixes (rsSource "čl. 88") (fun s => rsMax s.title ≤ s.elections) false).toNorm

/-- Witness: a docent at the University of Banja Luka, elected docent in October 2020 and re-elected in October 2025,
not promoted, who in 2030 applies again for docent and meets its conditions. -/
def witness : Member := { title := .docent, elections := 2, eligible := true }

/-- The witness in words: on the `.possibility` reading the framework allows the senate to re-elect the docent a
second time; RS čl. 88 tač. 1 allows one re-election only, so the second is unlawful there and čl. 98 st. 1 ends his
employment. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict (framework .possibility) rsLimit :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, show 1 ≤ 2 by decide⟩,
    Norm.applies_of_no_exceptions rfl (show rsMax .docent ≤ 2 by decide),
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a college lecturer standing for a fourth election (third re-election). -/
theorem conflict_lecturer : GenuineConflict (framework .possibility) rsLimit :=
  ⟨{ title := .collegeLecturer, elections := 3, eligible := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, show 1 ≤ 3 by decide⟩,
      Norm.applies_of_no_exceptions rfl (show rsMax .collegeLecturer ≤ 3 by decide),
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `.notExcluded` reading there is no collision in any situation: the framework then guarantees only the
first re-election, which RS čl. 88 allows for every title. -/
theorem no_collision_notExcluded (s : Member) : ¬ Collide (framework .notExcluded) rsLimit s := by
  intro ⟨⟨⟨_, h1⟩, _⟩, ⟨h2, _⟩, _⟩
  change s.elections = 1 at h1
  change rsMax s.title ≤ s.elections at h2
  rw [h1] at h2
  cases ht : s.title <;> rw [ht] at h2 <;> exact absurd h2 (by decide)

/-- Control: a docent's first re-election collides with nothing on either reading. -/
theorem no_collision_first_reelection (r : Reading) :
    ¬ Collide (framework r) rsLimit { witness with elections := 1 } := by
  intro ⟨_, ⟨h, _⟩, _⟩
  exact absurd h (show ¬ rsMax .docent ≤ 1 by decide)

end BihLaw.Findings.Bih0325
