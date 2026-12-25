import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2981 (rejected): pension of a holder of a war honour at 35 years of service, or at 55 with 15 (honours law čl. 13 st. 1) vs the general conditions (pension law čl. 40)

Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica (Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26) and
Zakon o penzijskom i invalidskom osiguranju (Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26), both consolidated in corpus/. Formalized in MH-1682.

Modelling choices.
* Situation: a person who claims an old-age pension, by age, years of insurance, years of pensionable service and the honour.
* Conduct: the pension is granted or not.
* Pension law čl. 40 read with čl. 4 st. 2 ('Prava … ostvaruju se i koriste pod uslovima propisanim ovim zakonom'): who does not meet the conditions gets no pension.
  Čl. 41, 42 and 142 to 144 lower the age for some groups; they are left out of the general rule's conditions, which only makes the rule stricter and the collision easier.
* Čl. 129 st. 1 tač. a of the same law has the budget pay for 'prava ostvarenih na osnovu posebnih propisa o povoljnijem penzionisanju': the law reckons with rights gained under
  special laws on more favourable terms. Read as an exception to čl. 40. This is an inference from čl. 129, not an express clause.
* Control: without that exception the two rules collide (`collide_without_exception`).
-/

namespace BihLaw.Findings.Bih2981

/-- Conduct: what the institute does with the claim. -/
inductive Decision where
  | grant
  | refuse
  deriving DecidableEq, Repr

/-- A person who claims an old-age pension. -/
structure Claimant where
  age : Nat
  /-- 'staž osiguranja', full years. -/
  insurance : Nat
  /-- 'penzijski staž', full years. -/
  service : Nat
  /-- Holder of an honour under čl. 2 st. 1 of the honours law. -/
  honour : Bool
  deriving DecidableEq, Repr

/-- Čl. 13 st. 1: 'sa navršenih 35 godina penzijskog staža, bez obzira na godine života, odnosno … kada navrši 55 godina života i najmanje 15 godina penzijskog staža'. -/
def HonourTerms (s : Claimant) : Prop :=
  s.honour = true ∧ (35 ≤ s.service ∨ (55 ≤ s.age ∧ 15 ≤ s.service))

/-- Čl. 40: 'kada navrši 65 godina života i najmanje 15 godina staža osiguranja, odnosno najmanje 20 godina penzijskog staža ili kada navrši 40 godina staža osiguranja'. -/
def GeneralTerms (s : Claimant) : Prop :=
  (65 ≤ s.age ∧ (15 ≤ s.insurance ∨ 20 ≤ s.service)) ∨ 40 ≤ s.insurance

def pioSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article }

/-- Honours law čl. 13 st. 1: the holder 'stiče pravo na starosnu penziju'. -/
def honours13 : Norm Claimant Decision :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica",
        gazette := "Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26", article := "čl. 13 st. 1" }
    scope := HonourTerms
    deontic := .permission fun _ d => d = .grant }

/-- Pension law čl. 129 st. 1 tač. a: 'prava ostvarenih na osnovu posebnih propisa o povoljnijem penzionisanju'. -/
def specialLaws : Exception Claimant :=
  { source := pioSource "čl. 129 st. 1 tač. a", holds := HonourTerms }

/-- Pension law čl. 40 with čl. 4 st. 2: no pension before the conditions are met. -/
def general40 : Norm Claimant Decision :=
  { source := pioSource "čl. 40, čl. 4 st. 2"
    scope := fun s => ¬ GeneralTerms s
    exceptions := [specialLaws]
    deontic := .duty fun _ d => d = .refuse }

/-- Wherever the honours law gives the pension, the general conditions of the pension law give way: no genuine conflict in any situation. -/
theorem not_genuine : ¬ GenuineConflict honours13 general40 := by
  intro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inr ⟨specialLaws, List.mem_singleton.2 rfl, hg.1.1.1⟩) hg

/-- A holder of 57 with 20 years of service and insurance. -/
def holder : Claimant := { age := 57, insurance := 20, service := 20, honour := true }

/-- Control: without čl. 129 the two rules collide for this holder. -/
theorem collide_without_exception : Collide honours13 { general40 with exceptions := [] } holder :=
  ⟨⟨⟨rfl, Or.inr ⟨by decide, by decide⟩⟩, fun _ hm => nomatch hm⟩,
    ⟨fun h => h.elim (fun h => absurd h.1 (by decide)) (fun h => absurd h (by decide)), fun _ hm => nomatch hm⟩,
    .grant, rfl, fun h => Decision.noConfusion h⟩

end BihLaw.Findings.Bih2981
