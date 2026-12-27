import BihLaw.Defeasible

/-!
# BIH-3908: request to delete an unfounded entry in the register: 15, at most 60 days from publication (RS Zakon o registraciji poslovnih subjekata u Republici Srpskoj čl. 73 st. 3) vs one year from the decision (čl. 74 st. 2)

Formalized in MH-2601.

* čl. 73 st. 2: 'Lice koje ima pravni interes može nadležnom registarskom sudu podnijeti zahtjev za brisanje neosnovanog konačnog upisa.'
* čl. 73 st. 3: 'Zahtjev iz stava 2. ovog člana podnosi se u roku od 15 dana od dana objave rješenja o upisu na internet stranici Agencije, a najkasnije u roku od 60 dana od dana objavljivanja upisa u „Službenom glasniku Republike Srpske“.'
* čl. 74 st. 1: 'Nadležni registarski sud briše neosnovani upis na zahtjev lica koje ima pravni interes ili po službenoj dužnosti …'
* čl. 74 st. 2: 'Registarski sud i lice koje ima pravni interes mogu pokrenuti postupak za brisanje neosnovanog izvršenog upisa najkasnije u roku od jedne godine od dana donošenja rješenja kojim je izvršen neosnovani upis u sudski registar.'

The conflict rests on two readings the text leaves open.
* **What čl. 74 st. 2 says** (`YearReading`). *A power* (`.power`), the reading of `conflict`: 'mogu pokrenuti postupak … najkasnije u roku od jedne godine' lets the person start the proceedings during the year. *Only an outer limit* (`.limit`): the year
  from the decision caps the times of čl. 73, which run from publication; then both limits can be kept and nothing collides (`no_collision_if_limit_only`).
* **What is compared** (`Comparison`). *The rule for the person* (`.person`), the reading of `conflict`: čl. 74 st. 2 names the person with a legal interest beside the court, so for the person the two have the same conditions. *The paragraph whole*
  (`.courtAndPerson`): čl. 73 st. 3, for the person only, is narrower and prevails (`settled_if_compared_whole`). Then the year would be left to the court, though the paragraph names the person too.
No words of the act choose. 84/19 čl. 20 put 'lice koje ima pravni interes' for 'zainteresovano lice' in čl. 74 st. 2; within one act the date orders nothing.

Modelling choices.
* **'Konačan' and 'izvršen' entry** are taken as the same: čl. 75 st. 3 has the court end the one procedure by a decision 'o brisanju konačnog upisa', and st. 4 calls the same entry 'neosnovani upis'. If only a final entry fell under čl. 73 and every
  entry under čl. 74, čl. 73 would again be narrower: that has the result of `settled_if_compared_whole`.
* **The two times of čl. 73 st. 3** can be combined in more than one way. The norm takes the most generous: a request is in time if either still runs. The witness is late under each.
-/

namespace BihLaw.Findings.Bih3908

inductive Initiator where
  /-- 'lice koje ima pravni interes' -/
  | interestedPerson
  /-- the registration court of its own motion -/
  | court
  deriving DecidableEq, Repr

/-- A step to delete an entry. Days are counted from the decision on the entry. -/
structure Step where
  initiator : Initiator
  /-- the entry is final, carried out and unfounded (čl. 73 st. 2, 74 st. 1) -/
  unfoundedEntry : Bool
  /-- day of publication on the Agency's site -/
  onSite : Nat
  /-- day of publication in the gazette -/
  inGazette : Nat
  /-- today -/
  today : Nat
  deriving DecidableEq, Repr

/-- Whether the proceedings are started today. -/
abbrev Starts := Bool

inductive YearReading where
  | power
  | limit
  deriving DecidableEq, Repr

inductive Comparison where
  | person
  | courtAndPerson
  deriving DecidableEq, Repr

def regSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o registraciji poslovnih subjekata u Republici Srpskoj",
    gazette := "Službeni glasnik Republike Srpske 67/13, 15/16, 84/19, 1/26", article }

/-- čl. 73 st. 2 and 3 (quoted above). Conditions: a person with a legal interest, an unfounded final entry. Compliant: a request only while 15 days from the site or 60 days from the gazette still run. -/
def shortTime : Norm Step Starts :=
  { source := regSource "čl. 73 st. 3"
    scope := fun s => s.unfoundedEntry = true ∧ s.initiator = .interestedPerson
    deontic := .duty fun s c => c = true → s.today ≤ s.onSite + 15 ∨ s.today ≤ s.inGazette + 60 }

/-- čl. 74 st. 2 (quoted above). Conditions: an unfounded entry; the person with a legal interest, or (compared whole) also the court. As a power it allows starting in the year; as a limit it forbids starting later. -/
def oneYear (k : Comparison) (r : YearReading) : Norm Step Starts :=
  { source := regSource "čl. 74 st. 2"
    scope := fun s => s.unfoundedEntry = true ∧ (s.initiator = .interestedPerson ∨ k = .courtAndPerson)
    deontic := match r with
      | .power => .permission fun s c => c = true ∧ s.today ≤ 365
      | .limit => .duty fun s c => c = true → s.today ≤ 365 }

def witness : Step := ⟨.interestedPerson, true, 3, 20, 120⟩

theorem collide (k : Comparison) : Collide (oneYear k .power) shortTime witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, true, ⟨rfl, by decide⟩,
    fun h => absurd (h rfl) (by decide)⟩

theorem unsettled (r : YearReading) : ¬ Settled (oneYear .person r) shortTime ∧ ¬ Settled shortTime (oneYear .person r) :=
  unsettled_within_act rfl rfl
    (fun _ => ⟨fun h => ⟨h.1, h.2.elim id (fun h => Comparison.noConfusion h)⟩, fun h => ⟨h.1, Or.inl h.2⟩⟩)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: an entry the law did not allow is decided, published on the Agency's site on day 3 and in the gazette on day 20. A creditor with a legal interest learns of it and asks for its deletion on day 120. Čl. 73 st. 3 closed that way
on day 80 at the latest; čl. 74 st. 2 keeps it open for the creditor until the end of the year. -/
theorem conflict : GenuineConflict (oneYear .person .power) shortTime :=
  ⟨witness, collide .person, unsettled .power⟩

/-! ## Controls -/

/-- If čl. 74 st. 2 is only an outer limit, no step is allowed by it that čl. 73 forbids: not starting honours both. -/
theorem no_collision_if_limit_only (k : Comparison) (s : Step) : ¬ Collide (oneYear k .limit) shortTime s :=
  fun h => h.2.2 false ⟨fun h => Bool.noConfusion h, fun h => Bool.noConfusion h⟩

/-- If čl. 74 st. 2 is compared whole, čl. 73 st. 3 is the narrower rule and prevails. -/
theorem settled_if_compared_whole (r : YearReading) : Settled shortTime (oneYear .courtAndPerson r) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inl h.2⟩, { witness with initiator := .court }, ⟨rfl, Or.inr rfl⟩, fun h => Initiator.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A request within the times of čl. 73 st. 3 is no problem under either article. -/
theorem no_collision_if_early (k : Comparison) (s : Step) (h : s.today ≤ s.inGazette + 60) : ¬ Collide (oneYear k .power) shortTime s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inr h

end BihLaw.Findings.Bih3908
