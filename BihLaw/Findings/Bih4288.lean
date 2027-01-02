import BihLaw.Findings.Bih4285

/-!
# BIH-4288: the owner of a vehicle and a place in a social care institution, Unsko-sanski kanton

FZ and KZ as in `BihLaw/Findings/Bih4285.lean`.

* FZ čl. 41: 'Smještaj u ustanovu socijalne zaštite (…), mogu ostvariti djeca i odrasla lica kojima je potrebna stalna briga i pomoć u zadovoljavanju njihovih
  životnih potreba, a ne mogu ih ostvariti u vlastitoj ili drugoj porodici ili na drugi način.' Čl. 42 st. 1: the centre of the person's residence decides, on an
  expert opinion. Čl. 12 st. 1: 'Korisnici socijalne zaštite, u smislu ovog zakona, su lica koja se nalaze u stanju socijalne potrebe i to: … 5) lica sa
  invaliditetom i lica ometena u fizičkom ili psihičkom razvoju'. Čl. 11 st. 2: social need is a lasting or passing state caused by, among others, 'psihofizičkim
  stanjem pojedinaca …, koje se ne mogu otkloniti bez pomoći drugog lica'.
* KZ čl. 3 st. 4: 'Ne smatraju se osobama u stanju socijalne potrebe u smislu ovog i federalnog zakona osobe koje posjeduju uređaj na motorni pogon (automobil,
  kamion, traktor i sl.) kao ni uređaj čijom upotrebom osoba može steći određenu imovinsku korist.'

**What KZ čl. 3 st. 4 does.** By KZ čl. 3 st. 1 only persons in social need are beneficiaries, 'u smislu ovog i federalnog zakona', and placement is a right of
social protection (čl. 4 item 3, 28). So whoever is not in social need by st. 4 has no right to placement, also not the federal one.

**Can the canton say so for FZ?** The reading adopted is no: FZ čl. 11 st. 2 says itself what social need is, without regard to property; čl. 12 st. 2 lets the
canton only widen the circle; čl. 41 says who may be placed, so čl. 19 st. 2 leaves no further condition to the canton (the reading of BIH-2125). If the canton
could, nothing would collide (`no_collision_if_canton_defines_need`).

**Does st. 4 mean every right?** Its words have no limit. Against it: it follows st. 2 on persons without enough income, and KZ čl. 31 st. 1 speaks of a placed
person 'koji je vlasnik pokretne ili nepokretne imovine' whose property may pay the cost, so the canton expects placed owners of movables (but not expressly of a
vehicle). If st. 4 reached only rights that rest on material need, nothing would collide (`no_collision_if_material_need_only`). No words decide.
-/

namespace BihLaw.Findings.Bih4288

open BihLaw
open BihLaw.Findings.Bih4285 (federal cantonal)

/-- A person for whom a place in an institution of social protection is asked. -/
structure Person where
  /-- A citizen of BiH (FZ čl. 7 st. 4). -/
  citizen : Bool
  /-- Finally convicted of one of the crimes named in FZ čl. 7 st. 1. -/
  convictedOfListedCrime : Bool
  /-- Uses or can use the same right under other regulations (FZ čl. 7 st. 2). -/
  sameRightElsewhere : Bool
  /-- Residence in a municipality of the canton, whose centre decides (FZ čl. 42 st. 1, KZ čl. 29). -/
  resident : Bool
  /-- In a state the person cannot remove without another's help (FZ čl. 11 st. 2) and in a group of FZ čl. 12 st. 1. -/
  beneficiary : Bool
  /-- Needs constant care and help in meeting the needs of life (FZ čl. 41). -/
  needsConstantCare : Bool
  /-- Can have it in the own or another family (FZ čl. 41). -/
  careInFamily : Bool
  /-- Can have it in another way, for example by paying for it (FZ čl. 41). -/
  careOtherwise : Bool
  /-- One of the grounds of FZ čl. 42 st. 1 supports the placement (the opinion of the centre's expert team and others). -/
  expertGround : Bool
  /-- Possesses a motor vehicle (KZ čl. 3 st. 4). -/
  vehicle : Bool
  /-- Possesses a device by whose use some gain can be had (KZ čl. 3 st. 4). -/
  gainfulDevice : Bool

inductive Act where
  /-- The right to a place in an institution is exercised. -/
  | placed
  | notPlaced
  deriving DecidableEq, Repr

/-- FZ čl. 41 with 12, 42 st. 1 (quoted above). Conditions encoded: all named in the structure; `need` is what else the canton may ask for social need:
nothing on the reading adopted. Exceptions: FZ čl. 7 st. 1, 2 and 4. -/
def placementWith (need : Person → Prop) : Norm Person Act :=
  { source := federal "čl. 41"
    scope := fun s => (s.resident = true ∧ s.beneficiary = true ∧ s.needsConstantCare = true ∧ s.careInFamily = false ∧ s.careOtherwise = false ∧
      s.expertGround = true) ∧ need s
    exceptions :=
      [ { source := federal "čl. 7 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 7 st. 2", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 7 st. 4", holds := fun s => s.citizen = false } ]
    deontic := .permission fun _ a => a = .placed }

def placement : Norm Person Act := placementWith fun _ => True

/-- Who is not in social need by KZ čl. 3 st. 4. -/
def Excluded (s : Person) : Prop := s.vehicle = true ∨ s.gainfulDevice = true

/-- KZ čl. 3 st. 4 (quoted above), with čl. 3 st. 1, 4 item 3 and 28. Condition encoded: possession of a vehicle or of a gainful device. Compliant: the right to
a place is not exercised. -/
def notInNeed : Norm Person Act :=
  { source := cantonal "čl. 3 st. 4"
    scope := Excluded
    deontic := .duty fun _ a => a ≠ .placed }

/-- Witness: a citizen of 45 with a severe physical disability, resident in Sanski Most, without family, who needs constant care, for whom the centre's team
supports a place, and who still has an old car of hardly any value. They cannot pay for care. -/
def witness : Person :=
  { citizen := true, convictedOfListedCrime := false, sameRightElsewhere := false, resident := true, beneficiary := true, needsConstantCare := true,
    careInFamily := false, careOtherwise := false, expertGround := true, vehicle := true, gainfulDevice := false }

/-- The federal law opens the place to this person; the canton denies that they are in social need because of the car. -/
theorem conflict : GenuineConflict placement notInNeed :=
  ⟨witness, ⟨⟨⟨⟨rfl, rfl, rfl, rfl, rfl, rfl⟩, trivial⟩, by
        intro e h
        simp only [placement, placementWith, List.mem_cons, List.not_mem_nil, or_false] at h
        rcases h with h | h | h <;> subst h <;> simp [witness]⟩,
      Norm.applies_of_no_exceptions rfl (Or.inl rfl), .placed, rfl, fun hd => hd rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if the canton could say for the federal law who is in social need, the federal right would be missing and nothing would collide. -/
theorem no_collision_if_canton_defines_need (s : Person) : ¬ Collide (placementWith fun s => ¬ Excluded s) notInNeed s :=
  fun ⟨ha, hb, _⟩ => ha.1.2 hb.1

/-- KZ čl. 3 st. 4 confined to rights that rest on material need: it asks nothing about a place in an institution. -/
def notInMaterialNeed : Norm Person Act := { notInNeed with deontic := .duty fun _ _ => True }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_material_need_only (s : Person) : ¬ Collide placement notInMaterialNeed s :=
  fun ⟨_, _, _, _, hn⟩ => hn trivial

end BihLaw.Findings.Bih4288
