import BihLaw.Defeasible

/-!
# BIH-3064: identity card of a foreigner under 18 with permanent residence (state Zakon o strancima čl. 94 st. 1, 2 vs rulebook čl. 89 st. 3): no conflict

Decided in MH-2122.

**The law**, čl. 94 st. 1: 'Strancu kojem je odobren stalni boravak nadležni organ u mjestu u kojem ima prebivalište izdaje ličnu kartu za stranca.' St. 2 obliges the foreigner to apply within eight days of the personal number.
St. 3: the card is issued for five years, 'ako drugačije nije određeno posebnim propisom'. No age anywhere.

**The rulebook**, čl. 89 st. 3: 'Lična karta za strance izdaje se strancu koji je navršio 18 godina života sa rokom važenja od pet godina računajući od dana izdavanja.'

**The reading.** St. 3 orders a card for an adult and fixes how long it is valid. It has no 'samo' and no ban, so it says nothing on a foreigner under 18. A ban could come only from an *a contrario* argument, and the rulebook read whole speaks against it:
* čl. 87 st. 3 obliges 'stranac' with a personal number to apply, and čl. 88 st. 3 lists what is enclosed, neither with an age;
* čl. 89 st. 2 gives every applicant a confirmation 'o prijemu zahtjeva i preuzimanju lične karte';
* no article says what is done with an application of a minor, as a rule that refuses the card would;
* the law on the identity card of citizens words its rule on validity in the same way ('Državljaninu starijem od 18 godina izdaje se lična karta sa rokom važenja od deset godina', čl. 17 st. 1) and says in other articles who has a card (čl. 3, 8).
This is an inference, not a clause. For the other reading: the law gives five years to everybody, so the words on the age add little if they exclude nobody. On that reading the conflict is genuine (`conflict_a_contrario`).
-/

namespace BihLaw.Findings.Bih3064

open BihLaw

structure Foreigner where
  permanentResidence : Bool
  /-- the personal number is determined and the application filed (law čl. 94 st. 2, rulebook čl. 87 st. 3) -/
  applied : Bool
  age : Nat
  deriving Repr

/-- What the competent body does on the application. -/
inductive Conduct where
  | refuse
  /-- issues the card, valid for this many years -/
  | issue (years : Nat)
  deriving DecidableEq, Repr

def rulebook : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
    gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article := "čl. 89 st. 3" }

/-- Law čl. 94 st. 1 with st. 2, 3 (quoted above): every foreigner with permanent residence who applies gets the card, for five years. -/
def cardForAll : Norm Foreigner Conduct :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
                gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article := "čl. 94 st. 1" }
    scope := fun s => s.permanentResidence = true ∧ s.applied = true
    deontic := .duty fun _ c => c = .issue 5 }

/-- Rulebook čl. 89 st. 3 (quoted above), as written: an adult's card, valid for five years. -/
def cardForAdult : Norm Foreigner Conduct :=
  { source := rulebook
    scope := fun s => s.permanentResidence = true ∧ s.applied = true ∧ 18 ≤ s.age
    deontic := .duty fun _ c => c = .issue 5 }

/-- Both are honoured in every case by issuing the card for five years. -/
theorem no_collision (s : Foreigner) : ¬ Collide cardForAll cardForAdult s :=
  fun ⟨_, _, h⟩ => h (.issue 5) ⟨rfl, rfl⟩

theorem not_genuine : ¬ GenuineConflict cardForAll cardForAdult :=
  fun ⟨s, h⟩ => no_collision s h.1

/-- The rulebook as written does not govern a foreigner under 18. -/
theorem silent_on_minors (s : Foreigner) (h : s.age < 18) : ¬ cardForAdult.applies s :=
  fun ha => Nat.not_le_of_gt h ha.1.2.2

/-- The reading not taken, *a contrario*: a foreigner under 18 gets no card. -/
def noCardForMinor : Norm Foreigner Conduct :=
  { source := rulebook
    scope := fun s => s.permanentResidence = true ∧ s.applied = true ∧ s.age < 18
    deontic := .duty fun _ c => c = .refuse }

/-- Control: on that reading the conflict is genuine, for a foreigner of sixteen. -/
theorem conflict_a_contrario : GenuineConflict cardForAll noCardForMinor :=
  ⟨{ permanentResidence := true, applied := true, age := 16 },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩,
      fun _ ⟨h, h'⟩ => Conduct.noConfusion (h.symm.trans h')⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih3064
