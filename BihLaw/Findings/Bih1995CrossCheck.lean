import BihLaw.Patterns.Numeric

/-!
# BIH-1995, cross-check (MH-1775)

Written from the claim and the corpus text, before the first formalization was opened.

* FBiH Zakon o zaštiti na radu (79/20) čl. 84 st. 1: 'Novčanom kaznom od 4.000,00 do 15.000,00 KM kaznit će se za prekršaj:
  1. poslodavac koji izrađuje tehničku dokumentaciju … 2. poslodavac ako stavi u upotrebu sredstva za rad, koja podliježu
  obavezi periodičnih pregleda i ispitivanja, bez pribavljenog zapisnika … 3. proizvođač i uvoznik radne opreme … 4.
  proizvođač i uvoznik opasnih materija …'. St. 2 has another range for the 'odgovorno lice kod pravnog lica'. Unlike čl. 83
  st. 3, 85 st. 3 and 86 st. 2, čl. 84 has no range for the 'poslodavac fizičko lice'.
* Čl. 3 st. 1 tač. a: 'poslodavac je pravno ili fizičko lice koje zapošljava jednog ili više radnika … Poslodavcem … smatra
  se i poljoprivrednik i fizičko lice koje samo ili sa članovima svoje porodice obavlja poljoprivrednu ili neku drugu
  djelatnost kao jedino ili glavno zanimanje'. So st. 1 reaches natural persons.
* FBiH Zakon o prekršajima (63/14, 19/25) čl. 22 st. 5: 'Za prekršaj propisan zakonom novčana kazna može se propisati za
  fizičko lice do 10.000,00 KM, …'. St. 6: for a person who performs a 'samostalnu poslovnu djelatnost - obrt', up to
  20.000 KM. St. 2: for safety at work fines may also be prescribed 'u višestrukom iznosu ili kao procenat' of an obligation
  or of the value of goods, up to 200.000 KM; čl. 84 prescribes a plain range, so st. 2 does not reach it.
* Čl. 12 st. 2 (penalties only 'u granicama koje određuje ovaj zakon'); čl. 113 st. 2: 'U slučaju da su drugi zakoni u
  Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.' By that clause the limit binds whoever fines, not
  only the legislator (`docs/method/conflicts.md`, "Čl. 113 of the FBiH misdemeanour law").

Both laws are federal. The safety law is later (7. 11. 2020 against 14. 8. 2014; 19/25 left čl. 12, 22 and 113 alone), the
clause gives the earlier one priority: the rules point opposite ways.
-/

namespace BihLaw.Findings.Bih1995CrossCheck

open BihLaw BihLaw.Patterns

/-- The offender, by the classes of čl. 22 st. 5 and 6. -/
inductive Person where
  | legal
  /-- 'odgovorna osoba u pravnom licu' -/
  | responsible
  /-- a natural person performing a 'samostalna poslovna djelatnost - obrt' -/
  | craftsman
  /-- any other natural person -/
  | natural
  deriving DecidableEq, Repr

/-- The four points of čl. 84 st. 1. -/
inductive Offence where
  | designWithoutMeasures
  | equipmentWithoutRecord
  | equipmentWithoutDocument
  | dangerousWithoutInstructions
  deriving DecidableEq, Repr

/-- One misdemeanour of čl. 84 st. 1 for which a fine is set. -/
structure Case where
  person : Person
  offence : Offence
  /-- 'zapošljava jednog ili više radnika' -/
  hasWorkers : Bool
  /-- a farmer, or a natural person performing an activity as the only or main occupation -/
  mainOccupation : Bool
  /-- a producer or importer of the equipment (tač. 3) or dangerous materials (tač. 4) -/
  producerOrImporter : Bool
  /-- the fine is prescribed as a multiple or percentage of an obligation or value (čl. 22 st. 2) -/
  proportionalFine : Bool
  deriving DecidableEq, Repr

/-- 'Poslodavac' (čl. 3 st. 1 tač. a). -/
def Case.Employer (s : Case) : Prop :=
  s.person ≠ .responsible ∧
    (s.hasWorkers = true ∨ ((s.person = .natural ∨ s.person = .craftsman) ∧ s.mainOccupation = true))

/-- The offender each point names. -/
def Case.Named (s : Case) : Prop :=
  match s.offence with
  | .designWithoutMeasures | .equipmentWithoutRecord => s.Employer
  | .equipmentWithoutDocument | .dangerousWithoutInstructions =>
      s.person ≠ .responsible ∧ s.producerOrImporter = true

def safety : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu"
    gazette := "Službene novine Federacije BiH 79/20", article := "čl. 84 st. 1" }

def misdemeanours (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- Čl. 84 st. 1: the named offender may be fined any amount from 4.000 to 15.000 KM. The range is a plain one. -/
def range : Norm Case (Qty .fening) :=
  { source := safety
    enacted := 20201107
    scope := fun s => s.Named ∧ s.proportionalFine = false
    deontic := .permission fun _ c => km 4000 ≤ c ∧ c ≤ km 15000 }

/-- Čl. 113 st. 2: the other laws in the Federation. -/
def OtherLaw (src : Source) : Prop :=
  src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"

/-- Čl. 22 st. 6: the craftsman has a limit of 20.000 KM. -/
def craft : Exception Case :=
  { source := misdemeanours "čl. 22 st. 6", holds := fun s => s.person = .craftsman }

/-- Čl. 22 st. 2: fines set as a multiple or percentage have their own limit. -/
def proportional : Exception Case :=
  { source := misdemeanours "čl. 22 st. 2", holds := fun s => s.proportionalFine = true }

/-- Čl. 22 st. 5: for a misdemeanour prescribed by a law, at most 10.000 KM for a natural person. -/
def ceiling : Norm Case (Qty .fening) :=
  { source := misdemeanours "čl. 22 st. 5"
    enacted := 20140814
    scope := fun s => s.person = .natural ∨ s.person = .craftsman
    exceptions := [craft, proportional]
    overrides := OtherLaw
    deontic := atMost fun _ => km 10000 }

theorem later : PrevailsBy .posterior range ceiling := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [range, ceiling, safety, misdemeanours]

theorem clause : PrevailsBy .express ceiling range :=
  Or.inr ⟨by simp [ceiling, OtherLaw, range, safety], rfl, rfl⟩

theorem unsettled : ¬ Settled range ceiling ∧ ¬ Settled ceiling range :=
  ⟨fun h => h.2 .express clause, fun h => h.2 .posterior later⟩

/-- Every natural person who is no craftsman and whom čl. 84 st. 1 names, for any of the four points: 12.000 KM is within
the range and above the limit. -/
theorem conflict_each {s : Case} (hp : s.person = .natural) (hn : s.Named) (hf : s.proportionalFine = false) :
    GenuineConflictAt range ceiling s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hn, hf⟩, ⟨Or.inl hp, ?_⟩, km 12000, ⟨by decide, by decide⟩, ?_⟩, unsettled⟩
  · intro e he
    simp only [ceiling, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · simp [craft, hp]
    · simp [proportional, hf]
  · intro h
    exact absurd (show (km 12000).val ≤ (km 10000).val from h) (by decide)

/-- A farmer, no craftsman, with one worker, who puts into use a machine subject to periodic inspection without the record. -/
def witness : Case := ⟨.natural, .equipmentWithoutRecord, true, true, false, false⟩

/-- Witness: the court fines the farmer 12.000 KM. Čl. 84 st. 1 tač. 2 allows it; čl. 22 st. 5 does not. -/
theorem conflict : GenuineConflict range ceiling :=
  ⟨witness, conflict_each rfl ⟨by decide, Or.inl rfl⟩ rfl⟩

/-- Control: nothing collides for a craftsman, whose own limit (20.000 KM) lies above the range. -/
theorem no_collision_craftsman {s : Case} (h : s.person = .craftsman) : ¬ Collide range ceiling s :=
  not_collide_of_defeated_right ⟨craft, by simp [ceiling], h⟩

end BihLaw.Findings.Bih1995CrossCheck
