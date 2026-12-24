import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0709 (rejected): fine for the cantonal hospital that operates without internal supervision: 1.000 to 3.000 KM (ZDK Zakon o uvjetima koje treba ispunjavati kantonalna bolnica čl. 51 st. 1 with čl. 49) vs 10.000 to 15.000 KM (FBiH Zakon o zdravstvenoj zaštiti čl. 225 st. 1 tač. 25)

Formalized in MH-1161; decided as BIH-0887 (MH-831).

* Zeničko-dobojski kanton (Službene novine Zeničko-dobojskog kantona 7/20) čl. 51 st. 1: 'Novčanom kaznom u iznosu od 1.000,00 do
  3.000,00 KM kaznit će se za prekršaj kantonalna bolnica ako obavlja djelatnost, a ne ispunjava uvjete propisane … članom 49. … ovog
  Zakona.' čl. 49: 'Kantonalna bolnica je obavezna provoditi unutrašnji nadzor nad radom svojih organizacionih jedinica i zdravstvenih
  radnika u skladu sa članom 192. i 193. Zakona o zdravstvenoj zaštiti …'
* FBiH (Službene novine Federacije BiH 46/10, 75/13) čl. 225 st. 1 tač. 25: 'Novčanom kaznom od 10.000,00 do 15.000,00 KM biće kažnjena
  za prekršaj zdravstvena ustanova ako: … ne vrši unutrašnji nadzor, … (čl. 192. i 193. ovog zakona)'.

**Why the finding is rejected.** The candidate assumed one fine that must lie in both ranges. The FBiH Zakon o prekršajima (Službene
novine Federacije BiH 63/14, 19/25), which covers misdemeanours of federal and of cantonal laws (čl. 12 st. 1, čl. 15 st. 1), says otherwise.
* čl. 12 st. 3: the bodies 'mogu propisivati prekršajne kazne i zaštitne mjere samo za povrede propisa koje oni donose'. The cantonal fine
  punishes the breach of the cantonal law ('članom 49. … ovog Zakona'), the federal fine that of the federal law ('čl. 192. i 193. ovog
  zakona'): two misdemeanours. That čl. 49 says how to supervise by reference to the federal law does not change this: the duty is written
  in the cantonal law, and a cantonal fine for a breach of the federal law itself is what čl. 12 st. 3 does not allow.
* čl. 24 st. 1: 'Ukoliko okrivljeni jednom ili sa više radnji počini više prekršaja, novčana kazna utvrdit će se za svaki pojedini prekršaj,
  a onda će biti izrečena jedinstvena novčana kazna na osnovu tako utvrđenih novčanih kazni.' st. 2: it 'mora biti veća od svake pojedinačne
  utvrđene novčane kazne, ali ne smije preći zbir utvrđenih novčanih kazni'.
So 2.000 KM and 10.000 KM fixed, 11.000 KM imposed, honours everything (`honours_all`), and the norms collide in no situation
(`not_genuine`). If a court let one misdemeanour absorb the other, for which the act has no rule, it would apply one range only.

Modelling choices.
* Conduct: the court's decision. A range bounds the fine fixed for its own misdemeanour.
* Mitigation below the minimum (čl. 19) only widens what the court may do and is left out.
* The responsible person's ranges (200 to 500 KM; 500 to 3.000 KM) meet at 500 KM and are not modelled.
-/

namespace BihLaw.Findings.Bih0709

open BihLaw

/-- The cantonal hospital (a health institution) before the misdemeanour court. -/
structure Case where
  /-- It carries on its activity ('obavlja djelatnost', ZDK čl. 51 st. 1). -/
  operates : Bool
  /-- It does not carry out internal supervision (ZDK čl. 49; FBiH čl. 192 st. 1). -/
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

/-- ZDK čl. 51 st. 1 with čl. 49 (quoted above). Conditions: the hospital operates and does not carry out internal supervision. Compliant:
the fine fixed for this misdemeanour is 1.000 to 3.000 KM. -/
def cantonal : Norm Case Decision :=
  { source :=
      { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
        act := "Zakon o uvjetima koje treba ispunjavati kantonalna bolnica",
        gazette := "Službene novine Zeničko-dobojskog kantona 7/20", article := "čl. 51 st. 1" }
    enacted := 20200421
    scope := fun c => c.operates = true ∧ c.noInternalSupervision = true
    deontic := .duty fun _ d => 1000 ≤ d.cantonalFine ∧ d.cantonalFine ≤ 3000 }

/-- FBiH čl. 225 st. 1 tač. 25 (quoted above; its other limb, no yearly programme, is not in issue). Compliant: the fine fixed for this
misdemeanour is 10.000 to 15.000 KM. -/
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

/-- 2.000 KM for the cantonal misdemeanour, 10.000 KM for the federal one, 11.000 KM imposed. -/
def lawful : Decision := { cantonalFine := 2000, federalFine := 10000, single := 11000 }

/-- One decision honours both ranges and the rule on concurrence. -/
theorem honours_all :
    (1000 ≤ lawful.cantonalFine ∧ lawful.cantonalFine ≤ 3000) ∧
      (10000 ≤ lawful.federalFine ∧ lawful.federalFine ≤ 15000) ∧ lawful.concurrence := by
  simp [lawful, Decision.concurrence]

/-- The norms collide in no situation. -/
theorem no_collision (c : Case) : ¬ Collide cantonal federal c :=
  fun ⟨_, _, h⟩ => h lawful ⟨honours_all.1, honours_all.2.1⟩

/-- The rejection: the hospital commits two misdemeanours by one omission, and the court fixes a fine for each in its own range (Zakon o
prekršajima čl. 12 st. 3, čl. 24). -/
theorem not_genuine : ¬ GenuineConflict cantonal federal :=
  fun ⟨c, h, _⟩ => no_collision c h

/-- What the candidate assumed: one amount bound by both ranges at once would be impossible. -/
theorem one_amount_impossible (fine : Nat) :
    ¬ ((1000 ≤ fine ∧ fine ≤ 3000) ∧ (10000 ≤ fine ∧ fine ≤ 15000)) := by
  omega

end BihLaw.Findings.Bih0709
