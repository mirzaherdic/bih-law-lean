import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0922 (rejected): pharmacy that does not meet the geographic and demographic criteria: five listed conditions (ŽZH Zakon o ljekarničkoj djelatnosti čl. 12 st. 1 tač. a–e) vs the same five and 'zadovoljene geografske i demografske kriterije' (FBiH Zakon o apotekarskoj djelatnosti čl. 12 st. 1 tač. 6)

Formalized in MH-884.

**The federal criteria.** Pravilnik o bližim uvjetima u pogledu prostora, opreme i kadra, kriterijima za osnivanje i
obavljanje apotekarske djelatnosti … (Službene novine Federacije BiH 44/12, 23/13, 27/14, 36/19), not in the corpus when the
candidate was recorded: one pharmacy on 3.000 inhabitants, two on at least 8.000, each further one on another 5.000 (čl. 3
st. 2–3); 400 metres by road between two pharmacies (čl. 4 st. 1). Exempt: a depot in a demographically endangered area
(čl. 5), a pharmacy that has to move and keeps its distance within 50 metres (čl. 47c st. 1), and pharmacies approved under
earlier regulations (čl. 51 st. 2). So tač. 6 is a live condition, and doubt (4) of the candidate is answered. The cantonal
ministry applies it: it determines the free locations every year and gives the consent without which no pharmacy may be
founded (čl. 6).

**Why the finding is rejected.** Cantonal čl. 12 st. 1 leaves tač. 6 out; it does not say that a pharmacy may operate
without it. The candidate read one and the same sentence ('može obavljati … djelatnost ako ispunjava uvjete propisane
ovim zakonom, i to:') as a permission in the cantonal law and as a prohibition in the federal one. Both laws punish
operating without the conditions of čl. 12 (cantonal čl. 61 st. 1 tač. a, federal čl. 65 st. 1 tač. 1), so in both the
sentence says what a pharmacy must have to operate. Read alike, they are two sets of conditions, and a pharmacy
operates lawfully exactly when it meets both (`operating_honours_both_iff`, `no_collision`).

The cantonal law does not treat its list as complete either:
* čl. 12 st. 4 has the cantonal minister set by rulebook, besides details of premises, equipment and staff, 'kriterije za
  osnivanje i obavljanje ljekarničke djelatnosti … za područje Županije iz stavka (1) ovog članka': st. 1 is to be applied
  with criteria for founding that it does not list;
* čl. 18 st. 1 adds a condition of its own (a pharmacy 'mora imati rukovoditelja'), and čl. 23 the register of verified
  pharmacies, operating outside of which the inspector stops (čl. 59 st. 1 tač. a);
* čl. 13 applies the regulations on health care to the founding and verification of a pharmacy.
Contrast the certified BIH-0462, where the cantonal legislature struck the limit out of its own text: here nothing was
struck, and no cantonal provision deals with a pharmacy outside the criteria.

The two collide only if the five conditions are read as all that may be asked (`collide_if_complete`).

Modelling choices.
* Situation: the pharmacy (a health institution in the Županija) and its place. Conduct: whether it operates (`Bool`).
* The safety standards (tač. d, tač. 4) count only once AKAZ has defined them (cantonal čl. 68, federal čl. 72 st. 1).
* 'na 3.000 stanovnika' is read as at least 3.000 for the first pharmacy. No result depends on it.
* A depot is a unit of a pharmacy, not a pharmacy institution, so čl. 5 of the rulebook is not modelled.
-/

namespace BihLaw.Findings.Bih0922

/-- A pharmacy (health institution) in the Županija Zapadnohercegovačka. -/
structure Pharmacy where
  /-- Tač. a / 1: staff with the required education and exam. -/
  staff : Bool
  /-- Tač. b / 2: premises and equipment. -/
  premisesAndEquipment : Bool
  /-- Tač. c / 3: kinds and quantities of medicines. -/
  stock : Bool
  /-- Tač. d / 4: system of safety standards. -/
  safetyStandards : Bool
  /-- Tač. e / 5: system of managing pharmaceutical waste. -/
  wasteSystem : Bool
  /-- AKAZ has defined the standards and begun to monitor them (čl. 68 / 72). -/
  akazStarted : Bool
  /-- Inhabitants of the municipality, town or area. -/
  inhabitants : Nat
  /-- Other pharmacies already there. -/
  others : Nat
  /-- Metres by road to the nearest other pharmacy (no meaning when there is none). -/
  metres : Nat
  /-- Moved for reasons it does not answer for, within the 50 metres of rulebook čl. 47c st. 1. -/
  moved : Bool
  /-- Approved under the regulations before the rulebook (čl. 51 st. 2). -/
  approvedEarlier : Bool
  deriving DecidableEq, Repr

/-- Rulebook čl. 3 st. 2–3: inhabitants needed for a pharmacy next to `n` others. -/
def inhabitantsNeeded : Nat → Nat
  | 0 => 3000
  | n + 1 => 8000 + 5000 * n

/-- The geographic and demographic criteria of the federal rulebook (čl. 3, 4, 47c st. 1, 51 st. 2). -/
def MeetsCriteria (p : Pharmacy) : Prop :=
  p.moved = true ∨ p.approvedEarlier = true ∨
    (inhabitantsNeeded p.others ≤ p.inhabitants ∧ (p.others = 0 ∨ 400 ≤ p.metres))

/-- The five conditions both laws list. -/
def MeetsFive (p : Pharmacy) : Prop :=
  p.staff = true ∧ p.premisesAndEquipment = true ∧ p.stock = true ∧
    (p.akazStarted = true → p.safetyStandards = true) ∧ p.wasteSystem = true

def cantonSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o ljekarničkoj djelatnosti",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21", article := "čl. 12 st. 1" }

def fbihSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o apotekarskoj djelatnosti",
    gazette := "Službene novine Federacije BiH 40/10", article := "čl. 12 st. 1 tač. 6" }

/-- Cantonal čl. 12 st. 1: 'Ljekarna zdravstvena ustanova može obavljati ljekarničku djelatnost ako ispunjava uvjete
propisane ovim Zakonom, i to:' tač. a–e, with čl. 61 st. 1 tač. a and čl. 68. Whoever operates must meet the five. -/
def cantonalConditions : Norm Pharmacy Bool :=
  { source := cantonSource
    enacted := 20210408
    scope := fun _ => True
    deontic := .duty fun p operates => operates = true → MeetsFive p }

/-- Federal čl. 12 st. 1: 'Apoteka zdravstvena ustanova može obavljati apotekarsku djelatnost, ako ispunjava uslove
propisane ovim zakonom, i to: … 6) zadovoljene geografske i demografske kriterije.', with čl. 65 st. 1 tač. 1 and čl. 72 st. 1.
Whoever operates must meet the five and the criteria. -/
def federalConditions : Norm Pharmacy Bool :=
  { source := fbihSource
    enacted := 20100722
    scope := fun _ => True
    deontic := .duty fun p operates => operates = true → MeetsFive p ∧ MeetsCriteria p }

/-- A pharmacy that operates honours both laws exactly when it meets the five conditions and the criteria. -/
theorem operating_honours_both_iff (p : Pharmacy) :
    ((true = true → MeetsFive p) ∧ (true = true → MeetsFive p ∧ MeetsCriteria p)) ↔ MeetsFive p ∧ MeetsCriteria p :=
  ⟨fun h => h.2 rfl, fun h => ⟨fun _ => h.1, fun _ => h⟩⟩

/-- For every pharmacy some conduct honours both: one that meets all the conditions may operate, another does not. -/
theorem no_collision (p : Pharmacy) : ¬ Collide cantonalConditions federalConditions p :=
  fun ⟨_, _, h⟩ => h false ⟨fun e => Bool.noConfusion e, fun e => Bool.noConfusion e⟩

/-- So no situation is a genuine conflict: the rejection of BIH-0922. -/
theorem not_genuine : ∀ p, ¬ GenuineConflictAt cantonalConditions federalConditions p :=
  fun p h => no_collision p h.1

/-- Both norms govern every pharmacy of the canton (the theorem above is not vacuous). -/
theorem both_apply (p : Pharmacy) : cantonalConditions.applies p ∧ federalConditions.applies p :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial⟩

/-- A new, fully equipped third pharmacy in a town of 9.000, 150 metres from the nearest one. -/
def third : Pharmacy :=
  { staff := true, premisesAndEquipment := true, stock := true, safetyStandards := true, wasteSystem := true,
    akazStarted := true, inhabitants := 9000, others := 2, metres := 150, moved := false, approvedEarlier := false }

/-- The same pharmacy in a town of 13.000, 400 metres from the nearest one. -/
def lawful : Pharmacy := { third with inhabitants := 13000, metres := 400 }

theorem third_five_not_criteria : MeetsFive third ∧ ¬ MeetsCriteria third := by
  simp [MeetsFive, MeetsCriteria, third, inhabitantsNeeded]

/-- All six conditions can be met together. -/
theorem lawful_meets_all : MeetsFive lawful ∧ MeetsCriteria lawful := by
  simp [MeetsFive, MeetsCriteria, lawful, third, inhabitantsNeeded]

/-- The candidate's reading, not taken: a pharmacy with the five may operate, whatever else is asked of it. -/
def cantonalCompleteList : Norm Pharmacy Bool :=
  { cantonalConditions with deontic := .permission fun p operates => operates = true ∧ MeetsFive p }

/-- What the rejection rests on: were the cantonal list complete, the third pharmacy might operate under one law and not
under the other. -/
theorem collide_if_complete : Collide cantonalCompleteList federalConditions third :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, true,
    ⟨rfl, third_five_not_criteria.1⟩, fun h => third_five_not_criteria.2 (h rfl).2⟩

end BihLaw.Findings.Bih0922
