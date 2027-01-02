import BihLaw.Defeasible

/-!
# BIH-4465: benefits of a beneficiary in custody on a charge of a war crime, Županija Zapadnohercegovačka

Examined in MH-3789; rejected, as its federal twin BIH-2596. Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom of the
canton:

* čl. 165 st. 1: 'Prava ostvarena u skladu sa ovim zakonom gube korisnici i članovi njihove obitelji koji su osuđeni pravomoćnom sudskom odlukom zbog ratnih
  zločina ili ugrožavanja ustavnog poretka i sigurnosti Županije.' St. 2: 'O osobama protiv kojih je pokrenut kazneni postupk zbog djela iz stavka 1. ovog
  članka ne isplaćuju se novčana primanja za vrijeme do okončanja tog postupka.'
* čl. 164 st. 2: 'Ako se korisnik mjesečnih novčanih primanja nalazi u pritvoru, članovima obitelji koje korisnik izdržava se isplaćuje polovina tih primanja.
  Zadržana polovina primanja isplatit će se korisniku', if the proceedings end without a conviction.

**The reading.** Two recipients: čl. 165 st. 2 stops payment to the persons under proceedings, čl. 164 st. 2 orders payment to the family. Paying the family
half and the person nothing honours both (`not_genuine`). Grounds:
* 'O osobama … ne isplaćuju se' is a faulty sentence: 'isplaćivati' takes the recipient in the dative ('osobama'), and 'about persons' gives no sense. The
  federal law has the same rule with the recipient in the dative ('Osobi … ne isplaćuju se', 60/23 čl. 13 st. 4);
* st. 1 takes the rights from family members only when they themselves are convicted. So the article follows the person's own charge, and a spouse who is not
  charged is not one of the 'osobe protiv kojih je pokrenut kazneni postupak';
* čl. 164 st. 2 covers custody without a word on the charge, and only it says what is returned: 'zadržana polovina', the half the person did not get;
* the FBiH law on veterans' rights (33/04) čl. 37 st. 2 pays half to the family in custody precisely where the charge is for the crimes that exclude the
  right.
This is an inference, no clause. That the family of an accused at liberty gets nothing is a difference, no contradiction.

**The other reading** (control, `conflict_if_full_stop`): čl. 165 st. 2 stops the benefits whoever receives them. Then the conditions cross within one act and
the conflict would be genuine.
-/

namespace BihLaw.Findings.Bih4465

/-- A beneficiary of monthly cash benefits under the law, not finally convicted. -/
structure Beneficiary where
  /-- criminal proceedings for a crime of čl. 165 st. 1 are pending against them -/
  chargedWithListedCrime : Bool
  /-- in custody ('u pritvoru'), on whatever charge -/
  inCustody : Bool
  /-- maintains members of the family, none of them under such proceedings -/
  maintainsFamily : Bool
  /-- the month's benefits, in fening -/
  benefits : Nat

/-- What the centre pays for the month, in fening. -/
structure Payment where
  toPerson : Nat
  toFamily : Nat

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26", article := article }

/-- Čl. 165 st. 2 (quoted above). Condition: pending proceedings for a listed crime. Compliant: nothing is paid to the person. -/
def stopped : Norm Beneficiary Payment :=
  { source := cantonal "čl. 165 st. 2"
    scope := fun b => b.chargedWithListedCrime = true
    deontic := .duty fun _ p => p.toPerson = 0 }

/-- Čl. 164 st. 2 (quoted above). Conditions: custody and a family the beneficiary maintains. Compliant: half is paid to the family, and the other half is
withheld. -/
def familyHalf : Norm Beneficiary Payment :=
  { source := cantonal "čl. 164 st. 2"
    scope := fun b => b.inCustody = true ∧ b.maintainsFamily = true
    deontic := .duty fun b p => p.toFamily = b.benefits / 2 ∧ p.toPerson = 0 }

/-- One payment honours both articles for every beneficiary: half to the family, nothing to the person. So nothing collides. -/
theorem not_genuine : ¬ GenuineConflict stopped familyHalf :=
  fun ⟨b, ⟨_, _, h⟩, _⟩ => h ⟨0, b.benefits / 2⟩ ⟨rfl, rfl, rfl⟩

/-- The reading not taken: čl. 165 st. 2 stops the benefits whoever receives them. -/
def fullStop : Norm Beneficiary Payment :=
  { stopped with deontic := .duty fun _ p => p.toPerson = 0 ∧ p.toFamily = 0 }

/-- Control: then a beneficiary in custody on a war crimes charge with a spouse to maintain and 300 KM a month would be a genuine conflict. -/
theorem conflict_if_full_stop : GenuineConflict fullStop familyHalf := by
  refine ⟨⟨true, true, true, 30000⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩, ?_⟩
  · intro p ⟨⟨_, h1⟩, h2, _⟩
    exact absurd (h1.symm.trans h2) (by decide)
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨true, false, true, 30000⟩) rfl (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := ⟨false, true, true, 30000⟩) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4465
