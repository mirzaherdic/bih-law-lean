import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-1505, cross-check (MH-1416)

Second formalization, written without reading `BihLaw.Findings.Bih1505` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1416 and the texts in `corpus/`.

**The texts.**

* Canton, čl. 163 st. 1: where the supervised person has not carried out a non-monetary measure and "ta se mjera ne može izvršiti ni
  preko druge osobe, već je mora izvršiti osobno samo subjekt nadzora", the inspector imposes a fine to compel, with a new period and
  the threat of a new and higher fine. St. 2: the amount is that of the regulation the measure rests on. St. 3: "Ako propisom iz
  stavka (2) ovog članka nije određen iznos novčane kazne …, novčana kazna za fizičku osobu iznosi od 200,00 KM do 1.000,00 KM …"
* ZUP, čl. 283 st. 1 to 3: a fine compels an act no other person can do; the body first threatens it; "Prisilna novčana kazna koja se
  na osnovu stava 2. ovog člana izriče prvi put ne može biti veća od 50 DM."
* ZUP, čl. 1 st. 1: cantonal administrative bodies must act under it; st. 2: cantonal supplementary rules "moraju biti sukladna ovom
  zakonu"; čl. 2 and 3: only a special *federal* law may regulate a question otherwise.
* FBiH Zakon o inspekcijama, čl. 151: the inspector imposes a fine to compel; no amount. Čl. 165 st. 1 tač. 14 with st. 2 and 3 gives
  amounts for a legal person, its responsible person and a natural person *registered* for an activity; čl. 166 st. 4 a natural
  person only for čl. 151 st. 3, the repeated failure. For the **first** fine of a **citizen** it has no amount, and čl. 81 st. 1
  sends what it does not regulate to the ZUP.

**Readings.**

* ZUP binds the cantonal inspector whichever regulation is overseen, so this finding does not rest on part VII of the federal
  inspection law.
* A special federal law that sets the fine is an exception (ZUP čl. 2). Čl. 81 st. 1 ('ovim ili drugim zakonom') is read with ZUP
  čl. 2: a cantonal law is not the 'other law' that may depart from the ZUP. Canton čl. 94 (ZUP applies to what cantonal laws do not
  regulate) is the canton's own claim, not a clause by which the ZUP yields.
* The fine is for one subject: a natural person who is a citizen, registered for nothing.
* 1 DM is counted as 1 KM. The sums are in fening; any rate under 4 KM to the DM gives the same result (`conflict_any_rate`).
-/

namespace BihLaw.Findings.Bih1505CrossCheck

open BihLaw

/-- Whose inspector carries out the supervision. -/
inductive Level where
  | federal
  | cantonal
  deriving Repr, DecidableEq

/-- Whose regulation the supervision enforces. -/
inductive Regulation where
  | federalOrState
  | cantonal
  deriving Repr, DecidableEq

/-- On whom the fine is imposed. -/
inductive Subject where
  | citizen
  | registeredNaturalPerson
  | legalPerson
  deriving Repr, DecidableEq

/-- An inspector's measure that was not carried out. -/
structure Situation where
  inspector : Level
  regulation : Regulation
  subject : Subject
  /-- a non-monetary measure only the supervised person can carry out -/
  personalAct : Bool
  /-- the regulation the measure rests on sets the fine (canton čl. 163 st. 2) -/
  amountInRegulation : Bool
  /-- a special federal law sets the fine (ZUP čl. 2) -/
  amountInFederalLaw : Bool
  /-- the fine was threatened and the period has run out (ZUP čl. 283 st. 2) -/
  threatened : Bool
  firstFine : Bool
  deriving Repr, DecidableEq

abbrev Fine := Patterns.Qty .fening

/-- Canton čl. 163 st. 1 and 3, a natural person. -/
def cantonal : Norm Situation Fine where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o inspekcijama Županije Zapadnohercegovačke"
      gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article := "čl. 163 st. 3" }
  enacted := 20090326
  scope s := s.inspector = .cantonal ∧ s.personalAct = true ∧ s.amountInRegulation = false ∧ s.subject ≠ .legalPerson
  deontic := .duty fun _ c => Patterns.km 200 ≤ c ∧ c ≤ Patterns.km 1000

/-- Where the exception is written. -/
def exceptionSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku"
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 2" }

/-- ZUP čl. 283 st. 3 with a ceiling of `max`; a special federal law is an exception. -/
def zupFor (max : Fine) : Norm Situation Fine where
  source :=
    { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku"
      gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article := "čl. 283 st. 3" }
  scope s := s.personalAct = true ∧ s.threatened = true ∧ s.firstFine = true
  exceptions := [⟨exceptionSource, fun s => s.amountInFederalLaw = true⟩]
  deontic := .duty fun _ c => c ≤ max

/-- 50 DM, counted as 50 KM. -/
def zup : Norm Situation Fine := zupFor (Patterns.km 50)

/-- A citizen did not carry out a measure only the citizen can carry out; the fine was threatened; no regulation sets its amount. -/
def witness : Situation := ⟨.cantonal, .federalOrState, .citizen, true, false, false, true, true⟩

theorem conflict_at (r : Regulation) (max : Fine) (h : max < Patterns.km 200) :
    GenuineConflictAt cantonal (zupFor max) { witness with regulation := r } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by simp [witness]⟩,
      ⟨⟨rfl, rfl, rfl⟩, by simp [zupFor, witness]⟩, by
      intro c hc
      have h1 : (Patterns.km 200).val ≤ c.val := hc.1.1
      have h2 : c.val ≤ max.val := hc.2
      have h3 : max.val < (Patterns.km 200).val := h
      omega⟩,
    unsettled_of_order_ne (by intro e; cases e) (fun h => h) (fun h => h)⟩

/-- The first fine must be at least 200 KM under the canton's law and at most 50 under the ZUP. -/
theorem conflict : GenuineConflict cantonal zup :=
  ⟨_, conflict_at .federalOrState _ (by decide)⟩

/-- The same when the inspector oversees cantonal regulations: the ZUP binds the canton's bodies there too. -/
theorem conflict_cantonal_regulation : GenuineConflict cantonal zup :=
  ⟨_, conflict_at .cantonal _ (by decide)⟩

/-- The rate of the DM does not matter: any rate under 4 KM (400 fening) to the DM leaves the ceiling under 200 KM. -/
theorem conflict_any_rate (rate : Nat) (h : rate < 400) : GenuineConflict cantonal (zupFor ⟨50 * rate⟩) :=
  ⟨_, conflict_at .federalOrState _ (by
    show 50 * rate < 200 * 100 + 0
    omega)⟩

/-- Control: where a special federal law sets the fine, the ZUP gives way and nothing collides. -/
theorem no_collision_special_federal_law (s : Situation) (h : s.amountInFederalLaw = true) : ¬ Collide cantonal zup s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih1505CrossCheck
