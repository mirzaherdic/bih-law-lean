import BihLaw.Definitions

/-!
# BIH-0586, cross-check (MH-654)

Second, independent formalization of BIH-0586 (`docs/method/cross-check.md`, `docs/method/defects.md`
"Formalizing a definition defect"), written from the claim in MH-654 and the articles of the Zakon o lijekovima i
medicinskim sredstvima (Službeni glasnik BiH 58/08) in
`corpus/state/zakon-o-lijekovima-i-medicinskim-sredstvima/articles.jsonl`, before the first module was opened.

**Claim.** 'Medicinska sredstva' is defined for the whole act twice: čl. 2 tač. iii without a purpose, čl. 96
st. 1 only for the purposes in its points a)–d). A product applied to humans for another purpose is a medical
device by the one and not by the other, so no meaning satisfies both (`failure: unsatisfiable`).

## The set

One term (`Term.medicinskoSredstvo`). Every definition of it for the whole act, found by reading čl. 2 and
chapter IV (čl. 96–101) and searching the act for "medicinsk… sredstv… su / je / ubrajaju":

* `def2` (čl. 2 tač. iii, "Pojmovi upotrijebljeni u ovom Zakonu imaju sljedeće značenje:"): "Medicinska sredstva
  u smislu ovog Zakona su instrumenti, aparati, materijal i drugi proizvodi koji se primjenjuju na ljudima i koji
  svoju osnovnu namjenu, određenu od proizvođača, ne postižu na osnovu farmakološke, imunološke ili metaboličke
  aktivnosti, već se koriste sami ili u kombinaciji, uključujući i softver potreban za pravilnu upotrebu."
* `def96` (čl. 96 st. 1): the same words, "U smislu ovog Zakona, medicinska sredstva su: …", followed by "a u
  svrhu: a) postavljanja dijagnoze, prevencije, praćenja, liječenja ili ublažavanja uzroka, odnosno posljedica
  bolesti; b) postavljanja dijagnoze, praćenja, liječenja ili ublažavanja povreda, odnosno ublažavanja
  invaliditeta ili nadomještanja nedostataka, odnosno posljedica uzrokovanih invaliditetom; c) ispitivanja,
  nadomještanja ili modifikacije anatomskih ili fizioloških funkcija; d) kontrole začeća."
* `def98` (čl. 98, a definition the claim does not list): "U medicinska sredstva ubrajaju se i proizvodi: a) koje
  je proizvođač namijenio korištenju u kombinaciji s medicinskim sredstvom koje omogućava njegovu upotrebu; b)
  namijenjeni za pojedinačnog pacijenta koji imaju zasebne konstrukcijske osobine i izradio ih je, u skladu sa
  pismenim uputstvom, naročito osposobljen stručnjak; c) namijenjeni kliničkom ispitivanju." It adds products to
  the term ("i"); it holds for the whole act (no narrower scope words). Its point a) uses the term itself ("s
  medicinskim sredstvom"), a harmless step: the accessory counts if the thing it serves is a device, which
  `Thing.accessory` takes as given.

Not in the set: čl. 97 defines another term, "In vitro dijagnostička medicinska sredstva su medicinska sredstva
koja …", by the genus and a difference; it adds nothing to the genus and neither definition of the claim uses it.
čl. 96 st. 2 ("Dozvoljeno je da medicinsko sredstvo u svojoj namjeni bude potpomognuto supstancama …") qualifies
the mode-of-action condition and is not a definition; čl. 2 tač. rr, jjj define the manufacturer and supplier, and
"određenu od proizvođača" is read as the purpose the maker gives the thing, a fact (`Thing.purposeListed`, the maker's
purpose).

Facts the set does not define are fields of `Thing`.

## Readings and results

* `Art2.separate` (the claim's reading): čl. 2 tač. iii and čl. 96 st. 1 are each a full definition of the term
  ("su"), and the purpose clause of čl. 96 ("a u svrhu:") is a condition.
* `Art2.shortForm`: čl. 2 tač. iii is a short form of čl. 96 st. 1 (the purpose clause read into it), the
  reading most favourable to the act.
* On both, čl. 98 is read as adding its products to the term, the other two definitions giving way to it there
  (the "i" of "ubrajaju se i" says the additions are on top of the general definition); read otherwise, čl. 96
  "su" would also contradict čl. 98 on an accessory without a purpose of its own, a failure the claim does not
  make and this module does not rest on.
* "već se koriste sami ili u kombinaciji, uključujući i softver potreban za pravilnu upotrebu" is read as
  describing the products (alone or combined, software included), not as a further condition: it is in both
  definitions alike, so it cannot separate them.

Results:

* `defect`: on `separate`, unsatisfiable. The witness: contact lenses without corrective power, worn for
  appearance (a product applied to humans, acting physically, its maker's purpose none of a)–d)), not an
  accessory, custom-made or for clinical investigation: čl. 2 tač. iii counts them, čl. 96 st. 1 does not, and
  čl. 98 does not reach them.
* `shortForm_satisfiable`, `shortForm_determined`: on `shortForm`, exactly one meaning satisfies the set
  (`base96 || added98`, `shortM`); no defect.
-/

namespace BihLaw.Findings.Bih0586CrossCheck

open BihLaw.Definitions

def zlms (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

/-- The one term: 'medicinska sredstva' / 'medicinsko sredstvo'. -/
inductive Term where
  | medicinskoSredstvo
  deriving DecidableEq, Repr

/-- A thing, by the facts the definitions use. -/
structure Thing where
  /-- "instrumenti, aparati, materijal i drugi proizvodi" -/
  product : Bool
  /-- "koji se primjenjuju na ljudima" -/
  appliedToHumans : Bool
  /-- "svoju osnovnu namjenu, određenu od proizvođača, … postižu na osnovu farmakološke, imunološke ili
  metaboličke aktivnosti" -/
  pharmacological : Bool
  /-- the maker's purpose is one of čl. 96 st. 1 a)–d) ("a u svrhu: …") -/
  purposeListed : Bool
  /-- čl. 98 a): "koje je proizvođač namijenio korištenju u kombinaciji s medicinskim sredstvom koje omogućava
  njegovu upotrebu" (the thing it serves taken to be a medical device) -/
  accessory : Bool
  /-- čl. 98 b): "namijenjeni za pojedinačnog pacijenta koji imaju zasebne konstrukcijske osobine i izradio ih
  je, u skladu sa pismenim uputstvom, naročito osposobljen stručnjak" -/
  customMade : Bool
  /-- čl. 98 c): "namijenjeni kliničkom ispitivanju" -/
  clinicalInvestigation : Bool

/-- The words common to both definitions: a product applied to humans whose principal purpose is not achieved
pharmacologically, immunologically or metabolically. -/
def base2 (x : Thing) : Bool := x.product && x.appliedToHumans && !x.pharmacological

/-- čl. 96 st. 1: those words and "a u svrhu" of a)–d). -/
def base96 (x : Thing) : Bool := base2 x && x.purposeListed

/-- čl. 98: the products it adds. -/
def added98 (x : Thing) : Bool :=
  x.accessory || x.customMade || x.clinicalInvestigation

/-- The reading of čl. 2 tač. iii. -/
inductive Art2 where
  | separate | shortForm
  deriving DecidableEq, Repr

/-- čl. 2 tač. iii, on reading `r`; where čl. 98 adds the thing, the answer is left to čl. 98. -/
def def2 (r : Art2) : Definition Term Thing :=
  { term := .medicinskoSredstvo, source := zlms "čl. 2 tač. iii", scope := "u smislu ovog Zakona",
    quote := "Medicinska sredstva u smislu ovog Zakona su instrumenti, aparati, materijal i drugi proizvodi koji se primjenjuju na ljudima i koji svoju osnovnu namjenu, određenu od proizvođača, ne postižu na osnovu farmakološke, imunološke ili metaboličke aktivnosti, već se koriste sami ili u kombinaciji, uključujući i softver potreban za pravilnu upotrebu.",
    meaning := fun m x =>
      if added98 x then m .medicinskoSredstvo x
      else match r with
        | .separate => base2 x
        | .shortForm => base96 x }

/-- čl. 96 st. 1; where čl. 98 adds the thing, the answer is left to čl. 98. -/
def def96 : Definition Term Thing :=
  { term := .medicinskoSredstvo, source := zlms "čl. 96 st. 1", scope := "U smislu ovog Zakona",
    quote := "U smislu ovog Zakona, medicinska sredstva su: instrumenti, aparati, materijal i drugi proizvodi koji se primjenjuju na ljudima i koji svoju osnovnu namjenu, određenu od proizvođača, ne postižu na osnovu farmakološke, imunološke ili metaboličke aktivnosti, već se koriste sami ili u kombinaciji, uključujući i softver potreban za pravilnu upotrebu, a u svrhu:",
    meaning := fun m x => if added98 x then m .medicinskoSredstvo x else base96 x }

/-- čl. 98: the products it names are medical devices too; it says nothing of other things. -/
def def98 : Definition Term Thing :=
  { term := .medicinskoSredstvo, source := zlms "čl. 98", scope := "",
    quote := "U medicinska sredstva ubrajaju se i proizvodi:",
    meaning := fun m x => if added98 x then true else m .medicinskoSredstvo x }

def readings (r : Art2) : List Reading :=
  [ { words := "Medicinska sredstva u smislu ovog Zakona su", source := zlms "čl. 2 tač. iii",
      taken := match r with
        | .separate => "a full definition of the term for the whole act, without a purpose condition"
        | .shortForm => "a short form of čl. 96 st. 1, its purpose clause read into it"
      why := "both čl. 2 tač. iii and čl. 96 st. 1 say 'u smislu ovog Zakona … su'; the act does not say that one is a short form of the other. On shortForm the set has one meaning (shortForm_determined)" },
    { words := "a u svrhu:", source := zlms "čl. 96 st. 1",
      taken := "a condition of the term: only products used for a purpose in points a)–d)",
      why := "'a' joins the purpose to the preceding conditions; the points are a closed list, not examples ('npr.', 'naročito' are absent)" },
    { words := "U medicinska sredstva ubrajaju se i proizvodi:", source := zlms "čl. 98",
      taken := "an addition to the term on top of čl. 2 tač. iii and čl. 96 st. 1, which give way to it for the products it names",
      why := "'i' (also) says the products are counted besides those of the general definition; the witness is none of them, so the failure does not depend on this" },
    { words := "već se koriste sami ili u kombinaciji, uključujući i softver potreban za pravilnu upotrebu",
      source := zlms "čl. 2 tač. iii",
      taken := "a description of how the products are used, not a further condition",
      why := "the words are the same in čl. 2 tač. iii and čl. 96 st. 1, so they do not bear on the difference" },
    { words := "određenu od proizvođača", source := zlms "čl. 96 st. 1",
      taken := "the purpose the maker gives the thing, a fact, not the defined 'proizvođač' of čl. 2 tač. rr, jjj",
      why := "both definitions use the words alike; the witness's maker gives it a cosmetic purpose" } ]

/-- The definitions of 'medicinska sredstva' for the whole act, on reading `r`. -/
def devices (r : Art2) : DefinitionSet Term Thing :=
  { defs := [def2 r, def96, def98],
    defined := fun t => by cases t; exact ⟨def96, .tail _ (.head _), rfl⟩,
    readings := readings r }

/-- The witness: contact lenses without corrective power, worn on the eye for appearance. A product applied to
humans, acting physically; its maker's purpose is none of čl. 96 st. 1 a)–d) (it diagnoses, prevents, treats or
relieves no disease, injury or disability, examines, replaces or modifies no anatomical or physiological function,
and controls no conception); not an accessory of a device, not custom-made for a patient, not for clinical
investigation. -/
def cosmeticLenses : Thing :=
  { product := true, appliedToHumans := true, pharmacological := false, purposeListed := false, accessory := false,
    customMade := false, clinicalInvestigation := false }

/-- On the claim's reading no meaning satisfies the set: on the cosmetic lenses čl. 2 tač. iii requires the term
to hold and čl. 96 st. 1 requires it not to. -/
theorem defect : DefinitionUnsatisfiable (devices .separate) := by
  apply unsatisfiable_of
  intro m hm
  have h2 := congrFun (hm (def2 .separate) (.head _)) cosmeticLenses
  have h96 := congrFun (hm def96 (.tail _ (.head _))) cosmeticLenses
  simp [def2, def96, added98, base2, base96, cosmeticLenses] at h2 h96
  rw [h2] at h96
  cases h96

/-- The meaning on the short-form reading: čl. 96 st. 1 with the additions of čl. 98. -/
def shortM : Term → Thing → Bool := fun _ x => base96 x || added98 x

theorem shortForm_satisfied : (devices .shortForm).Satisfied shortM := by
  intro d hd
  funext x
  simp only [devices, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hd
  rcases hd with rfl | rfl | rfl <;> cases ha : added98 x <;> simp [def2, def96, def98, shortM, ha]

/-- On the short-form reading the set is satisfiable: no defect. -/
theorem shortForm_satisfiable : ¬ DefinitionUnsatisfiable (devices .shortForm) :=
  not_unsatisfiable_of_satisfied shortForm_satisfied

/-- On the short-form reading every satisfying meaning is `shortM`: the set fixes one meaning. -/
theorem shortForm_meaning {m : Term → Thing → Bool} (hm : (devices .shortForm).Satisfied m) (x : Thing) :
    m .medicinskoSredstvo x = shortM .medicinskoSredstvo x := by
  have h96 := congrFun (hm def96 (.tail _ (.head _))) x
  have h98 := congrFun (hm def98 (.tail _ (.tail _ (.head _)))) x
  simp only [def96, def98] at h96 h98
  cases ha : added98 x
  · simpa [ha, shortM] using h96
  · simpa [ha, shortM] using h98

theorem shortForm_determined : (devices .shortForm).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  funext x
  cases t
  rw [shortForm_meaning h₁, shortForm_meaning h₂]

end BihLaw.Findings.Bih0586CrossCheck
