import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0384, cross-check (MH-511)

Second formalization, written without reading `BihLaw.Findings.Bih0384` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-visokom-obrazovanju/` (67/20 with 107/24 applied by hand, as the corpus records) and
`corpus/rs/pravilnik-o-uslovima-za-izbor-u-naucno-nastavna-umjetnicko-nastavna-nastavna-i-saradnicka-zvanja/`
(69/23 with 53/24; 53/24 changes čl. 29, 30, 34 and 36 only).

**The law.** Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24):

* čl. 80 st. 1: "Izbor u zvanje nastavnika na visokoškolskoj ustanovi zasniva se na ostvarenim i mjerljivim
  rezultatima rada kandidata u nastavnom i naučnoistraživačkom, odnosno umjetničkom radu."
* čl. 80 st. 3: "Prilikom izbora u zvanje uzimaju se u obzir samo rezultati ostvareni u posljednjih pet,
  odnosno šest godina u zavisnosti od trajanja posljednjeg izbornog perioda." No exception is written.
* čl. 81 st. 1 tač. 3: the minimum conditions for "redovnog profesora" include "3. ima citiranost naučnih
  radova" (among the results of the candidate's scientific work that the election weighs).
* čl. 88 tač. 2: "vanredni profesor – na period od šest godina": the last election period of a candidate
  for full professor (who must have spent one period as associate professor, čl. 81 st. 1 tač. 3 podt. 1)
  is six years, so his window is six years.
* čl. 138 st. 2: persons elected who, before the rulebook of čl. 87 entered into force, served more than
  half their election period "imaju pravo na izbor po uslovima koji su važili do stupanja na snagu ovog
  zakona" (an exception to both norms below; the witness is not such a person). čl. 138 st. 3 dates the
  law's minimum conditions from the rulebook's entry into force; both govern the witness election (after
  69/23 entered into force).

**The rulebook.** Правилник о условима за избор у научно-наставна, умјетничко-наставна, наставна и
сарадничка звања (Službeni glasnik Republike Srpske 69/23, 53/24), the minister's bylaw under čl. 87 st. 1:

* čl. 5 st. 1: "Приликом избора у звање узимају се у обзир само резултати остварени у посљедњих пет,
  односно шест година, у зависности од трајања посљедњег изборног периода." (the law's window)
* čl. 9 tač. 3: a candidate for full professor "има цитираност научних радова".
* čl. 37 st. 1: "Под цитираношћу, у складу са чланом 9. став 1. тачка 3) овог правилника, подразумијева
  се цитираност од најмање пет хетероцитата."
* čl. 37 st. 4: "На цитираност се не примјењује члан 5. став 1. овог правилника."

**The collision.** An associate professor (last period six years) stands for election as full professor.
Of his heterocitations, some were published eight years before the election. The rulebook takes the
window off citations (čl. 37 st. 4), so the election body may count them toward the five heterocitations;
the law lets it take into account only results achieved in the last six years (čl. 80 st. 3). A bylaw
against its law, no yielding clause: genuine (`unsettled_of_rank_ne`); the law is the norm to apply
(`law_prevails`).

**Reading (what the conflict rests on).** Citations are read as "rezultati" of the candidate's work in the
sense of čl. 80 st. 3, achieved when the citing work is published: the law makes "citiranost" a condition of
election (čl. 81 st. 1 tač. 3 podt. 3), and the election rests on "ostvarenim i mjerljivim rezultatima rada"
(čl. 80 st. 1); the rulebook itself treats them as covered by the window, since it needs čl. 37 st. 4 to
exempt them. If citations were not results (only a measure of others' use of the results), the window
would not reach them and there would be no collision; that reading is not taken here.
-/

namespace BihLaw.Findings.Bih0384CrossCheck

open BihLaw

/-- An election to an academic title at a university. -/
structure Situation where
  /-- the election is to "redovni profesor" in a scientific field (rulebook čl. 9; law čl. 81 st. 1
  tač. 3) -/
  fullProfessorScientific : Bool
  /-- the duration in years of the candidate's last election period (law čl. 80 st. 3; čl. 88 tač. 2:
  six for an associate professor) -/
  lastPeriodYears : Nat
  /-- how many years before the election the earliest heterocitation the candidate relies on was
  published -/
  citationYearsAgo : Nat
  /-- the candidate has the right to election under the earlier conditions (law čl. 138 st. 2) -/
  earlierConditionsRight : Bool
  deriving Repr, DecidableEq

/-- What the election body does: whether it takes into account citations achieved before the window of
the last election period. -/
structure Conduct where
  countsCitationsBeforeWindow : Bool
  deriving Repr, DecidableEq

def zvo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о условима за избор у научно-наставна, умјетничко-наставна, наставна и сарадничка звања",
    gazette := "Službeni glasnik Republike Srpske 69/23, 53/24", article }

def earlierConditions : Exception Situation :=
  { source := zvo "čl. 138 st. 2", holds := fun s => s.earlierConditionsRight = true }

/-- Law čl. 80 st. 3: at any election "uzimaju se u obzir samo rezultati ostvareni u posljednjih pet,
odnosno šest godina u zavisnosti od trajanja posljednjeg izbornog perioda". The window is the last
period (five or six years); a citation published before it may not be taken into account. -/
def window : Norm Situation Conduct :=
  { source := zvo "čl. 80 st. 3",
    scope := fun s => s.lastPeriodYears = 5 ∨ s.lastPeriodYears = 6,
    exceptions := [earlierConditions],
    deontic := .duty fun s c =>
      c.countsCitationsBeforeWindow = true → s.citationYearsAgo ≤ s.lastPeriodYears }

/-- Rulebook čl. 37 st. 4 with čl. 9 tač. 3, čl. 37 st. 1 and čl. 5 st. 1: at an election to full
professor, "На цитираност се не примјењује члан 5. став 1.": citations count whenever achieved. -/
def citationsExempt : Norm Situation Conduct :=
  { source := pravilnik "čl. 37 st. 4",
    scope := fun s => s.fullProfessorScientific = true,
    exceptions := [earlierConditions],
    deontic := .permission fun _ c => c.countsCitationsBeforeWindow = true }

/-- The witness: an associate professor (six-year period, law čl. 88 tač. 2) stands for full professor;
some of his heterocitations were published eight years before; not a čl. 138 st. 2 case. -/
def witness : Situation :=
  { fullProfessorScientific := true, lastPeriodYears := 6, citationYearsAgo := 8,
    earlierConditionsRight := false }

theorem noException (n : Norm Situation Conduct) (hn : n.exceptions = [earlierConditions]) :
    ∀ e ∈ n.exceptions, ¬ e.holds witness := by
  intro e he
  rw [hn, List.mem_singleton] at he
  subst he
  simp [earlierConditions, witness]

theorem witness_window : window.applies witness :=
  ⟨Or.inr rfl, noException window rfl⟩

theorem witness_exempt : citationsExempt.applies witness :=
  ⟨rfl, noException citationsExempt rfl⟩

theorem collide : Collide citationsExempt window witness :=
  ⟨witness_exempt, witness_window,
    ⟨{ countsCitationsBeforeWindow := true }, rfl, fun h => by
      have := h rfl
      simp [witness] at this⟩⟩

theorem unsettled : ¬ Settled citationsExempt window ∧ ¬ Settled window citationsExempt :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The associate professor whose heterocitations of eight years ago the rulebook lets count, and the law
excludes as results older than his six-year period. -/
theorem conflict : GenuineConflict citationsExempt window :=
  ⟨witness, collide, unsettled⟩

/-- *Lex superior*: the law is the norm to apply in the witness. -/
theorem law_prevails : Prevails window citationsExempt witness := by
  refine ⟨witness_window, witness_exempt, ⟨.superior, Or.inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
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

end BihLaw.Findings.Bih0384CrossCheck
