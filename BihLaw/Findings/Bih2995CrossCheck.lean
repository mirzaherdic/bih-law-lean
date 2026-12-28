import BihLaw.Defeasible

/-!
# BIH-2995, cross-check (MH-2740)

The ministry's rulebook on assessing teachers puts itself into force on the day it is adopted (čl. 41); the Constitution
of the canton lets no regulation into force before its publication (čl. 34 st. 1).

Written from the two articles and the claim, before the first formalization was opened.

* *Situation*: an act of the canton: which act it is, who adopted it, whether it lays down general rules, the day it was
  adopted and the day the canton's gazette published it, if it did.
* *Conduct*: the day from which the act is treated as in force.
* Days are numbered from 1 January of the year of the act (2021).
-/

namespace BihLaw.Findings.Bih2995CrossCheck

/-- The acts told apart: the one of the finding, and any other act of the canton. -/
inductive Act where
  | rulebook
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
  /-- The act lays down general rules, for cases not named in advance ('propis'), and does not only decide one case. -/
  generalRules : Bool
  /-- The day the act was adopted ('dan donošenja'). -/
  adopted : Nat
  /-- The day the canton's official gazette published it; `none` while it has not. -/
  published : Option Nat

/-- Čl. 41 of the rulebook. -/
def srcOwn : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .bylaw
  act := "Pravilnik o ocjenjivanju, napredovanju i stjecanju statusa učitelja, nastavnika, profesora i stručnih saradnika u osnovnim i srednjim školama u Srednjobosanskom kantonu"
  gazette := "Službene novine Srednjobosanskog kantona 7/21, 4/22, 6/23, 2/25"
  article := "čl. 41"

/-- Constitution of the canton čl. 34 st. 1. -/
def srcConstitution : Source where
  jurisdiction := .canton "Srednjobosanski"
  rank := .constitution
  act := "Ustav Srednjobosanskog kantona"
  gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04"
  article := "čl. 34 st. 1"

/-- Čl. 41: 'Ovaj pravilnik stupa na snagu danom donošenja i objavit će se u „Službenim novinama Srednjobosanskog
kantona“.' Condition: it is this act. Duty: it is in
force from the day of its adoption, that day and no other. The words on publication set no condition for the entry into force.
The article is of 7/21; no later amendment (4/22, 6/23, 2/25) changed it, and each has its own entry into force. -/
def ownEntry : Norm Situation Nat where
  source := srcOwn
  enacted := 20210610
  scope s := s.act = .rulebook
  deontic := .duty fun s c => c = s.adopted

/-- Čl. 34 st. 1: 'Kantonalni propisi stupaju na snagu kao što je u njima utvrđeno, ali ne prije nego što budu objavljeni
u službenim novinama Kantona.' Condition: the act is a regulation of the canton. Duty: no day before the publication
counts as a day in force, and an act not published is not in force at all.

'Kantonalni propisi' is not limited to laws or to acts of the Assembly: the Constitution writes 'zakon' where it means laws
(čl. 41 'zakon i ostale propise'), and čl. 56 st. 1 d gives each minister 'donošenje propisa'. A rulebook is a
'propis' by the law's own words: 'podzakonske propise: pravilnik kao provedbeni propis' (FBiH Zakon o organizaciji organa uprave
35/05, čl. 66 st. 2, which covers cantonal bodies), and this one lays down rules for all teachers of the canton (čl. 1, 2).

It has no exception, in čl. 34 or elsewhere in the Constitution. St. 2 ('mogu se objavljivati u "Službenim novinama
Federacije"') allows a further publication; it does not say that this one replaces the canton's gazette. -/
def afterPublication : Norm Situation Nat where
  source := srcConstitution
  enacted := 19960328
  scope s := s.generalRules = true
  deontic := .duty fun s c => ∃ p, s.published = some p ∧ p ≤ c

/-- The rulebook itself: adopted by the ministry on 10 June 2021 (day 161), published in 7/21 on 29 July 2021 (day 210). -/
def witness : Situation where
  act := .rulebook
  issuer := .minister
  generalRules := true
  adopted := 161
  published := some 210

/-- The days between adoption and publication, as the claim counts them. -/
theorem days_before_publication : witness.published = some (witness.adopted + 49) := rfl

theorem collide : Collide ownEntry afterPublication witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  rintro c ⟨hc, p, hp, hle⟩
  simp only [witness, Option.some.injEq] at hc hp
  omega

/-- The rulebook was adopted on 10 June 2021 and published on 29 July 2021. Its čl. 41 has it in force from 10 June; čl. 34 st. 1 of
the Constitution from 29 July at the earliest. Both govern it: it is the rulebook of čl. 41, and it lays down general rules of the
canton. No day is both 10 June and not before 29 July. A bylaw against the constitution of its own canton, with no clause by which
either gives way: no rule reconciles them. -/
theorem conflict : GenuineConflict ownEntry afterPublication :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply: the act is in force from its publication at the earliest. -/
theorem constitution_prevails : Prevails afterPublication ownEntry witness :=
  (superior_beats_posterior (a := afterPublication) (b := ownEntry) rfl (by decide) (fun h => h)
    (fun h => h) collide.2.1 collide.1).2

/-! ## Controls -/

/-- Published on the day it is adopted, the act honours both articles: the clause collides only through the later
publication. -/
theorem no_collision_if_published_at_once (s : Situation) (h : s.published = some s.adopted) :
    ¬ Collide ownEntry afterPublication s :=
  fun hc => hc.2.2 s.adopted ⟨rfl, s.adopted, h, Nat.le_refl _⟩

/-- Were the act no 'propis' (no general rules), čl. 34 st. 1 would not govern it. -/
theorem no_collision_if_no_regulation (s : Situation) (h : s.generalRules = false) :
    ¬ Collide ownEntry afterPublication s := by
  intro hc
  have h' : s.generalRules = true := hc.2.1.1
  rw [h] at h'
  cases h'

/-- The reading not taken: čl. 34 stands in the section on the Assembly, so only the Assembly's regulations. -/
def afterPublicationAssemblyOnly : Norm Situation Nat :=
  { afterPublication with scope := fun s => s.generalRules = true ∧ s.issuer = .assembly }

/-- On that reading nothing collides, as the Assembly did not adopt this act. -/
theorem no_collision_if_assembly_only (s : Situation) (h : s.issuer = .minister) :
    ¬ Collide ownEntry afterPublicationAssemblyOnly s := by
  intro hc
  have h' : s.issuer = .assembly := hc.2.1.1.2
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih2995CrossCheck
