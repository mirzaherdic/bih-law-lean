import BihLaw.Definitions

/-!
# BIH-2155, cross-check (MH-1944)

Second formalization, written from the text of the law without the first module.

**The set.** Every place where the law says what a 'dijete' is: čl. 2 st. 1 and st. 2. Čl. 12 defines 'djeca u sukobu
sa zakonom' and 'maloljetnik', not 'dijete'; čl. 2 st. 3 uses the word and does not define it.

**The reading.** St. 1 holds 'u skladu sa ovim zakonom', for the whole law. St. 2's 'u daljnjem tekstu: dijete' fixes the
word for the rest of the law. Neither says it gives way (`Reading.bothFix`). The law's later use bears out neither alone:

* only st. 2: čl. 2 st. 3 ('Maloljetnik je dijete koje je … navršilo 16 godina') would have no case (`narrow_empties_st3`);
* only st. 1: every juvenile is a child, so 'dijete ili maloljetnik' (čl. 187, 188) names the same persons twice
  (`wide_absorbs_juvenile`), and čl. 73 st. 1 ('ispituje dijete', of a person under 14) uses the word for the narrow class.

`Reading.abbreviation`, st. 2 as a short form for its own subject only, leaves one meaning (`abbreviation_satisfied`).
-/

namespace BihLaw.Findings.Bih2155CrossCheck

open BihLaw.Definitions

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20",
    article := article }

inductive Term where
  | dijete
  deriving DecidableEq

/-- A person, with ages in completed years, now and when the offence was committed. -/
structure Person where
  age : Nat
  ageAtOffence : Nat

/-- Čl. 2 st. 1. -/
def st1 : Definition Term Person :=
  { term := .dijete, source := source "čl. 2 st. 1", scope := "u skladu sa ovim zakonom"
    quote := "Dijete je u skladu sa ovim zakonom svaka osoba koja nije navršila 18 godina života."
    meaning := fun _ p => decide (p.age < 18) }

/-- Čl. 2 st. 2. Its own first word 'djetetu' is read by st. 1: a person under 18. -/
def st2 : Definition Term Person :=
  { term := .dijete, source := source "čl. 2 st. 2", scope := "u daljnjem tekstu"
    quote := "Prema djetetu koje u vrijeme izvršenja krivičnog djela nije navršilo 14 godina (u daljnjem tekstu: dijete)"
    meaning := fun _ p => decide (p.age < 18) && decide (p.ageAtOffence < 14) }

/-- What st. 2's 'u daljnjem tekstu: dijete' does. -/
inductive TextReading where
  /-- it fixes the term for the rest of the law, beside st. 1 (the claim's reading) -/
  | bothFix
  /-- it is a short form for the matter of st. 2 only -/
  | abbreviation

def readingNote : Reading :=
  { words := "u daljnjem tekstu: dijete"
    source := source "čl. 2 st. 2"
    taken := "fixes the term 'dijete' for the rest of the law, of equal rank with st. 1"
    why := "The words say so, and čl. 73, 187 and 188 use the narrow sense; as a short form for st. 2 only, st. 1 alone would define the term, as čl. 2 st. 3 uses it." }

def definitions : TextReading → DefinitionSet Term Person
  | .bothFix =>
    { defs := [st1, st2], defined := fun t => by cases t; exact ⟨st1, by simp, rfl⟩, readings := [readingNote] }
  | .abbreviation =>
    { defs := [st1], defined := fun t => by cases t; exact ⟨st1, by simp, rfl⟩, readings := [readingNote] }

/-- A person of 15 who committed the offence at 15. -/
def witness : Person := ⟨15, 15⟩

theorem defect : DefinitionUnsatisfiable (definitions .bothFix) := by
  apply unsatisfiable_of
  intro m h
  have h1 := congrFun (h st1 (by simp [definitions])) witness
  have h2 := congrFun (h st2 (by simp [definitions])) witness
  simp [st1, witness] at h1
  simp [st2, witness] at h2
  rw [h1] at h2
  cases h2

/-- The same if st. 2's 'djetetu' is the defined term itself and not 'a person under 18'. -/
theorem no_meaning_if_recursive (m : Term → Person → Bool)
    (h1 : ∀ p, m .dijete p = decide (p.age < 18))
    (h2 : ∀ p, m .dijete p = (m .dijete p && decide (p.ageAtOffence < 14))) : False := by
  have a := h1 witness
  have b := h2 witness
  simp [witness] at a
  simp [witness, a] at b

/-! ## Controls -/

theorem abbreviation_satisfied : ¬ DefinitionUnsatisfiable (definitions .abbreviation) :=
  not_unsatisfiable_of_satisfied (m := fun _ p => decide (p.age < 18)) (by
    intro d hd
    simp [definitions] at hd
    subst hd
    rfl)

/-- Čl. 2 st. 3 on a meaning of 'dijete': "dijete koje je u vrijeme izvršenja krivičnog djela navršilo 16 godina a nije
navršilo 18 godina života". -/
def JuvenileBy (child : Person → Bool) (p : Person) : Prop :=
  child p = true ∧ 16 ≤ p.ageAtOffence ∧ p.ageAtOffence < 18

/-- With st. 2 alone no one would be a juvenile. -/
theorem narrow_empties_st3 (p : Person) : ¬ JuvenileBy (st2.meaning fun _ _ => false) p := by
  intro ⟨h, h16, _⟩
  simp [st2] at h
  omega

/-- With st. 1 alone every juvenile is a child. -/
theorem wide_absorbs_juvenile (p : Person) (h : JuvenileBy (st1.meaning fun _ _ => false) p) :
    st1.meaning (fun _ _ => false) p = true := h.1

end BihLaw.Findings.Bih2155CrossCheck
