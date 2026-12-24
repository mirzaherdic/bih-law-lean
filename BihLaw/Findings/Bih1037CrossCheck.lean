import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1037, cross-check (MH-1214)

Second formalization, written without reading `BihLaw.Findings.Bih1037` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1214 and the text in `corpus/`.

**Can one institution satisfy both?** Yes: a public school that the Government designates and the Ministry also
authorises. The articles do not require that coincidence. Čl. 51 st. 4 speaks of any 'установа за образовање одраслих'
with the programme and the Ministry's authorisation, and čl. 13 st. 2 lets private persons found one. The collision is
at an authorised institution that is not a designated public school.

**Is čl. 38 the special rule?** It names informal and self-directed learning only, while čl. 51 st. 3 and 4 also cover
non-formal education. But čl. 51 st. 4 names 'информално учење' itself, and governs only where an authorised institution
runs the programme, a condition čl. 38 does not have. Neither is strictly narrower.

**Does 'у складу са овим Законом' in čl. 38 give way to čl. 51?** No: it refers to the law's rules on the exam in
general, and the same sentence goes on to fix where the exam is taken.
-/

namespace BihLaw.Findings.Bih1037CrossCheck

open BihLaw

/-- How the knowledge or skill was acquired (čl. 7). -/
inductive Learning where
  | formal
  | nonFormal
  | informal
  | selfDirected
  deriving DecidableEq, Repr

/-- An adult who wants knowledge verified by an examination, and the adult education institution they turn to. -/
structure Situation where
  /-- 'одрасли' (čl. 4 tač. б) -/
  adult : Bool
  learning : Learning
  /-- an assistant's, master's or craft examination, which čl. 52 leaves to the crafts law -/
  craftExam : Bool
  /-- the institution is an 'установа за образовање одраслих' (čl. 13) -/
  adultInstitution : Bool
  /-- it runs a programme for the same knowledge, skills and abilities (čl. 51 st. 4) -/
  sameProgramme : Bool
  /-- it has the Ministry's authorisation to hold these examinations (čl. 51 st. 4) -/
  authorised : Bool
  /-- it is a public institution, a school (čl. 38) -/
  publicSchool : Bool
  /-- the Government designated it (čl. 38) -/
  designated : Bool
  deriving DecidableEq, Repr

/-- Where the examination that verifies the knowledge is held. -/
inductive Conduct where
  /-- at the institution of the situation -/
  | atInstitution
  /-- at another institution, a public school the Government designated -/
  | atDesignatedSchool
  deriving DecidableEq, Repr

def zoo (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Закон о образовању одраслих Босанско-подрињског кантона Горажде"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 5/15, 12/19, 7/26", article }

/-- Čl. 52 st. 1: assistant's and master's examinations and the examination for tied crafts are held under the crafts
law. -/
def craftExams : Exception Situation :=
  { source := zoo "čl. 52 st. 1", holds := fun s => s.craftExam = true }

/-- Čl. 51 st. 3: "Одрасли могу доказати знања, вјештине и способности, неовисно о начину на који су стечена, полагањем
испита."; st. 4: "Испите из става (3) овога члана организује и проводи установа за образовање одраслих која изводи
програм за стицање истих знања, вјештина и способности и која добије овлаштење Министарства за провођење испита за
верификовање претходно стеченог знања, вјештина и компетенција кроз неформално образовање или информално учење."
Self-directed learning is included through st. 2 and 'неовисно о начину'. The institution may hold the examination. -/
def examAtAuthorised : Norm Situation Conduct :=
  { source := zoo "čl. 51 st. 3 i 4"
    enacted := 20150521
    scope := fun s => s.adult = true ∧ s.learning ≠ .formal ∧ s.adultInstitution = true ∧ s.sameProgramme = true ∧
      s.authorised = true
    exceptions := [craftExams]
    deontic := .permission fun _ c => c = .atInstitution }

/-- Čl. 38: "Знања и вјештине стечене путем информалног и самоусмјереног учења верификују се у складу са овим Законом,
полагањем испита у јавној установи - школи коју одреди Влада." The institution of the situation will do only if it is
such a school. -/
def examAtDesignated : Norm Situation Conduct :=
  { source := zoo "čl. 38"
    enacted := 20150521
    scope := fun s => s.adult = true ∧ (s.learning = .informal ∨ s.learning = .selfDirected)
    exceptions := [craftExams]
    deontic := .duty fun s c => c = .atInstitution → s.publicSchool = true ∧ s.designated = true }

/-- An adult with informally acquired skills, at a private institution the Ministry authorised. -/
def witness : Situation :=
  { adult := true, learning := .informal, craftExam := false, adultInstitution := true, sameProgramme := true
    authorised := true, publicSchool := false, designated := false }

/-- Neither rule is strictly narrower: čl. 51 also covers non-formal education, čl. 38 also cases without an authorised
institution. -/
theorem unsettled :
    ¬ Settled examAtAuthorised examAtDesignated ∧ ¬ Settled examAtDesignated examAtAuthorised :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with learning := .nonFormal })
      (by simp [examAtAuthorised, witness]) (by simp [examAtDesignated, witness]))
    (not_moreSpecific_of (t := { witness with authorised := false })
      (by simp [examAtDesignated, witness]) (by simp [examAtAuthorised, witness]))
    (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)

/-- The two collide wherever both govern and the authorised institution is not a designated public school. -/
theorem collide_unless_designated (s : Situation) (ha : examAtAuthorised.applies s) (hd : examAtDesignated.applies s)
    (hn : ¬ (s.publicSchool = true ∧ s.designated = true)) :
    GenuineConflictAt examAtAuthorised examAtDesignated s :=
  ⟨⟨ha, hd, .atInstitution, rfl, fun h => hn (h rfl)⟩, unsettled⟩

/-- At a designated public school the two do not collide. -/
theorem no_collision_at_designated (s : Situation) (hp : s.publicSchool = true) (hd : s.designated = true) :
    ¬ Collide examAtAuthorised examAtDesignated s :=
  fun ⟨_, _, _, _, h⟩ => h fun _ => ⟨hp, hd⟩

/-- Witness: an adult who learned a skill at work asks a private adult education institution, which runs a programme for
that skill and has the Ministry's authorisation, to examine them. Čl. 51 st. 4 lets it hold the examination; čl. 38 has
the same informally acquired skill verified in a public school the Government designates. -/
theorem conflict : GenuineConflict examAtAuthorised examAtDesignated := by
  refine ⟨witness, collide_unless_designated _ ⟨by simp [examAtAuthorised, witness], ?_⟩
    ⟨by simp [examAtDesignated, witness], ?_⟩ (by simp [witness])⟩ <;>
  · intro e he
    simp [examAtAuthorised, examAtDesignated] at he
    subst he
    simp [craftExams, witness]

end BihLaw.Findings.Bih1037CrossCheck
