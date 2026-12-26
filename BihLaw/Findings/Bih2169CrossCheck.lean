import BihLaw.Defects

/-!
# BIH-2169, cross-check (MH-1943)

Second formalization, written from the text of čl. 2 st. 4, 4 st. 1, 21, 61 st. 5 and of the articles of chapter XXXIII
without the first module.

**The reading.** "krivična djela protiv oružanih snaga Federacije" is the title of chapter XXXIII (čl. 399 to 418),
word for word, and the act names groups of offences by their chapters elsewhere too (čl. 13 st. 1 a, čl. 43a st. 4,
čl. 49 st. 2, čl. 78a). 42/10 čl. 69 deleted all the articles of the chapter and left čl. 61 st. 5.
-/

namespace BihLaw.Findings.Bih2169CrossCheck

open BihLaw

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25",
    article := article }

/-- The text of the act: before and after 42/10. -/
inductive Version where
  | before42_10
  | consolidated
  deriving DecidableEq

/-- What the offender is sentenced for: an article of the act's special part, or an offence laid down by another law of
the Federation or a canton (čl. 2 st. 1), which stands in no chapter of this act. -/
inductive Offence where
  | article (number : Nat)
  | otherLaw

/-- "Krivična djela protiv oružanih snaga Federacije": chapter XXXIII, čl. 399 to 418. -/
def Offence.AgainstArmedForces : Offence → Prop
  | .article n => 399 ≤ n ∧ n ≤ 418
  | .otherLaw => False

/-- The offence is laid down by law. Čl. 21: "Krivično djelo jeste protupravno djelo koje je zakonom propisano kao
krivično djelo, čija su obilježja propisana zakonom i za koje je zakonom propisana krivičnopravna sankcija." 42/10
čl. 69 deleted čl. 399 to 418: in the consolidated text they lay down nothing. -/
def Offence.LaidDown : Version → Offence → Prop
  | .before42_10, .article n => 149 ≤ n ∧ n ≤ 418
  | .consolidated, .article n => 149 ≤ n ∧ n ≤ 418 ∧ ¬ (399 ≤ n ∧ n ≤ 418)
  | _, .otherLaw => True

/-- An offender before the court. -/
structure Case where
  /-- čl. 2 st. 4: a professional soldier, or a member of the reserve while on duty, in the Armed Forces of BiH -/
  military : Bool
  offence : Offence

inductive Sanction where
  | admonition
  | other
  deriving DecidableEq

/-- Čl. 61 st. 5: "Sudska se opomena ne može izreći vojnim osobama za krivična djela protiv oružanih snaga
Federacije." Three conditions, all needed: a military person, an offence of that chapter, and that it is an offence. -/
def ban (v : Version) : Norm Case Sanction :=
  { source := source "čl. 61 st. 5"
    scope := fun s => s.military = true ∧ s.offence.AgainstArmedForces ∧ s.offence.LaidDown v
    deontic := .duty fun _ c => c ≠ .admonition }

/-- No offence is both in chapter XXXIII and laid down by the act as it stands. -/
theorem defect : DeadRule (ban .consolidated) := by
  intro ⟨m, o⟩ ⟨_, hc, hl⟩
  cases o with
  | article n => exact hl.2.2 hc
  | otherLaw => exact hc

/-- Control: before 42/10 the rule had cases (a soldier who refuses an order, čl. 399). -/
theorem live_before : ¬ DeadRule (ban .before42_10) :=
  not_deadRule_of_scope (s := ⟨true, .article 399⟩)
    (by simp [ban, Offence.AgainstArmedForces, Offence.LaidDown])


end BihLaw.Findings.Bih2169CrossCheck
