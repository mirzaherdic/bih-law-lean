import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-2355, cross-check (MH-2171)

Second formalization, written without reading `BihLaw.Findings.Bih2355` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2171 and the text in `corpus/` of the state Pravilnik o postupku prijema u
državljanstvo BiH lica koja se smatraju od naročite koristi (67/09, "the rulebook"), the Zakon o državljanstvu BiH (22/16, "the law")
and the Zakon o strancima (88/15, 34/21, 63/23).

**Stateless persons are within the rulebook.** The law čl. 15 speaks of a "lice", the rulebook čl. 2 and 4 of "lica"; neither asks for
a present citizenship. The easier way of the law čl. 12 for stateless persons needs five years' stay and is another ground, not an
exclusion from čl. 15.

**The terms.** Zakon o strancima čl. 6: "b) lice bez državljanstva je stranac kojeg nijedna država, u skladu s domaćim
zakonodavstvom, ne smatra svojim državljaninom; c) država porijekla je država čije državljanstvo stranac ima ili država u kojoj lice
bez državljanstva ima svoje uobičajeno boravište". So a stateless person has a country of origin, but not its citizenship. The rulebook
defines neither term; the definitions are those of the state law on foreigners.

**What the proof is.** "Dokaz o državljanstvu zemlje porijekla" shows that the applicant is a citizen of that country. The rulebook
writes an alternative where it wants one (tač. c: "izvod iz matične knjige vjenčanih, odnosno dokaz o slobodnom bračnom stanju");
tač. b has none for a person without citizenship. If a paper on the applicant's status, or on a citizenship once held, were enough,
the duty could be met (`met_if_status_paper_enough`, `met_if_former_citizenship_enough`).
-/

namespace BihLaw.Findings.Bih2355CrossCheck

open BihLaw

/-- States, by number. -/
abbrev State := Nat

/-- A person who files the request of the rulebook čl. 4. -/
structure Applicant where
  /-- the person files a request under the rulebook (čl. 4 st. 1: "lice koje smatra da je od naročite koristi") -/
  files : Bool
  /-- the states that regard the person as their citizen -/
  citizenOf : List State
  /-- the states that once did -/
  formerlyCitizenOf : List State
  /-- the state of habitual residence -/
  habitualResidence : State
  deriving DecidableEq, Repr

/-- Zakon o strancima čl. 6 tač. b. -/
def Stateless (a : Applicant) : Prop := a.citizenOf = []

/-- Zakon o strancima čl. 6 tač. c: the state of citizenship (each of them), or for a stateless person that of habitual residence. -/
def CountryOfOrigin (a : Applicant) (z : State) : Prop :=
  z ∈ a.citizenOf ∨ (Stateless a ∧ z = a.habitualResidence)

/-- The papers of the list that are enclosed. For tač. b: the state whose citizenship the enclosed proof shows, if there is one. -/
structure Enclosures where
  birthExtract : Bool
  citizenshipProof : Option State
  maritalStatus : Bool
  registeredStay : Bool
  recommendation : Bool
  groundsEvidence : Bool
  deriving DecidableEq, Repr

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o postupku prijema u državljanstvo Bosne i Hercegovine lica koja se smatraju od naročite koristi za Bosnu i Hercegovinu"
    gazette := "Službeni glasnik BiH 67/09", article }

/-- Tač. b is met by `e`: the proof shows the citizenship of a country of origin, and a true proof exists only for a state that regards
the person as its citizen. -/
def CitizenshipProved (a : Applicant) (e : Enclosures) : Prop :=
  ∃ z, e.citizenshipProof = some z ∧ CountryOfOrigin a z ∧ z ∈ a.citizenOf

/-- Rulebook čl. 4 st. 2: "Uz zahtjev se prilaže: a) izvod iz matične knjige rođenih; b) dokaz o državljanstvu zemlje porijekla; c)
izvod iz matične knjige vjenčanih, odnosno dokaz o slobodnom bračnom stanju; d) dokaz o prijavljenom boravku u Bosni i Hercegovini; e)
preporuku …; f) dokaze iz kojih proizilazi osnovanost zahtjeva". The points are joined: all are enclosed. The initiative of the
Presidency (čl. 5 st. 2) takes away tač. d, e and f, never tač. b, so it is no exception here; the situation is an ordinary request. -/
def enclose : Norm Applicant Enclosures :=
  { source := rulebook "čl. 4 st. 2"
    scope := fun a => a.files = true
    deontic := .duty fun a e => e.birthExtract = true ∧ CitizenshipProved a e ∧ e.maritalStatus = true ∧
      e.registeredStay = true ∧ e.recommendation = true ∧ e.groundsEvidence = true }

/-- No stateless applicant can comply. -/
theorem impossible_at {a : Applicant} (hf : a.files = true) (hs : Stateless a) : ImpossibleDutyAt enclose a := by
  refine ⟨Norm.applies_of_no_exceptions rfl hf, fun e he => ?_⟩
  obtain ⟨_, ⟨z, _, _, hz⟩, _⟩ := he
  rw [hs] at hz
  cases hz

/-- An athlete stateless from birth, living in state 1. -/
def witness : Applicant :=
  { files := true, citizenOf := [], formerlyCitizenOf := [], habitualResidence := 1 }

/-- **The impossible duty.** The athlete files the request; the list asks for proof of the citizenship of the country of origin, and no
state regards them as its citizen. -/
theorem defect : ImpossibleDuty enclose :=
  ⟨witness, impossible_at rfl rfl⟩

/-- The witness has a country of origin all the same: what is missing is its citizenship. -/
theorem witness_has_origin : CountryOfOrigin witness 1 := Or.inr ⟨rfl, rfl⟩

/-- Control: an applicant with a citizenship can enclose everything. -/
theorem citizen_can_comply {a : Applicant} {z : State} (h : z ∈ a.citizenOf) : ¬ ImpossibleDutyAt enclose a :=
  fun hi => hi.2 ⟨true, some z, true, true, true, true⟩ ⟨rfl, ⟨z, rfl, Or.inl h, h⟩, rfl, rfl, rfl, rfl⟩

/-- The duty with another reading of tač. b. -/
def encloseReading (proved : Applicant → Enclosures → Prop) : Norm Applicant Enclosures :=
  { source := rulebook "čl. 4 st. 2"
    scope := fun a => a.files = true
    deontic := .duty fun a e => e.birthExtract = true ∧ proved a e ∧ e.maritalStatus = true ∧
      e.registeredStay = true ∧ e.recommendation = true ∧ e.groundsEvidence = true }

/-- A reading not taken: a stateless person encloses a paper on their status instead of a proof of citizenship. -/
theorem met_if_status_paper_enough :
    ¬ ImpossibleDuty (encloseReading fun a e => Stateless a ∨ CitizenshipProved a e) := by
  refine not_impossibleDuty_of_meetable rfl fun a _ => ?_
  cases h : a.citizenOf with
  | nil => exact ⟨⟨true, none, true, true, true, true⟩, rfl, Or.inl h, rfl, rfl, rfl, rfl⟩
  | cons z zs =>
    have hz : z ∈ a.citizenOf := by rw [h]; exact List.mem_cons_self _ _
    exact ⟨⟨true, some z, true, true, true, true⟩, rfl, Or.inr ⟨z, rfl, Or.inl hz, hz⟩, rfl, rfl, rfl, rfl⟩

/-- Another reading not taken: proof of a citizenship once held would do. It helps those who lost one, not the witness. -/
def FormerCounts (a : Applicant) (e : Enclosures) : Prop :=
  ∃ z, e.citizenshipProof = some z ∧ (z ∈ a.citizenOf ∨ z ∈ a.formerlyCitizenOf)

theorem met_if_former_citizenship_enough {a : Applicant} {z : State} (h : z ∈ a.formerlyCitizenOf) :
    ¬ ImpossibleDutyAt (encloseReading FormerCounts) a :=
  fun hi => hi.2 ⟨true, some z, true, true, true, true⟩ ⟨rfl, ⟨z, rfl, Or.inr h⟩, rfl, rfl, rfl, rfl⟩

theorem defect_even_if_former_counts : ImpossibleDuty (encloseReading FormerCounts) := by
  refine ⟨witness, Norm.applies_of_no_exceptions rfl rfl, fun e he => ?_⟩
  obtain ⟨_, ⟨z, _, hz⟩, _⟩ := he
  rcases hz with h | h <;> cases h

end BihLaw.Findings.Bih2355CrossCheck
