import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0312, cross-check (MH-492)

Second formalization, written without reading `BihLaw.Findings.Bih0312` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/rs/zakon-o-srednjem-obrazovanju-i-vaspitanju/` (41/18 with 35/20, 92/20, 55/23, 59/26
applied by hand; čl. 80 st. 10 is the original st. 9, renumbered by 35/20 čl. 8) and
`corpus/rs/pravilnik-o-sadrzaju-i-nacinu-polaganja-maturskog-ispita-u-muzickim-skolama/` (34/25,
unamended).

**The law.** Zakon o srednjem obrazovanju i vaspitanju, čl. 80:

* st. 1: "U srednjoj školi učenici polažu sljedeće ispite: 1) razredni, 2) završni, 3) maturski,
  4) popravni, 5) dopunski, 6) godišnji."
* st. 10: "Direktor škole imenuje komisije pred kojima se polažu popravni ispiti, razredni ispiti i
  drugi ispiti u srednjem obrazovanju i vaspitanju, koji ne spadaju u redovno ocjenjivanje učenika."
* st. 12: "Ministar donosi … pravilnik o sadržaju i načinu polaganja maturskog ispita u muzičkim
  školama." The law gives the teachers' council no power to appoint examination committees (čl. 141
  st. 2).
* st. 5 names the matura examination for technical schools and gymnasia only; the matura examination
  in music schools rests on st. 1 and 12. St. 10 speaks of examinations "u srednjem obrazovanju i
  vaspitanju" in general, so it reaches music schools (secondary art schools) too.

**The bylaw.** Правилник о садржају и начину полагања матурског испита у музичким школама (34/25):

* čl. 1: the matura examination in music schools "за ученике који се образују на основу Наставног плана
  и програма за умјетничке школе, за занимања четвртог степен сложености, струке Култура и умјетност:
  1) музички сарадник – теоретичар и 2) музички извођач."
* čl. 7 st. 1: "Наставничко вијеће именује чланове испитног одбора и испитне комисије за спровођење и
  полагање матурског испита, за сваки предмет који се полаже на матурском испиту."
* čl. 7 st. 2: "У случају потребе, наставничко вијеће може да именује већи број испитних комисија за
  исти предмет."
* čl. 24 st. 1: "Усмени испити се полажу пред одговарајућим испитним комисијама."

**The collision.** The examination committee for one subject of the matura examination of a music
performer in a music school: the law has the director appoint it, the bylaw the teachers' council. One
appointment, by one body, meets at most one of them. A bylaw against its law, neither yielding: genuine.

**Readings.** As for BIH-0311 (`BihLaw.Findings.Bih0311CrossCheck`): the matura examination is
outside regular assessment (an examination of čl. 80 st. 1, not the assessment in teaching of čl. 73
to 75); each provision gives the power of appointment to one body; the examination board is left out.
-/

namespace BihLaw.Findings.Bih0312CrossCheck

open BihLaw

/-- The examinations of čl. 80 st. 1. -/
inductive Exam where
  | razredni | zavrsni | maturski | popravni | dopunski | godisnji
  deriving Repr, DecidableEq

/-- The kind of secondary school. -/
inductive School where
  | gymnasium | technical | vocational | music | otherArt
  deriving Repr, DecidableEq

/-- The committee before which (a part of) an examination is taken. -/
structure Situation where
  school : School
  exam : Exam
  /-- the pupil is educated for music associate – theorist or music performer (bylaw čl. 1) -/
  listedOccupation : Bool
  deriving Repr, DecidableEq

/-- The bodies of a school that could make an appointment. -/
inductive Body where
  | director | teachersCouncil | schoolBoard | other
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
    act := "Правилник о садржају и начину полагања матурског испита у музичким школама",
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

/-- Bylaw čl. 7 st. 1–2 (with čl. 1 and čl. 24 st. 1): "Наставничко вијеће именује чланове испитног
одбора и испитне комисије за спровођење и полагање матурског испита, за сваки предмет …". Condition: the
matura examination in a music school, for a listed occupation. Duty: the teachers' council appoints the
committee. -/
def councilAppoints : Norm Situation Conduct :=
  { source := bylawSrc "čl. 7 st. 1",
    scope := fun s => s.school = .music ∧ s.exam = .maturski ∧ s.listedOccupation = true,
    deontic := .duty fun _ c => c.appointedBy = .teachersCouncil }

/-- The committee for one subject of the matura examination of a music performer in a music school. -/
def witness : Situation := { school := .music, exam := .maturski, listedOccupation := true }

theorem collide : Collide directorAppoints councilAppoints witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h1 : c.appointedBy = .director := h1
  have h2 : c.appointedBy = .teachersCouncil := h2
  rw [h1] at h2
  cases h2

/-- The examination committee for a subject of the matura examination in a music school: the law
(čl. 80 st. 10) has the director appoint it, the bylaw (čl. 7 st. 1) the teachers' council. A bylaw
against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict directorAppoints councilAppoints :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails directorAppoints councilAppoints witness :=
  (superior_beats_posterior (a := directorAppoints) (b := councilAppoints) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

end BihLaw.Findings.Bih0312CrossCheck
