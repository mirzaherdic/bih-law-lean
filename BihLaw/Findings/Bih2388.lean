import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2388 (rejected): temporary connection of a building without a building permit (FBiH Zakon o električnoj energiji čl. 78 st. 2) and the 'same procedure' as for a permanent connection (čl. 78 st. 3, čl. 77 st. 2 tač. b)

Zakon o električnoj energiji Federacije Bosne i Hercegovine (Službene novine Federacije BiH 60/23). Decided in MH-1801.

* Čl. 78 st. 2: 'Izuzetno od stava (1) ovog člana, operator distributivnog sistema može izvršiti privremeno priključenje na distributivnu mrežu
  objekata izgrađenih bez odobrenja za građenje uz uvjerenje …, u sljedećim slučajevima: a) ako se izgrađeni objekat nalazi na području gdje nisu
  doneseni planski dokumenti, b) ako je izgrađeni objekat u postupku legalizacije.'
* Čl. 78 st. 3: 'Privremeno priključenje iz stava (2) ovog člana se vrši po istoj proceduri koja se provodi za postupak trajnog priključenja.'
* Čl. 78 st. 4: 'Privremeno priključenje iz stava (2) ovog člana traje do ispunjenja uslova za trajno priključenje ili do uklanjanja objekta …'
* Čl. 77 st. 2: the soundness of the installations is confirmed by handing in 'a) potvrde o ispravnosti električnih instalacija … za objekte iz
  kategorije domaćinstva i kategorije ostala potrošnja priključne snage do 50kW, ili b) odobrenja za upotrebu za ostale objekte'.

**What 'procedura' covers.** The steps (application, consent, contract, connection), not every condition of a permanent connection. The act
says so itself: under st. 4 the temporary connection lasts *until the conditions for a permanent one are met*, so it is made while they are not.
The use permit is such a condition, by name in the bylaw (Opšti uslovi 59/24, 43/25, čl. 42 st. 1: 'kada se ispune sljedeći uslovi: … c) … odnosno
odobrenja za upotrebu za ostale objekte'). A building without a building permit cannot have one, and st. 2, which limits its two cases by no kind of building
or power, would be empty for all but households and consumers up to 50 kW. So st. 3 asks for the steps, and the operator keeps both (`compatible`).

**The reading not taken**: 'procedura' brings in the proof of čl. 77 st. 2 as well. Then the paragraphs collide for the other buildings
(`collides_if_proof_included`).

What stands in place of the use permit as proof that the installations are sound the act does not say; that is a gap in drafting, not a clash.
-/

namespace BihLaw.Findings.Bih2388

open BihLaw

/-- A building erected without a building permit. -/
structure Building where
  /-- a case of čl. 78 st. 2: no planning documents for the area (tač. a) or legalisation under way (tač. b) -/
  listedCase : Bool
  /-- a household, or other consumption up to 50 kW (čl. 77 st. 2 tač. a) -/
  householdOrUpTo50kW : Bool
  deriving Repr

/-- A temporary connection. -/
structure Connection where
  /-- made on the certificate of the building authority (čl. 78 st. 2) -/
  certificate : Bool
  /-- after the steps of a permanent connection -/
  sameSteps : Bool
  /-- a use permit was handed in -/
  usePermit : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o električnoj energiji Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 60/23", article }

/-- Čl. 78 st. 2 (quoted above), carried out as st. 3 says. Allowed: a temporary connection on the certificate, by the same steps. -/
def temporary : Norm Building Connection :=
  { source := src "čl. 78 st. 2"
    scope := fun b => b.listedCase = true
    deontic := .permission fun _ c => c.certificate = true ∧ c.sameSteps = true }

/-- Čl. 78 st. 3 (quoted above): the same procedure, the steps. -/
def procedure : Norm Building Connection :=
  { source := src "čl. 78 st. 3"
    scope := fun b => b.listedCase = true
    deontic := .duty fun _ c => c.sameSteps = true }

/-- Every connection st. 2 allows keeps st. 3. -/
theorem compatible (b : Building) : ¬ Collide temporary procedure b := by
  intro ⟨_, _, _, hp, hn⟩
  exact hn hp.2

theorem not_genuine : ¬ GenuineConflict temporary procedure :=
  fun ⟨b, h⟩ => compatible b h.1

/-- The reading not taken: 'procedura' includes the proof of čl. 77 st. 2. -/
def procedureWithProof : Norm Building Connection :=
  { source := src "čl. 78 st. 3, čl. 77 st. 2 tač. b"
    scope := fun b => b.listedCase = true
    deontic := .duty fun b c => c.sameSteps = true ∧ (b.householdOrUpTo50kW = false → c.usePermit = true) }

/-- On it an 80 kW workshop in legalisation, connected on the certificate without a use permit, shows a collision. -/
theorem collides_if_proof_included : Collide temporary procedureWithProof ⟨true, false⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    ⟨⟨true, true, false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion (h.2 rfl)⟩⟩

end BihLaw.Findings.Bih2388
