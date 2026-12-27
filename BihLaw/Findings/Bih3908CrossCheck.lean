import BihLaw.Defeasible

/-!
# BIH-3908, blind cross-check (MH-2605)

Independent second formalization, from the claim and the corpus text only. An unfounded entry stands in the RS register of business
entities, and a person with a legal interest asks the registration court to delete it. The conduct judged is the day of the request.
Days are counted from the day of the decision by which the entry was made (day 0).
-/

namespace BihLaw.Findings.Bih3908CrossCheck

/-- The RS law on the registration of business entities, at the article given. -/
def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o registraciji poslovnih subjekata u Republici Srpskoj"
    gazette := "Službeni glasnik Republike Srpske 67/13, 15/16, 84/19, 1/26"
    article }

/-- Who starts the procedure for deletion. -/
inductive Starter where
  /-- a person with a legal interest -/
  | interestedPerson
  /-- the registration court of its own motion -/
  | court
  deriving DecidableEq

structure Situation where
  starter : Starter
  /-- the entry is unfounded: made without a prescribed document, not aligned with later conditions, or otherwise not allowed by law
  (čl. 74 st. 1) -/
  unfounded : Bool
  /-- the entry is final ('konačni upis') -/
  final : Bool
  /-- the day the decision on the entry was published on the Agency's website, if it was (čl. 15 st. 1, čl. 87 st. 1) -/
  onWebsite : Option Nat
  /-- the day the entry was published in the gazette, if it was (čl. 87 st. 1) -/
  inGazette : Option Nat

/-- The day the request reaches the court. -/
structure Conduct where
  day : Nat

/-- A time limit of `n` days from a publication; it does not run before the publication. -/
def within (published : Option Nat) (n day : Nat) : Prop := ∀ p, published = some p → day ≤ p + n

/-- Čl. 73 st. 2: 'Lice koje ima pravni interes može nadležnom registarskom sudu podnijeti zahtjev za brisanje neosnovanog konačnog upisa.'
St. 3: 'Zahtjev iz stava 2. ovog člana podnosi se u roku od 15 dana od dana objave rješenja o upisu na internet stranici Agencije, a
najkasnije u roku od 60 dana od dana objavljivanja upisa u „Službenom glasniku Republike Srpske“.' -/
def within15And60Days : Norm Situation Conduct where
  source := law "čl. 73 st. 3, čl. 73 st. 2"
  scope s := s.starter = .interestedPerson ∧ s.unfounded = true ∧ s.final = true
  deontic := .duty fun s c => within s.onWebsite 15 c.day ∧ within s.inGazette 60 c.day

/-- Čl. 74 st. 2: 'Registarski sud i lice koje ima pravni interes mogu pokrenuti postupak za brisanje neosnovanog izvršenog upisa najkasnije u
roku od jedne godine od dana donošenja rješenja kojim je izvršen neosnovani upis u sudski registar.'
Written for the person with a legal interest, whom the paragraph names beside the court. The entry is a final one here too: the same
procedure ends with 'rješenje o brisanju konačnog upisa' (čl. 75 st. 3). -/
def withinOneYear : Norm Situation Conduct where
  source := law "čl. 74 st. 2, čl. 74 st. 1, čl. 75 st. 3"
  scope s := s.starter = .interestedPerson ∧ s.unfounded = true ∧ s.final = true
  deontic := .permission fun _ c => c.day ≤ 365

/-- The entry was made without a prescribed document; the decision is on the website the same day (čl. 15 st. 2) and in the gazette on
day 20. -/
def witness : Situation :=
  { starter := .interestedPerson, unfounded := true, final := true, onWebsite := some 0, inGazette := some 20 }

/-- The same person, entry and request; one act; no clause orders the two. -/
theorem unsettled : ¬ Settled withinOneYear within15And60Days ∧ ¬ Settled within15And60Days withinOneYear :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The person asks for deletion on day 200. Čl. 74 st. 2 allows it, as a year has not passed since the decision; by čl. 73 st. 3 the
request is late, as day 15 and day 80 have passed. -/
theorem conflict : GenuineConflict withinOneYear within15And60Days := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    ⟨200⟩, ?_, ?_⟩, unsettled⟩
  · show (200 : Nat) ≤ 365
    omega
  · intro h
    have : (200 : Nat) ≤ 0 + 15 := h.1 0 rfl
    omega

/-! ## The other readings -/

/-- Čl. 74 st. 2 with both of those it names, the court and the person. -/
def withinOneYearBoth : Norm Situation Conduct :=
  { withinOneYear with scope := fun s => s.unfounded = true ∧ s.final = true }

/-- Control: with the court taken in, čl. 73 is the narrower rule and prevails. `conflict` does not use this comparison: čl. 74 st. 2 names
the person in words, and would then say nothing about a person whose entry was published in time. -/
theorem settled_if_court_included : Settled within15And60Days withinOneYearBoth :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { witness with starter := .court }, ⟨rfl, rfl⟩, fun h => by cases h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 74 st. 2 as an outer limit only ('najkasnije'), beside other limits. -/
def oneYearOuterLimit : Norm Situation Conduct :=
  { withinOneYear with deontic := .duty fun _ c => c.day ≤ 365 }

/-- Control: two limits of that kind can be kept together. The paragraph says what the person may do ('mogu pokrenuti postupak'), and čl. 73
st. 3 already has an outer limit of its own, so the year would add none in the witness. -/
theorem no_collision_if_outer_limit : ¬ Collide oneYearOuterLimit within15And60Days witness := by
  intro h
  refine h.2.2 ⟨10⟩ ⟨?_, ?_, ?_⟩
  · show (10 : Nat) ≤ 365
    omega
  · intro p hp
    show 10 ≤ p + 15
    omega
  · intro p hp
    show 10 ≤ p + 60
    omega

end BihLaw.Findings.Bih3908CrossCheck
