import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0385: first election as docent: all of the candidate's results shall be taken into account (RS Pravilnik o uslovima za izbor u zvanja čl. 5 st. 2) vs only results achieved in the last five or six years, according to the last election period, taken into account at any election (Zakon o visokom obrazovanju čl. 80 st. 3), for a senior assistant whose last election period was five years (čl. 89 tač. 4)

Zakon o visokom obrazovanju (Republika Srpska; Službeni glasnik Republike Srpske 67/20, 107/24; 107/24 applied by hand in
`corpus/`, not an official consolidated text; 107/24 did not change čl. 80, 89 or 138, and changed čl. 81 only in the
papers sub-items and the deleted 'u nastavi') and the Minister's Правилник о условима за избор у научно-наставна,
умјетничко-наставна, наставна и сарадничка звања (Službeni glasnik Republike Srpske 69/23, 53/24; 53/24 did not change
čl. 5), adopted under čl. 87 st. 1 of the law, in force on 10. 8. 2023 (čl. 41). Formalized in MH-505.

Law čl. 80 st. 1: 'Izbor u zvanje nastavnika na visokoškolskoj ustanovi zasniva se na ostvarenim i mjerljivim
rezultatima rada kandidata …'. St. 3: 'Prilikom izbora u zvanje uzimaju se u obzir samo rezultati ostvareni u
posljednjih pet, odnosno šest godina u zavisnosti od trajanja posljednjeg izbornog perioda.' čl. 89 (the 'Period na koji
se vrši izbor akademskog osoblja u saradničkom zvanju'), tač. 4: 'viši asistent – na period od pet godina, sa
mogućnošću jednog ponovnog izbora'. čl. 81 st. 1 tač. 1 podt. 2: for a docent 'najmanje tri naučna rada … od kojih je
najmanje jedan objavljen u naučnom časopisu međunarodnog značaja ili naučnom skupu međunarodnog značaja'. čl. 138 st. 2:
persons who had served more than half of their election period when the rulebook entered into force keep the old
conditions.
Rulebook čl. 5 st. 1 repeats the law's window word for word; st. 2: 'Уколико се ради о првом избору кандидата у звање
доцента, узеће се у обзир сви остварени резултати кандидата.'

Modelling choices.
* Situation: an election to a title held by a university senate: whether it is the candidate's first election as
  docent, the duration of his last election period in years, how many whole years before the election a given result
  (a paper) was achieved, whether he is one of čl. 138 st. 2, whether the rulebook is in force. Conduct: whether the
  senate takes that result into account.
* Law čl. 80 st. 3 is a duty (a prohibition) at every election ('Prilikom izbora u zvanje', no restriction): a result
  achieved longer ago than the last election period, where that period is five or six years, is not taken into account.
  A senior assistant's five years are an election period (čl. 89 names them so), so the window is defined for him. For
  a candidate with no earlier election, or with an assistant's four years (čl. 89 tač. 2), the law's words define no
  window and nothing collides: such situations fall outside `window`.
* Rulebook čl. 5 st. 2 is a duty ('узеће се'): at a first election as docent every result is taken into account.
  Within the rulebook it is the special rule to st. 1; specialis does not reach across ranks.
* A result is achieved when published; the witness's paper was written and published before the window.
* Candidates under čl. 138 st. 2 are kept out of both norms alike.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0385

/-- An election to an academic title at a university in Republika Srpska, and one result of the candidate. -/
structure Election where
  /-- The candidate's first election to the title of docent. -/
  firstDocentElection : Bool
  /-- Duration of the candidate's last election period, in years (law čl. 88, 89). -/
  lastPeriodYears : Nat
  /-- How many whole years before the election the result was achieved (the paper published). -/
  resultAgeYears : Nat
  /-- The candidate keeps the old conditions under law čl. 138 st. 2. -/
  oldConditions : Bool
  /-- The election is held while the rulebook 69/23 is in force (from 10. 8. 2023). -/
  rulebookInForce : Bool
  deriving Repr

/-- What the senate does with the result. -/
structure Evaluation where
  /-- It takes the result into account. -/
  countsResult : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о условима за избор у научно-наставна, умјетничко-наставна, наставна и сарадничка звања",
    gazette := "Službeni glasnik Republike Srpske 69/23, 53/24", article }

/-- Law čl. 80 st. 3: "Prilikom izbora u zvanje uzimaju se u obzir samo rezultati ostvareni u posljednjih pet, odnosno
šest godina u zavisnosti od trajanja posljednjeg izbornog perioda."

Conditions encoded: any election; a last election period of five or six years; the result achieved longer ago than
that period; the candidate not under čl. 138 st. 2. Compliant: the result is not taken into account. -/
def window : Norm Election Evaluation :=
  { source := lawSrc "čl. 80 st. 3"
    scope := fun e => (e.lastPeriodYears = 5 ∨ e.lastPeriodYears = 6) ∧ e.lastPeriodYears < e.resultAgeYears ∧
      e.oldConditions = false
    deontic := .duty fun _ v => v.countsResult = false }

/-- Rulebook čl. 5 st. 2: "Уколико се ради о првом избору кандидата у звање доцента, узеће се у обзир сви остварени
резултати кандидата."

Conditions encoded: the candidate's first election as docent, held while the rulebook is in force, not under law
čl. 138 st. 2. Compliant: every result, this one too, is taken into account. -/
def allResults : Norm Election Evaluation :=
  { source := rulebookSrc "čl. 5 st. 2"
    enacted := 20230810
    scope := fun e => e.firstDocentElection = true ∧ e.rulebookInForce = true ∧ e.oldConditions = false
    deontic := .duty fun _ v => v.countsResult = true }

/-- Witness: a senior assistant elected in 2021 for five years applies in 2026 for his first election as docent; his
only paper in a journal of international significance was published in 2019, seven years before. -/
def witness : Election :=
  { firstDocentElection := true, lastPeriodYears := 5, resultAgeYears := 7, oldConditions := false,
    rulebookInForce := true }

theorem collide : Collide allResults window witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, by decide, rfl⟩,
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩

/-- The witness in words: a senior assistant at a public university in Republika Srpska, elected in 2021 for five
years (law čl. 89 tač. 4), obtains a doctorate in 2025 and applies in 2026 for his first election as docent. On
10. 8. 2023 he had served less than half of his period, so čl. 138 st. 2 does not keep the old conditions for him. He
has three papers in his field; his only paper in a journal of international significance was published in 2019.
Rulebook čl. 5 st. 2 obliges the senate to take all his results into account, that paper too; law čl. 80 st. 3 lets it
take into account only results of the last five years (his last election period), so not that paper. No evaluation
honours both, and the outcome turns on it (with the paper he meets čl. 81 st. 1 tač. 1 podt. 2, without it he does
not). The rulebook is a bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names the
law). -/
theorem conflict : GenuineConflict allResults window :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0385
