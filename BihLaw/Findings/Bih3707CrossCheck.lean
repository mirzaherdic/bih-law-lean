import BihLaw.Definitions

/-!
# BIH-3707, cross-check (MH-2540)

Brčko Porodični zakon čl. 5 st. 1 defines 'vanbračna zajednica' through itself: its partners may not be in a
'vanbračna zajednica' with others. Written from the articles and the claim only, before the first formalization
was opened.

The act has no other definition of the term: čl. 86 st. 3 and čl. 87 st. 4 ask for five years of it for adoption, and
čl. 209 st. 1 and čl. 240 st. 1 send back to čl. 5. The thing judged is one of the two unions of a person who lives
with two partners; none of the three has a further union.
-/

namespace BihLaw.Findings.Bih3707CrossCheck

open BihLaw.Definitions

def art5 : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Porodični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 23/07", article := "čl. 5 st. 1" }

/-- The facts of one union. -/
structure Facts where
  /-- 'zajednica života žene i muškarca' -/
  lifeTogether : Bool
  /-- One of the two is married. -/
  married : Bool
  /-- 'traje najmanje tri godine': for how many days it has been three years old; `none` if it is younger. -/
  threeYears : Option Nat
  /-- 'u njoj rođeno zajedničko dijete': for how many days there has been one; `none` if there is none. -/
  child : Option Nat
  deriving DecidableEq

/-- For how many days the condition on duration or a child has been met. -/
def Facts.metFor (u : Facts) : Nat := max (u.threeYears.getD 0) (u.child.getD 0)

/-- Every condition of čl. 5 st. 1 but the one on a 'vanbračna zajednica' with others. -/
def Facts.meets (u : Facts) : Bool :=
  u.lifeTogether && !u.married && (u.threeYears.isSome || u.child.isSome)

/-- One of the two unions that share a partner: the one judged and the other one. -/
structure Thing where
  judged : Facts
  other : Facts
  /-- Which of the two is judged. The facts may be the same for both, the unions are not. -/
  first : Bool
  deriving DecidableEq

/-- The other union of the shared partner. -/
def Thing.swap (x : Thing) : Thing := ⟨x.other, x.judged, !x.first⟩

inductive Term where
  | vanbracnaZajednica
  deriving DecidableEq

/-- What 'vanbračnoj zajednici s drugim licima' means inside čl. 5 st. 1. -/
inductive Use where
  /-- The term as čl. 5 defines it ('u smislu ovog zakona'). The finding rests on this one. -/
  | defined
  /-- The same, with a rule the act does not write: a union that met the conditions later does not count against
  one that met them earlier. -/
  | earlierFirst
  /-- Life together with another person, whatever its length. -/
  | everyday
  deriving DecidableEq

/-- The partner is in a 'vanbračna zajednica' with another person, on each reading. -/
def withOthers : Use → (Term → Thing → Bool) → Thing → Bool
  | .defined, m, x => m .vanbracnaZajednica x.swap
  | .earlierFirst, m, x => m .vanbracnaZajednica x.swap && decide (x.judged.metFor ≤ x.other.metFor)
  | .everyday, _, x => x.other.lifeTogether

/-- Čl. 5 st. 1. -/
def definition (u : Use) : Definition Term Thing :=
  { term := .vanbracnaZajednica, source := art5, scope := "u smislu ovog zakona",
    quote := "Vanbračna zajednica, u smislu ovog zakona, je zajednica života žene i muškarca koji nisu u braku ili vanbračnoj zajednici s drugim licima i koja traje najmanje tri godine ako nemaju djecu ili kraće ako je u njoj rođeno zajedničko dijete.",
    meaning := fun m x => x.judged.meets && !withOthers u m x }

def set (u : Use) : DefinitionSet Term Thing :=
  { defs := [definition u],
    defined := fun t => ⟨definition u, by simp, by cases t; rfl⟩,
    readings := [{ words := "vanbračnoj zajednici s drugim licima", source := art5,
                   taken := "the term as čl. 5 st. 1 itself defines it",
                   why := "the definition holds 'u smislu ovog zakona', so for čl. 5 too; read as any life together with another person, neither union would be one and the meaning is fixed" }] }

theorem satisfied_iff_eq (u : Use) (m : Term → Thing → Bool) :
    (set u).Satisfied m ↔ ∀ x, m .vanbracnaZajednica x = (x.judged.meets && !withOthers u m x) := by
  constructor
  · intro h x
    exact congrFun (h (definition u) (by simp [set])) x
  · intro h d hd
    simp [set] at hd
    subst hd
    funext x
    exact h x

/-- The meaning that prefers one of the two unions: `p` says which. -/
def prefer (p : Bool) : Term → Thing → Bool :=
  fun _ x => x.judged.meets && (x.first == p || !x.other.meets)

theorem prefer_satisfies (p : Bool) : (set .defined).Satisfied (prefer p) := by
  rw [satisfied_iff_eq]
  intro x
  simp only [prefer, withOthers, Thing.swap]
  cases x.judged.meets <;> cases x.other.meets <;> cases x.first <;> cases p <;> rfl

/-- Unmarried people, no children, three years completed today. -/
def threeYearsToday : Facts := ⟨true, false, some 0, none⟩

/-- A woman has lived with two men for three years each, no one is married and there are no children. -/
def witness : Thing := ⟨threeYearsToday, threeYearsToday, true⟩

/-- 'The first is a vanbračna zajednica and the second is not' and the reverse both satisfy čl. 5 st. 1. -/
theorem defect : DefinitionIndeterminate (set .defined) :=
  indeterminate_of (prefer_satisfies true) (prefer_satisfies false) .vanbracnaZajednica witness (by decide)

/-- No least meaning: calling neither a vanbračna zajednica fails, since each then meets every condition. -/
theorem no_least : NoLeastMeaning (set .defined) := by
  apply noLeastMeaning_of (prefer_satisfies true) (prefer_satisfies false)
  intro m hm h₁ h₂
  have hx := (satisfied_iff_eq _ _).1 hm witness
  have a : m .vanbracnaZajednica witness = false := by
    cases h : m .vanbracnaZajednica witness with
    | false => rfl
    | true => exact absurd (h₂ _ _ h) (by decide)
  have b : m .vanbracnaZajednica witness.swap = false := by
    cases h : m .vanbracnaZajednica witness.swap with
    | false => rfl
    | true => exact absurd (h₁ _ _ h) (by decide)
  simp only [withOthers, a, b] at hx
  exact absurd hx (by decide)

/-- As `prefer`, but the union that met the conditions earlier comes first and `p` decides only a tie. -/
def preferEarlier (p : Bool) : Term → Thing → Bool :=
  fun _ x => x.judged.meets && (!x.other.meets || decide (x.other.metFor < x.judged.metFor) ||
    (decide (x.judged.metFor = x.other.metFor) && x.first == p))

theorem preferEarlier_satisfies (p : Bool) : (set .earlierFirst).Satisfied (preferEarlier p) := by
  rw [satisfied_iff_eq]
  intro x
  simp only [preferEarlier, withOthers, Thing.swap]
  rcases Nat.lt_trichotomy x.judged.metFor x.other.metFor with h | h | h
  · have h₁ : ¬ x.other.metFor < x.judged.metFor := by omega
    have h₂ : ¬ x.judged.metFor = x.other.metFor := by omega
    have h₃ : x.judged.metFor ≤ x.other.metFor := by omega
    cases x.judged.meets <;> cases x.other.meets <;> simp [h, h₁, h₂, h₃]
  · cases x.judged.meets <;> cases x.other.meets <;> cases x.first <;> cases p <;> simp [h]
  · have h₁ : ¬ x.judged.metFor = x.other.metFor := by omega
    have h₂ : ¬ x.judged.metFor ≤ x.other.metFor := by omega
    cases x.judged.meets <;> cases x.other.meets <;> simp [h, h₁, h₂]

/-- Preferring the earlier union, which the act does not say, would narrow the defect and not remove it: two unions
that met the conditions on the same day are still not told apart. -/
theorem defect_even_if_earlier_first : DefinitionIndeterminate (set .earlierFirst) :=
  indeterminate_of (preferEarlier_satisfies true) (preferEarlier_satisfies false) .vanbracnaZajednica witness
    (by decide)

/-- Control: on the everyday reading the meaning is fixed (and neither of the two unions is one). -/
theorem everyday_determined : (set .everyday).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  funext x
  rw [(satisfied_iff_eq _ _).1 h₁ x, (satisfied_iff_eq _ _).1 h₂ x]
  rfl

end BihLaw.Findings.Bih3707CrossCheck
