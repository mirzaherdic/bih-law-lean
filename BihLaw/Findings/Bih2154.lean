import BihLaw.Defects

/-!
# BIH-2154: the rule on the younger juvenile has no one to apply to (FBiH law on children and juveniles in criminal proceedings čl. 30 st. 2)

Formalized in MH-1606. Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku (7/14, 74/20):
* čl. 30 st. 2: 'Prema mlađem maloljetniku mogu se izreći samo odgojne mjere, …'
* čl. 3 st. 1: 'Mlađi maloljetnik je maloljetnik koji je u vrijeme izvršenja krivičnog djela navršio 14 a nije navršio 16 godina života.'
* čl. 2 st. 3: 'Maloljetnik je dijete koje je u vrijeme izvršenja krivičnog djela navršilo 16 godina a nije navršilo 18 godina života (u daljnjem
  tekstu: maloljetnik) …'

**Reading.** 'Maloljetnik' in čl. 3 st. 1 is the term čl. 2 st. 3 has just fixed for the rest of the law. Čl. 12 b) gives a wider meaning ('dijete ili
mlada osoba sa kojom se … može postupati na način koji se razlikuje …'), but only 'osim ako ovim zakonom nije drugačije određeno'. With that meaning the
rule is live (`live_with_wide_term`), as it is with 14 in place of 16 in čl. 2 st. 3 (`repaired_live`).

'Dijete' in čl. 2 st. 3 is left out of the conditions: the age bounds alone empty the category, whichever sense of the word is taken (BIH-2155).
-/

namespace BihLaw.Findings.Bih2154

open BihLaw

/-- A person who committed an offence. -/
structure Offender where
  /-- completed years of age 'u vrijeme izvršenja krivičnog djela' -/
  ageAtOffence : Nat

/-- What the court imposes. -/
inductive Sanction where
  | educationalMeasure
  | juvenilePrison
  | securityMeasure
  deriving DecidableEq

def src : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20", article := "čl. 30 st. 2" }

/-- Čl. 2 st. 3: had turned 16 and not 18 at the time of the offence. -/
def Juvenile (p : Offender) : Prop := 16 ≤ p.ageAtOffence ∧ p.ageAtOffence < 18

/-- Čl. 3 st. 1, given a meaning of 'maloljetnik': a 'maloljetnik' who had turned 14 and not 16 at that time. -/
def YoungerJuvenile (juvenile : Offender → Prop) (p : Offender) : Prop :=
  juvenile p ∧ 14 ≤ p.ageAtOffence ∧ p.ageAtOffence < 16

/-- Čl. 30 st. 2, first half (quoted above). Its one condition is that the person is a younger juvenile; only educational measures may be imposed. -/
def onlyMeasures : Norm Offender Sanction :=
  { source := src
    scope := YoungerJuvenile Juvenile
    deontic := .duty fun _ c => c = .educationalMeasure }

/-- No one had both turned 16 (čl. 2 st. 3) and not turned 16 (čl. 3 st. 1) when the offence was committed. -/
theorem defect : DeadRule onlyMeasures := by
  intro p ⟨⟨h16, _⟩, _, hlt⟩
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hlt h16)

/-- Control: with 14 in place of 16 in čl. 2 st. 3 the rule governs an offender of 15. -/
theorem repaired_live :
    ¬ DeadRule { onlyMeasures with
      scope := YoungerJuvenile fun p => 14 ≤ p.ageAtOffence ∧ p.ageAtOffence < 18 } :=
  not_deadRule_of_scope (s := ⟨15⟩) ⟨⟨by decide, by decide⟩, by decide, by decide⟩

/-- The reading not taken: 'maloljetnik' in the sense of čl. 12 b), here any offender under 21 (čl. 12 d): 'mladi' has no fixed bound). -/
theorem live_with_wide_term :
    ¬ DeadRule { onlyMeasures with scope := YoungerJuvenile fun p => p.ageAtOffence < 21 } :=
  not_deadRule_of_scope (s := ⟨15⟩) ⟨by decide, by decide, by decide⟩

end BihLaw.Findings.Bih2154
