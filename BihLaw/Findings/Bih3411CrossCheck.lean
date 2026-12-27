import BihLaw.Patterns.Numeric

/-!
# BIH-3411, cross-check (MH-2531)

Second formalization, written without reading `BihLaw.Findings.Bih3411` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2531 and the texts in `corpus/state/`: Zakon o carinskim prekršajima
Bosne i Hercegovine (28/22, here ZCP), Zakon o carinskoj politici u Bosni i Hercegovini (58/15, ZCPBiH), Zakon o postupku
indirektnog oporezivanja (89/05, 100/13) and Zakon o prekršajima (state).

**The texts.**

* ZCP čl. 15 st. 1 tač. e: 1.000 to 20.000 KM for a legal or other person that "robu smještenu u carinsko skladište izuzme ispod
  carinskog nadzora (čl. 118, 119, 126. i 127. ZCPBiH)".
* ZCP čl. 18 st. 1 tač. a: 500 to 7.000 KM for one that "ne ispunjava obaveze držaoca carinskog skladišta (čl. 118. i 126. ZCPBiH)".
* ZCPBiH čl. 118: the keeper is responsible "a) da se roba smještena u carinskom skladištu ne izuzima ispod carinskog nadzora
  dok se nalazi u carinskom skladištu", b) for the duties of storage, c) for the special conditions of the approval.
* ZCPBiH čl. 119 st. 1: the approval of a public warehouse may make the user alone responsible for tač. a and/or b.
* ZCPBiH čl. 126 st. 1, 127: goods may leave for a time, or be moved to another warehouse, with approval.

**Priority.** Čl. 15 tač. e reaches whoever removes the goods, a user or a third person too; čl. 18 tač. a reaches every other
failure of the keeper's duties. The conditions cross, neither item names the other, and both stand in one act. 'Ne ispunjava
obaveze' names a class and is compared whole; `settled_if_duty_by_duty` and `settled_if_keeper_apart` show what other divisions
would give (they point opposite ways).

**Not in the situation, the same for both items**: a customs breach on the customs territory (ZCP čl. 1), committed since the
law applies (1. 8. 2022, čl. 46), by an offender answerable for it. The responsible person, the entrepreneur and the natural
person have their own ranges in st. 2 to 4 and are outside both norms here.

**One misdemeanour or two.** ZCP does not say. State Zakon o prekršajima čl. 21 joins several misdemeanours: a fine is fixed for
each. The theorem `conflict` reads one act under both descriptions as one misdemeanour, so that both ranges bound the one fine;
`no_collision_if_two` shows that nothing collides on the other reading. Here both items cite ZCPBiH čl. 118,
whose tač. a forbids the very removal čl. 15 tač. e punishes: the same person, the same goods and the same duty, so one breach
described twice.

**The gravest rule only.** Zakon o postupku indirektnog oporezivanja čl. 103 st. 3: "U slučaju da činjenje ili nečinjenje može biti
prekršaj više od jednog propisa sankcija, primjenjuje se propis za najveću sankciju." It is left out of the norms: čl. 106 st. 1
speaks of breaches laid down 'u ovom zakonu', čl. 108 st. 3 leaves customs misdemeanours to a special law, and ZCP čl. 43 has the
courts apply the substantive provisions 'ovog zakona'. This is an inference (čl. 103 st. 1 names 'carinska pitanja'):
`no_conflict_if_gravest_only` proves the other reading.
-/

namespace BihLaw.Findings.Bih3411CrossCheck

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

/-- Goods in a customs warehouse, and what the offender did. -/
structure Situation where
  offender : Offender
  /-- mitigating circumstances let the court go below the range (the misdemeanour law of the court: FBiH čl. 19) -/
  mitigated : Bool
  /-- the goods are placed in a customs warehouse -/
  inWarehouse : Bool
  /-- the offender took them from under customs supervision -/
  removedByOffender : Bool
  /-- somebody else did -/
  removedByOther : Bool
  /-- the customs authority had approved it (ZCPBiH čl. 126, 127) -/
  approved : Bool
  /-- the offender keeps the warehouse -/
  keeper : Bool
  /-- the approval makes the user alone responsible for čl. 118 tač. a (ZCPBiH čl. 119 st. 1) -/
  onlyUserResponsible : Bool
  /-- the offender fails another duty that rests on it as keeper (čl. 118 tač. b or c, čl. 126) -/
  otherDutyBroken : Bool
  deriving Repr, DecidableEq

def zcp (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o carinskim prekršajima Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 28/22", article }

/-- The keeper's duty of ZCPBiH čl. 118 tač. a is broken: goods in the warehouse are taken from supervision, by anyone, without
approval, and čl. 119 st. 1 has not moved the duty to the user. The last condition takes away this one duty, not the whole item,
so it stands here and not among the exceptions. -/
def supervisionDutyBroken (s : Situation) : Prop :=
  s.inWarehouse = true ∧ (s.removedByOffender = true ∨ s.removedByOther = true) ∧ s.approved = false ∧
    s.onlyUserResponsible = false

/-- ZCP čl. 18 st. 1 tač. a: a legal or other person that "ne ispunjava obaveze držaoca carinskog skladišta". The court may
impose any fine "u iznosu od 500,00 KM do 7.000,00 KM". -/
def keeperFine : Norm Situation (Qty .fening) :=
  { source := zcp "čl. 18 st. 1 tač. a"
    enacted := 20220514
    scope := fun s => s.offender.st1 ∧ s.mitigated = false ∧ s.keeper = true ∧
      (supervisionDutyBroken s ∨ s.otherDutyBroken = true)
    deontic := .permission fun _ c => km 500 ≤ c ∧ c ≤ km 7000 }

/-- ZCP čl. 15 st. 1 tač. e: a legal or other person that "robu smještenu u carinsko skladište izuzme ispod carinskog nadzora";
the fine must be "u iznosu od 1.000,00 KM do 20.000,00 KM". Removal with approval (čl. 126, 127) is none. -/
def removalFine : Norm Situation (Qty .fening) :=
  { source := zcp "čl. 15 st. 1 tač. e"
    enacted := 20220514
    scope := fun s => s.offender.st1 ∧ s.mitigated = false ∧ s.inWarehouse = true ∧ s.removedByOffender = true ∧
      s.approved = false
    deontic := within (fun _ => km 1000) (fun _ => km 20000) }

/-- A company that keeps a customs warehouse takes stored goods out from under supervision without approval. -/
def witness : Situation :=
  { offender := .legalPerson, mitigated := false, inWarehouse := true, removedByOffender := true, removedByOther := false,
    approved := false, keeper := true, onlyUserResponsible := false, otherDutyBroken := false }

theorem removal_scope : removalFine.scope witness := ⟨Or.inl rfl, rfl, rfl, rfl, rfl⟩

theorem keeper_scope : keeperFine.scope witness :=
  ⟨Or.inl rfl, rfl, rfl, Or.inl ⟨rfl, Or.inl rfl, rfl, rfl⟩⟩

theorem collide : Collide keeperFine removalFine witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl keeper_scope, Norm.applies_of_no_exceptions rfl removal_scope,
    km 500, ⟨by decide, by decide⟩, ?_⟩
  intro h
  exact absurd h.1 (by decide)

/-- The keeper that removes stored goods without approval fails the duty of ZCPBiH čl. 118 tač. a (ZCP čl. 18 st. 1 tač. a) and
takes the goods from supervision (čl. 15 st. 1 tač. e). Čl. 18 lets the court fine it 500 KM, čl. 15 asks for at least 1.000 KM.
A keeper that breaks another duty is under čl. 18 only, a user that removes goods under čl. 15 only. -/
theorem conflict : GenuineConflict keeperFine removalFine :=
  genuine_of_one_act collide rfl
    (t₁ := { witness with removedByOffender := false, otherDutyBroken := true })
    (t₂ := { witness with keeper := false })
    ⟨Or.inl rfl, rfl, rfl, Or.inr rfl⟩ (fun h => by have := h.2.2.2.1; cases this)
    ⟨Or.inl rfl, rfl, rfl, rfl, rfl⟩ (fun h => by have := h.2.2.1; cases this)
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
  { source := keeperFine.source, scope := keeperFine.scope, deontic := .duty fun _ f => f.lawful ∧ km 500 ≤ f.first ∧ f.first ≤ km 7000 }

def secondOfTwo : Norm Situation Fines :=
  { source := removalFine.source, scope := removalFine.scope, deontic := .duty fun _ f => f.lawful ∧ km 1000 ≤ f.second ∧ f.second ≤ km 20000 }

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
    holds := fun s => keeperFine.scope s ∧ removalFine.scope s }

/-- With čl. 103 st. 3 the milder item (highest fine 7000 KM) gives way wherever both are met, and nothing collides. -/
theorem no_conflict_if_gravest_only :
    ¬ GenuineConflict { keeperFine with exceptions := [gravestOnly] } removalFine := by
  apply not_genuine_of_no_collide
  intro s hc
  exact hc.1.2 gravestOnly (List.mem_singleton.2 rfl) ⟨hc.1.1, hc.2.1.1⟩

/-- The fine of čl. 18 for the keeper's own removal of the goods alone, as if each duty had its own rule. -/
def ownRemovalFine : Norm Situation (Qty .fening) :=
  { keeperFine with
    scope := fun s => s.offender.st1 ∧ s.mitigated = false ∧ s.keeper = true ∧ s.inWarehouse = true ∧
      s.removedByOffender = true ∧ s.approved = false ∧ s.onlyUserResponsible = false }

/-- Duty by duty, and with only the keeper's own removal counted, čl. 18 would be the narrower rule and prevail. -/
theorem settled_if_duty_by_duty : Settled ownRemovalFine removalFine :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1, h.2.2.2.1, h.2.2.2.2.1, h.2.2.2.2.2.1⟩,
      { witness with keeper := false }, ⟨Or.inl rfl, rfl, rfl, rfl, rfl⟩, fun h => by have := h.2.2.1; cases this⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The fine of čl. 15 tač. e for a responsible keeper alone, as if each kind of offender had its own rule. -/
def keeperRemovalFine : Norm Situation (Qty .fening) :=
  { removalFine with
    scope := fun s => removalFine.scope s ∧ s.keeper = true ∧ s.onlyUserResponsible = false }

/-- With the keeper taken apart from other offenders, čl. 15 would be the narrower rule and prevail. -/
theorem settled_if_keeper_apart : Settled keeperRemovalFine keeperFine :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.1.2.1, h.2.1, Or.inl ⟨h.1.2.2.1, Or.inl h.1.2.2.2.1, h.1.2.2.2.2, h.2.2⟩⟩,
      { witness with removedByOffender := false, otherDutyBroken := true },
      ⟨Or.inl rfl, rfl, rfl, Or.inr rfl⟩, fun h => by have := h.1.2.2.2.1; cases this⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3411CrossCheck
