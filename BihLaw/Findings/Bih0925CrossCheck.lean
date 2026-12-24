import BihLaw.Defeasible

/-!
# BIH-0925, cross-check (MH-1193)

Second formalization, written without reading `BihLaw.Findings.Bih0925` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1193 and the texts in
`corpus/canton-hercegovacko-neretvanski/zakon-o-prostornom-uredjenju/` (ZPU: Narodne novine Hercegovačko-neretvanske
županije 4/04, 4/14, 16/25) and `…/zakon-o-gradnji/` (ZG: 4/13, 16/25).

**The texts.**

* ZPU čl. 51 st. 1: "Zahtjev za izdavanjem urbanističke suglasnosti podnosi investitor tijelu jedinice lokalne samouprave …"
* ZPU čl. 51 st. 5: "Iznimno od odredbi stavka 1. ovoga članka, zahtjev za izdavanjem urbanističke suglasnosti ne mora se
  podnositi za građevinu koja se namjerava graditi u urbanim cjelinama gdje su donijeti detaljni planovi uređenja prostora iz
  članka 8. ovoga Zakona ali je investitor dužan od nadležnog tijela uprave odnosno službe pribaviti ovjeren izvadak iz plana i
  urbanističko-tehničke uvjete za gradnju na odnosnom zemljištu." Čl. 8 st. 2 tač. d: these are "regulacijski planovi" and
  "urbanistički projekti".
* ZG čl. 33 st. 2: "Zahtjevu za izdavanje odobrenja za gradnju prilaže se: a) urbanistička suglasnost izdana sukladno odredbama
  Zakona o prostornom uređenju HNŽ/K"; st. 3 tač. a repeats it for "individualnu stambenu gradnju do neto 200 m2, koja služi
  investitoru za vlastite potrebe".
* ZG čl. 37 st. 5 tač. a: a request not completed in time is refused; tač. c and čl. 36: the design is checked against the consent.
* ZG čl. 41 st. 3: a building damaged by a disaster or war "se može vratiti u prvobitno stanje bez prethodnog izdavanja
  urbanističke suglasnosti".

**Readings.**

* The consent is issued only on a request (ZPU čl. 51 st. 1, čl. 52, čl. 60), so an investor who uses čl. 51 st. 5 has none to
  enclose. The paragraph puts the plan extract and the technical conditions in its place for building there, so it
  allows the way to the building permit without the consent, not merely the omission of a paper that is needed later.
* "Izdana sukladno odredbama Zakona o prostornom uređenju" says which consent is enclosed, not when one is needed. The
  same list makes its conditional items conditional in words: "u slučajevima iz članka 28.", "ako je potreban", "kada je posebnim
  zakonom izričito propisana ta obveza". Tač. a has no such words, and nothing in the list accepts the extract instead.
  So it is not a `yields` clause.
* Čl. 51 st. 5 departs from st. 1 only. It is not applied where the request goes to the Ministry (st. 2), nor where the land is
  acquired by auction or direct agreement and the consent in principle is needed before that (st. 3).
* Works outside the ZPU (čl. 50 st. 3) and works that need no permit (ZG čl. 30) are outside the situation type for both norms.
  So is reconstruction, which has its own list of enclosures (ZG čl. 64 st. 3); this was added to the text here after the
  comparison with the first module, and nothing formal changed.

**Priority.** The ZPU is in force from 16. 6. 2004, the ZG from 15. 5. 2013. In the matter both regulate, a building for which a
permit is asked, čl. 51 st. 5 is strictly narrower; the ZG is later and general. ZG čl. 90 ends only the earlier Zakon o gradnji
(5/04), and the ZPU was amended after it (4/14, 16/25) with čl. 51 st. 5 left in place.
-/

namespace BihLaw.Findings.Bih0925CrossCheck

open BihLaw

/-- ZPU čl. 8 st. 2 tač. d: the detailed plans. -/
inductive DetailedPlan where
  | regulacijskiPlan
  | urbanistickiProjekt
  deriving DecidableEq, Repr

/-- An investor in the canton asks for a building permit for a new building, or for the return of a damaged one to its
original state (works that need a permit and are under both laws). -/
structure Situation where
  /-- the building is to stand in an 'urbana cjelina' -/
  urbanUnit : Bool
  /-- the detailed plan adopted there, if any -/
  detailedPlan : Option DetailedPlan
  /-- building of ZPU čl. 53 st. 2, for which the Ministry issues the consent -/
  ministryIssues : Bool
  /-- land acquired by auction or direct agreement (ZPU čl. 51 st. 3) -/
  landByAuctionOrAgreement : Bool
  /-- individual housing up to 200 m² net for the investor's own needs (ZG čl. 33 st. 3) -/
  ownHouseTo200 : Bool
  /-- return of a building damaged by a disaster or war to its original state (ZG čl. 41 st. 3) -/
  disasterRestoration : Bool
  deriving DecidableEq, Repr

/-- How the investor proceeds towards the permit. -/
structure Conduct where
  /-- a request for the consent was filed -/
  consentRequested : Bool
  /-- the certified plan extract and the technical conditions were obtained -/
  extractAndConditions : Bool
  /-- the consent is enclosed with the permit request -/
  consentEnclosed : Bool
  deriving DecidableEq, Repr

def zpu : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o prostornom uređenju"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article := "čl. 51 st. 5" }

def zg (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o gradnji"
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25", article }

/-- ZPU čl. 51 st. 5: 'u urbanim cjelinama gdje su donijeti detaljni planovi', as an exception to st. 1 only. It allows
going on without a request for the consent (so with none to enclose), once the extract and the conditions are obtained. -/
def noConsentNeeded : Norm Situation Conduct where
  source := zpu
  enacted := 20040616
  scope s := s.urbanUnit = true ∧ s.detailedPlan.isSome = true ∧ s.ministryIssues = false ∧
    s.landByAuctionOrAgreement = false
  deontic := .permission fun _ c =>
    c.consentRequested = false ∧ c.consentEnclosed = false ∧ c.extractAndConditions = true

/-- ZG čl. 33 st. 2 tač. a and st. 3 tač. a: the consent is enclosed with every permit request, the ordinary one (st. 2)
and the one for a small house of one's own (st. 3). Čl. 41 st. 3 takes out the restoration after a disaster. -/
def encloseConsent : Norm Situation Conduct where
  source := zg "čl. 33 st. 2 tač. a, st. 3 tač. a"
  enacted := 20130515
  scope s := s.ownHouseTo200 = false ∨ s.ownHouseTo200 = true
  exceptions := [{ source := zg "čl. 41 st. 3", holds := fun s => s.disasterRestoration = true }]
  deontic := .duty fun _ c => c.consentEnclosed = true

/-- A new apartment building in a town quarter with an adopted regulation plan. -/
def quarter : Situation :=
  { urbanUnit := true, detailedPlan := some .regulacijskiPlan, ministryIssues := false
    landByAuctionOrAgreement := false, ownHouseTo200 := false, disasterRestoration := false }

/-- The same building where no detailed plan is adopted. -/
def noPlan : Situation := { quarter with detailedPlan := none }

/-- Čl. 51 st. 5 is strictly narrower, for buildings for which a permit is asked. -/
theorem special : PrevailsBy .specialis noConsentNeeded encloseConsent := by
  refine ⟨rfl, rfl, ?_, noPlan, Or.inl rfl, ?_⟩
  · intro t _
    cases h : t.ownHouseTo200
    · exact Or.inl h
    · exact Or.inr h
  · intro h
    exact absurd h.2.1 (by decide)

/-- The Zakon o gradnji is the later act. -/
theorem later : PrevailsBy .posterior encloseConsent noConsentNeeded :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem collide_of (s : Situation) (hs : noConsentNeeded.scope s) (hd : s.disasterRestoration = false) :
    Collide noConsentNeeded encloseConsent s := by
  refine ⟨Norm.applies_of_no_exceptions rfl hs, ⟨?_, ?_⟩, ⟨false, true, false⟩, ⟨rfl, rfl, rfl⟩, ?_⟩
  · cases h : s.ownHouseTo200
    · exact Or.inl h
    · exact Or.inr h
  · intro e he hh
    simp only [encloseConsent, List.mem_singleton] at he
    subst he
    simp [hd] at hh
  · intro h
    exact absurd h (by decide)

/-- **Witness**: an apartment building in a town quarter with an adopted regulation plan. The investor obtains the plan extract
and the technical conditions and files no request for the consent, as ZPU čl. 51 st. 5 allows. The permit request then lacks
the consent ZG čl. 33 st. 2 tač. a requires, and is refused if not completed (čl. 37 st. 5 tač. a). The earlier norm is the special
one and the later norm the general one, so neither settles the other. -/
theorem conflict : GenuineConflict noConsentNeeded encloseConsent :=
  ⟨quarter, collide_of quarter ⟨rfl, rfl, rfl, rfl⟩ rfl, unsettled_specialis_posterior special later⟩

/-- The same for a small house of one's own (čl. 33 st. 3 tač. a) under an urban project. -/
theorem conflict_own_house : GenuineConflictAt noConsentNeeded encloseConsent
    { quarter with ownHouseTo200 := true, detailedPlan := some .urbanistickiProjekt } :=
  ⟨collide_of _ ⟨rfl, rfl, rfl, rfl⟩ rfl, unsettled_specialis_posterior special later⟩

/-- Control: no collision without a detailed plan, nor in a restoration after a disaster. -/
theorem no_collision {s : Situation} (h : s.detailedPlan = none ∨ s.disasterRestoration = true) :
    ¬ Collide noConsentNeeded encloseConsent s := by
  intro hc
  cases h with
  | inl h =>
    have h2 := hc.1.1.2.1
    rw [h] at h2
    exact absurd h2 (by decide)
  | inr h => exact hc.2.1.2 _ (List.mem_singleton.2 rfl) h

end BihLaw.Findings.Bih0925CrossCheck
