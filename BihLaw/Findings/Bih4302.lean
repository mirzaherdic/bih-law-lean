import BihLaw.Defeasible

/-!
# BIH-4302: the supplement for a war honour and the monthly allowance of demobilised veterans in Unsko-sanski kanton

Formalized in MH-3739.

FBiH Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica (ZPD; 70/05 to 6/26; paragraphs by position):
* čl. 11 st. 2: 'Mjesečni novčani dodatak iz čl. 5. i 6. ovog Zakona ne utječe na korištenje prava na novčanu naknadu za vrijeme nezaposlenosti, … kao ni na ostala prava koja lica iz
  člana 2. ovog Zakona ostvaruju po drugim propisima.'

Unsko-sanski kanton, Zakon o dopunskim pravima branilaca i članova njihovih porodica (VB; 31/20 to 13/26):
* čl. 40 st. 2: the allowance for a demobilised veteran under 57, at least 12 months in the forces, registered as unemployed, living in the canton, 'ako ostvaruje mjesečne prihode u iznosu
  manjem od 50% minimalne penzije isplaćene u Federaciji … za mjesec decembar prethodne godine, s tim da se u prihode ne uračunava naknada za tuđu njegu i pomoć'.
* čl. 40 st. 10 b): the right ends with a monthly benefit under federal rules 'ukoliko po navedenom … ostvaruje mjesečne prihode u iznosu većem od 50 %' of that pension.

The entry (st. 2) is formalized: it counts every income but the care allowance, so nothing turns on whether a 'dodatak' is a 'naknada' in st. 10.

**Readings taken.**
* 'Ne utječe': the other right is granted or refused as it would be without the supplement, as in BIH-4406 and BIH-4296. If the supplement were only no bar as such, which an income test may count,
  nothing collides (`no_collision_if_only_no_bar`). No words decide.
* The federal law on demobilised veterans (54/19) čl. 20 has the cantons lay down 'uslove, način i postupak' of this allowance for those its čl. 19 leaves out, here whoever is under 57. It is later than
  ZPD and does not name the supplement. If it let the canton count the supplement whatever ZPD says, the pair would be settled for the canton (`settled_if_conditions_are_cantonal`). BIH-2819
  was settled for the later federal law; that is a pair within one legal order, and its result is not taken over here.

**Amount.** The lowest pension is not in the corpus; the collision is proved for every limit (`collides_whatever_the_limit`).
-/

namespace BihLaw.Findings.Bih4302

open BihLaw

/-- A demobilised veteran who claims the allowance. Amounts per month, in fening. -/
structure Case where
  /-- a holder of a war honour (ZPD čl. 2) who receives the supplement -/
  holder : Bool
  /-- every condition of VB čl. 40 st. 2 but the income: demobilised veteran, under 57, 12 months, registered as unemployed, residence; and no bar of čl. 45 or 47 -/
  otherConditions : Bool
  supplement : Nat
  /-- all other income but the care allowance -/
  otherIncome : Nat
  /-- half of the lowest pension -/
  limit : Nat
  deriving Repr

inductive Decision where
  | grant
  | refuse
  deriving DecidableEq, Repr

inductive Effect where
  /-- the other right is as it would be without the supplement -/
  | none
  /-- the supplement is no bar as such; an income test may count it -/
  | noBar
  deriving DecidableEq, Repr

def fedSrc : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica"
    gazette := "Službene novine Federacije BiH 70/05, 61/06, 9/10, 90/17, 29/22, 60/24, 6/26", article := "čl. 11 st. 2" }

def cantonSrc : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law
    act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica"
    gazette := "Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23, 15/25, 13/26", article := "čl. 40 st. 2" }

/-- The decision an income calls for. -/
def byIncome (limit income : Nat) : Decision := if income < limit then .grant else .refuse

/-- ZPD čl. 11 st. 2 (quoted above), for this allowance. Conditions encoded: a holder with the supplement who meets the other conditions. Compliant: the decision is the one without it. -/
def noEffect (e : Effect) : Norm Case Decision :=
  { source := fedSrc
    scope := fun s => s.holder = true ∧ s.otherConditions = true
    deontic := .duty fun s d =>
      match e with
      | .none => d = byIncome s.limit s.otherIncome
      | .noBar => d = byIncome s.limit s.otherIncome ∨ d = byIncome s.limit (s.otherIncome + s.supplement) }

/-- VB čl. 40 st. 2 (quoted above). Condition encoded: the other conditions. Compliant: the allowance is granted if the whole income, the supplement included, is under the limit, and refused otherwise. -/
def incomeTest : Norm Case Decision :=
  { source := cantonSrc
    scope := fun s => s.otherConditions = true
    deontic := .duty fun s d => d = byIncome s.limit (s.otherIncome + s.supplement) }

/-- The two collide exactly for a holder whom the supplement takes from under the limit to it or over it. -/
theorem collide_iff (s : Case) :
    Collide (noEffect .none) incomeTest s ↔
      s.holder = true ∧ s.otherConditions = true ∧ s.otherIncome < s.limit ∧ s.limit ≤ s.otherIncome + s.supplement := by
  constructor
  · intro ⟨ha, _, hc⟩
    refine ⟨ha.1.1, ha.1.2, ?_⟩
    have hne : byIncome s.limit s.otherIncome ≠ byIncome s.limit (s.otherIncome + s.supplement) := fun h => hc _ ⟨rfl, h⟩
    unfold byIncome at hne
    by_cases h₁ : s.otherIncome < s.limit
    · by_cases h₂ : s.otherIncome + s.supplement < s.limit
      · simp [h₁, h₂] at hne
      · exact ⟨h₁, Nat.le_of_not_lt h₂⟩
    · have h₂ : ¬ s.otherIncome + s.supplement < s.limit := by omega
      simp [h₁, h₂] at hne
  · intro ⟨h₁, h₂, h₃, h₄⟩
    refine ⟨Norm.applies_of_no_exceptions rfl ⟨h₁, h₂⟩, Norm.applies_of_no_exceptions rfl h₂, ?_⟩
    intro d ⟨a, b⟩
    have a' : d = byIncome s.limit s.otherIncome := a
    have b' : d = byIncome s.limit (s.otherIncome + s.supplement) := b
    have h₅ : ¬ s.otherIncome + s.supplement < s.limit := by omega
    rw [a'] at b'
    simp [byIncome, h₃, h₅] at b'

/-- An unemployed holder of 50 with 365 KM of supplement (50 % of 730 KM, ZPD čl. 5) and another income just under the limit. -/
def veteran (limit : Nat) : Case :=
  { holder := true, otherConditions := true, supplement := 36500, otherIncome := limit - 1, limit := limit }

theorem collides_whatever_the_limit (l : Nat) (hl : 0 < l) : Collide (noEffect .none) incomeTest (veteran l) :=
  (collide_iff _).2 ⟨rfl, rfl, by show l - 1 < l; omega, by show l ≤ l - 1 + 36500; omega⟩

/-- The witness in words, with a limit of 300 KM (a figure for the example): without the supplement the income is under the limit and the allowance is due; with it the income is over the limit
and the cantonal law refuses the allowance. -/
theorem conflict : GenuineConflict (noEffect .none) incomeTest :=
  ⟨veteran 30000, collides_whatever_the_limit 30000 (by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- The reading not taken: the supplement is only no bar as such. -/
theorem no_collision_if_only_no_bar (s : Case) : ¬ Collide (noEffect .noBar) incomeTest s :=
  fun h => h.2.2 _ ⟨Or.inr rfl, rfl⟩

/-- The reading not taken: ZPD gives way to the conditions the canton lays down under 54/19 čl. 20. -/
theorem settled_if_conditions_are_cantonal :
    Settled incomeTest { noEffect .none with yields := fun src => src = cantonSrc } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih4302
