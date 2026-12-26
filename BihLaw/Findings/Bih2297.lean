import BihLaw.Defeasible

/-!
# BIH-2297: election of the mayor of a city formed of two or more municipalities in Unsko-sanski kanton: by the voters (USK Zakon o lokalnoj samoupravi čl. 24, 26 with FBiH law 19/08 čl. 4 st. 1) vs by the city council (Ustav Federacije BiH čl. VI.A st. 5 tač. b)

Formalized in MH-1740.

**Whether čl. 26 reaches the city mayor** (decided first, as the issue asks): it does.
* Čl. 24 gives the word its meaning for the rest of the law: 'u općini je općinski načelnik, a u gradu – gradonačelnik (u daljnjem tekstu:
  načelnik)'. Čl. 26 applies 19/08 'na izbor načelnika'.
* The law keeps the two apart where it wants to: čl. 25 has only the 'općinski načelnik', čl. 21 st. 1 tač. j the 'općinskog
  načelnika/gradonačelnika'. Čl. 18 st. 1 has the voters of the 'općine/grada' elect the council too.
* That 19/08 itself speaks of municipal mayors only (title, čl. 1) does not limit čl. 26: for a city mayor its rules apply because the cantonal
  law says so, not of their own force. The norm that collides is therefore the cantonal one.
* The reading not taken: čl. 26 means municipal mayors only (`no_collision_if_only_municipal`).

Modelling choices.
* Situation: a unit of local self-government in the canton whose mayor is to be elected; a city by the number of municipalities that formed it.
  USK čl. 8 st. 2 has both kinds: 'na osnovu sporazuma o udruživanju dviju ili više općina, odnosno odluke općinskog vijeća općine'.
* The Constitution's city is one for 'područje dvije ili više općina' (čl. VI.A st. 1). A city that one municipality became is outside the norm
  (`no_collision_single_municipality`).
* The Constitution's own rules for Sarajevo (čl. VI.B) and Mostar (čl. VI.C) concern cities of other cantons and are left out.
* The reservation 'osim ako nije drugačije propisano ovim Ustavom' stands in st. 4, on the council, and names the Constitution only.
* The federal Constitution and a cantonal law: neither the later nor the special one prevails. The Constitution is the higher act.
-/

namespace BihLaw.Findings.Bih2297

open BihLaw

/-- A unit of local self-government in the canton (USK čl. 3). -/
inductive LocalUnit where
  | municipality
  /-- a city, by the number of municipalities that formed it -/
  | city (municipalities : Nat)
  deriving Repr

/-- A unit and whether its mayor is to be elected. -/
structure Case where
  place : LocalUnit
  mayorToBeElected : Bool
  deriving Repr

/-- Who elects the mayor. One office has one election. -/
inductive Elector where
  | voters
  | council
  deriving Repr, DecidableEq

/-- USK čl. 26: "Na izbor načelnika … primjenjuju se odredbe Zakona o izboru, prestanku mandata, opozivu i zamjeni načelnika općina u Federaciji Bosne i
Hercegovine", with čl. 24: "Izvršni organ jedinice lokalne samouprave u općini je općinski načelnik, a u gradu – gradonačelnik (u daljnjem tekstu:
načelnik)." The provision applied, 19/08 čl. 4 st. 1: "Načelnik se bira direktnim izborom od birača upisanih u Centralni birački spisak u toj
općini." Condition: the mayor of a municipality or of a city is to be elected. In force on 28. 5. 2011 (čl. 101, issue of 20. 5. 2011). -/
def cantonLaw : Norm Case Elector :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona",
                gazette := "Službeni glasnik Unsko-sanskog kantona 8/11", article := "čl. 26" }
    enacted := 20110528
    scope := fun c => c.mayorToBeElected = true
    deontic := .duty fun _ e => e = .voters }

/-- Constitution čl. VI.A st. 5 tač. b: "Gradsko vijeće: … bira gradonačelnika". Condition (st. 1): "Za područje dvije ili više općina koje su urbano i
teritorijalno povezane svakodnevnim potrebama građana, formira se grad kao jedinica lokalne uprave i samouprave, u skladu sa federalnim zakonom." -/
def constitution : Norm Case Elector :=
  { source := { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 1/94 … 88/08", article := "čl. VI.A st. 5 tač. b" }
    scope := fun c => c.mayorToBeElected = true ∧ ∃ n, c.place = .city n ∧ 2 ≤ n
    deontic := .duty fun _ e => e = .council }

/-- For the mayor of every city of two or more municipalities the two collide. -/
theorem collide (n : Nat) (h : 2 ≤ n) : Collide cantonLaw constitution ⟨.city n, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, n, rfl, h⟩,
    fun _ hc => Elector.noConfusion (hc.1.symm.trans hc.2)⟩

/-- The witness in words: two municipalities of the canton have united in a city (USK čl. 8 st. 2) and its first mayor is to be elected. The cantonal
law has the voters elect; the Constitution has the city council do so. -/
theorem conflict : GenuineConflict cantonLaw constitution :=
  ⟨⟨.city 2, true⟩, collide 2 (Nat.le_refl 2), unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a municipality, or a city that one municipality became, is outside čl. VI.A, and nothing collides. -/
theorem no_collision_single_municipality {c : Case} (h : c.place = .municipality ∨ c.place = .city 1) : ¬ Collide cantonLaw constitution c := by
  intro hc
  obtain ⟨n, hn, h2⟩ := hc.2.1.1.2
  rcases h with h | h
  · exact LocalUnit.noConfusion (h.symm.trans hn)
  · have h1 : 1 = n := LocalUnit.city.inj (h.symm.trans hn)
    omega

/-- The reading not taken: čl. 26 applies 19/08 to municipal mayors only. -/
def cantonLawMunicipal : Norm Case Elector :=
  { cantonLaw with scope := fun c => c.mayorToBeElected = true ∧ c.place = .municipality }

theorem no_collision_if_only_municipal (c : Case) : ¬ Collide cantonLawMunicipal constitution c := by
  intro hc
  obtain ⟨n, hn, _⟩ := hc.2.1.1.2
  exact LocalUnit.noConfusion (hc.1.1.2.symm.trans hn)

end BihLaw.Findings.Bih2297
