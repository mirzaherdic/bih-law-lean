import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0313, cross-check (MH-497)

Second formalization, written without reading `BihLaw.Findings.Bih0313` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/rs/zakon-o-srednjem-obrazovanju-i-vaspitanju/` (41/18 with 35/20, 92/20, 55/23, 59/26
applied by hand; čl. 80 st. 10 is the original st. 9, renumbered by 35/20 čl. 8) and
`corpus/rs/pravilnik-o-sadrzaju-i-nacinu-polaganja-zavrsnog-i-maturskog-ispita-u-srednjim-strucnim-i-tehnickim-skolama/`
(34/25, unamended, the Ministry's copy).

**The law.** Zakon o srednjem obrazovanju i vaspitanju, čl. 80:

* st. 1: "U srednjoj školi učenici polažu sljedeće ispite: 1) razredni, 2) završni, 3) maturski,
  4) popravni, 5) dopunski, 6) godišnji."
* st. 4: "Završni ispit polažu učenici koji su uspješno završili treći razred srednje stručne škole."
* st. 5: "Maturski ispit polažu učenici koji su uspješno završili četvrti razred srednje tehničke
  škole i gimnazije."
* st. 10: "Direktor škole imenuje komisije pred kojima se polažu popravni ispiti, razredni ispiti i
  drugi ispiti u srednjem obrazovanju i vaspitanju, koji ne spadaju u redovno ocjenjivanje učenika."
* st. 12: "Ministar donosi pravilnik o sadržaju i načinu polaganja završnog i maturskog ispita u
  srednjim stručnim i tehničkim školama, …". The bylaw's basis (its preamble cites čl. 80 st. 12): the
  content and the conduct of the examinations. It does not give the bylaw the power to name another
  appointing body, and the tasks of the teachers' council in čl. 141 st. 2 do not include appointing
  examination committees (t. 6 "verifikuje zaključne ocjene iz svih oblika nastave i ispita", t. 8
  "određuje vanredni ispitni rok").

**The bylaw.** Правилник о садржају и начину полагања завршног и матурског испита у средњим стручним и
техничким школама (34/25):

* čl. 1: the final examination of three-year vocational education and the matura examination of
  four-year vocational (technical) education; čl. 2 st. 1–2: "Завршни испит полажу редовни и ванредни
  ученици који су успјешно завршили трећи разред средње стручне школе у трогодишњем трајању."; "Матурски
  испит полажу редовни и ванредни ученици који су успјешно завршили четврти разред средње стручне
  техничке школе у четворогодишњем трајању."
* čl. 7: "Наставничко вијеће именује чланове испитног одбора и испитну комисију за спровођење и
  полагање завршних и матурских испита у школи."
* čl. 12 st. 1, 2, 6: the committee members "именују се за сваки предмет који се полаже на завршном
  или матурском испиту"; the committee "из члана 7." has three members; the committees propose the
  grades. čl. 14 st. 4: the committee decides only with all members present. So these are the
  committees before which the examination is taken.
* čl. 12 st. 7: "Директор школе може да именује већи број испитних комисија за исти предмет." Read as an
  exception to čl. 7 for the case of several committees for one subject (`severalCommittees`): there
  the director may appoint them. The witness has one committee for the subject, so it changes nothing
  there; kept as an exception it shows what removes the case.

**The collision.** The examination committee for the practical work of the final examination in a
three-year vocational school, one committee for the subject. The law requires the director to appoint
it, the bylaw the teachers' council. One appointment is made by one body, so no appointment meets both.
A bylaw against its law, neither yielding: genuine (`unsettled_of_rank_ne`). The same holds for the
matura examination in a four-year technical school (`conflict_matura`).

**Readings.**

* The final and the matura examination are "drugi ispiti … koji ne spadaju u redovno ocjenjivanje
  učenika": they are examinations of čl. 80 st. 1, taken at the end of schooling before a committee
  (čl. 79 st. 3), not the formative and summative assessment in teaching (čl. 4 t. 15, 16). So is every
  examination of st. 1; the situation type holds only those, and st. 10 governs all of them.
* "Direktor škole imenuje" and "Наставничко вијеће именује" each give the power of appointment to one
  body; the conduct is the body that makes the appointment. A joint act or a proposal by one body and
  appointment by the other is in neither text (the director chairs the council, čl. 132 st. 3 t. 6, but
  a decision of the council is the council's).
* The examination board (испитни одбор) is left out: whether the law's "komisije" covers it is not
  needed, since the subject committees alone collide.
-/

namespace BihLaw.Findings.Bih0313CrossCheck

open BihLaw

/-- The examinations of čl. 80 st. 1. -/
inductive Exam where
  | razredni | zavrsni | maturski | popravni | dopunski | godisnji
  deriving Repr, DecidableEq

/-- The kind of secondary school. -/
inductive School where
  /-- three-year vocational school ('srednja stručna škola u trogodišnjem trajanju') -/
  | vocational3
  /-- four-year technical school ('srednja stručna tehnička škola u četvorogodišnjem trajanju') -/
  | technical4
  | gymnasium | art | music
  deriving Repr, DecidableEq

/-- The committee before which (a part of) an examination is taken. -/
structure Situation where
  school : School
  exam : Exam
  /-- the director appoints more than one committee for the same subject (bylaw čl. 12 st. 7) -/
  severalCommittees : Bool
  deriving Repr, DecidableEq

/-- The bodies of a school that could make an appointment. -/
inductive Body where
  | director | teachersCouncil | schoolBoard | examinationBoard | other
  deriving Repr, DecidableEq

/-- Who appoints the committee. -/
structure Conduct where
  appointedBy : Body
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def bylawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о садржају и начину полагања завршног и матурског испита у средњим стручним и техничким школама",
    gazette := "Službeni glasnik Republike Srpske 34/25", article }

/-- An examination "koji ne spada u redovno ocjenjivanje učenika" (čl. 80 st. 10): every examination
of st. 1. -/
def outsideRegularAssessment : Exam → Prop
  | .razredni | .zavrsni | .maturski | .popravni | .dopunski | .godisnji => True

/-- Law čl. 80 st. 10: "Direktor škole imenuje komisije pred kojima se polažu popravni ispiti, razredni
ispiti i drugi ispiti u srednjem obrazovanju i vaspitanju, koji ne spadaju u redovno ocjenjivanje
učenika." Condition: a committee before which an examination outside regular assessment is taken, in
any secondary school. Duty: the director appoints it. -/
def directorAppoints : Norm Situation Conduct :=
  { source := lawSrc "čl. 80 st. 10",
    scope := fun s => outsideRegularAssessment s.exam,
    deontic := .duty fun _ c => c.appointedBy = .director }

/-- Bylaw čl. 12 st. 7: "Директор школе може да именује већи број испитних комисија за исти
предмет." -/
def severalByDirector : Exception Situation :=
  { source := bylawSrc "čl. 12 st. 7", holds := fun s => s.severalCommittees = true }

/-- Bylaw čl. 7 (with čl. 1, čl. 2 st. 1–2, čl. 12 st. 1–2): "Наставничко вијеће именује чланове
испитног одбора и испитну комисију за спровођење и полагање завршних и матурских испита у школи."
Conditions: the final examination in a three-year vocational school, or the matura examination in a
four-year technical school. Exception: several committees for one subject (čl. 12 st. 7). Duty: the
teachers' council appoints the committee. -/
def councilAppoints : Norm Situation Conduct :=
  { source := bylawSrc "čl. 7",
    scope := fun s => (s.school = .vocational3 ∧ s.exam = .zavrsni) ∨
      (s.school = .technical4 ∧ s.exam = .maturski),
    exceptions := [severalByDirector],
    deontic := .duty fun _ c => c.appointedBy = .teachersCouncil }

/-- The committee for one subject of the final examination in a three-year vocational school, the only
committee for that subject. -/
def witness : Situation := { school := .vocational3, exam := .zavrsni, severalCommittees := false }

/-- The same for the matura examination in a four-year technical school. -/
def witnessMatura : Situation := { school := .technical4, exam := .maturski, severalCommittees := false }

theorem clash (s : Situation) : Deontic.Clash directorAppoints.deontic councilAppoints.deontic s := by
  intro c ⟨h1, h2⟩
  have h1 : c.appointedBy = .director := h1
  have h2 : c.appointedBy = .teachersCouncil := h2
  rw [h1] at h2
  cases h2

theorem bylaw_applies {s : Situation} (h : councilAppoints.scope s) (hs : s.severalCommittees = false) :
    councilAppoints.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [councilAppoints, List.mem_singleton] at he
  subst he
  simp [severalByDirector, hs]

theorem collide : Collide directorAppoints councilAppoints witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, bylaw_applies (Or.inl ⟨rfl, rfl⟩) rfl, clash _⟩

theorem collide_matura : Collide directorAppoints councilAppoints witnessMatura :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, bylaw_applies (Or.inr ⟨rfl, rfl⟩) rfl, clash _⟩

/-- The examination committee for a subject of the final examination in a three-year vocational
school: the law (čl. 80 st. 10) has the director appoint it, the bylaw (čl. 7) the teachers' council.
A bylaw against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict directorAppoints councilAppoints :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for the matura examination in a four-year technical school. -/
theorem conflict_matura : GenuineConflictAt directorAppoints councilAppoints witnessMatura :=
  ⟨collide_matura, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails directorAppoints councilAppoints witness :=
  (superior_beats_posterior (a := directorAppoints) (b := councilAppoints) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- Control: where the director appoints several committees for one subject (čl. 12 st. 7), the bylaw's
čl. 7 is defeated and there is no collision. -/
theorem no_collision_several :
    ¬ Collide directorAppoints councilAppoints { witness with severalCommittees := true } :=
  not_collide_of_defeated_right ⟨severalByDirector, List.mem_singleton.mpr rfl, rfl⟩

end BihLaw.Findings.Bih0313CrossCheck
