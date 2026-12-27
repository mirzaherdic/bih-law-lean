import BihLaw.Findings.Bih3405

/-!
# BIH-3413: false document that gains an exemption from import duties: 2.000 to 60.000 KM (state Zakon o carinskim prekršajima čl. 11 st. 1 tač. a) vs 1.500 to 50.000 KM (čl. 12 st. 1 tač. b)

Formalized in MH-2418. Fine ranges, the reading of ZPIO čl. 103 st. 3 (it does not reach the courts in these cases) and the controls are those of `BihLaw.Findings.Bih3405`.

**Text**: Zakon o carinskim prekršajima Bosne i Hercegovine, Službeni glasnik BiH 28/22.
* čl. 11 st. 1 tač. a: 'Novčanom kaznom u iznosu od 2.000,00 KM do 60.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako: a) carinskom organu posredno ili neposredno priloži
  dokumente u vezi s provođenjem carinskih postupaka u kojima su navedeni netačni podaci o robi, ako bi to prouzrokovalo ili bi moglo prouzrokovati neplaćanje uvoznih dažbina ili njihovo
  plaćanje u manjem iznosu (član 74. ZCPBiH)'.
* čl. 12 st. 1 tač. b: 'Novčanom kaznom u iznosu od 1.500,00 KM do 50.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako: … lažnim ili netačnim prikazivanjem činjenica
  ostvari ili pokuša ostvariti oslobađanje od plaćanja uvoznih dažbina (čl. 207. i 212. ZCPBiH)'.

**One misdemeanour (a weak point).** The false facts are presented by the document and by nothing else, and the harm is one: the import duty not paid. Against: čl. 11 cites the duty to
enclose documents (čl. 74 of the customs law), čl. 12 the articles on exemption (207, 212). Read as breaches of two rules they are two misdemeanours: `no_collision_if_two`.

**Specialis.** Čl. 11 needs a document with false data on the goods, and also covers a lower duty; čl. 12 needs an exemption, and also covers a false statement and facts about the person (most
exemptions of čl. 207 depend on who imports and for what). The conditions cross. If čl. 12 meant only documents about goods it would be narrower and prevail
(`settled_if_cl12_only_documents_on_goods`); its words 'prikazivanjem činjenica' are wider.
The goods of čl. 11 st. 1 tač. a are also taken (čl. 34 st. 1), those of čl. 12 not; not modelled.
-/

namespace BihLaw.Findings.Bih3413

open BihLaw BihLaw.Findings.Bih3405

/-- What the false facts lead or could lead to. -/
inductive Effect where
  | none
  /-- Import duties are not paid in full, without an exemption. -/
  | lowerDuties
  /-- Exemption from import duties: they are not paid. -/
  | exemption
  deriving DecidableEq, Repr

/-- False or incorrect facts put before the customs authority at import. -/
structure Case where
  /-- The offender is a legal person or 'drugo lice'. -/
  legalOrOther : Bool
  /-- The facts are in a document enclosed for a customs procedure; false: stated in another way. -/
  inDocument : Bool
  /-- The facts are data on the goods; false: on the person or the use. -/
  aboutGoods : Bool
  effect : Effect
  deriving Repr

/-- Čl. 11 st. 1 tač. a (quoted above). -/
def scope11 (c : Case) : Prop := c.legalOrOther = true ∧ c.inDocument = true ∧ c.aboutGoods = true ∧ c.effect ≠ .none
/-- Čl. 12 st. 1 tač. b (quoted above). -/
def scope12 (c : Case) : Prop := c.legalOrOther = true ∧ c.effect = .exemption

def cl11 : Norm Case FineKM := mayFine "čl. 11 st. 1 tač. a" scope11 2000 60000
def cl12 : Norm Case FineKM := mustFine "čl. 12 st. 1 tač. b" scope12 1500 50000

def witness : Case := { legalOrOther := true, inDocument := true, aboutGoods := true, effect := .exemption }

theorem collide : Collide cl11 cl12 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    55000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: a firm encloses with the import declaration a document that describes ordinary goods as goods exempt from import duties, and gets the exemption. Čl. 11 allows
55.000 KM, čl. 12 no more than 50.000 KM. -/
theorem conflict : GenuineConflict cl11 cl12 :=
  genuine_of_crossing (t := { witness with effect := .lowerDuties }) (u := { witness with aboutGoods := false }) collide rfl
    ⟨rfl, rfl, rfl, by decide⟩ (fun h => Effect.noConfusion h.2) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.1)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The other direction: čl. 12 allows 1.700 KM, čl. 11 no less than 2.000 KM (no mitigating circumstances supposed). -/
theorem conflict_lower : GenuineConflict (mayFine "čl. 12 st. 1 tač. b" scope12 1500 50000) (mustFine "čl. 11 st. 1 tač. a" scope11 2000 60000) :=
  genuine_of_crossing (s := witness) (t := { witness with aboutGoods := false }) (u := { witness with effect := .lowerDuties })
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
      1700, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩ rfl
    ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2.1) ⟨rfl, rfl, rfl, by decide⟩ (fun h => Effect.noConfusion h.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: ZPIO čl. 103 st. 3 binds the courts. -/
theorem no_conflict_gravest : ¬ GenuineConflict cl11 (underGravestRule cl11 cl12) := no_conflict_if_gravest_rule _ _

/-- Reading not taken: two misdemeanours, each range bounding its own fine. -/
theorem no_collision_if_two (c : Case) :
    ¬ Collide (mayFineIfTwo "čl. 11 st. 1 tač. a" scope11 true 2000 60000) (mustFineIfTwo "čl. 12 st. 1 tač. b" scope12 false 1500 50000) c :=
  permission_if_two c

/-- Čl. 12 st. 1 tač. b as if it meant only documents with false data on the goods. -/
def cl12Documents : Norm Case FineKM :=
  mustFine "čl. 12 st. 1 tač. b" (fun c => c.legalOrOther = true ∧ c.inDocument = true ∧ c.aboutGoods = true ∧ c.effect = .exemption) 1500 50000

/-- On that reading čl. 12 is strictly narrower and prevails. -/
theorem settled_if_cl12_only_documents_on_goods : Settled cl12Documents cl11 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1, h.2.2.1, fun e => Effect.noConfusion (h.2.2.2.symm.trans e)⟩,
      { witness with effect := .lowerDuties }, ⟨rfl, rfl, rfl, by decide⟩, fun h => Effect.noConfusion h.2.2.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3413
