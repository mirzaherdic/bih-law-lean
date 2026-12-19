import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0463, cross-check (MH-617)

Second formalization, written without reading `BihLaw.Findings.Bih0463` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Cantonal law.** Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26), which
governs health care "na području Županije Posavske" (čl. 1); paragraphs cited by position.

* čl. 23 st. 4 (7/26) defines the minister: "ministra zdravstva i socijalne politike Županije (u daljnjem tekstu:
  ministar)".
* čl. 33 st. 2 (13/19): "Jedna ili više Županija i Federacija, zajedno, mogu biti osnivači sveučilišno-kliničke
  bolnice i zavoda."
* čl. 38 st. 1: "Zdravstvena ustanova ne može početi s radom, dok tijelo nadležno za poslove zdravstva, utvrđeno
  ovim Zakonom, ne donese rješenje o ispunjenju propisanih uvjeta glede prostora, kadra i medicinsko-tehničke
  opreme."
* čl. 38 st. 2, as amended by 7/26 čl. 12 (which replaced "županijski ministar zdravstva, rada i socijalne
  politike" by "ministar"): "Rješenje iz stavka 1. ovog članka za zdravstvene ustanove u smislu članka 33. stavak
  2.,3., 4. i 5. ovoga Zakona donosi ministar."

*Reading.* For a university-clinical hospital or institute founded jointly by one or more cantons and the
Federation, if it is on the territory of the Županija, the rješenje on space, staff and equipment is the cantonal
minister's (both before and after 7/26: the amendment only changed the minister's title).

**Federal law.** Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13), which governs health
care "na teritoriji Federacije Bosne i Hercegovine" (čl. 1).

* čl. 53 st. 3: "Jedan ili više kantona i Federacija, zajedno, mogu biti osnivači: univerzitetske-kliničke
  bolnice i zavoda."
* čl. 57 st. 1: "Zdravstvena ustanova može obavljati zdravstvenu djelatnost, ako nadležno ministarstvo zdravstva
  rješenjem utvrdi da su ispunjeni uslovi propisani zakonom za obavljanje zdravstvene djelatnosti."
* čl. 57 st. 2: "Ispunjenost uslova za zdravstvene ustanove iz člana 53. st. 2. i 3. ovog zakona rješenjem
  utvrđuje federalni ministar."
* čl. 57 st. 3: "Ispunjenost uslova za zdravstvene ustanove iz člana 53. st. 4., 5. i 6. ovog zakona rješenjem
  utvrđuje nadležni kantonalni ministar."
* čl. 55 st. 4 makes the conditions those of space, equipment and staff ("Bliži uslovi u pogledu prostora, opreme
  i kadra …").

*Reading.* For the same jointly founded institution, the rješenje is the federal minister's; st. 3 gives the
cantonal minister only the institutions of čl. 53 st. 4 to 6.

**What the duties are about.** Both paragraphs assign the competence to issue one decision: the rješenje on the
conditions of space, staff and equipment on which the institution may start (ZP čl. 38 st. 1) or perform (FBiH
čl. 57 st. 1, st. 4: "samo zdravstvenu djelatnost koja je utvrđena rješenjem nadležnog ministra zdravstva")
its activity. The conduct is the body that issues it. Competence norms are read as exclusive: under the federal
law a cantonal minister has no competence for a čl. 53 st. 3 institution (st. 2 and 3 split the institutions
between the two ministers), and under the cantonal law the body is the one "utvrđeno ovim Zakonom", the cantonal
minister. A cumulative reading (each minister issues a rješenje of its own, and the institution needs both) would
remove the clash; neither text speaks of two decisions, and st. 2 and 3 of FBiH čl. 57 allot each institution to
one minister.

**Witness.** A university-clinical hospital founded jointly by Županija Posavska and the Federation, on the
Županija's territory, before it starts work: the cantonal law has the cantonal minister issue the rješenje, the
federal law the federal minister.

**Priority.** Two legal orders of the same rank: specialis, posterior and an `overrides` clause do not reach across
them, and neither text yields: genuine.
-/

namespace BihLaw.Findings.Bih0463CrossCheck

open BihLaw

/-- Who founded the health institution: the founders of ZP čl. 33 st. 2 to 5 and FBiH čl. 53 st. 2 to 6. -/
inductive Founders where
  /-- one or more cantons together with the Federation (ZP čl. 33 st. 2, FBiH čl. 53 st. 3) -/
  | cantonsWithFederation
  /-- the Federation alone (FBiH čl. 53 st. 2) -/
  | federation
  /-- a canton (ZP čl. 33 st. 3, FBiH čl. 53 st. 4) -/
  | canton
  /-- a city or a municipality (ZP čl. 33 st. 4, FBiH čl. 53 st. 5) -/
  | gradOpcina
  /-- domestic or foreign natural or legal persons (ZP čl. 33 st. 5, FBiH čl. 53 st. 6) -/
  | privatePersons
  deriving Repr, DecidableEq

/-- The kind of institution, as far as čl. 33 st. 2 / čl. 53 st. 3 distinguish it. -/
inductive Kind where
  /-- "sveučilišno-klinička bolnica" / "univerzitetska-klinička bolnica" -/
  | universityClinicalHospital
  /-- "zavod" -/
  | institute
  | other
  deriving Repr, DecidableEq

structure Situation where
  /-- the health institution is on the territory of Županija Posavska (so also of the Federation) -/
  institutionInPosavina : Bool
  founders : Founders
  kind : Kind
  deriving Repr, DecidableEq

/-- The body that issues the rješenje on the conditions of space, staff and equipment. -/
inductive Issuer where
  | cantonalMinister
  | federalMinister
  | other
  deriving Repr, DecidableEq

abbrev Conduct := Issuer

def zp (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- A university-clinical hospital or institute founded by cantons with the Federation: ZP čl. 33 st. 2, FBiH
čl. 53 st. 3, which word it alike. -/
def jointInstitution (s : Situation) : Prop :=
  s.founders = .cantonsWithFederation ∧ (s.kind = .universityClinicalHospital ∨ s.kind = .institute)

/-- ZP čl. 38 st. 2 (7/26): "Rješenje iz stavka 1. ovog članka za zdravstvene ustanove u smislu članka 33. stavak
2.,3., 4. i 5. ovoga Zakona donosi ministar." with čl. 33 st. 2 "Jedna ili više Županija i Federacija, zajedno,
mogu biti osnivači sveučilišno-kliničke bolnice i zavoda." and čl. 23 st. 4 ("ministra zdravstva i socijalne
politike Županije (u daljnjem tekstu: ministar)"). Conditions (for the st. 2 institutions only): on the
Županija's territory, a joint institution. Duty: the cantonal minister issues the rješenje. -/
def cantonalDuty : Norm Situation Conduct :=
  { source := zp "čl. 38 st. 2",
    scope := fun s => s.institutionInPosavina = true ∧ jointInstitution s,
    deontic := .duty fun _ c => c = .cantonalMinister }

/-- FBiH čl. 57 st. 2: "Ispunjenost uslova za zdravstvene ustanove iz člana 53. st. 2. i 3. ovog zakona rješenjem
utvrđuje federalni ministar." with čl. 53 st. 3 "Jedan ili više kantona i Federacija, zajedno, mogu biti osnivači:
univerzitetske-kliničke bolnice i zavoda." Conditions (for the st. 3 institutions only): in the Federation (the
witness's is in Posavina), a joint institution. Duty: the federal minister issues the rješenje. -/
def federalDuty : Norm Situation Conduct :=
  { source := fbih "čl. 57 st. 2",
    scope := fun s => s.institutionInPosavina = true ∧ jointInstitution s,
    deontic := .duty fun _ c => c = .federalMinister }

/-- A university-clinical hospital in Županija Posavska founded by the Županija together with the Federation. -/
def witness : Situation :=
  { institutionInPosavina := true, founders := .cantonsWithFederation, kind := .universityClinicalHospital }

theorem cantonal_applies : cantonalDuty.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩

theorem federal_applies : federalDuty.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩

/-- One rješenje, two different ministers. -/
theorem clash : Deontic.Clash cantonalDuty.deontic federalDuty.deontic witness := by
  intro c ⟨h1, h2⟩
  rw [h1] at h2
  cases h2

/-- Two legal orders, neither yielding: no reconciling rule. -/
theorem unsettled : ¬ Settled cantonalDuty federalDuty ∧ ¬ Settled federalDuty cantonalDuty :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- A university-clinical hospital founded jointly by Županija Posavska and the Federation, on the Županija's
territory: the cantonal law has the cantonal minister issue the rješenje on space, staff and equipment (čl. 38
st. 2 with čl. 33 st. 2), the federal law the federal minister (čl. 57 st. 2 with čl. 53 st. 3). Canton and
Federation, neither yielding: genuine. -/
theorem conflict : GenuineConflict cantonalDuty federalDuty :=
  ⟨witness, ⟨cantonal_applies, federal_applies, clash⟩, unsettled⟩

/-! ## Controls -/

/-- A jointly founded institute collides in the same way. -/
theorem collide_institute : Collide cantonalDuty federalDuty { witness with kind := .institute } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl⟩,
    fun c ⟨h1, h2⟩ => by rw [h1] at h2; cases h2⟩

/-- An institution of the canton alone is outside both norms as modelled (both laws give it to the cantonal
minister: ZP čl. 38 st. 2 with čl. 33 st. 3, FBiH čl. 57 st. 3): no collision. -/
theorem no_collision_cantonal_founder :
    ¬ Collide cantonalDuty federalDuty { witness with founders := .canton } := by
  intro ⟨⟨h, _⟩, _⟩
  exact absurd h.2.1 (by decide)

end BihLaw.Findings.Bih0463CrossCheck
