import BihLaw.Defects

/-!
# BIH-2154, cross-check (MH-1944)

Second formalization, written from čl. 2, 3, 12 and 30 without the first module.

**The reading.** Čl. 3 st. 1 builds the younger juvenile on the word 'maloljetnik', and čl. 2 st. 3 fixes that word for
the rest of the law ('u daljnjem tekstu: maloljetnik'): a child of 16 to 18 at the time of the offence. Both conditions
speak of the same moment and bind the same person ('maloljetnik koji je …'), so they are joined, not alternatives.
Čl. 12 tač. b has a wider 'maloljetnik' without an age, but čl. 12 gives its meanings only 'osim ako ovim zakonom nije
drugačije određeno', and čl. 2 st. 3 determines otherwise (`live_by_art12` is the reading not taken).
The number 16 in čl. 2 st. 3 is most likely a slip for 14 (`live_if_fourteen`); the text stands so in the register
and in the Parliament's text (`meta.json` of the act).
-/

namespace BihLaw.Findings.Bih2154CrossCheck

open BihLaw

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20",
    article := article }

/-- The person who committed the offence. Ages in completed years. -/
structure Offender where
  ageAtOffence : Nat
  /-- čl. 12 tač. b: a child or young person who may be treated otherwise than adults for the offence -/
  treatedApart : Bool

/-- Čl. 2 st. 1: "Dijete je … svaka osoba koja nije navršila 18 godina života", here at the time of the offence. -/
def Child (o : Offender) : Prop := o.ageAtOffence < 18

/-- Čl. 2 st. 3: "Maloljetnik je dijete koje je u vrijeme izvršenja krivičnog djela navršilo 16 godina a nije navršilo
18 godina života (u daljnjem tekstu: maloljetnik)". -/
def Juvenile (o : Offender) : Prop := Child o ∧ 16 ≤ o.ageAtOffence ∧ o.ageAtOffence < 18

/-- Čl. 3 st. 1: "Mlađi maloljetnik je maloljetnik koji je u vrijeme izvršenja krivičnog djela navršio 14 a nije
navršio 16 godina života", for a given meaning of 'maloljetnik'. -/
def Younger (juvenile : Offender → Prop) (o : Offender) : Prop :=
  juvenile o ∧ 14 ≤ o.ageAtOffence ∧ o.ageAtOffence < 16

inductive Sanction where
  | educationalMeasure
  | juvenilePrison
  | securityMeasure
  deriving DecidableEq

/-- Čl. 30 st. 2: "Prema mlađem maloljetniku mogu se izreći samo odgojne mjere". The security measures of st. 3 are left
to every juvenile; they do not touch the rule's conditions. -/
def onlyEducational (juvenile : Offender → Prop) : Norm Offender Sanction :=
  { source := source "čl. 30 st. 2"
    scope := Younger juvenile
    deontic := .duty fun _ c => c ≠ .juvenilePrison }

/-- No one had both turned 16 and not turned 16 at the time of the offence. -/
theorem defect : DeadRule (onlyEducational Juvenile) := by
  intro o ⟨⟨_, h16, _⟩, _, hlt⟩
  exact Nat.not_lt.2 h16 hlt

/-! ## Controls -/

/-- With 14 in čl. 2 st. 3 the rule has cases. -/
theorem live_if_fourteen :
    ¬ DeadRule (onlyEducational fun o => Child o ∧ 14 ≤ o.ageAtOffence ∧ o.ageAtOffence < 18) :=
  not_deadRule_of_scope (s := ⟨15, true⟩) (by simp [onlyEducational, Younger, Child])

/-- With 'maloljetnik' taken from čl. 12 tač. b, against that article's own reservation, it has cases too. -/
theorem live_by_art12 : ¬ DeadRule (onlyEducational fun o => o.treatedApart = true) :=
  not_deadRule_of_scope (s := ⟨15, true⟩) (by simp [onlyEducational, Younger])

end BihLaw.Findings.Bih2154CrossCheck
