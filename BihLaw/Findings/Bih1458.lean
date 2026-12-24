import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1458 (rejected): fines for the same breaches of the rules on administration in Zapadnohercegovački kanton: 3.000 to 20.000 KM and 300 to 2.000 KM (FBiH Zakon o organizaciji organa uprave čl. 149, 150) vs 2.000 to 20.000 KM and 200 to 2.000 KM (Zakon o organizaciji tijela uprave čl. 135, 136)

Formalized in MH-1044; decided as BIH-0887 (MH-831). Federal law ("ZOOU"): 35/05. Cantonal law ("ZOTU"): Narodne novine Županije
Zapadnohercegovačke 9/06, 6/20.

* ZOOU čl. 149 st. 1: 'Novčanom kaznom u iznosu od 3.000 KM do 20.000 KM kaznit će se za prekršaj pravno lice sa javnim ovlaštenjima,
  kao i druga pravna lica ako: …'; st. 2, the responsible person in it, and čl. 150 st. 1, the responsible person in a body of
  administration: 300 KM to 2.000 KM.
* ZOTU čl. 135 st. 1: 'Novčanom kaznom od 2.000 do 20.000 KM kaznit će se za prekršaj pravna osoba s javnim ovlastima, kao i druga
  pravna osoba: …'; st. 2 and čl. 136 st. 1: 200 to 2.000 KM.

**Why the finding is rejected.** The candidate read the cantonal range as allowing a fine of 2.500 KM that the federal range forbids
for the same act. The FBiH Zakon o prekršajima (63/14, 19/25), which applies to misdemeanours laid down by federal and by cantonal
laws (čl. 12 st. 1, čl. 15 st. 1), says otherwise:
* čl. 12 st. 3: the bodies 'mogu propisivati prekršajne kazne i zaštitne mjere samo za povrede propisa koje oni donose'. Both laws keep
  to it: each point of the four lists names the article of its own law that is breached. A legal person that obstructs a cantonal
  inspector breaches ZOOU čl. 122 (čl. 149 st. 1 tač. 8) and ZOTU čl. 110 (čl. 135 st. 1 tač. 8): two misdemeanours.
* čl. 24 st. 1: 'Ukoliko okrivljeni jednom ili sa više radnji počini više prekršaja, novčana kazna utvrdit će se za svaki pojedini
  prekršaj, a onda će biti izrečena jedinstvena novčana kazna na osnovu tako utvrđenih novčanih kazni.' st. 2: the single fine is
  higher than each and not above their sum.
So a range bounds only the fine fixed for its own misdemeanour. The cantonal range allows nothing the federal one forbids
(`not_genuine`), and one decision honours both and the rule on concurrence (`honours_all`): 2.500 KM and 3.000 KM fixed, 5.000 KM
imposed. If a court held instead that one misdemeanour absorbs the other, for which the act has no rule, it would apply one range
only, and again no fine would be bound by both.

The premise of the candidate, one fine bound by both ranges, would give a clash (`clash_if_one_fine`); that is not what the law asks.

Modelling choice: mitigation below the minimum (čl. 19) only widens what the court may do and is left out.
-/

namespace BihLaw.Findings.Bih1458

/-- Who is punished. -/
inductive Offender where
  /-- ZOOU čl. 149 st. 1, ZOTU čl. 135 st. 1. -/
  | legalPerson
  /-- The responsible person in it or in a body of administration: ZOOU čl. 149 st. 2, 150 st. 1; ZOTU čl. 135 st. 2, 136 st. 1. -/
  | responsiblePerson
  deriving DecidableEq, Repr

/-- An act that both laws list as a misdemeanour (e.g. obstructing an inspector). -/
structure Breach where
  offender : Offender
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

def federalRange : Offender → Nat → Prop
  | .legalPerson, x => 3000 ≤ x ∧ x ≤ 20000
  | .responsiblePerson, x => 300 ≤ x ∧ x ≤ 2000

def cantonalRange : Offender → Nat → Prop
  | .legalPerson, x => 2000 ≤ x ∧ x ≤ 20000
  | .responsiblePerson, x => 200 ≤ x ∧ x ≤ 2000

/-- ZOTU čl. 135 and 136 st. 1 (quoted above), as the candidate read them: a permission to fix any fine of the range. It is about the
fine for a breach of the ZOTU (Zakon o prekršajima čl. 12 st. 3). -/
def cantonal : Norm Breach Fixing :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj",
        gazette := "Narodne novine Županije Zapadnohercegovačke 9/06, 6/20", article := "čl. 135, čl. 136 st. 1" }
    enacted := 20061007
    scope := fun _ => True
    deontic := .permission fun b f => f.misdemeanour = .cantonal ∧ cantonalRange b.offender f.amount }

/-- ZOOU čl. 149 and 150 st. 1 (quoted above): a fine fixed for a breach of the ZOOU lies in the range. -/
def federal : Norm Breach Fixing :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 35/05", article := "čl. 149, čl. 150 st. 1" }
    enacted := 20050628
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

/-- One decision honours both ranges and the rule on concurrence, with the candidate's own cantonal fines (2.500 and 250 KM). -/
theorem honours_all (o : Offender) :
    ∃ c f single, cantonalRange o c ∧ ¬ federalRange o c ∧ federalRange o f ∧ Concurrence c f single := by
  cases o
  · exact ⟨2500, 3000, 5000, by simp [cantonalRange], by simp [federalRange], by simp [federalRange], by simp [Concurrence]⟩
  · exact ⟨250, 300, 500, by simp [cantonalRange], by simp [federalRange], by simp [federalRange], by simp [Concurrence]⟩

/-- What the candidate assumed: were one fine bound by both ranges, 2.500 KM would be allowed by the one and not by the other. -/
theorem clash_if_one_fine : cantonalRange .legalPerson 2500 ∧ ¬ federalRange .legalPerson 2500 := by
  simp [cantonalRange, federalRange]

end BihLaw.Findings.Bih1458
