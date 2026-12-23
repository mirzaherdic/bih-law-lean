import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0766: roof solar panels of more than 23 kW for own needs: placed without an urban planning consent (SBK Zakon o prostornom uređenju čl. 60 st. 4 tač. b) vs the investor must obtain one (SBK Zakon o građenju čl. 31 st. 2 with st. 1 tač. n)

Srednjobosanski kanton: Zakon o prostornom uređenju (ZPU; Službene novine Srednjobosanskog kantona 11/14, 1/25) and Zakon o
građenju (ZG; Službene novine Srednjobosanskog kantona 10/14, 1/25); the amending laws applied in `corpus/`, no official
consolidation. Formalized in MH-781.

Why the construction law's duty is not met without the consent. čl. 31 st. 2 obliges the investor to obtain it for every work
of st. 1; st. 4 gives it, for these panels, the force of the building permit; the use permit is issued only after it (čl. 50
st. 2) and refused without it (čl. 54 st. 3 tač. a); the inspector orders a work of čl. 31 built without it removed (čl. 70
st. 1 tač. a).

Why no reconciling rule decides.
* *Lex posterior*: both provisions were written by amending laws published in 1/25 and in force since 14 January 2025. The duty
  of čl. 31 st. 2 is older, but reaches these panels only through tač. n, which 1/25 added.
* *Lex specialis*: the conditions cross. A 10 kW array for own needs falls only under the ZPU rule, a 40 kW array whose whole
  output is sold only under the ZG rule.
* No clause orders the two laws. 'Izuzetno od stava (1) ovog člana' (ZPU) and 'Izuzetno od odredbi člana 30. ovoga zakona' (ZG)
  each depart from their own law's general rule. ZPU čl. 60 st. 1 mentions 'posebnim propisima', but st. 4 is an exception from
  the whole of st. 1; ZG čl. 3 st. 1 has building follow 'posebnih zakona' beside the ZG itself and does not say which prevails.

Readings.
* 'Za vlastite potrebe' is an open term. The theorem supposes that a body determines it to be met by arrays whose whole output
  the owner consumes, and not to be met by one whose whole output is sold. The second supposition serves only *lex specialis*:
  if every array above 23 kW were for own needs, the ZG rule would be the narrower one.
* 'Ne izdaje se urbanistička saglasnost' is read as letting the investor place the panels without the consent
  (`placeWithoutConsent`). Read as forbidding the authority to issue one (`noConsentIssued`), it collides too
  (`conflict_if_issue_forbidden`).

Modelling choices.
* The situation: a placing of solar panels that an investor carries out after 14 January 2025.
* Outside the model: ZPU čl. 67 st. 4, by which no consent but a location information is issued in an area with a detailed plan
  (the witness is in an area without one), and the transitional rules (ZPU čl. 116, ZG čl. 81 st. 2).
-/

namespace BihLaw.Findings.Bih0766

open BihLaw

/-- What the electricity is for. A fact about the array; whether it amounts to 'vlastite potrebe' is `ownNeeds`. -/
inductive Output where
  | allConsumedByOwner
  | partlySold
  | allSold
  deriving DecidableEq, Repr

/-- A placing of solar panels that an investor carries out. -/
structure Placing where
  /-- On the roof of an existing building ('na krov postojećeg objekta'). -/
  onExistingRoof : Bool
  /-- 'Čija površina ne prelazi površinu krova'. -/
  notLargerThanRoof : Bool
  /-- Installed power in watts. -/
  powerW : Nat
  output : Output
  /-- Restores a building damaged by a natural disaster, war or similar destruction to its original state (ZG čl. 32 st. 1, 3). -/
  restoresDamaged : Bool
  deriving Repr

/-- How the placing is done. -/
structure Conduct where
  /-- An urban planning consent has been issued to the investor for it. -/
  consentObtained : Bool
  deriving DecidableEq, Repr

def zpuSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25", article := article }

def zgSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o građenju",
    gazette := "Službene novine Srednjobosanskog kantona 10/14, 1/25", article := article }

/-- ZPU čl. 60 st. 4 tač. b: 'solarne panele za vlastite potrebe'. -/
def ownNeeds : OpenTerm Placing :=
  { term := "za vlastite potrebe"
    source := zpuSource "čl. 60 st. 4 tač. b"
    decidedBy := "the municipal service or Ministry deciding whether a consent is issued, under court review"
    why := "neither the Zakon o prostornom uređenju nor the Zakon o građenju defines own needs" }

/-- The conditions of ZPU čl. 60 st. 4 tač. b: "Izuzetno od stava (1) ovog člana, postavljanje solarnih panela na krovu
postojećeg objekta čija površina ne prelazi površinu krova ne izdaje se urbanistička saglasnost za: … b) solarne panele za
vlastite potrebe." No limit of power (tač. a, up to and including 23 kW, is a separate alternative). -/
def ownNeedsRule (d : Deontic Placing Conduct) : Norm Placing Conduct :=
  { source := zpuSource "čl. 60 st. 4 tač. b"
    enacted := 20250114
    scope := fun s => s.onExistingRoof = true ∧ s.notLargerThanRoof = true ∧ ownNeeds.Holds s
    deontic := d }

/-- ZPU čl. 60 st. 4 tač. b as an exception from st. 1 ("Svaki zahvat u prostoru provodi se u skladu s … urbanističkom
saglasnosti"): the panels may be placed without a consent. -/
def placeWithoutConsent : Norm Placing Conduct :=
  ownNeedsRule (.permission fun _ c => c.consentObtained = false)

/-- The same provision read as forbidding the authority to issue a consent ('ne izdaje se'). -/
def noConsentIssued : Norm Placing Conduct :=
  ownNeedsRule (.duty fun _ c => c.consentObtained = false)

/-- ZG čl. 32 st. 3: "U slučaju oštećenja građevine zbog djelovanja iz stava (1) ovoga člana, … građevina se može vratiti u
prvobitno stanje bez prethodnoga izdavanja urbanističke saglasnosti." -/
def restoration : Exception Placing :=
  { source := zgSource "čl. 32 st. 3", holds := fun s => s.restoresDamaged = true }

/-- ZG čl. 31 st. 2: "Za građevine iz stava (1) ovoga člana investitor je obavezan pribaviti urbanističku saglasnost …" st. 1
tač. n: "za postavljanje solarnih panela na krov postojećeg objekta instalirane snage preko 23 kW, čija površina ne prelazi
površinu krova."

Conditions encoded: on the roof of an existing building; more than 23 kW; not larger than the roof. Exception: čl. 32 st. 3. -/
def obtainConsent : Norm Placing Conduct :=
  { source := zgSource "čl. 31 st. 2 with st. 1 tač. n"
    enacted := 20250114
    scope := fun s => s.onExistingRoof = true ∧ s.notLargerThanRoof = true ∧ 23000 < s.powerW
    exceptions := [restoration]
    deontic := .duty fun _ c => c.consentObtained = true }

/-- Witness: 40 kW on the roof of a firm's existing hall, smaller than the roof, the whole output consumed by the firm. -/
def witness : Placing :=
  { onExistingRoof := true, notLargerThanRoof := true, powerW := 40000, output := .allConsumedByOwner, restoresDamaged := false }

/-- A 10 kW array, the whole output consumed by the owner: outside the ZG rule. -/
def smallArray : Placing := { witness with powerW := 10000 }

/-- A 40 kW array, the whole output sold: outside the ZPU rule. -/
def saleArray : Placing := { witness with output := .allSold }

theorem obtainConsent_applies {s : Placing} (h : obtainConsent.scope s) (hr : s.restoresDamaged = false) :
    obtainConsent.applies s := by
  refine ⟨h, fun e he hs => ?_⟩
  cases List.mem_singleton.mp he
  have hs' : s.restoresDamaged = true := hs
  rw [hr] at hs'
  exact Bool.noConfusion hs'

/-- Neither rule's conditions contain the other's, whatever ZPU čl. 60 st. 4 tač. b is taken to say about conduct. -/
theorem neither_more_specific (d : Deontic Placing Conduct) (hs : Determined [ownNeeds] smallArray)
    (hn : ¬ ownNeeds.Holds saleArray) :
    ¬ MoreSpecific (ownNeedsRule d) obtainConsent ∧ ¬ MoreSpecific obtainConsent (ownNeedsRule d) :=
  ⟨not_moreSpecific_of (t := smallArray) ⟨rfl, rfl, hs _ (List.mem_singleton.mpr rfl)⟩
      (fun h => absurd h.2.2 (by decide)),
    not_moreSpecific_of (t := saleArray) ⟨rfl, rfl, by decide⟩ (fun h => hn h.2.2)⟩

/-- No reconciling rule orders the two provisions: conditions that cross, the same day of entry into force, no clause. -/
theorem unsettled (d : Deontic Placing Conduct) (hs : Determined [ownNeeds] smallArray)
    (hn : ¬ ownNeeds.Holds saleArray) :
    ¬ Settled (ownNeedsRule d) obtainConsent ∧ ¬ Settled obtainConsent (ownNeedsRule d) := by
  have hm := neither_more_specific d hs hn
  constructor
  · intro ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis => exact hm.1 hp.2.2
    | posterior => exact Nat.lt_irrefl _ hp.2.2.2.2
    | superior => cases hr
    | express => exact hp.elim (fun h => h) (fun h => h.1)
  · intro ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis => exact hm.2 hp.2.2
    | posterior => exact Nat.lt_irrefl _ hp.2.2.2.2
    | superior => cases hr
    | express => exact hp.elim (fun h => h) (fun h => h.1)

/-- The witness in words: after 14 January 2025 a firm places a 40 kW array on the roof of its existing hall, smaller than the
roof, and consumes all it produces (so determined to be for its own needs). ZPU čl. 60 st. 4 tač. b lets it do so without an
urban planning consent. ZG čl. 31 st. 2 with st. 1 tač. n obliges it to obtain one, since the array is above 23 kW. Both rules
entered into force on the same day, neither is the narrower one, and no clause says which prevails. -/
theorem conflict (h : Determined [ownNeeds] witness) (hs : Determined [ownNeeds] smallArray)
    (hn : ¬ ownNeeds.Holds saleArray) : GenuineConflict placeWithoutConsent obtainConsent :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (List.mem_singleton.mpr rfl)⟩,
      obtainConsent_applies ⟨rfl, rfl, by decide⟩ rfl,
      ⟨⟨false⟩, rfl, fun e => Bool.noConfusion e⟩⟩,
    unsettled _ hs hn⟩

/-- On the other reading of 'ne izdaje se', by which the authority may not issue a consent, the panels cannot be placed in
accordance with both laws at all. -/
theorem conflict_if_issue_forbidden (h : Determined [ownNeeds] witness) (hs : Determined [ownNeeds] smallArray)
    (hn : ¬ ownNeeds.Holds saleArray) : GenuineConflict noConsentIssued obtainConsent :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (List.mem_singleton.mpr rfl)⟩,
      obtainConsent_applies ⟨rfl, rfl, by decide⟩ rfl,
      fun _ ⟨hf, ht⟩ => Bool.noConfusion (hf.symm.trans ht)⟩,
    unsettled _ hs hn⟩

/-- Control: up to and including 23 kW the construction law asks for no consent, and the two laws fit. -/
theorem no_collision_up_to_23kW (s : Placing) (h : s.powerW ≤ 23000) :
    ¬ Collide placeWithoutConsent obtainConsent s :=
  fun ⟨_, ⟨⟨_, _, hp⟩, _⟩, _⟩ => Nat.not_lt.mpr h hp

/-- Control: an array not for own needs is outside ZPU čl. 60 st. 4 tač. b. -/
theorem no_collision_not_own_needs (s : Placing) (h : ¬ ownNeeds.Holds s) :
    ¬ Collide placeWithoutConsent obtainConsent s :=
  fun ⟨⟨⟨_, _, ho⟩, _⟩, _, _⟩ => h ho

end BihLaw.Findings.Bih0766
