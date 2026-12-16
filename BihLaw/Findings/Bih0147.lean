import BihLaw.Definitions

/-!
# BIH-0147: "poreski obveznik" in the Zakon o porezu na dodatu vrijednost (čl. 12 and čl. 44 against čl. 71)

`definition_defect`, failure `unsatisfiable` (MH-370). Text: Zakon o porezu na dodatu vrijednost, Službeni glasnik
BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25 (the Parliamentary Assembly's unofficial consolidated text,
april 2025, as in `corpus/state/zakon-o-porezu-na-dodatu-vrijednost/`; paragraphs are unnumbered and cited by
position).

The act defines the taxpayer twice for the whole act:

* čl. 12 ("Definicije"): "Poreski obveznik je svako lice koje samostalno obavlja privrednu djelatnost." (st. 1),
  with "djelatnost" (st. 2) and "privredna djelatnost" (st. 3) defined, two further cases (st. 4, 5) and public
  bodies acting as such left out unless they compete with private firms (st. 6, 7); čl. 44 st. 1–3 take out
  persons whose total turnover ("ukupan promet") does not exceed the čl. 57 st. 1 amount, unless previously
  registered, and small farmers: they are "nije obveznik u smislu odredbi ovog zakona".
* čl. 71 ("Tumačenje", "U ovom zakonu …"): "\"Poreski obveznik\" ima značenje dato članom 12. i predstavlja lice
  koje je obavezno da bude registrirano u svrhe PDV-a prema članu 57. ovog zakona."

Čl. 57 obliges a person to register when its **taxable** turnover and its turnover exempt with credit exceed
100.000 KM (st. 1, 9), when a taxpayer starts taxable business (st. 8), and in two special cases (st. 11, 12). The
two measures differ: čl. 44 counts total turnover, exempt supplies included; čl. 57 st. 1 does not count supplies
exempt without credit (čl. 24, 25). A person that independently carries on an economic activity whose turnover,
above 100.000 KM, is all exempt without credit (a bank's financial services, čl. 25) is a taxpayer under čl. 12
and čl. 44 and is obliged to register under no paragraph of čl. 57; read as a condition, čl. 71's second clause
says it is not a taxpayer. No meaning of the term satisfies both (`defect`).

**The reading** (`Clause`): the theorem rests on reading čl. 71's "i predstavlja lice koje je obavezno da bude
registrirano … prema članu 57." as a condition of the term (`Clause.condition`). Read as a description without
force (`Clause.description`), the definitions have a meaning (`description_satisfiable`) and fix it
(`description_determined`). Other choices, each taken in the direction that makes the failure harder to prove,
are in `readings`.
-/

namespace BihLaw.Findings.Bih0147

open BihLaw BihLaw.Definitions

def zpdv (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

/-- The terms the set defines: the taxpayer (čl. 12 st. 1, čl. 71) and "privredna djelatnost" (čl. 12 st. 3), which
čl. 12 st. 1 uses. "Djelatnost" of čl. 12 st. 2 is defined only "u smislu stava 1. ovog člana", a narrower scope:
it is a field of `Lice`. -/
inductive Term where
  | poreskiObveznik | privrednaDjelatnost
  deriving DecidableEq, Repr

/-- A person, with the facts the definitions and čl. 57 ask about. -/
structure Lice where
  /-- čl. 12 st. 1: "samostalno obavlja". -/
  samostalno : Bool
  /-- čl. 12 st. 2: "djelatnost proizvođača, trgovca ili pružaoca usluga koja se vrši s ciljem ostvarivanja
  prihoda" (the meaning of "djelatnost" in st. 1). -/
  djelatnost : Bool
  /-- čl. 12 st. 3: "iskorištavanje imovine ili imovinskih prava u svrhu ostvarivanja prihoda". -/
  iskoristavaImovinu : Bool
  /-- čl. 12 st. 4: "lice u čije ime i za čiji račun se vrši promet dobara, odnosno usluga ili uvoz dobara". -/
  uCijeImeIRacun : Bool
  /-- čl. 12 st. 5: "lice koje vrši promet … u svoje ime, a za račun drugog lica". -/
  uSvojeImeZaDrugog : Bool
  /-- čl. 12 st. 6: a public body of st. 6 that supplies "u okviru djelatnosti i transakcija u koje ulaze kao
  organi uprave". -/
  organUprave : Bool
  /-- čl. 12 st. 7: it supplies "kao konkurencija firmama u privatnom vlasništvu". -/
  konkurencija : Bool
  /-- čl. 44 st. 1: total turnover ("ukupan promet") in the previous year exceeds, or will probably exceed, the
  amount of čl. 57 st. 1. -/
  ukupanPrometIznad : Bool
  /-- čl. 44 st. 2: "obveznik koji je prethodno registriran". -/
  prethodnoRegistriran : Bool
  /-- čl. 44 st. 3: a farmer whose household's cadastral income is below 15.000 KM. -/
  maliPoljoprivrednik : Bool
  /-- čl. 57 st. 1 and 9: "oporezivi promet dobrima ili uslugama i promet dobrima oslobođenim uz kredit" exceeds,
  or will probably exceed, 100.000 KM. -/
  oporeziviPrometIznad : Bool
  /-- čl. 57 st. 8: the person starts "oporezivo poslovanje". -/
  oporezivoPoslovanje : Bool
  /-- čl. 57 st. 11: a farmer whose cadastral income exceeds the čl. 44 st. 3 amount. -/
  velikiPoljoprivrednik : Bool
  /-- čl. 57 st. 12: the person disposes of goods "koja se prema ovom zakonu tretiraju kao da su isporučena od
  strane obveznika". -/
  raspolazeDobrimaObveznika : Bool
  deriving DecidableEq, Repr

/-- What čl. 71 says of the taxpayer besides pointing to čl. 12: a condition of the term, or a description with no
force of its own. -/
inductive Clause where
  | condition | description
  deriving DecidableEq, Repr

/-- čl. 12 st. 1–7 read together, given the meaning of "privredna djelatnost": who čl. 12 makes a taxpayer. -/
def clan12 (m : Term → Lice → Bool) (x : Lice) : Bool :=
  ((x.samostalno && (x.djelatnost || m .privrednaDjelatnost x)) || x.uCijeImeIRacun || x.uSvojeImeZaDrugog)
    && !(x.organUprave && !x.konkurencija)

/-- čl. 44 st. 1–3: who "nije obveznik u smislu odredbi ovog zakona". -/
def clan44 (x : Lice) : Bool :=
  (!x.ukupanPrometIznad && !x.prethodnoRegistriran) || x.maliPoljoprivrednik

/-- "obavezno da bude registrirano u svrhe PDV-a prema članu 57.": every registration duty of čl. 57 (st. 1 and 9,
st. 8, st. 11, st. 12). St. 8 binds "obveznici", so it uses the term itself. -/
def obavezaRegistracije (m : Term → Lice → Bool) (x : Lice) : Bool :=
  x.oporeziviPrometIznad || (m .poreskiObveznik x && x.oporezivoPoslovanje) || x.velikiPoljoprivrednik
    || x.raspolazeDobrimaObveznika

/-- čl. 12 with čl. 44:

* čl. 12 st. 1: "Poreski obveznik je svako lice koje samostalno obavlja privrednu djelatnost."
* st. 2: "Pod pojmom djelatnosti, u smislu stava 1. ovog člana, podrazumijeva se djelatnost proizvođača, trgovca
  ili pružaoca usluga koja se vrši s ciljem ostvarivanja prihoda, …"
* st. 4: "Obveznik je lice u čije ime i za čiji račun se vrši promet dobara, odnosno usluga ili uvoz dobara."
* st. 5: "Obveznik je i lice koje vrši promet dobara, odnosno usluga ili uvoz dobara u svoje ime, a za račun
  drugog lica."
* st. 6: "Država i njeni organi, … ne smatraju se obveznicima u smislu ovog zakona ako obavljaju promet dobara i
  usluga u okviru djelatnosti i transakcija u koje ulaze kao organi uprave."
* st. 7: "Organi iz stava 6. ovog člana smatraju se obveznicima ako obavljaju promet dobara i usluga a takav
  promet dobara i usluga ili transakcije obavljaju se kao konkurencija firmama u privatnom vlasništvu."
* čl. 44 st. 1: "Lice čiji ukupan promet dobara ili usluga … u prethodnoj godini ne prelazi ili nije vjerovatno
  da će preći iznos određen članom 57. stav 1. ovog zakona nije obveznik u smislu odredbi ovog zakona."
* st. 2: "Odredba stava 1. ovog člana ne odnosi se na obveznika koji je prethodno registriran, …"
* st. 3: "Lice koje kao predstavnik domaćinstva obavlja poljoprivrednu ili šumarsku djelatnost … nije obveznik u
  smislu odredbi ovog zakona akoje ukupan katastarski prihod svih članova domaćinstva niži od 15.000 KM."

Written as one definition: st. 4, 5, 7 add cases ("je i"), st. 6 and čl. 44 take cases out, so none of them alone
is the whole meaning. -/
def def12 : Definition Term Lice :=
  { term := .poreskiObveznik, source := zpdv "čl. 12 st. 1–7; čl. 44 st. 1–3",
    scope := "u smislu ovog zakona",
    quote := "Poreski obveznik je svako lice koje samostalno obavlja privrednu djelatnost.",
    meaning := fun m x => clan12 m x && !clan44 x }

/-- čl. 12 st. 3: "Pod \"privrednom djelatnošću\" podrazumijeva se iskorištavanje imovine ili imovinskih prava u
svrhu ostvarivanja prihoda." No scope words; the act's own heading "Definicije" and its use in st. 1 give it the
act's scope. -/
def defPrivredna : Definition Term Lice :=
  { term := .privrednaDjelatnost, source := zpdv "čl. 12 st. 3", scope := "",
    quote := "Pod \"privrednom djelatnošću\" podrazumijeva se iskorištavanje imovine ili imovinskih prava u svrhu ostvarivanja prihoda.",
    meaning := fun _ x => x.iskoristavaImovinu }

/-- čl. 71 st. 13: "\"Poreski obveznik\" ima značenje dato članom 12. i predstavlja lice koje je obavezno da bude
registrirano u svrhe PDV-a prema članu 57. ovog zakona." Its scope: st. 1 of the article, "U ovom zakonu …", under
the heading "Tumačenje". "ima značenje dato članom 12." is read as a pointer to the term's meaning in the act
(`m .poreskiObveznik`), not as čl. 12 without čl. 44: the reading most favourable to the act (read as čl. 12 alone,
it would disagree with čl. 44 on every small firm too). -/
def def71 (c : Clause) : Definition Term Lice :=
  { term := .poreskiObveznik, source := zpdv "čl. 71 st. 13", scope := "U ovom zakonu",
    quote := "\"Poreski obveznik\" ima značenje dato članom 12. i predstavlja lice koje je obavezno da bude registrirano u svrhe PDV-a prema članu 57. ovog zakona.",
    meaning := fun m x => m .poreskiObveznik x && match c with
      | .condition => obavezaRegistracije m x
      | .description => true }

def obveznik (c : Clause) : DefinitionSet Term Lice :=
  { defs := [def12, defPrivredna, def71 c],
    defined := by intro t; cases t <;> simp [def12, defPrivredna, def71],
    readings := [
      { words := "i predstavlja lice koje je obavezno da bude registrirano u svrhe PDV-a prema članu 57. ovog zakona",
        source := zpdv "čl. 71 st. 13",
        taken := match c with
          | .condition => "a condition of the term: every taxpayer is a person obliged to register under čl. 57"
          | .description => "a description with no force of its own: čl. 12 and čl. 44 alone say who is a taxpayer",
        why := "čl. 71 is a glossary for the whole act ('U ovom zakonu', 'Tumačenje') and joins the clause to the pointer to čl. 12 with 'i'; nothing in the act says the clause yields to čl. 12 or čl. 44. Read as a description, the act and its registration rules simply part ways for persons with exempt turnover." },
      { words := "Obveznik je lice … / nije obveznik u smislu odredbi ovog zakona",
        source := zpdv "čl. 12 st. 4–6; čl. 44 st. 1–3",
        taken := "'obveznik' and 'poreski obveznik' are one term",
        why := "čl. 12, headed 'Definicije', uses both for the same persons; čl. 57 st. 1 registers persons 'kao poreski obveznik' and st. 10 calls them 'registrirani obveznici'; čl. 71 st. 13 defines only 'Poreski obveznik' and the act has no other definition of 'obveznik'" },
      { words := "Lice čiji ukupan promet dobara ili usluga (u daljem tekstu: ukupan promet) … ne prelazi … iznos određen članom 57. stav 1.",
        source := zpdv "čl. 44 st. 1",
        taken := "'ukupan promet' is all the person's turnover, supplies exempt without credit included; only the amount is taken from čl. 57 st. 1",
        why := "čl. 44 says 'ukupan' and borrows only 'iznos', while čl. 57 st. 1 names its own measure ('oporezivi promet dobrima ili uslugama i promet dobrima oslobođenim uz kredit'); čl. 33 uses 'ukupnom prometu' for all turnover, exempt included, and the registration rulebook (51/12, 68/16) čl. 43 st. 3, 4 also sets 'ukupan promet' against 'oporezivi promet'. Read as the čl. 57 measure, čl. 44 and čl. 57 would coincide and the witness would be no taxpayer under čl. 44 either" },
      { words := "samostalno obavlja privrednu djelatnost",
        source := zpdv "čl. 12 st. 1–3",
        taken := "an activity under st. 2 ('djelatnost') or st. 3 ('privredna djelatnost') suffices",
        why := "st. 2 defines 'djelatnost' for st. 1, st. 3 'privredna djelatnost'; the witness meets both, so the result does not depend on this choice" },
      { words := "obavezno da bude registrirano u svrhe PDV-a prema članu 57.",
        source := zpdv "čl. 57 st. 1, 8, 9, 11, 12",
        taken := "every registration duty of čl. 57, the farmers UIO registers ex officio (st. 11) included; voluntary registration (čl. 44 st. 6) is not a duty",
        why := "the widest reading of the duty, the least favourable to the failure; st. 8 ('Obveznici podnose zahtjev za registraciju najkasnije osam dana prije započinjanja oporezivog poslovanja') is read as a duty of every taxpayer that starts taxable business, which the witness does not" }] }

/-- The witness: a company that independently provides, for income, only services exempt without credit (financial
services, čl. 25), with total turnover above 100.000 KM, not a public body, not previously registered, no farmer,
disposing of no goods treated as supplied by a taxpayer. -/
def banka : Lice :=
  { samostalno := true, djelatnost := true, iskoristavaImovinu := true, uCijeImeIRacun := false,
    uSvojeImeZaDrugog := false, organUprave := false, konkurencija := false, ukupanPrometIznad := true,
    prethodnoRegistriran := false, maliPoljoprivrednik := false, oporeziviPrometIznad := false,
    oporezivoPoslovanje := false, velikiPoljoprivrednik := false, raspolazeDobrimaObveznika := false }

/-- **The defect.** On the reading `condition`: the company `banka` is a taxpayer under čl. 12 (it independently
provides services for income) and is not taken out by čl. 44 (its total turnover, exempt supplies included,
exceeds the čl. 57 st. 1 amount); it is obliged to register under no paragraph of čl. 57 (its taxable and
zero-rated turnover is nil, it starts no taxable business, it is no farmer and holds no goods of st. 12). Čl. 71
st. 13 then says it is not a taxpayer: no meaning of "poreski obveznik" satisfies the act's definitions. -/
theorem defect : DefinitionUnsatisfiable (obveznik .condition) := by
  apply unsatisfiable_of
  intro m hm
  have h₁ := congrFun (hm def12 (by simp [obveznik])) banka
  have h₃ := congrFun (hm (def71 .condition) (by simp [obveznik])) banka
  simp only [def12, def71, clan12, clan44, obavezaRegistracije, banka, Bool.true_or, Bool.or_false,
    Bool.true_and, Bool.and_true, Bool.not_false, Bool.and_false, Bool.false_or, Bool.not_true] at h₁ h₃
  rw [h₁] at h₃
  exact absurd h₃ (by decide)

/-- The meaning čl. 12 and čl. 44 give, with st. 3's "privredna djelatnost". -/
def meaning12 : Term → Lice → Bool
  | .privrednaDjelatnost => fun x => x.iskoristavaImovinu
  | .poreskiObveznik => fun x =>
      ((x.samostalno && (x.djelatnost || x.iskoristavaImovinu)) || x.uCijeImeIRacun || x.uSvojeImeZaDrugog)
        && !(x.organUprave && !x.konkurencija) && !clan44 x

/-- The other reading: with čl. 71's clause read as a description, the meaning of čl. 12 and čl. 44 satisfies the
definitions. -/
theorem description_satisfiable : ¬ DefinitionUnsatisfiable (obveznik .description) :=
  not_unsatisfiable_of_satisfied (m := meaning12) (by
    intro d hd
    simp only [obveznik, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl | rfl <;> funext x <;> simp [def12, defPrivredna, def71, meaning12, clan12])

/-- … and fixes it: any two meanings that satisfy the definitions on that reading agree. -/
theorem description_determined : (obveznik .description).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂
  have p₁ := h₁ defPrivredna (by simp [obveznik])
  have p₂ := h₂ defPrivredna (by simp [obveznik])
  have o₁ := h₁ def12 (by simp [obveznik])
  have o₂ := h₂ def12 (by simp [obveznik])
  simp only [defPrivredna, def12] at p₁ p₂ o₁ o₂
  intro t
  cases t
  · rw [o₁, o₂]
    funext x
    simp only [clan12, p₁, p₂]
  · rw [p₁, p₂]

end BihLaw.Findings.Bih0147
