import BihLaw.Defeasible

/-!
# BIH-3805: a resident of the Brčko Distrikt who has already changed entity citizenship once: no second change (Brčko law čl. 4 st. 4) vs a change on request (Zakon o državljanstvu BiH čl. 30 st. 1)

Formalized in MH-2481. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "BL": Zakon Brčko distrikta
Bosne i Hercegovine o izboru i promjeni entitetskog državljanstva (Službeni glasnik Brčko distrikta BiH 32/09).

**The reading**, the same as for BIH-2336 and BIH-3138. SL čl. 30 st. 1 leaves a resident of Brčko the entity citizenship held 'osim ako na svoj zahtjev ne
promijeni svoje entitetsko državljanstvo': the only condition named for the change is the holder's request; no number of times is set and no article leaves one
to the laws below.

**The reading not taken.** St. 1 only mentions that a change is possible and leaves its conditions to other laws. For it: st. 1 says 'ostaje … osim ako', where
st. 2 says 'ima pravo da izabere'; the Statut of the Distrikt čl. 12 st. 3 has the right to change regulated 'zakonima Bosne i Hercegovine, entiteta i Distrikta'.
The limit then stands (`no_collision_if_left_to_other_laws`).

BL counts changes only: a first choice (čl. 3) is not a change and does not use up the right. A change after a move to an entity is not made 'po osnovu
prebivališta u Distriktu' and is not counted either.

**Priority.** Different legal orders. BL čl. 1 st. 3 ('Ovaj zakon mora biti u skladu sa Zakonom o državljanstvu Bosne i Hercegovine i zakonima o
državljanstvu entiteta') says what the Brčko law must be, in the words SL čl. 1 st. 2 uses for the entity laws. It does not say that a rule of BL is not
applied where SL has another one, so no `yields` is set. If it were read so, SL would prevail: `settled_if_brcko_yields`.
-/

namespace BihLaw.Findings.Bih3805

open BihLaw

inductive Entity where
  | federation
  | republikaSrpska
  deriving DecidableEq, Repr

/-- A citizen of BiH and a request to change entity citizenship. -/
structure Applicant where
  citizenOfBiH : Bool
  /-- registered residence in the Brčko Distrikt -/
  residesInBrcko : Bool
  /-- `none`: 'nema izjavljeno entitetsko državljanstvo' -/
  citizenship : Option Entity
  /-- The person's own request to change it to that of the other entity. -/
  requested : Bool
  /-- Changes already made on the basis of residence in the Distrikt. -/
  changes : Nat
  deriving DecidableEq, Repr

/-- What becomes of the request. -/
inductive Outcome where
  | changed
  | refused
  deriving DecidableEq, Repr

/-- State law on citizenship ("SL"). -/
def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article := article }

/-- Brčko law on choice and change of entity citizenship ("BL"). -/
def brckoSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon Brčko distrikta Bosne i Hercegovine o izboru i promjeni entitetskog državljanstva",
    gazette := "Službeni glasnik Brčko distrikta BiH 32/09", article := article }

/-- BL čl. 4 st. 4: 'Pravo stanovnika Distrikta da promijeni svoje entitetsko državljanstvo može se ostvariti samo jednom po osnovu prebivališta u Distriktu.'
Conditions: a citizen of BiH residing in the Distrikt (čl. 1 st. 1), with an entity citizenship (čl. 4 st. 1), asking for a change (st. 2), who has already changed once
on that basis. Compliant: no change. -/
def onlyOnce : Norm Applicant Outcome :=
  { source := brckoSource "čl. 4 st. 4"
    scope := fun s => s.citizenOfBiH = true ∧ s.residesInBrcko = true ∧ s.citizenship.isSome = true ∧ s.requested = true ∧ 1 ≤ s.changes
    deontic := .duty fun _ o => o = .refused }

/-- SL čl. 30 st. 1: 'Državljanin Bosne i Hercegovine koji ima prijavljeno prebivalište u Brčko Distriktu Bosne i Hercegovine, a koji ima državljanstvo jednog od
entiteta, ostaje državljanin tog entiteta, osim ako na svoj zahtjev ne promijeni svoje entitetsko državljanstvo.' Allowed: the change, in the situations of `open_`. -/
def onRequestWith (open_ : Applicant → Prop) : Norm Applicant Outcome :=
  { source := stateSource "čl. 30 st. 1"
    scope := fun s => s.citizenOfBiH = true ∧ s.residesInBrcko = true ∧ s.citizenship.isSome = true ∧ s.requested = true
    deontic := .permission fun s o => o = .changed ∧ open_ s }

/-- As written: no condition but the request. -/
def onRequest : Norm Applicant Outcome := onRequestWith fun _ => True

/-- The witness in words: a woman registered in Brčko, a citizen of the Federation, changed to Republika Srpska while living there, and now, still in Brčko, asks for the
citizenship of the Federation again. SL lets her change on her request; BL allows no second change. Both articles speak of a resident of Brčko with an entity citizenship. -/
theorem conflict : GenuineConflict onRequest onlyOnce :=
  ⟨⟨true, true, some .republikaSrpska, true, 1⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Nat.le_refl 1⟩,
      .changed, ⟨rfl, trivial⟩, fun h => Outcome.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Control: the first change collides with nothing, also after an earlier choice. -/
theorem no_collision_first {s : Applicant} (h : s.changes = 0) : ¬ Collide onRequest onlyOnce s := by
  intro hc
  have h1 : 1 ≤ s.changes := hc.2.1.1.2.2.2.2
  omega

/-- Control, the reading not taken: if SL leaves the conditions of the change to other laws, it allows only what BL čl. 4 st. 4 leaves open. -/
theorem no_collision_if_left_to_other_laws (s : Applicant) : ¬ Collide (onRequestWith fun s => s.changes = 0) onlyOnce s := by
  intro ⟨_, hb, _, ⟨_, h0⟩, _⟩
  have h1 : 1 ≤ s.changes := hb.1.2.2.2.2
  have h0' : s.changes = 0 := h0
  omega

/-- Control, a reading not taken: if BL čl. 1 st. 3 made each rule of BL give way to SL, the pair would be settled for SL. -/
theorem settled_if_brcko_yields : Settled onRequest { onlyOnce with yields := fun src => src.jurisdiction = .state } := by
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

end BihLaw.Findings.Bih3805
