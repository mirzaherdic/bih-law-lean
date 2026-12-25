import BihLaw.Defeasible

/-!
# BIH-1508, cross-check (MH-1417)

Second formalization, written without reading `BihLaw.Findings.Bih1508` or the finding's explanation (`docs/method/cross-check.md`), from the claim in MH-1417 and the
texts in `corpus/`.

**Canton**, čl. 105 (4/09): "Prije početka obavljanja inspekcijskog nadzora županijski inspektor će se predstaviti subjektu nadzora uz predočenje službene iskaznice i značke, osim kod
obavljanja inspekcijskih poslova radne inspekcije gdje se radni inspektor predstavlja subjektu nadzora nakon izvršene identifikacije zatečenih djelatnika kod subjekta nadzora, …".

**Federation**, čl. 94: "Prije početka vršenja inspekcijskog nadzora inspektor će se predstaviti subjektu nadzora uz predočenu službenu iskaznicu i značku." No exception for labour
inspection.

**Identification is already inspection.** Establishing the identity of persons is a power used in the inspection (canton čl. 77 st. 2 tač. a; federal čl. 62 st. 1 tač. 1), so an
introduction after it is not one before the inspection begins.

**Could the inspector introduce themselves twice?** The cantonal rule is an exception ('osim') to introducing oneself before the start, and fixes the moment: after the identification.
An earlier introduction is what it takes out, so the duty is read as: after, and not before (`cantonal`, `conflict`). If it is read only as leave to wait, it still allows what the
federal article forbids (`conflict_if_permission`). A reading under which the inspector must do both would leave 'osim' without effect. The duty to introduce
oneself to the identified workers is a separate one, to other persons, and collides with nothing.

**The federal law governs this inspector.** Čl. 1: the law regulates "jedinstveni postupak inspekcijskog nadzora u Federaciji BiH". Čl. 2 tač. 1 defines 'inspekcijski
organ' as a federal body, but tač. 2 defines 'inspektor' as any "državni službenik sa posebnim ovlastima i odgovornostima". Part VII, where the cited article
stands, itself speaks of the cantonal inspector (čl. 137 st. 2, čl. 139: decisions "kantonalnog inspektora" under federal or state regulations) and says 'federalni
inspektor' where it means only that one (čl. 88, čl. 136 st. 1). Čl. 28 st. 12, 47 st. 3 and 158 have cantonal inspections carry out federal regulations. The federal norm is
therefore encoded only for an inspection of the application of a **federal regulation** (`federalRegulation`), where the ground is firmest; nothing is claimed for purely cantonal
regulations. The cantonal law covers the same inspection: čl. 71 st. 1 ("nad primjenom zakona i drugih propisa"), čl. 19 tač. r ("pored nadzora nad primjenom županijskih
propisa, … i drugih propisa").

**Special inspections.** Federal čl. 168 st. 3 lets a special law differ only where inspection is organised inside another administration body; the cantonal Uprava is
a separate inspection administration (čl. 18 st. 2), so that clause is an exception (`otherBody`), not a general yielding.
-/

namespace BihLaw.Findings.Bih1508CrossCheck

open BihLaw

/-- The cantonal inspection law, 4/09 with 12/25 applied. -/
def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o inspekcijama Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article }

/-- The federal inspection law, in the version read. -/
def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

/-- One inspection at a supervised person's premises. -/
structure Situation where
  /-- an inspector of the Županijska uprava za inspekcijske poslove -/
  cantonalInspector : Bool
  /-- the inspection is of the application of a federal regulation -/
  federalRegulation : Bool
  /-- inspection organised inside another body, with a special law providing otherwise (federal čl. 168 st. 3) -/
  otherBody : Bool
  /-- 'inspekcijski poslovi radne inspekcije' (canton čl. 51) -/
  labourInspection : Bool
  /-- workers are found at the supervised person's -/
  workersFound : Bool
  /-- the supervised person is known and can be addressed, in person or through whoever stands for it (else federal čl. 63, canton čl. 80) -/
  subjectReachable : Bool
  deriving Repr, DecidableEq

/-- When the inspector introduces themselves to the supervised person, with card and badge. -/
structure Conduct where
  beforeStart : Bool
  afterIdentification : Bool
  deriving Repr, DecidableEq

/-- Federal čl. 168 st. 3: inspection organised inside another administration body, for which a special law provides otherwise. -/
def specialLaw : Exception Situation :=
  { source := fbih "čl. 168 st. 3", holds := fun s => s.otherBody = true }

/-- The conditions of canton čl. 105 for its second rule. -/
def cantonalScope (s : Situation) : Prop :=
  s.cantonalInspector = true ∧ s.labourInspection = true ∧ s.workersFound = true ∧ s.subjectReachable = true

/-- Canton čl. 105: the labour inspector introduces themselves after identifying the workers found, not before the start. -/
def cantonal : Norm Situation Conduct :=
  { source := zzh "čl. 105"
    enacted := 20090326
    scope := cantonalScope
    deontic := .duty fun _ c => c.afterIdentification = true ∧ c.beforeStart = false }

/-- The weaker reading of canton čl. 105: the labour inspector may wait until the workers are identified. -/
def cantonalLeave : Norm Situation Conduct :=
  { cantonal with deontic := .permission fun _ c => c.afterIdentification = true }

/-- Federal čl. 94: the inspector introduces themselves before the inspection begins. -/
def federal : Norm Situation Conduct :=
  { source := fbih "čl. 94"
    enacted := 20140911
    scope := fun s => s.federalRegulation = true ∧ s.subjectReachable = true
    exceptions := [specialLaw]
    deontic := .duty fun _ c => c.beforeStart = true }

/-- A cantonal labour inspector supervises the application of the federal labour law at an employer who is present, with workers on the premises. -/
def witness : Situation :=
  { cantonalInspector := true, federalRegulation := true, otherBody := false, labourInspection := true, workersFound := true, subjectReachable := true }

theorem federal_applies : federal.applies witness :=
  ⟨⟨rfl, rfl⟩, by simp [federal, specialLaw, witness]⟩

/-- In the witness the introduction must come after the identification and must come before the inspection begins. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, ⟨⟨⟨rfl, rfl, rfl, rfl⟩, by simp [cantonal]⟩, federal_applies,
      fun _ h => Bool.noConfusion (h.1.2.symm.trans h.2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The collision does not depend on reading the cantonal rule as a duty: as a permission it allows an introduction only after the identification, which the federal article forbids. -/
theorem conflict_if_permission : GenuineConflict cantonalLeave federal :=
  ⟨witness, ⟨⟨⟨rfl, rfl, rfl, rfl⟩, by simp [cantonalLeave, cantonal]⟩, federal_applies,
      ⟨⟨false, true⟩, rfl, by simp⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: outside labour inspection the cantonal rule does not govern (čl. 105 then says the same as the federal article). -/
theorem only_labour (s : Situation) (h : s.labourInspection = false) : ¬ GenuineConflictAt cantonal federal s :=
  fun hg => Bool.noConfusion (h.symm.trans hg.1.1.1.2.1)

end BihLaw.Findings.Bih1508CrossCheck
