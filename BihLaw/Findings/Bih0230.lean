import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0230: register data before the testator's death: only to the testator or to a person authorised 'na osnovu notarski ovjerene punomoći' (Brčko Zakon o nasljeđivanju čl. 128 st. 5) vs to the testator and any person he 'posebno ovlastio' (Pravilnik o Registru testamenata čl. 27 st. 1)

Zakon o nasljeđivanju Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 36/17, as adopted; no
amending act known) and the Judicial Commission's Pravilnik o načinu vođenja Registra testamenata i drugih
nasljednopravnih poslova u Brčko distriktu BiH (Službeni glasnik Brčko distrikta BiH 13/18), made under the law's čl. 128
st. 2 with čl. 275 st. 1 (its preamble), on this same text of the law. Formalized in MH-140.

Law čl. 128 st. 5: 'Registar je javni upisnik iz kojeg se podaci prije smrti zavještaoca ne mogu nikome staviti na
raspolaganje, osim zavještaocu ili licu koje je on za to posebno ovlastio na osnovu notarski ovjerene punomoći.'
St. 2: the Commission keeps the Register 'po pravilima koja će posebnim pravilnikom propisati'.

Rulebook čl. 27 st. 1: 'Podaci iz Registra o evidentiranim testamentima, mogu se dati zavještaocu i licu koje je
zavještalac posebno ovlastio, a nakon zavještaočeve smrti ti podaci se mogu dati notaru, odnosno sudu koji provodi
ostavinski postupak.' (čl. 18 lets the same person ask 'u svako vrijeme' for a list of everything registered under the
testator's number.)

Modelling choices.
* Situation: a request to the Judicial Commission for Register data, with the facts the texts test: the testator is
  alive; the data are on registered wills; the requester is the testator; the requester is a person the testator
  specially authorised for it; that authorisation is a notarially certified power of attorney.
* Conduct: whether the Commission makes the data available.
* The law is a prohibition before death with two exceptions written in the same sentence ('osim …'); they are part of
  its own conditions, not exceptions written elsewhere, so they are in `scope`.
* The rulebook's 'licu koje je zavještalac posebno ovlastio' asks for no form. In the same rulebook čl. 13 st. 5 spells
  out a notary-certified signature for a proxy who files an entry ('putem punomoćnika koji je prezentovao punomoć na
  kojoj je potpis zavještaoca ovjeren kod notara') and čl. 18 and 27 st. 1 leave it out, so the reading that the
  rulebook silently takes the law's form along is not followed. čl. 13 st. 1 ('Komunikacija sa Registrom je dozvoljena
  ovlaštenim korisnicima u skladu sa Zakonom o nasljeđivanju i ovim Pravilnikom') states that communication follows
  the law and the rulebook; it is not a clause by which čl. 27 gives way to the law where they differ ('ako zakonom
  nije drugačije određeno'), so `yields` is left at its default. A reader who takes it as such a clause would settle
  the pair by `express`; that is the finding's main doubt.
* The Judicial Commission's Uputstvo on applying the rulebook (adopted 26. 4. 2018) asks that the testator's signature
  on the power of attorney be 'propisno ovjeren' (points 31, 36), not that a notary certify it. It is another bylaw and
  does not change what čl. 27 st. 1 allows; the witness's power of attorney is not certified at all, so the Uputstvo
  would also refuse it in practice.
* Only the will case of čl. 27 st. 1 is modelled; inheritance contracts and waivers (st. 2, čl. 18 'ugovarač') are not
  named in the law's st. 5.
-/

namespace BihLaw.Findings.Bih0230

/-- A request to the Judicial Commission for data from the Register of wills. -/
structure Request where
  /-- The testator is alive ('prije smrti zavještaoca'). -/
  testatorAlive : Bool
  /-- The data asked for are data on registered wills ('Podaci iz Registra o evidentiranim testamentima'). -/
  aboutWills : Bool
  /-- The requester is the testator. -/
  byTestator : Bool
  /-- The requester is a person the testator specially authorised for it ('licu koje je on za to posebno ovlastio',
  'licu koje je zavještalac posebno ovlastio'). -/
  speciallyAuthorised : Bool
  /-- The authorisation is a notarially certified power of attorney ('na osnovu notarski ovjerene punomoći'). -/
  notarialPowerOfAttorney : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o nasljeđivanju Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 36/17", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .bylaw,
    act := "Pravilnik o načinu vođenja Registra testamenata i drugih nasljednopravnih poslova u Brčko distriktu BiH",
    gazette := "Službeni glasnik Brčko distrikta BiH 13/18", article }

/-- Law čl. 128 st. 5: "Registar je javni upisnik iz kojeg se podaci prije smrti zavještaoca ne mogu nikome staviti
na raspolaganje, osim zavještaocu ili licu koje je on za to posebno ovlastio na osnovu notarski ovjerene punomoći."

Conditions encoded: the testator is alive; the requester is neither the testator nor a person he specially authorised
by a notarially certified power of attorney (any Register data). Compliant: the data are not made available. -/
def lawForbids : Norm Request Bool :=
  { source := lawSource "čl. 128 st. 5"
    scope := fun r => r.testatorAlive = true ∧
      ¬ (r.byTestator = true ∨ (r.speciallyAuthorised = true ∧ r.notarialPowerOfAttorney = true))
    deontic := .duty fun _ give => give = false }

/-- Rulebook čl. 27 st. 1: "Podaci iz Registra o evidentiranim testamentima, mogu se dati zavještaocu i licu koje je
zavještalac posebno ovlastio, a nakon zavještaočeve smrti ti podaci se mogu dati notaru, odnosno sudu koji provodi
ostavinski postupak."

Conditions encoded (the first clause): data on registered wills; the requester is the testator or a person the
testator specially authorised, whatever the form of the authorisation. Allows: making the data available. -/
def rulebookAllows : Norm Request Bool :=
  { source := rulebookSource "čl. 27 st. 1"
    scope := fun r => r.aboutWills = true ∧ (r.byTestator = true ∨ r.speciallyAuthorised = true)
    deontic := .permission fun _ give => give = true }

/-- Witness: while the testator is alive, his son asks for the data on his father's registered wills, with a special
power of attorney his father signed whose signature no notary certified. -/
def witness : Request :=
  { testatorAlive := true, aboutWills := true, byTestator := false, speciallyAuthorised := true,
    notarialPowerOfAttorney := false }

theorem collide : Collide rulebookAllows lawForbids witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, ?_⟩,
    ⟨true, rfl, fun h => Bool.noConfusion h⟩⟩
  intro h
  cases h with
  | inl h => exact Bool.noConfusion h
  | inr h => exact Bool.noConfusion h.2

/-- The two collide exactly on requests about wills, while the testator lives, by a specially authorised person who is
not the testator and holds no notarially certified power of attorney. -/
theorem collide_iff (r : Request) :
    Collide rulebookAllows lawForbids r ↔
      r.testatorAlive = true ∧ r.aboutWills = true ∧ r.byTestator = false ∧ r.speciallyAuthorised = true ∧
        r.notarialPowerOfAttorney = false := by
  cases r with
  | mk a w t s n =>
    cases a <;> cases w <;> cases t <;> cases s <;> cases n <;>
      simp [Collide, Norm.applies, rulebookAllows, lawForbids, Deontic.Clash]

/-- The witness in words: while the testator is alive, his son asks the Judicial Commission for the data on his
father's registered wills and presents a special power of attorney his father signed, the signature not certified by a
notary. Rulebook čl. 27 st. 1 allows the Commission to give the data, the son being a person the testator 'posebno
ovlastio'. Law čl. 128 st. 5 forbids making Register data available before the testator's death to anyone but the
testator or a person authorised by a notarially certified power of attorney. The rulebook allows what the law forbids.
The rulebook is a bylaw of the law; neither yields to the other, and specialis and posterior do not reach across ranks:
the collision is genuine. -/
theorem conflict : GenuineConflict rulebookAllows lawForbids :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (r : Request) (ha : lawForbids.applies r) (hb : rulebookAllows.applies r) :
    Prevails lawForbids rulebookAllows r :=
  (superior_beats_posterior (a := lawForbids) (b := rulebookAllows) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

/-- Control: with a notarially certified power of attorney the law does not forbid, and nothing collides. -/
theorem no_collision_notarial (r : Request) (hs : r.speciallyAuthorised = true)
    (hn : r.notarialPowerOfAttorney = true) : ¬ Collide rulebookAllows lawForbids r :=
  fun ⟨_, ⟨⟨_, h⟩, _⟩, _⟩ => h (Or.inr ⟨hs, hn⟩)

end BihLaw.Findings.Bih0230
