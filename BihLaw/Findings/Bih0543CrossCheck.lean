import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0543, cross-check (MH-585)

Second formalization, written without reading `BihLaw.Findings.Bih0543` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Bylaw.** Правилник о оцјењивању ученика у настави и полагању испита у средњој школи (Službeni glasnik
Republike Srpske 24/19; adopted under Zakon o srednjem obrazovanju i vaspitanju čl. 78 st. 11, preamble):

* čl. 43 st. 1: "Годишњи испит на крају наставне године полажу ученици музичке школе, из главног предмета –
  инструмента, односно соло пјевања, утврђених наставним програмом."
* čl. 44 st. 1: "Да би ученик полагао испит из члана 43. став 1. овог правилника треба да: најмање два пута
  годишње учествује у музичким смотрама, интерним или јавним музичким часовима, колоквијумима, концертима,
  интерним такмичењима и другим активностима које школа организује."
* čl. 44 st. 2: "Ако ученик није учествовао у активностима из става 1. овог члана, не може полагати годишњи
  испит из инструмента, односно соло пјевања."
* čl. 44 st. 3: the teachers' council may exempt a pupil from the control and annual exam after a top-three
  place at a republic or international competition or a public concert in the second half-year.

*Reading.* St. 2 forbids the annual exam in the instrument or solo singing to a pupil who did not take part in
the activities of st. 1; read with st. 1, "did not take part" means fewer than two times in the year. On the
narrower reading (not once) the witness, who took part in none, still falls under it (`witness_narrow`). St. 3 is
an exemption from the exam, not a permission to sit it, and does not touch st. 2; the witness was not exempted.

**Law.** Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23,
59/26):

* čl. 80 st. 8: "Godišnji ispit polažu učenici umjetničkih škola na kraju svakog razreda." (st. 7 in 41/18;
  renumbered by 35/20 čl. 8, wording unchanged.)
* čl. 80 st. 9: "Ukoliko učenik dobije nedovoljnu ocjenu na godišnjem ispitu iz glavnog predmeta, upućuje se na
  ponavljanje razreda."
* čl. 31 st. 1 tač. 2: a school may be registered as "umjetnička – muzička, baletska, likovna škola": a music
  school is an art school.
* čl. 78 st. 11: "Ministar donosi pravilnik o ocjenjivanju učenika u nastavi i polaganju ispita u srednjoj
  školi."

*Reading.* St. 8 is a duty without conditions: every pupil of an art school sits the annual exam at the end of
every grade; st. 9 shows the exam covers the main subject. The law gives no condition of participation and no
exception. Čl. 78 st. 11 authorises the Minister to regulate assessment and examinations; it is not a clause by
which čl. 80 st. 8 gives way to the rulebook ('ako … nije drugačije određeno'), so the rulebook cannot take the
exam away from a pupil the law gives it to.

**Conduct.** Whether the pupil sits the annual exam in the main subject (instrument or solo singing) at the end
of the grade.
-/

namespace BihLaw.Findings.Bih0543CrossCheck

open BihLaw

/-- Kinds of secondary school (Zakon čl. 31 st. 1). -/
inductive SchoolKind where
  | gymnasium
  | music
  | ballet
  | fineArts
  | technical
  | vocational
  | religious
  | specialNeeds
  deriving Repr, DecidableEq

/-- "umjetnička – muzička, baletska, likovna škola" (čl. 31 st. 1 tač. 2). -/
def SchoolKind.art : SchoolKind → Bool
  | .music | .ballet | .fineArts => true
  | _ => false

structure Situation where
  /-- a secondary school in the RS -/
  rsSecondary : Bool
  kind : SchoolKind
  /-- the end of a grade (of the teaching year) -/
  endOfGrade : Bool
  /-- times in the year the pupil took part in the school's activities of Pravilnik čl. 44 st. 1 -/
  participations : Nat
  /-- exempted by the teachers' council under Pravilnik čl. 44 st. 3 -/
  exempted : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the pupil sits the annual exam in the main subject, the instrument or solo singing -/
  sitsAnnualExam : Bool
  deriving Repr, DecidableEq

def zsov (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о оцјењивању ученика у настави и полагању испита у средњој школи",
    gazette := "Službeni glasnik Republike Srpske 24/19", article }

/-- Zakon čl. 80 st. 8 (with čl. 31 st. 1 tač. 2 and čl. 80 st. 9): "Godišnji ispit polažu učenici umjetničkih
škola na kraju svakog razreda." Conditions: a pupil of an RS secondary art school at the end of a grade. Duty:
the pupil sits the annual exam. -/
def lawExam : Norm Situation Conduct :=
  { source := zsov "čl. 80 st. 8",
    scope := fun s => s.rsSecondary = true ∧ s.kind.art = true ∧ s.endOfGrade = true,
    deontic := .duty fun _ c => c.sitsAnnualExam = true }

/-- Pravilnik čl. 44 st. 2 (with st. 1 and čl. 43 st. 1): "Ако ученик није учествовао у активностима из става 1.
овог члана, не може полагати годишњи испит из инструмента, односно соло пјевања." Conditions: a pupil of an RS
secondary music school at the end of the teaching year, who took part fewer than two times. Duty (prohibition):
the pupil does not sit the annual exam. -/
def bylawBar : Norm Situation Conduct :=
  { source := pravilnik "čl. 44 st. 2",
    scope := fun s => s.rsSecondary = true ∧ s.kind = .music ∧ s.endOfGrade = true ∧
      s.participations < 2,
    deontic := .duty fun _ c => c.sitsAnnualExam = false }

/-- A pupil of an RS secondary music school at the end of a grade who took part in none of the school's
musical activities that year and was not exempted. -/
def witness : Situation :=
  { rsSecondary := true, kind := .music, endOfGrade := true, participations := 0, exempted := false }

theorem law_applies : lawExam.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

theorem bylaw_applies : bylawBar.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩

/-- The witness falls under the narrower reading of čl. 44 st. 2 too (took part not once). -/
theorem witness_narrow : witness.participations = 0 := rfl

/-- Sitting breaks the rulebook; not sitting breaks the law. -/
theorem clash : Deontic.Clash lawExam.deontic bylawBar.deontic witness := by
  intro c ⟨h1, h2⟩
  simp only at h1 h2
  rw [h1] at h2
  exact Bool.noConfusion h2

/-- A law and a bylaw of the RS, neither yielding: no reconciling rule. -/
theorem unsettled : ¬ Settled lawExam bylawBar ∧ ¬ Settled bylawBar lawExam :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a pupil of a secondary music school who took part in none of the school's musical activities
that year and was not exempted under čl. 44 st. 3. The law makes every art-school pupil sit the annual exam at
the end of every grade (čl. 80 st. 8; a music school is an art school, čl. 31 st. 1 tač. 2); the rulebook forbids
the pupil the annual exam in the instrument or solo singing (čl. 44 st. 2). No conduct honours both. A law and
its bylaw, neither yielding: genuine (the bylaw is unlawful where it collides). -/
theorem conflict : GenuineConflict lawExam bylawBar :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash⟩, unsettled⟩

/-- Control: a pupil who took part twice falls outside the prohibition. -/
theorem no_collision_two_participations :
    ¬ Collide lawExam bylawBar { witness with participations := 2 } := by
  intro ⟨_, ⟨⟨_, _, _, h⟩, _⟩, _⟩
  exact absurd h (by decide)

/-- Control: a ballet school (an art school, not a music school) is under the law only. -/
theorem no_collision_ballet :
    ¬ Collide lawExam bylawBar { witness with kind := .ballet } := by
  intro ⟨_, ⟨⟨_, h, _⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0543CrossCheck
