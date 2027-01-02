import BihLaw.Defeasible

/-!
# BIH-2589: a war-disabled veteran's choice of the care allowance

Examined in MH-3067; rejected.

* FBiH Zakon o pravima branilaca i članova njihovih porodica (33/04 …) čl. 33 st. 2: 'Ratni vojni invalid i mirnodopski vojni invalid iz člana 3. ovog Zakona
  koji, prema ovom Zakonu, imaju pravo na dodatak za njegu i pomoć od drugog lica i ispunjavaju uvjete za ostvarivanje prava na ovaj dodatak ili drugo lično
  pravo po istom ili drugom osnovu po drugim propisima, mogu po sopstvenom izboru koristiti pravo na taj dodatak samo prema ovom Zakonu ili prema drugom
  propisu.'
* FBiH Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom (13/25, 36/26) čl. 19 st. 2: 'Pravo iz stava (1) ovog člana ne mogu
  ostvariti lica sa invaliditetom koja dodatak za njegu i pomoć od drugog lica ostvaruju ili mogu ostvariti prema propisima o pravima boraca i članova
  njihovih porodica i zaštiti civilnih žrtava rata po kantonalnim ili drugim propisima.'

**The reading.** The choice is given to whoever meets the conditions of the other law too. Not having the allowance open under the veterans' rules is one of the
conditions of 13/25, so a veteran who has it never meets them, and the choice does not reach this allowance (`not_genuine`). Grounds:
* čl. 19, st. 2 included, has the heading 'Uslovi za ostvarivanjem prava na dodatak za njegu i pomoć od drugog lica';
* čl. 31 st. 4 c) asks for proof, before the request is decided, 'da traženo pravo ne ostvaruje, odnosno ne može ostvariti po propisima o pravima boraca':
  it is examined like citizenship and residence;
* čl. 33 st. 2 chooses between rights a person qualifies for and leaves the conditions of the 'drugi propis' to that law.
This is an inference, no clause. Čl. 33 st. 2 keeps its meaning for every other law that has no such condition; the exclusion itself came into the earlier
rules on persons with disabilities with 14/09 (čl. 18c st. 3, 18e st. 3 of 36/99).

**The other reading** (control, `conflict_if_exclusion_is_no_condition`): 'uvjeti' are only those on health, citizenship and residence, and čl. 19 st. 2 is a
ban beside them. Then the choice is special and earlier, the ban general and later, and the conflict would be genuine.
-/

namespace BihLaw.Findings.Bih2589

/-- A person with disability. -/
structure Person where
  /-- a war-disabled or peacetime-disabled veteran of čl. 3 of the veterans' law -/
  disabledVeteran : Bool
  /-- has, or can have, the care allowance under the rules on veterans and their families -/
  allowanceAsVeteranOrFamily : Bool
  /-- has, or can have, the care allowance under the rules on civilian victims of war -/
  allowanceAsCivilianVictim : Bool
  /-- meets 13/25 čl. 7 (damage of 90 or 100 %, citizenship, residence) and a group of čl. 19 st. 1 -/
  healthAndResidence : Bool

/-- Under which law the care allowance is used. -/
inductive Use where
  | veteransLaw
  | disabilityLaw
  deriving DecidableEq

def srcVeterans (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o pravima branilaca i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := article }

def srcDisability (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 13/25, 36/26", article := article }

/-- The case of 13/25 čl. 19 st. 2. -/
def Excluded (p : Person) : Prop := p.allowanceAsVeteranOrFamily = true ∨ p.allowanceAsCivilianVictim = true

/-- The reading taken: the conditions of 13/25 include that the person is not excluded by čl. 19 st. 2. -/
def AllConditions (p : Person) : Prop := p.healthAndResidence = true ∧ ¬ Excluded p

/-- The reading not taken: only those of čl. 7 and 19 st. 1. -/
def WithoutExclusion (p : Person) : Prop := p.healthAndResidence = true

/-- Veterans' law čl. 33 st. 2 (quoted above), with 13/25 as the 'drugi propis' and a given meaning of its 'uvjeti'. Conditions: a disabled veteran with a
right to the allowance under the veterans' law who meets the conditions of 13/25. Allowed: either law, one at a time. -/
def choice (meetsOther : Person → Prop) : Norm Person Use :=
  { source := srcVeterans "čl. 33 st. 2"
    enacted := 20040620
    scope := fun p => p.disabledVeteran = true ∧ p.allowanceAsVeteranOrFamily = true ∧ meetsOther p
    deontic := .permission fun _ _ => True }

/-- 13/25 čl. 19 st. 2 (quoted above). The words on veterans are those of 13/25; 36/26 added only 'po kantonalnim ili drugim propisima'. Compliant: the
allowance is not used under 13/25. -/
def excluded : Norm Person Use :=
  { source := srcDisability "čl. 19 st. 2"
    enacted := 20250301
    scope := Excluded
    deontic := .duty fun _ u => u ≠ .disabilityLaw }

/-- A veteran with the allowance never meets the conditions of 13/25, so nothing collides. -/
theorem not_genuine : ¬ GenuineConflict (choice AllConditions) excluded :=
  fun ⟨_, ⟨h1, h2, _⟩, _⟩ => h1.1.2.2.2 h2.1

/-- Control: if the exclusion were no condition, a veteran of group I with 100 % damage who needs constant care would be a genuine conflict. -/
theorem conflict_if_exclusion_is_no_condition : GenuineConflict (choice WithoutExclusion) excluded := by
  refine ⟨⟨true, true, false, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), .disabilityLaw, trivial, fun h => h rfl⟩, ?_⟩
  exact unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => Or.inl h.2.1, ⟨false, false, true, true⟩, Or.inr rfl, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩

end BihLaw.Findings.Bih2589
