import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2049: who sets the compensation of USK police officers for work at night, on weekends and on holidays: the minister (USK Zakon o policijskim službenicima čl. 99 st. 5, 2) vs the cantonal government (FBiH Zakon o plaćama i naknadama policijskih službenika čl. 34, 16 st. 1)

Formalized in MH-1484.

Zakon o policijskim službenicima Unsko-sanskog kantona (27/24 – prečišćeni tekst; "USK"):
* čl. 99 st. 2: 'Posebnim uvjetima smatraju se: rad po vanrednom rasporedu, rad u dvokratnoj smjeni, rad u smjenama, rad subotom,
  nedjeljom, blagdanima i ostalim slobodnim danima, rad noću i rad na pojedinim lokacijama.'
* čl. 99 st. 5: 'Za poslove iz stava (2) i (3) ovog člana policijski službenici imaju pravo na naknadu u novcu ili slobodnim satima. Na
  prijedlog direktora Uprave policije ministar će podzakonskim aktom utvrditi način isplate i iznos ovih naknada.'
* čl. 133 st. 1 tač. n) lists this among the minister's bylaws; čl. 95 and 132 tač. f) give the Government's bylaw the coefficients and
  the allowances of čl. 89–94 only. Čl. 90 fixes the overtime rates itself.

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (45/10; "FBiH"):
* čl. 16 st. 1: 'U slučaju prekovremenog rada, rada u neradne dane, noćnog rada i rada u dane državnih praznika, policijski službenik ima
  pravo na naknadu …'
* čl. 34: 'Dodaci na plaću i naknade utvrđene ovim zakonom odnose se i na policijske službenike u kantonalnim ministarstvima, čiju visinu i
  način ostvarivanja utvrđuje vlada kantona.'

Modelling choices.
* Situation: a kind of work for which an amount of compensation is laid down in general. Conduct: who lays it down.
* **'vlada kantona'** is the cantonal government as a body, not its minister: USK law itself gives some bylaws to 'Vlada Kantona' (čl. 95,
  132) and others to 'ministar' (čl. 99 st. 5, 133). Čl. 31 st. 1 (amounts by a 'kantonalni propis') does not name the body; čl. 34 does.
* 'visinu … utvrđuje' is read as the amount itself. If a framework set by the government, or its consent, is enough, the minister can set
  the amount within it and both are honoured (`no_collision_if_framework`), the reading BIH-1541 also leaves out.
* A minister who only copies an amount the government has fixed sets nothing, so this is `byGovernment`.
* Two legal orders, neither text yields to the other (`unsettled_of_order_ne`), so neither the later date of the federal law nor the narrower
  scope of the cantonal one settles the pair. No USK pay law displaces čl. 99 st. 5.
-/

namespace BihLaw.Findings.Bih2049

open BihLaw

/-- The work compensated. -/
inductive Work where
  | night
  /-- Saturday, Sunday or another free day that is not a holiday -/
  | nonWorkingDay
  | stateHoliday
  /-- 'blagdan' that is not a state holiday -/
  | otherHoliday
  | overtime
  /-- extraordinary schedule, split shift, shifts, certain places (USK čl. 99 st. 2) -/
  | otherSpecial
  deriving Repr, DecidableEq

/-- Who lays down the amount and manner of payment of the compensation of USK police officers. -/
inductive Setting where
  | byMinister
  | byGovernment
  /-- the government sets a framework or consents, the minister the amount -/
  | ministerWithinGovernmentFramework
  deriving Repr, DecidableEq

/-- USK čl. 99 st. 5 with st. 2 (quoted above). Conditions encoded: work in special conditions; overtime is not among them (čl. 90). -/
def ministerSets : Norm Work Setting :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law,
                act := "Zakon o policijskim službenicima Unsko-sanskog kantona",
                gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst", article := "čl. 99 st. 5" }
    enacted := 20060913
    scope := fun w => w ≠ .overtime
    deontic := .duty fun _ x => x = .byMinister ∨ x = .ministerWithinGovernmentFramework }

/-- FBiH čl. 34 with čl. 16 st. 1 (quoted above). Conditions encoded: a compensation the federal law establishes: overtime, non-working
days, night, state holidays; for officers of a cantonal ministry (the situation type). -/
def governmentSets : Norm Work Setting :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 45/10", article := "čl. 34" }
    enacted := 20100730
    scope := fun w => w = .overtime ∨ w = .nonWorkingDay ∨ w = .night ∨ w = .stateHoliday
    deontic := .duty fun _ x => x = .byGovernment }

theorem unsettled : ¬ Settled ministerSets governmentSets ∧ ¬ Settled governmentSets ministerSets :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The two collide exactly for night work, non-working days and state holidays. -/
theorem collide_iff (w : Work) :
    Collide ministerSets governmentSets w ↔ w = .night ∨ w = .nonWorkingDay ∨ w = .stateHoliday := by
  constructor
  · intro ⟨hm, hg, _⟩
    have h1 : w ≠ .overtime := hm.1
    have h2 : w = .overtime ∨ w = .nonWorkingDay ∨ w = .night ∨ w = .stateHoliday := hg.1
    rcases h2 with h | h | h | h
    · exact absurd h h1
    · exact Or.inr (Or.inl h)
    · exact Or.inl h
    · exact Or.inr (Or.inr h)
  · intro h
    refine ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩
    · show w ≠ .overtime
      rcases h with h | h | h <;> subst h <;> decide
    · show w = .overtime ∨ w = .nonWorkingDay ∨ w = .night ∨ w = .stateHoliday
      rcases h with h | h | h <;> subst h <;> decide
    · intro x ⟨hm, hg⟩
      have hg' : x = .byGovernment := hg
      subst hg'
      rcases hm with h | h <;> cases h

/-- Witness: the compensation for night work. Set by the minister's bylaw it breaks FBiH čl. 34, set by the government it breaks USK čl. 99
st. 5. -/
theorem conflict : GenuineConflict ministerSets governmentSets :=
  ⟨.night, (collide_iff .night).2 (Or.inl rfl), unsettled⟩

/-- FBiH čl. 34 read as letting the government set a framework or consent, and the minister the amount. -/
def governmentSetsFramework : Norm Work Setting :=
  { governmentSets with deontic := .duty fun _ x => x = .byGovernment ∨ x = .ministerWithinGovernmentFramework }

/-- Control: on that reading both are honoured. -/
theorem no_collision_if_framework (w : Work) : ¬ Collide ministerSets governmentSetsFramework w := by
  intro ⟨_, _, h⟩
  exact h .ministerWithinGovernmentFramework ⟨Or.inr rfl, Or.inr rfl⟩

end BihLaw.Findings.Bih2049
