import BihLaw.Definitions

/-!
# BIH-0194 (rejected): "osiguranik poljoprivrednik" in the RS Zakon o penzijskom i invalidskom osiguranju (čl. 10 st. 1 tač. g against čl. 14)

`definition_defect`, failure `unsatisfiable` as recorded (MH-133), rejected in MH-464. Text: Zakon o penzijskom i
invalidskom osiguranju (RS; Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15,
111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS); not an official consolidated
text, the corpus's consolidation). Čl. 10–13 as in 134/11; čl. 14 as amended by 82/13 čl. 1 (its first paragraph is
printed without a number and is cited as 'čl. 14').

The act names the insured farmer twice:

* čl. 10 st. 1: "Osiguranik u obaveznom osiguranju je: … g) lice koje obavlja poljoprivrednu djelatnost i koje je
  upisano u Registar poljoprivrednih gazdinstava kao nosilac poljoprivrednog gazdinstva (u daljem tekstu: osiguranik
  poljoprivrednik)."
* čl. 14: "Osiguranik poljoprivrednik je lice koje obavlja poljoprivrednu proizvodnju i koje je upisano u Registar
  poljoprivrednih gazdinstava kao nosilac komercijalnog poljoprivrednog gazdinstva, pod uslovom da na dan prijave na
  osiguranje nije stariji od 50 godina života, da ima opštu zdravstvenu sposobnost i da nije obavezno osiguran po
  drugom osnovu." St. 2: "Izuzetno od stava 1. ovog člana, osiguranik poljoprivrednik je i lice starije od 50 godina
  života, pod uslovom da je na dan prijave na osiguranje navršio ili da do 65 godina života može navršiti najmanje 15
  godina staža osiguranja."

**The candidate's reading** (`Role.sufficient`): čl. 10 st. 1 tač. g is a sufficient condition of the term. Then the
holder of a commercial farm who registers at 58 with 3 years of staž (he cannot reach 15 by 65) is an insured farmer
under čl. 10 and is not under čl. 14: no meaning satisfies both (`sufficient_unsatisfiable`).

**Why the candidate is rejected** (`Role.index`): the act does not read čl. 10 st. 1 so. Its points name the
categories of insured persons ('u daljem tekstu: osiguranik radnik', '… samostalnih djelatnosti', '… vjerski
službenik', '… poljoprivrednik'), and čl. 11–14, each opening "Osiguranik … je", define them. The descriptions in
čl. 10 are not the conditions of the categories, as čl. 11 and 12 show:

* čl. 10 tač. a describes the "osiguranik radnik" as a "lice zaposleno na osnovu ugovora o radu ili drugog akta
  poslodavca"; čl. 11 makes one also of a "lice izabrano ili imenovano na javnu funkciju ako za obavljanje te funkcije
  ostvaruje platu ili naknadu" (tač. d), a "lice koje u skladu sa zakonom obavlja privremene i povremene poslove"
  (tač. z; the Zakon o radu RS, čl. 204 st. 1, has those done under a contract of its own, for work "da ne predstavljaju
  poslove za koje se zaključuje ugovor o radu") and a person working "preko omladinske zadruge" (tač. i);
* čl. 10 tač. b describes the "osiguranik samostalnih djelatnosti" as a "lice koje obavlja samostalnu djelatnost";
  čl. 12 makes one also of a "član organa upravljanja ili organa nadzora koji za svoj rad prima ugovorenu naknadu"
  (tač. g) and a "lice koje obavlja poslove na osnovu ugovora o djelu, autorskog ili drugog ugovora" (tač. d).

If čl. 10's descriptions were definitions, "osiguranik radnik" and "osiguranik samostalnih djelatnosti" would fail
too, in the other direction. Read as the act reads its other categories, čl. 10 st. 1 tač. g names the category and
čl. 14 defines it. The definitions then have a meaning (`index_satisfiable`, the rejection) and fix it
(`index_determined`). The FBiH twin was dropped in MH-133 on the same reading.

What is left is a question of policy, not a defect of the definitions: a registered holder whom čl. 14 does not take
in (too old, not commercial, otherwise insured) is not compulsorily insured as a farmer, and čl. 19 lets him insure
voluntarily.
-/

namespace BihLaw.Findings.Bih0194

open BihLaw BihLaw.Definitions

def zpio (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

/-- The one term the set defines. -/
inductive Term where
  | osiguranikPoljoprivrednik
  deriving DecidableEq, Repr

/-- A person, with the facts čl. 10 st. 1 tač. g and čl. 14 ask about. -/
structure Lice where
  /-- čl. 10 st. 1 tač. g: "obavlja poljoprivrednu djelatnost". -/
  poljoprivrednaDjelatnost : Bool
  /-- čl. 14: "obavlja poljoprivrednu proizvodnju". -/
  poljoprivrednaProizvodnja : Bool
  /-- "upisano u Registar poljoprivrednih gazdinstava kao nosilac poljoprivrednog gazdinstva". -/
  nosilacUpisan : Bool
  /-- čl. 14 (82/13): the farm is "komercijalnog poljoprivrednog gazdinstva". -/
  komercijalno : Bool
  /-- Age in whole years on the day of registration for insurance ("na dan prijave na osiguranje"). -/
  godineNaDanPrijave : Nat
  /-- čl. 14: "ima opštu zdravstvenu sposobnost". -/
  zdravstvenaSposobnost : Bool
  /-- čl. 14: "obavezno osiguran po drugom osnovu". -/
  osiguranPoDrugomOsnovu : Bool
  /-- čl. 14 st. 2: on the day of registration he has, or by 65 can reach, at least 15 years of staž osiguranja. -/
  petnaestGodinaStaza : Bool
  deriving DecidableEq, Repr

/-- What čl. 10 st. 1 tač. g does with the term: states a sufficient condition of it, or names the category that
čl. 14 defines. -/
inductive Role where
  | sufficient | index
  deriving DecidableEq, Repr

/-- čl. 14 with its st. 2: who čl. 14 makes an insured farmer. St. 2 ("Izuzetno od stava 1. ovog člana") is read as
replacing only the age condition of st. 1; the other conditions stay. -/
def clan14 (x : Lice) : Bool :=
  x.poljoprivrednaProizvodnja && x.nosilacUpisan && x.komercijalno && x.zdravstvenaSposobnost &&
    !x.osiguranPoDrugomOsnovu && (decide (x.godineNaDanPrijave ≤ 50) || x.petnaestGodinaStaza)

/-- čl. 10 st. 1 tač. g: "lice koje obavlja poljoprivrednu djelatnost i koje je upisano u Registar poljoprivrednih
gazdinstava kao nosilac poljoprivrednog gazdinstva (u daljem tekstu: osiguranik poljoprivrednik)", under the lead-in
"Osiguranik u obaveznom osiguranju je:". As a sufficient condition: whoever meets it is an insured farmer, others may be
too. As an index: it says nothing of its own about who is one. -/
def def10 (r : Role) : Definition Term Lice :=
  { term := .osiguranikPoljoprivrednik, source := zpio "čl. 10 st. 1 tač. g", scope := "",
    quote := "lice koje obavlja poljoprivrednu djelatnost i koje je upisano u Registar poljoprivrednih gazdinstava kao nosilac poljoprivrednog gazdinstva (u daljem tekstu: osiguranik poljoprivrednik)",
    meaning := fun m x => match r with
      | .sufficient => (x.poljoprivrednaDjelatnost && x.nosilacUpisan) || m .osiguranikPoljoprivrednik x
      | .index => m .osiguranikPoljoprivrednik x }

/-- čl. 14: "Osiguranik poljoprivrednik je lice koje obavlja poljoprivrednu proizvodnju i koje je upisano u Registar
poljoprivrednih gazdinstava kao nosilac komercijalnog poljoprivrednog gazdinstva, pod uslovom da na dan prijave na
osiguranje nije stariji od 50 godina života, da ima opštu zdravstvenu sposobnost i da nije obavezno osiguran po drugom
osnovu." St. 2: "Izuzetno od stava 1. ovog člana, osiguranik poljoprivrednik je i lice starije od 50 godina života, pod
uslovom da je na dan prijave na osiguranje navršio ili da do 65 godina života može navršiti najmanje 15 godina staža
osiguranja." No scope words: the act's scope. -/
def def14 : Definition Term Lice :=
  { term := .osiguranikPoljoprivrednik, source := zpio "čl. 14; čl. 14 st. 2", scope := "",
    quote := "Osiguranik poljoprivrednik je lice koje obavlja poljoprivrednu proizvodnju i koje je upisano u Registar poljoprivrednih gazdinstava kao nosilac komercijalnog poljoprivrednog gazdinstva, pod uslovom da na dan prijave na osiguranje nije stariji od 50 godina života, da ima opštu zdravstvenu sposobnost i da nije obavezno osiguran po drugom osnovu.",
    meaning := fun _ x => clan14 x }

def farmer (r : Role) : DefinitionSet Term Lice :=
  { defs := [def10 r, def14],
    defined := by intro t; cases t; exact ⟨def14, by simp, rfl⟩,
    readings := [
      { words := "Osiguranik u obaveznom osiguranju je: … g) lice koje obavlja poljoprivrednu djelatnost i koje je upisano u Registar poljoprivrednih gazdinstava kao nosilac poljoprivrednog gazdinstva (u daljem tekstu: osiguranik poljoprivrednik)",
        source := zpio "čl. 10 st. 1 tač. g",
        taken := match r with
          | .sufficient => "a sufficient condition of the term (the candidate's reading, MH-133)"
          | .index => "the name of a category that čl. 14 defines; the description has no force of its own"
        why := "čl. 10 st. 1 names four categories with 'u daljem tekstu', and čl. 11–14 each open 'Osiguranik … je'. čl. 11 tač. d, z and i reach persons čl. 10 tač. a ('lice zaposleno na osnovu ugovora o radu ili drugog akta poslodavca') does not describe, and čl. 12 tač. d and g persons čl. 10 tač. b ('lice koje obavlja samostalnu djelatnost') does not, so the act does not treat čl. 10's descriptions as conditions. Against it, the candidate cited 82/13, which narrowed čl. 14 to commercial farms and left čl. 10 unchanged, and čl. 10 st. 2 ('uslove za osiguranje po više osnova iz stava 1'); on the index reading those conditions are the ones čl. 11–14 give." },
      { words := "Izuzetno od stava 1. ovog člana, osiguranik poljoprivrednik je i lice starije od 50 godina života",
        source := zpio "čl. 14 st. 2",
        taken := "st. 2 replaces only the age condition of st. 1; the farm, health and other-insurance conditions stay",
        why := "st. 2 names only the age ('lice starije od 50 godina života'); the result does not depend on it, since the witness of the candidate's reading cannot reach 15 years either way" },
      { words := "obavlja poljoprivrednu djelatnost / obavlja poljoprivrednu proizvodnju",
        source := zpio "čl. 10 st. 1 tač. g; čl. 14",
        taken := "two facts, kept apart",
        why := "the act uses both words without defining either; the witness meets both, so nothing turns on it" }] }

/-- The candidate's Witness A: the holder of a commercial farm, entered in the Register, who registers for insurance at
58 with 3 years of staž osiguranja and so cannot reach 15 years by 65; healthy, not insured on another basis. -/
def svjedok : Lice :=
  { poljoprivrednaDjelatnost := true, poljoprivrednaProizvodnja := true, nosilacUpisan := true, komercijalno := true,
    godineNaDanPrijave := 58, zdravstvenaSposobnost := true, osiguranPoDrugomOsnovu := false,
    petnaestGodinaStaza := false }

/-- On the candidate's reading, the definitions have no meaning: čl. 10 makes the witness an insured farmer, čl. 14
(with st. 2) does not. -/
theorem sufficient_unsatisfiable : DefinitionUnsatisfiable (farmer .sufficient) := by
  apply unsatisfiable_of
  intro m hm
  have h₁ := congrFun (hm (def10 .sufficient) (by simp [farmer])) svjedok
  have h₂ := congrFun (hm def14 (by simp [farmer])) svjedok
  simp only [def10, def14, clan14, svjedok, Bool.true_and, Bool.true_or] at h₁ h₂
  rw [h₁] at h₂
  exact absurd h₂ (by decide)

/-- The meaning čl. 14 gives. -/
def meaning14 : Term → Lice → Bool
  | .osiguranikPoljoprivrednik => clan14

/-- **The rejection.** On the act's reading of čl. 10 st. 1 as an index of the categories čl. 11–14 define, the meaning
of čl. 14 satisfies the definitions. -/
theorem index_satisfiable : ¬ DefinitionUnsatisfiable (farmer .index) :=
  not_unsatisfiable_of_satisfied (m := meaning14) (by
    intro d hd
    simp only [farmer, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> funext x <;> rfl)

/-- … and fixes it: any two meanings that satisfy the definitions on that reading agree. -/
theorem index_determined : (farmer .index).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  rw [h₁ def14 (by simp [farmer]), h₂ def14 (by simp [farmer])]
  rfl

end BihLaw.Findings.Bih0194
