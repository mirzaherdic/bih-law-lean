import BihLaw.Patterns.Numeric

/-!
# BIH-3413, cross-check (MH-2531)

Second formalization, written without reading `BihLaw.Findings.Bih3413` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-2531 and the texts in `corpus/state/`: Zakon o carinskim prekršajima
Bosne i Hercegovine (28/22, here ZCP), Zakon o carinskoj politici u Bosni i Hercegovini (58/15, ZCPBiH), Zakon o postupku
indirektnog oporezivanja (89/05, 100/13) and Zakon o prekršajima (state).

**The texts.**

* ZCP čl. 11 st. 1 tač. a: 2.000 to 60.000 KM for a legal or other person that "carinskom organu posredno ili neposredno priloži
  dokumente u vezi s provođenjem carinskih postupaka u kojima su navedeni netačni podaci o robi, ako bi to prouzrokovalo ili bi
  moglo prouzrokovati neplaćanje uvoznih dažbina ili njihovo plaćanje u manjem iznosu (član 74. ZCPBiH)".
* ZCP čl. 34 st. 1: "Roba koja je predmet prekršaja iz … člana 11. stav (1) tačka a) … bit će oduzeta." If it is not found, its
  value is charged (st. 3, 4). Čl. 12 is not in the list.
* ZCP čl. 12 st. 1 tač. b: 1.500 to 50.000 KM for one that "lažnim ili netačnim prikazivanjem činjenica ostvari ili pokuša
  ostvariti oslobađanje od plaćanja uvoznih dažbina (čl. 207. i 212. ZCPBiH)".
* State Zakon o prekršajima čl. 20 st. 1: "Zaštitne mjere mogu se propisati samo zakonom." So for a breach of čl. 12 the goods
  are not taken.

**Priority.** Čl. 11 tač. a also reaches wrong data that lower the duties with no exemption; čl. 12 tač. b also reaches false
facts told without a document, or facts that are not about the goods (that the importer is a humanitarian organisation, ZCPBiH
čl. 207 tač. a br. 23). The conditions cross. Re-imported goods (čl. 12 tač. c) are left out.

**Not in the situation, the same for both items**: a customs breach on the customs territory (ZCP čl. 1), committed since the
law applies (1. 8. 2022, čl. 46), by an offender answerable for it. The responsible person, the entrepreneur and the natural
person have their own ranges in st. 2 to 4 and are outside both norms here.

**One misdemeanour or two.** ZCP does not say. State Zakon o prekršajima čl. 21 joins several misdemeanours: a fine is fixed for
each. The theorem `conflict` reads one act under both descriptions as one misdemeanour, so that both ranges bound the one fine;
`no_collision_if_two` shows that nothing collides on the other reading. The two items cite different articles of
ZCPBiH, 74 (papers with the declaration) and 207, 212 (the exemptions), so whether this is one breach described twice stays open: `conflict` is proved for the
first reading only.

**The gravest rule only.** Zakon o postupku indirektnog oporezivanja čl. 103 st. 3: "U slučaju da činjenje ili nečinjenje može biti
prekršaj više od jednog propisa sankcija, primjenjuje se propis za najveću sankciju." It is left out of the norms: čl. 106 st. 1
speaks of breaches laid down 'u ovom zakonu', čl. 108 st. 3 leaves customs misdemeanours to a special law, and ZCP čl. 43 has the
courts apply the substantive provisions 'ovog zakona'. This is an inference (čl. 103 st. 1 names 'carinska pitanja'):
`no_conflict_if_gravest_only` proves the other reading.
-/

namespace BihLaw.Findings.Bih3413CrossCheck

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

/-- An import declared to the customs authority. -/
structure Situation where
  offender : Offender
  /-- mitigating circumstances let the court go below the range (the misdemeanour law of the court: FBiH čl. 19) -/
  mitigated : Bool
  /-- the offender attached documents for a customs procedure, itself or through another -/
  documentAttached : Bool
  /-- they state inaccurate data about the goods -/
  wrongGoodsData : Bool
  /-- that caused or could cause import duties not to be paid, or to be paid in a lower amount -/
  dutiesAtRisk : Bool
  /-- facts were presented falsely or inaccurately, in a document or otherwise -/
  falseFacts : Bool
  /-- by that the offender obtained or tried to obtain an exemption from import duties (ZCPBiH čl. 207, 212) -/
  exemption : Bool
  deriving Repr, DecidableEq

/-- What the court imposes. -/
structure Conduct where
  fine : Qty .fening
  /-- the goods are taken, or their value is charged (ZCP čl. 34 st. 1, 3) -/
  goodsTaken : Bool

def zcp (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o carinskim prekršajima Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 28/22", article }

/-- ZCP čl. 12 st. 1 tač. b: a legal or other person that "lažnim ili netačnim prikazivanjem činjenica ostvari ili pokuša
ostvariti oslobađanje od plaćanja uvoznih dažbina". The court may impose any fine "od 1.500,00 KM do 50.000,00 KM", and no
measure, since čl. 34 names none for čl. 12. -/
def exemptionFine : Norm Situation Conduct :=
  { source := zcp "čl. 12 st. 1 tač. b"
    enacted := 20220514
    scope := fun s => s.offender.st1 ∧ s.mitigated = false ∧ s.falseFacts = true ∧ s.exemption = true
    deontic := .permission fun _ c => km 1500 ≤ c.fine ∧ c.fine ≤ km 50000 ∧ c.goodsTaken = false }

/-- ZCP čl. 11 st. 1 tač. a with čl. 34 st. 1: a legal or other person that attaches documents "u kojima su navedeni netačni podaci
o robi, ako bi to prouzrokovalo ili bi moglo prouzrokovati neplaćanje uvoznih dažbina ili njihovo plaćanje u manjem iznosu". The
fine must be "od 2.000,00 KM do 60.000,00 KM" and the goods "bit će oduzeta". -/
def documentFine : Norm Situation Conduct :=
  { source := zcp "čl. 11 st. 1 tač. a, čl. 34 st. 1"
    enacted := 20220514
    scope := fun s => s.offender.st1 ∧ s.mitigated = false ∧ s.documentAttached = true ∧ s.wrongGoodsData = true ∧
      s.dutiesAtRisk = true
    deontic := .duty fun _ c => km 2000 ≤ c.fine ∧ c.fine ≤ km 60000 ∧ c.goodsTaken = true }

/-- A company attaches to its declaration a certificate that misstates what the goods are, so that they pass as equipment free
of import duties. -/
def witness : Situation :=
  { offender := .legalPerson, mitigated := false, documentAttached := true, wrongGoodsData := true, dutiesAtRisk := true,
    falseFacts := true, exemption := true }

theorem collide : Collide exemptionFine documentFine witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, rfl, rfl⟩,
    ⟨km 1500, false⟩, ⟨by decide, by decide, rfl⟩, ?_⟩
  intro h
  exact absurd h.1 (by decide)

/-- The false certificate that gains the exemption falls under both. Čl. 12 lets the court fine the company 1.500 KM and leave it
the goods; čl. 11 with čl. 34 asks for at least 2.000 KM and takes the goods. Wrong data that only lower the duties are under
čl. 11 only, a false fact told without a document under čl. 12 only. -/
theorem conflict : GenuineConflict exemptionFine documentFine :=
  genuine_of_one_act collide rfl
    (t₁ := { witness with documentAttached := false })
    (t₂ := { witness with exemption := false })
    ⟨Or.inl rfl, rfl, rfl, rfl⟩ (fun h => by have := h.2.2.1; cases this)
    ⟨Or.inl rfl, rfl, rfl, rfl, rfl⟩ (fun h => by have := h.2.2.2; cases this)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The measure alone parts them: nothing čl. 12 allows meets čl. 11 with čl. 34, whatever the fine. -/
theorem no_sanction_meets_both (c : Conduct) :
    ¬ ((km 1500 ≤ c.fine ∧ c.fine ≤ km 50000 ∧ c.goodsTaken = false) ∧
      (km 2000 ≤ c.fine ∧ c.fine ≤ km 60000 ∧ c.goodsTaken = true)) := by
  intro ⟨⟨_, _, h⟩, ⟨_, _, h'⟩⟩
  rw [h] at h'
  cases h'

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
  { source := exemptionFine.source, scope := exemptionFine.scope, deontic := .duty fun _ f => f.lawful ∧ km 1500 ≤ f.first ∧ f.first ≤ km 50000 }

def secondOfTwo : Norm Situation Fines :=
  { source := documentFine.source, scope := documentFine.scope, deontic := .duty fun _ f => f.lawful ∧ km 2000 ≤ f.second ∧ f.second ≤ km 60000 }

/-- If the act is two misdemeanours, each range bounds its own fine and nothing collides. -/
theorem no_collision_if_two : ¬ GenuineConflict firstOfTwo secondOfTwo := by
  apply not_genuine_of_no_clash
  intro s h
  have hl : Fines.lawful ⟨km 1500, km 2000, ⟨(km 1500).val + (km 2000).val⟩⟩ := by
    refine ⟨?_, ?_, ?_⟩ <;> decide
  exact h ⟨km 1500, km 2000, ⟨(km 1500).val + (km 2000).val⟩⟩ ⟨⟨hl, by decide, by decide⟩, ⟨hl, by decide, by decide⟩⟩

/-- Čl. 103 st. 3 of the indirect tax procedure law, read as binding here: the act is under both rules, and only the one with
the greatest sanction applies. -/
def gravestOnly : Exception Situation :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
                 gazette := "Službeni glasnik BiH 89/05, 100/13", article := "čl. 103 st. 3" }
    holds := fun s => exemptionFine.scope s ∧ documentFine.scope s }

/-- With čl. 103 st. 3 the milder item (highest fine 50000 KM) gives way wherever both are met, and nothing collides. -/
theorem no_conflict_if_gravest_only :
    ¬ GenuineConflict { exemptionFine with exceptions := [gravestOnly] } documentFine := by
  apply not_genuine_of_no_collide
  intro s hc
  exact hc.1.2 gravestOnly (List.mem_singleton.2 rfl) ⟨hc.1.1, hc.2.1.1⟩

/-- Čl. 12 tač. b for exemptions gained by such a document alone, as if those cases had their own rule. -/
def exemptionByDocument : Norm Situation Conduct :=
  { exemptionFine with scope := fun s => exemptionFine.scope s ∧ documentFine.scope s }

/-- With those cases taken apart, čl. 12 would be the narrower rule and prevail. -/
theorem settled_if_document_apart : Settled exemptionByDocument documentFine :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { witness with exemption := false }, ⟨Or.inl rfl, rfl, rfl, rfl, rfl⟩,
      fun h => by have := h.1.2.2.2; cases this⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3413CrossCheck
