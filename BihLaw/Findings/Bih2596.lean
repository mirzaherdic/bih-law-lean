import BihLaw.Defeasible

/-!
# BIH-2596: benefits of a civilian victim of war in custody on a charge of a war crime

Examined in MH-3068; rejected. FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23), applied from 1. 1. 2024:

* čl. 13 st. 4: 'Osobi koja je ostvarila pravo po ovom zakonu, a protiv koje je pokrenut krivični postupak zbog djela iz stava (1) ovog člana, ne
  isplaćuju se novčana primanja za vrijeme do okončanja tog postupka'. St. 5: 'Zadržana novčana primanja isplatit će se osobi iz stava (4)' on an
  acquittal or the like.
* čl. 14 st. 2: 'Ako se korisnik mjesečnih novčanih primanja nalazi u pritvoru, članovima porodice koje korisnik izdržava, za vrijeme trajanja pritvora,
  isplaćuje se polovina tih primanja. Zadržana polovina primanja isplatit će se korisniku', on the same outcomes.

**The reading.** The two paragraphs name two recipients: st. 4 stops payment *to the person* ('Osobi … ne isplaćuju se'), čl. 14 st. 2 orders payment
*to the family*. Paying the family half and the person nothing honours both (`not_genuine`). Grounds:
* the words of st. 4 name the recipient, and čl. 14 st. 2 covers custody without a word on the charge;
* the rules on what is given back fit: 'zadržana' primanja are what was withheld, which beside čl. 14 st. 2 is the other half. Nothing is paid twice
  (`nothing_paid_twice`);
* the older FBiH law on veterans' rights (33/04) čl. 37 st. 2 pays half to the family of a beneficiary in custody precisely where the charge is
  for the crimes that exclude the right. So support of the family is not foreign to these charges.
This is an inference, no clause. That the family of an accused at liberty gets nothing is no contradiction: custody takes away the earner.

**The other reading** (control, `conflict_if_full_stop`): st. 4 stops the benefits whoever receives them. Then the conditions cross within one act and the
conflict would be genuine.
-/

namespace BihLaw.Findings.Bih2596

/-- A beneficiary of monthly cash benefits under the law, not finally convicted. -/
structure Beneficiary where
  /-- criminal proceedings for a crime of čl. 13 st. 1 are pending -/
  chargedWithListedCrime : Bool
  /-- in custody ('u pritvoru'), on whatever charge -/
  inCustody : Bool
  /-- maintains members of the family -/
  maintainsFamily : Bool
  /-- the month's benefits, in fening -/
  benefits : Nat

/-- What the paying body pays for the month, in fening. -/
structure Payment where
  toPerson : Nat
  toFamily : Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- Čl. 13 st. 4 (quoted above). Condition: pending proceedings for a listed crime. Compliant: nothing is paid to the person. -/
def stopped : Norm Beneficiary Payment :=
  { source := src "čl. 13 st. 4"
    enacted := 20230817
    scope := fun b => b.chargedWithListedCrime = true
    deontic := .duty fun _ p => p.toPerson = 0 }

/-- Čl. 14 st. 2 (quoted above). Conditions: custody and a family the beneficiary maintains. Compliant: half is paid to the family, and the other half is
withheld. -/
def familyHalf : Norm Beneficiary Payment :=
  { source := src "čl. 14 st. 2"
    enacted := 20230817
    scope := fun b => b.inCustody = true ∧ b.maintainsFamily = true
    deontic := .duty fun b p => p.toFamily = b.benefits / 2 ∧ p.toPerson = 0 }

/-- One payment honours both articles for every beneficiary: half to the family, nothing to the person. -/
theorem both_honoured (b : Beneficiary) :
    ∃ p : Payment, p.toPerson = 0 ∧ (p.toFamily = b.benefits / 2 ∧ p.toPerson = 0) :=
  ⟨⟨0, b.benefits / 2⟩, rfl, rfl, rfl⟩

/-- So nothing collides. -/
theorem not_genuine : ¬ GenuineConflict stopped familyHalf :=
  fun ⟨b, ⟨_, _, h⟩, _⟩ => (both_honoured b).elim fun p hp => h p hp

/-- What was withheld and goes to the person on an acquittal (čl. 13 st. 5, 14 st. 2), with the family's half, is the month's benefits once. -/
theorem nothing_paid_twice (b : Beneficiary) : (b.benefits - b.benefits / 2) + b.benefits / 2 = b.benefits := by omega

/-- The reading not taken: čl. 13 st. 4 stops the benefits whoever receives them. -/
def fullStop : Norm Beneficiary Payment :=
  { stopped with deontic := .duty fun _ p => p.toPerson = 0 ∧ p.toFamily = 0 }

/-- Control: then a beneficiary in custody on a war crimes charge with a spouse to maintain and 500 KM a month would be a genuine conflict. -/
theorem conflict_if_full_stop : GenuineConflict fullStop familyHalf := by
  refine ⟨⟨true, true, true, 50000⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · intro p ⟨⟨_, h1⟩, h2, _⟩
    exact absurd (h1.symm.trans h2) (by decide)
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false, true, 50000⟩) rfl (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := ⟨false, true, true, 50000⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2596
