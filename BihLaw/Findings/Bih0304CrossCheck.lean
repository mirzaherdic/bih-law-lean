import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0304, cross-check (MH-511)

Second formalization, written without reading `BihLaw.Findings.Bih0304` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/pravilnik-o-ocjenjivanju-ucenika-u-nastavi-i-polaganju-ispita-u-srednjoj-skoli/` and
`corpus/rs/zakon-o-srednjem-obrazovanju-i-vaspitanju/`.

**The law.** Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20,
92/20, 55/23, 59/26):

* čl. 31 st. 1 tač. 2: a school may be founded as an "umjetnička – muzička, baletska, likovna škola": a
  music school is an art school.
* čl. 80 st. 1 tač. 6: the exams of a secondary school include the "godišnji" exam.
* čl. 80 st. 8: "Godišnji ispit polažu učenici umjetničkih škola na kraju svakog razreda." No exception is
  written in čl. 80 or elsewhere in the law. The law exempts only from the matura and final exam (čl. 79
  st. 4: "Učenik koji je tokom cijelog srednjeg obrazovanja imao odličan uspjeh i primjerno vladanje
  oslobađa se polaganja maturskog, odnosno završnog ispita."), which shows the law writes its exemptions
  out; it gives none for the annual exam.
* čl. 78 st. 11: the minister adopts the rulebook on assessment and exams (the rulebook below).

**The rulebook.** Правилник о оцјењивању ученика у настави и полагању испита у средњој школи
(Službeni glasnik Republike Srpske 24/19), a bylaw of the minister under čl. 78 st. 11:

* čl. 43 st. 1: "Годишњи испит на крају наставне године полажу ученици музичке школе, из главног предмета
  – инструмента, односно соло пјевања, утврђених наставним програмом." (st. 2: pupils of the school for
  music talents take it in all professional subjects.)
* čl. 44 st. 3: "Наставничко вијеће може ослободити ученика полагања контролног и годишњег испита из
  предмета из кога је те школске године освојио једно од прва три мјеста на републичком или
  међународном такмичењу, или ако је одржао јавни концерт у другом полугодишту текуће школске године."

**The collision.** A pupil of a music school (an art school) won second place in piano, his main subject,
at a republic competition this school year. The teachers' council may exempt him from the annual exam in
piano (rulebook čl. 44 st. 3); since the main subject is the only subject of a music school's annual exam
(čl. 43 st. 1), he then takes no annual exam at the end of the grade, which the law requires of every
art-school pupil (čl. 80 st. 8). The rulebook allows what the law forbids. A bylaw against its law, no
yielding clause in either: specialis and posterior do not reach across ranks, so the conflict is genuine
(`unsettled_of_rank_ne`); the law prevails (`law_prevails`), and the rulebook's exemption is unlawful
where it collides.

**Reading.** "Polažu … na kraju svakog razreda" is read as a duty of each art-school pupil to take the
annual exam at the end of every grade (in the subjects the curriculum sets for it). "Osloboditi ученика
полагања" is read as the pupil not taking it. The concert alternative of čl. 44 st. 3 gives a second
witness class (`concertWitness`).
-/

namespace BihLaw.Findings.Bih0304CrossCheck

open BihLaw

/-- A secondary-school pupil at the end of a school year. -/
structure Situation where
  /-- the school is an art school (čl. 31 st. 1 tač. 2 of the law) -/
  artSchool : Bool
  /-- the school is a music school (rulebook čl. 43 st. 1; a kind of art school) -/
  musicSchool : Bool
  /-- the pupil is at the end of a grade (law čl. 80 st. 8) -/
  endOfGrade : Bool
  /-- this school year, in the main subject, the pupil won one of the first three places at a republic
  or international competition (rulebook čl. 44 st. 3) -/
  topThreeRepublicOrInternational : Bool
  /-- the pupil gave a public concert in the second half of the current school year (čl. 44 st. 3) -/
  publicConcertSecondHalf : Bool
  deriving Repr, DecidableEq

/-- What happens about the annual exam in the main subject at the end of the grade: the pupil takes it,
or is exempted and does not. For a music school this is the whole annual exam (rulebook čl. 43 st. 1). -/
structure Conduct where
  takesAnnualExam : Bool
  deriving Repr, DecidableEq

def zsov (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о оцјењивању ученика у настави и полагању испита у средњој школи",
    gazette := "Službeni glasnik Republike Srpske 24/19", article }

/-- Law čl. 80 st. 8: "Godišnji ispit polažu učenici umjetničkih škola na kraju svakog razreda." Every
art-school pupil at the end of a grade; no exception. -/
def annualExam : Norm Situation Conduct :=
  { source := zsov "čl. 80 st. 8",
    scope := fun s => s.artSchool = true ∧ s.endOfGrade = true,
    deontic := .duty fun _ c => c.takesAnnualExam = true }

/-- Rulebook čl. 44 st. 3, read with čl. 43 st. 1: in a music school, at the end of the year, the
teachers' council "може ослободити ученика полагања … годишњег испита из предмета из кога је те школске
године освојио једно од прва три мјеста на републичком или међународном такмичењу, или ако је одржао
јавни концерт у другом полугодишту текуће школске године". -/
def exemption : Norm Situation Conduct :=
  { source := pravilnik "čl. 44 st. 3",
    scope := fun s => s.musicSchool = true ∧ s.endOfGrade = true ∧
      (s.topThreeRepublicOrInternational = true ∨ s.publicConcertSecondHalf = true),
    deontic := .permission fun _ c => c.takesAnnualExam = false }

/-- The witness: a pupil of a music school (an art school), at the end of the grade, who placed second in
piano at a republic competition this school year. -/
def witness : Situation :=
  { artSchool := true, musicSchool := true, endOfGrade := true,
    topThreeRepublicOrInternational := true, publicConcertSecondHalf := false }

/-- The other alternative: a public concert in the second half of the year, no competition. -/
def concertWitness : Situation :=
  { witness with topThreeRepublicOrInternational := false, publicConcertSecondHalf := true }

theorem collide (s : Situation) (ha : s.artSchool = true) (hm : s.musicSchool = true)
    (he : s.endOfGrade = true)
    (hw : s.topThreeRepublicOrInternational = true ∨ s.publicConcertSecondHalf = true) :
    Collide exemption annualExam s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hm, he, hw⟩, Norm.applies_of_no_exceptions rfl ⟨ha, he⟩,
    ⟨{ takesAnnualExam := false }, rfl, by simp⟩⟩

theorem unsettled : ¬ Settled exemption annualExam ∧ ¬ Settled annualExam exemption :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The music-school pupil who placed second at a republic competition: the rulebook lets the council
exempt him from the annual exam, the law requires him to take it at the end of every grade. -/
theorem conflict : GenuineConflict exemption annualExam :=
  ⟨witness, collide witness rfl rfl rfl (Or.inl rfl), unsettled⟩

theorem conflict_concert : GenuineConflictAt exemption annualExam concertWitness :=
  ⟨collide concertWitness rfl rfl rfl (Or.inr rfl), unsettled⟩

/-- *Lex superior*: in the witness the law is the norm to apply. -/
theorem law_prevails : Prevails annualExam exemption witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩,
    ⟨.superior, Or.inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by intro h; cases h)
  | posterior => exact absurd hp.2.1 (by intro h; cases h)
  | express =>
    rcases hp with h | h
    · exact h
    · exact absurd h.2.2 (by intro h; cases h)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h

end BihLaw.Findings.Bih0304CrossCheck
