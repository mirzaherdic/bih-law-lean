import BihLaw.Defeasible

/-!
# BIH-1645, cross-check (MH-1497)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

The accessibility decree of the Government of Hercegbosanska županija (2/17) follows the federal one (48/09) article by
article with other measures in places, and its čl. 67 ends the application of the federal decree to the buildings the
canton or its municipalities give permits for. The federal decree binds all public, business and residential buildings
it lists and has federal and cantonal inspectors supervise it. The question here is a building whose lift meets the
cantonal decree and not the federal one.

The buildings, the permits and the transitional rules defined here serve the modules of BIH-1646 and BIH-1647 too.
-/

namespace BihLaw.Findings.Bih1645CrossCheck

/-! ## The building -/

/-- What the building is for, by the lists of čl. 5 of the two decrees. -/
inductive Purpose where
  /-- a public or business building both lists name (a health centre, a school, a bank branch, …) -/
  | publicBoth
  /-- one only the federal list names ('građevina nautičkog turizma', 'tehnologijski park', 'krematorij', …) -/
  | publicFederalOnly
  /-- a small venue of čl. 49 st. 1 of both (under 80 seats, under 400 m², …) -/
  | smallVenue
  /-- a residential, or a residential and business, building with this many flats -/
  | residential (flats : Nat)
  /-- anything else (a family house, a barn) -/
  | other
  deriving DecidableEq

/-- Who issues the location permit, the location information or the building permit. -/
inductive PermitBy where
  /-- the Ministry of Construction of Hercegbosanska županija -/
  | ministryK10
  /-- the municipal service for construction in whose area the building is built, in that canton -/
  | municipalityK10
  /-- a federal body, or a body of another canton -/
  | otherBody
  deriving DecidableEq

/-- The work done on the building. -/
inductive Work where
  | newBuilding
  | reconstruction
  /-- none: the building stands as it was -/
  | none
  deriving DecidableEq

structure Building where
  purpose : Purpose
  permitBy : PermitBy
  work : Work
  /-- the day the request for the building permit was filed with the main design (`YYYYMMDD`) -/
  requestFiled : Nat
  /-- a nature protection regime covers the building or its area, and the decree would endanger its aims (čl. 53) -/
  natureProtected : Bool
  /-- heritage under reconstruction, the measures would harm its monument value, and the heritage institution has given
  its consent (čl. 52) -/
  heritageWaiver : Bool
  /-- a small venue under reconstruction for which the permit lays down a departure (čl. 49 st. 4) -/
  venueWaiver : Bool

/-! ## Sources and dates -/

def k10Act : String :=
  "Uredba o osiguranju uvjeta i načina nesmetanog pristupa, kretanja, boravka i rada osoba smanjenih tjelesnih mogućnosti i osobama smanjene pokretljivosti te uvjetima i načinu jednostavne prilagodbe građevina"

def fbihAct : String :=
  "Uredba o prostornim standardima, urbanističko-tehničkim uvjetima i normativima za sprječavanje stvaranja arhitektonsko-urbanističkih prepreka za osobe sa umanjenim tjelesnim mogućnostima"

def k10Source (article : String) : Source where
  jurisdiction := .canton "10"
  rank := .bylaw
  act := k10Act
  gazette := "Narodne novine Hercegbosanske županije 2/17"
  article := article

def fbihSource (article : String) : Source where
  jurisdiction := .fbih
  rank := .bylaw
  act := fbihAct
  gazette := "Službene novine Federacije BiH 48/09, 99/14"
  article := article

/-- 2/17 is of 28. 2. 2017; in force 'osmog dana od dana objave' (čl. 68). -/
def k10InForce : Nat := 20170308

/-- 48/09 is of 27. 7. 2009; in force 'osmog dana od dana objave' (čl. 68). -/
def fbihInForce : Nat := 20090804

/-! ## Which buildings the decrees reach -/

/-- FBiH čl. 5 st. 1: 'Obaveze iz ove Uredbe odnose se na građevine javne i poslovne namjene, te na građevine stambene i
stambeno-poslovne namjene.' St. 2 lists the first; st. 3: 's deset i više stanova'; st. 5: 'i druge građevine određene
ovom Uredbom' (čl. 49 st. 1). No condition about who issues the permit. -/
def FederalCovers (b : Building) : Prop :=
  match b.purpose with
  | .publicBoth | .publicFederalOnly | .smallVenue => True
  | .residential n => 10 ≤ n
  | .other => False

/-- K10 čl. 5, the same lists without the buildings only the federal one names. -/
def CantonalPurpose (b : Building) : Prop :=
  match b.purpose with
  | .publicBoth | .smallVenue => True
  | .residential n => 10 ≤ n
  | .publicFederalOnly | .other => False

/-- K10 čl. 1 st. 2: 'Ova Uredba odnosi se na građevine iz stavka 1. ovog članka za koju lokacijsku dozvolu, lokacijsku
informaciju odnosno građevinsku dozvolu izdaje Ministarstvo graditeljstva, obnove, prostornog uređenja i zaštite okoliša
Hercegbosanske županije ili općinska služba nadležne za poslove graditeljstva na čijem se području građevina gradi.' -/
def CantonalCovers (b : Building) : Prop :=
  CantonalPurpose b ∧ (b.permitBy = .ministryK10 ∨ b.permitBy = .municipalityK10)

/-- The building is designed and built, or rebuilt, now: 'obaveznim projektovanjem i izvođenjem' (čl. 2 st. 1 of both;
čl. 51 for reconstruction). The duty to adapt what stood before (čl. 65) is left out of both norms. -/
def BeingBuilt (b : Building) : Prop := b.work = .newBuilding ∨ b.work = .reconstruction

/-- čl. 52 and čl. 53 st. 1 are the same in both decrees; čl. 49 st. 4 too. -/
def commonExceptions (src : String → Source) : List (Exception Building) :=
  [ { source := src "čl. 53 st. 1", holds := fun b => b.natureProtected = true },
    { source := src "čl. 52", holds := fun b => b.work = .reconstruction ∧ b.heritageWaiver = true },
    { source := src "čl. 49 st. 4",
      holds := fun b => b.purpose = .smallVenue ∧ b.work = .reconstruction ∧ b.venueWaiver = true } ]

/-- K10 čl. 64: 'Na temelju glavnog projekta … prema odredbama Uredbe o prostornim standardima … ("Službene novine
Federacije BiH", broj 48/09 i 99/14) izdat će se građevinska dozvola, ako je zahtjev … zajedno s glavnim projektom
podnesen do dana stupanja na snagu ove Uredbe.' -/
def k10Transitional : Exception Building where
  source := k10Source "čl. 64"
  holds b := b.requestFiled ≤ k10InForce

/-- FBiH čl. 64: the same for designs under the earlier decree 10/04. -/
def fbihTransitional : Exception Building where
  source := fbihSource "čl. 64"
  holds b := b.requestFiled ≤ fbihInForce

def k10Exceptions : List (Exception Building) := k10Transitional :: commonExceptions k10Source

def fbihExceptions : List (Exception Building) := fbihTransitional :: commonExceptions fbihSource

/-- The witness building of the three modules: a new health centre (čl. 5 st. 2 item 5 of both) for which a municipal
service in Kanton 10 gives the permit, on a request of 1. 3. 2024, with no protection regime. -/
def healthCentre : Building where
  purpose := .publicBoth
  permitBy := .municipalityK10
  work := .newBuilding
  requestFiled := 20240301
  natureProtected := false
  heritageWaiver := false
  venueWaiver := false

theorem healthCentre_no_k10_exception : ∀ e ∈ k10Exceptions, ¬ e.holds healthCentre := by
  simp [k10Exceptions, commonExceptions, k10Transitional, healthCentre, k10InForce]

theorem healthCentre_no_fbih_exception : ∀ e ∈ fbihExceptions, ¬ e.holds healthCentre := by
  simp [fbihExceptions, commonExceptions, fbihTransitional, healthCentre, fbihInForce]

/-! ## The lift -/

/-- What is built: the lift that is to be the accessible one (čl. 12 st. 5 FBiH, st. 4 K10: with several lifts, one),
and whether everything else in the building meets each decree. Lengths in millimetres. -/
structure Built where
  cabinWidth : Nat
  cabinDepth : Nat
  doorWidth : Nat
  /-- how far from the level of the floor the lift stops ('vertikalna preciznost zaustavljanja') -/
  stopOffset : Nat
  /-- every other measure of the cantonal decree is met -/
  restK10 : Bool
  /-- every other measure of the federal decree is met -/
  restFbih : Bool

/-- The lift measures of K10 čl. 12 st. 2 item 1 ('najmanje 110 x 140 cm') and item 2 ('najmanje 90 cm'). The
paragraph has no item on the precision of stopping; the rest of it is in `restK10`. -/
def MeetsK10 (c : Built) : Prop :=
  1100 ≤ c.cabinWidth ∧ 1400 ≤ c.cabinDepth ∧ 900 ≤ c.doorWidth ∧ c.restK10 = true

/-- FBiH čl. 12 st. 3 items 3 and 4 (the same measures) and item 5: 'vertikalnu preciznost zaustavljanja u odnosu na
završnu površinu ploče etaže od max. ± 0,5 cm'. Čl. 1 st. 2 (the decree does not limit 'primjenu uvjeta većeg stepena
pristupačnosti') adds nothing: a lift that stops further from the floor is not more accessible. -/
def MeetsFbih (c : Built) : Prop :=
  1100 ≤ c.cabinWidth ∧ 1400 ≤ c.cabinDepth ∧ 900 ≤ c.doorWidth ∧ c.stopOffset ≤ 5 ∧ c.restFbih = true

/-- K10 čl. 67: 'Stupanjem na snagu ove Uredbe prestaje primjena Uredba o prostornim standardima … ("Službene novine
Federacije BiH", broj 48/09 i 99/14) na građevine iz članka 1. stavak (2) ove Uredbe.' Read as what it gives the
investor: such a building may be built by the cantonal decree alone, whether or not it meets the federal one. It names
the federal decree, so it `overrides` it; within the framework this orders only norms of one legal order. -/
def federalDecreeEnds : Norm Building Built where
  source := k10Source "čl. 67; čl. 1 st. 2"
  enacted := k10InForce
  scope b := CantonalCovers b ∧ BeingBuilt b
  exceptions := k10Exceptions
  overrides := fun src => src.act = fbihAct
  deontic := .permission fun _ c => MeetsK10 c

/-- FBiH čl. 5 st. 1 with čl. 2 st. 1 ('obaveznim projektovanjem i izvođenjem tih građevina na način da sadrže obavezne
uvjete pristupačnosti'), shown on the lift of čl. 12 st. 3. Čl. 59 has 'nadležna federalna i kantonalna uprava za
inspekcijske poslove' supervise it: the decree means to bind buildings in the cantons, whoever gives the permit. -/
def federalDuties : Norm Building Built where
  source := fbihSource "čl. 5 st. 1; čl. 12 st. 3 tač. 5; čl. 59"
  enacted := fbihInForce
  scope b := FederalCovers b ∧ BeingBuilt b
  exceptions := fbihExceptions
  deontic := .duty fun _ c => MeetsFbih c

/-- A lift that stops 1 cm off the floor and is otherwise as both decrees ask. -/
def looseLift : Built := ⟨1100, 1400, 900, 10, true, true⟩

/-- **Witness**: a new health centre with a municipal permit in Kanton 10, whose lift stops 1 cm off the floor. By čl. 67
of the cantonal decree the federal one is not applied and the building is lawful; by čl. 5 st. 1 and čl. 12 st. 3 item 5
of the federal decree the lift must stop within 0,5 cm. The norms are of two legal orders and neither yields. -/
theorem conflict : GenuineConflict federalDecreeEnds federalDuties := by
  refine ⟨healthCentre, ⟨⟨?_, healthCentre_no_k10_exception⟩, ⟨?_, healthCentre_no_fbih_exception⟩, looseLift, ?_, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  · exact ⟨⟨trivial, Or.inr rfl⟩, Or.inl rfl⟩
  · exact ⟨trivial, Or.inl rfl⟩
  · simp [MeetsK10, looseLift]
  · simp [MeetsFbih, looseLift]

/-- Every building the cantonal decree covers is one the federal decree covers: čl. 67 takes no building the federal
decree had left free. -/
theorem cantonal_within_federal (b : Building) (h : CantonalCovers b) : FederalCovers b := by
  obtain ⟨h, _⟩ := h
  unfold CantonalPurpose at h
  unfold FederalCovers
  cases hp : b.purpose <;> simp_all

end BihLaw.Findings.Bih1645CrossCheck
