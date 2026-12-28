import BihLaw.Definitions

/-!
# BIH-3667, blind cross-check (MH-2727)

Independent second formalization, from the claim and the corpus text only. Čl. 2 of the Brčko law on children and juveniles in criminal proceedings says
what a 'dijete' is in st. 1 (anyone under 18) and in st. 2 keeps the same word, 'u daljnjem tekstu', for a person who had not turned 14 at the time of
the offence.

The law was searched for other definitions of the word: there are none. St. 3 defines another term ('maloljetnik') with the word 'dijete' and is no part
of the set; what it shows about the readings is a control below. The later articles use both senses: 'dijete ili mlađi maloljetnik' (čl. 186 st. 2) and
čl. 73 (title 'Primjena odredaba prema djeci', on persons under 14) the narrow one, st. 3 and čl. 6 ('stepenu razvijenosti djeteta', of a maloljetnik) the wide one.
-/

namespace BihLaw.Findings.Bih3667CrossCheck

open BihLaw.Definitions

/-- The Brčko law on the protection and treatment of children and juveniles in criminal proceedings, at the article given. -/
def zzpdm (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 44/11"
    article }

inductive Term where
  | dijete
  deriving DecidableEq

/-- A person the law speaks about: age now, and age when they committed an offence, if they did. -/
structure Person where
  age : Nat
  ageAtOffence : Option Nat

/-- How 'u daljnjem tekstu: dijete' in st. 2 is read. -/
inductive Abbreviation where
  /-- it fixes the word for the rest of the law, beside st. 1 -/
  | restOfLaw
  /-- it only names the persons of st. 2 where criminal liability is at issue, and defines nothing -/
  | liabilityOnly
  deriving DecidableEq

/-- St. 1: 'Dijete je, u skladu sa ovim zakonom, svako lice koje nije navršilo 18 godina života.' -/
def st1 : Definition Term Person where
  term := .dijete
  source := zzpdm "čl. 2 st. 1"
  scope := "u skladu sa ovim zakonom"
  quote := "Dijete je, u skladu sa ovim zakonom, svako lice koje nije navršilo 18 godina života."
  meaning := fun _ x => decide (x.age < 18)

/-- St. 2: 'Prema djetetu koje u vrijeme izvršenja krivičnog djela nije navršilo 14 godina (u daljnjem tekstu: dijete) ne mogu se izreći krivične
sankcije …'. The opening 'djetetu' is the person of st. 1 (under 18), written as that fact. -/
def st2 : Definition Term Person where
  term := .dijete
  source := zzpdm "čl. 2 st. 2"
  scope := "u daljnjem tekstu"
  quote := "djetetu koje u vrijeme izvršenja krivičnog djela nije navršilo 14 godina (u daljnjem tekstu: dijete)"
  meaning := fun _ x => decide (x.age < 18) && match x.ageAtOffence with
    | some a => decide (a < 14)
    | none => false

/-- The definitions of 'dijete' in the law, by the reading of st. 2. -/
def dijete : Abbreviation → DefinitionSet Term Person
  | .restOfLaw =>
    { defs := [st1, st2]
      defined := fun .dijete => ⟨st1, by simp, rfl⟩
      readings := [{ words := "u daljnjem tekstu: dijete", source := zzpdm "čl. 2 st. 2"
                     taken := "The words fix 'dijete' for the rest of the law, of equal rank with st. 1."
                     why := "This is what 'u daljnjem tekstu' says, and čl. 73 and 186 st. 2 use the word so. As an abbreviation for questions of liability only, st. 1 alone defines the term and nothing fails." }] }
  | .liabilityOnly =>
    { defs := [st1]
      defined := fun .dijete => ⟨st1, by simp, rfl⟩ }

/-- A person of 15 who committed an offence at 15. -/
def fifteen : Person := { age := 15, ageAtOffence := some 15 }

/-- On the stated reading no meaning of 'dijete' satisfies both paragraphs: the fifteen-year-old is one by st. 1 and not by st. 2. -/
theorem defect : DefinitionUnsatisfiable (dijete .restOfLaw) := by
  apply unsatisfiable_of
  intro m hm
  have h1 := congrFun (hm st1 (by simp [dijete])) fifteen
  have h2 := congrFun (hm st2 (by simp [dijete])) fifteen
  have e : m .dijete fifteen = true := h1.trans (by rfl)
  have e' : m .dijete fifteen = false := h2.trans (by rfl)
  rw [e] at e'
  cases e'

/-- The failure does not need an offender: a victim or witness of ten who committed nothing is a 'dijete' by st. 1 alone. -/
theorem differ_on_victim (m : Term → Person → Bool) : st1.meaning m ⟨10, none⟩ = true ∧ st2.meaning m ⟨10, none⟩ = false := by
  constructor <;> rfl

/-- Control: on the other reading st. 1 alone defines the term, and nothing fails. -/
theorem no_defect_if_liability_only : ¬ DefinitionUnsatisfiable (dijete .liabilityOnly) :=
  not_unsatisfiable_of_satisfied (m := fun _ x => decide (x.age < 18)) (by
    intro d hd
    simp only [dijete, List.mem_singleton] at hd
    subst hd
    rfl)

/-- St. 3: 'Maloljetnik je dijete koje je u vrijeme izvršenja krivičnog djela navršilo 14 godina, a nije navršilo 18 godina života', given what 'dijete' means. -/
def maloljetnik (child : Person → Bool) (x : Person) : Bool :=
  child x && match x.ageAtOffence with
    | some a => decide (14 ≤ a ∧ a < 18)
    | none => false

/-- Control: with 'dijete' in the sense of st. 2, st. 3 would name nobody. The law therefore cannot do with st. 2 alone. -/
theorem no_maloljetnik_on_st2 (m : Term → Person → Bool) (x : Person) : maloljetnik (st2.meaning m) x = false := by
  cases x with
  | mk age off =>
    cases off with
    | none => simp [maloljetnik]
    | some a =>
      simp only [maloljetnik, st2, Bool.and_eq_false_iff, decide_eq_false_iff_not]
      omega

end BihLaw.Findings.Bih3667CrossCheck
