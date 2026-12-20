import BihLaw.Definitions

/-!
# BIH-0621: "privatne šume" in the old FBiH Zakon o šumama (čl. 44 st. 1 against čl. 44 st. 3)

`definition_defect`, failure `unsatisfiable`. Text: Zakon o šumama, Službene novine Federacije BiH 20/02, with 29/03
and 37/04 applied in `corpus/fbih/zakon-o-sumama/` (no official consolidated text; čl. 2, 3 and 44 are not changed by
either amendment). The law applied from 30. 5. 2002 until six months after judgment U-26/08 (36/09); the two
paragraphs are of the first text and govern together for that whole window.

The law gives the term "privatne šume" a meaning for the whole law twice, in one article:

* čl. 44 st. 1: "Šume i šumsko zemljište su u državnom vlasništvu (u daljem tekstu: državne šume) i vlasništvu
  fizičkih lica (u daljem tekstu: privatne šume)." The abbreviation names forest and forest land owned by natural
  persons.
* čl. 44 st. 3: "Privatne šume, u smislu ovog zakona, su sve šume i šumsko zemljište za koje fizičko ili pravno lice
  valjanim dokumentima iz zemljišne knjige i katastra nekretnina dokaže da je vlasnik šume."

The terms the two use that the law defines in the same scope (the whole law) are in the set too:

* "šuma", čl. 2 st. 1: "Pod šumom, u smislu ovog zakona, podrazumijeva se zemljište prekriveno šumskim drvećem ili
  šumskim grmljem čija površina prelazi 500 m2 i čija je širina najmanje deset metara." with the cases st. 2 adds
  and st. 4 takes out;
* "šumsko zemljište", čl. 2 st. 3: "Šumsko zemljište, pored zemljišta obraslog šumom, obuhvata i neobrađeno,
  neiskorišteno ili neplodno zemljište izvan šume u onom omjeru u kojem obezbjeđuje ili potpomaže funkcije susjedne
  šume. …";
* "vlasnik šume", čl. 3 st. 1 tač. 20: "Vlasnici šume su sva pravna i fizička lica koja imaju legalno registrovano
  pravo vlasništva nad šumom i šumskim zemljištem."

The facts each of these asks about (cover, area, width, use) are taken together as one fact of the parcel for "šuma"
and one for "šumsko zemljište": the witness meets the first, and the result does not depend on how they are split.

**The witness.** A forest of 20 ha owned by a company (a d.o.o., a legal person other than the Federation, a canton or
a municipality), its ownership entered in the land register in the company's name and shown by an extract from the
land register and the cadastre. It is a private forest by st. 3 (a legal person proves with land-register documents
that it is the owner) and not by st. 1 (it is not owned by natural persons). No meaning of the term agrees with both
(`defect`).

**The reading** (`Reading`): the theorem rests on reading st. 1's abbreviation as a definition of the same rank as
st. 3 (`Reading.abbreviation`): "u daljem tekstu" fixes what the term means in the rest of the law, and the law uses
"privatne šume" from st. 1 on (čl. 44 st. 4 and 8, 45 st. 4, 47) without saying which paragraph it takes. Read as a
description of the usual owners that st. 3 completes (`Reading.st3Only`), st. 1's abbreviation has no force of its
own, and the definitions have a meaning (`st3Only_satisfiable`) and fix it (`st3Only_determined`). The act does not
say which it takes. Other choices are in `readings`.
-/

namespace BihLaw.Findings.Bih0621

open BihLaw BihLaw.Definitions

def zs (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o šumama",
    gazette := "Službene novine Federacije BiH 20/02, 29/03, 37/04", article }

/-- The terms the set defines: "privatne šume" and the defined terms its definitions use. -/
inductive Term where
  | privatneSume
  | suma
  | sumskoZemljiste
  | vlasnikSume
  deriving DecidableEq, Repr

/-- Who owns the parcel. -/
inductive Owner where
  /-- "fizičko lice" -/
  | fizicko
  /-- "pravno lice" other than the Federation, a canton or a municipality -/
  | pravno
  /-- the Federation (čl. 44 st. 2), or a canton or municipality whose forests are state forests (čl. 44 st. 6) -/
  | drzava
  deriving DecidableEq, Repr

/-- A parcel, with the facts the definitions ask about. -/
structure Parcela where
  /-- čl. 2 st. 1, 2 and 4: land covered by forest trees or shrubs over 500 m2 and at least ten metres wide, or one of
  the cases st. 2 adds, and none of those st. 4 takes out -/
  prekrivenaSumom : Bool
  /-- čl. 2 st. 3: land outside a forest that serves the neighbouring forest's functions, or a clearing, karst or
  meadow within a forest -/
  sluziFunkcijiSume : Bool
  /-- who owns it -/
  vlasnik : Owner
  /-- čl. 3 tač. 20: the owner has "legalno registrovano pravo vlasništva" -/
  registrovanoPravo : Bool
  /-- čl. 44 st. 3: the owner shows it "valjanim dokumentima iz zemljišne knjige i katastra nekretnina" -/
  dokumentiZkKatastar : Bool
  deriving DecidableEq, Repr

/-- How čl. 44 st. 1's abbreviation is read. -/
inductive Reading where
  /-- a definition of the term for the rest of the law, of the same rank as st. 3 (the finding's reading) -/
  | abbreviation
  /-- a description of the usual owners that st. 3 completes, with no force of its own -/
  | st3Only
  deriving DecidableEq, Repr

/-- "šume i šumsko zemljište", as both paragraphs of čl. 44 say. -/
def sumeIZemljiste (m : Term → Parcela → Bool) (x : Parcela) : Bool :=
  m .suma x || m .sumskoZemljiste x

/-- "fizičko ili pravno lice" (čl. 44 st. 3), "sva pravna i fizička lica" (čl. 3 tač. 20). -/
def fizickoIliPravno (x : Parcela) : Bool :=
  x.vlasnik == .fizicko || x.vlasnik == .pravno

/-- čl. 44 st. 1 (quoted above), read on reading `r`. -/
def def44st1 (r : Reading) : Definition Term Parcela :=
  { term := .privatneSume, source := zs "čl. 44 st. 1", scope := "u daljem tekstu",
    quote := "Šume i šumsko zemljište su u državnom vlasništvu (u daljem tekstu: državne šume) i vlasništvu fizičkih lica (u daljem tekstu: privatne šume).",
    meaning := fun m x => match r with
      | .abbreviation => sumeIZemljiste m x && x.vlasnik == .fizicko
      | .st3Only => m .privatneSume x }

/-- čl. 44 st. 3 (quoted above): forest or forest land whose owner, a natural or legal person, proves with
land-register and cadastre documents that it is the owner of the forest ("vlasnik šume", čl. 3 tač. 20). -/
def def44st3 : Definition Term Parcela :=
  { term := .privatneSume, source := zs "čl. 44 st. 3", scope := "u smislu ovog zakona",
    quote := "Privatne šume, u smislu ovog zakona, su sve šume i šumsko zemljište za koje fizičko ili pravno lice valjanim dokumentima iz zemljišne knjige i katastra nekretnina dokaže da je vlasnik šume.",
    meaning := fun m x =>
      sumeIZemljiste m x && fizickoIliPravno x && x.dokumentiZkKatastar && m .vlasnikSume x }

/-- čl. 2 st. 1 (with st. 2 and 4), quoted above. -/
def def2suma : Definition Term Parcela :=
  { term := .suma, source := zs "čl. 2 st. 1", scope := "u smislu ovog zakona",
    quote := "Pod šumom, u smislu ovog zakona, podrazumijeva se zemljište prekriveno šumskim drvećem ili šumskim grmljem čija površina prelazi 500 m2 i čija je širina najmanje deset metara.",
    meaning := fun _ x => x.prekrivenaSumom }

/-- čl. 2 st. 3, quoted above: land covered by forest, and the land outside it that serves its functions. -/
def def2zemljiste : Definition Term Parcela :=
  { term := .sumskoZemljiste, source := zs "čl. 2 st. 3", scope := "",
    quote := "Šumsko zemljište, pored zemljišta obraslog šumom, obuhvata i neobrađeno, neiskorišteno ili neplodno zemljište izvan šume u onom omjeru u kojem obezbjeđuje ili potpomaže funkcije susjedne šume.",
    meaning := fun m x => m .suma x || x.sluziFunkcijiSume }

/-- čl. 3 tač. 20, quoted above (the parcel's owner is a "vlasnik šume" of it). -/
def def3t20 : Definition Term Parcela :=
  { term := .vlasnikSume, source := zs "čl. 3 st. 1 tač. 20",
    scope := "Pojmovi koji se koriste u ovom zakonu imaju slijedeća značenja",
    quote := "Vlasnici šume su sva pravna i fizička lica koja imaju legalno registrovano pravo vlasništva nad šumom i šumskim zemljištem.",
    meaning := fun m x => fizickoIliPravno x && x.registrovanoPravo && sumeIZemljiste m x }

def privatneSume (r : Reading) : DefinitionSet Term Parcela :=
  { defs := [def44st1 r, def44st3, def2suma, def2zemljiste, def3t20],
    defined := by
      intro t
      cases t
      · exact ⟨def44st3, by simp, rfl⟩
      · exact ⟨def2suma, by simp, rfl⟩
      · exact ⟨def2zemljiste, by simp, rfl⟩
      · exact ⟨def3t20, by simp, rfl⟩,
    readings := [
      { words := "i vlasništvu fizičkih lica (u daljem tekstu: privatne šume)",
        source := zs "čl. 44 st. 1",
        taken := match r with
          | .abbreviation => "a definition of the term for the rest of the law, of the same rank as st. 3"
          | .st3Only => "a description of the usual owners that st. 3 completes, with no force of its own",
        why := "'u daljem tekstu' fixes what the words mean in the rest of the law, and the law uses 'privatne šume' from st. 1 on (čl. 44 st. 4 and 8, 45 st. 4, 47, 75) without saying which paragraph it takes; st. 3 says 'u smislu ovog zakona' and does not say it replaces st. 1. The placing of st. 3 after st. 1 and its 'u smislu ovog zakona' may support reading st. 3 alone; the act does not say so." },
      { words := "fizičko ili pravno lice",
        source := zs "čl. 44 st. 3",
        taken := "any legal person other than the Federation, a canton or a municipality, a company included; the state is kept apart",
        why := "čl. 3 tač. 20 names 'sva pravna i fizička lica' as forest owners and čl. 44 st. 6 a gift 'od bilo kog fizičkog ili pravnog lica', so the law expects companies to own forests. The Federation is a legal person too, but st. 2 gives it the state forests and the law treats them apart throughout; reading st. 3 to make state forests private is not taken (on that reading a state forest would be a second witness)." },
      { words := "valjanim dokumentima iz zemljišne knjige i katastra nekretnina dokaže da je vlasnik šume",
        source := zs "čl. 44 st. 3",
        taken := "a condition of the parcel: its owner holds land-register and cadastre documents showing the ownership, and is a 'vlasnik šume' of čl. 3 tač. 20 (a registered right)",
        why := "the witness meets it (its ownership is entered in the land register and shown by an extract), so the result does not depend on whether proof is read as a condition or as how ownership is shown" },
      { words := "Šume i šumsko zemljište",
        source := zs "čl. 2 st. 1-4",
        taken := "'šuma' and 'šumsko zemljište' are the defined terms of čl. 2, each one fact of the parcel; 'šume i šumsko zemljište' covers both",
        why := "the witness is a forest by čl. 2 st. 1 (20 ha of forest trees); čl. 2 st. 1 says its entry in the land register 'nije od važnosti', which concerns whether it is a forest, not who owns it" }] }

/-- The witness: 20 ha of forest owned by a company, its ownership entered in the land register in the company's name
and shown by an extract from the land register and the cadastre. -/
def sumaPreduzeca : Parcela :=
  { prekrivenaSumom := true, sluziFunkcijiSume := false, vlasnik := .pravno, registrovanoPravo := true,
    dokumentiZkKatastar := true }

theorem w_suma : sumaPreduzeca.prekrivenaSumom = true := rfl
theorem w_vlasnik : sumaPreduzeca.vlasnik = .pravno := rfl
theorem w_registrovano : sumaPreduzeca.registrovanoPravo = true := rfl
theorem w_dokumenti : sumaPreduzeca.dokumentiZkKatastar = true := rfl
theorem pravno_ne_fizicko : (Owner.pravno == Owner.fizicko) = false := by decide
theorem pravno_eq_pravno : (Owner.pravno == Owner.pravno) = true := by decide

/-- **The defect.** On the reading `abbreviation`: the company's forest is a private forest by čl. 44 st. 3 and not
by čl. 44 st. 1, so no meaning of "privatne šume" satisfies the definitions. -/
theorem defect : DefinitionUnsatisfiable (privatneSume .abbreviation) := by
  apply unsatisfiable_of
  intro m hm
  have hs := congrFun (hm def2suma (by simp [privatneSume])) sumaPreduzeca
  have hv := congrFun (hm def3t20 (by simp [privatneSume])) sumaPreduzeca
  have h1 := congrFun (hm (def44st1 .abbreviation) (by simp [privatneSume])) sumaPreduzeca
  have h3 := congrFun (hm def44st3 (by simp [privatneSume])) sumaPreduzeca
  have es : m .suma sumaPreduzeca = true := by simpa [def2suma, w_suma] using hs
  have ev : m .vlasnikSume sumaPreduzeca = true := by
    simpa [def3t20, sumeIZemljiste, fizickoIliPravno, w_vlasnik, w_registrovano, pravno_eq_pravno, pravno_ne_fizicko, es] using hv
  have e1 : m .privatneSume sumaPreduzeca = false := by
    simpa [def44st1, sumeIZemljiste, w_vlasnik, pravno_ne_fizicko] using h1
  have e3 : m .privatneSume sumaPreduzeca = true := by
    simpa [def44st3, sumeIZemljiste, fizickoIliPravno, w_vlasnik, w_dokumenti, pravno_eq_pravno, pravno_ne_fizicko, es, ev] using h3
  rw [e1] at e3
  exact Bool.false_ne_true e3

/-- The meaning čl. 2, čl. 3 tač. 20 and čl. 44 st. 3 give. -/
def meaning3 : Term → Parcela → Bool
  | .suma => fun x => x.prekrivenaSumom
  | .sumskoZemljiste => fun x => x.prekrivenaSumom || x.sluziFunkcijiSume
  | .vlasnikSume => fun x =>
      fizickoIliPravno x && x.registrovanoPravo && (x.prekrivenaSumom || (x.prekrivenaSumom || x.sluziFunkcijiSume))
  | .privatneSume => fun x =>
      (x.prekrivenaSumom || (x.prekrivenaSumom || x.sluziFunkcijiSume)) && fizickoIliPravno x &&
        x.dokumentiZkKatastar &&
        (fizickoIliPravno x && x.registrovanoPravo && (x.prekrivenaSumom || (x.prekrivenaSumom || x.sluziFunkcijiSume)))

/-- The other reading: with st. 1's abbreviation read as having no force of its own, the meaning of st. 3 (with čl. 2
and čl. 3 tač. 20) satisfies the definitions. -/
theorem st3Only_satisfiable : ¬ DefinitionUnsatisfiable (privatneSume .st3Only) :=
  not_unsatisfiable_of_satisfied (m := meaning3) (by
    intro d hd
    simp only [privatneSume, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl | rfl | rfl | rfl <;> funext x <;>
      simp [def44st1, def44st3, def2suma, def2zemljiste, def3t20, meaning3, sumeIZemljiste])

/-- … and fixes it: any two meanings that satisfy the definitions on that reading agree on every term. -/
theorem st3Only_determined : (privatneSume .st3Only).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂
  have s₁ := h₁ def2suma (by simp [privatneSume])
  have s₂ := h₂ def2suma (by simp [privatneSume])
  have z₁ := h₁ def2zemljiste (by simp [privatneSume])
  have z₂ := h₂ def2zemljiste (by simp [privatneSume])
  have v₁ := h₁ def3t20 (by simp [privatneSume])
  have v₂ := h₂ def3t20 (by simp [privatneSume])
  have p₁ := h₁ def44st3 (by simp [privatneSume])
  have p₂ := h₂ def44st3 (by simp [privatneSume])
  simp only [def2suma, def2zemljiste, def3t20, def44st3] at s₁ s₂ z₁ z₂ v₁ v₂ p₁ p₂
  have es : m₁ .suma = m₂ .suma := by rw [s₁, s₂]
  have ez : m₁ .sumskoZemljiste = m₂ .sumskoZemljiste := by
    rw [z₁, z₂]; funext x; simp only [congrFun es x]
  have ev : m₁ .vlasnikSume = m₂ .vlasnikSume := by
    rw [v₁, v₂]; funext x; simp only [sumeIZemljiste, congrFun es x, congrFun ez x]
  have ep : m₁ .privatneSume = m₂ .privatneSume := by
    rw [p₁, p₂]; funext x; simp only [sumeIZemljiste, congrFun es x, congrFun ez x, congrFun ev x]
  intro t
  cases t
  · exact ep
  · exact es
  · exact ez
  · exact ev

end BihLaw.Findings.Bih0621
