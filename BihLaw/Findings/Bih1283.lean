import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1283: severance of a Kanton Sarajevo police officer dismissed as surplus with exactly 15 years of service: nine monthly salaries (Zakon o policijskim službenicima 25/06 čl. 92 st. 2) vs twelve (čl. 92 st. 3)

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 25/06, 4/08). Formalized in MH-982.

The provisions.
* 25/06 čl. 92 st. 1: 'U slučaju otpuštanja zbog viška policijskih službenika u skladu sa odredbama ovog zakona,
  otpušteni policijski službenik ima pravo na otpremninu koja odgovara iznosu plaće koju je primao u vrijeme kada je
  proglašen viškom, obračunate za period od 6 mjeseci.' St. 2 gives nine salaries at '10-15 godina radnog staža', st. 3
  twelve at 'najmanje 15 godina radnog staža'.
* The police law of 2018 (38/18, 26/19, 39/20, 18/26) čl. 133 st. 2: čl. 84 to 96 of the old law 'će se nastaviti
  primjenjivati do donošenja Zakona o platama i naknadama policijskih službenika Kantona Sarajevo'. No such law is in the
  act lists read, so čl. 92 still governs. Dismissal as surplus is now regulated by čl. 77 and 118 st. 1 tač. h of 38/18.
* The collective agreement of the canton's Government and the police union (13/26) čl. 3 st. 3: 'Ako je neko pravo iz
  radnog odnosa različito uređeno odredbama važećeg Zakona o radu ili drugim propisima koji definišu radnopravne
  odnose, ovim ili drugim kolektivnim ugovorom, … za uposlenike se primjenjuje najpovoljnije pravo.' Applied from
  1 January 2026 to 31 December 2027 (čl. 81).

**The result has two parts.**
* In the law alone the two paragraphs collide at exactly 15 years, and nothing in it decides (`conflict`). Unlike the
  Zeničko-dobojski twin (BIH-0711) no later pay law ended them; unlike the Unsko-sanski twin (BIH-0392) the police law
  has no clause for the most favourable right.
* Where the agreement's clause applies, st. 2 gives way to the twelve salaries, and no conflict is left
  (`not_genuine_under_agreement`). The severance is then regulated differently by several sources (five salaries in čl. 36
  of the agreement, nine or twelve in the law), so the clause is met, and twelve is the most favourable. It binds the
  employer, and an agreement may give more than the law.

So the finding concerns the law, and in practice only dismissals to which no such clause applies.

Modelling choices.
* Situation: an officer dismissed as surplus, whole years of service, and whether an agreement with that clause applies.
  Conduct: the number of monthly salaries paid.
* '10-15' is read with both ends included; read as up to but not including 15, the paragraphs never meet.
* FBiH Zakon o radu čl. 19 st. 3 names differences between that law, an agreement, a rulebook and a contract, not between
  two paragraphs of a cantonal law; as in BIH-0711 it is not modelled as deciding the pair.
* St. 1 (six salaries) gives way to st. 2 and 3 as the general rule and is not modelled.
-/

namespace BihLaw.Findings.Bih1283

open BihLaw

/-- A police officer of Kanton Sarajevo whose employment ends. -/
structure Officer where
  /-- Dismissed as surplus in accordance with the law (25/06 čl. 92 st. 1; 38/18 čl. 77, 118 st. 1 tač. h). -/
  dismissedAsSurplus : Bool
  /-- Whole years of service ('godina radnog staža'). -/
  yearsOfService : Nat
  /-- A collective agreement with the clause of 13/26 čl. 3 st. 3 applies to the dismissal. -/
  agreementApplies : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o policijskim službenicima Kantona Sarajevo (25/06)",
    gazette := "Službene novine Kantona Sarajevo 25/06, 4/08", article }

def agreementSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 13/26", article }

/-- Agreement čl. 3 st. 3: "Ako je neko pravo iz radnog odnosa različito uređeno odredbama važećeg Zakona o radu ili
drugim propisima koji definišu radnopravne odnose, ovim ili drugim kolektivnim ugovorom, … za uposlenike se primjenjuje
najpovoljnije pravo." From 15 years of service the most favourable severance is that of čl. 92 st. 3, so the clause takes
the officer out of st. 2. -/
def mostFavourable : Exception Officer :=
  { source := agreementSrc "čl. 3 st. 3"
    holds := fun s => s.agreementApplies = true ∧ 15 ≤ s.yearsOfService }

/-- Čl. 92 st. 2 (read with st. 1): "Policijski službenik koji ima 10-15 godina radnog staža ima pravo na otpremninu u
iznosu od 9 mjesečnih plaća."

Conditions encoded: dismissed as surplus; 10 to 15 years of service, both ends included. Exception: `mostFavourable`.
Compliant: nine monthly salaries. -/
def nineSalaries : Norm Officer Nat :=
  { source := src "čl. 92 st. 2"
    scope := fun s => s.dismissedAsSurplus = true ∧ 10 ≤ s.yearsOfService ∧ s.yearsOfService ≤ 15
    exceptions := [mostFavourable]
    deontic := .duty fun _ n => n = 9 }

/-- Čl. 92 st. 3: "Otpremnina iz stava 1. ovog člana iznosi 12 mjesečnih plaća za policijske službenike koji imaju
najmanje 15 godina radnog staža."

Conditions encoded: dismissed as surplus (st. 1); at least 15 years of service. Compliant: twelve monthly salaries. -/
def twelveSalaries : Norm Officer Nat :=
  { source := src "čl. 92 st. 3"
    scope := fun s => s.dismissedAsSurplus = true ∧ 15 ≤ s.yearsOfService
    deontic := .duty fun _ n => n = 12 }

/-- Exactly 15 years of service, dismissed as surplus, no agreement with the clause. -/
def witness : Officer := { dismissedAsSurplus := true, yearsOfService := 15, agreementApplies := false }

/-- Witness: an officer with exactly 15 years of service is dismissed as surplus while no collective agreement with a
most-favourable-right clause applies. '10-15 godina' and 'najmanje 15 godina' both cover the officer; st. 2 gives nine
salaries, st. 3 twelve, and one severance is paid. Both paragraphs stand in one act, their conditions cross at 15 years
only, and no clause of the law decides. -/
theorem conflict : GenuineConflict nineSalaries twelveSalaries := by
  refine ⟨witness, ⟨⟨⟨rfl, by decide, by decide⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [nineSalaries, List.mem_singleton] at he
    subst he
    exact fun h => absurd h.1 (by decide)
  · intro n ⟨h1, h2⟩
    simp only at h1 h2
    omega
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with yearsOfService := 10 }) ⟨rfl, by decide, by decide⟩
        (fun ⟨_, h⟩ => absurd h (by decide)))
      (not_moreSpecific_of (t := { witness with yearsOfService := 20 }) ⟨rfl, by decide⟩
        (fun ⟨_, _, h⟩ => absurd h (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The limit of the finding: where the agreement's clause applies, the two paragraphs are in no genuine conflict,
whatever the officer's service. -/
theorem not_genuine_under_agreement (s : Officer) (h : s.agreementApplies = true) :
    ¬ GenuineConflictAt nineSalaries twelveSalaries s :=
  fun hg => not_collide_of_defeated_left
    ⟨mostFavourable, List.mem_singleton.mpr rfl, h, hg.1.2.1.1.2⟩ hg.1

end BihLaw.Findings.Bih1283
