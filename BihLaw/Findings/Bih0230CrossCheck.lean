import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0230, cross-check (MH-465)

Second formalization, written without reading `BihLaw.Findings.Bih0230` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-465 and the text in
`corpus/brcko/zakon-o-nasljedjivanju-brcko-distrikta-bosne-i-hercegovine/`,
`corpus/brcko/pravilnik-o-nacinu-vodjenja-registra-testamenata-i-drugih-nasljednopravnih-poslova-u-brcko-distriktu-bih/`
and
`corpus/brcko/uputstvo-o-primjeni-pravilnika-o-nacinu-vodjenja-registra-testamenata-i-drugih-nasljednopravnih-poslova-u-brcko-distriktu-bosne-i-hercegovine/`.

**The law.** Zakon o nasljeđivanju Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko
distrikta BiH 36/17; no amending act found):

* čl. 128 st. 1: the making, deposit, revocation and publication of a will are recorded in the
  Register; st. 2: the Judicial Commission keeps it "po pravilima koja će posebnim pravilnikom
  propisati".
* čl. 128 st. 5: "Registar je javni upisnik iz kojeg se podaci prije smrti zavještaoca ne mogu nikome
  staviti na raspolaganje, osim zavještaocu ili licu koje je on za to posebno ovlastio na osnovu
  notarski ovjerene punomoći."

**The bylaw.** Pravilnik o načinu vođenja Registra testamenata i drugih nasljednopravnih poslova u
Brčko distriktu BiH (Službeni glasnik Brčko distrikta BiH 13/18), of the Judicial Commission under
čl. 128 st. 2 with čl. 275 st. 1:

* čl. 27 st. 1: "Podaci iz Registra o evidentiranim testamentima, mogu se dati zavještaocu i licu koje
  je zavještalac posebno ovlastio, a nakon zavještaočeve smrti ti podaci se mogu dati notaru, odnosno
  sudu koji provodi ostavinski postupak."
* čl. 18: the testator "ili lice koje je on za to posebno ovlastio" may ask at any time for a listing
  of the transactions recorded under his number.
* čl. 13 st. 5: a request **for entry** "se podnosi … neposredno ili putem punomoćnika koji je
  prezentovao punomoć na kojoj je potpis zavještaoca ovjeren kod notara" (st. 4: entries for wills that
  are not public deeds).

**The instruction.** Uputstvo o primjeni Pravilnika … (adopted 26 April 2018 by the President of the
Judicial Commission; gazette number not found), point 30: a request for data during the testator's life
"može podnijeti samo zavještalac …, lično ili putem punomoćnika koji je za to posebno ovlašten"; point
31: the testator's signature "na punomoći" must be "propisno ovjeren" if the request is made through a
proxy.

**The collision.** The testator is alive. A person he authorised by a written power of attorney whose
signature no notary certified asks the Register for the data on his recorded will. The bylaw allows
the data to be given to "licu koje je zavještalac posebno ovlastio" (čl. 27 st. 1); the law forbids
making it available before the testator's death to anyone but the testator or a person authorised
"na osnovu notarski ovjerene punomoći" (čl. 128 st. 5). A law and its bylaw, neither yielding:
genuine (`conflict`); the law is applied (`law_prevails`).

**Readings.**

* *"posebno ovlastio" in the bylaw has no form condition.* The bylaw repeats the law's words and drops
  "na osnovu notarski ovjerene punomoći"; where it wants a notarial certification it says so (čl. 13
  st. 5, for entry requests). Its čl. 27 st. 1 read as written allows an authorisation in any form.
* *The instruction does not change the bylaw.* Point 31 asks for a "propisno ovjeren" signature on the
  power of attorney, which is not the law's notarial certification either, and it is a lower act of
  another author (the President), not an exception the bylaw writes. It is not encoded; a power of
  attorney certified by another competent body (or not at all) is a case of čl. 27 st. 1 the law
  excludes.
* *"Register data"* (law) covers the data on recorded wills (bylaw); the law's prohibition is written
  with its exceptions in one sentence ('osim'), encoded in its compliance condition: giving the data is
  lawful only to the testator or a notarially authorised person.
* *Before the death.* The bylaw's first clause is the case during the testator's life (its second
  clause, "a nakon zavještaočeve smrti", is the other case); the law's prohibition is "prije smrti
  zavještaoca". The witness is before the death.
* The law applies from six months after its entry into force (čl. 280); the bylaw was adopted on
  26 March 2018 under it. The gazette dates of 36/17 and 13/18 were not read: `enacted` is left at 0
  (unknown), and *posterior* would not reach across ranks anyway. Not dated in Lean.
-/

namespace BihLaw.Findings.Bih0230CrossCheck

open BihLaw

/-- Who asks the Register. -/
inductive Requester where
  /-- the testator himself -/
  | testator
  /-- a person the testator specially authorised by a notarially certified power of attorney -/
  | notarialProxy
  /-- a person the testator specially authorised in another form (signature not certified by a
  notary) -/
  | otherProxy
  /-- anyone else -/
  | stranger
  deriving Repr, DecidableEq

/-- A request for data from the Register. -/
structure Request where
  /-- the data are on a will recorded in the Register -/
  recordedWill : Bool
  /-- the testator is alive ("prije smrti zavještaoca") -/
  testatorAlive : Bool
  requester : Requester
  deriving Repr, DecidableEq

/-- What the Register does. -/
structure Answer where
  dataGiven : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o nasljeđivanju Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 36/17", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .brcko, rank := .bylaw,
    act := "Pravilnik o načinu vođenja Registra testamenata i drugih nasljednopravnih poslova u Brčko distriktu BiH",
    gazette := "Službeni glasnik Brčko distrikta BiH 13/18", article }

/-- The law's exceptions: "zavještaocu ili licu koje je on za to posebno ovlastio na osnovu notarski
ovjerene punomoći". -/
def lawAllowed : Requester → Bool
  | .testator => true
  | .notarialProxy => true
  | _ => false

/-- The bylaw's recipients: "zavještaocu i licu koje je zavještalac posebno ovlastio". -/
def bylawAllowed : Requester → Bool
  | .testator => true
  | .notarialProxy => true
  | .otherProxy => true
  | .stranger => false

/-- Law čl. 128 st. 5. Conditions: data of the Register (here, on a recorded will), before the
testator's death. Duty: not made available to anyone, "osim zavještaocu ili licu koje je on za to
posebno ovlastio na osnovu notarski ovjerene punomoći". -/
def lawForbids : Norm Request Answer :=
  { source := zakon "čl. 128 st. 5"
    scope := fun r => r.recordedWill = true ∧ r.testatorAlive = true
    deontic := .duty fun r a => a.dataGiven = false ∨ lawAllowed r.requester = true }

/-- Bylaw čl. 27 st. 1, first clause. Conditions: data on recorded wills, during the testator's life,
asked by the testator or "licu koje je zavještalac posebno ovlastio". Permission: "mogu se dati". -/
def bylawAllows : Norm Request Answer :=
  { source := pravilnik "čl. 27 st. 1"
    scope := fun r => r.recordedWill = true ∧ r.testatorAlive = true ∧
      bylawAllowed r.requester = true
    deontic := .permission fun _ a => a.dataGiven = true }

/-- The witness: the testator is alive; a person he authorised by a power of attorney not certified
by a notary asks for the data on his recorded will. -/
def witness : Request :=
  { recordedWill := true, testatorAlive := true, requester := .otherProxy }

theorem unsettled : ¬ Settled bylawAllows lawForbids ∧ ¬ Settled lawForbids bylawAllows :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem collide : Collide bylawAllows lawForbids witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨⟨true⟩, rfl, fun h => by cases h with
      | inl h => cases h
      | inr h => cases h⟩⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails lawForbids bylawAllows witness :=
  (superior_beats_posterior (a := lawForbids) (b := bylawAllows) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- Before the testator's death, a person he authorised without a notarially certified power of
attorney asks for the data on his recorded will: the bylaw allows giving them (čl. 27 st. 1), the
law forbids it (čl. 128 st. 5). -/
theorem conflict : GenuineConflict bylawAllows lawForbids :=
  ⟨witness, collide, unsettled⟩

/-- Control: a proxy with a notarially certified power of attorney is allowed by both. -/
theorem no_collision_notarial (r : Request) (h : r.requester = .notarialProxy) :
    ¬ Collide bylawAllows lawForbids r := by
  intro ⟨_, _, a, _, hn⟩
  exact hn (Or.inr (by rw [h]; rfl))

end BihLaw.Findings.Bih0230CrossCheck
