import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2280: a city founded from a single municipality (FBiH 49/06 čl. 5 st. 2, 4) and the city for two or more (FBiH Constitution čl. VI.A st. 1)

Formalized in MH-1704. **The result turns on a reading the text leaves open**, so both readings are proved and the finding stays a candidate.

Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 49/06, 51/09; "49/06"):
* čl. 5 st. 1: 'Grad je jedinica lokalne samouprave koja predstavlja urbanu, infrastrukturnu cjelinu povezanu svakodnevnim potrebama
  stanovništva.'
* čl. 5 st. 2: 'Grad se, osim ustavom, uspostavlja federalnim zakonom na osnovu sporazuma o udruživanju dviju ili više općina, odnosno odluke
  općinskog vijeća općine koja ispunjava propisane kriterije stava 1. ovog člana, a koja ima najmanje 30.000 stanovnika, odnosno u čijem
  gradskom središtu kao zaokruženom urbanom području živi najmanje 10.000 stanovnika.'
* čl. 5 st. 4: 'Izuzetno od uvjeta iz st. 1. i 2. ovog člana, gradom se može proglasiti općina od posebnog historijskog i kulturnog značaja.'

Ustav Federacije Bosne i Hercegovine:
* čl. VI.A st. 1: 'Za područje dvije ili više općina koje su urbano i teritorijalno povezane svakodnevnim potrebama građana, formira se grad
  kao jedinica lokalne uprave i samouprave, u skladu sa federalnim zakonom.'
* čl. VI.A st. 4: 'Osim ako nije drugačije propisano ovim Ustavom, grad ima gradsko vijeće koje se sastoji od jednakog broja vijećnika iz
  svake općine, …'

**Closed reading** (`conflict`, `conflict_historic`): čl. VI.A says what a city is, so the federal legislature may found one only for two or
more municipalities. For it: the council of st. 4 and the powers 'koje prenesu općine' presuppose several municipalities, and st. 4 lets
only the Constitution itself provide otherwise, as čl. VI.B and VI.C do for Sarajevo and Mostar.

**Open reading** (`no_conflict_if_open`): st. 1 says when a city is formed for several municipalities and is silent on one municipality. For
it: no word such as 'samo', the reference to federal law, and that 49/06 can use 'grad' for a municipality with the title of a city.
-/

namespace BihLaw.Findings.Bih2280

open BihLaw

/-- A proposal to found a city by a federal law. Sarajevo and Mostar (Constitution čl. VI.B, VI.C) are not cases of this type. -/
structure Proposal where
  /-- the municipalities whose area the city would have -/
  municipalities : Nat
  /-- 'odluka općinskog vijeća općine' -/
  councilDecision : Bool
  inhabitants : Nat
  /-- inhabitants of the 'gradsko središte kao zaokruženo urbano područje' -/
  centreInhabitants : Nat
  deriving Repr

inductive Conduct where
  | founds
  | refuses
  deriving Repr, DecidableEq

def srcLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

/-- The criterion of čl. 5 st. 1. -/
def urbanWhole : OpenTerm Proposal :=
  { term := "urbanu, infrastrukturnu cjelinu povezanu svakodnevnim potrebama stanovništva"
    source := srcLaw "čl. 5 st. 1"
    decidedBy := "the Parliament of the Federation, which founds the city by law"
    why := "the law gives no measure for it" }

/-- The condition of čl. 5 st. 4. -/
def historic : OpenTerm Proposal :=
  { term := "od posebnog historijskog i kulturnog značaja"
    source := srcLaw "čl. 5 st. 4"
    decidedBy := "the Parliament of the Federation, which founds the city by law"
    why := "the law gives no measure for it" }

/-- 49/06 čl. 5 st. 2, the limb on one municipality (quoted above). Conditions: one municipality, its council's decision, the criteria of
st. 1, and 30.000 inhabitants 'odnosno' (or) 10.000 in the centre. -/
def cityFromOne : Norm Proposal Conduct :=
  { source := srcLaw "čl. 5 st. 2"
    enacted := 20060907
    scope := fun p => p.municipalities = 1 ∧ p.councilDecision = true ∧ urbanWhole.Holds p ∧
      (30000 ≤ p.inhabitants ∨ 10000 ≤ p.centreInhabitants)
    deontic := .permission fun _ c => c = .founds }

/-- 49/06 čl. 5 st. 4 (quoted above). Conditions: one municipality ('općina') of special importance; st. 1 and 2 need not be met. -/
def historicCity : Norm Proposal Conduct :=
  { cityFromOne with
    source := srcLaw "čl. 5 st. 4"
    scope := fun p => p.municipalities = 1 ∧ historic.Holds p }

/-- Constitution čl. VI.A st. 1, closed reading: a city is founded only for two or more municipalities. -/
def onlyForSeveral : Norm Proposal Conduct :=
  { source := { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 18/03, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08",
                article := "čl. VI.A st. 1" }
    scope := fun _ => True
    deontic := .duty fun p c => c = .founds → 2 ≤ p.municipalities }

/-- Constitution čl. VI.A st. 1, open reading: it governs only the city for two or more municipalities. -/
def forSeveral : Norm Proposal Conduct :=
  { onlyForSeveral with scope := fun p => 2 ≤ p.municipalities }

/-- The witness: one municipality of 35.000 inhabitants asks by a decision of its council to become a city. -/
def town : Proposal :=
  { municipalities := 1, councilDecision := true, inhabitants := 35000, centreInhabitants := 12000 }

theorem forbidden : ¬ (Conduct.founds = .founds → 2 ≤ town.municipalities) :=
  fun h => absurd (h rfl) (by decide)

/-- Closed reading: the law allows the city of one municipality, the Constitution forbids it, if the Parliament finds the town to be an
urban whole. -/
theorem conflict (h : Determined [urbanWhole] town) : GenuineConflict cityFromOne onlyForSeveral :=
  ⟨town, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (List.mem_singleton.2 rfl), Or.inl (by decide)⟩,
    Norm.applies_of_no_exceptions rfl trivial, .founds, rfl, forbidden⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a municipality of special historical importance (čl. 5 st. 4). -/
theorem conflict_historic (h : Determined [historic] town) : GenuineConflict historicCity onlyForSeveral :=
  ⟨town, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.mem_singleton.2 rfl)⟩,
    Norm.applies_of_no_exceptions rfl trivial, .founds, rfl, forbidden⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Open reading: no situation falls under both. -/
theorem no_conflict_if_open : ¬ GenuineConflict cityFromOne forSeveral ∧ ¬ GenuineConflict historicCity forSeveral := by
  constructor
  · intro ⟨p, hg⟩
    have a : p.municipalities = 1 := hg.1.1.1.1
    have b : 2 ≤ p.municipalities := hg.1.2.1.1
    omega
  · intro ⟨p, hg⟩
    have a : p.municipalities = 1 := hg.1.1.1.1
    have b : 2 ≤ p.municipalities := hg.1.2.1.1
    omega

end BihLaw.Findings.Bih2280
