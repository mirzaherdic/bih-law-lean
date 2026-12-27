import BihLaw.Defeasible

/-!
# BIH-2510, cross-check (MH-2416): a cantonal law in force before it is published, against the FBiH Constitution

Second, independent formalization, written from the claim and the articles in `corpus/` only.

Days are counted from any fixed day before both events; only their order matters. The conduct is the first day on which the act is
treated as in force. The law was adopted on 14 February 2024 (Assembly session, Broj: 01-02-2.2/24) and published in the canton's
gazette 2/24 of 27 February 2024, thirteen days later.

The FBiH Constitution binds the canton: čl. V.7 speaks of the cantonal legislature and of cantonal laws directly.
-/

namespace BihLaw.Findings.Bih2510CrossCheck

/-- The kind of cantonal act. -/
inductive Act where
  /-- the Zakon o izvršavanju Proračuna Hercegbosanske županije za 2024. godinu -/
  | budgetExecution2024
  | otherLaw
  /-- a cantonal regulation that is not a law -/
  | bylaw
  deriving Repr, DecidableEq

structure Situation where
  act : Act
  /-- The day the act was adopted ('dan donošenja'). -/
  adopted : Nat
  /-- The day the act was published in the canton's official gazette. -/
  published : Nat
  /-- The day the act's own text sets for its entry into force. -/
  setByText : Nat
  deriving Repr

/-- Čl. 45: 'Ovaj Zakon stupa na snagu danom donošenja a objavit će se u „Narodnim novinama Hercegbosanske županije, i primjenjivat će se
za fiskalnu 2024. godinu.' One condition: the act is this law. Its publication is ordered too, but entry into force does not wait for it.
Čl. 44 (this law before contrary laws and regulations 'o načinu izvršavanja proračuna') speaks of 'drugi zakoni i propisi', not of a
constitution, so it is no `overrides`. The article was numbered čl. 44 before 8/24. -/
def onAdoption : Norm Situation Nat where
  source :=
    { jurisdiction := .canton "10", rank := .law
      act := "Zakon o izvršavanju Proračuna Hercegbosanske županije za 2024. godinu"
      gazette := "Narodne novine Hercegbosanske županije 2/24, 8/24, 1/25"
      article := "čl. 45" }
  enacted := 20240214
  scope := fun s => s.act = .budgetExecution2024 ∧ s.setByText = s.adopted
  deontic := .duty fun s day => day = s.adopted

def constitution : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08 (Amendments I–CIX; the later 32/07, 79/22, 80/22 and 31/23 do not change the provision cited)"
    article := "čl. V.7 st. 7" }

/-- Čl. V.7 st. 7: 'Kantonalni zakoni stupaju na snagu kao što je u njima utvrđeno, ali ne prije nego što budu objavljeni.' It governs
every cantonal law, not lower regulations. Two bounds: the day the law sets, and the day of publication. No exception is written, also
not for the budget. -/
def notBeforePublication : Norm Situation Nat where
  source := constitution
  scope := fun s => s.act ≠ .bylaw
  deontic := .duty fun s day => s.setByText ≤ day ∧ s.published ≤ day

/-- Adopted on 14 February, published on 27 February 2024 (days of that month). -/
def witness : Situation :=
  { act := .budgetExecution2024, adopted := 14, published := 27, setByText := 14 }

/-- The two collide for the law whenever it is published after the day of its adoption. -/
theorem collide_if_published_later (s : Situation) (hAct : s.act = .budgetExecution2024)
    (hSet : s.setByText = s.adopted) (hLate : s.adopted < s.published) :
    Collide onAdoption notBeforePublication s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hAct, hSet⟩, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · show s.act ≠ .bylaw
    rw [hAct]; decide
  · intro day h
    have h1 : day = s.adopted := h.1
    have h2 : s.published ≤ day := h.2.2
    omega

/-- Witness: the law itself, adopted on 14 February and published on 27 February 2024. Čl. 45 has it in force from the 14th; the
constitution from the 27th at the earliest. The law stands below the constitution, which does not settle the pair but makes čl. 45
unlawful for those thirteen days. No clause of either text gives way to the other. -/
theorem conflict : GenuineConflict onAdoption notBeforePublication :=
  ⟨witness, collide_if_published_later witness rfl rfl (by decide), unsettled_of_order_ne (by decide) id id⟩

/-- Control: an act published on the day of its adoption meets both. -/
theorem no_collision_if_same_day (s : Situation) (hSet : s.setByText = s.adopted) (h : s.published = s.adopted) :
    ¬ Collide onAdoption notBeforePublication s := by
  intro hc
  refine hc.2.2 s.adopted ⟨rfl, ?_, ?_⟩
  · show s.setByText ≤ s.adopted
    omega
  · show s.published ≤ s.adopted
    omega

end BihLaw.Findings.Bih2510CrossCheck
