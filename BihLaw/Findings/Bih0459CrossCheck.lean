import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0459, cross-check (MH-594)

Second formalization, written without reading `BihLaw.Findings.Bih0459` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Cantonal law.** Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26), which
governs health care "na području Županije Posavske" (čl. 1), čl. 40 (paragraphs cited by position):

* st. 1: "Zdravstvenom ustanovom upravlja Upravno vijeće."
* st. 2: "Upravno vijeće zdravstvene ustanove u nadležnosti Županije, Grada, odnosno Općine ima 3 - 5 članova …"
* st. 3: members are appointed by the Vlada Županije, Gradsko vijeće or Općinsko vijeće "sukladno važećim propisima
  Federacije Bosne i Hercegovine" (appointment only).
* st. 4: "Visinu nadoknade za rad članova Upravnog vijeća utvrđuje Županijski ministar zdravstva, a isplaćuje se iz
  sredstava zdravstvene ustanove."

*Reading.* The cantonal Minister of Health fixes the remuneration of the board members of every institution of
st. 2, whoever founded it; st. 4 does not give way to federal law. The Minister's Odluka o utvrđivanju visine
naknade upravnih vijeća zdravstvenih ustanova u Županiji Posavskoj (Narodne novine Županije Posavske 4/23), čl. I,
applies it: "Ovom Odlukom utvrđuje se visina mjesečne neto naknade upravnih vijeća zdravstvenih ustanova u Županiji
Posavskoj kako slijedi: 1. Županijska bolnica u Orašju … 2. Zavod za javno zdravstvo Županije Posavske … 3. Domovi
zdravlja Orašje i Odžak … 4. Dom zdravlja Domaljevac - Šamac …". The Odluka shows the rule is applied; it is not
formalized as a third norm.

**Federal law.** Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13), čl. 64:

* st. 4: "Upravni odbor zdravstvene ustanove u svojini kantona ima pet članova …"; st. 5: "… u svojini opštine ima
  tri člana …".
* st. 12: "Mjesečnu naknadu za rad predsjednika i članova upravnog odbora zdravstvenih ustanova iz stava 4. ovog
  člana utvrđuje vlada kantona, na prijedlog kantonalnog ministra."
* st. 13: "Mjesečnu naknadu za rad predsjednika i članova upravnog odbora zdravstvenih ustanova iz stava 5. ovog
  člana utvrđuje opštinsko vijeće, na prijedlog opštinskog načelnika."

*Reading.* For a cantonal institution the cantonal government fixes the amount (the minister only proposes); for a
municipal one the municipal council (on the mayor's proposal). Exactly one body fixes the amount, so no decision
is made both by the minister and by the government (or the council). St. 17's "ako ovim zakonom nije drugačije
određeno" is about election, recall and term, not remuneration.

**Witness.** The Županijska bolnica u Orašju, a health institution owned by Županija Posavska (a canton): the
cantonal law has the minister fix its board's remuneration, the federal law the cantonal government. A second
theorem covers a municipal institution (a dom zdravlja founded by an Općina, ZP čl. 33 st. 4): minister against
municipal council.

**Priority.** Two legal orders (canton and Federation), neither yielding: genuine.
-/

namespace BihLaw.Findings.Bih0459CrossCheck

open BihLaw

structure Situation where
  /-- a health institution on the territory of Županija Posavska (so also of the Federation) -/
  healthInstitutionInPosavina : Bool
  /-- in the competence of the Županija, a Grad or an Općina (ZP čl. 40 st. 2) -/
  inCantonalOrLocalCompetence : Bool
  /-- owned by the canton (FBiH čl. 64 st. 4 "u svojini kantona") -/
  ownedByCanton : Bool
  /-- owned by a municipality (FBiH čl. 64 st. 5 "u svojini opštine") -/
  ownedByMunicipality : Bool
  deriving Repr, DecidableEq

/-- The body that fixes the remuneration of the board's members. -/
inductive Setter where
  | cantonalMinister
  | cantonalGovernment
  | municipalCouncil
  | other
  deriving Repr, DecidableEq

abbrev Conduct := Setter

def zp (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- ZP čl. 40 st. 4: "Visinu nadoknade za rad članova Upravnog vijeća utvrđuje Županijski ministar zdravstva …".
Conditions: an institution in the Županija in the competence of the Županija, a Grad or an Općina (st. 2). Duty:
the minister fixes it. -/
def cantonalRule : Norm Situation Conduct :=
  { source := zp "čl. 40 st. 4",
    scope := fun s => s.healthInstitutionInPosavina = true ∧ s.inCantonalOrLocalCompetence = true,
    deontic := .duty fun _ c => c = .cantonalMinister }

/-- FBiH čl. 64 st. 12: "Mjesečnu naknadu … zdravstvenih ustanova iz stava 4. ovog člana utvrđuje vlada kantona,
na prijedlog kantonalnog ministra." Conditions: an institution owned by the canton. Duty: the government fixes
it. -/
def federalCantonal : Norm Situation Conduct :=
  { source := fbih "čl. 64 st. 12",
    scope := fun s => s.healthInstitutionInPosavina = true ∧ s.ownedByCanton = true,
    deontic := .duty fun _ c => c = .cantonalGovernment }

/-- FBiH čl. 64 st. 13: "Mjesečnu naknadu … zdravstvenih ustanova iz stava 5. ovog člana utvrđuje opštinsko
vijeće, na prijedlog opštinskog načelnika." Conditions: an institution owned by a municipality. Duty: the council
fixes it. -/
def federalMunicipal : Norm Situation Conduct :=
  { source := fbih "čl. 64 st. 13",
    scope := fun s => s.healthInstitutionInPosavina = true ∧ s.ownedByMunicipality = true,
    deontic := .duty fun _ c => c = .municipalCouncil }

/-- The Županijska bolnica u Orašju: founded and owned by the canton. -/
def witness : Situation :=
  { healthInstitutionInPosavina := true, inCantonalOrLocalCompetence := true, ownedByCanton := true,
    ownedByMunicipality := false }

theorem cantonal_applies : cantonalRule.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem federal_applies : federalCantonal.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

/-- One body fixes the amount: the minister and the government cannot both be it. -/
theorem clash : Deontic.Clash cantonalRule.deontic federalCantonal.deontic witness := by
  intro c ⟨h1, h2⟩
  exact Setter.noConfusion (h1.symm.trans h2)

/-- Two legal orders, neither yielding: no reconciling rule. -/
theorem unsettled : ¬ Settled cantonalRule federalCantonal ∧ ¬ Settled federalCantonal cantonalRule :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The board of a health institution owned by Županija Posavska (the Županijska bolnica u Orašju, whose
remuneration the minister's Odluka 4/23 fixes): the cantonal law has the cantonal Minister of Health fix the
remuneration (čl. 40 st. 4), the federal law the cantonal government on the minister's proposal (čl. 64 st. 12).
No decision is made by both. Canton and Federation, neither yielding: genuine. -/
theorem conflict : GenuineConflict cantonalRule federalCantonal :=
  ⟨witness, ⟨cantonal_applies, federal_applies, clash⟩, unsettled⟩

/-- A dom zdravlja founded and owned by an Općina in the Županija. -/
def municipalWitness : Situation :=
  { healthInstitutionInPosavina := true, inCantonalOrLocalCompetence := true, ownedByCanton := false,
    ownedByMunicipality := true }

/-- For a municipal institution: the cantonal minister (ZP čl. 40 st. 4) against the municipal council (FBiH
čl. 64 st. 13). Genuine as well. -/
theorem conflict_municipal : GenuineConflict cantonalRule federalMunicipal := by
  refine ⟨municipalWitness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  exact Setter.noConfusion (h1.symm.trans h2)

/-! ## Controls -/

/-- A private institution (founded by a natural or legal person, ZP čl. 33 st. 5) is outside čl. 40 st. 2 and
outside čl. 64 st. 4: no collision. -/
theorem no_collision_private :
    ¬ Collide cantonalRule federalCantonal
      { witness with inCantonalOrLocalCompetence := false, ownedByCanton := false } := by
  intro ⟨⟨h, _⟩, _⟩
  exact Bool.noConfusion h.2

end BihLaw.Findings.Bih0459CrossCheck
