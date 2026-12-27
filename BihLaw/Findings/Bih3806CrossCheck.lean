import BihLaw.Defeasible

/-!
# BIH-3806, second formalization (MH-2566)

Written from the claim and the articles alone (docs/method/cross-check.md), without the first module or the finding's explanation.

Čl. 28 st. 2 of the state law and čl. 6 st. 2 and 3 of the Brčko law fix the entity citizenship of the same child: one who acquires
citizenship of BiH by descent or adoption (st. 1 of each) from parents or adopters with different entity citizenships. The Brčko law is
for residents of the District (čl. 1); the state law is for every child. The state law looks at the birth: born in an entity, the child has
that entity's citizenship (tač. a); the parents' agreement counts only for a birth abroad (tač. b). The Brčko law never asks where the
child was born. A birth in the District itself does not collide, as tač. a then names no entity.

**Priority.** The norms are of two legal orders, so *specialis* and *posterior* do not reach. The Brčko law must agree with the state law
(its čl. 1 st. 3: "Ovaj zakon mora biti u skladu sa Zakonom o državljanstvu Bosne i Hercegovine i zakonima o državljanstvu entiteta"; Statut
čl. 1 st. 4: "Zakoni i odluke svih vlasti Distrikta moraju biti u skladu s važećim zakonima i odlukama institucija Bosne i Hercegovine").
That is an order to whoever makes the District's laws, no clause 'ako nije drugačije određeno': it puts the state norm above
(`outranks`) and does not settle the pair.
-/

namespace BihLaw.Findings.Bih3806CrossCheck

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article }

def brckoLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon Brčko distrikta Bosne i Hercegovine o izboru i promjeni entitetskog državljanstva"
    gazette := "Službeni glasnik Brčko distrikta BiH 32/09"
    article }

/-- The two entities (state law čl. 2 st. 1). -/
inductive Entitet where
  | federacija
  | republikaSrpska
  deriving Repr, DecidableEq

/-- Where the child was born. Brčko District belongs to neither entity alone, so it is a place of its own. -/
inductive MjestoRodjenja where
  | uEntitetu (e : Entitet)
  | uDistriktu
  | uInostranstvu
  deriving Repr, DecidableEq

inductive Roditelj where
  | majka
  | otac
  deriving Repr, DecidableEq

structure Situation where
  /-- The child acquires citizenship of BiH by descent (state law čl. 6). -/
  porijeklom : Bool
  /-- The child, under 18, acquires it by full adoption (čl. 8). -/
  potpunoUsvojeno : Bool
  /-- The family lives in the District: the law is for its residents (čl. 1 st. 1, 2). -/
  prebivalisteUDistriktu : Bool
  /-- Entity citizenship of the mother or female adopter. -/
  majka : Entitet
  /-- Entity citizenship of the father or male adopter. -/
  otac : Entitet
  rodjeno : MjestoRodjenja
  /-- What the parents agreed on; `none`: they cannot agree. -/
  dogovor : Option Entitet
  /-- Age in completed years. -/
  godine : Nat
  /-- The child consents (needed over 14). -/
  pristanak : Bool
  /-- The parent who first entered the child. -/
  prviUpisao : Roditelj
  /-- The parent who first applied for the entry. -/
  prviPodnioZahtjev : Roditelj
  deriving Repr, DecidableEq

def Situation.drzavljanstvo (s : Situation) : Roditelj → Entitet
  | .majka => s.majka
  | .otac => s.otac

/-- Both laws: the child acquires citizenship of BiH by descent or adoption, and the parents' entity citizenships differ. -/
def Situation.razlicitiEntiteti (s : Situation) : Prop :=
  (s.porijeklom = true ∨ s.potpunoUsvojeno = true) ∧ s.majka ≠ s.otac

/-- State law čl. 28 st. 2 tač. a: "Ako roditelji ili usvojitelji imaju državljanstva različitih entiteta, dijete će: a) steći
državljanstvo entiteta u kojem je rođeno". The conduct is the entity citizenship given to the child. -/
def entityOfBirth : Norm Situation Entitet :=
  { source := stateLaw "čl. 28 st. 2 tač. a"
    scope := fun s => s.razlicitiEntiteti ∧ ∃ e, s.rodjeno = .uEntitetu e
    outranks := fun src => src.jurisdiction = .brcko ∧ src.rank = .law
    deontic := .duty fun s c => s.rodjeno = .uEntitetu c }

/-- Brčko law čl. 6 st. 2: "Ako roditelji ili usvojitelji imaju različito entitetsko državljanstvo, dijete stiče entitetsko državljanstvo
prema dogovoru roditelja ili usvojitelja, s tim da je potreban pristanak djeteta ukoliko je dijete starije od 14 godina života." -/
def asAgreed : Norm Situation Entitet :=
  { source := brckoLaw "čl. 6 st. 2"
    scope := fun s => s.prebivalisteUDistriktu = true ∧ s.razlicitiEntiteti ∧ s.dogovor ≠ none ∧ (14 < s.godine → s.pristanak = true)
    deontic := .duty fun s c => s.dogovor = some c }

/-- Brčko law čl. 6 st. 3: "Ako roditelji ili usvojitelji ne mogu da postignu dogovor, dijete stiče entitetsko državljanstvo roditelja ili
usvojitelja koji je prvi upisao dijete ili je prvi podnio zahtjev za upis." Either parent is accepted where the two are not the same. -/
def firstToEnter : Norm Situation Entitet :=
  { source := brckoLaw "čl. 6 st. 3"
    scope := fun s => s.prebivalisteUDistriktu = true ∧ s.razlicitiEntiteti ∧ s.dogovor = none
    deontic := .duty fun s c => c = s.drzavljanstvo s.prviUpisao ∨ c = s.drzavljanstvo s.prviPodnioZahtjev }

/-- Parents from Brčko, the mother a citizen of the Federation, the father of the Republika Srpska; the child is born in the Republika
Srpska and they agree on the citizenship of the Federation. -/
def witness : Situation :=
  { porijeklom := true, potpunoUsvojeno := false, prebivalisteUDistriktu := true, majka := .federacija, otac := .republikaSrpska
    rodjeno := .uEntitetu .republikaSrpska, dogovor := some .federacija, godine := 0, pristanak := false
    prviUpisao := .majka, prviPodnioZahtjev := .majka }

theorem entityOfBirth_witness : entityOfBirth.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨⟨Or.inl rfl, by decide⟩, _, rfl⟩

theorem asAgreed_witness : asAgreed.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨Or.inl rfl, by decide⟩, by decide, fun h => absurd h (by decide)⟩

theorem clash : Deontic.Clash entityOfBirth.deontic asAgreed.deontic witness := by
  intro c ⟨h1, h2⟩
  have e1 : MjestoRodjenja.uEntitetu .republikaSrpska = .uEntitetu c := h1
  have e2 : some Entitet.federacija = some c := h2
  cases e1
  cases e2

/-- **The conflict.** In `witness` the state law gives the child the citizenship of the Republika Srpska, where it was born, and the Brčko
law that of the Federation, on which the parents agreed. -/
theorem conflict : GenuineConflict entityOfBirth asAgreed :=
  ⟨witness, ⟨entityOfBirth_witness, asAgreed_witness, clash⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same parents without an agreement; the mother was the first to apply and to enter the child. -/
def witnessNoAgreement : Situation := { witness with dogovor := none }

/-- **The conflict with st. 3.** Without an agreement the Brčko law follows the mother, the state law still the birth. -/
theorem conflict_no_agreement : GenuineConflict entityOfBirth firstToEnter := by
  refine ⟨witnessNoAgreement, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨Or.inl rfl, by decide⟩, _, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨Or.inl rfl, by decide⟩, rfl⟩, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have e1 : MjestoRodjenja.uEntitetu .republikaSrpska = .uEntitetu c := h1
  have e2 : c = Entitet.federacija ∨ c = Entitet.federacija := h2
  cases e1
  cases e2 <;> contradiction

/-- The state norm is the one to apply where they collide; that does not cure the District's norm. -/
theorem state_prevails : Prevails entityOfBirth asAgreed witness := by
  refine ⟨entityOfBirth_witness, asAgreed_witness, ⟨.superior, Or.inr (Or.inr ⟨rfl, rfl⟩), fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact nomatch (h.1 : Jurisdiction.brcko = .state)
  | posterior => exact nomatch (h.1 : Jurisdiction.brcko = .state)
  | superior =>
    rcases h.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact nomatch (h : Jurisdiction.brcko = .state)
    · exact nomatch (h : Jurisdiction.brcko = .state)
    · exact h
  | express =>
    cases h with
    | inl h => exact h
    | inr h => exact h.1

/-- Control: a child born in the District or abroad is outside tač. a. -/
theorem no_collision_born_elsewhere (s : Situation) (h : s.rodjeno = .uDistriktu ∨ s.rodjeno = .uInostranstvu) :
    ¬ Collide entityOfBirth asAgreed s := by
  intro hc
  obtain ⟨e, he⟩ := hc.1.1.2
  cases h with
  | inl h => rw [h] at he; cases he
  | inr h => rw [h] at he; cases he

/-- Control: nothing collides where the parents agree on the entity of birth. -/
theorem no_collision_same_entity (s : Situation) (e : Entitet) (h : s.rodjeno = .uEntitetu e) (hd : s.dogovor = some e) :
    ¬ Collide entityOfBirth asAgreed s :=
  fun hc => hc.2.2 e ⟨h, hd⟩

end BihLaw.Findings.Bih3806CrossCheck
