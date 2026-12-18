import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0334: re-election of a docent, associate professor and college lecturer in Brčko District: 'with the possibility of re-election', no number (Okvirni zakon o visokom obrazovanju čl. 33 st. 1 and 3) vs 'with the possibility of one re-election' (Brčko Zakon o visokom obrazovanju čl. 120 st. 1 and 3, čl. 135 st. 1)

Formalized in MH-562, on a stated reading of the framework (below); the other reading is proved to remove the
collision.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 33:
* st. 1: '… asistent na period od četiri godine bez mogućnosti reizbora; viši asistent na period od pet godina s
  mogućnošću ponovnog izbora isključivo ako postigne stepen trećeg ciklusa; lektor na period od pet godina bez
  mogućnosti reizbora; docent na period od pet godina s mogućnošću ponovnog izbora; vanredni profesor na period od šest
  godina s mogućnošću ponovnog izbora; redovni profesor trajno.'
* st. 3: '… predavač visoke škole na period od pet godina s mogućnošću ponovnog izbora; …'.
Text: 59/07 with 59/09 applied by hand.

Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 21/24
(prečišćeni tekst), 4/26):
* čl. 120 st. 1: '… d) docent na period od pet godina s mogućnošću jednog ponovnog izbora; e) vanredni profesor na
  period od šest godina s mogućnošću jednog ponovnog izbora; …'; st. 3: '… b) predavač visoke škole na period od pet
  godina s mogućnošću jednog ponovnog izbora; …'. The other items copy framework čl. 33 word for word.
* čl. 135 st. 1: 'Kada član akademskog osoblja nakon isteka izbornog perioda iz člana 129 stava 2 ne bude izabran u isto
  ili više zvanje, visokoškolska ustanova ne može sa njim zaključiti ugovor o radu …'.
* čl. 53 st. 1 tač. h: the senate elects the academic staff. čl. 163 st. 1: the law does not apply to theological
  faculties, schools and academies. čl. 158: the framework applies to questions the law does not regulate.
Text: the official consolidated text 21/24 with 4/26 applied by hand (4/26 changed only čl. 12–14, 35 and 35a).

Statut Brčko distrikta čl. 1 st. 4: District laws must comply with the laws of the institutions of BiH.

Modelling choices.
* Situation: a docent, associate professor (university) or college lecturer (college) in Brčko District whose term ends
  and who stands for the same title: the title, how many times he has been elected to it under the text in corpus
  (whether elections before the amendment that wrote 'jednog' count is not read from corpus; the witness has all its
  elections under the consolidated text 21/24), whether he meets the conditions, and whether the institution is
  theological.
* Conduct: whether the senate elects him to the same title again (`Bool`).
* Brčko reading: 's mogućnošću jednog ponovnog izbora' allows one re-election and excludes a further one; the word
  'jednog' is the only change from the framework's words, and čl. 135 st. 1 bars a contract with one not elected.
  Encoded as a prohibition of a second re-election.
* The framework reading (`Reading`), the finding's main doubt:
  - `.possibility` (the reading the conflict rests on): 's mogućnošću ponovnog izbora' grants the possibility of
    re-election with no number; the same paragraph limits re-election expressly where it means to.
  - `.notExcluded`: the words only say that re-election is not excluded, and the number is left to the lower
    legislator. Then one re-election honours the framework, and `no_collision_notExcluded` proves there is no
    collision anywhere.
* Binding force: framework čl. 63 st. 1 names only RS and cantonal laws; for Brčko the duty to comply rests on Statut
  čl. 1 st. 4, which gives no rule a priority clause in `Defeasible`'s sense, so *lex superior* does not settle; čl. 158
  does not apply, as the Brčko law regulates the matter. Whether the State was competent to enact čl. 33 is a
  constitutional question this module does not decide; no clause of either act orders the norms
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0334

/-- The titles the articles give 'the possibility of re-election'. -/
inductive Title where
  | docent
  | associateProfessor
  | collegeLecturer
  deriving Repr, DecidableEq

/-- A member of the academic staff in Brčko District whose term ends and who stands for the same title. -/
structure Member where
  /-- The title he holds and stands for again. -/
  title : Title
  /-- How many times he has been elected to that title so far (first election included). -/
  elections : Nat
  /-- He meets the conditions for election to the title. -/
  eligible : Bool
  /-- The institution is a theological faculty, school or academy (Brčko čl. 163 st. 1). -/
  theological : Bool
  deriving Repr

/-- How framework čl. 33 's mogućnošću ponovnog izbora' is read. -/
inductive Reading where
  /-- A possibility of re-election with no number, which lower law may not cut. -/
  | possibility
  /-- Re-election is not excluded; the number is left to lower law (at least one re-election). -/
  | notExcluded
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def brckoSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26",
    article := article }

/-- Re-elections the reading guarantees: any number, or only the first. -/
def Reading.covers : Reading → Nat → Prop
  | .possibility, n => 1 ≤ n
  | .notExcluded, n => n = 1

/-- Framework čl. 33 st. 1 indents 4 and 5 and st. 3 indent 2: '… s mogućnošću ponovnog izbora'.

Conditions encoded: a docent, associate professor or college lecturer, eligible for the title, elected to it before
(the elections the reading covers). Allowed: re-election. -/
def framework (r : Reading) : Norm Member Bool :=
  ({ source := frameworkSource "čl. 33 st. 1, 3"
     applies := fun s => s.eligible = true ∧ r.covers s.elections
     allows := fun _ c => c = true } : Permission Member Bool).toNorm

/-- Brčko čl. 120 st. 1 tač. d, e and st. 3 tač. b ('s mogućnošću jednog ponovnog izbora'), with čl. 135 st. 1.

Conditions encoded: a member of a non-theological institution (čl. 163 st. 1) already elected twice to the title.
Compliant: he is not elected again. -/
def brckoLimit : Norm Member Bool :=
  (fixes (brckoSource "čl. 120 st. 1, 3") (fun s => s.theological = false ∧ 2 ≤ s.elections) false).toNorm

/-- Witness: a docent of a faculty of the Brčko District university, elected docent and re-elected once under the
consolidated text 21/24, not promoted, who at the end of his second term applies again for docent and meets its
conditions. -/
def witness : Member := { title := .docent, elections := 2, eligible := true, theological := false }

/-- The witness in words: on the `.possibility` reading the framework allows the senate to re-elect the docent a
second time; Brčko čl. 120 st. 1 tač. d allows one re-election only, so the second is unlawful there and čl. 135
st. 1 bars a new contract. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict (framework .possibility) brckoLimit :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, show 1 ≤ 2 by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, show 2 ≤ 2 by decide⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a college lecturer standing for a third election (second re-election). -/
theorem conflict_lecturer : GenuineConflict (framework .possibility) brckoLimit :=
  ⟨{ title := .collegeLecturer, elections := 2, eligible := true, theological := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, show 1 ≤ 2 by decide⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, show 2 ≤ 2 by decide⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the `.notExcluded` reading there is no collision in any situation: the framework then guarantees only the
first re-election, which Brčko čl. 120 allows. -/
theorem no_collision_notExcluded (s : Member) : ¬ Collide (framework .notExcluded) brckoLimit s := by
  intro ⟨⟨⟨_, h1⟩, _⟩, ⟨⟨_, h2⟩, _⟩, _⟩
  change s.elections = 1 at h1
  rw [h1] at h2
  exact absurd h2 (by decide)

/-- Control: a docent's first re-election collides with nothing on either reading. -/
theorem no_collision_first_reelection (r : Reading) :
    ¬ Collide (framework r) brckoLimit { witness with elections := 1 } := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  exact absurd h (show ¬ 2 ≤ 1 by decide)

end BihLaw.Findings.Bih0334
