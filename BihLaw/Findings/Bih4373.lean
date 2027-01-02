import BihLaw.Defects

/-!
# BIH-4373: a fine for not charging in 'Dječija nedjelja' the amount 'utvrđen odlukom Vlade Federacije Bosne i Hercegovine, u skladu s članom 160. ovoga zakona', an article deleted by 9/22

`dead_rule`. Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom ("the Law"): 10/05 (consolidated text), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26. Formalized in MH-3778.
The amending law 2/06 was not found: čl. 186 is read as the 10/05 text has it. The deletion was reread in 9/22.

* Čl. 186 st. 1: 'Novčanom kaznom u iznosu od 1.000,00 do 3.000,00 KM kaznit će se za prekršaj preduzeće, odnosno drugo pravno lice, odnosno poslodavac ako za vrijeme "Dječije nedjelje" ne naplaćuje novčani iznos utvrđen odlukom
  Vlade Federacije Bosne i Hercegovine, u skladu s članom 160. ovoga zakona.' St. 2, first sentence: 'Za prekršaj iz stava 1. ovoga člana kaznit će se i odgovorno lice u privrednom društvu …'
* 9/22 čl. 1: 'članovi 140. do 149. te 151. do 160. brišu se', in force since 18 October 2022. The articles were not renumbered.
* 9/22 čl. 5: 'Na sve što nije regulisano ovim zakonom primjenjivat će se odredbe Zakona o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine.' Čl. 33 st. 1 of that law (52/22) sets the amounts itself, 1 % on
  tickets, parcels and recordings, and names no decision of the Government.
* FBiH Zakon o prekršajima čl. 4: nobody is punished for a misdemeanour if the act was not laid down as one before it was done. So no element of the item is dropped against the accused.

**The reading.** The amount must be set by a decision of the Government, and čl. 160 must leave it to the Government. A deleted article leaves nothing to anybody.

**It does not depend on the clause of 9/22 čl. 5.** If čl. 160 is replaced in thought by federal čl. 33, the item is as dead (`dead_by_federal_article`), for the reason of BIH-2509.

Not taken, and the item has cases on each: the amounts of federal čl. 33 are meant and the words on the decision are a slip (`live_if_federal_amounts`); a decision the Government adopted before the deletion still counts (`live_if_old_decision`).

Modelling choices. A situation is something not charged since 18 October 2022. A provision is the list of those to whom it leaves an amount to set.
-/

namespace BihLaw.Findings.Bih4373

open BihLaw

/-- Who set an amount. -/
inductive Setter where
  /-- a law, by its own words -/
  | law
  /-- a decision of the Government of the Federation -/
  | government
  deriving DecidableEq, Repr

inductive Offender where
  | enterprise
  | otherLegalPerson
  | employer
  | someoneElse
  deriving DecidableEq, Repr

/-- An amount not charged since 18 October 2022. -/
structure Omission where
  offender : Offender
  /-- 'za vrijeme "Dječije nedjelje"' (first week of October, federal law čl. 32 st. 1) -/
  duringWeek : Bool
  notCharged : Bool
  setter : Setter
  /-- a decision adopted while čl. 160 was in force -/
  setBeforeDeletion : Bool
  deriving DecidableEq, Repr

/-- A provision on the amounts, as the list of those who set them under it. -/
abbrev Provision := List Setter

/-- Čl. 160 since 18 October 2022: '(brisano)'. -/
def article160 : Provision := []

/-- FBiH 52/22 čl. 33 st. 1 sets the amounts itself. -/
def federalArticle33 : Provision := [.law]

/-- A provision that leaves the amount to the Government, for the repaired item. -/
def leftToGovernment : Provision := [.government]

def source (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26"
    article := article }

/-- Čl. 186 st. 1, with `A` for the amount it means. Conditions: an enterprise, another legal person or an employer; in the week; the amount was not charged; and it is the one meant. No exception is written elsewhere. Conduct: whether a fine is imposed. -/
def itemWith (A : Omission → Prop) : Norm Omission Bool :=
  { source := source "čl. 186 st. 1"
    scope := fun o => o.offender ≠ .someoneElse ∧ o.duringWeek = true ∧ o.notCharged = true ∧ A o
    deontic := .duty fun _ fined => fined = true }

/-- The item as written, with the provision it cites: set by a decision of the Government, to which that provision leaves it. -/
def item (p : Provision) : Norm Omission Bool :=
  itemWith fun o => o.setter = .government ∧ o.setter ∈ p

/-- **The defect.** The deleted article leaves no amount to the Government, so none is set by its decision in accordance with that article. -/
theorem defect : DeadRule (item article160) :=
  fun _ ⟨_, _, _, _, h⟩ => nomatch h

/-- The same if čl. 33 of the federal law is read in the place of čl. 160: it leaves the Government nothing to set. -/
theorem dead_by_federal_article : DeadRule (item federalArticle33) := by
  intro o ⟨_, _, _, hg, h⟩
  rw [hg] at h
  exact absurd h (by decide)

/-- Čl. 186 st. 2, first sentence: the responsible person is fined 'za prekršaj iz stava 1.'. -/
def responsiblePerson (p : Provision) : Norm Omission Bool :=
  { source := source "čl. 186 st. 2"
    scope := (item p).scope
    deontic := .duty fun _ fined => fined = true }

/-- It falls with st. 1. -/
theorem defect_st2 : DeadRule (responsiblePerson article160) := defect

/-! ## Controls -/

/-- A carrier that adds nothing to its tickets in the first week of October. -/
def carrier (s : Setter) : Omission := ⟨.enterprise, true, true, s, true⟩

/-- Repaired: with a provision that leaves the amount to the Government the item has cases. -/
theorem repaired_live : ¬ DeadRule (item leftToGovernment) :=
  not_deadRule_of_scope (s := carrier .government) ⟨by decide, rfl, rfl, rfl, by decide⟩

/-- If the amounts of federal čl. 33 were meant and the decision were a slip, the item would have cases. -/
theorem live_if_federal_amounts : ¬ DeadRule (itemWith fun o => o.setter ∈ federalArticle33) :=
  not_deadRule_of_scope (s := carrier .law) ⟨by decide, rfl, rfl, by decide⟩

/-- If a decision from before the deletion still counted, the item would have cases. None was found. -/
theorem live_if_old_decision : ¬ DeadRule (itemWith fun o => o.setter = .government ∧ o.setBeforeDeletion = true) :=
  not_deadRule_of_scope (s := carrier .government) ⟨by decide, rfl, rfl, rfl, rfl⟩

end BihLaw.Findings.Bih4373
