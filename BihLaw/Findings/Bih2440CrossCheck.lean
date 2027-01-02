import BihLaw.Defeasible

/-!
# BIH-2440, cross-check (MH-2273)

Second formalization, written without reading `BihLaw.Findings.Bih2440` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2273 and the texts in `corpus/`.

**The texts.**
* Rulebook (14/14, 11/24) čl. 4: "Za vršenje poslova i zadataka policije iz nadležnosti Uprave policije … na svim radnim mjestima
  sistematiziranim Pravilnikom o unutrašnjoj organizaciji na kojima je, kao poseban uslov za obavljanje poslova, propisano da ih obavljaju
  policijski službenici utvrđuje se trajni dodatak na plaću za posebne uslove rada." Čl. 5 st. 1: "Dodatak za posebne uslove rada iznosi
  30% osnovne plaće policijskog službenika određene za to radno mjesto."
* Law (27/24) čl. 87 st. 1: "Zavisno od rizika, odgovornosti, složenosti ili posebnih radnih uvjeta na određenim radnim mjestima, ministar
  na prijedlog direktora Uprave policije odlučuje o trajnom određenom dodatku za posebne uvjete rada na takvim radnim mjestima." St. 3:
  "Dodatak za posebne uvjete rada iznosi 35% od osnovne plaće." St. 4: an officer of the Jedinica policije za specijalističku podršku "ima
  pravo na poseban dodatak na plaću u iznosu 50% od osnovne plaće." St. 5: a further supplement of 10% "Uz dodatak iz stava (3)".

**Reading.**
* One supplement: the rulebook was made under čl. 87 st. 1 and 133 st. 1 of the law, uses its name for the supplement and itself cites
  čl. 87. The further 10% (law st. 5, rulebook čl. 6) is paid beside it and is no part of the amount here.
* 'Iznosi 35%' fixes the figure; it is neither a minimum nor a maximum. `no_collision_if_maximum` is the control.
* The minister decides which posts carry the supplement (st. 1), not how much it is (st. 3). That a decision covers the post is a
  condition of the law's norm; the rulebook is such a decision for the posts of its čl. 4.
* One basic salary: čl. 86 tač. a of the law defines it (the base times the coefficient of the rank). The rulebook's 'određene za to
  radno mjesto' names the same salary and defines no other.
* Whether the 50% of st. 4 stands in place of the 35% is not said; it is written as an exception, so the result does not rest on that unit.

**Time.** 8/24, which wrote the 35%, is in force since 16. 3. 2024, the day 11/24 changed čl. 6 of the rulebook and left čl. 5 alone. Law
čl. 137 st. 1 ends older regulations on the day the law of 2006 entered into force; the rulebook is of 2014.

**Priority.** A bylaw against its law: no reconciling rule reaches across the ranks. Čl. 97 st. 2 of the law (the most favourable
right) speaks of rights regulated by 'ovim Zakonom, kolektivnim ugovorom ili Zakonom o radu', not of a rulebook; the agreement
(13/24) čl. 30 st. 3 has the same 35% and so leaves the result as it is. Čl. 3 st. 3 of the agreement gives
the employee the most favourable right among the labour law, 'drugim propisima' and the agreement: a clause of a lower act, which does not
settle a bylaw against the law, and which points to the 35% too. Neither text gives way to the other.
-/

namespace BihLaw.Findings.Bih2440CrossCheck

open BihLaw

/-- One month's supplement for special working conditions of one person. -/
structure Situation where
  /-- a police officer employed in the Uprava policije of the canton (law čl. 2 st. 1, 2) -/
  officer : Bool
  /-- the post is in the rulebook on internal organisation, for police work, and is reserved there for police officers (rulebook čl. 4) -/
  policePost : Bool
  /-- a decision of the minister gives the post the permanent supplement (law čl. 87 st. 1) -/
  ministerDecided : Bool
  /-- assigned to the Jedinica policije za specijalističku podršku (law čl. 87 st. 4) -/
  supportUnit : Bool
  /-- the day the pay is for, as YYYYMMDD -/
  day : Nat
  /-- the officer's basic salary in fening (law čl. 86 tač. a) -/
  basicSalary : Nat
  deriving DecidableEq, Repr

def rulebookSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw
    act := "Pravilnik o radnim mjestima za koja se dodijeljuje trajni dodatak na plaću za posebne uslove rada i visini dodatka izraženog procentualno"
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/14, 11/24"
    article := article }

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o policijskim službenicima Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst"
    article := article }

/-- Rulebook čl. 5 st. 1 on the posts of čl. 4: the supplement is 30% of the basic salary. Conduct: the supplement paid, in fening.
In force since 6. 8. 2014 (čl. 8: the day after its adoption on 5. 8. 2014). -/
def rulebook : Norm Situation Nat where
  source := rulebookSource "čl. 5 st. 1"
  enacted := 20140806
  scope s := s.officer = true ∧ s.policePost = true ∧ 20140806 ≤ s.day
  deontic := .duty fun s c => 100 * c = 30 * s.basicSalary

/-- Law čl. 87 st. 3 on the posts of st. 1: the supplement is 35% of the basic salary. Exception: the unit of st. 4. -/
def law : Norm Situation Nat where
  source := lawSource "čl. 87 st. 3"
  enacted := 20240316
  scope s := s.officer = true ∧ s.ministerDecided = true ∧ 20240316 ≤ s.day
  exceptions := [⟨lawSource "čl. 87 st. 4", fun s => s.supportUnit = true⟩]
  deontic := .duty fun s c => 100 * c = 35 * s.basicSalary

/-- Every officer with a basic salary whom both provisions govern is in the conflict. -/
theorem conflict_at (s : Situation) (hr : rulebook.scope s) (hl : law.applies s) (hb : 0 < s.basicSalary) :
    GenuineConflictAt rulebook law s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hr, hl, ?_⟩, unsettled_of_rank_ne (by decide) id id⟩
  intro c h
  have h₁ : 100 * c = 30 * s.basicSalary := h.1
  have h₂ : 100 * c = 35 * s.basicSalary := h.2
  omega

/-- An officer on a police post of an ordinary police station, in January 2026, with a basic salary of 1,000 KM: the rulebook, which is
the minister's decision for the post, gives 300 KM, the law 350 KM. -/
def witness : Situation := ⟨true, true, true, false, 20260131, 100000⟩

theorem conflict : GenuineConflict rulebook law := by
  refine ⟨witness, conflict_at _ ⟨rfl, rfl, by decide⟩ ⟨⟨rfl, rfl, by decide⟩, ?_⟩ (by decide)⟩
  intro e he
  simp only [law, List.mem_singleton] at he
  subst he
  show ¬ (false = true)
  decide

/-- The law is the norm to apply there (*lex superior*). -/
theorem law_prevails : PrevailsBy .superior law rulebook :=
  ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-- Control: had the law only set a maximum ('do 35%'), the rulebook's 30% would keep it. -/
theorem no_collision_if_maximum (s : Situation) :
    ¬ Collide rulebook { law with deontic := .duty fun s c => 100 * c ≤ 35 * s.basicSalary } s ∨
      s.basicSalary % 10 ≠ 0 := by
  by_cases h : s.basicSalary % 10 = 0
  · left
    intro hc
    have hd : ∀ c, ¬ (100 * c = 30 * s.basicSalary ∧ 100 * c ≤ 35 * s.basicSalary) := hc.2.2
    exact hd (30 * s.basicSalary / 100) (by omega)
  · exact Or.inr h

end BihLaw.Findings.Bih2440CrossCheck
