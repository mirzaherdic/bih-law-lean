import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0385, cross-check (MH-511)

Second formalization, written without reading `BihLaw.Findings.Bih0385` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-visokom-obrazovanju/` (67/20 with 107/24 applied by hand, as the corpus records) and
`corpus/rs/pravilnik-o-uslovima-za-izbor-u-naucno-nastavna-umjetnicko-nastavna-nastavna-i-saradnicka-zvanja/`
(69/23 with 53/24; 53/24 does not touch čl. 5).

**The law.** Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24):

* čl. 80 st. 3: "Prilikom izbora u zvanje uzimaju se u obzir samo rezultati ostvareni u posljednjih pet,
  odnosno šest godina u zavisnosti od trajanja posljednjeg izbornog perioda." No exception is written, also
  none for a first election.
* čl. 81 st. 1 tač. 1: the minimum conditions for "docenta" (a doctorate, "najmanje tri naučna rada iz
  naučne oblasti za koju se bira, objavljena u naučnim časopisima, zbornicima i drugim naučnim
  publikacijama sa recenzijom, …", teaching ability): the papers are results the election weighs.
* čl. 89 tač. 4: "viši asistent – na period od pet godina, sa mogućnošću jednog ponovnog izbora": a senior
  assistant's last election period is five years, so his window is five years.
* čl. 138 st. 2: persons who, before the rulebook of čl. 87 entered into force, served more than half
  their election period "imaju pravo na izbor po uslovima koji su važili do stupanja na snagu ovog zakona"
  (an exception to both norms below; the witness is not such a person). čl. 138 st. 3 (the law's minimum
  conditions apply from the rulebook's entry into force) does not affect a witness election after 69/23.

**The rulebook.** Правилник о условима за избор у научно-наставна, умјетничко-наставна, наставна и
сарадничка звања (Službeni glasnik Republike Srpske 69/23, 53/24), the minister's bylaw under čl. 87 st. 1:

* čl. 5 st. 1: "Приликом избора у звање узимају се у обзир само резултати остварени у посљедњих пет,
  односно шест година, у зависности од трајања посљедњег изборног периода."
* čl. 5 st. 2: "Уколико се ради о првом избору кандидата у звање доцента, узеће се у обзир сви остварени
  резултати кандидата."

**The collision.** A senior assistant (last period five years, čl. 89 tač. 4) stands for his first election
as docent; one of his scientific papers was published seven years before the election. The rulebook
requires all his results to be taken into account (čl. 5 st. 2: "узеће се у обзир"), that paper included;
the law requires that only results of the last five years be taken into account (čl. 80 st. 3: "uzimaju se
u obzir samo"). No way of evaluating honours both. Within the rulebook st. 2 is the special rule against
st. 1, but against the law (a different rank, no yielding clause) the conflict is genuine
(`unsettled_of_rank_ne`); the law is the norm to apply (`law_prevails`).

**Reading.** Both "uzimaju se u obzir samo" and "узеће се у обзир" are read as duties of the election body
(the commission and the deciding body). The witness's last election period is the five years of his
current senior-assistant period; a candidate without any earlier election has no window under čl. 80 st. 3
and is outside the law's norm here (`window` needs a five- or six-year period).
-/

namespace BihLaw.Findings.Bih0385CrossCheck

open BihLaw

/-- An election to an academic title at a university. -/
structure Situation where
  /-- the candidate's first election to "docent" (rulebook čl. 5 st. 2) -/
  firstDocentElection : Bool
  /-- the duration in years of the candidate's last election period, 0 if none (law čl. 80 st. 3;
  čl. 89 tač. 4: five for a senior assistant) -/
  lastPeriodYears : Nat
  /-- how many years before the election the candidate's earliest result (a scientific paper) was
  achieved -/
  resultYearsAgo : Nat
  /-- the candidate has the right to election under the earlier conditions (law čl. 138 st. 2) -/
  earlierConditionsRight : Bool
  deriving Repr, DecidableEq

/-- What the election body does: whether it takes into account the results achieved before the window
of the last election period. -/
structure Conduct where
  countsResultsBeforeWindow : Bool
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

/-- Law čl. 80 st. 3: "uzimaju se u obzir samo rezultati ostvareni u posljednjih pet, odnosno šest godina
u zavisnosti od trajanja posljednjeg izbornog perioda". A result older than the last period may not be
taken into account. -/
def window : Norm Situation Conduct :=
  { source := zvo "čl. 80 st. 3",
    scope := fun s => s.lastPeriodYears = 5 ∨ s.lastPeriodYears = 6,
    exceptions := [earlierConditions],
    deontic := .duty fun s c =>
      c.countsResultsBeforeWindow = true → s.resultYearsAgo ≤ s.lastPeriodYears }

/-- Rulebook čl. 5 st. 2: "Уколико се ради о првом избору кандидата у звање доцента, узеће се у обзир
сви остварени резултати кандидата." Every result, whenever achieved, is taken into account. -/
def allResults : Norm Situation Conduct :=
  { source := pravilnik "čl. 5 st. 2",
    scope := fun s => s.firstDocentElection = true,
    exceptions := [earlierConditions],
    deontic := .duty fun s c =>
      s.lastPeriodYears < s.resultYearsAgo → c.countsResultsBeforeWindow = true }

/-- The witness: a senior assistant (five-year period, čl. 89 tač. 4) at his first election as docent, with
a paper published seven years before; not a čl. 138 st. 2 case. -/
def witness : Situation :=
  { firstDocentElection := true, lastPeriodYears := 5, resultYearsAgo := 7,
    earlierConditionsRight := false }

theorem noException (n : Norm Situation Conduct) (hn : n.exceptions = [earlierConditions]) :
    ∀ e ∈ n.exceptions, ¬ e.holds witness := by
  intro e he
  rw [hn, List.mem_singleton] at he
  subst he
  simp [earlierConditions, witness]

theorem witness_window : window.applies witness :=
  ⟨Or.inl rfl, noException window rfl⟩

theorem witness_all : allResults.applies witness :=
  ⟨rfl, noException allResults rfl⟩

theorem collide : Collide allResults window witness := by
  refine ⟨witness_all, witness_window, ?_⟩
  intro c ⟨h1, h2⟩
  have hc : c.countsResultsBeforeWindow = true := h1 (by decide)
  have := h2 hc
  simp [witness] at this

theorem unsettled : ¬ Settled allResults window ∧ ¬ Settled window allResults :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The senior assistant at his first docent election: the rulebook requires his seven-year-old paper to
be taken into account, the law forbids taking into account results older than his five-year period. -/
theorem conflict : GenuineConflict allResults window :=
  ⟨witness, collide, unsettled⟩

/-- *Lex superior*: the law is the norm to apply in the witness. -/
theorem law_prevails : Prevails window allResults witness := by
  refine ⟨witness_window, witness_all, ⟨.superior, Or.inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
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

end BihLaw.Findings.Bih0385CrossCheck
