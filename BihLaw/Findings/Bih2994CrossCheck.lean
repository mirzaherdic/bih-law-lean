import BihLaw.Defeasible

/-!
# BIH-2994, cross-check (MH-2740)

The Government's decision setting up the commission that decides appeals in administrative matters puts itself into force
on the day it is adopted (čl. 11); the Constitution of the canton lets no regulation into force before its publication
(čl. 34 st. 1).

Written from the two articles and the claim, before the first formalization was opened. **Corrected after the comparison**
(only this): the blind version (the first commit of MH-2740) had 'propis' as a plain fact, that the act lays down general
rules, which the witness set to true. The Constitution does not define the word, so it is an open term here as in the first
module (`docs/method/formalizing.md`, "Open terms"), and `conflict` takes it as a hypothesis.

* *Situation*: an act of the canton: which act it is, who adopted it, the day it was adopted and the day the canton's gazette published it, if it did.
* *Conduct*: the day from which the act is treated as in force.
* Days are numbered from 1 January of the year of the act (2026).
-/

namespace BihLaw.Findings.Bih2994CrossCheck

/-- The acts told apart: the one of the finding, and any other act of the canton. -/
inductive Act where
  | decision
  | other
  deriving DecidableEq

/-- Who adopted the act. -/
inductive Issuer where
  | assembly
  | government
  | minister
  deriving DecidableEq

structure Situation where
  act : Act
  issuer : Issuer
  /-- The day the act was adopted ('dan donošenja'). -/
  adopted : Nat
  /-- The day the canton's official gazette published it; `none` while it has not. -/
  published : Option Nat

/-- Čl. 11 of the decision. -/
def srcOwn : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .bylaw
  act := "Odluka o osnivanju Komisije za drugostepeno upravno rješavanje"
  gazette := "Službene novine Srednjobosanskog kantona 7/26"
  article := "čl. 11"

/-- Constitution of the canton čl. 34 st. 1. -/
def srcConstitution : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .constitution
  act := "Ustav Srednjobosanskog kantona"
  gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04"
  article := "čl. 34 st. 1"

/-- Čl. 11: 'Ova Odluka stupa na snagu danom donošenja i bit će objavljena u „Službenim novinama Srednjobosanskog
kantona”.' Condition: it is this act. Duty: it is in
force from the day of its adoption, that day and no other. The words on publication set no condition for the entry into force.
It names no higher act it gives way to. -/
def ownEntry : Norm Situation Nat where
  source := srcOwn
  enacted := 20260521
  scope s := s.act = .decision
  deontic := .duty fun s c => c = s.adopted

/-- Whether the act is one of the 'Kantonalni propisi' of čl. 34 st. 1. -/
def regulation : OpenTerm Situation where
  term := "Kantonalni propisi"
  source := srcConstitution
  decidedBy := "the body or court that has to say whether the act was in force before its publication"
  why := "the Constitution does not define 'propis', and čl. 38 and 39 name 'zakon, drugi propis ili akt' side by side"

/-- Čl. 34 st. 1: 'Kantonalni propisi stupaju na snagu kao što je u njima utvrđeno, ali ne prije nego što budu objavljeni
u službenim novinama Kantona.' Condition: the act is a regulation of the canton. Duty: no day before the publication
counts as a day in force, and an act not published is not in force at all.

'Kantonalni propisi' is not limited to laws or to acts of the Assembly: the Constitution writes 'zakon' where it means laws
(čl. 41 'zakon i ostale propise'), and čl. 56 st. 1 d gives each minister 'donošenje propisa'. Whether the decision is a 'propis'
is the open term `regulation`. For it: the decision says who decides the appeals against first-instance decisions of
the canton's bodies, for every such appeal (čl. 1), sets terms, qualifications and fees (čl. 2, 8) and ends earlier decisions (čl. 10); the
members are appointed by a separate 'rješenje' (čl. 4). The canton's Uredba on working bodies says that their composition and
competence 'propisuje se … odlukom o osnivanju radnog tijela' (4/26, čl. 4 st. 1). Against it: čl. 38 and 39 of the
Constitution know acts that are no 'propis', and čl. 1 calls the commission a 'stručni organ Vlade'. See
`no_collision_if_no_regulation`.

It has no exception, in čl. 34 or elsewhere in the Constitution. St. 2 ('mogu se objavljivati u "Službenim novinama
Federacije"') allows a further publication; it does not say that this one replaces the canton's gazette. -/
def afterPublication : Norm Situation Nat where
  source := srcConstitution
  enacted := 19960328
  scope s := regulation.Holds s
  deontic := .duty fun s c => ∃ p, s.published = some p ∧ p ≤ c

/-- The decision itself: adopted by the Government on 21 May 2026 (day 141), published in 7/26 on 9 June 2026 (day 160). -/
def witness : Situation where
  act := .decision
  issuer := .government
  adopted := 141
  published := some 160

/-- The days between adoption and publication, as the claim counts them. -/
theorem days_before_publication : witness.published = some (witness.adopted + 19) := rfl

theorem collide (h : regulation.Holds witness) : Collide ownEntry afterPublication witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl h, ?_⟩
  rintro c ⟨hc, p, hp, hle⟩
  simp only [witness, Option.some.injEq] at hc hp
  omega

/-- The Government's decision was adopted on 21 May 2026 and published on 9 June 2026. Its čl. 11 has it in force from 21 May; čl. 34
st. 1 of the Constitution from 9 June at the earliest. Both govern it: it is the decision of čl. 11 and, by the hypothesis, a
regulation of the canton. No day is both 21 May and not before 9 June. A bylaw against the constitution of its own canton, with no clause by
which either gives way: no rule reconciles them. -/
theorem conflict (h : Determined [regulation] witness) : GenuineConflict ownEntry afterPublication :=
  ⟨witness, collide (h regulation (by simp)), unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply: the act is in force from its publication at the earliest. -/
theorem constitution_prevails (h : regulation.Holds witness) : Prevails afterPublication ownEntry witness :=
  (superior_beats_posterior (a := afterPublication) (b := ownEntry) rfl (by decide) (fun h => h)
    (fun h => h) (collide h).2.1 (collide h).1).2

/-! ## Controls -/

/-- Published on the day it is adopted, the act honours both articles: the clause collides only through the later
publication. -/
theorem no_collision_if_published_at_once (s : Situation) (h : s.published = some s.adopted) :
    ¬ Collide ownEntry afterPublication s :=
  fun hc => hc.2.2 s.adopted ⟨rfl, s.adopted, h, Nat.le_refl _⟩

/-- If the act is no 'propis', čl. 34 st. 1 would not govern it. -/
theorem no_collision_if_no_regulation (s : Situation) (h : ¬ regulation.Holds s) :
    ¬ Collide ownEntry afterPublication s :=
  fun hc => h hc.2.1.1

/-- The reading not taken: čl. 34 stands in the section on the Assembly, so only the Assembly's regulations. -/
def afterPublicationAssemblyOnly : Norm Situation Nat :=
  { afterPublication with scope := fun s => regulation.Holds s ∧ s.issuer = .assembly }

/-- On that reading nothing collides, as the Assembly did not adopt this act. -/
theorem no_collision_if_assembly_only (s : Situation) (h : s.issuer = .government) :
    ¬ Collide ownEntry afterPublicationAssemblyOnly s := by
  intro hc
  have h' : s.issuer = .assembly := hc.2.1.1.2
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih2994CrossCheck
