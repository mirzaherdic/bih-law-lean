import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1886: fire protection inspection in Srednjobosanski kanton, named among the tasks of the Ministry of Internal Affairs (čl. 5) and of the Cantonal Administration for Civil Protection (čl. 16) vs the same tasks within one body (FBiH Zakon o organizaciji organa uprave čl. 35 st. 1 tač. 1 b)

Rejected candidate, proved here (MH-1387).

SBK Zakon o organizovanju i djelokrugu kantonalnih ministarstava (ZOD; 15/12 with 11/19 applied in this project; the correction 17/12 is missing):
* čl. 5: 'Ministarstvo unutrašnjih poslova obavlja upravne, stručne i druge poslove utvrđene zakonom … i to: … inspekcijski nadzor u zaštiti od požara i eksplozija'.
* čl. 16: 'Kantonalna uprava za civilnu zaštitu obavlja određene upravne i stručne poslove utvrđene zakonom … i to: … obavljanje inspekcijskoga
  nadzora iz oblasti zaštite i spašavanja, zaštite od požara te vatrogastva'.

FBiH Zakon o organizaciji organa uprave (ZOOU; 35/05):
* čl. 35 st. 1: 'Prilikom osnivanja organa uprave … mora se polaziti od sljedećih kriterija … 1) … b) da se isti i slični upravni i stručni
  poslovi obavljaju u okviru jednog organa uprave … i tako osigura da se takvi poslovi grupišu u okviru istog organa uprave'.
* čl. 46: cantonal bodies are founded and their scope set by the cantonal law 'u skladu sa ovim Zakonom'.
* čl. 5 st. 1: 'Nadležnost federalnih i kantonalnih organa uprave … utvrđuje se zakonom kojim se uređuje određena upravna oblast'.

FBiH Zakon o unutrašnjim poslovima (81/14) čl. 3 st. 2: internal affairs shared by the Federation and the cantons are '… inspekcijski nadzor zaštite od požara, …'.
FBiH Zakon o zaštiti i spašavanju čl. 28 st. 2 tač. 7: the cantonal civil protection administration 'organizuje i provodi poslove zaštite od požara i vatrogastvo'.

First question of the issue: does čl. 35 bind the founding law? Yes, read so here: 'mora se', 'i tako osigura', and čl. 46.

Second question: do čl. 5 and čl. 16 give one and the same inspection to two bodies? No. Both give only tasks 'utvrđene zakonom', and by ZOOU čl. 5 st. 1
the law on the field says which body has a task. The federal laws put fire protection in both fields: its inspection among the internal affairs, its organisation
with civil protection. So each article names its own body's part of the inspection, and each part has one body.
`compatible` proves that then nothing collides; `both_have_content` that neither article is empty; `literal_genuine` records the reading not followed
(each body inspects everything).

The law on the field (added in MH-1716): the FBiH Zakon o zaštiti od požara i vatrogastvu (64/09, 77/25) divides the inspection question by question.
The cantonal civil protection administration inspects the questions of čl. 148; the cantonal ministries of the interior the rest, 'osim u pitanjima koja su u
čl. 145. i 148. ovog zakona, stavljena u nadležnost inspekcije Federalne, odnosno kantonalne uprave civilne zaštite' (čl. 150 st. 1). Which body has a given
question is a field of the situation (`givenTo`); the lists of čl. 145, 148 and 151 are not encoded.

Modelling choices. Situation: one question of fire protection to be inspected. Conduct: for each of the two bodies, whether the canton has it inspect that question.
-/

namespace BihLaw.Findings.Bih1886

open BihLaw

/-- The two bodies of ZOD čl. 5 and čl. 16. -/
inductive Body where
  /-- 'Ministarstvo unutrašnjih poslova' -/
  | ministry
  /-- 'Kantonalna uprava za civilnu zaštitu' -/
  | civilProtection
  deriving DecidableEq, Repr

/-- One question of fire protection to be inspected. -/
structure Question where
  /-- It is within the competence of Srednjobosanski kanton. -/
  inCanton : Bool
  /-- The body to which the law on the field gives its inspection (ZOOU čl. 5 st. 1; ZOD: 'poslove utvrđene zakonom'). -/
  givenTo : Body
  deriving DecidableEq, Repr

/-- Which of the two bodies the canton has inspect the question. -/
abbrev Assignment := Body → Bool

/-- ZOD čl. 5 and čl. 16 (quoted above).

Conditions encoded: a question of fire protection in the canton. Compliant: a body to which the law gives the inspection carries it out. -/
def cantonal : Norm Question Assignment :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o organizovanju i djelokrugu kantonalnih ministarstava i drugih tijela kantonalne uprave Srednjobosanskog kantona",
        gazette := "Službene novine Srednjobosanskog kantona 15/12, 11/19",
        article := "čl. 5, čl. 16" }
    scope := fun q => q.inCanton = true
    deontic := .duty fun q a => ∀ b, q.givenTo = b → a b = true }

/-- ZOOU čl. 35 st. 1 tač. 1 b (quoted above), read as binding.

Conditions encoded: any such question, in any canton. Compliant: not both bodies have the same task. -/
def oneBody : Norm Question Assignment :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 35/05",
        article := "čl. 35 st. 1 tač. 1" }
    scope := fun _ => True
    deontic := .duty fun _ a => ¬ (a .ministry = true ∧ a .civilProtection = true) }

/-- Having each question inspected by the body the law names honours both laws. The rejection of BIH-1886, proved. -/
theorem compatible (q : Question) : ¬ Collide cantonal oneBody q := by
  rintro ⟨_, _, h⟩
  refine h (fun b => decide (q.givenTo = b)) ⟨fun b hb => by simp [hb], ?_⟩
  cases hq : q.givenTo <;> simp [hq]

theorem no_genuine : ¬ GenuineConflict cantonal oneBody :=
  fun ⟨q, h, _⟩ => compatible q h

/-- Neither article is empty on this reading: a question given to each body is governed by it. -/
theorem both_have_content (b : Body) : cantonal.applies ⟨true, b⟩ :=
  Norm.applies_of_no_exceptions rfl rfl

/-- ZOD on the candidate's reading: each of the two bodies inspects every question of fire protection. -/
def cantonalBoth : Norm Question Assignment :=
  { cantonal with deontic := .duty fun _ a => ∀ b, a b = true }

/-- On that reading the laws would conflict, and no rule would settle it (two legal orders). The rejection rests on the reading of čl. 5 and 16. -/
theorem literal_genuine : GenuineConflict cantonalBoth oneBody :=
  ⟨⟨true, .ministry⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
      fun _ ⟨h, h'⟩ => h' ⟨h .ministry, h .civilProtection⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1886
