import BihLaw.Defeasible

/-!
# BIH-3270, cross-check (MH-2416): a cantonal law in force before it is published, against the Constitution of the canton

Second, independent formalization, written from the claim and the articles in `corpus/` only.

Days are counted from any fixed day before both events; only their order matters. The conduct is the first day on which the act is
treated as in force. The law was adopted on 14 February 2024 (Assembly session, Broj: 01-02-2.2/24) and published in the canton's
gazette 2/24 of 27 February 2024, thirteen days later.

'Propisi Županije' takes in the laws: čl. 29 closes the section on the legislative power of the canton, and čl. 26 e) has the Assembly
adopt 'zakone i ostale propise', so a law is one of the 'propisi'. The constitution's own entry into force on adoption (čl. 77 st. 2)
is a rule for the constitution only.
-/

namespace BihLaw.Findings.Bih3270CrossCheck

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
  { jurisdiction := .canton "10", rank := .constitution
    act := "Ustav Hercegbosanske županije"
    gazette := "Narodne novine Hercegbosanske županije 3/96 (pročišćen tekst; first published in 1/96), 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98 (presuda Ustavnog suda FBiH U-11/97)"
    article := "čl. 29" }

/-- Čl. 29: 'Propisi Županije stupaju na snagu kao što je u njima određeno, ali ne prije nego što budu objavljeni u službenom glasilu
Županije.' It governs every regulation of the canton, laws included (see the head of the module). No exception is written. -/
def notBeforePublication : Norm Situation Nat where
  source := constitution
  scope := fun s => s.act = .budgetExecution2024 ∨ s.act = .otherLaw ∨ s.act = .bylaw
  deontic := .duty fun s day => s.setByText ≤ day ∧ s.published ≤ day

/-- Adopted on 14 February, published on 27 February 2024 (days of that month). -/
def witness : Situation :=
  { act := .budgetExecution2024, adopted := 14, published := 27, setByText := 14 }

/-- The two collide for the law whenever it is published after the day of its adoption. -/
theorem collide_if_published_later (s : Situation) (hAct : s.act = .budgetExecution2024)
    (hSet : s.setByText = s.adopted) (hLate : s.adopted < s.published) :
    Collide onAdoption notBeforePublication s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hAct, hSet⟩, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
  · exact Or.inl hAct
  · intro day h
    have h1 : day = s.adopted := h.1
    have h2 : s.published ≤ day := h.2.2
    omega

/-- Witness: the law itself, adopted on 14 February and published on 27 February 2024. Čl. 45 has it in force from the 14th; the
constitution from the 27th at the earliest. The law stands below the constitution, which does not settle the pair but makes čl. 45
unlawful for those thirteen days. No clause of either text gives way to the other. -/
theorem conflict : GenuineConflict onAdoption notBeforePublication :=
  ⟨witness, collide_if_published_later witness rfl rfl (by decide), unsettled_of_rank_ne (by decide) id id⟩

/-- Control: an act published on the day of its adoption meets both. -/
theorem no_collision_if_same_day (s : Situation) (hSet : s.setByText = s.adopted) (h : s.published = s.adopted) :
    ¬ Collide onAdoption notBeforePublication s := by
  intro hc
  refine hc.2.2 s.adopted ⟨rfl, ?_, ?_⟩
  · show s.setByText ≤ s.adopted
    omega
  · show s.published ≤ s.adopted
    omega

end BihLaw.Findings.Bih3270CrossCheck
