import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1511 (rejected): fines for obstructing a cantonal inspector or not carrying out a measure in Zapadnohercegovački kanton: a legal person 2.000 to 15.000 KM, or 4.000 to 20.000 KM for insults, threats or force (Zakon o inspekcijama čl. 177, 177a) vs 3.000 to 15.000 KM (FBiH Zakon o inspekcijama čl. 165)

Formalized in MH-1063; decided as BIH-0887 (MH-831) and BIH-1458 (MH-1044). Cantonal law ("ZIŽ"): Narodne novine Županije
Zapadnohercegovačke 4/09, 12/25. Federal law ("ZI"): Službene novine Federacije BiH 73/14 with the judgment U-1/15 (19/17).

* ZIŽ čl. 177 st. 1: a legal person, 2.000 to 15.000 KM; st. 2, its responsible person, 500 to 2.000 KM. Čl. 177a (insults, threats or
  force against the inspector): 4.000 to 20.000 KM; st. 2, the responsible person, 1.000 to 5.000 KM. The gazette prints the upper
  amount of st. 1 as '20,000,00 KM', read as 20.000,00.
* ZI čl. 165 st. 1: a legal person, 3.000 to 15.000 KM; st. 2, its responsible person, 1.000 to 3.000 KM.

**Why the finding is rejected.** The candidate read each cantonal range as allowing a fine that the federal range forbids for the same
act: 2.500 KM or, with threats, 18.000 KM. The FBiH Zakon o prekršajima (63/14, 19/25), which applies to misdemeanours laid down by
federal and by cantonal laws (čl. 12 st. 1, čl. 15 st. 1), says otherwise:
* čl. 12 st. 3: the bodies 'mogu propisivati prekršajne kazne i zaštitne mjere samo za povrede propisa koje oni donose'. Both laws keep
  to it: the points name the articles of their own law. A company that does not let the inspector in breaches ZIŽ čl. 82 (čl. 177
  st. 1 tač. b) and, if part VII of the ZI binds the cantonal inspector, ZI čl. 98 st. 1 (čl. 165 st. 1 tač. 10): two misdemeanours.
* čl. 24 st. 1: 'Ukoliko okrivljeni jednom ili sa više radnji počini više prekršaja, novčana kazna utvrdit će se za svaki pojedini
  prekršaj, a onda će biti izrečena jedinstvena novčana kazna na osnovu tako utvrđenih novčanih kazni.' st. 2: the single fine is
  higher than each and not above their sum.
So a range bounds only the fine fixed for its own misdemeanour. The cantonal ranges allow nothing the federal one forbids
(`not_genuine`), and one decision honours both and the rule on concurrence (`honours_all`). If a court held instead that one
misdemeanour absorbs the other, for which the act has no rule, it would apply one range only. If part VII of the ZI binds federal
inspectors only, there is no federal misdemeanour at all. The result therefore does not depend on that question, which the other
findings of MH-1036 turn on.

The premise of the candidate, one fine bound by both ranges, would give a clash (`clash_if_one_fine`); that is not what the law asks.

Modelling choice: mitigation below the minimum (Zakon o prekršajima čl. 19) only widens what the court may do and is left out.
-/

namespace BihLaw.Findings.Bih1511

inductive Offender where
  | legalPerson
  /-- The responsible person in it. -/
  | responsiblePerson
  deriving DecidableEq, Repr

/-- An obstruction of a cantonal inspector's inspection, or a measure not carried out. -/
structure Breach where
  offender : Offender
  /-- The inspection was prevented or hindered by insults, threats or physical force (ZIŽ čl. 111, 177a). -/
  threatsOrForce : Bool
  deriving DecidableEq, Repr

/-- Whose provision was breached: of the federal law or of the cantonal one. -/
inductive Misdemeanour where
  | federal
  | cantonal
  deriving DecidableEq, Repr

/-- The court fixes a fine, in KM, for one misdemeanour (Zakon o prekršajima čl. 24 st. 1). -/
structure Fixing where
  misdemeanour : Misdemeanour
  amount : Nat
  deriving DecidableEq, Repr

/-- ZI čl. 165 st. 1, 2. -/
def federalRange : Offender → Nat → Prop
  | .legalPerson, x => 3000 ≤ x ∧ x ≤ 15000
  | .responsiblePerson, x => 1000 ≤ x ∧ x ≤ 3000

/-- ZIŽ čl. 177 st. 1, 2 (`false`) and čl. 177a (`true`). -/
def cantonalRange : Offender → Bool → Nat → Prop
  | .legalPerson, false, x => 2000 ≤ x ∧ x ≤ 15000
  | .legalPerson, true, x => 4000 ≤ x ∧ x ≤ 20000
  | .responsiblePerson, false, x => 500 ≤ x ∧ x ≤ 2000
  | .responsiblePerson, true, x => 1000 ≤ x ∧ x ≤ 5000

/-- ZIŽ čl. 177 and 177a, as the candidate read them: a permission to fix any fine of the range, for a breach of the ZIŽ (Zakon o
prekršajima čl. 12 st. 3). -/
def cantonal : Norm Breach Fixing :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o inspekcijama Županije Zapadnohercegovačke",
        gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article := "čl. 177 st. 1, 2, čl. 177a" }
    scope := fun _ => True
    deontic := .permission fun b f => f.misdemeanour = .cantonal ∧ cantonalRange b.offender b.threatsOrForce f.amount }

/-- ZI čl. 165 st. 1, 2: a fine fixed for a breach of the ZI lies in the range. -/
def federal : Norm Breach Fixing :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article := "čl. 165 st. 1, 2" }
    scope := fun _ => True
    deontic := .duty fun b f => f.misdemeanour = .federal → federalRange b.offender f.amount }

/-- The norms collide in no case. -/
theorem no_collision (b : Breach) : ¬ Collide cantonal federal b := by
  rintro ⟨_, _, f, ⟨hc, _⟩, hn⟩
  exact hn fun hf => Misdemeanour.noConfusion (hc.symm.trans hf)

/-- The rejection: each range bounds the fine for the breach of its own law. -/
theorem not_genuine : ¬ GenuineConflict cantonal federal :=
  fun ⟨b, h, _⟩ => no_collision b h

/-- Zakon o prekršajima čl. 24 st. 2, for two fines fixed and the single fine imposed. -/
def Concurrence (a b single : Nat) : Prop := a < single ∧ b < single ∧ single ≤ a + b

/-- One decision honours both ranges and the rule on concurrence, with cantonal fines outside the federal range: 2.500 and 18.000 KM for
the legal person, 700 and 4.000 KM for its responsible person. -/
theorem honours_all (o : Offender) (t : Bool) :
    ∃ c f single, cantonalRange o t c ∧ ¬ federalRange o c ∧ federalRange o f ∧ Concurrence c f single := by
  cases o <;> cases t
  · exact ⟨2500, 3000, 5000, by simp [cantonalRange], by simp [federalRange], by simp [federalRange], by simp [Concurrence]⟩
  · exact ⟨18000, 3000, 20000, by simp [cantonalRange], by simp [federalRange], by simp [federalRange], by simp [Concurrence]⟩
  · exact ⟨700, 1000, 1500, by simp [cantonalRange], by simp [federalRange], by simp [federalRange], by simp [Concurrence]⟩
  · exact ⟨4000, 1000, 4500, by simp [cantonalRange], by simp [federalRange], by simp [federalRange], by simp [Concurrence]⟩

/-- What the candidate assumed: were one fine bound by both ranges, 2.500 KM would be allowed by the one and not by the other. -/
theorem clash_if_one_fine : cantonalRange .legalPerson false 2500 ∧ ¬ federalRange .legalPerson 2500 := by
  simp [cantonalRange, federalRange]

end BihLaw.Findings.Bih1511
