import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0384: citations for election as full professor: the five/six-year window does not apply to citations, so citations older than the window count (RS Pravilnik o uslovima za izbor u zvanja čl. 37 st. 4 with čl. 5 st. 1, 37 st. 1) vs only results achieved in the last five or six years taken into account at any election, with no exception (Zakon o visokom obrazovanju čl. 80 st. 3, čl. 81 st. 1 tač. 3)

Zakon o visokom obrazovanju (Republika Srpska; Službeni glasnik Republike Srpske 67/20, 107/24; 107/24 applied by hand in
`corpus/`, not an official consolidated text; 107/24 did not change čl. 80, 88 or 138) and the Minister's Правилник о
условима за избор у научно-наставна, умјетничко-наставна, наставна и сарадничка звања (Službeni glasnik Republike Srpske
69/23, 53/24; 53/24 did not change the provisions used here), adopted under čl. 87 st. 1 of the law, in force on
10. 8. 2023 (čl. 41, the eighth day after publication on 2. 8. 2023). Formalized in MH-505.

Law čl. 80 st. 1: 'Izbor u zvanje nastavnika na visokoškolskoj ustanovi zasniva se na ostvarenim i mjerljivim
rezultatima rada kandidata u nastavnom i naučnoistraživačkom, odnosno umjetničkom radu.' St. 3: 'Prilikom izbora u
zvanje uzimaju se u obzir samo rezultati ostvareni u posljednjih pet, odnosno šest godina u zavisnosti od trajanja
posljednjeg izbornog perioda.' čl. 81 st. 1 tač. 3: 'za redovnog profesora može biti biran kandidat koji ispunjava
sljedeće uslove: … 3. ima citiranost naučnih radova'. čl. 88 tač. 2: 'vanredni profesor – na period od šest godina'.
čl. 138 st. 2: persons who had served more than half of their election period when the rulebook entered into force
'imaju pravo na izbor po uslovima koji su važili do stupanja na snagu ovog zakona'.
Rulebook čl. 5 st. 1 repeats the law's window word for word. čl. 9 st. 1 tač. 3: 'има цитираност научних радова'. čl. 37
st. 1: 'Под цитираношћу, у складу са чланом 9. став 1. тачка 3) овог правилника, подразумијева се цитираност од најмање
пет хетероцитата.' St. 2: heterocitations are citations 'код којих други аутори цитирају радове кандидата'. St. 4: 'На
цитираност се не примјењује члан 5. став 1. овог правилника.'

Modelling choices.
* Situation: an election to a title held by a university senate: whether it is an election to full professor, the
  duration of the candidate's last election period in years (čl. 88, 89), how many whole years before the election
  the newest of the heterocitations relied on was made, whether the candidate is one of čl. 138 st. 2 (old
  conditions), whether the election is held while the rulebook is in force. Conduct: whether the senate takes those
  heterocitations into account (finds the citation condition met on them).
* Law čl. 80 st. 3 is a duty (a prohibition): results achieved more than five, or six, years before the election,
  by the duration of the last election period, are not taken into account. It is read, with the rulebook's drafter,
  as reaching citedness: citedness is one of the minimum conditions on which the election is based (čl. 81 st. 1 tač.
  3), and the rulebook's own identical čl. 5 st. 1 needed an express exception for it (čl. 37 st. 4). A citation counts
  as achieved when the citing work appeared; the witness's citations, and the papers they cite, all predate the window,
  so the reading of which date counts does not matter.
* Rulebook čl. 37 st. 4 (with čl. 9 st. 1 tač. 3 and čl. 37 st. 1) is a permission: the senate may count
  heterocitations whenever they were made.
* Candidates under čl. 138 st. 2 are kept out of both norms alike (old conditions).
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0384

/-- An election to an academic title at a university in Republika Srpska. -/
structure Election where
  /-- An election to the title of full professor (law čl. 81 st. 1 tač. 3, rulebook čl. 9). -/
  toFullProfessor : Bool
  /-- Duration of the candidate's last election period, in years (law čl. 88, 89). -/
  lastPeriodYears : Nat
  /-- How many whole years before the election the newest of the heterocitations relied on was made. -/
  citationsAgeYears : Nat
  /-- The candidate keeps the old conditions under law čl. 138 st. 2. -/
  oldConditions : Bool
  /-- The election is held while the rulebook 69/23 is in force (from 10. 8. 2023). -/
  rulebookInForce : Bool
  deriving Repr

/-- What the senate does with the heterocitations. -/
structure Evaluation where
  /-- It takes them into account for the citation condition. -/
  countsCitations : Bool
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

Conditions encoded: any election (no restriction to a title); a last election period of five or six years (the
window is defined only for those); the citations relied on were made longer ago than that period; the candidate is
not one of čl. 138 st. 2. Compliant: they are not taken into account. -/
def window : Norm Election Evaluation :=
  { source := lawSrc "čl. 80 st. 3"
    scope := fun e => (e.lastPeriodYears = 5 ∨ e.lastPeriodYears = 6) ∧ e.lastPeriodYears < e.citationsAgeYears ∧
      e.oldConditions = false
    deontic := .duty fun _ v => v.countsCitations = false }

/-- Rulebook čl. 37 st. 4: "На цитираност се не примјењује члан 5. став 1. овог правилника."; čl. 37 st. 1: "Под
цитираношћу, у складу са чланом 9. став 1. тачка 3) овог правилника, подразумијева се цитираност од најмање пет
хетероцитата."; čl. 9 st. 1 tač. 3: "има цитираност научних радова".

Conditions encoded: an election to full professor, held while the rulebook is in force, of a candidate not under
law čl. 138 st. 2. Allows: the heterocitations are counted whenever they were made. -/
def citationsAnyTime : Norm Election Evaluation :=
  { source := rulebookSrc "čl. 37 st. 4"
    enacted := 20230810
    scope := fun e => e.toFullProfessor = true ∧ e.rulebookInForce = true ∧ e.oldConditions = false
    deontic := .permission fun _ v => v.countsCitations = true }

/-- Witness: an associate professor elected in 2021 for six years applies for full professor in 2027; his only five
heterocitations were made in 2018–2020, the newest seven years before the election. -/
def witness : Election :=
  { toFullProfessor := true, lastPeriodYears := 6, citationsAgeYears := 7, oldConditions := false,
    rulebookInForce := true }

theorem collide : Collide citationsAnyTime window witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, by decide, rfl⟩,
    ⟨true⟩, rfl, fun h => Bool.noConfusion h⟩

/-- The witness in words: an associate professor at a public university in Republika Srpska, elected in 2021 for six
years (law čl. 88 tač. 2), applies in 2027 for election as full professor. On 10. 8. 2023 he had served about two of
his six years, so čl. 138 st. 2 does not keep the old conditions for him. He meets every other condition; his only
five heterocitations (rulebook čl. 37 st. 1, 2) were made in 2018–2020. Under rulebook čl. 37 st. 4 the window of čl. 5
st. 1 does not apply to citations, so the senate may count them and find the condition of čl. 9 st. 1 tač. 3 met.
Under law čl. 80 st. 3 only results achieved in the last six years (his last period was six years) are taken into
account, so they may not be counted, the condition of čl. 81 st. 1 tač. 3 is not met and he may not be elected. The
rulebook allows what the law forbids; it is a bylaw of the law and neither yields, so no reconciling rule decides
(*lex superior* names the law). -/
theorem conflict : GenuineConflict citationsAnyTime window :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0384
