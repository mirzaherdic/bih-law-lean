import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1663: severance of a court police officer or prison guard dismissed as surplus with exactly 15 years of pensionable service: five months' pay (Zakon o plaćama i naknadama u organima vlasti čl. 54 st. 1) vs ten monthly salaries (čl. 54 st. 2)

Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10, 111/12,
20/17; čl. 54 as enacted). Formalized in MH-1238, on the endpoint reading of its twins BIH-1283 and BIH-1308.

The texts.
* Čl. 54 st. 1: 'U slučaju otpusta zbog viška službenika sudske policije i zatvorskih policajaca – stražara u skladu sa
  zakonom, otpušteni službenik sudske policije i zatvorski policajac – stražar koji ima do 15 godina penzijskog staža ima
  pravo na otpremninu koja odgovara iznosu plaće koju je primio u vrijeme kad je proglašen viškom, obračunate za period od
  pet mjeseci.'
* Čl. 54 st. 2: 'Otpremnina iz stava 1. ovog člana iznosi 10 mjesečnih plaća za službenike sudske policije i zatvorske
  policajce - stražare koji imaju najmanje 15 godina penzijskog staža kao službenici sudske policije i zatvorski policajci -
  stražari.'

Readings the proof rests on.
* 'Do 15 godina' includes 15. The police pay law of the same gazette issue, čl. 18, writes 'do 15' beside 'preko 15', where
  only the inclusive reading leaves no gap. Read as below 15, the paragraphs never meet (`apart_if_exclusive`).
* St. 1 counts all pensionable service, st. 2 only service as an officer or guard. So neither condition is the narrower one:
  an officer with four years is under st. 1 only, one with twenty under st. 2 only.

What does not decide it. One act, no clause on priority, none for the most favourable right. FBiH Zakon o radu čl. 19 st. 3
orders differences between that law, an agreement, a rulebook and a contract, not between two paragraphs of another law
(as in BIH-1283). Čl. 56 adds allowances of special collective agreements, which are not in `corpus/`.

Modelling choices. Service in whole years; the severance in monthly salaries ('obračunate za period od pet mjeseci' is five).
-/

namespace BihLaw.Findings.Bih1663

open BihLaw BihLaw.Patterns

/-- A court police officer or prison guard of the Federation (čl. 2 tač. 9, 10) whose employment ends. -/
structure Officer where
  /-- 'otpust zbog viška … u skladu sa zakonom' -/
  dismissedAsSurplus : Bool
  /-- 'godina penzijskog staža' (st. 1) -/
  totalService : Nat
  /-- 'godina penzijskog staža kao službenici sudske policije i zatvorski policajci - stražari' (st. 2) -/
  officerService : Nat
  /-- Service as an officer is part of the whole. -/
  within : officerService ≤ totalService

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article }

/-- Čl. 54 st. 1 (quoted above). Conditions encoded: dismissed as surplus; up to 15 years of pensionable service, 15
included. Compliant: five monthly salaries. -/
def fiveSalaries : Norm Officer Nat :=
  { source := src "čl. 54 st. 1"
    enacted := 20100730
    scope := fun o => o.dismissedAsSurplus = true ∧ o.totalService ≤ 15
    deontic := .duty fun _ n => n = 5 }

/-- Čl. 54 st. 2 (quoted above). Conditions encoded: dismissed as surplus ('otpremnina iz stava 1.'); at least 15 years of
pensionable service as an officer or guard. Compliant: ten monthly salaries. -/
def tenSalaries : Norm Officer Nat :=
  { source := src "čl. 54 st. 2"
    enacted := 20100730
    scope := fun o => o.dismissedAsSurplus = true ∧ 15 ≤ o.officerService
    deontic := .duty fun _ n => n = 10 }

/-- An officer dismissed as surplus whose whole service, `n` years, was served as an officer. -/
def career (n : Nat) : Officer :=
  { dismissedAsSurplus := true, totalService := n, officerService := n, within := Nat.le_refl n }

theorem collide : Collide fiveSalaries tenSalaries (career 15) :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl 15⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl 15⟩,
    fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩

/-- The witness in words: a court police officer whose whole pensionable service is exactly 15 years, all of it as an
officer, is dismissed as surplus. 'Do 15 godina' gives five salaries, 'najmanje 15 godina' ten, and one severance is paid.
One act, neither paragraph narrower, no clause on priority. -/
theorem conflict : GenuineConflict fiveSalaries tenSalaries :=
  genuine_of_one_act collide rfl (t₁ := career 4) (t₂ := career 20)
    ⟨rfl, (by decide : 4 ≤ 15)⟩ (fun h => absurd (show 15 ≤ 4 from h.2) (by decide))
    ⟨rfl, (by decide : 15 ≤ 20)⟩ (fun h => absurd (show 20 ≤ 15 from h.2) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The collision is at exactly 15 years, all served as an officer, and nowhere else. -/
theorem only_at_fifteen (o : Officer) (h : Collide fiveSalaries tenSalaries o) :
    o.totalService = 15 ∧ o.officerService = 15 := by
  have h1 : o.totalService ≤ 15 := h.1.1.2
  have h2 : 15 ≤ o.officerService := h.2.1.1.2
  have h3 := o.within
  omega

/-- Control, the other reading: with 'do 15 godina' read as below 15 no officer is under both paragraphs. -/
theorem apart_if_exclusive (o : Officer) : ¬ (o.totalService < 15 ∧ 15 ≤ o.officerService) := by
  have h3 := o.within
  omega

end BihLaw.Findings.Bih1663
