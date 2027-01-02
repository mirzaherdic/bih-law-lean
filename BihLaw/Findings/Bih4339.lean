import BihLaw.Defects
import BihLaw.Findings.Bih4335

/-!
# BIH-4339: a fine for not charging in 'Dječija nedjelja' the amounts 'utvrđene odlukom Vlade Federacije BiH u skladu sa članom 95. Federalnog zakona' (Zeničko-dobojski kanton, Zakon o socijalnoj zaštiti čl. 140 st. 1), where čl. 95 no longer applies and the later federal law sets the amounts itself

Formalized in MH-3748, decided like BIH-2509 (the federal fine with the same words).

* čl. 140 st. 1 (4/25, official consolidated text): 'Novčanom kaznom od 500,00 KM do 1.000,00 KM kaznit će se za prekršaj poslodavac - pravno lice odnosno poslodavac – fizičko lice ako za vrijeme „Dječije nedjelje“ ne naplaćuje i ne uplaćuje novčane iznose utvrđene
  odlukom Vlade Federacije BiH u skladu sa članom 95. Federalnog zakona, članom 111. stav (2) i članom 113. stav (1) ovog Zakona.'
* čl. 111 st. 2: amounts are charged 'na način određen ovim i Federalnim zakonom'. Čl. 113 st. 1: 'Naplaćene novčane iznose utvrđene Odlukom Vlade Federacije Bosne i Hercegovine … dužna su uplatiti'. Neither sets an amount or lets anybody set one.
* FBiH Zakon o materijalnoj podršci porodicama s djecom (52/22, 58/24) čl. 49: 'Danom početka primjene ovoga zakona prestaje primjena odredbi iz čl. 87-96. Zakona o osnovama socijalne zaštite …' (36/99, the 'Federalni zakon' of the cantonal law). It applies
  since three months after its entry into force (čl. 50), so since October 2022.
* its čl. 33 st. 1: 'Za "Dječju nedjelju" tokom cijelog mjeseca oktobra naplaćivat će se novčani iznosi u visini od: a) 1% …'. No decision of the Government is provided for.

**The situation type** holds omissions in a 'Dječija nedjelja' from 2023 on. For earlier years the item had cases if the Government had made its decision; a rule that has lost all its cases is dead as the law now stands.

**The reading**, as for BIH-2509: the amount must be one that a decision of the Government set and that čl. 95 lets it set. An element of an offence cannot be dropped against the accused (Zakon o prekršajima, 63/14, 19/25, čl. 4). Not taken, and the rule would have
cases on any of them:
* the words are a slip and the amounts of the federal law in force are meant (`live_if_slip`);
* a decision made under čl. 95 before October 2022 still sets the amounts (`live_if_old_decision_survives`). Its basis no longer applies and the Law has set the amounts itself. What čl. 95 said is not in `corpus/`, and no such decision has been found.
-/

namespace BihLaw.Findings.Bih4339

open BihLaw

/-- Who set the amount that was due. -/
inductive Setter where
  /-- 52/22 čl. 33 st. 1 -/
  | federalLaw
  /-- a decision of the Government of the Federation -/
  | government
  deriving DecidableEq, Repr

/-- The provisions that could let somebody set an amount. -/
inductive LegalBasis where
  /-- 36/99 čl. 95 -/
  | article95
  /-- 52/22 čl. 33 -/
  | article33
  deriving DecidableEq, Repr

/-- What applies in and after 2023: 52/22 čl. 49 ended the application of 36/99 čl. 87 to 96. -/
def InApplication : LegalBasis → Prop
  | .article95 => False
  | .article33 => True

/-- An amount not charged and not paid in, in a 'Dječija nedjelja' from 2023 on. -/
structure Omission where
  /-- an employer, a legal or a natural person -/
  employer : Bool
  /-- 'za vrijeme „Dječije nedjelje“', the first week of October (čl. 111 st. 1) -/
  duringWeek : Bool
  /-- 'ne naplaćuje i ne uplaćuje' -/
  notChargedNorPaid : Bool
  setter : Setter
  basis : LegalBasis
  deriving Repr

/-- Čl. 140 st. 1 with `A` for the amount the item means. Conduct: whether the employer is fined. -/
def itemWith (A : Omission → Prop) : Norm Omission Bool :=
  { source := Bih4335.cantonalSource "čl. 140 st. 1"
    scope := fun o => o.employer = true ∧ o.duringWeek = true ∧ o.notChargedNorPaid = true ∧ A o
    deontic := .duty fun _ fined => fined = true }

/-- The item as written: set by a decision of the Government in accordance with čl. 95, that is, on a čl. 95 that applies. -/
def item : Norm Omission Bool :=
  itemWith fun o => o.setter = .government ∧ o.basis = .article95 ∧ InApplication o.basis

/-- Čl. 95 no longer applies, so no amount due is set by a decision in accordance with it. -/
theorem defect : DeadRule item := by
  intro o ⟨_, _, _, _, hb, ha⟩
  rw [hb] at ha
  exact ha

/-- Control, also the item repaired: a fine for not charging the amounts of the federal law in force has cases. -/
theorem live_if_slip : ¬ DeadRule (itemWith fun o => o.setter = .federalLaw ∧ InApplication o.basis) :=
  not_deadRule_of_scope (s := ⟨true, true, true, .federalLaw, .article33⟩) ⟨rfl, rfl, rfl, rfl, trivial⟩

/-- Control: if a decision made under čl. 95 while it applied still set the amounts, the item would have cases. -/
theorem live_if_old_decision_survives : ¬ DeadRule (itemWith fun o => o.setter = .government ∧ o.basis = .article95) :=
  not_deadRule_of_scope (s := ⟨true, true, true, .government, .article95⟩) ⟨rfl, rfl, rfl, rfl, rfl⟩

end BihLaw.Findings.Bih4339
