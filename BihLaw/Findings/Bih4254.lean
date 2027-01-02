import BihLaw.Definitions

/-!
# BIH-4254: 'poklon' in the Kanton Sarajevo law on officials' property (čl. 4 tač. h and čl. 14 st. 2)

`definition_defect`, failure `unsatisfiable`. Formalized in MH-3688. Text: Službene novine Kantona Sarajevo 18/19 with 12/22 applied. Same pattern as BIH-4039 (Tuzla Canton).

* čl. 4 tač. h ('Izrazi korišteni u ovom zakonu imaju sljedeće značenje'): '"poklon" predstavlja svaku isplatu, djelovanje, uslugu ili predmet od vrijednosti učinjene izravno primatelju, bez naknade ili očekivanja naknade. Pokloni primljeni od
  bliskog srodnika, kao i pokloni čija vrijednost ne prelazi 200,00 KM nisu obuhvaćeni ovim zakonom'
* čl. 14 st. 2: 'Poklonom u smislu ovog zakona smatra se lična korist u vezi sa vršenjem javne dužnosti, a podrazumijeva: stvari, prava, usluge bez naknade, te neku drugu ličnu korist datu ili obećanu nosiocu javne funkcije.'

The two differ in both directions: a present that has nothing to do with the office is a gift by the first alone (`defect`), a benefit only promised by the second alone (`promise_fails`). So neither is simply the other in short.

**The reading** (`Reading`): the theorem rests on both as full definitions for the whole law. If čl. 14 st. 2 only describes the usual gift, čl. 4 alone fixes the meaning (`glossary_determined`); if čl. 4 tač. h is only the general part that čl. 14 st. 2
makes precise, čl. 14 does (`article_determined`). In BIH-4016 (Una-Sana) the next paragraphs ruled on gifts the second text left out, which decided the matter. Here they do not: čl. 14 st. 1, 3 to 9 and čl. 15, 16 keep cases on either meaning. St. 9 adds
persons who receive a gift for the official, whichever gift that is. Signs point both ways: čl. 1 st. 1 speaks of gifts the officials get 'u toku obavljanja javne funkcije', a time and no connection, and čl. 4 tač. h leaves out gifts of relatives, which would
hardly be needed if only benefits connected with the office were gifts; čl. 14 st. 5 has the gift handed to the authority in whose name the office is held, which fits such benefits. 12/22 wrote čl. 4 anew with the same words and left čl. 14 alone.
-/

namespace BihLaw.Findings.Bih4254

open BihLaw BihLaw.Definitions

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 18/19, 12/22", article }

inductive Term where
  | poklon
  deriving DecidableEq, Repr

/-- A benefit for the holder of a public office who is its recipient, with the facts the definitions ask about. Every one is a payment, deed, service, thing or right of value. -/
structure Korist where
  /-- made to the recipient directly ('učinjene izravno primatelju'), so also given ('datu') -/
  ucinjena : Bool
  /-- only promised ('obećanu') -/
  obecana : Bool
  /-- 'bez naknade ili očekivanja naknade': nothing is paid for it and nothing expected -/
  bezNaknade : Bool
  /-- 'u vezi sa vršenjem javne dužnosti' -/
  uVeziSDuznoscu : Bool
  /-- the giver is a 'bliski srodnik' (čl. 4 tač. d) -/
  odSrodnika : Bool
  /-- market value in KM (čl. 14 st. 8) -/
  vrijednostKM : Nat
  deriving DecidableEq, Repr

/-- How the two provisions stand to each other. -/
inductive Reading where
  /-- both are full definitions for the whole law (the finding's reading) -/
  | full
  /-- čl. 14 st. 2 only describes the usual gift; čl. 4 tač. h defines -/
  | glossary
  /-- čl. 4 tač. h is only the general part; čl. 14 st. 2 defines -/
  | article
  deriving DecidableEq, Repr

/-- The words of čl. 4 tač. h, first sentence. -/
def words4h (x : Korist) : Bool := x.ucinjena && x.bezNaknade

/-- The words of čl. 14 st. 2. -/
def words14 (x : Korist) : Bool := x.uVeziSDuznoscu && (x.ucinjena || x.obecana)

def def4h (r : Reading) : Definition Term Korist :=
  { term := .poklon, source := ks "čl. 4 tač. h", scope := "Izrazi korišteni u ovom zakonu imaju sljedeće značenje:",
    quote := "\"poklon\" predstavlja svaku isplatu, djelovanje, uslugu ili predmet od vrijednosti učinjene izravno primatelju, bez naknade ili očekivanja naknade.",
    meaning := fun m x => match r with
      | .article => m .poklon x
      | _ => words4h x }

def def14 (r : Reading) : Definition Term Korist :=
  { term := .poklon, source := ks "čl. 14 st. 2", scope := "u smislu ovog zakona",
    quote := "Poklonom u smislu ovog zakona smatra se lična korist u vezi sa vršenjem javne dužnosti, a podrazumijeva: stvari, prava, usluge bez naknade, te neku drugu ličnu korist datu ili obećanu nosiocu javne funkcije.",
    meaning := fun m x => match r with
      | .glossary => m .poklon x
      | _ => words14 x }

def poklon (r : Reading) : DefinitionSet Term Korist :=
  { defs := [def4h r, def14 r],
    defined := by intro t; cases t; exact ⟨def4h r, by simp, rfl⟩,
    readings := [
      { words := "predstavlja; u smislu ovog zakona smatra se",
        source := ks "čl. 4 tač. h; čl. 14 st. 2",
        taken := match r with
          | .full => "two full definitions for the whole law"
          | .glossary => "čl. 4 tač. h defines, čl. 14 st. 2 describes the usual gift"
          | .article => "čl. 14 st. 2 defines, čl. 4 tač. h is its general part",
        why := "čl. 4 speaks of the terms 'u ovom zakonu' and čl. 14 st. 2 says 'u smislu ovog zakona', not 'ovog člana'; neither refers to the other, and every other rule on gifts keeps cases on either meaning" },
      { words := "Pokloni primljeni od bliskog srodnika, kao i pokloni čija vrijednost ne prelazi 200,00 KM nisu obuhvaćeni ovim zakonom",
        source := ks "čl. 4 tač. h",
        taken := "says which gifts the law leaves alone, not what a gift is",
        why := "the sentence itself calls them 'pokloni'; the result does not depend on it, since the witness is from no relative and worth more" },
      { words := "protokolarnim poklonom",
        source := ks "čl. 4 tač. i; čl. 15 st. 1",
        taken := "another term, built on 'poklon', and left out of the set",
        why := "neither definition of 'poklon' uses it; the witness is no present at an official visit" }] }

/-- The witness: a friend from school gives a municipal councillor a watch worth 500 KM for a birthday, expects nothing, and the present has nothing to do with the office. -/
def sat : Korist := { ucinjena := true, obecana := false, bezNaknade := true, uVeziSDuznoscu := false, odSrodnika := false, vrijednostKM := 500 }

/-- A contractor promises a mayor a free journey in connection with the office; nothing has been given. -/
def obecanoPutovanje : Korist := { ucinjena := false, obecana := true, bezNaknade := true, uVeziSDuznoscu := true, odSrodnika := false, vrijednostKM := 1000 }

/-- The set fails on every benefit on which the two texts differ. -/
theorem fails_on (x : Korist) (h : words4h x ≠ words14 x) (m : Term → Korist → Bool) : ¬ (poklon .full).Satisfied m := by
  intro hm
  have h4 := congrFun (hm (def4h .full) (by simp [poklon])) x
  have h14 := congrFun (hm (def14 .full) (by simp [poklon])) x
  exact h (h4.symm.trans h14)

/-- **The defect.** The birthday watch is a gift by čl. 4 tač. h and none by čl. 14 st. 2, so no meaning of 'poklon' satisfies both. -/
theorem defect : DefinitionUnsatisfiable (poklon .full) :=
  unsatisfiable_of (fun m hm => fails_on sat (by decide) m hm)

/-- The other way round: the promised journey is a gift by čl. 14 st. 2 and none by čl. 4 tač. h. -/
theorem promise_fails : words4h obecanoPutovanje = false ∧ words14 obecanoPutovanje = true := by decide

/-- The watch is none of the gifts the last sentence of čl. 4 tač. h takes out of the law. -/
theorem witness_is_covered : sat.odSrodnika = false ∧ 200 < sat.vrijednostKM := by decide

/-! ## Controls: the other readings -/

def meaning4h : Term → Korist → Bool
  | .poklon => words4h

def meaning14 : Term → Korist → Bool
  | .poklon => words14

theorem glossary_satisfiable : ¬ DefinitionUnsatisfiable (poklon .glossary) :=
  not_unsatisfiable_of_satisfied (m := meaning4h) (by
    intro d hd
    simp only [poklon, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

theorem glossary_determined : (poklon .glossary).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  have o₁ := h₁ (def4h .glossary) (by simp [poklon])
  have o₂ := h₂ (def4h .glossary) (by simp [poklon])
  cases t
  exact o₁.trans o₂.symm

theorem article_satisfiable : ¬ DefinitionUnsatisfiable (poklon .article) :=
  not_unsatisfiable_of_satisfied (m := meaning14) (by
    intro d hd
    simp only [poklon, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

theorem article_determined : (poklon .article).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  have o₁ := h₁ (def14 .article) (by simp [poklon])
  have o₂ := h₂ (def14 .article) (by simp [poklon])
  cases t
  exact o₁.trans o₂.symm

end BihLaw.Findings.Bih4254
