import BihLaw.Defects

/-!
# BIH-2583: disability benefits withheld while a sentence for a crime of čl. 22 is served

Examined in MH-3067; rejected. FBiH Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom (13/25, with 36/26):

* čl. 22 st. 1: 'Prava utvrđena ovim zakonom ne može ostvarivati lice koje je pravosnažnom sudskom presudom osuđeno za krivično djelo' (a list);
  st. 2: 'gubi pravo koje mu je … priznato prije donošenja presude'; st. 3: 'Prestanak prava … utvrdit će prvostepeni organ posebnim rješenjem,
  zaključno sa danom pravosnažnosti presude.'
* čl. 23 st. 1: 'Korisniku prava, osuđenom pravosnažnom sudskom presudom na kaznu zatvora u trajanju od šest mjeseci i duže za djela iz člana 22. ovog
  zakona, ne pripadaju ta prava za vrijeme dok se nalazi na izdržavanju kazne.' The words 'za djela iz člana 22.' are from 36/26 čl. 7.

**The reading.** 'Korisnik prava' in čl. 23 st. 1 is the person whose right was recognised by a decision, not one to whom the right still belongs.
Then the rule has cases (`not_dead`). Grounds:
* the rule itself says that the rights do *not* belong to this 'korisnik' ('ne pripadaju ta prava'), so the word cannot mean that they do;
* čl. 22 st. 5 and 23 st. 2 call 'korisnik' a person who is paid nothing, or whose half is withheld;
* the end of the right is established by a decision of its own (čl. 22 st. 3), so there is a time in prison with the old decision still standing.
This is an inference, no clause. The rule then repeats for the time in prison what čl. 22 already says (`same_result`). A superfluous rule is no dead rule.

**Controls.** `dead_if_right_still_held`: if 'korisnik' were only a person to whom the right still belongs, no case would be left.
`settled_if_return_implied`: if the rule implied that the rights come back after prison, that implied rule would be narrower than čl. 22 st. 2 and prevail,
so no conflict would follow from it either.
-/

namespace BihLaw.Findings.Bih2583

/-- A person with disability, on a day. -/
structure Person where
  /-- a right under the law was recognised by a decision -/
  recognised : Bool
  /-- finally convicted of a crime listed in čl. 22 st. 1 -/
  convictedOfListedCrime : Bool
  /-- length of the prison sentence, in months -/
  sentenceMonths : Nat
  /-- is serving that sentence -/
  serving : Bool

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 13/25, 36/26", article := article }

/-- Čl. 23 st. 1 (quoted above), for a given meaning of 'korisnik prava'. Conditions: a beneficiary, finally convicted of a crime of čl. 22, sentenced to
six months or more, serving the sentence. The conduct is the amount paid. -/
def withheld (beneficiary : Person → Prop) : Norm Person Nat :=
  { source := src "čl. 23 st. 1"
    enacted := 20250301
    scope := fun p => beneficiary p ∧ p.convictedOfListedCrime = true ∧ 6 ≤ p.sentenceMonths ∧ p.serving = true
    deontic := .duty fun _ paid => paid = 0 }

/-- The reading taken: the right was recognised by a decision. -/
def RightRecognised (p : Person) : Prop := p.recognised = true

/-- The reading not taken: the right was recognised and still belongs to the person, which čl. 22 st. 1 to 3 exclude after the conviction. -/
def RightStillHeld (p : Person) : Prop := p.recognised = true ∧ p.convictedOfListedCrime = false

/-- The rule has a case: a beneficiary convicted of a war crime, serving ten years. -/
theorem not_dead : ¬ DeadRule (withheld RightRecognised) :=
  not_deadRule_of_scope (s := ⟨true, true, 120, true⟩) ⟨rfl, rfl, by decide, rfl⟩

/-- Control: on the other meaning the rule would be dead. -/
theorem dead_if_right_still_held : DeadRule (withheld RightStillHeld) :=
  fun _ h => Bool.noConfusion (h.1.2.symm.trans h.2.1)

/-- Čl. 22 st. 2 (quoted above). Conditions: a recognised right and a final conviction of a listed crime, whatever the sentence. -/
def lost : Norm Person Nat :=
  { source := src "čl. 22 st. 2"
    enacted := 20250301
    scope := fun p => p.recognised = true ∧ p.convictedOfListedCrime = true
    deontic := .duty fun _ paid => paid = 0 }

/-- Both provisions ask the same, so nothing collides. -/
theorem same_result : ¬ GenuineConflict (withheld RightRecognised) lost :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h 0 ⟨rfl, rfl⟩

/-- A rule čl. 23 st. 1 does not state: after the sentence is served the rights may be paid again. -/
def returnsAfterPrison : Norm Person Nat :=
  { source := src "čl. 23 st. 1"
    enacted := 20250301
    scope := fun p => p.recognised = true ∧ p.convictedOfListedCrime = true ∧ 6 ≤ p.sentenceMonths ∧ p.serving = false
    deontic := .permission fun _ _ => True }

/-- Control: if it were implied, it would be the narrower rule of the same act and prevail. -/
theorem settled_if_return_implied : Settled returnsAfterPrison lost :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1⟩, ⟨true, true, 120, true⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2583
