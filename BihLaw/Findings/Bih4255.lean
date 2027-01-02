import BihLaw.Definitions

/-!
# BIH-4255: 'protokolarni poklon' in the Kanton Sarajevo law on officials' property (čl. 4 tač. i and čl. 15 st. 1)

`definition_defect`, failure `unsatisfiable`. Formalized in MH-3688. Text: Službene novine Kantona Sarajevo 18/19 with 12/22 applied.

* čl. 4 tač. i ('Izrazi korišteni u ovom zakonu imaju sljedeće značenje'): '"protokolarnim poklonom" smatra se poklon koji nosilac javne funkcije primi od predstavnika druge države, domaće ili međunarodne vladine ili nevladine organizacije,
  institucije ili privrednog društva koji se daje prilikom službenih posjeta'
* čl. 15 st. 1: 'Protokolarnim poklonima smatraju se pokloni darovani od predstavnika stranih zemalja i međunarodnih organizacija prilikom službenih posjeta.'

Every protocol gift by čl. 15 is one by čl. 4 (`narrower`); the gift of a domestic organisation, institution or company is one by čl. 4 alone. In 18/19 both texts named foreign countries and international organisations only; 12/22 čl. 2 wrote čl. 4 anew and left čl. 15.

**What turns on it.** Čl. 14 st. 1 forbids gifts for performing the duties or that may influence them, 'osim protokolarnih poklona'; čl. 15 st. 2 and 3: the institution is told of a protocol gift and owns it.

**'Poklon'** is itself defined twice (BIH-4254). So that this theorem does not borrow that failure, the set takes 'poklon' with one meaning, that of čl. 4 tač. h or that of čl. 14 st. 2 (`GiftMeaning`), and fails on either (`defect_either`).

**The reading** (`Reading`): both are full definitions for the whole law; čl. 15 st. 1 names no narrower scope. If čl. 4 tač. i decides, and čl. 15 st. 1 only names the main case, or was left behind by mistake, one meaning is left
(`glossary_satisfiable`); so too if čl. 15 st. 1 speaks for čl. 15 alone (`own_scope_satisfiable`). No rule of the law on protocol gifts speaks of a giver whom čl. 15 st. 1 leaves out, which decided BIH-4016 (Una-Sana); nor do any words call one text
the other in short. The law of Tuzla Canton, which takes in domestic givers, says so in both places (its čl. 4 tač. i, čl. 18 st. 1).
-/

namespace BihLaw.Findings.Bih4255

open BihLaw BihLaw.Definitions

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 18/19, 12/22", article }

inductive Term where
  | poklon
  | protokolarni
  deriving DecidableEq, Repr

/-- Whom the giver represents. -/
inductive Giver where
  /-- 'druge države', 'stranih zemalja' -/
  | foreignState
  /-- an international organisation, governmental or not -/
  | internationalOrganisation
  /-- a domestic organisation, governmental or not -/
  | domesticOrganisation
  /-- a domestic institution -/
  | domesticInstitution
  /-- a domestic company ('privrednog društva') -/
  | domesticCompany
  /-- nobody: a private person -/
  | nobody
  deriving DecidableEq, Repr

/-- A benefit for the holder of a public office, who is its recipient. -/
structure Korist where
  giver : Giver
  /-- 'prilikom službenih posjeta' -/
  sluzbenaPosjeta : Bool
  /-- received ('primi', 'darovani', 'učinjene', 'datu') -/
  primljena : Bool
  /-- only promised ('obećanu', čl. 14 st. 2) -/
  obecana : Bool
  /-- 'bez naknade ili očekivanja naknade' (čl. 4 tač. h) -/
  bezNaknade : Bool
  /-- 'u vezi sa vršenjem javne dužnosti' (čl. 14 st. 2) -/
  uVeziSDuznoscu : Bool
  /-- market value in KM (čl. 14 st. 8) -/
  vrijednostKM : Nat
  deriving DecidableEq, Repr

/-- Which text gives 'poklon' its meaning (BIH-4254). -/
inductive GiftMeaning where
  | clan4
  | clan14
  deriving DecidableEq, Repr

/-- How čl. 4 tač. i and čl. 15 st. 1 stand to each other. -/
inductive Reading where
  /-- both are full definitions for the whole law (the finding's reading) -/
  | full
  /-- čl. 4 tač. i defines; čl. 15 st. 1 only names the main case, or is left over from 18/19 -/
  | glossary
  deriving DecidableEq, Repr

def defPoklon : GiftMeaning → Definition Term Korist
  | .clan4 =>
    { term := .poklon, source := ks "čl. 4 tač. h", scope := "Izrazi korišteni u ovom zakonu imaju sljedeće značenje:",
      quote := "\"poklon\" predstavlja svaku isplatu, djelovanje, uslugu ili predmet od vrijednosti učinjene izravno primatelju, bez naknade ili očekivanja naknade.",
      meaning := fun _ x => x.primljena && x.bezNaknade }
  | .clan14 =>
    { term := .poklon, source := ks "čl. 14 st. 2", scope := "u smislu ovog zakona",
      quote := "Poklonom u smislu ovog zakona smatra se lična korist u vezi sa vršenjem javne dužnosti, a podrazumijeva: stvari, prava, usluge bez naknade, te neku drugu ličnu korist datu ili obećanu nosiocu javne funkcije.",
      meaning := fun _ x => x.uVeziSDuznoscu && (x.primljena || x.obecana) }

/-- The givers of čl. 4 tač. i. -/
def givers4 (g : Giver) : Bool := decide (g ≠ .nobody)

/-- The givers of čl. 15 st. 1. -/
def givers15 : Giver → Bool
  | .foreignState | .internationalOrganisation => true
  | _ => false

/-- The words of čl. 4 tač. i, for a gift. -/
def words4 (x : Korist) : Bool := x.primljena && givers4 x.giver && x.sluzbenaPosjeta

/-- The words of čl. 15 st. 1, for a gift. -/
def words15 (x : Korist) : Bool := x.primljena && givers15 x.giver && x.sluzbenaPosjeta

def def4 : Definition Term Korist :=
  { term := .protokolarni, source := ks "čl. 4 tač. i", scope := "Izrazi korišteni u ovom zakonu imaju sljedeće značenje:",
    quote := "\"protokolarnim poklonom\" smatra se poklon koji nosilac javne funkcije primi od predstavnika druge države, domaće ili međunarodne vladine ili nevladine organizacije, institucije ili privrednog društva koji se daje prilikom službenih posjeta;",
    meaning := fun m x => m .poklon x && words4 x }

def def15 (r : Reading) : Definition Term Korist :=
  { term := .protokolarni, source := ks "čl. 15 st. 1", scope := "",
    quote := "Protokolarnim poklonima smatraju se pokloni darovani od predstavnika stranih zemalja i međunarodnih organizacija prilikom službenih posjeta.",
    meaning := fun m x => match r with
      | .full => m .poklon x && words15 x
      | .glossary => m .protokolarni x }

def protokolarni (r : Reading) (g : GiftMeaning) : DefinitionSet Term Korist :=
  { defs := [defPoklon g, def4, def15 r],
    defined := by
      intro t
      cases t
      · exact ⟨defPoklon g, by simp, by cases g <;> rfl⟩
      · exact ⟨def4, by simp, rfl⟩,
    readings := [
      { words := "smatra se; smatraju se",
        source := ks "čl. 4 tač. i; čl. 15 st. 1",
        taken := match r with
          | .full => "two full definitions for the whole law"
          | .glossary => "čl. 4 tač. i defines, čl. 15 st. 1 names the main case",
        why := "čl. 4 speaks of the terms 'u ovom zakonu'; čl. 15 st. 1 names no scope, neither this law nor this article, and neither text refers to the other" },
      { words := "poklon",
        source := ks "čl. 4 tač. h; čl. 14 st. 2",
        taken := match g with
          | .clan4 => "the meaning of čl. 4 tač. h"
          | .clan14 => "the meaning of čl. 14 st. 2",
        why := "the law defines it twice (BIH-4254); the failure is the same on either meaning" },
      { words := "domaće ili međunarodne vladine ili nevladine organizacije, institucije ili privrednog društva",
        source := ks "čl. 4 tač. i",
        taken := "takes in a domestic company",
        why := "whether 'domaće ili međunarodne' belongs to all three nouns or to the first, a domestic company is among them; a domestic non-governmental organisation is named in any case" }] }

/-- The witness: on an official visit to a company in Sarajevo its director gives a cantonal minister a pen set worth 300 KM for the office. -/
def pera : Korist :=
  { giver := .domesticCompany, sluzbenaPosjeta := true, primljena := true, obecana := false, bezNaknade := true, uVeziSDuznoscu := true, vrijednostKM := 300 }

/-- Whichever text defines 'poklon', no meaning of 'protokolarni poklon' satisfies both definitions: the pen set is one by čl. 4 tač. i and none by čl. 15 st. 1. -/
theorem defect_either (g : GiftMeaning) : DefinitionUnsatisfiable (protokolarni .full g) := by
  apply unsatisfiable_of
  intro m hm
  have hp := congrFun (hm (defPoklon g) (by simp [protokolarni])) pera
  have h4 := congrFun (hm def4 (by simp [protokolarni])) pera
  have h15 := congrFun (hm (def15 .full) (by simp [protokolarni])) pera
  have hgift : m .poklon pera = true := by cases g <;> exact hp
  simp only [def4, def15, hgift] at h4 h15
  exact absurd (h4.symm.trans h15) (by decide)

/-- **The defect**, with 'poklon' as the same article of definitions has it. -/
theorem defect : DefinitionUnsatisfiable (protokolarni .full .clan4) := defect_either .clan4

/-- The pen set is a gift on either definition of 'poklon', and worth more than the 200 KM below which čl. 4 tač. h leaves a gift alone. -/
theorem witness_is_gift (g : GiftMeaning) (m : Term → Korist → Bool) : (defPoklon g).meaning m pera = true ∧ 200 < pera.vrijednostKM := by
  cases g <;> exact ⟨rfl, by decide⟩

/-- The two texts differ one way only: whatever čl. 15 st. 1 takes in, čl. 4 tač. i does too. -/
theorem narrower (x : Korist) (h : words15 x = true) : words4 x = true := by
  cases x with
  | mk giver _ _ _ _ _ _ => cases giver <;> simp_all [words4, words15, givers4, givers15]

/-! ## Controls: the other readings -/

/-- The meanings when čl. 4 tač. i alone defines. -/
def meaningGlossary (g : GiftMeaning) : Term → Korist → Bool
  | .poklon => (defPoklon g).meaning (fun _ _ => false)
  | .protokolarni => fun x => (defPoklon g).meaning (fun _ _ => false) x && words4 x

/-- If čl. 15 st. 1 only names the main case, the definitions have a meaning. -/
theorem glossary_satisfiable (g : GiftMeaning) : ¬ DefinitionUnsatisfiable (protokolarni .glossary g) :=
  not_unsatisfiable_of_satisfied (m := meaningGlossary g) (by
    intro d hd
    simp only [protokolarni, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl | rfl
    · cases g <;> rfl
    · rfl
    · rfl)

/-- The terms when čl. 15 st. 1 speaks for čl. 15 alone: the word has one meaning there and another in the rest of the law. -/
inductive ScopedTerm where
  | uZakonu
  | uClanu15
  deriving DecidableEq, Repr

def ownScope : DefinitionSet ScopedTerm Korist :=
  { defs := [
      { term := .uZakonu, source := def4.source, scope := def4.scope, quote := def4.quote, meaning := fun _ x => words4 x },
      { term := .uClanu15, source := (def15 .full).source, scope := "", quote := (def15 .full).quote, meaning := fun _ x => words15 x }],
    defined := by
      intro t
      cases t
      · exact ⟨_, List.mem_cons_self .., rfl⟩
      · exact ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), rfl⟩ }

def meaningScoped : ScopedTerm → Korist → Bool
  | .uZakonu => words4
  | .uClanu15 => words15

/-- Then nothing fails: the company's gift escapes the ban of čl. 14 st. 1, and čl. 15 st. 2 and 3 do not speak of it. -/
theorem own_scope_satisfiable : ¬ DefinitionUnsatisfiable ownScope :=
  not_unsatisfiable_of_satisfied (m := meaningScoped) (by
    intro d hd
    simp only [ownScope, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

end BihLaw.Findings.Bih4255
