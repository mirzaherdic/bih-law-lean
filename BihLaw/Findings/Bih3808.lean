import BihLaw.Defeasible

/-!
# BIH-3808: a child over 14, born abroad, whose parents of different entity citizenships agree: the agreed citizenship only with its own consent (Brčko law čl. 6 st. 2) vs as the parents agreed (Zakon o državljanstvu BiH čl. 28 st. 2 tač. b)

Formalized in MH-2481. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "BL": Zakon Brčko distrikta
Bosne i Hercegovine o izboru i promjeni entitetskog državljanstva (Službeni glasnik Brčko distrikta BiH 32/09).

* SL čl. 28 st. 2: 'Ako roditelji ili usvojitelji imaju državljanstva različitih entiteta, dijete će: … b) ako je rođeno u inostranstvu, dijete će: 1) steći državljanstvo entiteta kako je to
  dogovoreno među roditeljima'.
* BL čl. 6 st. 2: 'Ako roditelji ili usvojitelji imaju različito entitetsko državljanstvo, dijete stiče entitetsko državljanstvo prema dogovoru roditelja ili usvojitelja, s tim da je potreban
  pristanak djeteta ukoliko je dijete starije od 14 godina života.'

**When a child over 14 falls under both.** (1) By descent: a child born abroad whose birth is entered only later; the parents agree then. SL speaks of 'roditelji' and sets no time for the agreement.
(2) By full adoption (SL čl. 8: under 18). The family laws in BiH allow a full adoption only up to the age of ten (FBiH čl. 101, RS čl. 180, Brčko čl. 86 st. 1), so
this is in practice an adoption made abroad; and 'među roditeljima' must then cover adopters, as the opening words of st. 2 do. `conflict` uses (1), `conflict_adopted` (2).

**The reading taken.** 'Dijete će … steći' as the parents agreed: the agreement is enough. SL asks for the consent of a child over 14 where it wants it (čl. 11 st. 2, 12 st. 3, 19 st. 2, 22 st. 2), and not here.
**The reading not taken.** SL leaves the consent open and BL adds it: `no_collision_if_consent_left_open`.

The pair does not rest on the premise that a person has one entity citizenship only: SL requires the agreed one, BL withholds it.

**Priority.** Different legal orders. BL čl. 1 st. 3 ('Ovaj zakon mora biti u skladu sa Zakonom o državljanstvu Bosne i Hercegovine i zakonima o
državljanstvu entiteta') says what the Brčko law must be, in the words SL čl. 1 st. 2 uses for the entity laws. It does not say that a rule of BL is not
applied where SL has another one, so no `yields` is set. If it were read so, SL would prevail: `settled_if_brcko_yields`.
-/

namespace BihLaw.Findings.Bih3808

open BihLaw

inductive Entity where
  | federation
  | republikaSrpska
  deriving DecidableEq, Repr

/-- How the child acquires the citizenship of BiH. -/
inductive Acquisition where
  | descent
  | fullAdoption
  deriving DecidableEq, Repr

/-- A child of two parents (adopters) of whom one is a citizen of the Federation, the other of Republika Srpska, when its entity citizenship is entered. -/
structure Child where
  acquisition : Acquisition
  residesInBrcko : Bool
  bornAbroad : Bool
  /-- The entity citizenship the parents agreed on; `none`: no agreement. -/
  agreement : Option Entity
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


/-- State law on citizenship ("SL"). -/
def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article := article }

/-- Brčko law on choice and change of entity citizenship ("BL"). -/
def brckoSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon Brčko distrikta Bosne i Hercegovine o izboru i promjeni entitetskog državljanstva",
    gazette := "Službeni glasnik Brčko distrikta BiH 32/09", article := article }

/-- SL čl. 28 st. 2 tač. b, 1) (quoted above). Conditions: different entities (the type); born abroad; an agreement. Required: the agreed citizenship, in the situations of `settles`. -/
def stateRule (settles : Child → Prop) : Norm Child Holding :=
  { source := stateSource "čl. 28 st. 2 tač. b"
    scope := fun s => s.bornAbroad = true ∧ s.agreement.isSome = true
    deontic := .duty fun s c => ∀ e, s.agreement = some e → settles s → atLeast e c }

/-- The reading taken: the agreement is enough. -/
def stateNorm : Norm Child Holding := stateRule fun _ => True

/-- BL čl. 6 st. 2, second half (quoted above). Conditions: different entities (the type); residence in the Distrikt (čl. 1 st. 1); an agreement; the child is over 14 and does not consent.
Compliant: the child does not have the agreed citizenship. -/
def consentNorm : Norm Child Holding :=
  { source := brckoSource "čl. 6 st. 2"
    scope := fun s => s.residesInBrcko = true ∧ s.agreement.isSome = true ∧ s.over14 = true ∧ s.consents = false
    deontic := .duty fun s c => ∀ e, s.agreement = some e → ¬ atLeast e c }

theorem genuine_for (a : Acquisition) : GenuineConflict stateNorm consentNorm :=
  ⟨⟨a, true, true, some .federation, true, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
      fun _ ⟨h1, h2⟩ => h2 .federation rfl (h1 .federation rfl trivial)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The witness in words: a girl of 15 was born in Vienna to a citizen of the Federation and a citizen of Republika Srpska; her birth was never entered in BiH. The family now lives in Brčko and asks for the
entry. The parents agree on the Federation; she refuses. By SL she has the citizenship they agreed on; by BL she does not acquire it without her consent. -/
theorem conflict : GenuineConflict stateNorm consentNorm := genuine_for .descent

/-- The same for a girl of 15 born abroad and fully adopted there by such a couple from Brčko. -/
theorem conflict_adopted : GenuineConflict stateNorm consentNorm := genuine_for .fullAdoption

/-- Control: with the child's consent, or up to 14, nothing collides. -/
theorem no_collision_with_consent (s : Child) (h : s.consents = true ∨ s.over14 = false) : ¬ Collide stateNorm consentNorm s := by
  intro hc
  have ho := hc.2.1.1.2.2
  cases h with
  | inl h => exact Bool.noConfusion (h.symm.trans ho.2)
  | inr h => exact Bool.noConfusion (h.symm.trans ho.1)

/-- Control, the reading not taken: if SL decides only between the parents and leaves open whether an older child must consent, nothing collides. -/
theorem no_collision_if_consent_left_open (s : Child) :
    ¬ Collide (stateRule fun s => s.over14 = true → s.consents = true) consentNorm s := by
  intro ⟨_, hb, hc⟩
  have ho := hb.1.2.2
  refine hc ⟨false, false⟩ ⟨fun e _ h => Bool.noConfusion (ho.2.symm.trans (h ho.1)), fun e _ h => ?_⟩
  cases e <;> exact Bool.noConfusion h

/-- Control, a reading not taken: if BL čl. 1 st. 3 made each rule of BL give way to SL, the pair would be settled for SL. -/
theorem settled_if_brcko_yields : Settled stateNorm { consentNorm with yields := fun src => src.jurisdiction = .state } := by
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

end BihLaw.Findings.Bih3808
