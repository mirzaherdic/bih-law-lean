import BihLaw.Defects

/-!
# BIH-2133: the amount of the care allowance fixed for 'osobe iz prethodnog stava', the persons who cannot have it (Kanton Sarajevo social protection law čl. 27 st. 3)

Formalized in MH-1576. Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (38/14 consolidated, amendments to 13/25
applied in `corpus/`), čl. 27:
* st. 1: 'Osobe iz člana 26. stav 1. Federalnog zakona ostvaruju pravo na novčanu naknadu za pomoć i njegu od strane druge osobe, pod uvjetom da im
  ukupni prihodi po članu domaćinstva … mjesečno ne prelazi iznos 40% prosječne plaće.'
* st. 2 (38/16 čl. 8): 'Pravo na novčanu naknadu za pomoć i njegu od strane druge osobe ne mogu ostvariti osobe koje su smještene u ustanove
  socijalne zaštite.'
* st. 3: 'Za osobe iz prethodnog stava visina novčane naknade utvrđuje se u iznosu 15% prosječne plaće.'

In 38/14 st. 2 read 'Potrebu za pomoć i njegu od strane druge osobe za stare i nemoćne osobe iz stava 1. ovog člana utvrđuje Stručna institucija.', so
the persons of the preceding paragraph were those of st. 1. 38/16 replaced st. 2 and left st. 3.

**Reading.** 'Osobe iz prethodnog stava' are the persons st. 2 names. 'Visina novčane naknade' is the amount of an allowance the person has: an amount is
fixed only where there is a right to it. Read as asking only that the person be placed, st. 3 would have cases (`live_without_right`), but would then set
an amount for a right st. 2 denies: a contradiction with st. 2 in place of a dead rule. Read by its sense as st. 1, it is live (`repaired_live`).
-/

namespace BihLaw.Findings.Bih2133

open BihLaw

/-- A person and the care allowance of čl. 27. Only a right the article grants is a situation of the act. -/
structure Person where
  /-- a person of čl. 26 st. 1 of the federal law: over 65, old and infirm, in need of care by another -/
  oldAndInfirm : Bool
  /-- income per household member not over 40 % of the average pay (st. 1) -/
  incomeWithin : Bool
  /-- placed in an institution of social protection (st. 2) -/
  placed : Bool
  /-- has the right to the allowance -/
  hasRight : Bool
  /-- st. 1 grants the right and st. 2 bars it -/
  lawful : hasRight = true → oldAndInfirm = true ∧ incomeWithin = true ∧ placed = false

def src : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article := "čl. 27 st. 3" }

/-- Čl. 27 st. 3 (quoted above). Conditions, both of one person: named by the preceding paragraph (placed in an institution), and an allowance whose
amount is to be fixed. Conduct: the amount as a percentage of the average pay. -/
def amount : Norm Person Nat :=
  { source := src
    scope := fun p => p.placed = true ∧ p.hasRight = true
    deontic := .duty fun _ percent => percent = 15 }

/-- A person of st. 2 has no allowance, so there is never an amount for st. 3 to fix. -/
theorem defect : DeadRule amount := by
  intro p ⟨hp, hr⟩
  exact Bool.false_ne_true ((p.lawful hr).2.2.symm.trans hp)

/-- An old and infirm person at home, with a low income. -/
def atHome : Person := ⟨true, true, false, true, fun _ => ⟨rfl, rfl, rfl⟩⟩

/-- Control: with 'osobe iz stava 1.' the rule has cases. -/
theorem repaired_live :
    ¬ DeadRule { amount with scope := fun p => p.oldAndInfirm = true ∧ p.incomeWithin = true ∧ p.hasRight = true } :=
  not_deadRule_of_scope (s := atHome) ⟨rfl, rfl, rfl⟩

/-- The reading not taken: placement alone, without a right to the allowance. -/
theorem live_without_right : ¬ DeadRule { amount with scope := fun p => p.placed = true } :=
  not_deadRule_of_scope (s := ⟨true, true, true, false, fun h => Bool.noConfusion h⟩) rfl

end BihLaw.Findings.Bih2133
