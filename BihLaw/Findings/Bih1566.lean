import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1566: number of deputies of the Assembly of Zapadnohercegovački kanton: 23 (Ustav ŽZH čl. 19) vs 25 to 30 in a canton with 75,000 to 200,000 registered voters (Izborni zakon BiH čl. 13.3 tač. 2)

Formalized in MH-1084.

Ustav Županije Zapadnohercegovačke, čl. 19 (Amendment XVII, 17/00): 'Skupština se sastoji od 23 zastupnika.'

Izborni zakon Bosne i Hercegovine, čl. 13.3: 'Broj članova kantonalne skupštine je sljedeći: 1) između dvadeset (20) i dvadeset pet (25)
članova, za kantone sa brojem registriranih birača manjim od sedamdeset pet hiljada (75.000); 2) između dvadeset pet (25) i trideset
(30) članova, za kantone sa brojem registriranih birača između sedamdeset pet hiljada (75.000) i dvjesta hiljada (200.000); …'

**The canton's registered voters** (facts, not law; read in MH-1084 from the results service of the Central Election Commission,
www.izbori.ba/api_2018): 72,947 at the general elections of 2018 and 74,553 at those of 2022, below the threshold; at the local
elections of 2024 the four municipalities had 15,081 (Posušje), 13,842 (Grude), 23,890 (Široki Brijeg) and 23,126 (Ljubuški), together
75,939, above it (`over_since_2024`). The press gave 76,815 for the general elections of 4. 10. 2026; no official figure was read.

Text of the cantonal Constitution: that of 1996 with its 52 amendments applied in the corpus (no official consolidated text).

Modelling choices.
* Situation: the number of registered voters of the canton. Conduct: the number of seats filled.
* 'Između' is read with both ends included, the reading most favourable to agreement; 23 is outside 25 to 30 on any reading.
* The election law does not say on which day the voters are counted; the theorem holds for every number in the band.
* Below 75,000 voters 23 seats meet both (`no_collision_below`): the clash came with the growth of the register.
* Two legal orders, neither text yields (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1566

/-- An election of the Assembly, by the canton's number of registered voters. -/
structure AssemblyElection where
  voters : Nat
  deriving Repr, DecidableEq

/-- A provision of the canton's Constitution. -/
def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .constitution,
    act := "Ustav Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/96, 2/99, 14/00, 17/00, 1/03, 10/04, 17/11",
    article }

/-- A provision of the state election law. -/
def election (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

/-- Ustav ŽZH čl. 19 (quoted above). No condition. Compliant: 23 seats. -/
def twentyThree : Norm AssemblyElection Nat :=
  { source := cantonal "čl. 19"
    scope := fun _ => True
    deontic := .duty fun _ seats => seats = 23 }

/-- Izborni zakon čl. 13.3 tač. 2 (quoted above). Condition encoded: 75,000 to 200,000 registered voters. Compliant: 25 to 30 seats. -/
def middleBand : Norm AssemblyElection Nat :=
  { source := election "čl. 13.3 tač. 2"
    scope := fun e => 75000 ≤ e.voters ∧ e.voters ≤ 200000
    deontic := .duty fun _ seats => 25 ≤ seats ∧ seats ≤ 30 }

/-- Izborni zakon čl. 13.3 tač. 1 (quoted above). Condition encoded: fewer than 75,000 registered voters. Compliant: 20 to 25 seats. -/
def lowerBand : Norm AssemblyElection Nat :=
  { source := election "čl. 13.3 tač. 1"
    scope := fun e => e.voters < 75000
    deontic := .duty fun _ seats => 20 ≤ seats ∧ seats ≤ 25 }

/-- With any number of voters in the band the two collide. -/
theorem collide_in_band (e : AssemblyElection) (h : 75000 ≤ e.voters ∧ e.voters ≤ 200000) : Collide twentyThree middleBand e :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl h, fun c ⟨ha, hb⟩ => by
    have ha : c = 23 := ha
    have hb : 25 ≤ c ∧ c ≤ 30 := hb
    omega⟩

/-- The registered voters of the four municipalities at the local elections of 2024. -/
def register2024 : AssemblyElection := { voters := 15081 + 13842 + 23890 + 23126 }

theorem over_since_2024 : 75000 ≤ register2024.voters ∧ register2024.voters ≤ 200000 := by decide

/-- An Assembly elected on a register of 75,939 voters: 23 seats meet čl. 19 and are two short of čl. 13.3 tač. 2. -/
theorem conflict : GenuineConflict twentyThree middleBand :=
  ⟨register2024, collide_in_band _ over_since_2024, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: below 75,000 voters 23 seats meet both. -/
theorem no_collision_below (e : AssemblyElection) : ¬ Collide twentyThree lowerBand e :=
  fun ⟨_, _, h⟩ => h 23 ⟨rfl, by decide, by decide⟩

end BihLaw.Findings.Bih1566
