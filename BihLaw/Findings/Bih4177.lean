import BihLaw.Definitions

/-!
# BIH-4177: 'lice lošeg imovinskog stanja' in the free legal aid law of Zeničko-dobojski kanton (čl. 4 st. 1 tač. c and čl. 15 st. 2)

`definition_defect`, failure `unsatisfiable`. Formalized in MH-3671. Text: Službene novine Zeničko-dobojskog kantona 1/14, no amendment found.

* čl. 4 st. 1 tač. c ('Pojedini izrazi koji se koriste u ovom zakonu imaju sljedeća značenja'): 'Licem lošeg imovinskog stanja smatra se lice koje nema prihoda ili prema svom općem imovinskom stanju i stanju članova svog porodičnog domaćinstva, nema
  sredstava da plati punomoćnika i/ili radnje punomoćnika, te troškove postupka, bez štete za nužno izdržavanje sebe i svoje porodice'
* čl. 15 st. 2: 'Licem lošeg imovinskog stanja se, po odredbama ovog Zakona, smatra lice čiji mjesečni prihod i ukupan mjesečni prihod članova njegovog porodičnog domaćinstva ne prelazi iznos od 30% prosječne isplaćene mjesečne neto plaće zaposlenih
  u Zeničko-dobojskom kantonu, u prethodnoj kalendarskoj godini za jednog člana, i po 10% za svakog narednog člana njegovog porodičnog domaćinstva, a nema nekretnine i/ili drugu imovinu koja može biti predmet izvršenja po Zakonu o izvršnom postupku
  koji se primjenjuje u Federaciji Bosne i Hercegovine.'
* čl. 15 st. 3: 'Ne smatra se licem lošeg imovinskog stanja lice koje živi u zajedničkom domaćinstvu sa punoljetnim članom svoje porodice, a koji je takvog imovinskog stanja da je u mogućnosti da snosi njegove troškove advokatskih usluga.'
* čl. 15 st. 4: income and property of members of the household who are the opponent are not counted.

**Terms the Institute determines.** 'Bez štete za nužno izdržavanje' (čl. 4) and 'u mogućnosti da snosi' (čl. 15 st. 3) are open terms. They are not decided here: both are a `Procjena`, an arbitrary function, and `defect` holds for every one. The witness
needs neither, since 'nema prihoda' and property open to enforcement are facts.

**The readings** (`Citanje`). `defect` rests on 'ili' giving two alternatives and on both sentences as full definitions. The text leaves three others, each a control: čl. 15 is the measure of čl. 4 (`measure_determined`), čl. 15 only says which persons of
poor means get the aid (`glossary_determined`), and 'nema prihoda' is only the plainest case of need (`example_can_agree`, `example_can_fail`: then all depends on what the Institute finds).
-/

namespace BihLaw.Findings.Bih4177

open BihLaw BihLaw.Definitions

def zdk (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o pružanju besplatne pravne pomoći",
    gazette := "Službene novine Zeničko-dobojskog kantona 1/14", article }

inductive Term where
  | losegImovinskogStanja
  deriving DecidableEq, Repr

/-- An applicant, with the facts the two definitions ask about. Income and property of an opponent in the household are already left out (čl. 15 st. 4). -/
structure Lice where
  /-- own monthly income in KM ('mjesečni prihod'; 0 is 'nema prihoda') -/
  prihodKM : Nat
  /-- monthly income of the other members of the household together, in KM -/
  prihodClanovaKM : Nat
  /-- number of other members of the household ('svaki naredni član') -/
  drugihClanova : Nat
  /-- average net pay in the canton in the previous calendar year, in KM -/
  prosjecnaPlacaKM : Nat
  /-- 'nekretnine i/ili druga imovina koja može biti predmet izvršenja' -/
  imovinaZaIzvrsenje : Bool
  deriving DecidableEq, Repr

/-- What the Institute finds on the two open terms, for each applicant. Nothing is assumed about it. -/
structure Procjena where
  /-- 'nema sredstava da plati … bez štete za nužno izdržavanje sebe i svoje porodice' (čl. 4 st. 1 tač. c) -/
  bezSredstava : Lice → Bool
  /-- an adult member of the household 'je u mogućnosti da snosi njegove troškove' (čl. 15 st. 3) -/
  clanMozeSnositi : Lice → Bool

/-- How the two provisions are read. -/
inductive Citanje where
  /-- two alternatives in čl. 4, and two full definitions (the finding's reading) -/
  | full
  /-- čl. 15 is the measure of the general words of čl. 4 -/
  | measure
  /-- čl. 4 defines; čl. 15 only says which persons of poor means get the aid -/
  | glossary
  /-- two full definitions, but 'nema prihoda' is only an example of need, which has to be found all the same -/
  | example
  deriving DecidableEq, Repr

/-- 'nema prihoda' -/
def nemaPrihoda (x : Lice) : Bool := x.prihodKM == 0

/-- The words of čl. 4 st. 1 tač. c, with 'ili' as two alternatives. -/
def words4 (p : Procjena) (x : Lice) : Bool := nemaPrihoda x || p.bezSredstava x

/-- The limit of čl. 15 st. 2: 30% for one person and 10% for each further member. -/
def podGranicom (x : Lice) : Bool :=
  decide (100 * (x.prihodKM + x.prihodClanovaKM) ≤ (30 + 10 * x.drugihClanova) * x.prosjecnaPlacaKM)

/-- The words of čl. 15 st. 2 and 3. St. 3 needs another member in the household. -/
def words15 (p : Procjena) (x : Lice) : Bool :=
  podGranicom x && !x.imovinaZaIzvrsenje && !(decide (0 < x.drugihClanova) && p.clanMozeSnositi x)

def def4 (r : Citanje) (p : Procjena) : Definition Term Lice :=
  { term := .losegImovinskogStanja, source := zdk "čl. 4 st. 1 tač. c",
    scope := "Pojedini izrazi koji se koriste u ovom zakonu imaju sljedeća značenja:",
    quote := "Licem lošeg imovinskog stanja smatra se lice koje nema prihoda ili prema svom općem imovinskom stanju i stanju članova svog porodičnog domaćinstva, nema sredstava da plati punomoćnika i/ili radnje punomoćnika, te troškove postupka, bez štete za nužno izdržavanje sebe i svoje porodice;",
    meaning := fun m x => match r with
      | .measure => m .losegImovinskogStanja x
      | .example => p.bezSredstava x
      | _ => words4 p x }

def def15 (r : Citanje) (p : Procjena) : Definition Term Lice :=
  { term := .losegImovinskogStanja, source := zdk "čl. 15 st. 2, 3", scope := "po odredbama ovog Zakona",
    quote := "Licem lošeg imovinskog stanja se, po odredbama ovog Zakona, smatra lice čiji mjesečni prihod i ukupan mjesečni prihod članova njegovog porodičnog domaćinstva ne prelazi iznos od 30% prosječne isplaćene mjesečne neto plaće zaposlenih u Zeničko-dobojskom kantonu, u prethodnoj kalendarskoj godini za jednog člana, i po 10% za svakog narednog člana njegovog porodičnog domaćinstva, a nema nekretnine i/ili drugu imovinu koja može biti predmet izvršenja po Zakonu o izvršnom postupku koji se primjenjuje u Federaciji Bosne i Hercegovine.",
    meaning := fun m x => match r with
      | .glossary => m .losegImovinskogStanja x
      | _ => words15 p x }

def stanje (r : Citanje) (p : Procjena) : DefinitionSet Term Lice :=
  { defs := [def4 r p, def15 r p],
    defined := by intro t; cases t; exact ⟨def4 r p, by simp, rfl⟩,
    readings := [
      { words := "nema prihoda ili … nema sredstava da plati",
        source := zdk "čl. 4 st. 1 tač. c",
        taken := match r with
          | .example => "'nema prihoda' is an example of need"
          | _ => "two alternatives, each enough alone",
        why := "'ili' joins two verbs with objects of their own, and only the second is tied to the general state of property and to support; but someone without income can be rich, which speaks for reading the sentence as one test of need" },
      { words := "smatra se; po odredbama ovog Zakona",
        source := zdk "čl. 4 st. 1 tač. c; čl. 15 st. 2",
        taken := match r with
          | .measure => "čl. 15 is the measure of čl. 4"
          | .glossary => "čl. 4 defines, čl. 15 says who gets the aid"
          | _ => "two full definitions for the whole law",
        why := "both say 'smatra se', for the whole law; no clause says that one gives way, though čl. 20 st. 1 tač. a refuses aid where 'kriteriji iz … člana 15.' are not met" }] }

/-- The witness: an unemployed person without any income lives alone in the only home and owns a second, empty flat, which is open to enforcement (Zakon o izvršnom postupku čl. 79 exempts the only home). The average net pay of 1000 KM is a round figure; the
result does not depend on it. -/
def nezaposlen : Lice := { prihodKM := 0, prihodClanovaKM := 0, drugihClanova := 0, prosjecnaPlacaKM := 1000, imovinaZaIzvrsenje := true }

/-- On the finding's reading the set fails on every person without income who has property open to enforcement, whatever the Institute finds. -/
theorem fails_on (p : Procjena) (x : Lice) (h0 : x.prihodKM = 0) (hi : x.imovinaZaIzvrsenje = true)
    (m : Term → Lice → Bool) : ¬ (stanje .full p).Satisfied m := by
  intro hm
  have h4 : m .losegImovinskogStanja x = words4 p x := congrFun (hm (def4 .full p) (by simp [stanje])) x
  have h15 : m .losegImovinskogStanja x = words15 p x := congrFun (hm (def15 .full p) (by simp [stanje])) x
  rw [h4] at h15
  simp [words4, words15, nemaPrihoda, h0, hi] at h15

/-- **The defect.** The unemployed owner of a second flat is of poor means by čl. 4 st. 1 tač. c ('nema prihoda') and not by čl. 15 st. 2 (property open to enforcement), so no meaning of the term satisfies both, whatever the Institute finds on the open
terms. -/
theorem defect (p : Procjena) : DefinitionUnsatisfiable (stanje .full p) :=
  unsatisfiable_of (fun m hm => fails_on p nezaposlen rfl rfl m hm)

/-- The income limit is not what shuts the witness out: only the property does. -/
theorem witness_under_limit : podGranicom nezaposlen = true := by decide

/-- A second case, without property: no income of one's own, and a household of two above its limit of 40%. -/
def bezPrihodaUDomacinstvu : Lice := { prihodKM := 0, prihodClanovaKM := 401, drugihClanova := 1, prosjecnaPlacaKM := 1000, imovinaZaIzvrsenje := false }

theorem household_differs (p : Procjena) :
    words4 p bezPrihodaUDomacinstvu = true ∧ words15 p bezPrihodaUDomacinstvu = false := by
  constructor <;> rfl

/-! ## Controls: the other readings -/

def meaning15 (p : Procjena) : Term → Lice → Bool
  | .losegImovinskogStanja => words15 p

def meaning4 (p : Procjena) : Term → Lice → Bool
  | .losegImovinskogStanja => words4 p

/-- If čl. 15 is the measure of čl. 4, one meaning remains: the limit. -/
theorem measure_satisfiable (p : Procjena) : ¬ DefinitionUnsatisfiable (stanje .measure p) :=
  not_unsatisfiable_of_satisfied (m := meaning15 p) (by
    intro d hd
    simp only [stanje, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

theorem measure_determined (p : Procjena) : (stanje .measure p).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  have o₁ := h₁ (def15 .measure p) (by simp [stanje])
  have o₂ := h₂ (def15 .measure p) (by simp [stanje])
  cases t
  exact o₁.trans o₂.symm

/-- If čl. 15 only says who gets the aid, one meaning remains: the glossary's. -/
theorem glossary_satisfiable (p : Procjena) : ¬ DefinitionUnsatisfiable (stanje .glossary p) :=
  not_unsatisfiable_of_satisfied (m := meaning4 p) (by
    intro d hd
    simp only [stanje, List.mem_cons, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> rfl)

theorem glossary_determined (p : Procjena) : (stanje .glossary p).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  have o₁ := h₁ (def4 .glossary p) (by simp [stanje])
  have o₂ := h₂ (def4 .glossary p) (by simp [stanje])
  cases t
  exact o₁.trans o₂.symm

/-- If 'nema prihoda' is only an example of need, an Institute that finds need exactly where čl. 15 is met leaves one meaning … -/
theorem example_can_agree : ∃ p : Procjena, ¬ DefinitionUnsatisfiable (stanje .example p) := by
  let q : Procjena := { bezSredstava := fun _ => false, clanMozeSnositi := fun _ => false }
  refine ⟨{ bezSredstava := words15 q, clanMozeSnositi := fun _ => false },
    not_unsatisfiable_of_satisfied (m := meaning15 q) ?_⟩
  intro d hd
  simp only [stanje, List.mem_cons, List.not_mem_nil, or_false] at hd
  rcases hd with rfl | rfl <;> rfl

/-- … and one that finds need in the witness's case too leaves none. On this reading the result hangs on the open term, as in BIH-4028. -/
theorem example_can_fail : ∃ p : Procjena, DefinitionUnsatisfiable (stanje .example p) := by
  let p : Procjena := { bezSredstava := fun _ => true, clanMozeSnositi := fun _ => false }
  refine ⟨p, unsatisfiable_of ?_⟩
  intro m hm
  have h4 : m .losegImovinskogStanja nezaposlen = true := congrFun (hm (def4 .example p) (by simp [stanje])) nezaposlen
  have h15 : m .losegImovinskogStanja nezaposlen = false := congrFun (hm (def15 .example p) (by simp [stanje])) nezaposlen
  exact Bool.noConfusion (h4.symm.trans h15)

end BihLaw.Findings.Bih4177
