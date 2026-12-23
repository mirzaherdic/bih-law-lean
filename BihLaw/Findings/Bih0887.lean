import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0887 (rejected): fine for a health institution that does not carry out internal supervision: 500 to 2.000 KM (Kanton 10 Zakon o zdravstvenoj zaštiti čl. 127 st. 1 alineja 11) vs 10.000 to 15.000 KM (FBiH Zakon o zdravstvenoj zaštiti čl. 225 st. 1 tač. 25)

Formalized in MH-831.

* Kanton 10 (Narodne novine Hercegbosanske županije 11/05, 10/22) čl. 127 st. 1 alineja 11: 'Novčanom kaznom u iznosu od
  500 do 2.000 KM, kaznit će se za prekršaj zdravstvena ustanova ako: … ne provodi unutarnji nadzor nad radom svojih
  organizacijskih jedinica i zdravstvenih djelatnika (članak 108.)'; the duty: čl. 107 st. 1.
* FBiH (Službene novine Federacije BiH 46/10, 75/13) čl. 225 st. 1 tač. 25: 'Novčanom kaznom od 10.000,00 do 15.000,00 KM
  biće kažnjena za prekršaj zdravstvena ustanova ako: … ne vrši unutrašnji nadzor, … (čl. 192. i 193. ovog zakona)'; the
  duty: čl. 192 st. 1.

**Why the finding is rejected.** The candidate assumed one fine that must lie in both ranges. The FBiH Zakon o prekršajima
(Službene novine Federacije BiH 63/14, 19/25), not in `corpus/` when the candidate was recorded, says otherwise. It
applies to misdemeanours laid down by federal and by cantonal laws (čl. 12 st. 1, čl. 15 st. 1):
* čl. 12 st. 3: the bodies 'mogu propisivati prekršajne kazne i zaštitne mjere samo za povrede propisa koje oni donose'. The
  cantonal fine punishes the breach of the cantonal law, the federal fine the breach of the federal law: two misdemeanours.
* čl. 24 st. 1: 'Ukoliko okrivljeni jednom ili sa više radnji počini više prekršaja, novčana kazna utvrdit će se za svaki
  pojedini prekršaj, a onda će biti izrečena jedinstvena novčana kazna na osnovu tako utvrđenih novčanih kazni.'
* čl. 24 st. 2: the single fine 'mora biti veća od svake pojedinačne utvrđene novčane kazne, ali ne smije preći zbir
  utvrđenih novčanih kazni'.
So for one omission that breaches both laws the court fixes a fine for each misdemeanour in its own range and imposes one
fine from them: 1.000 KM and 10.000 KM, together 10.500 KM. All the provisions are honoured (`honours_all`), and the two
norms collide in no situation (`not_genuine`).

If a court held instead that one misdemeanour absorbs the other (no text of the act says so), it would apply only the
absorbing provision, and again no fine would have to lie in both ranges. The premise that would make the collision
(`one_amount_impossible`), one amount bound by both ranges at once, is in neither case what the law asks.

Modelling choices.
* Conduct: the court's decision: the fine it fixes for each misdemeanour and the single fine it imposes. A range bounds the
  fine fixed for its own misdemeanour.
* Mitigation below the minimum (čl. 19) and release from punishment (čl. 77) only widen what the court may do and are left
  out.
-/

namespace BihLaw.Findings.Bih0887

open BihLaw

/-- A health institution in Kanton 10 before the misdemeanour court. -/
structure Case where
  /-- It does not carry out internal supervision of its units and health workers (Kanton 10 čl. 107 st. 1, FBiH čl. 192
  st. 1). -/
  noInternalSupervision : Bool
  deriving DecidableEq, Repr

/-- The court's decision, in KM. -/
structure Decision where
  /-- Fixed for the misdemeanour of the cantonal law. -/
  cantonalFine : Nat
  /-- Fixed for the misdemeanour of the federal law. -/
  federalFine : Nat
  /-- The single fine imposed (Zakon o prekršajima čl. 24). -/
  single : Nat
  deriving DecidableEq, Repr

/-- Kanton 10 čl. 127 st. 1 alineja 11 (quoted above). Condition: the institution does not carry out internal supervision.
Compliant: the fine fixed for this misdemeanour is 500 to 2.000 KM. -/
def cantonal : Norm Case Decision :=
  { source :=
      { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article := "čl. 127 st. 1 alineja 11" }
    enacted := 20051228
    scope := fun c => c.noInternalSupervision = true
    deontic := .duty fun _ d => 500 ≤ d.cantonalFine ∧ d.cantonalFine ≤ 2000 }

/-- FBiH čl. 225 st. 1 tač. 25 (quoted above; its other limb, no yearly programme, is not in issue). Compliant: the fine
fixed for this misdemeanour is 10.000 to 15.000 KM. -/
def federal : Norm Case Decision :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 225 st. 1 tač. 25" }
    enacted := 20100810
    scope := fun c => c.noInternalSupervision = true
    deontic := .duty fun _ d => 10000 ≤ d.federalFine ∧ d.federalFine ≤ 15000 }

/-- Zakon o prekršajima čl. 24 st. 2: the single fine is higher than each fine fixed and not above their sum. -/
def Decision.concurrence (d : Decision) : Prop :=
  d.cantonalFine < d.single ∧ d.federalFine < d.single ∧ d.single ≤ d.cantonalFine + d.federalFine

/-- 1.000 KM for the cantonal misdemeanour, 10.000 KM for the federal one, 10.500 KM imposed. -/
def lawful : Decision := { cantonalFine := 1000, federalFine := 10000, single := 10500 }

/-- One decision honours both ranges and the rule on concurrence. -/
theorem honours_all :
    (500 ≤ lawful.cantonalFine ∧ lawful.cantonalFine ≤ 2000) ∧
      (10000 ≤ lawful.federalFine ∧ lawful.federalFine ≤ 15000) ∧ lawful.concurrence := by
  simp [lawful, Decision.concurrence]

/-- The norms collide in no situation. -/
theorem no_collision (c : Case) : ¬ Collide cantonal federal c :=
  fun ⟨_, _, h⟩ => h lawful ⟨honours_all.1, honours_all.2.1⟩

/-- The rejection: an institution that carries out no internal supervision commits two misdemeanours by one omission, and
the court fixes a fine for each in its own range (Zakon o prekršajima čl. 12 st. 3, čl. 24). -/
theorem not_genuine : ¬ GenuineConflict cantonal federal :=
  fun ⟨c, h, _⟩ => no_collision c h

/-- What the rejection rests on: one amount bound by both ranges at once would be impossible. -/
theorem one_amount_impossible (fine : Nat) :
    ¬ ((500 ≤ fine ∧ fine ≤ 2000) ∧ (10000 ≤ fine ∧ fine ≤ 15000)) := by
  omega

end BihLaw.Findings.Bih0887
