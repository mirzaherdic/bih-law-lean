import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1677: person entitled to prescribe medical devices as founder and owner of a pharmacy: allowed (FBiH Zakon o apotekarskoj djelatnosti čl. 11 st. 1) vs may not be owner or co-owner, if the pharmacy trades in medical devices (FBiH rulebook on specialised shops 41/12 čl. 3 with čl. 21)

Formalized in MH-1245.

Law (40/10):
* čl. 11 st. 1: 'Apoteku zdravstvenu ustanovu može osnovati općina, kanton, domaće i strano fizičko, odnosno pravno lice u svim oblicima
  svojine.' St. 2 leaves details of founding to cantonal regulations, none to the federal minister. The Zakon o zdravstvenoj zaštiti
  (46/10, 75/13) čl. 53 st. 6 says the same of natural persons. Neither bars a profession.
* čl. 9 st. 1: retail trade in medical devices is done in pharmacies, among others.

Rulebook (41/12):
* čl. 3: 'Stručno lice koje ima pravo propisivanja medicinskih sredstava ne može biti vlasnik ili suvlasnik specijalizirane trgovine za promet
  na malo medicinskim sredstvima …', in part 'I - OPĆE ODREDBE' (čl. 1 to 6).
* čl. 21: 'Odredbe ovog pravilnika u dijelu općih odredbi, kao i odredbe koje uređuju uvjete prostora, opreme, kadra i vođenje evidencija
  shodno se primjenjuju i na apoteke koje se bave prometom medicinskih sredstava na malo.'

Readings.
* 'Shodno'. Čl. 21 names the general provisions as a part, beside the rules on premises, equipment, staff and records, so it calls for čl. 3
  among six short articles, of which čl. 3 to 5 hold the substantive rules on retail trade in devices. 'Shodno' adapts a rule to its new
  object ('apoteka' for 'specijalizirana trgovina'); the reason of the ban, that who prescribes should not profit from the sale, is
  the same in a pharmacy. That the law allows such an owner is the conflict, not a reason why the rule does not fit. The other reading,
  on which čl. 3 is left out because the law itself names the founders, is `banShopsOnly`; on it nothing collides
  (`no_collision_if_not_carried_over`). It is the doubt the finding keeps.
* Founding includes owning. 'U svim oblicima svojine' speaks of ownership; the pharmacy rulebook 44/12 čl. 47a calls the person
  'osnivač-vlasnik'; the Zakon o zdravstvenoj zaštiti čl. 60 st. 2 and čl. 81 st. 2 speak of the 'vlasnik' of an institution.

Modelling choices.
* Situation: a would-be founder and what is to be founded. Whether the person may prescribe medical devices is a fact given by other
  regulations. Conduct: whether the person becomes owner or co-owner.
* Private practice is outside: there only a master of pharmacy may be the holder (law čl. 20, 21). Specialised shops are outside the
  law's čl. 11, so the ban on owning them is not claimed (`no_collision_shop`).
* Priority: law above bylaw; *lex superior* names the norm to apply (`prevails`) and does not settle. The rulebook's basis, law
  čl. 24 st. 5, covers premises, equipment and staff of specialised shops, neither ownership nor pharmacies. No clause yields.
-/

namespace BihLaw.Findings.Bih1677

open BihLaw

/-- What is founded. -/
inductive Establishment where
  /-- apoteka zdravstvena ustanova -/
  | pharmacyInstitution
  /-- apoteka u privatnoj praksi -/
  | privatePharmacy
  /-- specijalizirana trgovina za promet na malo medicinskim sredstvima -/
  | specialisedShop
  deriving DecidableEq, Repr

inductive Founder where
  | municipality
  | canton
  | naturalPerson
  | legalPerson
  /-- Any other founder, e.g. the Federation, which čl. 11 st. 1 does not name. -/
  | other
  deriving DecidableEq, Repr

structure Founding where
  establishment : Establishment
  founder : Founder
  /-- The founder is a 'stručno lice koje ima pravo propisivanja medicinskih sredstava'. -/
  prescribesDevices : Bool
  /-- The establishment trades in medical devices at retail. -/
  sellsDevices : Bool
  deriving DecidableEq, Repr

/-- Whether the founder becomes owner or co-owner of the establishment. -/
structure Ownership where
  owns : Bool
  deriving DecidableEq, Repr

/-- Law čl. 11 st. 1 (quoted above). Conditions encoded: a pharmacy as health care institution; a founder of one of the four named kinds.
Allowed: founding it as owner or co-owner. In force 22. 7. 2010. -/
def mayFound : Norm Founding Ownership :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o apotekarskoj djelatnosti",
                gazette := "Službene novine Federacije BiH 40/10", article := "čl. 11 st. 1" }
    enacted := 20100722
    scope := fun f => f.establishment = .pharmacyInstitution ∧ f.founder ≠ .other
    deontic := .permission fun _ o => o.owns = true }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za specijalizirane trgovine za promet medicinskim sredstvima na malo",
    gazette := "Službene novine Federacije BiH 41/12", article }

/-- Rulebook čl. 3 with čl. 21 (quoted above). Conditions encoded: a natural person entitled to prescribe medical devices; a specialised
shop, or a pharmacy of any form that trades in medical devices at retail. Compliant: the person is not owner or co-owner.
In force 24. 5. 2012. -/
def prescriberBan : Norm Founding Ownership :=
  { source := rulebookSource "čl. 3, čl. 21"
    enacted := 20120524
    scope := fun f => f.founder = .naturalPerson ∧ f.prescribesDevices = true ∧
      (f.establishment = .specialisedShop ∨ f.sellsDevices = true)
    deontic := .duty fun _ o => o.owns = false }

/-- Witness: a doctor of medicine entitled to prescribe medical devices founds a pharmacy as a health care institution, in private
ownership, which also sells medical devices. -/
def witness : Founding :=
  { establishment := .pharmacyInstitution, founder := .naturalPerson, prescribesDevices := true, sellsDevices := true }

/-- The law lets any natural person found and own the pharmacy; the rulebook forbids this doctor to be its owner. A law and a bylaw, neither
yields: genuine. -/
theorem conflict : GenuineConflict mayFound prescriberBan :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Founder.noConfusion h⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl⟩,
      ⟨true⟩, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply; this does not settle the collision. -/
theorem prevails : Prevails mayFound prescriberBan witness :=
  (superior_beats_posterior (a := mayFound) (b := prescriberBan) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Founder.noConfusion h⟩)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl⟩)).2

/-- Control: a founder without the right to prescribe medical devices is free under both. -/
theorem no_collision_not_prescriber (f : Founding) (h : f.prescribesDevices = false) : ¬ Collide mayFound prescriberBan f :=
  fun ⟨_, ⟨⟨_, hp, _⟩, _⟩, _⟩ => Bool.noConfusion (h.symm.trans hp)

/-- Control: a pharmacy that does not trade in medical devices is outside čl. 21. -/
theorem no_collision_no_devices (f : Founding) (h : f.sellsDevices = false) : ¬ Collide mayFound prescriberBan f := by
  intro ⟨⟨⟨he, _⟩, _⟩, ⟨⟨_, _, hs⟩, _⟩, _⟩
  cases hs with
  | inl hs => exact Establishment.noConfusion (he.symm.trans hs)
  | inr hs => exact Bool.noConfusion (h.symm.trans hs)

/-- Control: the law's čl. 11 says nothing on who may own a specialised shop. -/
theorem no_collision_shop (f : Founding) (h : f.establishment = .specialisedShop) : ¬ Collide mayFound prescriberBan f :=
  fun ⟨⟨⟨he, _⟩, _⟩, _⟩ => Establishment.noConfusion (h.symm.trans he)

/-- The reading not taken: 'shodno' leaves čl. 3 to the specialised shops. -/
def banShopsOnly : Norm Founding Ownership :=
  { prescriberBan with
    scope := fun f => f.founder = .naturalPerson ∧ f.prescribesDevices = true ∧ f.establishment = .specialisedShop }

/-- On that reading nothing collides. -/
theorem no_collision_if_not_carried_over (f : Founding) : ¬ Collide mayFound banShopsOnly f :=
  fun ⟨⟨⟨he, _⟩, _⟩, ⟨⟨_, _, hs⟩, _⟩, _⟩ => Establishment.noConfusion (he.symm.trans hs)

end BihLaw.Findings.Bih1677
