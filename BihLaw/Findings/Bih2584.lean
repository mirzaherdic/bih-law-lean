import BihLaw.Defeasible

/-!
# BIH-2584: disability benefits of a person in custody on a charge of a crime of čl. 22

Examined in MH-3067; rejected, as its twins BIH-2596 and BIH-4465. FBiH Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa
invaliditetom (13/25, with 36/26):

* čl. 22 st. 4: 'Licu koje je ostvarilo pravo po ovom zakonu, a protiv kojeg je pokrenut krivični postupak zbog djela iz stava (1) ovog člana, ne
  isplaćuju se novčana primanja za vrijeme do okončanja tog postupka'. St. 5: 'Zadržana novčana primanja isplatit će se licu iz stava (4)' on an
  acquittal or the like.
* čl. 23 st. 2: 'Ako se korisnik novčanih naknada za priznata prava nalazi u pritvoru, članovima porodice koje korisnik izdržava za vrijeme trajanja
  pritvora, isplaćuje se polovina tih primanja.' Then: 'Zadržana polovina primanja isplatit će se korisniku', on the same outcomes.

**The reading.** The two paragraphs name two recipients: čl. 22 st. 4 stops payment *to the person* ('Licu … ne isplaćuju se'), čl. 23 st. 2 orders
payment *to the family*. Half to the family and nothing to the person honours both (`not_genuine`). Grounds:
* the words of st. 4 name the recipient, and čl. 23 st. 2 covers custody without a word on the charge, also after 36/26 limited st. 1 of the same
  article to the crimes of čl. 22 and left st. 2 alone;
* 'zadržana' primanja (čl. 22 st. 5) are what was withheld, which beside čl. 23 st. 2 is the other half: nothing is paid twice (`nothing_paid_twice`);
* the FBiH law on veterans' rights (33/04) čl. 37 st. 2 pays half to the family of a beneficiary in custody precisely where the charge is for the crimes
  that exclude the right.
This is an inference, no clause. That the family of an accused at liberty gets nothing is a difference, no contradiction.

**The other reading** (control, `conflict_if_full_stop`): čl. 22 st. 4 stops the benefits whoever receives them. Then the conditions cross within one act
and the conflict would be genuine.
-/

namespace BihLaw.Findings.Bih2584

/-- A beneficiary of cash benefits under the law, not finally convicted. -/
structure Beneficiary where
  /-- criminal proceedings for a crime of čl. 22 st. 1 are pending -/
  chargedWithListedCrime : Bool
  /-- in custody ('u pritvoru'), on whatever charge -/
  inCustody : Bool
  /-- maintains members of the family -/
  maintainsFamily : Bool
  /-- the month's benefits, in fening -/
  benefits : Nat

/-- What the Ministry pays for the month, in fening. -/
structure Payment where
  toPerson : Nat
  toFamily : Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 13/25, 36/26", article := article }

/-- Čl. 22 st. 4 (quoted above). Condition: pending proceedings for a listed crime. Compliant: nothing is paid to the person. -/
def stopped : Norm Beneficiary Payment :=
  { source := src "čl. 22 st. 4"
    enacted := 20250301
    scope := fun b => b.chargedWithListedCrime = true
    deontic := .duty fun _ p => p.toPerson = 0 }

/-- Čl. 23 st. 2 (quoted above). Conditions: custody and a family the beneficiary maintains. Compliant: half is paid to the family, and the other half is
withheld. -/
def familyHalf : Norm Beneficiary Payment :=
  { source := src "čl. 23 st. 2"
    enacted := 20250301
    scope := fun b => b.inCustody = true ∧ b.maintainsFamily = true
    deontic := .duty fun b p => p.toFamily = b.benefits / 2 ∧ p.toPerson = 0 }

/-- One payment honours both articles for every beneficiary: half to the family, nothing to the person. -/
theorem both_honoured (b : Beneficiary) :
    ∃ p : Payment, p.toPerson = 0 ∧ (p.toFamily = b.benefits / 2 ∧ p.toPerson = 0) :=
  ⟨⟨0, b.benefits / 2⟩, rfl, rfl, rfl⟩

/-- So nothing collides. -/
theorem not_genuine : ¬ GenuineConflict stopped familyHalf :=
  fun ⟨b, ⟨_, _, h⟩, _⟩ => (both_honoured b).elim fun p hp => h p hp

/-- What was withheld and goes to the person on an acquittal, with the family's half, is the month's benefits once. -/
theorem nothing_paid_twice (b : Beneficiary) : (b.benefits - b.benefits / 2) + b.benefits / 2 = b.benefits := by omega

/-- The reading not taken: čl. 22 st. 4 stops the benefits whoever receives them. -/
def fullStop : Norm Beneficiary Payment :=
  { stopped with deontic := .duty fun _ p => p.toPerson = 0 ∧ p.toFamily = 0 }

/-- Control: then a beneficiary in custody on a war crimes charge, with a family to maintain and 500 KM a month, would be a genuine conflict. -/
theorem conflict_if_full_stop : GenuineConflict fullStop familyHalf := by
  refine ⟨⟨true, true, true, 50000⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · intro p ⟨⟨_, h1⟩, h2, _⟩
    exact absurd (h1.symm.trans h2) (by decide)
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false, true, 50000⟩) rfl (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := ⟨false, true, true, 50000⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2584
