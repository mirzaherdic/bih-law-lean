import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0461, cross-check (MH-590)

Second formalization, written without reading `BihLaw.Findings.Bih0461` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`. (A broad search of
`findings/findings.json` printed one sentence-level fragment of a related candidate's explanation before this
module was written; the reading below, decisions under federal law and the role of the Zakon o inspekcijama čl.
137 st. 2 and čl. 178 st. 3, had been settled from the articles already. Disclosed in the PR.)

**Cantonal law.** Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26):

* čl. 104 st. 1–2: health inspection is carried out by "zdravstvena inspekcija Ministarstva", through the
  "županijski zdravstveni inspektor" (the cantonal ministry; the law names its Ministarstvo throughout).
* čl. 108c st. 1 (inserted by 7/26 čl. 25): "Protiv rješenja županijskog zdravstvenog inspektora dopuštena je
  žalba koja se podnosi Ministarstvu u roku od osam dana od dana prijema rješenja."; st. 2: the Ministry's decision
  on the appeal is final in administrative procedure.
* čl. 105 st. 1 ("sukladno odredbama ovog i Federalnog zakona o zdravstvenoj zaštiti") and čl. 104 st. 5 (the
  inspectors "primjenjuju važeće propise o inspekcijama i upravnom postupku") say what law the inspectors apply;
  neither makes čl. 108c give way to a federal rule on appeals.

*Reading.* Every decision of the cantonal health inspector, whatever law it is taken under, is appealed to the
cantonal Ministry.

**Federal law.**

* Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13), čl. 202 st. 1: "Protiv rješenja
  kantonalnog zdravstvenog inspektora dopuštena je žalba koja se podnosi direktoru Federalne uprave za inspekcijske
  poslove u roku od osam dana od dana prijema rješenja." With čl. 194 st. 2–3 (cantonal health inspectors
  supervise institutions founded by the canton, a municipality or a private person, and private practice) and
  čl. 199 st. 1 tač. 1 (the inspector bans work to a health worker without a licence).
* Zakon o inspekcijama Federacije Bosne i Hercegovine (Službene novine Federacije BiH 73/14, 19/17), čl. 137 st. 2:
  "O žalbi na rješenje i zaključak kantonalnog inspektora koje je doneseno po federalnim ili propisima BiH rješava
  direktor Federalne uprave." Its čl. 178 st. 3 ended "svi federalni zakoni u dijelu koji regulira jedinstveni
  postupak i procesne radnje inspekcijskog nadzora"; whether that reaches čl. 202 st. 1 is a question of reading,
  but for a decision taken under federal law čl. 137 st. 2 sends the appeal to the same body, so the collision does
  not depend on it. Both are formalized (`conflict`, `conflict_inspections`).

**Same situation.** A decision of the health inspector of Županija Posavska (a canton of the Federation) taken
under the federal Zakon o zdravstvenoj zaštiti, e.g. a ban on work of a health worker without a licence (FBiH čl.
199 st. 1 tač. 1; ZP čl. 108 st. 1 tač. 4 gives the same measure), appealed within eight days, after 7/26 entered
into force.

**Priority.** Canton against Federation: specialis, posterior and `overrides` do not reach across legal orders,
and neither text yields (`unsettled_of_order_ne`).

**Conduct.** The body the appeal is lodged with (and that decides it).
-/

namespace BihLaw.Findings.Bih0461CrossCheck

open BihLaw

inductive Body where
  /-- the Ministry of Županija Posavska (ZP čl. 108c) -/
  | cantonalMinistry
  /-- the director of the Federal Administration for Inspection Affairs -/
  | federalDirector
  /-- the Federal Ministry of Health (appeals against federal inspectors, FBiH čl. 202 st. 2) -/
  | federalMinistry
  deriving Repr, DecidableEq

structure Situation where
  /-- a written decision (rješenje) of a health inspector of Županija Posavska, a cantonal health inspector -/
  cantonalInspectorDecision : Bool
  /-- the decision is taken under federal regulations (or regulations of BiH) -/
  underFederalRegulations : Bool
  /-- the appeal is lodged within eight days of receipt -/
  withinEightDays : Bool
  deriving Repr, DecidableEq

structure Conduct where
  lodgedWith : Body
  deriving Repr, DecidableEq

def zp (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def fbihZzz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

def fbihZoi (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

/-- ZP čl. 108c st. 1: "Protiv rješenja županijskog zdravstvenog inspektora dopuštena je žalba koja se podnosi
Ministarstvu …". Conditions: an appeal against a decision of the cantonal health inspector. Duty: lodged with
(and decided by) the cantonal Ministry. -/
def cantonalAppeal : Norm Situation Conduct :=
  { source := zp "čl. 108c st. 1",
    scope := fun s => s.cantonalInspectorDecision = true ∧ s.withinEightDays = true,
    deontic := .duty fun _ c => c.lodgedWith = .cantonalMinistry }

/-- FBiH Zakon o zdravstvenoj zaštiti čl. 202 st. 1: "Protiv rješenja kantonalnog zdravstvenog inspektora
dopuštena je žalba koja se podnosi direktoru Federalne uprave za inspekcijske poslove …". Conditions: an appeal
against a decision of a cantonal health inspector. Duty: lodged with the director. -/
def federalAppeal : Norm Situation Conduct :=
  { source := fbihZzz "čl. 202 st. 1",
    scope := fun s => s.cantonalInspectorDecision = true ∧ s.withinEightDays = true,
    deontic := .duty fun _ c => c.lodgedWith = .federalDirector }

/-- Zakon o inspekcijama FBiH čl. 137 st. 2: "O žalbi na rješenje i zaključak kantonalnog inspektora koje je
doneseno po federalnim ili propisima BiH rješava direktor Federalne uprave." Conditions: an appeal against a
cantonal inspector's decision taken under federal (or BiH) regulations. Duty: decided by the director. -/
def inspectionsAppeal : Norm Situation Conduct :=
  { source := fbihZoi "čl. 137 st. 2",
    scope := fun s => s.cantonalInspectorDecision = true ∧ s.underFederalRegulations = true,
    deontic := .duty fun _ c => c.lodgedWith = .federalDirector }

/-- The Posavina health inspector bans a doctor without a licence from working (FBiH ZZZ čl. 199 st. 1 tač. 1),
and the doctor appeals within eight days. -/
def witness : Situation :=
  { cantonalInspectorDecision := true, underFederalRegulations := true, withinEightDays := true }

theorem cantonal_applies : cantonalAppeal.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem federal_applies : federalAppeal.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem inspections_applies : inspectionsAppeal.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem clash : Deontic.Clash cantonalAppeal.deontic federalAppeal.deontic witness := by
  intro c ⟨h1, h2⟩
  simp only at h1 h2
  rw [h1] at h2
  exact Body.noConfusion h2

theorem clash_inspections : Deontic.Clash cantonalAppeal.deontic inspectionsAppeal.deontic witness := by
  intro c ⟨h1, h2⟩
  simp only at h1 h2
  rw [h1] at h2
  exact Body.noConfusion h2

theorem unsettled : ¬ Settled cantonalAppeal federalAppeal ∧ ¬ Settled federalAppeal cantonalAppeal :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

theorem unsettled_inspections :
    ¬ Settled cantonalAppeal inspectionsAppeal ∧ ¬ Settled inspectionsAppeal cantonalAppeal :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- An appeal against the Posavina health inspector's decision banning work to an unlicensed doctor: the
cantonal law sends it to the cantonal Ministry (čl. 108c st. 1), the federal health law to the director of the
Federal Administration for Inspection Affairs (čl. 202 st. 1). No body honours both. Canton and Federation,
neither yielding: genuine. -/
theorem conflict : GenuineConflict cantonalAppeal federalAppeal :=
  ⟨witness, ⟨cantonal_applies, federal_applies, clash⟩, unsettled⟩

/-- The same collision with the Zakon o inspekcijama čl. 137 st. 2, which holds even if its čl. 178 st. 3 ended
čl. 202 st. 1 of the health law as a procedural rule. -/
theorem conflict_inspections : GenuineConflict cantonalAppeal inspectionsAppeal :=
  ⟨witness, ⟨cantonal_applies, inspections_applies, clash_inspections⟩, unsettled_inspections⟩

/-! ## Controls -/

/-- A decision under cantonal regulations only is outside čl. 137 st. 2 (only čl. 202 st. 1 still collides). -/
theorem no_collision_inspections_cantonal_only :
    ¬ Collide cantonalAppeal inspectionsAppeal { witness with underFederalRegulations := false } := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  exact Bool.noConfusion h

theorem collide_federal_cantonal_only :
    Collide cantonalAppeal federalAppeal { witness with underFederalRegulations := false } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun c ⟨h1, h2⟩ => by simp only at h1 h2; rw [h1] at h2; exact Body.noConfusion h2⟩

end BihLaw.Findings.Bih0461CrossCheck
