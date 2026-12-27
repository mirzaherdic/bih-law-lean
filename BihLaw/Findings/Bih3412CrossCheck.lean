import BihLaw.Patterns.Numeric

/-!
# BIH-3412, cross-check (MH-2531)

Second formalization, written without reading `BihLaw.Findings.Bih3412` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2531 and the texts in `corpus/state/`: Zakon o carinskim prekršajima
Bosne i Hercegovine (28/22, here ZCP), Zakon o carinskoj politici u Bosni i Hercegovini (58/15, ZCPBiH), Zakon o postupku
indirektnog oporezivanja (89/05, 100/13) and Zakon o prekršajima (state).

**The texts.**

* ZCP čl. 17 st. 1 tač. g: 3.000 to 50.000 KM for a legal or other person that "podnese lažnu dokumentaciju za robu koju unosi,
  iznosi ili ostaje u slobodnoj zoni (član 185. ZCPBiH)".
* ZCP čl. 19 st. 1: 500 to 2.000 KM for one that "podnese nadležnom carinskom organu ispravu, informaciju, uvjerenje ili bilo koji
  drugi dokument koji je netačan, lažan ili krivotvoren, a koji nije imao za posljedicu izbjegavanje plaćanja dažbina odnosno
  njihovo plaćanje u manjem iznosu (član 74. ZCPBiH)".
* ZCPBiH čl. 185 st. 5: a copy of the document that accompanies the goods is handed to the customs authority for its checks.
* ZCPBiH čl. 74 st. 2: the declarant attaches to the customs declaration all documents needed.
* ZCPBiH čl. 195 st. 1 tač. b: goods may leave the zone for the rest of the customs territory; then a declaration is needed for
  the customs procedure they enter (čl. 71 st. 1).

**Reading.** Čl. 19 is given its narrowest scope: only papers attached to a customs declaration, as its reference to čl. 74 says.
The norms still meet, in goods that leave the zone under a declaration.

**Priority.** Čl. 17 tač. g also reaches papers that did lower the duties, čl. 19 papers for goods that never saw a zone: the
conditions cross. `settled_if_no_effect_apart` shows what follows if the papers without effect are taken apart.

**Not in the situation, the same for both items**: a customs breach on the customs territory (ZCP čl. 1), committed since the
law applies (1. 8. 2022, čl. 46), by an offender answerable for it. The responsible person, the entrepreneur and the natural
person have their own ranges in st. 2 to 4 and are outside both norms here.

**One misdemeanour or two.** ZCP does not say. State Zakon o prekršajima čl. 21 joins several misdemeanours: a fine is fixed for
each. The theorem `conflict` reads one act under both descriptions as one misdemeanour, so that both ranges bound the one fine;
`no_collision_if_two` shows that nothing collides on the other reading. The two items cite different articles of
ZCPBiH, 185 (papers for the checks at the zone) and 74 (papers with the declaration), so whether this is one breach described twice stays open: `conflict` is proved for the
first reading only.

**The gravest rule only.** Zakon o postupku indirektnog oporezivanja čl. 103 st. 3: "U slučaju da činjenje ili nečinjenje može biti
prekršaj više od jednog propisa sankcija, primjenjuje se propis za najveću sankciju." It is left out of the norms: čl. 106 st. 1
speaks of breaches laid down 'u ovom zakonu', čl. 108 st. 3 leaves customs misdemeanours to a special law, and ZCP čl. 43 has the
courts apply the substantive provisions 'ovog zakona'. This is an inference (čl. 103 st. 1 names 'carinska pitanja'):
`no_conflict_if_gravest_only` proves the other reading.
-/

namespace BihLaw.Findings.Bih3412CrossCheck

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

/-- What the document submitted is. -/
inductive Paper where
  | correct
  | inaccurate
  /-- 'lažan' -/
  | falsePaper
  /-- 'krivotvoren' -/
  | forged
  deriving Repr, DecidableEq

/-- A document submitted to the customs authority for goods. -/
structure Situation where
  offender : Offender
  /-- mitigating circumstances let the court go below the range (the misdemeanour law of the court: FBiH čl. 19) -/
  mitigated : Bool
  /-- the offender submitted it to the competent customs authority -/
  submitted : Bool
  paper : Paper
  /-- the goods are brought into, taken out of, or stay in a free zone -/
  zoneGoods : Bool
  /-- the document goes with a customs declaration (ZCPBiH čl. 74 st. 2) -/
  withDeclaration : Bool
  /-- because of it duties were not paid, or were paid in a lower amount -/
  dutiesAvoided : Bool
  deriving Repr, DecidableEq

def zcp (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o carinskim prekršajima Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 28/22", article }

/-- ZCP čl. 17 st. 1 tač. g: a legal or other person that "podnese lažnu dokumentaciju za robu koju unosi, iznosi ili ostaje u
slobodnoj zoni"; 'lažna' covers a false and a forged paper, not a merely inaccurate one. "Novčanom kaznom u iznosu od
3.000,00 KM do 50.000,00 KM". -/
def zoneFine : Norm Situation (Qty .fening) :=
  { source := zcp "čl. 17 st. 1 tač. g"
    enacted := 20220514
    scope := fun s => s.offender.st1 ∧ s.mitigated = false ∧ s.submitted = true ∧
      (s.paper = .falsePaper ∨ s.paper = .forged) ∧ s.zoneGoods = true
    deontic := within (fun _ => km 3000) (fun _ => km 50000) }

/-- ZCP čl. 19 st. 1: a legal or other person that submits to the customs authority a document "koji je netačan, lažan ili
krivotvoren, a koji nije imao za posljedicu izbjegavanje plaćanja dažbina odnosno njihovo plaćanje u manjem iznosu (član 74.
ZCPBiH)". "Novčanom kaznom u iznosu od 500,00 KM do 2.000,00 KM". -/
def paperFine : Norm Situation (Qty .fening) :=
  { source := zcp "čl. 19 st. 1"
    enacted := 20220514
    scope := fun s => s.offender.st1 ∧ s.mitigated = false ∧ s.submitted = true ∧
      (s.paper = .inaccurate ∨ s.paper = .falsePaper ∨ s.paper = .forged) ∧ s.withDeclaration = true ∧
      s.dutiesAvoided = false
    deontic := within (fun _ => km 500) (fun _ => km 2000) }

/-- A company takes goods from a free zone into the rest of the customs territory and submits with the declaration a false
invoice that does not change the duties. -/
def witness : Situation :=
  { offender := .legalPerson, mitigated := false, submitted := true, paper := .falsePaper, zoneGoods := true,
    withDeclaration := true, dutiesAvoided := false }

theorem zone_scope : zoneFine.scope witness := ⟨Or.inl rfl, rfl, rfl, Or.inl rfl, rfl⟩

theorem paper_scope : paperFine.scope witness := ⟨Or.inl rfl, rfl, rfl, Or.inr (Or.inl rfl), rfl, rfl⟩

theorem collide : Collide zoneFine paperFine witness :=
  ⟨Norm.applies_of_no_exceptions rfl zone_scope, Norm.applies_of_no_exceptions rfl paper_scope,
    (clash_within_iff _ _ _ _ _).2 (Or.inr (Or.inl (by decide)))⟩

/-- A false paper for goods leaving the zone, with no effect on duties, falls under both. No fine is at least 3.000 KM (čl. 17)
and at most 2.000 KM (čl. 19). A false paper that lowered the duties is under čl. 17 only, one for other goods under čl. 19
only. -/
theorem conflict : GenuineConflict zoneFine paperFine :=
  genuine_of_one_act collide rfl
    (t₁ := { witness with dutiesAvoided := true })
    (t₂ := { witness with zoneGoods := false })
    ⟨Or.inl rfl, rfl, rfl, Or.inl rfl, rfl⟩ (fun h => by have := h.2.2.2.2.2; cases this)
    ⟨Or.inl rfl, rfl, rfl, Or.inr (Or.inl rfl), rfl, rfl⟩ (fun h => by have := h.2.2.2.2; cases this)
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
  { source := zoneFine.source, scope := zoneFine.scope, deontic := .duty fun _ f => f.lawful ∧ km 3000 ≤ f.first ∧ f.first ≤ km 50000 }

def secondOfTwo : Norm Situation Fines :=
  { source := paperFine.source, scope := paperFine.scope, deontic := .duty fun _ f => f.lawful ∧ km 500 ≤ f.second ∧ f.second ≤ km 2000 }

/-- If the act is two misdemeanours, each range bounds its own fine and nothing collides. -/
theorem no_collision_if_two : ¬ GenuineConflict firstOfTwo secondOfTwo := by
  apply not_genuine_of_no_clash
  intro s h
  have hl : Fines.lawful ⟨km 3000, km 500, ⟨(km 3000).val + (km 500).val⟩⟩ := by
    refine ⟨?_, ?_, ?_⟩ <;> decide
  exact h ⟨km 3000, km 500, ⟨(km 3000).val + (km 500).val⟩⟩ ⟨⟨hl, by decide, by decide⟩, ⟨hl, by decide, by decide⟩⟩

/-- Čl. 103 st. 3 of the indirect tax procedure law, read as binding here: the act is under both rules, and only the one with
the greatest sanction applies. -/
def gravestOnly : Exception Situation :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
                 gazette := "Službeni glasnik BiH 89/05, 100/13", article := "čl. 103 st. 3" }
    holds := fun s => zoneFine.scope s ∧ paperFine.scope s }

/-- With čl. 103 st. 3 the milder item (highest fine 2000 KM) gives way wherever both are met, and nothing collides. -/
theorem no_conflict_if_gravest_only :
    ¬ GenuineConflict zoneFine { paperFine with exceptions := [gravestOnly] } := by
  apply not_genuine_of_no_collide
  intro s hc
  exact hc.2.1.2 gravestOnly (List.mem_singleton.2 rfl) ⟨hc.1.1, hc.2.1.1⟩

/-- Čl. 17 tač. g for declared papers without effect on duties alone, as if those cases had their own rule. -/
def zoneFineNoEffect : Norm Situation (Qty .fening) :=
  { zoneFine with scope := fun s => zoneFine.scope s ∧ s.withDeclaration = true ∧ s.dutiesAvoided = false }

/-- With those cases taken apart, čl. 17 would be the narrower rule and prevail. -/
theorem settled_if_no_effect_apart : Settled zoneFineNoEffect paperFine :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.1.2.1, h.1.2.2.1, Or.inr h.1.2.2.2.1, h.2.1, h.2.2⟩,
      { witness with zoneGoods := false }, ⟨Or.inl rfl, rfl, rfl, Or.inr (Or.inl rfl), rfl, rfl⟩,
      fun h => by have := h.1.2.2.2.2; cases this⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3412CrossCheck
