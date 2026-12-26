import BihLaw.Defects

/-!
# BIH-2509: a fine for not charging in 'Dječja nedjelja' the amount 'utvrđen odlukom Vlade Federacije u skladu s članom 33.' (FBiH law on material support to families with children čl. 44 st. 1), where čl. 33 sets the amounts itself and gives the Government nothing to decide

Formalized in MH-1867. Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine ("the Law"): Službene novine Federacije
BiH 52/22, 58/24, which touched neither article.

* čl. 44 st. 1: 'Novčanom kaznom od 10.000,00 do 15.000,00 KM kaznit će se za prekršaj pravno lice ako za vrijeme "Dječje nedjelje" ne naplaćuje novčani
  iznos utvrđen odlukom Vlade Federacije u skladu s članom 33. ovoga zakona.' St. 2 fines the responsible person for the same misdemeanour.
* čl. 33 st. 1: 'Za "Dječju nedjelju" tokom cijelog mjeseca oktobra naplaćivat će se novčani iznosi u visini od: a) 1% na prodatu voznu kartu …', and
  so for items b to d. St. 2: when the money is paid in.
* čl. 34: the way of charging is for the cantonal minister of finance; čl. 35 st. 2: the use of the money, for the cantonal minister of child protection.
  The Government is named nowhere else in the Law.

**The reading.** 'utvrđen odlukom Vlade … u skladu s članom 33.' asks for an amount that a decision of the Government set, and that čl. 33 lets it set.
Čl. 33 leaves no amount to be set: the Law has set them all. For reading the item by its words: 'Niko ne može biti kažnjen za prekršaj … ako radnja … nije
bila zakonom, ili na zakonu osnovanom propisu određena kao prekršaj' (Zakon o prekršajima, 63/14, 19/25, čl. 4), so an element cannot be dropped
against the accused. Not taken, and the rule would have cases on either (the finding rests on the reading):
* the words on the decision are a slip and the amounts of čl. 33 are meant (`live_if_slip`);
* 'u skladu s' asks only that a decision not contradict čl. 33, so one that repeated its 1 % without a power to set it would do (`live_if_repeated`).
  Such a decision would set nothing: the amount would be owed by čl. 33 with or without it.

The items of čl. 33 are not told apart: none names a decision.
-/

namespace BihLaw.Findings.Bih2509

open BihLaw

/-- Who set an amount to be charged. -/
inductive Setter where
  /-- čl. 33 st. 1 -/
  | theLaw
  /-- a decision of the Government of the Federation -/
  | government
  deriving DecidableEq, Repr

/-- To whom čl. 33 leaves the setting of an amount: to nobody but the Law itself. -/
def Article33LeavesTo : Setter → Prop
  | .theLaw => True
  | .government => False

/-- An amount that was not charged. -/
structure Omission where
  legalPerson : Bool
  /-- 'za vrijeme "Dječje nedjelje"', the first week of October (čl. 32 st. 1) -/
  duringWeek : Bool
  /-- the sale or service is one of čl. 33 st. 1, and the amount was not charged -/
  notCharged : Bool
  setter : Setter
  /-- the amount is that of čl. 33 st. 1, 1 % -/
  asInArticle33 : Bool
  deriving Repr

/-- čl. 44 st. 1 with `A` for the amount the item means. Conditions encoded: a legal person, in the week, did not charge the amount, and the amount
is the one meant. No exception is written elsewhere. Conduct: whether it is fined. -/
def itemWith (A : Omission → Prop) : Norm Omission Bool :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 52/22, 58/24", article := "čl. 44 st. 1" }
    enacted := 20220709
    scope := fun o => o.legalPerson = true ∧ o.duringWeek = true ∧ o.notCharged = true ∧ A o
    deontic := .duty fun _ fined => fined = true }

/-- The item as written: set by a decision of the Government, in accordance with čl. 33, that is, where čl. 33 leaves it to the Government. -/
def item : Norm Omission Bool :=
  itemWith fun o => o.setter = .government ∧ Article33LeavesTo o.setter

/-- Čl. 33 leaves the Government no amount to set, so none is set by its decision in accordance with čl. 33. -/
theorem defect : DeadRule item := by
  intro o ⟨_, _, _, hg, h33⟩
  rw [hg] at h33
  exact h33

/-- A cinema that does not add the 1 % in the first week of October. -/
def cinema (s : Setter) : Omission := ⟨true, true, true, s, true⟩

/-- Control, also the item repaired: a fine for not charging the amount set in čl. 33 has cases. -/
theorem live_if_slip : ¬ DeadRule (itemWith fun o => Article33LeavesTo o.setter ∧ o.asInArticle33 = true) :=
  not_deadRule_of_scope (s := cinema .theLaw) ⟨rfl, rfl, rfl, trivial, rfl⟩

/-- Control: if a decision that repeats the amounts of čl. 33 without a power to set them were enough, the item would have cases. -/
theorem live_if_repeated : ¬ DeadRule (itemWith fun o => o.setter = .government ∧ o.asInArticle33 = true) :=
  not_deadRule_of_scope (s := cinema .government) ⟨rfl, rfl, rfl, rfl, rfl⟩

end BihLaw.Findings.Bih2509
