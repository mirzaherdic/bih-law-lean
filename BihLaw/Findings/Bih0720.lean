import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0720: a fence toward the neighbours above 1,0 m and up to 1,6 m, only on an urban planning consent (čl. 114 st. 1 tač. c, st. 2) or without any act (čl. 114 st. 8 tač. b, c)

Zeničko-dobojski kanton, Zakon o prostornom uređenju i građenju (Službene novine Zeničko-dobojskog kantona 17/23,
12/26; the articles below are text of 17/23, 12/26 changed only čl. 9):

* čl. 114 st. 1 tač. c: "Odobrenje za građenje nije potrebno za: … c) pomoćne građevine koje se grade na parceli za
  koju je izdato odobrenje za građenje ili urbanistička saglasnost koja vrijedi kao odobrenje za građenje, a
  namijenjene su redovnoj upotrebi porodične kuće i objekata iz tačke a), što podrazumijeva: … ograda i potpornih
  zidova prema susjedima visine iznad 1,0 m do 3,0 m od nivoa tla"
* čl. 114 st. 2: "Za radove iz stava (1) ovog člana izdaje se urbanistička saglasnost koja u ovim slučajevima važi kao
  odobrenje za građenje."
* čl. 114 st. 8: "Odobrenje za građenje, kao ni urbanistička saglasnost, odnosno lokacijska informacija nisu potrebni
  za sljedeće zahvate: … b) uređenje okućnice porodičnog stambenog objekta za koji je izdato odobrenje za građenje, što
  podrazumijeva građenje: ograda prema susjedima i potpornih zidova visine do 1,6 m od nivoa tla, … c) ograda prema
  susjedima visine do 1,6 m od nivoa tla na parcelama koje se nalaze u privatnom vlasništvu"

**The prohibition side** is not in the words of st. 2 alone ("izdaje se"); it is read from
* čl. 113 st. 2: "Investitor i izvođač može pristupiti građenju građevine na osnovu odobrenja za građenje, osim u
  slučajevima iz člana 114. ovog zakona, kada se građenje građevine može vršiti na osnovu izdate urbanističke
  saglasnosti koja važi kao odobrenje za građenje.";
* čl. 144 st. 1: "Građenje građevine bez odobrenja za građenje nije dozvoljeno.";
* čl. 172 st. 1 tač. d, the fine for the investor who "pristupi građenju bez odobrenja za građenje … ili urbanističke
  saglasnosti, (član 114. stav (2))" (st. 2: natural persons too).
So the works of st. 1 may be begun only on the consent valid as the permit (or on a building permit itself).

**Priority.** One act, one rank, no clause: st. 8 does not say "izuzetno", and neither paragraph names the other. The
conditions cross: a fence of 2,5 m is only in st. 1 tač. c, a fence of 0,8 m only in st. 8.

**Doubt.** A reader may take st. 1 tač. c as beginning where st. 8 ends (1,6 m); its words say "iznad 1,0 m".
-/

namespace BihLaw.Findings.Bih0720

open BihLaw

inductive Kind where
  /-- "ograda" -/
  | fence
  /-- "potporni zid" -/
  | retainingWall

/-- The act issued for the parcel (and the house on it). -/
inductive ParcelAct where
  | none
  /-- "odobrenje za građenje" -/
  | buildingPermit
  /-- "urbanistička saglasnost koja vrijedi kao odobrenje za građenje" -/
  | consentAsPermit

/-- A fence or retaining wall to be built, by the facts čl. 114 st. 1 tač. c and st. 8 tač. b and c test. -/
structure Work where
  kind : Kind
  /-- "prema susjedima" -/
  towardNeighbours : Bool
  /-- "visine … od nivoa tla", in centimetres -/
  heightCm : Nat
  /-- the act "izdato" for the parcel and its house -/
  parcelAct : ParcelAct
  /-- "namijenjene su redovnoj upotrebi porodične kuće i objekata iz tačke a)" (st. 1 tač. c) -/
  servesHouse : Bool
  /-- "uređenje okućnice porodičnog stambenog objekta" (st. 8 tač. b) -/
  familyHouseYard : Bool
  /-- "na parcelama koje se nalaze u privatnom vlasništvu" (st. 8 tač. c) -/
  privateParcel : Bool

/-- How the investor begins building. -/
structure Building where
  /-- on a building permit -/
  onPermit : Bool
  /-- on an urban planning consent valid as the building permit -/
  onConsent : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službene novine Zeničko-dobojskog kantona 17/23, 12/26", article }

/-- čl. 114 st. 1 tač. c with st. 2 (and čl. 113 st. 2, čl. 144 st. 1, čl. 172 st. 1 tač. d).

Conditions encoded: a fence or retaining wall (both kinds, so no condition on `kind`) toward the neighbours; height
"iznad 1,0 m do 3,0 m"; a parcel with a building permit or a consent valid as one; for the regular use of the family
house or a building of tač. a. Compliant: building begins on the consent, or on a building permit, the general rule. -/
def onlyOnConsent : Norm Work Building :=
  { source := src "čl. 114 st. 1 tač. c, st. 2",
    scope := fun w => w.towardNeighbours = true ∧ 100 < w.heightCm ∧ w.heightCm ≤ 300 ∧
      w.parcelAct ≠ .none ∧ w.servesHouse = true,
    deontic := .duty fun _ b => b.onConsent = true ∨ b.onPermit = true }

/-- čl. 114 st. 8 tač. c: "ograda prema susjedima visine do 1,6 m od nivoa tla na parcelama koje se nalaze u privatnom
vlasništvu". Conditions encoded: a fence (not a wall), toward the neighbours, up to 1,6 m, a private parcel. Allows:
building without permit or consent. -/
def noActPrivateParcel : Norm Work Building :=
  { source := src "čl. 114 st. 8 tač. c",
    scope := fun w => w.kind = .fence ∧ w.towardNeighbours = true ∧ w.heightCm ≤ 160 ∧ w.privateParcel = true,
    deontic := .permission fun _ _ => True }

/-- čl. 114 st. 8 tač. b: "uređenje okućnice porodičnog stambenog objekta za koji je izdato odobrenje za građenje, što
podrazumijeva građenje: ograda prema susjedima i potpornih zidova visine do 1,6 m od nivoa tla". Conditions encoded:
the yard of a family house with a building permit; a fence toward the neighbours, or any retaining wall; up to 1,6 m.
Allows: building without permit or consent. -/
def noActYard : Norm Work Building :=
  { source := src "čl. 114 st. 8 tač. b",
    scope := fun w => w.familyHouseYard = true ∧ w.parcelAct = .buildingPermit ∧
      (w.kind = .retainingWall ∨ w.towardNeighbours = true) ∧ w.heightCm ≤ 160,
    deontic := .permission fun _ _ => True }

/-- A 1,3 m fence toward the neighbour at a family house built on a building permit, on a private parcel. -/
def fence130 : Work :=
  { kind := .fence, towardNeighbours := true, heightCm := 130, parcelAct := .buildingPermit, servesHouse := true,
    familyHouseYard := true, privateParcel := true }

/-- The same fence 2,5 m high: only st. 1 tač. c. -/
def fence250 : Work := { fence130 with heightCm := 250 }

/-- The same fence 0,8 m high: only st. 8. -/
def fence80 : Work := { fence130 with heightCm := 80 }

theorem fence130_needs_consent : onlyOnConsent.applies fence130 :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide, fun h => ParcelAct.noConfusion h, rfl⟩

theorem fence250_needs_consent : onlyOnConsent.scope fence250 :=
  ⟨rfl, by decide, by decide, fun h => ParcelAct.noConfusion h, rfl⟩

theorem fence80_outside : ¬ onlyOnConsent.scope fence80 := fun h => absurd h.2.1 (by decide)

/-- Building with neither act: allowed by st. 8, forbidden by st. 1 tač. c with st. 2. -/
theorem without_act_unlawful :
    ¬ ((({ onPermit := false, onConsent := false } : Building).onConsent = true) ∨
      (({ onPermit := false, onConsent := false } : Building).onPermit = true)) := by decide

/-- The witness: the owner of a family house built on a building permit, on a privately owned parcel, puts up a 1,3 m
fence toward the neighbour. It is above 1,0 m and up to 3,0 m, on a permitted parcel and for the house's regular use, so
čl. 114 st. 1 tač. c with st. 2 lets it be begun only on the urban planning consent; it is a fence toward the neighbour
up to 1,6 m on a private parcel, so st. 8 tač. c lets it be built without permit or consent. The conditions cross and no
clause orders the paragraphs. -/
theorem conflict : GenuineConflict noActPrivateParcel onlyOnConsent :=
  ⟨fence130,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl⟩, fence130_needs_consent,
      ⟨{ onPermit := false, onConsent := false }, trivial, without_act_unlawful⟩⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := fence80) ⟨rfl, rfl, by decide, rfl⟩ fence80_outside)
      (not_moreSpecific_of (t := fence250) fence250_needs_consent fun h => absurd h.2.2.1 (by decide))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same fence under st. 8 tač. b: it is part of the yard of a family house with a building permit. -/
theorem conflict_yard : GenuineConflict noActYard onlyOnConsent :=
  ⟨fence130,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr rfl, by decide⟩, fence130_needs_consent,
      ⟨{ onPermit := false, onConsent := false }, trivial, without_act_unlawful⟩⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := fence80) ⟨rfl, rfl, Or.inr rfl, by decide⟩ fence80_outside)
      (not_moreSpecific_of (t := fence250) fence250_needs_consent fun h => absurd h.2.2.2 (by decide))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: outside the overlap of the two bands (above 1,0 m and up to 1,6 m) the paragraphs never collide. -/
theorem no_collision_outside_band (w : Work) (h : w.heightCm ≤ 100 ∨ 160 < w.heightCm) :
    ¬ Collide noActPrivateParcel onlyOnConsent w ∧ ¬ Collide noActYard onlyOnConsent w := by
  constructor
  · intro ⟨ha, hb, _⟩
    have h1 : w.heightCm ≤ 160 := ha.1.2.2.1
    have h2 : 100 < w.heightCm := hb.1.2.1
    omega
  · intro ⟨ha, hb, _⟩
    have h1 : w.heightCm ≤ 160 := ha.1.2.2.2
    have h2 : 100 < w.heightCm := hb.1.2.1
    omega

end BihLaw.Findings.Bih0720
