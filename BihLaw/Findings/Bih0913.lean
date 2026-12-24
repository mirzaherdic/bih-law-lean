import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0913: severance of an HNK police officer dismissed as surplus with exactly 15 years of service: nine net monthly salaries (Zakon o policijskim službenicima Hercegovačko-neretvanske županije čl. 92 st. 2) vs twelve (čl. 92 st. 3)

Zakon o policijskim službenicima Hercegovačko-neretvanske županije (Narodne novine Hercegovačko-neretvanske županije 9/07,
with the amending laws to 12/25 applied in `corpus/`; Croatian, no official consolidation). Čl. 92 is the wording of 9/07.
Formalized in MH-876.

The provisions.
* Čl. 92 st. 1: an officer dismissed as surplus has a severance of six months' net salary.
* St. 2: 'Policijski službenik koji ima 10-15 godina radnog staža ima pravo na otpremninu u iznosu od 9 mjesečnih neto
  plaća.'
* St. 3: 'Otpremnina iz stavka 1. ovog članka iznosi 12 mjesečnih neto plaća za policijske službenike koji imaju najmanje
  15 godina radnog staža.'

Readings the proof rests on.
* '10-15 godina' includes both ends, as a range written with a dash does (as in BIH-0805). Read as 'from 10 to below 15'
  it leaves exactly 15 years to st. 3 alone (`apart_if_exclusive`); that is the finding's doubt.
* Both paragraphs count the same service ('radnog staža'); the Zapadnohercegovački law (BIH-0805) counts in st. 3 only
  service as a police officer.
* One severance is paid for one dismissal; st. 2 and 3 fix its amount, not a minimum.

What does not decide it.
* One act and one date. Neither paragraph is the narrower: 12 years fall under st. 2 only, 20 years under st. 3 only.
  Neither yields to the other, and the act has no most-favourable-right clause: čl. 97 applies the labour law, other laws
  and collective agreements only 'ukoliko nije drugačije određeno ovim Zakonom', and čl. 19 st. 3 of the federal Zakon o
  radu does not choose between two paragraphs of one cantonal law.
* BIH-0711 (Zeničko-dobojski) and BIH-0760 (Srednjobosanski), the same two paragraphs, were rejected because a later pay
  law of the canton had ended them. No such law of this canton was found (web search in MH-876). Its decree on police pay
  (13/08 to 5/25, read in MH-1174) leaves čl. 92 as it is: čl. 4 st. 1 'ako Zakonom o policijskim službenicima nije drukčije
  određeno'. The federal Zakon o
  plaćama i naknadama policijskih službenika (Službene novine Federacije BiH 45/10) sets another severance in its čl. 18,
  but its čl. 40 ends provisions of the federal police law and decree, none of a canton.

Modelling choices. Situation: an officer dismissed as surplus, by service in whole months. Conduct: the number of net
monthly salaries paid.
-/

namespace BihLaw.Findings.Bih0913

open BihLaw

/-- A police officer of the canton's Police Administration. -/
structure Officer where
  /-- Dismissed as surplus in accordance with the law (čl. 68 st. 5, čl. 92 st. 1). -/
  dismissedAsSurplus : Bool
  /-- Months of service ('radni staž'). -/
  service : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o policijskim službenicima Hercegovačko-neretvanske županije",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 9/07, 9/12, 7/19, 5/22, 12/22, 5/23, 12/25", article }

/-- Čl. 92 st. 2 (read with st. 1): "Policijski službenik koji ima 10-15 godina radnog staža ima pravo na otpremninu u
iznosu od 9 mjesečnih neto plaća."

Conditions encoded: dismissed as surplus; 10 to 15 years of service, both ends included. Compliant: nine net monthly
salaries. -/
def nineSalaries : Norm Officer Nat :=
  { source := src "čl. 92 st. 2"
    scope := fun s => s.dismissedAsSurplus = true ∧ 12 * 10 ≤ s.service ∧ s.service ≤ 12 * 15
    deontic := .duty fun _ n => n = 9 }

/-- Čl. 92 st. 3: "Otpremnina iz stavka 1. ovog članka iznosi 12 mjesečnih neto plaća za policijske službenike koji imaju
najmanje 15 godina radnog staža."

Conditions encoded: dismissed as surplus; at least 15 years of service. Compliant: twelve net monthly salaries. -/
def twelveSalaries : Norm Officer Nat :=
  { source := src "čl. 92 st. 3"
    scope := fun s => s.dismissedAsSurplus = true ∧ 12 * 15 ≤ s.service
    deontic := .duty fun _ n => n = 12 }

/-- An officer dismissed as surplus with exactly 15 years of service. -/
def witness : Officer := { dismissedAsSurplus := true, service := 12 * 15 }

theorem collide : Collide nineSalaries twelveSalaries witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ?_⟩
  intro n ⟨h1, h2⟩
  simp only at h1 h2
  omega

/-- The witness in words: an officer is dismissed as surplus with 15 years of service, not a day more. Fifteen years are
within '10-15 godina radnog staža', so čl. 92 st. 2 gives nine net monthly salaries, and are 'najmanje 15 godina radnog
staža', so st. 3 gives twelve. One severance is paid and no number is both. One act, conditions that cross (12 years: st. 2
only; 20 years: st. 3 only), no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict nineSalaries twelveSalaries :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with service := 12 * 12 })
        ⟨rfl, by decide, by decide⟩ (fun ⟨_, h⟩ => absurd h (by decide)))
      (not_moreSpecific_of (t := { witness with service := 12 * 20 })
        ⟨rfl, by decide⟩ (fun ⟨_, _, h⟩ => absurd h (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The two paragraphs meet at exactly 15 years only. -/
theorem overlap_only_at_fifteen (s : Officer) (ha : nineSalaries.scope s) (hb : twelveSalaries.scope s) :
    s.service = 12 * 15 := by
  have h₁ : s.service ≤ 12 * 15 := ha.2.2
  have h₂ : 12 * 15 ≤ s.service := hb.2
  omega

/-- Control, the other reading: with '10-15 godina' read as below 15 years, no officer is under both paragraphs. -/
theorem apart_if_exclusive (s : Officer) (h : s.service < 12 * 15) : ¬ twelveSalaries.scope s := by
  intro hb
  have h₂ : 12 * 15 ≤ s.service := hb.2
  omega

end BihLaw.Findings.Bih0913
