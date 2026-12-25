import BihLaw.Defeasible

/-!
# BIH-1541, second formalization (cross-check, MH-1421)

The conduct is which body sets the amount of the position supplement ('položajni dodatak').

* Canton, čl. 45: st. 1, a right to the supplement; st. 2, "iznosi do 30% od njihove plaće"; st. 4, "Položajni dodatak za
  gradskog/općinskog pravobranitelja, odnosno zamjenika gradskog/općinskog pravobranitelja utvrđuje
  Gradonačelnik/Općinski načelnik." As st. 2 gives only a ceiling, what the mayor sets is the amount.
* Federation, čl. 62 st. 2: "Visinu i način ostvarivanja prava na naknade i dodatke na plaću za kantone utvrdit će vlada
  kantona, a za općinu i grad općinsko, odnosno gradsko vijeće."

**Readings.** Čl. 62 speaks of the 'zaposleni u kantonu, općini i gradu' (st. 1). A city or municipal attorney is one: the office
is a body of the city or municipality (canton, čl. 1 st. 1) paid from its budget (čl. 50 st. 2), and the federal law counts
the 'pravobranioca' among those whose pay it governs and extends itself to cities and municipalities (čl. 1). The supplement
is a 'dodatak na plaću': a percentage of the pay, beside it. St. 2 of čl. 62 is not limited to the supplements of čl. 23.
Both articles name one body and no other, so each is encoded as fixing who sets the amount. A council decision that leaves the
amount to the mayor would not be a council setting the amount ('visinu').

Written from the articles in `corpus/`, without sight of the first module or the finding's explanation.
-/

namespace BihLaw.Findings.Bih1541CrossCheck

open BihLaw

inductive Post where
  | attorney | deputy
  /-- a civil servant or employee -/
  | otherEmployee
  deriving DecidableEq, Repr

inductive Level where
  | canton | city | municipality
  deriving DecidableEq, Repr

/-- A pay supplement of a person paid by an authority in the canton. -/
structure Situation where
  level : Level
  post : Post
  /-- čl. 62 st. 1: employed in a body of authority of the canton, city or municipality -/
  employedInAuthority : Bool
  /-- the supplement is the position supplement of čl. 45 -/
  positionSupplement : Bool
  deriving DecidableEq, Repr

/-- The body that sets the amount. -/
inductive Setter where
  | cantonalGovernment
  | cityCouncil | municipalCouncil
  /-- gradonačelnik -/
  | cityMayor
  /-- općinski načelnik -/
  | municipalMayor
  deriving DecidableEq, Repr

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 13/07, 17/11, 21/17, 20/19", article }

def pay (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article }

/-- Čl. 45 st. 4. Conditions: the position supplement of a city or municipal attorney or deputy. Duty: the mayor of the city or
of the municipality sets it. -/
def mayorSets : Norm Situation Setter where
  source := zzh "čl. 45 st. 4"
  enacted := 20171202
  scope s := (s.level = .city ∨ s.level = .municipality) ∧ (s.post = .attorney ∨ s.post = .deputy) ∧
    s.positionSupplement = true
  deontic := .duty fun s c => (s.level = .city → c = .cityMayor) ∧ (s.level = .municipality → c = .municipalMayor)

/-- Čl. 62 st. 2. Conditions: a pay supplement of a person employed in the authorities of a canton, city or municipality. Duty: its
amount is set by the cantonal government, the city council or the municipal council. -/
def councilSets : Norm Situation Setter where
  source := pay "čl. 62 st. 2"
  enacted := 20100730
  scope s := s.employedInAuthority = true
  deontic := .duty fun s c => (s.level = .canton → c = .cantonalGovernment) ∧ (s.level = .city → c = .cityCouncil) ∧
    (s.level = .municipality → c = .municipalCouncil)

/-- Two legal orders, and neither text gives way to the other. -/
theorem unsettled : ¬ Settled mayorSets councilSets ∧ ¬ Settled councilSets mayorSets :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The two collide in every case čl. 45 st. 4 governs, once the attorney or deputy is employed in the authorities of the city or
municipality. -/
theorem conflict_at {s : Situation} (h : mayorSets.scope s) (he : s.employedInAuthority = true) :
    GenuineConflictAt mayorSets councilSets s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl he, ?_⟩, unsettled⟩
  intro c ⟨hm, hc⟩
  rcases h.1 with hl | hl
  · have h1 := hm.1 hl
    have h2 := hc.2.1 hl
    rw [h1] at h2; cases h2
  · have h1 := hm.2 hl
    have h2 := hc.2.2 hl
    rw [h1] at h2; cases h2

/-- Witness: the position supplement of a municipal attorney. Čl. 45 st. 4 has the mayor set it, čl. 62 st. 2 the municipal
council. -/
theorem conflict : GenuineConflict mayorSets councilSets :=
  ⟨⟨.municipality, .attorney, true, true⟩, conflict_at ⟨.inr rfl, .inl rfl, rfl⟩ rfl⟩

/-- The same in a city, for a deputy. -/
theorem conflict_city : GenuineConflict mayorSets councilSets :=
  ⟨⟨.city, .deputy, true, true⟩, conflict_at ⟨.inl rfl, .inr rfl, rfl⟩ rfl⟩

end BihLaw.Findings.Bih1541CrossCheck
