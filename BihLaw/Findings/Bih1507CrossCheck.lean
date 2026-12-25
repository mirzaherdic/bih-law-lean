import BihLaw.Defeasible

/-!
# BIH-1507, cross-check (MH-1417)

Second formalization, written without reading `BihLaw.Findings.Bih1507` or the finding's explanation (`docs/method/cross-check.md`), from the claim in MH-1417 and the
texts in `corpus/`.

**Canton**, čl. 102 st. 1 (12/25): "Inspekcijski nadzor županijski inspektor obavlja na temelju naloga za inspekcijski nadzor ili procjene županijskog inspektora o opravdanosti
provođenja nadzora." The second basis stands alone ('ili'); that the inspector made such an assessment is a fact, so it is no open term.

**Federation**, čl. 90 st. 1: "Inspekcijski nadzor inspektor vrši na osnovu naloga za inspekcijski nadzor." St. 2: "Nalog inspektoru izdaje glavni inspektor." St. 4: where the
supervised person cannot be determined, the inspector issues the order on the spot and the chief inspector verifies it in 24 hours. St. 6: an oral order where urgent
measures are needed for the public interest. Both still need an order. The cantonal čl. 102 st. 4 and 6 have the same two rules, so an 'assessment' is not another name for them.

Orders of the cantonal director (čl. 102 st. 2) are outside the claim and not modelled.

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

namespace BihLaw.Findings.Bih1507CrossCheck

open BihLaw

/-- The cantonal inspection law, 4/09 with 12/25 applied. -/
def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o inspekcijama Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article }

/-- The federal inspection law, in the version read. -/
def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

/-- One inspection to be carried out. -/
structure Situation where
  /-- an inspector of the Županijska uprava za inspekcijske poslove -/
  cantonalInspector : Bool
  /-- the inspection is of the application of a federal regulation -/
  federalRegulation : Bool
  /-- inspection organised inside another body, with a special law providing otherwise (federal čl. 168 st. 3) -/
  otherBody : Bool
  /-- the inspector has assessed that the inspection is justified -/
  assessedJustified : Bool
  /-- the supervised person cannot be clearly determined (st. 4 of both articles) -/
  subjectUndetermined : Bool
  /-- urgent measures are needed (st. 6 of both articles) -/
  urgent : Bool
  /-- imminent danger to life, health, property, the environment or the public interest (federal čl. 50) -/
  danger : Bool
  deriving Repr, DecidableEq

/-- On what basis the inspection is carried out, if it is. -/
inductive Conduct where
  | writtenOrderOfChief
  | oralOrderOfChief
  /-- an order the inspector issues on the spot, to be verified in 24 hours -/
  | ownOrderOnTheSpot
  /-- no order of any kind, only the inspector's assessment -/
  | assessmentOnly
  | notCarriedOut
  deriving Repr, DecidableEq

/-- Federal čl. 168 st. 3: inspection organised inside another administration body, for which a special law provides otherwise. -/
def specialLaw : Exception Situation :=
  { source := fbih "čl. 168 st. 3", holds := fun s => s.otherBody = true }

/-- Federal čl. 50 st. 1: under an imminent danger "inspekcijski nadzor izvršit će najbliži inspektor", with no word on an order. Read in the canton's favour: a full exception. -/
def imminentDanger : Exception Situation :=
  { source := fbih "čl. 50 st. 1", holds := fun s => s.danger = true }

/-- Canton čl. 102 st. 1: may inspect on an order or on their own assessment that the inspection is justified. -/
def cantonal : Norm Situation Conduct :=
  { source := zzh "čl. 102 st. 1"
    enacted := 20250611
    scope := fun s => s.cantonalInspector = true
    deontic := .permission fun s c =>
      c = .writtenOrderOfChief ∨ (c = .oralOrderOfChief ∧ s.urgent = true) ∨ (c = .ownOrderOnTheSpot ∧ s.subjectUndetermined = true) ∨
        (c = .assessmentOnly ∧ s.assessedJustified = true) }

/-- Federal čl. 90 st. 1 and 2, with st. 4 and 6: an inspection only on an order. -/
def federal : Norm Situation Conduct :=
  { source := fbih "čl. 90 st. 1, 2"
    enacted := 20140911
    scope := fun s => s.federalRegulation = true
    exceptions := [specialLaw, imminentDanger]
    deontic := .duty fun s c =>
      c = .notCarriedOut ∨ c = .writtenOrderOfChief ∨ (c = .oralOrderOfChief ∧ s.urgent = true) ∨
        (c = .ownOrderOnTheSpot ∧ s.subjectUndetermined = true) }

/-- A cantonal inspector supervising the application of a federal law at a known business, with no urgency or danger, has assessed that an inspection is justified and has no order. -/
def witness : Situation :=
  { cantonalInspector := true, federalRegulation := true, otherBody := false, assessedJustified := true
    subjectUndetermined := false, urgent := false, danger := false }

/-- In the witness the canton allows the inspection on the assessment alone and the Federation forbids it. The legal orders differ and neither article gives way. -/
theorem conflict : GenuineConflict cantonal federal := by
  refine ⟨witness, ⟨⟨rfl, by simp [cantonal]⟩, ⟨rfl, by simp [federal, specialLaw, imminentDanger, witness]⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  exact ⟨.assessmentOnly, by simp [witness], by simp⟩

/-- Control: every inspection on an order that the canton allows is lawful under the federal law too; only the assessment collides. -/
theorem agree_on_orders (s : Situation) (c : Conduct) (hc : c ≠ .assessmentOnly)
    (h : c = .writtenOrderOfChief ∨ (c = .oralOrderOfChief ∧ s.urgent = true) ∨ (c = .ownOrderOnTheSpot ∧ s.subjectUndetermined = true) ∨
      (c = .assessmentOnly ∧ s.assessedJustified = true)) :
    c = .notCarriedOut ∨ c = .writtenOrderOfChief ∨ (c = .oralOrderOfChief ∧ s.urgent = true) ∨
      (c = .ownOrderOnTheSpot ∧ s.subjectUndetermined = true) := by
  rcases h with h | h | h | h
  · exact Or.inr (Or.inl h)
  · exact Or.inr (Or.inr (Or.inl h))
  · exact Or.inr (Or.inr (Or.inr h))
  · exact absurd h.1 hc

end BihLaw.Findings.Bih1507CrossCheck
