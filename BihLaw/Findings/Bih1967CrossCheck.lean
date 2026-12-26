import BihLaw.Defeasible

/-!
# BIH-1967, cross-check (MH-1754)

Second formalization, written without reading `BihLaw.Findings.Bih1967` or the finding's explanation (`docs/method/cross-check.md`), from the claim in MH-1754 and the
texts in `corpus/`.

**Canton**, čl. 41 st. 1: "Općinski načelnik donosi rješenje o upisu mjesne zajednice u Registar mjesnih zajednica … jedinice lokalne samouprave, čime ista stiče svojstvo pravnog lica u okviru
prava i dužnosti utvrđenih statutom i odlukom o osnivanju." The quality is acquired by the entry, so before it the community has none.

**Federation**, čl. 27: "Mjesna zajednica ima svojstvo pravnog lica u okviru prava i dužnosti utvrđenih statutom i odlukom o osnivanju." No registration is mentioned here or elsewhere in part VI.

**When there is a 'mjesna zajednica'.** Federal čl. 24 st. 1: it is a form of self-government 'koju osniva vijeće'; st. 2: by the 'odluka o osnivanju'; čl. 26 st. 3: founded 'na način i po postupku
utvrđenom statutom jedinice lokalne samouprave'. The canton says the same (čl. 37 st. 1, 'koju osniva vijeće odlukom'; čl. 39 st. 3) and calls the body a 'mjesna zajednica' already before the entry
(čl. 41 st. 1, 'upis mjesne zajednice'). So both laws know a founded, not yet entered local community.

**The reading.** Čl. 27 gives the quality to every local community and does not say in words from when. If it only named a quality and left the moment to other rules, nothing would collide
(`no_collision_if_moment_open`).

**Priority.** The norms belong to two legal orders and neither article gives way to the other. Federal čl. 58 st. 2 orders the cantons to align their laws, and st. 4 ends contrary provisions of
cantonal laws 'stupanjem na snagu ovog zakona' (7. 9. 2006). The cantonal law is later (in force 28. 5. 2011), so st. 4 did not end the article; it is no clause on later laws, and is not encoded.
Federal čl. 8 st. 2 keeps the municipality's own powers from being limited 'osim u slučajevima i u okvirima utvrđenim ustavom i zakonom'; it is no clause in favour of the canton either.
-/

namespace BihLaw.Findings.Bih1967CrossCheck

open BihLaw

/-- The cantonal law, as published (no amendment found). -/
def usk (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/11", article }

/-- The federal framework law, 49/06 with 51/09 (which adds only the spent čl. 60a). -/
def zpls (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

/-- A local community in the canton and a legal act in its own name, on some day. -/
structure Situation where
  /-- the municipality lies in Unsko-sanski kanton -/
  inCanton : Bool
  /-- the council's decision on founding is in force, made in the procedure of the municipality's statute (federal čl. 24, 26 st. 3; canton čl. 37, 39 st. 3) -/
  founded : Bool
  /-- the act lies within the rights and duties set by the statute and the founding decision (both articles) -/
  withinRightsAndDuties : Bool
  /-- the mayor has made the ruling on entry in the register (canton čl. 41 st. 1) -/
  entered : Bool
  deriving Repr, DecidableEq

/-- Whether the community is treated as a legal person for that act. -/
inductive Status where
  | legalPerson
  | noLegalPerson
  deriving Repr, DecidableEq

/-- Canton čl. 41 st. 1: the community is a legal person by the entry ('čime ista stiče'), and not before. -/
def cantonal : Norm Situation Status :=
  { source := usk "čl. 41 st. 1"
    enacted := 20110528
    scope := fun s => s.inCanton = true ∧ s.founded = true ∧ s.withinRightsAndDuties = true
    deontic := .duty fun s c => c = .legalPerson ↔ s.entered = true }

/-- Federal čl. 27: a (founded) local community has the quality of a legal person. -/
def federal : Norm Situation Status :=
  { source := zpls "čl. 27"
    enacted := 20060907
    scope := fun s => s.founded = true ∧ s.withinRightsAndDuties = true
    deontic := .duty fun _ c => c = .legalPerson }

/-- The council has founded the community, the decision is in force, and the mayor has not yet made the ruling on entry. -/
def witness : Situation := { inCanton := true, founded := true, withinRightsAndDuties := true, entered := false }

/-- In the witness the community is a legal person under the federal article and not yet one under the cantonal article. -/
theorem conflict : GenuineConflict cantonal federal := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl⟩, by simp [cantonal]⟩, ⟨⟨rfl, rfl⟩, by simp [federal]⟩, ?_⟩, unsettled_of_order_ne (by simp [cantonal, federal, usk, zpls]) (fun h => h) (fun h => h)⟩
  intro c h
  exact absurd (h.1.1 h.2) (by decide)

/-- Once the entry is made the two articles agree. -/
theorem no_collision_once_entered (s : Situation) (h : s.entered = true) : ¬ Collide cantonal federal s :=
  fun hc => hc.2.2 .legalPerson ⟨⟨fun _ => h, fun _ => rfl⟩, rfl⟩

/-- The other reading of čl. 27: it names the quality and leaves the moment to the rules on entry. -/
def federalMomentOpen : Norm Situation Status :=
  { federal with scope := fun s => s.founded = true ∧ s.withinRightsAndDuties = true ∧ s.entered = true }

/-- On that reading nothing collides. -/
theorem no_collision_if_moment_open : ¬ GenuineConflict cantonal federalMomentOpen :=
  fun ⟨_, hc, _⟩ => hc.2.2 .legalPerson ⟨⟨fun _ => hc.2.1.1.2.2, fun _ => rfl⟩, rfl⟩

end BihLaw.Findings.Bih1967CrossCheck
