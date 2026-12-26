import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3295: branch collective agreement for the canton: with the Government as a party (ŽZH čl. 137 st. 2) vs by the two sides alone (FBiH čl. 138 st. 2)

Formalized in MH-2301. Acts: Zapadnohercegovački kanton, Zakon o radu (Narodne novine Županije Zapadnohercegovačke 11/17, 23/25; "ŽZH"); FBiH Zakon o radu
(Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24; "FBiH"). Both are the corpus's consolidations, not official ones.

* ŽZH čl. 137 st. 2 (text of 23/25, in force 29. 10. 2025): 'Granski kolektivni ugovor zaključuju Vlada Županije, reprezentativna udruga
  poslodavaca i reprezentativni sindikat jednog ili više područja djelatnosti osnovani na području županije.'
* FBiH čl. 138 st. 2: 'Granski kolektivni ugovor zaključuju reprezentativno udruženje poslodavaca i reprezentativni sindikat jednog ili više
  područja djelatnosti osnovani na teritoriji Federacije odnosno području jednog ili više kantona.'
* Both laws know the branch agreement 'za … područje jednog ili više' cantons (ŽZH čl. 136 st. 2, FBiH čl. 137 st. 2).
* Budget users, public enterprises and institutions, companies with majority public capital: ŽZH čl. 137 st. 3, 137a; FBiH čl. 138 st. 3, 138a.

**What collides.** An agreement is free ('može se zaključiti'), so the federal rule is read as a power: the two parties it names may conclude the
agreement by themselves. The federal law names a government where it wants one as a party (čl. 138 st. 1 and 3, 138a st. 1), so its silence in
st. 2 is deliberate. The cantonal rule makes the Government a necessary party. An agreement signed by all three honours both
(`no_collision_if_government_signs`); the clash is about the one the two sign alone. Reading not taken: st. 2 of the federal law only lists who
signs at the least and leaves a canton free to add a party; then it permits nothing the canton forbids (`no_collision_if_minimum`).

**Priority (čl. 1 of both laws).** Each law applies 'ako drugim zakonom ili međunarodnim ugovorom' does not provide otherwise. As decided in
MH-1001 (`BihLaw/Findings/Bih1320.lean`), the clause covers special laws (an exception to both norms here); neither general labour law is a
'drugi zakon' for the other, so neither norm `yields`. Two legal orders: *posterior* and *specialis* do not order the norms. The federal law on representativeness (103/21) čl. 22 st. 1 c gives a representative union and association the right 'kolektivno
pregovarati i zaključivati kolektivne ugovore'. It does not say with whom, so it is no special law that settles the pair; it supports the federal reading.
-/

namespace BihLaw.Findings.Bih3295

/-- A branch collective agreement for the territory of the canton. -/
structure Case where
  /-- The employers' association and the union are representative in the branch and founded for the canton. -/
  representative : Bool
  /-- Budget users, public enterprises and institutions, companies with majority public capital: the special rules of both laws. -/
  publicSector : Bool
  /-- A special law regulates the matter otherwise (čl. 1). -/
  specialLaw : Bool
  deriving Repr

/-- Who signs the agreement. -/
structure Signatories where
  government : Bool
  association : Bool
  union : Bool
  deriving Repr, DecidableEq

def zzhSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Županije Zapadnohercegovačke 11/17, 23/25", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Čl. 1 of both laws: a special law ('drugi zakon') regulates the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

/-- The special rules for the public sector (cited above). -/
def publicRules (src : Source) : Exception Case := { source := src, holds := fun s => s.publicSector = true }

/-- FBiH čl. 138 st. 2 (quoted above). Conduct: by whom the agreement is concluded.

Conditions encoded: representative parties of the branch, founded for the canton. Exceptions: čl. 138 st. 3 and 138a; čl. 1. Allowed: every
conclusion by the association and the union, whoever else signs or not. -/
def federalPower : Norm Case Signatories :=
  { source := fbihSrc "čl. 138 st. 2"
    scope := fun s => s.representative = true
    exceptions := [publicRules (fbihSrc "čl. 138 st. 3, čl. 138a"), specialLaw (fbihSrc "čl. 1")]
    deontic := .permission fun _ c => c.association = true ∧ c.union = true }

/-- ŽZH čl. 137 st. 2 (quoted above).

Conditions encoded: the same. Exceptions: čl. 137 st. 3 and 137a; čl. 1. Compliant: a conclusion by all three. -/
def cantonalParties : Norm Case Signatories :=
  { source := zzhSrc "čl. 137 st. 2"
    enacted := 20251029
    scope := fun s => s.representative = true
    exceptions := [publicRules (zzhSrc "čl. 137 st. 3, čl. 137a"), specialLaw (zzhSrc "čl. 1")]
    deontic := .duty fun _ c => c.government = true ∧ c.association = true ∧ c.union = true }

def witness : Case := { representative := true, publicSector := false, specialLaw := false }

/-- The agreement of the two sides, without the Government. -/
def twoParties : Signatories := { government := false, association := true, union := true }

theorem collision : Collide federalPower cantonalParties witness := by
  refine ⟨⟨rfl, ?_⟩, ⟨rfl, ?_⟩, twoParties, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
  · simp [federalPower, publicRules, specialLaw, witness]
  · simp [cantonalParties, publicRules, specialLaw, witness]

/-- The representative employers' association and union of the metal industry, both founded for the canton, sign a branch agreement for the
canton; the Government of the canton does not sign. The federal law lets the two conclude it; under the cantonal law a necessary party is missing. -/
theorem conflict : GenuineConflict federalPower cantonalParties :=
  ⟨witness, collision, unsettled_of_order_ne (by simp [federalPower, cantonalParties, zzhSrc, fbihSrc]) (fun h => h) (fun h => h)⟩

/-- Control: an agreement that all three sign honours the cantonal rule and is one the federal rule allows. -/
theorem no_collision_if_government_signs (s : Case) (c : Signatories) (h : c.government = true)
    (ha : c.association = true ∧ c.union = true) :
    (∃ p, federalPower.deontic = .permission p ∧ p s c) ∧ (∃ d, cantonalParties.deontic = .duty d ∧ d s c) :=
  ⟨⟨_, rfl, ha⟩, ⟨_, rfl, h, ha⟩⟩

/-- The reading not taken: the federal rule only says who must sign at the least. As a duty it can be met together with the cantonal one. -/
def federalMinimum : Norm Case Signatories :=
  { federalPower with deontic := .duty fun _ c => c.association = true ∧ c.union = true }

theorem no_collision_if_minimum (s : Case) : ¬ Collide federalMinimum cantonalParties s :=
  fun ⟨_, _, h⟩ => h ⟨true, true, true⟩ ⟨⟨rfl, rfl⟩, rfl, rfl, rfl⟩

end BihLaw.Findings.Bih3295
