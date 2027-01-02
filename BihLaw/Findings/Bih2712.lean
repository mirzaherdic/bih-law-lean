import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2712 (rejected): five beds in a bedroom larger than 20 m2 for children with disabilities with support of degree III or IV (rulebook 96/23 čl. 48 st. 6 tač. b) vs at least 6 m2 for each resident (čl. 48 st. 4 tač. b)

Formalized in MH-3078. No genuine conflict on either reading: `not_genuine`, `settled_if_free`.

Pravilnik o minimalnim standardima … (Službene novine Federacije BiH 96/23), čl. 48:
* st. 4: 'Površina spavaonica … mora iznositi: … b) najmanje šest m2 po korisniku iz kategorije djece s problemima u ponašanju, djece i odraslih lica s
  invaliditetom, te kategorije starih i nemoćnih lica kojima se pruža III i IV stepen podrške'.
* st. 5: 'Spavaonice … moraju biti opremljene: … b) s najviše četiri ležaja za korisnike iz kategorije djece i odraslih lica s invaliditetom, te kategorije
  starih i nemoćnih lica kojima se pruža III i IV stepen podrške'.
* st. 6: 'Izuzetno od odredbi stava (2) ovoga člana: … b) spavaonice u kojima borave djeca s invaliditetom kojima se pruža III i IV stepen podrške mogu biti
  opremljene s najviše pet ležajeva ukoliko su iste veće od 20 m2'.
* čl. 57 st. 5: a bed of its own for each resident.

**The reading.** St. 4 is about the floor area for each resident, st. 5 about the number of beds. St. 6 item b raises the number of beds of st. 5 item b
from four to five (its 'stava (2)', on residents of different sexes, is a slip). It lifts that limit alone and says nothing on the area for each resident,
so both are kept: five children need 30 m2, and a bedroom of 21 m2 may have five beds with three children (`beds_used`). An inference from what the
paragraphs are about, not a clause. That the figure of 20 m2 then rarely decides is a weakness of the drafting, not a collision.

**The other reading.** As a free permission to place five children above 20 m2, item b would collide with st. 4 item b (`collide_if_free`), but it is the
narrower rule of the same act: children with disabilities only, above 20 m2 only. It would prevail (`settled_if_free`).
-/

namespace BihLaw.Findings.Bih2712

open BihLaw

/-- A bedroom of a federal institution whose residents need support of degree III or IV. -/
structure Bedroom where
  /-- The residents are children with disabilities; otherwise another category of st. 4 item b. -/
  disabledChildren : Bool
  /-- Floor area in m2. -/
  area : Nat
  deriving DecidableEq, Repr

/-- How the bedroom is used. -/
structure Use where
  beds : Nat
  residents : Nat
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o minimalnim standardima za pružanje usluga socijalnog zbrinjavanja i socijalne podrške u ustanovama socijalne zaštite Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/23", article }

/-- St. 4 item b (quoted above). Conditions encoded: every bedroom of residents with degree III or IV. Compliant: 6 m2 for each. -/
def space : Norm Bedroom Use :=
  { source := src "čl. 48 st. 4 tač. b"
    enacted := 20231214
    scope := fun _ => True
    deontic := .duty fun b u => 6 * u.residents ≤ b.area }

/-- St. 6 item b as it is read here: with čl. 57 st. 5, the limit on beds for these children above 20 m2. Conditions encoded: children with disabilities;
larger than 20 m2. Compliant: at most five beds, one for each child. -/
def fiveBeds : Norm Bedroom Use :=
  { source := src "čl. 48 st. 6 tač. b"
    enacted := 20231214
    scope := fun b => b.disabledChildren = true ∧ 20 < b.area
    deontic := .duty fun _ u => u.beds ≤ 5 ∧ u.residents ≤ u.beds }

/-- In every bedroom of item b at least three children can be placed with five beds and 6 m2 each. -/
theorem beds_used (b : Bedroom) (h : 20 < b.area) : 6 * 3 ≤ b.area := by omega

/-- Both are kept together in every bedroom they govern. -/
theorem not_genuine : ¬ GenuineConflict fiveBeds space := by
  intro ⟨b, ⟨ha, _, h⟩, _⟩
  have h20 : 20 < b.area := ha.1.2
  exact h ⟨5, 3⟩ ⟨⟨Nat.le_refl 5, by show 3 ≤ 5; decide⟩, beds_used b h20⟩

/-- From 30 m2 on, all five beds can be in use. -/
theorem full_room (b : Bedroom) (h : 30 ≤ b.area) : 6 * 5 ≤ b.area := h

/-! ## Controls: the other reading -/

/-- St. 6 item b as a free permission to place a child in each of up to five beds. -/
def free : Norm Bedroom Use :=
  { fiveBeds with deontic := .permission fun _ u => u.beds ≤ 5 ∧ u.residents ≤ u.beds }

/-- A bedroom of 21 m2 for children with disabilities. -/
def room : Bedroom := { disabledChildren := true, area := 21 }

/-- So read, five children in 21 m2 are allowed by the one and forbidden by the other. -/
theorem collide_if_free : Collide free space room :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl trivial,
    ⟨5, 5⟩, ⟨Nat.le_refl 5, Nat.le_refl 5⟩, by show ¬ (6 * 5 ≤ 21); decide⟩

/-- But the permission is then the narrower rule of one act, and prevails: no genuine conflict either. -/
theorem settled_if_free : Settled free space :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { room with disabledChildren := false }, trivial, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_if_free : ¬ GenuineConflict free space :=
  fun ⟨_, hg⟩ => not_genuine_of_settled (Or.inl settled_if_free) hg

end BihLaw.Findings.Bih2712
