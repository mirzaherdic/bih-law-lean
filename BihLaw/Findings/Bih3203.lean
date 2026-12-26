import BihLaw.Findings.Bih3202

/-!
# BIH-3203: an appeal that does not stay the fine (ZPIO čl. 128 st. 1 and 3) vs a request to the court that voids it (state Zakon o prekršajima čl. 32 st. 2): no genuine conflict

Formalized in MH-2202. **Rejected**, for the reason of BIH-3202; acts, sources and evidence for ZU čl. 68 are in `BihLaw/Findings/Bih3202.lean`.

* ZPIO čl. 128 st. 3: 'Podnošenje žalbe protiv rješenja ne odgađa njegovo izvršenje, niti obustavlja obračunavanje zatezne kamate.' Čl. 137 st. 2 lets the
  execution be put off 'ako porezni obveznik podnese odgovarajuće garancije'.
* ZP čl. 32 st. 2: 'Ako okrivljeni zahtijeva sudsko odlučivanje, sankcije određene u prekršajnom nalogu smatrat će se ništavnim.' Čl. 5 st. 1: whoever is
  accused may ask that a court decide 'ukoliko je zahtjev podnesen u roku koji je propisan zakonom' (eight days, čl. 28 st. 1 tač. l).

The appeal of čl. 128 lies against the decision by which the Authority imposes the sanction in its own procedure. ZU čl. 68 ended that procedure where the ZP
begins to apply, so a fine is then imposed by an order or a court and contested under the ZP.

Situation type: a person fined by the Authority contests the fine within eight days of service, so in time under both laws.
-/

namespace BihLaw.Findings.Bih3203

open BihLaw BihLaw.Findings.Bih3202

/-- A fine contested within eight days of service. -/
structure Contest where
  indirectTax : Bool
  entityLawsApply : Bool
  /-- the taxpayer gave a guarantee for the payment (ZPIO čl. 137 st. 2) -/
  guarantee : Bool
  deriving Repr

/-- What happens to the fine while the contest is pending. -/
inductive Pending where
  | executed
  | void
  | putOff
  deriving DecidableEq, Repr

def guaranteed : Exception Contest := { source := zpioSource "čl. 137 st. 2", holds := fun s => s.guarantee = true }

/-- ZU čl. 68, as in BIH-3202. -/
def procedureEnded : Exception Contest := { source := zuSource, holds := fun s => s.entityLawsApply = true }

/-- ZPIO čl. 128 st. 3 with st. 1. Condition: a fine for an indirect tax misdemeanour. Compliant: it is executed meanwhile. -/
def appeal : Norm Contest Pending :=
  { source := zpioSource "čl. 128 st. 3"
    enacted := 20051231
    scope := fun s => s.indirectTax = true
    exceptions := [guaranteed, procedureEnded]
    overrides := fun _ => True
    deontic := .duty fun _ d => d = .executed }

/-- ZP čl. 32 st. 2 with čl. 5 st. 1. Condition: the ZP applies (čl. 49). Compliant: the fine is void. -/
def request : Norm Contest Pending :=
  { source := zpSource "čl. 32 st. 2"
    enacted := 20070612
    scope := fun s => s.entityLawsApply = true
    deontic := .duty fun _ d => d = .void }

theorem not_genuine : ¬ GenuineConflict appeal request := by
  intro ⟨s, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨procedureEnded, by simp [appeal], h.1.2.1.1⟩) h

/-! ## Control: the reading not taken -/

/-- Čl. 68 ended nothing. -/
def appealGoesOn : Norm Contest Pending :=
  { appeal with scope := fun s => s.indirectTax = true ∧ s.entityLawsApply = true, exceptions := [guaranteed] }

/-- A taxpayer fined 1.000 KM (ZPIO čl. 122 st. 4 tač. b) contests it after five days and gives no guarantee. -/
def witness : Contest := ⟨true, true, false⟩

theorem conflict_if_not_ended : GenuineConflict appealGoesOn request := by
  have h : ¬ Settled appealGoesOn request ∧ ¬ Settled request appealGoesOn := unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => h.2, { witness with indirectTax := false }, rfl, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2⟩ => Pending.noConfusion (h1.symm.trans h2)⟩, h.1, h.2⟩
  intro e he
  simp only [appealGoesOn, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => Bool.noConfusion h

end BihLaw.Findings.Bih3203
