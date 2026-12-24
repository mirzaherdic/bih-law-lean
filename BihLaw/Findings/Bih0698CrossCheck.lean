import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0698, cross-check (MH-1105)

Second formalization, written without reading `BihLaw.Findings.Bih0698` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1105 and čl. 53 of the Zakon o osnovnoj školi of
Zeničko-dobojski kanton (3/18) in `corpus/`.

**The text.** St. 2: "Učenici I razreda čija postignuća … nisu zadovoljavajuća, odnosno učenici II i III razreda koji
na kraju nastavne godine imaju jednu ili više ocjena nedovoljan (1) prevode se u naredni razred." St. 5: "Učenik koji
na kraju drugog polugodišta ima tri i više nedovoljnih ocjena i učenik koji ne položi popravni ispit upućuje se da
ponovi razred."

**The same moment.** The teaching year ends with the second half-year, so 'na kraju nastavne godine' and 'na kraju
drugog polugodišta' are one set of final marks. Pupils of II and III sit no make-up exam (st. 1 sends only VI to IX).

**Is one paragraph special to the other?** Their conditions cross: st. 2 covers two grades with any number of failing
marks from one, st. 5 every grade with three or more. St. 5 names no grade and has no 'osim učenika iz stava (2)',
while the same article does take the ninth grade out expressly (st. 6 and 7). A court may well prefer st. 2, whose
'jednu ili više' stands beside the 'jednu ili dvije' of st. 3; that is a choice between two texts, not a rule in them.
-/

namespace BihLaw.Findings.Bih0698CrossCheck

open BihLaw

/-- A pupil of a regular primary school at the end of the teaching year. The parallel music and ballet schools (st. 8)
are left out of the situations for both norms alike. -/
structure Situation where
  /-- 1 to 9 -/
  grade : Nat
  /-- first grade only: the descriptive marks are not satisfactory (st. 2) -/
  unsatisfactoryDescriptive : Bool
  /-- final marks 'nedovoljan (1)' at the end of the year -/
  failingMarks : Nat
  /-- was sent to a make-up exam and did not pass it (st. 5) -/
  failedMakeUpExam : Bool
  /-- how many times before this year the pupil met the condition of st. 2 or 3 for being moved up -/
  earlierMoves : Nat
  deriving DecidableEq, Repr

inductive Conduct where
  /-- "prevode se u naredni razred" -/
  | movedUp
  /-- "upućuje se da ponovi razred" -/
  | repeats
  deriving DecidableEq, Repr

def zos (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o osnovnoj školi"
    gazette := "Službene novine Zeničko-dobojskog kantona 3/18", article }

/-- Čl. 53 st. 2 (quoted above). Exception, st. 4: "Učenik iz stava (2) i (3) ovog člana, koji po treći put stekne
uslov za prevođenje u naredni razred ponavlja razred koji je posljednji pohađao." -/
def moveUp : Norm Situation Conduct :=
  { source := zos "čl. 53 st. 2"
    enacted := 20180310
    scope := fun s => (s.grade = 1 ∧ s.unsatisfactoryDescriptive = true) ∨
      ((s.grade = 2 ∨ s.grade = 3) ∧ 1 ≤ s.failingMarks)
    exceptions := [{ source := zos "čl. 53 st. 4", holds := fun s => 2 ≤ s.earlierMoves }]
    deontic := .duty fun _ c => c = .movedUp }

/-- Čl. 53 st. 5 (quoted above): the 'i' joins two groups of pupils, so either condition is enough. Exceptions, st. 6
and 7: a ninth-grade pupil "ne ponavlja razred", whatever the number of failing marks. -/
def repeatGrade : Norm Situation Conduct :=
  { source := zos "čl. 53 st. 5"
    enacted := 20180310
    scope := fun s => 3 ≤ s.failingMarks ∨ s.failedMakeUpExam = true
    exceptions := [{ source := zos "čl. 53 st. 6, 7", holds := fun s => s.grade = 9 }]
    deontic := .duty fun _ c => c = .repeats }

/-- Every pupil of the second or third grade with three or more failing marks, up to the second time. -/
theorem collides (s : Situation) (hg : s.grade = 2 ∨ s.grade = 3) (hf : 3 ≤ s.failingMarks)
    (hm : s.earlierMoves < 2) : Collide moveUp repeatGrade s := by
  refine ⟨⟨Or.inr ⟨hg, by omega⟩, ?_⟩, ⟨Or.inl hf, ?_⟩, ?_⟩
  · intro e he
    simp only [moveUp, List.mem_singleton] at he
    subst he
    show ¬ 2 ≤ s.earlierMoves
    omega
  · intro e he
    simp only [repeatGrade, List.mem_singleton] at he
    subst he
    show ¬ s.grade = 9
    omega
  · intro c ⟨h1, h2⟩
    have h1' : c = .movedUp := h1
    have h2' : c = .repeats := h2
    rw [h1'] at h2'
    cases h2'

/-- A third-grade pupil with three failing marks, never moved up on failing marks before. -/
def witness : Situation :=
  { grade := 3, unsatisfactoryDescriptive := false, failingMarks := 3, failedMakeUpExam := false, earlierMoves := 0 }

/-- St. 2 is not the narrower: it also covers one failing mark. -/
theorem moveUp_not_special : ¬ MoreSpecific moveUp repeatGrade :=
  not_moreSpecific_of (t := { witness with failingMarks := 1 }) (Or.inr ⟨Or.inr rfl, Nat.le_refl 1⟩)
    (fun h => h.elim (fun h => absurd h (by decide)) (fun h => absurd h (by decide)))

/-- St. 5 is not the narrower: it also covers the seventh grade. -/
theorem repeatGrade_not_special : ¬ MoreSpecific repeatGrade moveUp :=
  not_moreSpecific_of (t := { witness with grade := 7 }) (Or.inl (Nat.le_refl 3))
    (fun h => h.elim (fun h => absurd h.1 (by decide)) (fun h => absurd h.1 (by decide)))

/-- The witness has "jednu ili više" failing marks in the third grade (st. 2: moved up) and "tri i više" (st. 5:
repeats). One act, crossing conditions, no clause that orders them: genuine. -/
theorem conflict : GenuineConflict moveUp repeatGrade :=
  ⟨witness, collides witness (Or.inr rfl) (Nat.le_refl 3) (by decide),
    unsettled_within_act_of_incomparable rfl moveUp_not_special repeatGrade_not_special
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: with one or two failing marks and no make-up exam only st. 2 speaks. -/
theorem no_collide_below_three (s : Situation) (hf : s.failingMarks < 3) (hx : s.failedMakeUpExam = false) :
    ¬ Collide moveUp repeatGrade s := by
  intro ⟨_, h, _⟩
  rcases h.1 with h | h
  · omega
  · rw [hx] at h; cases h

/-- Control: the third time, st. 4 sends the pupil to repeat the grade, as st. 5 does. -/
theorem no_collide_third_time (s : Situation) (hm : 2 ≤ s.earlierMoves) : ¬ Collide moveUp repeatGrade s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, hm⟩

end BihLaw.Findings.Bih0698CrossCheck
