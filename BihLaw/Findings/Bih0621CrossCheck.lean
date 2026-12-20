import BihLaw.Definitions

/-!
# BIH-0621, cross-check (MH-717)

Second, independent formalization of BIH-0621 (`docs/method/cross-check.md`, `docs/method/defects.md`
"Formalizing a definition defect"), written from the claim in MH-717 and the articles of the Zakon o šumama
(Službene novine Federacije BiH 20/02, 29/03, 37/04; the text as published with 29/03 and 37/04 applied by the
project, `corpus/fbih/zakon-o-sumama/meta.json`; neither amendment touches čl. 2, 3 or 44 st. 1–3), before the
first module was opened.

**Claim.** 'Privatne šume' is fixed for the whole law twice: čl. 44 st. 1 ('vlasništvu fizičkih lica (u daljem
tekstu: privatne šume)') and čl. 44 st. 3 ('Privatne šume, u smislu ovog zakona, su sve šume i šumsko zemljište
za koje fizičko ili pravno lice … dokaže da je vlasnik šume'). A forest of a company is private by st. 3 and not
by st. 1, so no meaning satisfies both (`failure: unsatisfiable`).

## The set

Searching the act for 'privatn' finds two definitions of the term and no other: every other use (čl. 8, 9, 20–30,
35–38, 41, 44 st. 4 and 8, 45 st. 4, 47, 53, 75) applies it without saying what it is. Both have the whole law as
scope: st. 3 says 'u smislu ovog zakona'; st. 1's 'u daljem tekstu' fixes the word for the rest of the law's text.
The two terms st. 1 and st. 3 use that the law defines for the whole law are in the set too:

* `defSt1` (čl. 44 st. 1): "Šume i šumsko zemljište su u državnom vlasništvu (u daljem tekstu: državne šume) i
  vlasništvu fizičkih lica (u daljem tekstu: privatne šume)." A forest owned by natural persons.
* `defSt3` (čl. 44 st. 3): "Privatne šume, u smislu ovog zakona, su sve šume i šumsko zemljište za koje fizičko
  ili pravno lice valjanim dokumentima iz zemljišne knjige i katastra nekretnina dokaže da je vlasnik šume." A
  forest whose owner, a natural person or a legal person (not one of the public bodies whose forests are state
  forests, below), is its 'vlasnik šume' and proves it with land-register and cadastre documents.
* `defSuma` (čl. 2 st. 1–4, 'u smislu ovog zakona'): what 'šuma' and 'šumsko zemljište' are (land covered by
  forest trees or shrubs over 500 m² and at least 10 m wide, what st. 2 counts as forest, the forest land of st.
  3, less what st. 4 excludes). Its conditions are facts, taken together as `Thing.forestLand`; "Njihov upis u
  zemljišnim knjigama nije od važnosti" is about whether land is forest, not about who owns it.
* `defVlasnik` (čl. 3 tač. 20, "Pojmovi koji se koriste u ovom zakonu imaju slijedeća značenja"): "Vlasnici šume
  su sva pravna i fizička lica koja imaju legalno registrovano pravo vlasništva nad šumom i šumskim zemljištem.
  Legalno uspostavljena prava na uživanje … ne smatra se vlasništvom u smislu ovog zakona." Read on the parcel:
  its owner is a 'vlasnik šume' of it when the parcel is forest and the ownership is legally registered.

Not in the set: 'državne šume' (st. 1, st. 2 "Državne šume su u vlasništvu Federacije", st. 6 forests a canton or
municipality acquires after the law entered into force) is another term, used by neither definition of 'privatne
šume'; it shapes the reading of st. 3 below. 'Kantonalno šumsko privredno društvo' (čl. 3 tač. 9) is not used by
them.

## Readings and results

* `St1.definition` (the claim's reading): st. 1's 'u daljem tekstu: privatne šume' fixes the term for the rest of
  the law, of equal rank with st. 3. The law then uses the bare term (čl. 44 st. 4 and 8, 45 st. 4, 47 …) without
  saying which paragraph it takes.
* `St1.description`: st. 1 describes the usual owners, and st. 3 alone defines the term ('u smislu ovog
  zakona'); st. 1 is then no definition and is not in the set.
* On both: 'pravno lice' in st. 3 is any legal person, a company included, except the Federation and the canton
  or municipality whose forests st. 1, 2 and 6 make state forests (reading st. 3 to make state forests private
  too is not taken: the law keeps the two apart throughout, e.g. čl. 20 st. 5, 6, 9, 11). The law counts companies
  among forest owners: čl. 3 tač. 20 ("sva pravna i fizička lica"), čl. 44 st. 6 (a gift "od bilo kog fizičkog ili
  pravnog lica").

Results:

* `defect`: on `definition`, unsatisfiable. The witness: forest land owned by a company (a d.o.o. whose members
  are private persons), registered in its name in the land register and the cadastre, which proves it with their
  documents. St. 3 makes it a private forest, st. 1 does not (the company is no natural person). A natural person
  who owns a forest and cannot prove it from the registers would be a second case where the two disagree; the
  theorem does not rest on it.
* `description_satisfied`, `description_satisfiable`, `description_determined`: on `description` exactly one
  meaning satisfies the set (`descM`): no defect.
-/

namespace BihLaw.Findings.Bih0621CrossCheck

open BihLaw.Definitions

def zs (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o šumama",
    gazette := "Službene novine Federacije BiH 20/02, 29/03, 37/04", article }

/-- The terms the law defines for the whole law that the set needs. -/
inductive Term where
  /-- 'privatne šume' (čl. 44 st. 1 and 3) -/
  | privatneSume
  /-- 'šuma' / 'šumsko zemljište' (čl. 2) -/
  | suma
  /-- 'vlasnik šume' (čl. 3 tač. 20), read on the parcel: its owner is a 'vlasnik šume' of it -/
  | vlasnikSume
  deriving DecidableEq, Repr

/-- Who owns the parcel. -/
inductive Owner where
  /-- a natural person ('fizičko lice') -/
  | natural
  /-- the Federation, or a canton or municipality whose forest st. 6 makes a state forest -/
  | publicBody
  /-- any other legal person ('pravno lice'), a company among them -/
  | otherLegal
  deriving DecidableEq, Repr

/-- A parcel of land, by the facts the definitions use. -/
structure Thing where
  /-- čl. 2 st. 1–4: the parcel is forest or forest land (its physical conditions, taken together) -/
  forestLand : Bool
  owner : Owner
  /-- čl. 3 tač. 20: "legalno registrovano pravo vlasništva" (ownership, not a right of use) -/
  registered : Bool
  /-- čl. 44 st. 3: the owner proves its ownership "valjanim dokumentima iz zemljišne knjige i katastra
  nekretnina" -/
  provedFromRegisters : Bool
  deriving DecidableEq, Repr

/-- čl. 44 st. 1: forest and forest land in the ownership of natural persons. -/
def defSt1 : Definition Term Thing :=
  { term := .privatneSume, source := zs "čl. 44 st. 1", scope := "u daljem tekstu",
    quote := "Šume i šumsko zemljište su u državnom vlasništvu (u daljem tekstu: državne šume) i vlasništvu fizičkih lica (u daljem tekstu: privatne šume).",
    meaning := fun m x => m .suma x && x.owner == .natural }

/-- čl. 44 st. 3: forest and forest land whose owner, a natural or (non-public) legal person, proves with
land-register and cadastre documents that it is the 'vlasnik šume'. -/
def defSt3 : Definition Term Thing :=
  { term := .privatneSume, source := zs "čl. 44 st. 3", scope := "u smislu ovog zakona",
    quote := "Privatne šume, u smislu ovog zakona, su sve šume i šumsko zemljište za koje fizičko ili pravno lice valjanim dokumentima iz zemljišne knjige i katastra nekretnina dokaže da je vlasnik šume.",
    meaning := fun m x =>
      m .suma x && (x.owner == .natural || x.owner == .otherLegal) && x.provedFromRegisters &&
        m .vlasnikSume x }

/-- čl. 2 st. 1–4: forest and forest land, by its physical conditions. -/
def defSuma : Definition Term Thing :=
  { term := .suma, source := zs "čl. 2 st. 1", scope := "u smislu ovog zakona",
    quote := "Pod šumom, u smislu ovog zakona, podrazumijeva se zemljište prekriveno šumskim drvećem ili šumskim grmljem čija površina prelazi 500 m2 i čija je širina najmanje deset metara.",
    meaning := fun _ x => x.forestLand }

/-- čl. 3 tač. 20: owners of a forest are all legal and natural persons with legally registered ownership of
the forest and forest land. -/
def defVlasnik : Definition Term Thing :=
  { term := .vlasnikSume, source := zs "čl. 3 tač. 20", scope := "Pojmovi koji se koriste u ovom zakonu imaju slijedeća značenja",
    quote := "Vlasnici šume su sva pravna i fizička lica koja imaju legalno registrovano pravo vlasništva nad šumom i šumskim zemljištem.",
    meaning := fun m x => m .suma x && x.registered }

/-- How čl. 44 st. 1 is read. -/
inductive St1 where
  /-- a definition of the term for the rest of the law, of equal rank with st. 3 (the claim's reading) -/
  | definition
  /-- a description of the usual owners; st. 3 alone defines the term -/
  | description
  deriving DecidableEq, Repr

def readings (r : St1) : List Reading :=
  [ { words := "vlasništvu fizičkih lica (u daljem tekstu: privatne šume)", source := zs "čl. 44 st. 1",
      taken := match r with
        | .definition => "a definition of 'privatne šume' for the rest of the law, of equal rank with st. 3"
        | .description => "a description of the usual owners, which st. 3 completes; not a definition"
      why := "'u daljem tekstu' fixes a word for the rest of the text, and the law uses the bare term from st. 1 on (čl. 44 st. 4, 8, 45 st. 4, 47) without saying which paragraph it takes; st. 3 says 'u smislu ovog zakona'. The act does not say which governs. On description the set has one meaning (description_determined)" },
    { words := "fizičko ili pravno lice", source := zs "čl. 44 st. 3",
      taken := "any natural person and any legal person, a company included, except the Federation and the cantons and municipalities whose forests st. 1, 2 and 6 make state forests",
      why := "čl. 3 tač. 20 counts 'sva pravna i fizička lica' among forest owners and čl. 44 st. 6 expects gifts 'od bilo kog fizičkog ili pravnog lica'; st. 2 gives state forests to the Federation and the law treats them apart throughout, so st. 3 is not read to make them private" } ]

/-- The definitions of the whole law the finding is about, on reading `r` of st. 1. -/
def privateForests (r : St1) : DefinitionSet Term Thing :=
  { defs := (match r with | .definition => [defSt1] | .description => []) ++ [defSt3, defSuma, defVlasnik],
    defined := fun t => by
      cases r <;> cases t <;> simp [defSt1, defSt3, defSuma, defVlasnik],
    readings := readings r }

/-- The witness: forest land owned by a company (a legal person that is no public body), its ownership
registered in the land register and the cadastre, which it proves with their documents. -/
def companyForest : Thing :=
  { forestLand := true, owner := .otherLegal, registered := true, provedFromRegisters := true }

/-- On the claim's reading no meaning satisfies the set: on the company's forest, čl. 44 st. 3 requires the
term to hold (with čl. 2 and čl. 3 tač. 20 making it forest and the company its 'vlasnik šume') and čl. 44 st. 1
requires it not to (the owner is no natural person). -/
theorem defect : DefinitionUnsatisfiable (privateForests .definition) := by
  apply unsatisfiable_of
  intro m hm
  have h1 := congrFun (hm defSt1 (by simp [privateForests])) companyForest
  have h3 := congrFun (hm defSt3 (by simp [privateForests])) companyForest
  have hs := congrFun (hm defSuma (by simp [privateForests])) companyForest
  have hv := congrFun (hm defVlasnik (by simp [privateForests])) companyForest
  simp only [defSt1, defSt3, defSuma, defVlasnik, companyForest] at h1 h3 hs hv
  rw [hs] at hv h1 h3
  rw [hv] at h3
  rw [h1] at h3
  simp at h3

/-- The meaning on the description reading: st. 3 with čl. 2 and čl. 3 tač. 20. -/
def descM : Term → Thing → Bool
  | .suma, x => x.forestLand
  | .vlasnikSume, x => x.forestLand && x.registered
  | .privatneSume, x =>
      x.forestLand && (x.owner == .natural || x.owner == .otherLegal) && x.provedFromRegisters &&
        (x.forestLand && x.registered)

theorem description_satisfied : (privateForests .description).Satisfied descM := by
  intro d hd
  simp only [privateForests, List.nil_append, List.mem_cons, List.mem_singleton, List.not_mem_nil,
    or_false] at hd
  rcases hd with rfl | rfl | rfl <;> funext x <;> rfl

/-- On the description reading the set is satisfiable: no defect. -/
theorem description_satisfiable : ¬ DefinitionUnsatisfiable (privateForests .description) :=
  not_unsatisfiable_of_satisfied description_satisfied

/-- On the description reading every satisfying meaning is `descM`. -/
theorem description_meaning {m : Term → Thing → Bool} (hm : (privateForests .description).Satisfied m)
    (t : Term) (x : Thing) : m t x = descM t x := by
  have h3 := congrFun (hm defSt3 (by simp [privateForests])) x
  have hs := congrFun (hm defSuma (by simp [privateForests])) x
  have hv := congrFun (hm defVlasnik (by simp [privateForests])) x
  simp only [defSt3, defSuma, defVlasnik] at h3 hs hv
  rw [hs] at hv h3
  rw [hv] at h3
  cases t
  · rw [h3]; rfl
  · rw [hs]; rfl
  · rw [hv]; rfl

theorem description_determined : (privateForests .description).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  funext x
  rw [description_meaning h₁, description_meaning h₂]

end BihLaw.Findings.Bih0621CrossCheck
