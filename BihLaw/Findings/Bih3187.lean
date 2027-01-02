import BihLaw.Defeasible

/-!
# BIH-3187: decision appointing a judge or prosecutor: printed in the official gazette without its reasons (Poslovnik VSTV čl. 62 st. 3) vs published there as the decision that must contain them (Zakon o VSTV čl. 44 st. 1, 45 st. 3)

Formalized in MH-2197.

* Poslovnik čl. 62 st. 3: 'Rješenje o imenovanju bez obrazloženja objavljuje se u „Službenom glasniku BiH” …' St. 4: 'Rješenje o imenovanju sa obrazloženjem objavljuje se na internet stranici Vijeća'.
* Zakon o VSTV čl. 44 st. 1: 'Odluku o imenovanju kandidata na funkciju sudije ili tužioca Vijeće donosi u obliku rješenja koje obavezno sadrži obrazloženje o primjeni kriterija iz člana 43. ovog zakona i ono se objavljuje u skladu s
  članom 45. ovog zakona kao i na internetskoj stranici vijeća.' Čl. 45 st. 3: 'Odluka o imenovanju objavljuje se u "Službenom glasniku BiH".'

**'Ono'.** The pronoun is neuter. 'Odluka' is feminine, so 'ono' is either the 'rješenje koje obavezno sadrži obrazloženje' or the 'obrazloženje' itself. Either way the thing published under čl. 45, in the gazette, has the reasons in it.
One clause orders the same thing published in both places ('u skladu s članom 45. … kao i na internetskoj stranici'), so the law does not separate a short text for the gazette from a full one for the website.
The reading not taken: čl. 45 st. 3, older than the present čl. 44 st. 1 (63/23), speaks of the 'odluka' only, and an extract in the gazette is enough. Then nothing collides (`apart_if_extract_enough`).

**Conduct.** What the gazette prints as the decision. 'Bez obrazloženja' is read as the form in which the decision is printed, not as a minimum: a gazette text with the reasons is not that form.

**Priority.** The rules of procedure are a bylaw adopted under the law (čl. 16, 35 and 62 of the law). *Lex superior* names the law as the norm to apply (`law_prevails`) and does not settle the collision
(`unsettled_of_rank_ne`). Neither article gives way to the other.
-/

namespace BihLaw.Findings.Bih3187

open BihLaw

def rules (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26",
    article }

def lawOnCouncil (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- A decision of the Council. -/
structure Decision where
  /-- it appoints a candidate to the office of a judge or prosecutor -/
  appoints : Bool
  deriving DecidableEq, Repr

/-- What the official gazette prints. -/
inductive GazetteText where
  | nothing
  | withoutReasons
  | withReasons
  deriving DecidableEq, Repr

/-- Čl. 62 st. 3 (quoted above). Condition: a decision on an appointment. Compliant: the gazette prints it without the reasons. -/
def printedWithoutReasons : Norm Decision GazetteText :=
  { source := rules "čl. 62 st. 3"
    scope := fun d => d.appoints = true
    deontic := .duty fun _ c => c = .withoutReasons }

/-- Čl. 44 st. 1 with čl. 45 st. 3 (quoted above). Condition: a decision on the appointment of a judge or prosecutor. Compliant: the gazette prints the decision with the reasons it must contain. -/
def printedWithReasons : Norm Decision GazetteText :=
  { source := lawOnCouncil "čl. 44 st. 1; čl. 45 st. 3"
    scope := fun d => d.appoints = true
    deontic := .duty fun _ c => c = .withReasons }

def appointment : Decision := { appoints := true }

theorem rules_apply : printedWithoutReasons.applies appointment := Norm.applies_of_no_exceptions rfl rfl
theorem law_applies : printedWithReasons.applies appointment := Norm.applies_of_no_exceptions rfl rfl

/-- Witness: any appointment of a judge. The gazette text either has the reasons or does not. -/
theorem conflict : GenuineConflict printedWithoutReasons printedWithReasons :=
  ⟨appointment, ⟨rules_apply, law_applies, fun _ ⟨h1, h2⟩ => GazetteText.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails printedWithReasons printedWithoutReasons appointment :=
  (superior_beats_posterior (a := printedWithReasons) (b := printedWithoutReasons) rfl (by decide) (fun h => h) (fun h => h) law_applies rules_apply).2

/-- The law on the reading not taken: any publication of the decision in the gazette is enough. -/
def printedInAnyForm : Norm Decision GazetteText :=
  { printedWithReasons with deontic := .duty fun _ c => c ≠ .nothing }

/-- Control: on that reading nothing collides. -/
theorem apart_if_extract_enough (d : Decision) : ¬ Collide printedWithoutReasons printedInAnyForm d :=
  fun ⟨_, _, h⟩ => h .withoutReasons ⟨rfl, fun e => GazetteText.noConfusion e⟩

end BihLaw.Findings.Bih3187
