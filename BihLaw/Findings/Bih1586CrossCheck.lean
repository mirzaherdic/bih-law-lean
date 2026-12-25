import BihLaw.Defeasible

/-!
# BIH-1586, cross-check (MH-1447)

Written from the claim and the corpus text, before the first module was opened.

* Zakon o proračunima u Županiji Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25,
  8/26) čl. 101 d: 'Novčanom kaznom u iznosu od 5.000 KM do 20.000 KM bit će kažnjena za prekršaj … druga odgovorna osoba,
  ako: … d) postupak zaduženja provedu suprotno članku 65.- 68. ovoga Zakona'; čl. 65 st. 2: 'Izvanproračunski korisnici
  mogu se zadužiti pod uvjetima propisanim odredbama Zakona kojim se regulira dug, zaduživanje i jamstva u Federaciji'.
* FBiH Zakon o dugu, zaduživanju i garancijama (Službene novine Federacije BiH 45/25) čl. 89 st. 1: an extra-budgetary user
  that 'zaključi ugovor o kreditu, zajmu i finansijskom lizingu bez prethodne pisane saglasnosti … ministarstva finansija
  kantona … iz člana 15., 16. i 17.'; st. 2: 'novčanom kaznom u iznosu od 1.500 KM do 3.000 KM kaznit će se i odgovorno
  lice vanbudžetskog korisnika'; čl. 16 st. 1 a: no borrowing without that consent.

**No collision.** FBiH Zakon o prekršajima (63/14, 19/25) čl. 12 st. 3: bodies may lay down fines 'samo za povrede propisa
koje oni donose'. The canton's fine punishes the breach of the canton's čl. 65, though that article is worded by reference
to the federal law; the federal fine punishes the breach of the federal čl. 16. One act, two misdemeanours: čl. 24 st. 1
has a fine fixed 'za svaki pojedini prekršaj' and a single one imposed from them, by st. 2 above each and not above their
sum. Each range bounds its own fine (`docs/method/conflicts.md`, "Two fine ranges for one act"). So the claim's conflict
cannot be proved (`not_genuine`); it would need one fine bound by both ranges (`conflict_if_one`).
-/

namespace BihLaw.Findings.Bih1586CrossCheck

open BihLaw

/-- The responsible person of a legal person in the canton. -/
structure Case where
  /-- The legal person is an extra-budgetary user of the canton. -/
  extraBudgetaryUser : Bool
  /-- It concluded a loan, credit or financial leasing contract. -/
  contractConcluded : Bool
  /-- With the prior written consent of the canton's Ministry of Finance. -/
  priorConsent : Bool
  deriving DecidableEq, Repr

/-- The court's decision, in KM. -/
structure Decision where
  /-- Fixed for the breach of the cantonal law. -/
  cantonal : Nat
  /-- Fixed for the breach of the federal law. -/
  federal : Nat
  /-- The single fine imposed. -/
  single : Nat
  deriving DecidableEq, Repr

def cantonalSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o proračunima u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26", article := "čl. 101 tač. d" }

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/25", article := "čl. 89 st. 2" }

/-- Borrowing without the prior consent: the conditions of both provisions in the case of the claim. -/
def Breach (c : Case) : Prop :=
  c.extraBudgetaryUser = true ∧ c.contractConcluded = true ∧ c.priorConsent = false

/-- Čl. 101 d with čl. 65 st. 2, whose conditions include the consent of the federal čl. 16 st. 1 a. -/
def cantonal : Norm Case Decision :=
  { source := cantonalSource, enacted := 20201231, scope := Breach
    deontic := .duty fun _ d => 5000 ≤ d.cantonal ∧ d.cantonal ≤ 20000 }

/-- Čl. 89 st. 2 with st. 1 and čl. 16 st. 1 a. -/
def federal : Norm Case Decision :=
  { source := federalSource, enacted := 20250626, scope := Breach
    deontic := .duty fun _ d => 1500 ≤ d.federal ∧ d.federal ≤ 3000 }

/-- Zakon o prekršajima čl. 24 st. 2. -/
def Decision.concurrence (d : Decision) : Prop :=
  d.cantonal < d.single ∧ d.federal < d.single ∧ d.single ≤ d.cantonal + d.federal

/-- 6.000 KM and 2.000 KM, 7.000 KM imposed. -/
def lawful : Decision := ⟨6000, 2000, 7000⟩

/-- One decision honours both ranges and the rule on concurrence. -/
theorem honours_all :
    (5000 ≤ lawful.cantonal ∧ lawful.cantonal ≤ 20000) ∧ (1500 ≤ lawful.federal ∧ lawful.federal ≤ 3000) ∧
      lawful.concurrence := by
  simp [lawful, Decision.concurrence]

/-- The two provisions collide in no situation. -/
theorem not_genuine : ¬ GenuineConflict cantonal federal :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h lawful ⟨honours_all.1, honours_all.2.1⟩

/-- Control: both ranges read as bounds of one fine for one misdemeanour. -/
def cantonalOne : Norm Case Nat :=
  { source := cantonalSource, enacted := 20201231, scope := Breach
    deontic := .duty fun _ f => 5000 ≤ f ∧ f ≤ 20000 }

def federalOne : Norm Case Nat :=
  { source := federalSource, enacted := 20250626, scope := Breach
    deontic := .duty fun _ f => 1500 ≤ f ∧ f ≤ 3000 }

/-- On that reading the ranges would collide, unsettled between two legal orders. -/
theorem conflict_if_one : GenuineConflict cantonalOne federalOne :=
  ⟨⟨true, true, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      fun f ⟨⟨h1, _⟩, ⟨_, h2⟩⟩ => by omega⟩,
    unsettled_of_order_ne (by simp [cantonalOne, federalOne, cantonalSource, federalSource]) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1586CrossCheck
