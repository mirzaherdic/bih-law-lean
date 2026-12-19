import BihLaw.Definitions

/-!
# BIH-0586: "medicinska sredstva" in the state Zakon o lijekovima i medicinskim sredstvima (čl. 2 tač. iii against čl. 96 st. 1 with čl. 98)

`definition_defect`, failure `unsatisfiable`. Text: Zakon o lijekovima i medicinskim sredstvima, Službeni glasnik
BiH 58/08 (the gazette pages, as in `corpus/state/zakon-o-lijekovima-i-medicinskim-sredstvima/`; no amendment
found).

The act defines medical devices twice for the whole act:

* čl. 2 tač. iii (among "Pojmovi upotrijebljeni u ovom Zakonu imaju sljedeće značenje"): "Medicinska sredstva u
  smislu ovog Zakona su instrumenti, aparati, materijal i drugi proizvodi koji se primjenjuju na ljudima i koji
  svoju osnovnu namjenu, određenu od proizvođača, ne postižu na osnovu farmakološke, imunološke ili metaboličke
  aktivnosti, već se koriste sami ili u kombinaciji, uključujući i softver potreban za pravilnu upotrebu."
* čl. 96 st. 1 (at the head of Poglavlje IV, "Medicinska sredstva"): "U smislu ovog Zakona, medicinska sredstva
  su:" the same words, then ", a u svrhu: a) postavljanja dijagnoze, prevencije, praćenja, liječenja ili
  ublažavanja uzroka, odnosno posljedica bolesti; b) postavljanja dijagnoze, praćenja, liječenja ili ublažavanja
  povreda, odnosno ublažavanja invaliditeta ili nadomještanja nedostataka, odnosno posljedica uzrokovanih
  invaliditetom; c) ispitivanja, nadomještanja ili modifikacije anatomskih ili fizioloških funkcija; d) kontrole
  začeća." Čl. 98 adds cases: "U medicinska sredstva ubrajaju se i proizvodi: a) koje je proizvođač namijenio
  korištenju u kombinaciji s medicinskim sredstvom koje omogućava njegovu upotrebu; b) namijenjeni za pojedinačnog
  pacijenta koji imaju zasebne konstrukcijske osobine i izradio ih je, u skladu sa pismenim uputstvom, naročito
  osposobljen stručnjak; c) namijenjeni kliničkom ispitivanju." Čl. 96 st. 1 and čl. 98 are written as one
  definition (`def96`): čl. 98 adds cases ("ubrajaju se i") to čl. 96 st. 1, so neither alone is the whole meaning.

A product applied to humans whose principal purpose, as its manufacturer determines it, is achieved neither
pharmacologically, immunologically nor metabolically, and serves none of the purposes a)–d) of čl. 96 st. 1 (an
aesthetic one), and which is none of the products of čl. 98, is a medical device by čl. 2 tač. iii and not by čl. 96
st. 1 with čl. 98. No meaning of the term satisfies both (`defect`).

**The reading** (`Reading`): the theorem rests on reading čl. 2 tač. iii as a full definition of the term, as its
"su" and "u smislu ovog Zakona" say (`Reading.full`). Read as a short form of the definition in čl. 96–98, with no
force of its own (`Reading.shortForm`), the definitions have a meaning (`shortForm_satisfiable`) and fix it
(`shortForm_determined`). Other choices are in `readings`.
-/

namespace BihLaw.Findings.Bih0586

open BihLaw BihLaw.Definitions

def zlms (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

/-- The one term the set defines. -/
inductive Term where
  | medicinskaSredstva
  deriving DecidableEq, Repr

/-- A product, with the facts the definitions ask about. -/
structure Proizvod where
  /-- "instrumenti, aparati, materijal i drugi proizvodi koji se primjenjuju na ljudima" -/
  primjenjujeSeNaLjudima : Bool
  /-- "koji svoju osnovnu namjenu, određenu od proizvođača, ne postižu na osnovu farmakološke, imunološke ili
  metaboličke aktivnosti" -/
  nefarmakoloski : Bool
  /-- čl. 96 st. 1 tač. a: diagnosis, prevention, monitoring, treatment or alleviation of disease -/
  svrhaBolest : Bool
  /-- čl. 96 st. 1 tač. b: diagnosis, monitoring, treatment or alleviation of injury, alleviation of or
  compensation for disability -/
  svrhaPovreda : Bool
  /-- čl. 96 st. 1 tač. c: investigation, replacement or modification of anatomical or physiological functions -/
  svrhaFunkcije : Bool
  /-- čl. 96 st. 1 tač. d: control of conception -/
  svrhaZacece : Bool
  /-- čl. 98 tač. a: intended by the manufacturer for use in combination with a medical device that enables its use -/
  uKombinaciji : Bool
  /-- čl. 98 tač. b: made for an individual patient, with its own design, by a specially trained expert after a
  written instruction -/
  zaPojedinacnogPacijenta : Bool
  /-- čl. 98 tač. c: intended for clinical investigation -/
  zaKlinickoIspitivanje : Bool
  deriving DecidableEq, Repr

/-- How čl. 2 tač. iii is read. -/
inductive Reading where
  /-- a full definition of the term, as its "su" says (the finding's reading) -/
  | full
  /-- a short form of the definition in čl. 96–98, with no force of its own -/
  | shortForm
  deriving DecidableEq, Repr

/-- The words common to both definitions. -/
def zajednicko (x : Proizvod) : Bool :=
  x.primjenjujeSeNaLjudima && x.nefarmakoloski

/-- čl. 2 tač. iii (quoted above), read on reading `r`. -/
def def2 (r : Reading) : Definition Term Proizvod :=
  { term := .medicinskaSredstva, source := zlms "čl. 2 tač. iii", scope := "u smislu ovog Zakona",
    quote := "Medicinska sredstva u smislu ovog Zakona su instrumenti, aparati, materijal i drugi proizvodi koji se primjenjuju na ljudima i koji svoju osnovnu namjenu, određenu od proizvođača, ne postižu na osnovu farmakološke, imunološke ili metaboličke aktivnosti, već se koriste sami ili u kombinaciji, uključujući i softver potreban za pravilnu upotrebu.",
    meaning := fun m x => match r with
      | .full => zajednicko x
      | .shortForm => m .medicinskaSredstva x }

/-- čl. 96 st. 1 with čl. 98 (quoted above): the common words and one of the purposes a)–d), or one of the products
of čl. 98. -/
def def96 : Definition Term Proizvod :=
  { term := .medicinskaSredstva, source := zlms "čl. 96 st. 1; čl. 98", scope := "U smislu ovog Zakona",
    quote := "U smislu ovog Zakona, medicinska sredstva su: instrumenti, aparati, materijal i drugi proizvodi koji se primjenjuju na ljudima i koji svoju osnovnu namjenu, određenu od proizvođača, ne postižu na osnovu farmakološke, imunološke ili metaboličke aktivnosti, već se koriste sami ili u kombinaciji, uključujući i softver potreban za pravilnu upotrebu, a u svrhu:",
    meaning := fun _ x =>
      (zajednicko x && (x.svrhaBolest || x.svrhaPovreda || x.svrhaFunkcije || x.svrhaZacece))
        || x.uKombinaciji || x.zaPojedinacnogPacijenta || x.zaKlinickoIspitivanje }

def sredstva (r : Reading) : DefinitionSet Term Proizvod :=
  { defs := [def2 r, def96],
    defined := by intro t; cases t; exact ⟨def96, by simp, rfl⟩,
    readings := [
      { words := "Medicinska sredstva u smislu ovog Zakona su",
        source := zlms "čl. 2 tač. iii",
        taken := match r with
          | .full => "a full definition of the term for the whole act"
          | .shortForm => "a short form of čl. 96–98, with no force of its own",
        why := "čl. 2 tač. iii and čl. 96 st. 1 both say 'su' and 'u smislu ovog Zakona'; neither refers to the other or says it yields. The placing of čl. 2 among the act's definitions and of čl. 96 at the head of the device chapter, and čl. 1 st. 1 ('definicija lijekova i medicinskih sredstava za upotrebu u humanoj medicini'), may support reading čl. 2 tač. iii as a short form of čl. 96; the act does not say so." },
      { words := "a u svrhu:",
        source := zlms "čl. 96 st. 1",
        taken := "a condition: only products for one of the purposes a)–d) are devices under čl. 96 st. 1",
        why := "the purposes are joined to the common words with 'a' and listed exhaustively, not as examples ('naročito', 'kao što su' are absent)" },
      { words := "U medicinska sredstva ubrajaju se i proizvodi:",
        source := zlms "čl. 98",
        taken := "further cases added to čl. 96 st. 1 (written as one definition with it); 'u kombinaciji s medicinskim sredstvom' in tač. a, which uses the term of another product, is a fact of the product",
        why := "'ubrajaju se i' adds cases; the witness is intended for use with no other product, so tač. a fails for it whatever another product's status" },
      { words := "In vitro dijagnostička medicinska sredstva su medicinska sredstva koja obuhvataju …",
        source := zlms "čl. 97",
        taken := "a definition of 'in vitro dijagnostička medicinska sredstva' with 'medicinska sredstva' as its genus; it adds no case to the term and is left out",
        why := "'su medicinska sredstva koja' names the genus; read instead as adding in vitro products as devices, it would add a case the witness (no in vitro product) does not meet, and the proof is unchanged" },
      { words := "određenu od proizvođača",
        source := zlms "čl. 2 tač. iii; čl. 96 st. 1; čl. 2 tač. rr, jjj",
        taken := "the principal purpose the product's maker gives it, a fact of the product",
        why := "'proizvođač … medicinskih sredstava' (tač. rr) and 'proizvođač/dobavljač medicinskog sredstva' (tač. jjj) are defined through medical devices; the witness's maker makes other medical devices (corrective lenses), so it is a manufacturer under both whatever the witness is, and the circle plays no part" },
      { words := "već se koriste sami ili u kombinaciji, uključujući i softver potreban za pravilnu upotrebu",
        source := zlms "čl. 2 tač. iii; čl. 96 st. 1",
        taken := "no condition: every product is used alone or in combination; software is included",
        why := "the words are the same in both definitions, so the result does not depend on this choice; čl. 96 st. 2 (a device may be assisted by pharmacologically active substances) concerns the principal purpose, which the witness achieves without any substance" }] }

/-- The witness: coloured contact lenses without corrective power, worn for appearance, made by a maker of
corrective lenses. Applied to humans (worn on the eye), achieving their principal purpose without any
pharmacological, immunological or metabolic action, for none of the purposes a)–d), not intended for use with
another product, made in series and not for clinical investigation. -/
def kozmetickeLece : Proizvod :=
  { primjenjujeSeNaLjudima := true, nefarmakoloski := true, svrhaBolest := false, svrhaPovreda := false,
    svrhaFunkcije := false, svrhaZacece := false, uKombinaciji := false, zaPojedinacnogPacijenta := false,
    zaKlinickoIspitivanje := false }

/-- **The defect.** On the reading `full`: the lenses are a medical device by čl. 2 tač. iii and not by čl. 96 st. 1
with čl. 98, so no meaning of "medicinska sredstva" satisfies both. -/
theorem defect : DefinitionUnsatisfiable (sredstva .full) := by
  apply unsatisfiable_of
  intro m hm
  have h₂ := congrFun (hm (def2 .full) (by simp [sredstva])) kozmetickeLece
  have h₉₆ := congrFun (hm def96 (by simp [sredstva])) kozmetickeLece
  simp only [def2, def96, zajednicko, kozmetickeLece] at h₂ h₉₆
  rw [h₂] at h₉₆
  exact absurd h₉₆ (by decide)

/-- The meaning čl. 96 st. 1 and čl. 98 give. -/
def meaning96 : Term → Proizvod → Bool
  | .medicinskaSredstva => def96.meaning (fun _ _ => false)

/-- The other reading: with čl. 2 tač. iii read as a short form, the meaning of čl. 96 st. 1 with čl. 98 satisfies
the definitions. -/
theorem shortForm_satisfiable : ¬ DefinitionUnsatisfiable (sredstva .shortForm) :=
  not_unsatisfiable_of_satisfied (m := meaning96) (by
    intro d hd
    simp only [sredstva, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl <;> funext x <;> simp [def2, def96, meaning96])

/-- … and fixes it: any two meanings that satisfy the definitions on that reading agree. -/
theorem shortForm_determined : (sredstva .shortForm).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂
  have o₁ := h₁ def96 (by simp [sredstva])
  have o₂ := h₂ def96 (by simp [sredstva])
  intro t
  cases t
  rw [o₁, o₂]
  rfl

end BihLaw.Findings.Bih0586
