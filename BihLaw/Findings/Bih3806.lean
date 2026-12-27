import BihLaw.Defeasible

/-!
# BIH-3806: a child of parents from Brčko with different entity citizenships, born in one of the entities: the citizenship the parents agree on (Brčko law čl. 6 st. 2) vs that of the entity of birth (Zakon o državljanstvu BiH čl. 28 st. 2 tač. a)

Formalized in MH-2481. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "BL": Zakon Brčko distrikta
Bosne i Hercegovine o izboru i promjeni entitetskog državljanstva (Službeni glasnik Brčko distrikta BiH 32/09).

* SL čl. 28 st. 2: 'Ako roditelji ili usvojitelji imaju državljanstva različitih entiteta, dijete će: a) steći državljanstvo entiteta u kojem je rođeno, i b) ako je rođeno u
  inostranstvu, dijete će: 1) steći državljanstvo entiteta kako je to dogovoreno među roditeljima, ili 2) ako dogovor nije postignut …'. An agreement counts only for a birth abroad.
* BL čl. 6 st. 2 and 3 name no place of birth.

**Whom BL čl. 6 reaches.** By čl. 1 st. 1 the law is for citizens of BiH residing in the Distrikt; čl. 6 itself names no residence. It is read here as reaching a child who, like its
parents, resides in Brčko, wherever it was born.

**The reading not taken.** SL has no rule for a child of such parents born in the Distrikt itself (BIH-2338). If čl. 6 were read, for the sake of čl. 1 st. 3, as speaking
only where SL is silent, nothing would collide (`no_collision_if_only_fills_gap`); but čl. 6 has no such words, and st. 3 with 'upisao dijete' follows the SL rule for births abroad.

**One entity citizenship.** SL čl. 25: citizens under čl. 6 to 8 'već imaju državljanstvo **jednog** od entiteta'; čl. 29: after a move 'državljanstvo
entiteta se također **mijenja**'; BL čl. 4 st. 1 speaks of one too. No article says outright that a person cannot have both. If both could be held, the
two rules would add up: `no_collision_if_both_can_be_held`.

**Priority.** Different legal orders. BL čl. 1 st. 3 ('Ovaj zakon mora biti u skladu sa Zakonom o državljanstvu Bosne i Hercegovine i zakonima o
državljanstvu entiteta') says what the Brčko law must be, in the words SL čl. 1 st. 2 uses for the entity laws. It does not say that a rule of BL is not
applied where SL has another one, so no `yields` is set. If it were read so, SL would prevail: `settled_if_brcko_yields`.
-/

namespace BihLaw.Findings.Bih3806

open BihLaw

inductive Entity where
  | federation
  | republikaSrpska
  deriving DecidableEq, Repr

inductive Birthplace where
  | inEntity (e : Entity)
  | brcko
  | abroad
  deriving DecidableEq, Repr

/-- A child, a citizen of BiH by descent or full adoption (SL čl. 6, 8), of two parents (adopters) of whom one is a citizen of the Federation, the other of Republika Srpska. -/
structure Child where
  residesInBrcko : Bool
  birthplace : Birthplace
  /-- The entity citizenship the parents agreed on; `none`: no agreement. -/
  agreement : Option Entity
  /-- The entity citizenship of the parent who first entered the child or first applied for the entry. -/
  firstToAct : Option Entity
  over14 : Bool
  consents : Bool
  deriving Repr

/-- Which entity citizenships the child has, as the authorities treat and enter it. Kept apart, so that the premise that a person has only one is visible. -/
structure Holding where
  federation : Bool
  republikaSrpska : Bool
  deriving DecidableEq, Repr

/-- At least the citizenship of the given entity. -/
def atLeast : Entity → Holding → Prop
  | .federation, c => c.federation = true
  | .republikaSrpska, c => c.republikaSrpska = true

/-- Only the citizenship of the given entity. -/
def only : Entity → Holding
  | .federation => ⟨true, false⟩
  | .republikaSrpska => ⟨false, true⟩

theorem atLeast_only (e : Entity) : atLeast e (only e) := by cases e <;> rfl

/-- State law on citizenship ("SL"). -/
def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article := article }

/-- Brčko law on choice and change of entity citizenship ("BL"). -/
def brckoSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon Brčko distrikta Bosne i Hercegovine o izboru i promjeni entitetskog državljanstva",
    gazette := "Službeni glasnik Brčko distrikta BiH 32/09", article := article }

/-- SL čl. 28 st. 2 tač. a (quoted above), with `content` what it requires. Conditions: parents of different entities (the type); born in an entity. -/
def stateRule (content : Entity → Holding → Prop) : Norm Child Holding :=
  { source := stateSource "čl. 28 st. 2 tač. a"
    scope := fun s => ∃ e, s.birthplace = .inEntity e
    deontic := .duty fun s c => ∀ e, s.birthplace = .inEntity e → content e c }

/-- The reading taken: that entity's citizenship, and one only (čl. 25). -/
def stateNorm : Norm Child Holding := stateRule fun e c => c = only e

/-- BL čl. 6 st. 2: 'Ako roditelji ili usvojitelji imaju različito entitetsko državljanstvo, dijete stiče entitetsko državljanstvo prema dogovoru roditelja ili usvojitelja, s tim da je
potreban pristanak djeteta ukoliko je dijete starije od 14 godina života.' Conditions: different entities (the type); residence in the Distrikt (čl. 1 st. 1); an agreement; over 14, the
child's consent; and `reach`, true on the reading taken. Compliant: the child has the agreed citizenship. -/
def agreementRule (reach : Child → Prop) : Norm Child Holding :=
  { source := brckoSource "čl. 6 st. 2"
    scope := fun s => s.residesInBrcko = true ∧ s.agreement.isSome = true ∧ (s.over14 = true → s.consents = true) ∧ reach s
    deontic := .duty fun s c => ∀ e, s.agreement = some e → atLeast e c }

def agreementNorm : Norm Child Holding := agreementRule fun _ => True

/-- BL čl. 6 st. 3: 'Ako roditelji ili usvojitelji ne mogu da postignu dogovor, dijete stiče entitetsko državljanstvo roditelja ili usvojitelja koji je prvi upisao dijete ili je prvi
podnio zahtjev za upis.' -/
def firstToActNorm : Norm Child Holding :=
  { source := brckoSource "čl. 6 st. 3"
    scope := fun s => s.residesInBrcko = true ∧ s.agreement = none ∧ s.firstToAct.isSome = true
    deontic := .duty fun s c => ∀ e, s.firstToAct = some e → atLeast e c }

/-- The witness in words: the parents live in Brčko, the mother a citizen of the Federation, the father of Republika Srpska. The child is born in the hospital in Tuzla and lives
with them. They agree on Republika Srpska. By SL the child has the citizenship of the Federation, where it was born; by BL that of Republika Srpska. -/
theorem conflict : GenuineConflict stateNorm agreementNorm := by
  refine ⟨⟨true, .inEntity .federation, some .republikaSrpska, some .republikaSrpska, false, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨.federation, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun h => Bool.noConfusion h, trivial⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩
  intro c ⟨h1, h2⟩
  have h1' := h1 .federation rfl
  subst h1'
  exact Bool.noConfusion (h2 .republikaSrpska rfl)

/-- The same child where the parents do not agree and the father had it entered: BL čl. 6 st. 3 gives it his citizenship, SL still that of the Federation. -/
theorem conflict_without_agreement : GenuineConflict stateNorm firstToActNorm := by
  refine ⟨⟨true, .inEntity .federation, none, some .republikaSrpska, false, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨.federation, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩
  intro c ⟨h1, h2⟩
  have h1' := h1 .federation rfl
  subst h1'
  exact Bool.noConfusion (h2 .republikaSrpska rfl)

/-- Control: if the parents agree on the entity of birth, the two rules agree. -/
theorem no_collision_if_agreed_on_birthplace (s : Child) (e : Entity) (hb : s.birthplace = .inEntity e) (ha : s.agreement = some e) :
    ¬ Collide stateNorm agreementNorm s := by
  intro ⟨_, _, hc⟩
  refine hc (only e) ⟨fun e' he => ?_, fun e' he => ?_⟩
  · cases Birthplace.inEntity.inj (hb.symm.trans he); rfl
  · cases Option.some.inj (ha.symm.trans he); exact atLeast_only e

/-- Control: a child born in the Distrikt or abroad does not fall under tač. a. -/
theorem no_collision_if_not_born_in_entity (s : Child) (h : ∀ e, s.birthplace ≠ .inEntity e) : ¬ Collide stateNorm agreementNorm s :=
  fun hc => hc.1.1.elim h

/-- Control, a reading not taken: if BL čl. 6 only fills the gap SL leaves for a birth in the Distrikt, nothing collides. -/
theorem no_collision_if_only_fills_gap (s : Child) : ¬ Collide stateNorm (agreementRule fun s => s.birthplace = .brcko) s := by
  intro hc
  obtain ⟨e, he⟩ := hc.1.1
  exact Birthplace.noConfusion (he.symm.trans hc.2.1.1.2.2.2)

/-- Control, a reading not taken: if a person could have both entity citizenships, nothing would collide. -/
theorem no_collision_if_both_can_be_held (s : Child) : ¬ Collide (stateRule atLeast) agreementNorm s :=
  fun h => h.2.2 ⟨true, true⟩ ⟨fun e _ => by cases e <;> rfl, fun e _ => by cases e <;> rfl⟩

/-- Control, a reading not taken: if BL čl. 1 st. 3 made each rule of BL give way to SL, the pair would be settled for SL. -/
theorem settled_if_brcko_yields : Settled stateNorm { agreementNorm with yields := fun src => src.jurisdiction = .state } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, fun β hp => ?_⟩
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih3806
