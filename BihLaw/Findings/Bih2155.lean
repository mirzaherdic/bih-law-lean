import BihLaw.Definitions

/-!
# BIH-2155: 'dijete' fixed twice (FBiH law on children and juveniles in criminal proceedings čl. 2 st. 1 against čl. 2 st. 2)

Formalized in MH-1606; `definition_defect`, failure `unsatisfiable`. Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku
(7/14, 74/20):
* čl. 2 st. 1: 'Dijete je u skladu sa ovim zakonom svaka osoba koja nije navršila 18 godina života.'
* čl. 2 st. 2: 'Prema djetetu koje u vrijeme izvršenja krivičnog djela nije navršilo 14 godina (u daljnjem tekstu: dijete) ne mogu se izreći krivične
  sankcije niti primijeniti druge mjere predviđene ovim zakonom.'

Čl. 12 defines no 'dijete'. Neither paragraph uses another term the law defines, so the set has one term.

**The witness.** A person of 15 who committed an offence at 15: a child by st. 1, not by st. 2.

**The reading** (`Reading`). The theorem rests on `abbreviation`: 'u daljnjem tekstu: dijete' fixes the word for the text that follows, with the same
rank as st. 1. The law bears it out where it sets the 'dijete' beside the juvenile (čl. 187 st. 2 'dijete ili mlađi maloljetnik', čl. 188 'dijete ili
maloljetnik'). It departs from it at once in čl. 2 st. 3, where a 'maloljetnik' is a 'dijete' who had turned 16: under the narrow sense no one is
(`juvenile_empty_if_narrow`). So the text uses both senses. On the other reading (`localName`: st. 2 names a subclass and defines nothing) st. 1 alone
fixes the term (`localName_determined`).
-/

namespace BihLaw.Findings.Bih2155

open BihLaw BihLaw.Definitions

def zdm (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20", article }

inductive Term where
  | dijete
  deriving DecidableEq, Repr

/-- A person, with the ages the two paragraphs ask about, in completed years. -/
structure Osoba where
  /-- age now (st. 1) -/
  godine : Nat
  /-- age 'u vrijeme izvršenja krivičnog djela' (st. 2); `none` for a person who committed no offence -/
  godineUVrijemeDjela : Option Nat
  deriving DecidableEq, Repr

/-- How the abbreviation of čl. 2 st. 2 is read. -/
inductive Reading where
  /-- a definition for the rest of the law, of the same rank as st. 1 (the finding's reading) -/
  | abbreviation
  /-- a short name for a subclass, with no force as a definition -/
  | localName
  deriving DecidableEq, Repr

/-- St. 1: under 18. -/
def mladjaOd18 (x : Osoba) : Bool := decide (x.godine < 18)

/-- St. 2: committed an offence before turning 14. -/
def djeloPrije14 (x : Osoba) : Bool :=
  match x.godineUVrijemeDjela with
  | some n => decide (n < 14)
  | none => false

/-- čl. 2 st. 1 (quoted above). -/
def def2st1 : Definition Term Osoba :=
  { term := .dijete, source := zdm "čl. 2 st. 1", scope := "u skladu sa ovim zakonom",
    quote := "Dijete je u skladu sa ovim zakonom svaka osoba koja nije navršila 18 godina života.",
    meaning := fun _ x => mladjaOd18 x }

/-- čl. 2 st. 2 (quoted above), on reading `r`. The word 'djetetu' the abbreviation shortens has the sense of st. 1, hence `mladjaOd18` too. -/
def def2st2 (r : Reading) : Definition Term Osoba :=
  { term := .dijete, source := zdm "čl. 2 st. 2", scope := "u daljnjem tekstu",
    quote := "Prema djetetu koje u vrijeme izvršenja krivičnog djela nije navršilo 14 godina (u daljnjem tekstu: dijete) ne mogu se izreći krivične sankcije niti primijeniti druge mjere predviđene ovim zakonom.",
    meaning := fun m x => match r with
      | .abbreviation => mladjaOd18 x && djeloPrije14 x
      | .localName => m .dijete x }

def dijete (r : Reading) : DefinitionSet Term Osoba :=
  { defs := [def2st1, def2st2 r],
    defined := by
      intro t
      cases t
      exact ⟨def2st1, by simp, rfl⟩,
    readings := [
      { words := "u daljnjem tekstu: dijete",
        source := zdm "čl. 2 st. 2",
        taken := match r with
          | .abbreviation => "a definition of the term for the rest of the law, of the same rank as st. 1"
          | .localName => "a short name for a subclass of the children of st. 1, with no force as a definition",
        why := "'u daljnjem tekstu' fixes what a word means in the text that follows, and čl. 187 st. 2 and čl. 188 set the 'dijete' beside the juvenile; čl. 2 st. 3 calls the juvenile of 16 to 18 a 'dijete', which only st. 1 allows. The law does not say which sense a use takes." },
      { words := "Prema djetetu koje u vrijeme izvršenja krivičnog djela nije navršilo 14 godina",
        source := zdm "čl. 2 st. 2",
        taken := "a person under 18 now who committed the offence before turning 14",
        why := "the word shortened is itself 'dijete', the term of st. 1. Whether the person must still be under 18 makes no difference to the witness, who fails the age at the time of the offence." }] }

/-- The witness: 15 years old, the offence committed at 15. -/
def petnaest : Osoba := { godine := 15, godineUVrijemeDjela := some 15 }

/-- **The defect.** On the reading `abbreviation` the person of 15 is a 'dijete' by st. 1 and not by st. 2, so no meaning of the term satisfies both. -/
theorem defect : DefinitionUnsatisfiable (dijete .abbreviation) := by
  apply unsatisfiable_of
  intro m hm
  have h1 : m .dijete petnaest = true := congrFun (hm def2st1 (by simp [dijete])) petnaest
  have h2 : m .dijete petnaest = false :=
    congrFun (hm (def2st2 .abbreviation) (by simp [dijete])) petnaest
  rw [h1] at h2
  exact Bool.noConfusion h2

/-- The other reading: st. 1 alone gives a meaning … -/
theorem localName_satisfiable : ¬ DefinitionUnsatisfiable (dijete .localName) :=
  not_unsatisfiable_of_satisfied (m := fun _ => mladjaOd18) (by
    intro d hd
    simp only [dijete, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

/-- … and fixes it. -/
theorem localName_determined : (dijete .localName).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  exact (h₁ def2st1 (by simp [dijete])).trans (h₂ def2st1 (by simp [dijete])).symm

/-- Under the narrow sense čl. 2 st. 3 ('Maloljetnik je dijete koje je … navršilo 16 godina') names no one: the law cannot use it there. -/
theorem juvenile_empty_if_narrow (x : Osoba) (n : Nat) (hn : x.godineUVrijemeDjela = some n) (h16 : 16 ≤ n) :
    djeloPrije14 x = false := by
  simp only [djeloPrije14, hn, decide_eq_false_iff_not]
  omega

end BihLaw.Findings.Bih2155
