import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-0760: severance of an SBK police officer dismissed as surplus with exactly 15 years of service: nine monthly salaries (Zakon o policijskim službenicima čl. 92 st. 2) vs twelve (čl. 92 st. 3), both ended by the pay law 11/11 on 25 October 2011

Zakon o policijskim službenicima Kantona Središnja Bosna (ZPS; Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09,
9/18, 7/24; Croatian edition) and Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona (Službene
novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26; Bosnian edition). Formalized in MH-776, as BIH-0711
(Zeničko-dobojski). **Rejected.**

The provisions.
* ZPS čl. 92 st. 1: six monthly salaries for an officer dismissed as surplus. St. 2: 'Policijski službenik koji ima 10 do
  15 godina radnoga staža, ima pravo na otpremninu u iznosu od 9 mjesečnih plaća.' St. 3: 'Otpremnina iz stavka (1)
  ovoga članka iznosi 12 mjesečnih plaća za policijske službenike koji imaju najmanje 15 godina radnoga staža .'
* Pay law čl. 19 (in 'DIO ČETVRTI – NAKNADE'), st. 1: an officer dismissed as surplus 'koji ima do 15 godina penzijskoga
  staža' has a severance of five monthly salaries; st. 2: it 'iznosi 10 mjesečnih plaća za policijskoga službenika koji
  ima preko 15 godina penzijskoga staža u svojstvu policijskoga službenika'.
* Pay law čl. 35: 'Danom stupanja na snagu ovoga zakona prestaju važiti: a) odredbe Zakona o policijskim službenicima
  Srednjobosanskog kantona koje se odnose na plaće, dodatke na plaću, naknade i ostala materijalna primanja ako su
  drugačije uređena ovim zakonom;'
* Pay law čl. 36: it 'stupa na snagu narednoga dana od dana objavljivanja', and 'primjenjuje se od 1. oktobra 2011.
  godine'; published on 24 October 2011 (masthead of 11/11). Čl. 35 ties the end to the entry into force, not to the
  day of application.

**Why it is rejected.** Severance is among the 'naknade i ostala materijalna primanja' of čl. 35: the ZPS puts čl. 92
under 'Ostale naknade', the pay law puts čl. 19 under 'Naknade'. The pay law regulates it differently (five and ten
salaries, by pensionable service, against six, nine and twelve). So čl. 92 st. 2 and 3 ceased on 25 October 2011, though
the Ministry's text still prints them. The later amending laws 9/18 and 7/24 do not touch čl. 92, so nothing re-enacted
it; the new čl. 97 (7/24), which lets other laws yield where the ZPS provides otherwise, does not revive a paragraph that
has ceased. No dismissal since then falls under either (`not_genuine_since`).

**What remains.** Read with both ends included, '10 do 15 godina' and 'najmanje 15 godina' did collide for dismissals
before that day (`genuine_before`; no most-favourable-right clause as in BIH-0392). That is a defect of repealed text,
not of the law in force. Unlike the Zeničko-dobojski pay law (čl. 36 st. 2), this one has no clause keeping the earlier
rules for pending cases.

Modelling choices. Situation: an officer dismissed as surplus, by whole years of service and the day of dismissal.
Conduct: the number of monthly salaries paid. The end of the two paragraphs is an `Exception` of each, sourced to čl. 35.
The day from which čl. 92 itself governed is not modelled; it only matters for dismissals long past.
-/

namespace BihLaw.Findings.Bih0760

open BihLaw

/-- A police officer dismissed as surplus. -/
structure Officer where
  /-- Dismissed as surplus in accordance with the law (čl. 68, čl. 92 st. 1). -/
  dismissedAsSurplus : Bool
  /-- Whole years of service ('godina radnoga staža'). -/
  yearsOfService : Nat
  /-- The day of the dismissal. -/
  day : Date
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o policijskim službenicima Kantona Središnja Bosna",
    gazette := "Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24", article }

def paySrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26", article }

/-- The pay law 11/11: published on 24 October 2011, in force on the next day (čl. 36). -/
def payLawInForce : Date := (⟨2011, 10, 24⟩ : Date).addDays 1
theorem payLawInForce_eq : payLawInForce = ⟨2011, 10, 25⟩ := by decide

/-- Pay law čl. 35 tač. a: "Danom stupanja na snagu ovoga zakona prestaju važiti: a) odredbe Zakona o policijskim
službenicima Srednjobosanskog kantona koje se odnose na plaće, dodatke na plaću, naknade i ostala materijalna primanja
ako su drugačije uređena ovim zakonom;". It takes every dismissal from that day on out of čl. 92 st. 2 and 3. -/
def ended : Exception Officer :=
  { source := paySrc "čl. 35 tač. a", holds := fun s => payLawInForce ≤ s.day }

/-- ZPS čl. 92 st. 2 (read with st. 1): "Policijski službenik koji ima 10 do 15 godina radnoga staža, ima pravo na
otpremninu u iznosu od 9 mjesečnih plaća."

Conditions encoded: dismissed as surplus; 10 to 15 years of service, both ends included. Exception: `ended`. Compliant:
nine monthly salaries. -/
def nineSalaries : Norm Officer Nat :=
  { source := src "čl. 92 st. 2"
    scope := fun s => s.dismissedAsSurplus = true ∧ 10 ≤ s.yearsOfService ∧ s.yearsOfService ≤ 15
    exceptions := [ended]
    deontic := .duty fun _ n => n = 9 }

/-- ZPS čl. 92 st. 3: "Otpremnina iz stavka (1) ovoga članka iznosi 12 mjesečnih plaća za policijske službenike koji
imaju najmanje 15 godina radnoga staža ."

Conditions encoded: dismissed as surplus; at least 15 years of service. Exception: `ended`. Compliant: twelve monthly
salaries. -/
def twelveSalaries : Norm Officer Nat :=
  { source := src "čl. 92 st. 3"
    scope := fun s => s.dismissedAsSurplus = true ∧ 15 ≤ s.yearsOfService
    exceptions := [ended]
    deontic := .duty fun _ n => n = 12 }

/-- The rejection: for a dismissal on or after 25 October 2011 the two paragraphs are in no genuine conflict, whatever
the officer's service, because neither is in force. -/
theorem not_genuine_since (s : Officer) (h : payLawInForce ≤ s.day) :
    ¬ GenuineConflictAt nineSalaries twelveSalaries s :=
  fun hg => not_collide_of_defeated_left ⟨ended, List.mem_singleton.mpr rfl, h⟩ hg.1

/-- An officer with exactly 15 years of service dismissed as surplus on the last day before the pay law. -/
def earlier : Officer := { dismissedAsSurplus := true, yearsOfService := 15, day := ⟨2011, 10, 24⟩ }

/-- What the rejection rests on: without the pay law's čl. 35 the collision would be genuine, as it was for dismissals
before 25 October 2011 (one act, conditions that cross, no clause in the ZPS). -/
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

end BihLaw.Findings.Bih0760
