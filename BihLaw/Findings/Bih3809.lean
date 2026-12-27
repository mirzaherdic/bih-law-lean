import BihLaw.Defeasible

/-!
# BIH-3809: a child who received entity citizenship by the parents' agreement or by the first application: a change only from the age of 18 (Brčko law čl. 6 st. 4) vs a change on request (Zakon o državljanstvu BiH čl. 30 st. 1)

Formalized in MH-2481. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "BL": Zakon Brčko distrikta
Bosne i Hercegovine o izboru i promjeni entitetskog državljanstva (Službeni glasnik Brčko distrikta BiH 32/09).

**Two readings the result rests on.**
1. BL čl. 6 st. 4 says from when the child 'može promijeniti svoje entitetsko državljanstvo': 'kada napuni 18 godina života', so not before. This is read *a contrario* from a permission. The other
   reading, that it only confirms a right of the adult and says nothing about a minor, leaves two permissions, and nothing collides (`no_collision_if_only_a_permission`); but every resident
   already has that right under čl. 4, so the paragraph would add nothing.
2. SL čl. 30 st. 1 asks for the holder's request ('na svoj zahtjev') and names no age. The request of a minor is made for it by its parents. If it were a request only an adult can make, nothing would collide
   (`no_collision_if_only_adults_request`).

As in BIH-3805, SL may also be read as leaving the conditions of the change to other laws; then nothing collides (`no_collision_if_left_to_other_laws`).

**Priority.** Different legal orders. BL čl. 1 st. 3 ('Ovaj zakon mora biti u skladu sa Zakonom o državljanstvu Bosne i Hercegovine i zakonima o
državljanstvu entiteta') says what the Brčko law must be, in the words SL čl. 1 st. 2 uses for the entity laws. It does not say that a rule of BL is not
applied where SL has another one, so no `yields` is set. If it were read so, SL would prevail: `settled_if_brcko_yields`.
-/

namespace BihLaw.Findings.Bih3809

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
  /-- The entity citizenship was acquired under BL čl. 6 st. 2 or 3 (parents of different entities: by agreement, or by the parent who acted first). -/
  byParents : Bool
  /-- Completed years. -/
  age : Nat
  /-- A request to change to the other entity, made by the holder or, for a minor, in its name by the parents. -/
  requested : Bool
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

/-- BL čl. 6 st. 4: 'Dijete iz stava 2 i stava 3 ovog člana može promijeniti svoje entitetsko državljanstvo kada napuni 18 godina života, osim u slučaju da je u međuvremenu izgubilo državljanstvo BiH u
skladu s odgovarajućim zakonima BiH.' Conditions: residence in the Distrikt (čl. 1 st. 1); still a citizen of BiH; a child of st. 2 or 3; under 18; a request. Compliant: no change. -/
def fromEighteen : Norm Applicant Outcome :=
  { source := brckoSource "čl. 6 st. 4"
    scope := fun s => s.citizenOfBiH = true ∧ s.residesInBrcko = true ∧ s.byParents = true ∧ s.age < 18 ∧ s.requested = true
    deontic := .duty fun _ o => o = .refused }

/-- SL čl. 30 st. 1: 'Državljanin Bosne i Hercegovine koji ima prijavljeno prebivalište u Brčko Distriktu Bosne i Hercegovine, a koji ima državljanstvo jednog od entiteta, ostaje državljanin tog
entiteta, osim ako na svoj zahtjev ne promijeni svoje entitetsko državljanstvo.' Allowed: the change, in the situations of `open_`. -/
def onRequestWith (open_ : Applicant → Prop) : Norm Applicant Outcome :=
  { source := stateSource "čl. 30 st. 1"
    scope := fun s => s.citizenOfBiH = true ∧ s.residesInBrcko = true ∧ s.citizenship.isSome = true ∧ s.requested = true
    deontic := .permission fun s o => o = .changed ∧ open_ s }

/-- As written: no condition but the request. -/
def onRequest : Norm Applicant Outcome := onRequestWith fun _ => True

/-- The witness in words: a boy of 16 registered in Brčko was entered as a citizen of Republika Srpska by agreement of his parents, who then had different entity citizenships. With his consent they now ask in his name
for that of the Federation. SL lets a resident of Brčko change on request; BL opens the change to him only at 18. -/
theorem conflict : GenuineConflict onRequest fromEighteen :=
  ⟨⟨true, true, some .republikaSrpska, true, 16, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide, rfl⟩,
      .changed, ⟨rfl, trivial⟩, fun h => Outcome.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- Control: from 18 on nothing collides, nor for a child whose parents have one entity citizenship (čl. 6 st. 1). -/
theorem no_collision_adult_or_same_entity {s : Applicant} (h : 18 ≤ s.age ∨ s.byParents = false) : ¬ Collide onRequest fromEighteen s := by
  intro hc
  have hb := hc.2.1.1.2.2
  cases h with
  | inl h => exact Nat.not_lt_of_le h hb.2.1
  | inr h => exact Bool.noConfusion (h.symm.trans hb.1)

/-- Control, a reading not taken: if čl. 6 st. 4 only confirms the right of the adult, both provisions are permissions and nothing collides. -/
theorem no_collision_if_only_a_permission (s : Applicant) :
    ¬ Collide onRequest { fromEighteen with scope := fun s => s.byParents = true ∧ 18 ≤ s.age, deontic := .permission fun _ o => o = .changed } s :=
  fun hc => hc.2.2

/-- Control, a reading not taken: if 'na svoj zahtjev' means a request only an adult can make, nothing collides. -/
theorem no_collision_if_only_adults_request (s : Applicant) : ¬ Collide (onRequestWith fun s => 18 ≤ s.age) fromEighteen s := by
  intro ⟨_, hb, _, ⟨_, h⟩, _⟩
  exact Nat.not_lt_of_le h hb.1.2.2.2.1

/-- Control, a reading not taken: if SL leaves the conditions of the change to other laws, it allows only what čl. 6 st. 4 leaves open. -/
theorem no_collision_if_left_to_other_laws (s : Applicant) :
    ¬ Collide (onRequestWith fun s => ¬ (s.byParents = true ∧ s.age < 18)) fromEighteen s := by
  intro ⟨_, hb, _, ⟨_, h⟩, _⟩
  exact h ⟨hb.1.2.2.1, hb.1.2.2.2.1⟩

/-- Control, a reading not taken: if BL čl. 1 st. 3 made each rule of BL give way to SL, the pair would be settled for SL. -/
theorem settled_if_brcko_yields : Settled onRequest { fromEighteen with yields := fun src => src.jurisdiction = .state } := by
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

end BihLaw.Findings.Bih3809
