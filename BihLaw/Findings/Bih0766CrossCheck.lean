import BihLaw.Defeasible

/-!
# BIH-0766, cross-check (MH-1131)

Second formalization, written from the articles' text without the first module.

Two laws of Srednjobosanski kanton, each amended in Službene novine SBK 1/25 (in force 14. 1. 2025),
regulate the placing of solar panels on the roof of an existing building. The Zakon o prostornom
uređenju takes panels for the investor's own needs out of the urban planning consent, whatever their
power; the Zakon o građenju makes the investor obtain that consent for every installation over 23 kW.

Changed after the comparison with the first module: the blind version (first commit of MH-1131) had 'za
vlastite potrebe' as a `Bool` of the situation. No law defines the words, so they are an `OpenTerm` here, as
in the first module, and the theorem states what it supposes of them.
-/

namespace BihLaw.Findings.Bih0766CrossCheck

/-- A placing of solar panels. Power in watts and areas in square centimetres, so that the
thresholds are exact. -/
structure Installation where
  /-- 'na krovu postojećeg objekta' -/
  onRoofOfExistingBuilding : Bool
  /-- 'instalirane snage' (W) -/
  installedPower : Nat
  /-- 'čija površina' (cm²) -/
  panelArea : Nat
  /-- 'površinu krova' (cm²) -/
  roofArea : Nat
  /-- The owner consumes all the electricity produced (false: all of it is sold). A fact; whether it
  makes the panels 'za vlastite potrebe' is `ownNeeds`. -/
  allConsumed : Bool

/-- What the investor does. -/
structure Conduct where
  placesPanels : Bool
  obtainsUrbanConsent : Bool

/-- 23 kW in watts. -/
def limit : Nat := 23000

/-- Zakon o prostornom uređenju čl. 60 st. 4 tač. b. -/
def ownNeeds : OpenTerm Installation where
  term := "za vlastite potrebe"
  source :=
    { jurisdiction := .canton "Srednjobosanski", rank := .law
      act := "Zakon o prostornom uređenju"
      gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25"
      article := "čl. 60 st. 4 tač. b" }
  decidedBy := "the municipal service or Ministry deciding whether a consent is issued, under court review"
  why := "Neither cantonal law defines own needs."

/-- Zakon o prostornom uređenju čl. 60 st. 4: "Izuzetno od stava (1) ovog člana, postavljanje solarnih
panela na krovu postojećeg objekta čija površina ne prelazi površinu krova ne izdaje se urbanistička
saglasnost za: a) solarne panele instalirane snage do i uključivo 23 kW; b) solarne panele za vlastite
potrebe." St. 1 requires every 'zahvat u prostoru' to follow the planning documents, special
regulations and the consent; st. 4 removes the consent.

Items a and b are alternatives: read together ('own needs and up to 23 kW') item a, which has no
condition on needs, would lose its text, and b limited to 23 kW would add nothing to a. So b covers
own-needs panels over 23 kW. What is allowed is placing the panels without the consent. -/
def noConsent : Norm Installation Conduct where
  source :=
    { jurisdiction := .canton "Srednjobosanski", rank := .law
      act := "Zakon o prostornom uređenju"
      gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25"
      article := "čl. 60 st. 4 tač. b" }
  enacted := 20250114
  scope := fun s => s.onRoofOfExistingBuilding = true ∧ s.panelArea ≤ s.roofArea ∧
    (s.installedPower ≤ limit ∨ ownNeeds.Holds s)
  deontic := .permission fun _ c => c.placesPanels = true ∧ c.obtainsUrbanConsent = false

/-- Zakon o građenju čl. 31 st. 1 tač. n (no building permit is needed): "za postavljanje solarnih
panela na krov postojećeg objekta instalirane snage preko 23 kW, čija površina ne prelazi površinu
krova"; st. 2: "Za građevine iz stava (1) ovoga člana investitor je obavezan pribaviti urbanističku
saglasnost …"; st. 4: the consent "ima važenje odobrenja za građenje". Čl. 50 st. 2 and čl. 54 st. 3
tač. a tie the use permit to it, and čl. 70 st. 1 tač. a orders removal of a čl. 31 structure built
without it. No condition on whose needs the panels serve, and no clause giving way to another law.
St. 2 is text of 2014, but it reaches these panels only through item n, added by 1/25. -/
def consentRequired : Norm Installation Conduct where
  source :=
    { jurisdiction := .canton "Srednjobosanski", rank := .law
      act := "Zakon o građenju"
      gazette := "Službene novine Srednjobosanskog kantona 10/14, 1/25"
      article := "čl. 31 st. 1 tač. n, st. 2 i 4" }
  enacted := 20250114
  scope := fun s => s.onRoofOfExistingBuilding = true ∧ s.panelArea ≤ s.roofArea ∧
    limit < s.installedPower
  deontic := .duty fun _ c => c.placesPanels = true → c.obtainsUrbanConsent = true

/-- 30 kW, all the output consumed by the owner, 150 m² of panels on a 200 m² roof. -/
def witness : Installation := ⟨true, 30000, 1500000, 2000000, true⟩

/-- 10 kW: only the planning law's exemption governs. -/
def small : Installation := ⟨true, 10000, 500000, 2000000, true⟩

/-- 30 kW to sell the electricity: only the construction law's duty governs. -/
def commercial : Installation := ⟨true, 30000, 1500000, 2000000, false⟩

theorem collide (h : Determined [ownNeeds] witness) : Collide noConsent consentRequired witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_,
    ⟨true, false⟩, ⟨rfl, rfl⟩, ?_⟩
  · exact ⟨rfl, by decide, Or.inr (h _ (List.mem_singleton.2 rfl))⟩
  · exact ⟨rfl, by decide, by decide⟩
  · intro h; exact absurd (h rfl) (by decide)

/-- Neither rule is the special one: their conditions cross. `small` falls under the planning law by item
a, so only the sale of all the output has to be determined not to be 'own needs'. -/
theorem crossing (hn : ¬ ownNeeds.Holds commercial) :
    ¬ MoreSpecific noConsent consentRequired ∧ ¬ MoreSpecific consentRequired noConsent := by
  constructor
  · apply not_moreSpecific_of (t := small)
    · exact ⟨rfl, by decide, Or.inl (by decide)⟩
    · intro h; exact absurd h.2.2 (by decide)
  · apply not_moreSpecific_of (t := commercial)
    · exact ⟨rfl, by decide, by decide⟩
    · intro h; exact h.2.2.elim (fun hp => absurd hp (by decide)) hn

/-- No rule orders two crossing norms of one day, rank and legal order without a priority clause. -/
theorem unsettled {a b : Norm Installation Conduct} (hs : ¬ MoreSpecific a b)
    (hd : a.enacted = b.enacted) (hy : ¬ b.yields a.source) (ho : ¬ a.overrides b.source) :
    ¬ Settled a b := by
  intro ⟨⟨β, hr, hp⟩, _⟩
  cases β with
  | specialis => exact hs hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by rw [hd]; exact Nat.lt_irrefl _)
  | superior => cases hr
  | express =>
    cases hp with
    | inl h => exact hy h
    | inr h => exact ho h.1

/-- An investor places 30 kW of panels for their own needs on the roof of an existing building, not
larger than the roof. The planning law lets them do it without an urban planning consent (item b, any
power); the construction law obliges them to obtain one (over 23 kW, any needs). Both provisions
entered into force on the same day, and each is broader than the other in one respect. **If** consuming all the
output is determined to be 'own needs' and selling all of it is not, the conflict is genuine. -/
theorem conflict (h : Determined [ownNeeds] witness) (hn : ¬ ownNeeds.Holds commercial) :
    GenuineConflict noConsent consentRequired :=
  ⟨witness, collide h, unsettled (crossing hn).1 rfl id id, unsettled (crossing hn).2 rfl id id⟩

end BihLaw.Findings.Bih0766CrossCheck
