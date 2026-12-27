import BihLaw.Findings.Bih3405

/-!
# BIH-3412: false papers for goods leaving a free zone, with no effect on duties: 3.000 to 50.000 KM for a legal person (state Zakon o carinskim prekršajima čl. 17 st. 1 tač. g) vs 500 to 2.000 KM (čl. 19 st. 1)

Formalized in MH-2418. Fine ranges, the reading of ZPIO čl. 103 st. 3 (it does not reach the courts in these cases) and the controls are those of `BihLaw.Findings.Bih3405`.

**Text**: Zakon o carinskim prekršajima Bosne i Hercegovine, Službeni glasnik BiH 28/22.
* čl. 17 st. 1 tač. g: 'Novčanom kaznom u iznosu od 3.000,00 KM do 50.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako: … podnese lažnu dokumentaciju za robu koju
  unosi, iznosi ili ostaje u slobodnoj zoni (član 185. ZCPBiH)'.
* čl. 19 st. 1: 'Novčanom kaznom u iznosu od 500,00 KM do 2.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako podnese nadležnom carinskom organu ispravu, informaciju,
  uvjerenje ili bilo koji drugi dokument koji je netačan, lažan ili krivotvoren, a koji nije imao za posljedicu izbjegavanje plaćanja dažbina odnosno njihovo plaćanje u manjem iznosu
  (član 74. ZCPBiH).'

**One misdemeanour (a weak point).** One false paper on one consignment is handed in once. Against: čl. 17 cites čl. 185 of the customs law (control in the zone; st. 5, the document that goes
with the goods), čl. 19 cites čl. 74 (the papers of a declaration). The witness paper serves as both. Read as breaches of two rules they are two misdemeanours: `no_collision_if_two`.

**Specialis (a weak point).** By their words the conditions cross: čl. 17 also reaches papers that lower the duties, čl. 19 goods with no link to a zone. But čl. 19 may owe its condition on
duties only to čl. 11, which fines the paper that can lower them; compared with false papers as a whole čl. 17 is narrower and prevails (`settled_if_compared_with_all_false_documents`).
-/

namespace BihLaw.Findings.Bih3412

open BihLaw BihLaw.Findings.Bih3405

/-- Someone has handed the customs authority a false document on goods. -/
structure Case where
  /-- The offender is a legal person or 'drugo lice'. -/
  legalOrOther : Bool
  /-- The document is for goods the offender brings into or out of a free zone, or that stay in it. -/
  zoneGoods : Bool
  /-- The document led to duties not being paid or being paid in a lower amount. -/
  loweredDuties : Bool
  deriving Repr

def scope17 (c : Case) : Prop := c.legalOrOther = true ∧ c.zoneGoods = true
def scope19 (c : Case) : Prop := c.legalOrOther = true ∧ c.loweredDuties = false

/-- Čl. 17 st. 1 tač. g (quoted above). -/
def cl17 : Norm Case FineKM := mustFine "čl. 17 st. 1 tač. g" scope17 3000 50000
/-- Čl. 19 st. 1 (quoted above). -/
def cl19 : Norm Case FineKM := mustFine "čl. 19 st. 1" scope19 500 2000

def witness : Case := { legalOrOther := true, zoneGoods := true, loweredDuties := false }

theorem collide : Collide cl17 cl19 witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  intro f ⟨h, h'⟩
  exact absurd (Nat.le_trans h.1 h'.2) (by decide)

/-- The witness in words: a firm brings goods from a free zone into the rest of the customs territory and encloses with the declaration a false document that goes with them; the duties are
declared and paid in full. No mitigating circumstances allow a fine below the range. No amount is in both ranges. -/
theorem conflict : GenuineConflict cl17 cl19 :=
  genuine_of_crossing (t := { witness with loweredDuties := true }) (u := { witness with zoneGoods := false }) collide rfl
    ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: ZPIO čl. 103 st. 3 binds the courts. -/
theorem no_conflict_gravest : ¬ GenuineConflict cl17 (underGravestRule cl17 cl19) := no_conflict_if_gravest_rule _ _

/-- Reading not taken: two misdemeanours, each range bounding its own fine. -/
theorem no_collision_if_two (c : Case) :
    ¬ Collide (mustFineIfTwo "čl. 17 st. 1 tač. g" scope17 true 3000 50000) (mustFineIfTwo "čl. 19 st. 1" scope19 false 500 2000) c :=
  duties_if_two (by decide) c

/-- The filing of a false document as a whole, whatever its effect on duties. -/
def cl19All : Norm Case FineKM := mustFine "čl. 19 st. 1" (fun c => c.legalOrOther = true) 500 2000

/-- Reading not taken: compared with false documents as a whole, čl. 17 is strictly narrower and prevails. -/
theorem settled_if_compared_with_all_false_documents : Settled cl17 cl19All :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { witness with zoneGoods := false }, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3412
