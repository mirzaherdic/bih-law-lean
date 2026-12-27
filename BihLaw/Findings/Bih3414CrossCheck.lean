import BihLaw.Patterns.Numeric

/-!
# BIH-3414, cross-check (MH-2531)

Second formalization, written without reading `BihLaw.Findings.Bih3414` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2531 and the texts in `corpus/state/`: Zakon o carinskim prekršajima
Bosne i Hercegovine (28/22, here ZCP), Zakon o carinskoj politici u Bosni i Hercegovini (58/15, ZCPBiH), Zakon o postupku
indirektnog oporezivanja (89/05, 100/13) and Zakon o prekršajima (state).

**The texts.**

* ZCP čl. 18 st. 1 tač. h: 500 to 7.000 KM for a legal or other person that "za potrebe obavljanja pregleda robe i prijevoznih
  sredstava kojima se ona prevozi ne istovari ili ne raspakira robu nakon što je to od njega zatražio carinski organ (član 57.
  ZCPBiH)".
* ZCP čl. 20 st. 1 tač. a: 1.000 to 3.000 KM for one that "nakon prijave robe carinskom organu ne omogući pregled robe, uzimanje
  uzoraka ili na drugi način onemogući određivanje carinskog postupka ili namjene (član 80. ZCPBiH)".
* ZCPBiH čl. 57 st. 3: the customs authority may "u svakom trenutku zahtijevati da se roba istovari i raspakuje". The article
  stands in the part on goods "dok joj se ne odredi carinski odobreno postupanje ili upotreba".
* ZCPBiH čl. 80 tač. b: to check an accepted declaration the customs office may inspect the goods; čl. 81 st. 1: the handling
  needed for that is done by the declarant.

**Reading.** Both are confined to goods not yet released: čl. 57 by the heading of its part, čl. 20 tač. a because tač. b has its
own rule for the time after release. The norms still meet between the declaration and the release.

**Priority.** Čl. 18 tač. h also reaches goods not yet declared and a request made to inspect the vehicle; čl. 20 tač. a every
other way of preventing the inspection. The conditions cross. `settled_if_declared_goods_apart` shows what follows otherwise.

**Not in the situation, the same for both items**: a customs breach on the customs territory (ZCP čl. 1), committed since the
law applies (1. 8. 2022, čl. 46), by an offender answerable for it. The responsible person, the entrepreneur and the natural
person have their own ranges in st. 2 to 4 and are outside both norms here.

**One misdemeanour or two.** ZCP does not say. State Zakon o prekršajima čl. 21 joins several misdemeanours: a fine is fixed for
each. The theorem `conflict` reads one act under both descriptions as one misdemeanour, so that both ranges bound the one fine;
`no_collision_if_two` shows that nothing collides on the other reading. The two items cite different articles of
ZCPBiH, 57 (unloading on request) and 80 (checking the declaration), so whether this is one breach described twice stays open: `conflict` is proved for the
first reading only.

**The gravest rule only.** Zakon o postupku indirektnog oporezivanja čl. 103 st. 3: "U slučaju da činjenje ili nečinjenje može biti
prekršaj više od jednog propisa sankcija, primjenjuje se propis za najveću sankciju." It is left out of the norms: čl. 106 st. 1
speaks of breaches laid down 'u ovom zakonu', čl. 108 st. 3 leaves customs misdemeanours to a special law, and ZCP čl. 43 has the
courts apply the substantive provisions 'ovog zakona'. This is an inference (čl. 103 st. 1 names 'carinska pitanja'):
`no_conflict_if_gravest_only` proves the other reading.
-/

namespace BihLaw.Findings.Bih3414CrossCheck

open BihLaw BihLaw.Patterns

/-- Who committed the breach (ZCP čl. 2 tač. g). -/
inductive Offender where
  | legalPerson
  /-- 'drugo lice': an association without legal personality -/
  | otherPerson
  | responsiblePerson
  | entrepreneur
  | naturalPerson
  deriving Repr, DecidableEq

/-- "kaznit će se za prekršaj pravno lice ili drugo lice": the offenders of st. 1. -/
def Offender.st1 (o : Offender) : Prop := o = .legalPerson ∨ o = .otherPerson

/-- Goods under customs control, not yet released, and what the offender did. -/
structure Situation where
  offender : Offender
  /-- mitigating circumstances let the court go below the range (the misdemeanour law of the court: FBiH čl. 19) -/
  mitigated : Bool
  /-- a customs declaration for the goods was lodged and accepted ('nakon prijave robe', ZCPBiH čl. 80) -/
  declared : Bool
  /-- the goods were released -/
  released : Bool
  /-- the customs authority asked that they be unloaded or unpacked for an inspection of goods or vehicle -/
  requested : Bool
  /-- the offender did as asked -/
  unloaded : Bool
  /-- the goods cannot be inspected without it -/
  needed : Bool
  /-- the offender prevents the inspection, the samples or the fixing of the procedure in another way -/
  otherObstruction : Bool
  deriving Repr, DecidableEq

def zcp (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o carinskim prekršajima Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 28/22", article }

/-- ZCP čl. 18 st. 1 tač. h: a legal or other person that, for an inspection, "ne istovari ili ne raspakira robu nakon što je to od
njega zatražio carinski organ". The court may impose any fine "u iznosu od 500,00 KM do 7.000,00 KM". -/
def unloadingFine : Norm Situation (Qty .fening) :=
  { source := zcp "čl. 18 st. 1 tač. h"
    enacted := 20220514
    scope := fun s => s.offender.st1 ∧ s.mitigated = false ∧ s.released = false ∧ s.requested = true ∧ s.unloaded = false
    deontic := .permission fun _ c => km 500 ≤ c ∧ c ≤ km 7000 }

/-- ZCP čl. 20 st. 1 tač. a: a legal or other person that, after the goods are declared, "ne omogući pregled robe, uzimanje uzoraka
ili na drugi način onemogući određivanje carinskog postupka ili namjene". The fine must be "u iznosu od 1.000,00 KM do
3.000,00 KM". Not unloading prevents the inspection only where the goods cannot be inspected otherwise. -/
def inspectionFine : Norm Situation (Qty .fening) :=
  { source := zcp "čl. 20 st. 1 tač. a"
    enacted := 20220514
    scope := fun s => s.offender.st1 ∧ s.mitigated = false ∧ s.released = false ∧ s.declared = true ∧
      ((s.requested = true ∧ s.unloaded = false ∧ s.needed = true) ∨ s.otherObstruction = true)
    deontic := within (fun _ => km 1000) (fun _ => km 3000) }

/-- A company has declared goods in a loaded lorry; customs asks it to unload them for inspection, and it does not. -/
def witness : Situation :=
  { offender := .legalPerson, mitigated := false, declared := true, released := false, requested := true, unloaded := false,
    needed := true, otherObstruction := false }

theorem unloading_scope : unloadingFine.scope witness := ⟨Or.inl rfl, rfl, rfl, rfl, rfl⟩

theorem inspection_scope : inspectionFine.scope witness := ⟨Or.inl rfl, rfl, rfl, rfl, Or.inl ⟨rfl, rfl, rfl⟩⟩

theorem collide : Collide unloadingFine inspectionFine witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl unloading_scope, Norm.applies_of_no_exceptions rfl inspection_scope,
    km 7000, ⟨by decide, by decide⟩, ?_⟩
  intro h
  exact absurd h.2 (by decide)

/-- Who does not unload declared goods that cannot be inspected otherwise does not enable their inspection. Čl. 18 lets the court
fine it 7.000 KM, above the ceiling of 3.000 KM in čl. 20, so no question of mitigation arises. Goods not yet declared are under
čl. 18 only, another obstruction under čl. 20 only. -/
theorem conflict : GenuineConflict unloadingFine inspectionFine :=
  genuine_of_one_act collide rfl
    (t₁ := { witness with declared := false })
    (t₂ := { witness with requested := false, otherObstruction := true })
    ⟨Or.inl rfl, rfl, rfl, rfl, rfl⟩ (fun h => by have := h.2.2.2.1; cases this)
    ⟨Or.inl rfl, rfl, rfl, rfl, Or.inr rfl⟩ (fun h => by have := h.2.2.2.1; cases this)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Controls -/

/-- The fines when the act is two misdemeanours (state Zakon o prekršajima čl. 21): one fixed for each, and the joint one. -/
structure Fines where
  first : Qty .fening
  second : Qty .fening
  joint : Qty .fening

/-- Čl. 21 st. 2: the joint fine "mora biti veća od svake pojedine utvrđene novčane kazne, ali ne smije preći zbir". -/
def Fines.lawful (f : Fines) : Prop :=
  f.first < f.joint ∧ f.second < f.joint ∧ f.joint.val ≤ f.first.val + f.second.val

def firstOfTwo : Norm Situation Fines :=
  { source := unloadingFine.source, scope := unloadingFine.scope, deontic := .duty fun _ f => f.lawful ∧ km 500 ≤ f.first ∧ f.first ≤ km 7000 }

def secondOfTwo : Norm Situation Fines :=
  { source := inspectionFine.source, scope := inspectionFine.scope, deontic := .duty fun _ f => f.lawful ∧ km 1000 ≤ f.second ∧ f.second ≤ km 3000 }

/-- If the act is two misdemeanours, each range bounds its own fine and nothing collides. -/
theorem no_collision_if_two : ¬ GenuineConflict firstOfTwo secondOfTwo := by
  apply not_genuine_of_no_clash
  intro s h
  have hl : Fines.lawful ⟨km 500, km 1000, ⟨(km 500).val + (km 1000).val⟩⟩ := by
    refine ⟨?_, ?_, ?_⟩ <;> decide
  exact h ⟨km 500, km 1000, ⟨(km 500).val + (km 1000).val⟩⟩ ⟨⟨hl, by decide, by decide⟩, ⟨hl, by decide, by decide⟩⟩

/-- Čl. 103 st. 3 of the indirect tax procedure law, read as binding here: the act is under both rules, and only the one with
the greatest sanction applies. -/
def gravestOnly : Exception Situation :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
                 gazette := "Službeni glasnik BiH 89/05, 100/13", article := "čl. 103 st. 3" }
    holds := fun s => unloadingFine.scope s ∧ inspectionFine.scope s }

/-- With čl. 103 st. 3 the milder item (highest fine 3000 KM) gives way wherever both are met, and nothing collides. -/
theorem no_conflict_if_gravest_only :
    ¬ GenuineConflict unloadingFine { inspectionFine with exceptions := [gravestOnly] } := by
  apply not_genuine_of_no_collide
  intro s hc
  exact hc.2.1.2 gravestOnly (List.mem_singleton.2 rfl) ⟨hc.1.1, hc.2.1.1⟩

/-- Čl. 18 tač. h for declared goods that must be unloaded to be inspected, as if those cases had their own rule. -/
def unloadingDeclared : Norm Situation (Qty .fening) :=
  { unloadingFine with scope := fun s => unloadingFine.scope s ∧ s.declared = true ∧ s.needed = true }

/-- With those cases taken apart, čl. 18 would be the narrower rule and prevail. -/
theorem settled_if_declared_goods_apart : Settled unloadingDeclared inspectionFine :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.1.2.1, h.1.2.2.1, h.2.1, Or.inl ⟨h.1.2.2.2.1, h.1.2.2.2.2, h.2.2⟩⟩,
      { witness with requested := false, otherObstruction := true },
      ⟨Or.inl rfl, rfl, rfl, rfl, Or.inr rfl⟩, fun h => by have := h.1.2.2.2.1; cases this⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3414CrossCheck
