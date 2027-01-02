import BihLaw.Defeasible

/-!
# BIH-2725: additional training of foster carers once a year (FBiH training programme for 2026, point 16.2) against twice or more (Zakon o hraniteljstvu čl. 48 st. 4)

Formalized in MH-3080.

* Programme, point 16.2 (`čl. 16 st. 2`): 'U skladu sa stavom (4) člana 48. Zakona o hraniteljstvu, Dodatne se edukacije realizuju jednom ili više puta godišnje
  u skladu s iskazanim potrebama i formiranim edukativnim grupama.' Point 3: the Federal Ministry carries the programme out. Point 28.1: it applies
  from its publication on the website (25. 2. 2026) to 28. 2. 2027.
* Law, čl. 48 st. 4: 'Dodatne edukacije hranitelja obavljat će se dva ili više puta godišnje u skladu sa potrebama.' St. 5: 'Federalno ministarstvo organizira
  i provodi obavezno osposobljavanje i propisane edukacije hranitelja.'

Modelling choices.
* Both speak to the Ministry and count trainings in a year. The programme counts them by the groups formed (point 18: 'Broj edukacija tokom jedne
  kalendarske godine zavisi od broja formiranih edukatorskih grupa'), so with one group in the Federation there is one training in the year.
* 'U skladu s(a) potrebama' is in both texts. It is read as what decides between the least number and more: the number held is at least the number
  needed. On the other reading the need replaces the number, and 'dva' says nothing (`no_collision_if_need_decides`).
* The programme is a permission to stop at one. Holding two meets both texts (`two_meets_both`); the collision is in what the programme lets the
  Ministry leave out.
-/

namespace BihLaw.Findings.Bih2725

/-- A calendar year of the Federal Ministry's training of carers. -/
structure TrainingYear where
  year : Nat
  /-- Additional trainings needed in the year (the needs reported and the groups formed). -/
  needed : Nat
  deriving Repr

/-- How many additional trainings the Ministry holds in the year, in the whole Federation. -/
structure Held where
  trainings : Nat
  deriving Repr

def programmeSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Program osnovnih i dodatnih edukacija hranitelja u Federaciji Bosne i Hercegovine za 2026. godinu",
    gazette := "not in the gazette: website of the Federal Ministry of Labour and Social Policy, broj 05-31/11-671/26 of 20. 2. 2026",
    article := "čl. 16 st. 2" }

def lawSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 19/17", article := "čl. 48 st. 4" }

/-- Point 16.2 (quoted above). Condition: the year of the programme, 2026. Allowed: 'jednom ili više puta godišnje', as many as are needed. -/
def onceOrMore : Norm TrainingYear Held :=
  { source := programmeSource
    enacted := 20260225
    scope := fun y => y.year = 2026
    deontic := .permission fun y h => 1 ≤ h.trainings ∧ y.needed ≤ h.trainings }

/-- Čl. 48 st. 4 (quoted above). Condition: a year after the law entered into force (čl. 61: čl. 48 applied at once, from 23. 3. 2017; the first
whole year is 2018). Compliant: 'dva ili više puta godišnje', as many as are needed. -/
def twiceOrMore : Norm TrainingYear Held :=
  { source := lawSource
    enacted := 20170323
    scope := fun y => 2018 ≤ y.year
    deontic := .duty fun y h => 2 ≤ h.trainings ∧ y.needed ≤ h.trainings }

/-- A bylaw against its law: no clause orders them, so the collision is not settled. -/
theorem unsettled : ¬ Settled onceOrMore twiceOrMore ∧ ¬ Settled twiceOrMore onceOrMore :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- In 2026 one group for additional training is formed in the Federation, and the Ministry holds one training and no other. Point 16.2 is met:
'jednom … godišnje', in line with the needs and the groups formed. Čl. 48 st. 4 asks for at least two. -/
theorem conflict : GenuineConflict onceOrMore twiceOrMore :=
  ⟨⟨2026, 1⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (show 2018 ≤ 2026 by decide),
    ⟨1⟩, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩, unsettled⟩

/-- The law names the norm to apply. -/
theorem law_prevails (y : TrainingYear) (h : y.year = 2026) : Prevails twiceOrMore onceOrMore y :=
  (superior_beats_posterior (a := twiceOrMore) (b := onceOrMore) rfl (show Rank.law.Above Rank.bylaw by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl (show 2018 ≤ y.year by omega)) (Norm.applies_of_no_exceptions rfl h)).2

/-- Control: two trainings (or as many as are needed, if more) are allowed by the programme and meet the law. -/
theorem two_meets_both (y : TrainingYear) :
    ∃ h : Held, (1 ≤ h.trainings ∧ y.needed ≤ h.trainings) ∧ (2 ≤ h.trainings ∧ y.needed ≤ h.trainings) :=
  ⟨⟨y.needed + 2⟩, ⟨by simp, by simp⟩, ⟨by simp, by simp⟩⟩

/-- Control: a year in which two or more trainings are needed leaves no room for the collision. -/
theorem no_collision_if_two_needed (y : TrainingYear) (h : 2 ≤ y.needed) : ¬ GenuineConflictAt onceOrMore twiceOrMore y := by
  intro ⟨⟨_, _, c, hp, hn⟩, _⟩
  have h2 : y.needed ≤ c.trainings := hp.2
  exact hn ⟨Nat.le_trans h h2, h2⟩

/-- The reading not taken: the need decides the number, also below two. -/
def asNeeded : Norm TrainingYear Held :=
  { twiceOrMore with deontic := .duty fun y h => y.needed ≤ h.trainings }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_need_decides : ¬ GenuineConflict onceOrMore asNeeded :=
  fun ⟨_, ⟨_, _, _, hp, hn⟩, _⟩ => hn hp.2

end BihLaw.Findings.Bih2725
