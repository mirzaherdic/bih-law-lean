import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-0711: severance of a ZDK police officer dismissed as surplus with exactly 15 years of service: nine monthly salaries (Zakon o policijskim službenicima čl. 92 st. 2) vs twelve (čl. 92 st. 3), both ended by the pay law 13/17 on 8 December 2017

Zakon o policijskim službenicima Zeničko-dobojskog kantona (Službene novine Zeničko-dobojskog kantona 4/14 – prečišćeni
tekst, 2/18, 1/25, 16/25; none of the three amending laws touches čl. 92) and Zakon o plaćama i naknadama policijskih
službenika Zeničko-dobojskog kantona (13/17, 4/22, 4/24, 16/25). Formalized in MH-752. **Rejected.**

The provisions.
* ZPS čl. 92 st. 1: six monthly salaries for an officer dismissed as surplus. St. 2: 'Policijski službenik koji ima
  10-15 godina radnog staža ima pravo na otpremninu u iznosu od 9 mjesečnih plaća.' St. 3: 'Otpremnina iz stava (1) ovog
  člana iznosi 12 mjesečnih plaća za policijske službenike koji imaju najmanje 15 godina radnog staža.'
* Pay law čl. 19 (in 'DIO ČETVRTI – NAKNADE'), st. 1: an officer dismissed as surplus 'koji ima do 15 godina penzijskog
  staža' has a severance of five monthly salaries; st. 2: it 'iznosi 10 mjesečnih plaća za policijske službenike koji
  imaju preko 15 godina penzijskog staža kao policijski službenici'.
* Pay law čl. 36 st. 1: 'Danom stupanja na snagu ovog zakona prestaju da važe: a) Odredbe Zakona o policijskim
  službenicima koje se odnose na plaće, dodatke na plaću, naknade i ostala materijalna primanja ako su drugačije
  uređena ovim zakonom;'
* Pay law čl. 38: in force 'osmog dana od dana objavljivanja'; published 30 November 2017 (masthead of 13/17).

**Why it is rejected.** Severance is among the 'naknade i ostala materijalna primanja' of čl. 36: the ZPS puts čl. 92
under 'Ostale naknade', the pay law puts čl. 19 under 'Naknade'. The pay law regulates it differently (five and ten
salaries, by pensionable service, against six, nine and twelve). So čl. 92 st. 2 and 3 ceased on 8 December 2017, though
later texts still print them. No dismissal since then falls under either (`not_genuine_since`).

**What remains.** Read with both ends included, '10-15 godina' and 'najmanje 15 godina' did collide for dismissals
before that day (`genuine_before`; no most-favourable-right clause as in BIH-0392). That is a defect of repealed text,
not of the law in force. Čl. 36 st. 2 keeps the earlier rules, where more favourable, for cases then pending; those too
are dismissals from before that day.

Modelling choices. Situation: an officer dismissed as surplus, by whole years of service and the day of dismissal.
Conduct: the number of monthly salaries paid. The end of the two paragraphs is an `Exception` of each, sourced to čl. 36.
The day from which čl. 92 itself governed is not modelled; it only matters for dismissals long past.
-/

namespace BihLaw.Findings.Bih0711

open BihLaw

/-- A police officer dismissed as surplus. -/
structure Officer where
  /-- Dismissed as surplus in accordance with the law (čl. 68 st. 5, čl. 92 st. 1). -/
  dismissedAsSurplus : Bool
  /-- Whole years of service ('godina radnog staža'). -/
  yearsOfService : Nat
  /-- The day of the dismissal. -/
  day : Date
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o policijskim službenicima Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 4/14 – prečišćeni tekst, 2/18, 1/25, 16/25", article }

def paySrc (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 13/17, 4/22, 4/24, 16/25", article }

/-- The pay law 13/17: published on 30 November 2017, in force on the eighth day (čl. 38). -/
def payLawInForce : Date := (⟨2017, 11, 30⟩ : Date).addDays 8
theorem payLawInForce_eq : payLawInForce = ⟨2017, 12, 8⟩ := by decide

/-- Pay law čl. 36 st. 1 tač. a: "Danom stupanja na snagu ovog zakona prestaju da važe: a) Odredbe Zakona o policijskim
službenicima koje se odnose na plaće, dodatke na plaću, naknade i ostala materijalna primanja ako su drugačije uređena
ovim zakonom;". It takes every dismissal from that day on out of čl. 92 st. 2 and 3. -/
def ended : Exception Officer :=
  { source := paySrc "čl. 36 st. 1 tač. a", holds := fun s => payLawInForce ≤ s.day }

/-- ZPS čl. 92 st. 2 (read with st. 1): "Policijski službenik koji ima 10-15 godina radnog staža ima pravo na otpremninu
u iznosu od 9 mjesečnih plaća."

Conditions encoded: dismissed as surplus; 10 to 15 years of service, both ends included. Exception: `ended`. Compliant:
nine monthly salaries. -/
def nineSalaries : Norm Officer Nat :=
  { source := src "čl. 92 st. 2"
    scope := fun s => s.dismissedAsSurplus = true ∧ 10 ≤ s.yearsOfService ∧ s.yearsOfService ≤ 15
    exceptions := [ended]
    deontic := .duty fun _ n => n = 9 }

/-- ZPS čl. 92 st. 3: "Otpremnina iz stava (1) ovog člana iznosi 12 mjesečnih plaća za policijske službenike koji imaju
najmanje 15 godina radnog staža."

Conditions encoded: dismissed as surplus; at least 15 years of service. Exception: `ended`. Compliant: twelve monthly
salaries. -/
def twelveSalaries : Norm Officer Nat :=
  { source := src "čl. 92 st. 3"
    scope := fun s => s.dismissedAsSurplus = true ∧ 15 ≤ s.yearsOfService
    exceptions := [ended]
    deontic := .duty fun _ n => n = 12 }

/-- The rejection: for a dismissal on or after 8 December 2017 the two paragraphs are in no genuine conflict, whatever
the officer's service, because neither is in force. -/
theorem not_genuine_since (s : Officer) (h : payLawInForce ≤ s.day) :
    ¬ GenuineConflictAt nineSalaries twelveSalaries s :=
  fun hg => not_collide_of_defeated_left ⟨ended, List.mem_singleton.mpr rfl, h⟩ hg.1

/-- An officer with exactly 15 years of service dismissed as surplus on the last day before the pay law. -/
def earlier : Officer := { dismissedAsSurplus := true, yearsOfService := 15, day := ⟨2017, 12, 7⟩ }

/-- What the rejection rests on: without the pay law's čl. 36 the collision would be genuine, as it was for dismissals
before 8 December 2017 (one act, conditions that cross, no clause in the ZPS). -/
theorem genuine_before : GenuineConflictAt nineSalaries twelveSalaries earlier := by
  have hday : ¬ payLawInForce ≤ earlier.day := by decide
  refine ⟨⟨⟨⟨rfl, by decide, by decide⟩, ?_⟩, ⟨⟨rfl, by decide⟩, ?_⟩, ?_⟩, ?_⟩
  · intro e he
    simp only [nineSalaries, List.mem_singleton] at he
    subst he
    exact hday
  · intro e he
    simp only [twelveSalaries, List.mem_singleton] at he
    subst he
    exact hday
  · intro n ⟨h1, h2⟩
    simp only at h1 h2
    omega
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { earlier with yearsOfService := 10 }) ⟨rfl, by decide, by decide⟩
        (fun ⟨_, h⟩ => absurd h (by decide)))
      (not_moreSpecific_of (t := { earlier with yearsOfService := 20 }) ⟨rfl, by decide⟩
        (fun ⟨_, _, h⟩ => absurd h (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0711
