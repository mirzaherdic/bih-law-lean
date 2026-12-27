import BihLaw.Findings.Bih3405

/-!
# BIH-3406: forged document that evades an import restriction but no duties: 10.000 to 200.000 KM for a legal person (state Zakon o carinskim prekršajima čl. 4 st. 1 tač. c) vs 500 to 2.000 KM (čl. 19 st. 1)

Formalized in MH-2417. Fine ranges, the reading of ZPIO čl. 103 st. 3 (it does not reach the courts in these cases) and the controls are those of `BihLaw.Findings.Bih3405`.

**Text**: Zakon o carinskim prekršajima Bosne i Hercegovine, Službeni glasnik BiH 28/22.
* čl. 4 st. 1 tač. c: 'Novčanom kaznom u iznosu od 10.000,00 KM do 200.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako: … podnese nadležnom carinskom organu
  ispravu, informaciju, uvjerenje ili bilo koji drugi dokument koji je netačan, lažan ili krivotvoren u namjeri da izbjegne bilo kakvu zabranu ili ograničenje navedeno u stavu
  (1) tač. a) i b) ovog člana.'
* čl. 19 st. 1: 'Novčanom kaznom u iznosu od 500,00 KM do 2.000,00 KM kaznit će se za prekršaj pravno lice ili drugo lice ako podnese nadležnom carinskom organu ispravu,
  informaciju, uvjerenje ili bilo koji drugi dokument koji je netačan, lažan ili krivotvoren, a koji nije imao za posljedicu izbjegavanje plaćanja dažbina odnosno njihovo plaćanje
  u manjem iznosu (član 74. ZCPBiH).'

**One misdemeanour (the weak point).** Both describe the act in the same words, the filing of one false document; čl. 4 only adds an aim. Against: čl. 19 cites čl. 74 of the
customs law (the papers of a declaration), čl. 4 guards the bans and restrictions of čl. 48 and 202. Read as breaches of two rules they are two misdemeanours: `no_collision_if_two`.

**Specialis.** By their words the conditions cross: čl. 4 also reaches a document that lowers the duties, čl. 19 one without that aim. But čl. 19 may owe its condition on duties only to
čl. 11, which fines the false document that can lower them; compared with false documents as a whole, čl. 4 is narrower and prevails (`settled_if_compared_with_all_false_documents`).
-/

namespace BihLaw.Findings.Bih3406

open BihLaw BihLaw.Findings.Bih3405

/-- A legal person or 'drugo lice' has handed the customs authority an incorrect, false or forged document. -/
structure Case where
  /-- The offender is a legal person or 'drugo lice'. -/
  legalOrOther : Bool
  /-- Intent to avoid a ban or restriction of čl. 4 st. 1 tač. a or b. -/
  toAvoidRestriction : Bool
  /-- The document led to duties not being paid or being paid in a lower amount. -/
  loweredDuties : Bool
  deriving Repr

def scope4 (c : Case) : Prop := c.legalOrOther = true ∧ c.toAvoidRestriction = true
def scope19 (c : Case) : Prop := c.legalOrOther = true ∧ c.loweredDuties = false

/-- Čl. 4 st. 1 tač. c (quoted above). -/
def cl4 : Norm Case FineKM := mustFine "čl. 4 st. 1 tač. c" scope4 10000 200000
/-- Čl. 19 st. 1 (quoted above). -/
def cl19 : Norm Case FineKM := mustFine "čl. 19 st. 1" scope19 500 2000

def witness : Case := { legalOrOther := true, toAvoidRestriction := true, loweredDuties := false }

theorem collide : Collide cl4 cl19 witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  intro f ⟨h, h'⟩
  exact absurd (Nat.le_trans h.1 h'.2) (by decide)

/-- The witness in words: a firm files a forged certificate for goods under an import restriction, to avoid it; the duties are declared and paid in full. No mitigating circumstances
allow a fine below the range. No amount is in both ranges. -/
theorem conflict : GenuineConflict cl4 cl19 :=
  genuine_of_crossing (t := { witness with loweredDuties := true }) (u := { witness with toAvoidRestriction := false }) collide rfl
    ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: ZPIO čl. 103 st. 3 binds the courts. -/
theorem no_conflict_gravest : ¬ GenuineConflict cl4 (underGravestRule cl4 cl19) := no_conflict_if_gravest_rule _ _

/-- Reading not taken: two misdemeanours, each range bounding its own fine. -/
theorem no_collision_if_two (c : Case) :
    ¬ Collide (mustFineIfTwo "čl. 4 st. 1 tač. c" scope4 true 10000 200000) (mustFineIfTwo "čl. 19 st. 1" scope19 false 500 2000) c :=
  duties_if_two (by decide) c

/-- The filing of a false document as a whole, whatever its effect on duties. -/
def cl19All : Norm Case FineKM := mustFine "čl. 19 st. 1" (fun c => c.legalOrOther = true) 500 2000

/-- Reading not taken: compared with false documents as a whole, čl. 4 is strictly narrower and prevails. -/
theorem settled_if_compared_with_all_false_documents : Settled cl4 cl19All :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { witness with toAvoidRestriction := false }, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3406
