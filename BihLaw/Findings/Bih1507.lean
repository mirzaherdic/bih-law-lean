import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1507: Whether a cantonal inspector in Zapadnohercegovački kanton may inspect without an order: yes, on their own assessment (Zakon o inspekcijama čl. 102 st. 1) vs only on an order of the chief inspector (FBiH Zakon o inspekcijama čl. 90 st. 1, 2)

Formalized in MH-1063. Cantonal law ("ZIŽ"): Narodne novine Županije Zapadnohercegovačke 4/09, 12/25 (12/25 applied in `corpus/`, no
official consolidation). Federal law ("ZI"): Službene novine Federacije BiH 73/14 with the judgment U-1/15 (19/17), which did not touch
the articles used here.

ZIŽ čl. 102 st. 1 (12/25): 'Inspekcijski nadzor županijski inspektor obavlja na temelju naloga za inspekcijski nadzor ili procjene
županijskog inspektora o opravdanosti provođenja nadzora.'

ZI čl. 90 st. 1: 'Inspekcijski nadzor inspektor vrši na osnovu naloga za inspekcijski nadzor.' St. 2: 'Nalog inspektoru izdaje glavni
inspektor.' St. 4 lets the inspector issue and sign the order on the spot 'ako se prema okolnostima ne može jasno odrediti subjekt
nadzora'; st. 6 allows an oral order 'ako postoji potreba za poduzimanjem hitnih mjera radi zaštite javnog interesa'.

**Does ZI part VII bind the cantonal inspector?** Decided once for both batches of MH-1036 (MH-1062, MH-1063): yes, where an article
says 'inspektor' without a level (`Reading.bothLevels`).
* ZI čl. 1 lists 'jedinstveni postupak inspekcijskog nadzora u Federaciji BiH' beside the supervision 'iz nadležnosti federalnih organa
  uprave', not under it; čl. 2 tač. 2 defines 'inspektor' without a level.
* Part VII counts the canton's inspector among its inspectors: čl. 107 st. 2 pays the money from a sale to the budget of the 'nivoa
  vlasti (Federacija, kanton) zavisno od nivoa postupajućeg inspektora'; čl. 101 st. 3 has the budget 'nivoa postupajućeg inspektora'
  bear costs. Where it means one level it says so: 'federalni inspektor' (čl. 88, 136 st. 1, 137 st. 1), 'kantonalni inspektor'
  (čl. 137 st. 2).
* Against: čl. 2 tač. 1 defines 'inspekcijski organ' as the federal one, čl. 178 st. 3 ended only federal laws' rules on the procedure,
  and some articles suit only the Federal Administration (čl. 83).
The witness applies a federal regulation, so the conflict also holds if part VII binds the cantonal inspector only then
(`conflict_narrow`; ZI čl. 158). If it binds federal inspectors only, nothing collides (`no_collision_federal_only`).

**What the federal law could still allow.** ZI čl. 50 st. 1 sends the nearest inspector where there is immediate danger and names no
order: given as an exception. ZI čl. 67 st. 2 has the subject admit the inspection 'u skladu sa nalogom … ili na traženje inspektora':
that is the subject's duty and does not say that the inspector may come without an order. ZI čl. 86 st. 1 leaves to the inspector
whether a person's request is justified; čl. 90 has no exception for such requests. The federal norm accepts any chief's order, so
the cantonal director's order (ZIŽ čl. 102 st. 2) is not counted against anyone.

**Priority.** Two legal orders, and neither provision gives way in its own words: `unsettled_of_order_ne`. ZIŽ čl. 188 gives the
cantonal law precedence over other cantonal rules only.
-/

namespace BihLaw.Findings.Bih1507

/-- Whom the articles of ZI part VII bind where they say 'inspektor' without a level (see the module's comment). -/
inductive Reading where
  /-- Federal and cantonal inspectors, whatever regulations they apply. The reading adopted. -/
  | bothLevels
  /-- Cantonal inspectors only when they apply federal regulations or those of BiH (ZI čl. 158). -/
  | cantonalUnderFederalLaw
  /-- Federal inspectors only (ZI čl. 2 tač. 1). -/
  | federalOnly
  deriving DecidableEq, Repr

/-- The reading binds a cantonal inspector who applies (`fed = true`) or does not apply federal regulations or those of BiH. -/
def Reading.Binds : Reading → Bool → Prop
  | .bothLevels, _ => True
  | .cantonalUnderFederalLaw, fed => fed = true
  | .federalOnly, _ => False

def zizSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o inspekcijama Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09, 12/25", article }

def ziSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o inspekcijama Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 73/14, 19/17 (odluka Ustavnog suda FBiH)", article }

/-- An inspection to be carried out. -/
structure Inspection where
  cantonalInspector : Bool
  /-- The inspector applies federal regulations or those of BiH. -/
  underFederalOrStateLaw : Bool
  /-- The inspected subject cannot be clearly determined beforehand (ZI čl. 90 st. 4). -/
  subjectUnclear : Bool
  /-- Urgent measures are needed to protect the public interest (ZI čl. 90 st. 6). -/
  urgent : Bool
  /-- Immediate danger to health, life, property, environment or the public interest (ZI čl. 50 st. 1). -/
  immediateDanger : Bool
  deriving Repr

/-- On what the inspector carries it out. -/
inductive Ground where
  | writtenOrder
  | oralOrder
  /-- An order the inspector issues and signs on the spot, verified by the chief within 24 hours. -/
  | ownOrderOnSpot
  /-- No order, only the inspector's own assessment that the inspection is justified. -/
  | ownAssessment
  deriving DecidableEq, Repr

/-- ZIŽ čl. 102 st. 1 (quoted above). Condition: a cantonal inspector. Allowed: an inspection on their own assessment, with no order. -/
def withoutOrder : Norm Inspection Ground :=
  { source := zizSource "čl. 102 st. 1"
    scope := fun i => i.cantonalInspector = true
    deontic := .permission fun _ g => g = .ownAssessment }

/-- ZI čl. 90 st. 1, 2, 4, 6 (quoted above). Condition: part VII binds the inspector. Exception: čl. 50 st. 1. Compliant: a written
order; an oral one where urgent; one's own order on the spot where the subject cannot be determined. -/
def onOrder (ρ : Reading) : Norm Inspection Ground :=
  { source := ziSource "čl. 90 st. 1, 2, 4, 6"
    scope := fun i => i.cantonalInspector = true → ρ.Binds i.underFederalOrStateLaw
    exceptions := [{ source := ziSource "čl. 50 st. 1", holds := fun i => i.immediateDanger = true }]
    deontic := .duty fun i g => match g with
      | .writtenOrder => True
      | .oralOrder => i.urgent = true
      | .ownOrderOnSpot => i.subjectUnclear = true
      | .ownAssessment => False }

/-- Every inspection without immediate danger in which part VII binds the cantonal inspector. -/
theorem collide_of (ρ : Reading) (i : Inspection) (hc : i.cantonalInspector = true) (hb : ρ.Binds i.underFederalOrStateLaw)
    (hd : i.immediateDanger = false) : Collide withoutOrder (onOrder ρ) i := by
  refine ⟨Norm.applies_of_no_exceptions rfl hc, ⟨fun _ => hb, ?_⟩, .ownAssessment, rfl, fun h => h⟩
  intro e he
  simp only [onOrder, List.mem_singleton] at he
  subst he
  simp [hd]

/-- A cantonal market inspector passes a known shop in Široki Brijeg, judges an inspection under a federal law justified and carries it
out at once with no order. Nothing is urgent or dangerous. -/
def witness : Inspection :=
  { cantonalInspector := true, underFederalOrStateLaw := true, subjectUnclear := false, urgent := false, immediateDanger := false }

/-- ZIŽ čl. 102 st. 1 allows the witness's inspection on the inspector's own assessment; ZI čl. 90 requires an order. -/
theorem conflict : GenuineConflict withoutOrder (onOrder .bothLevels) :=
  ⟨witness, collide_of _ witness rfl trivial rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same if part VII binds cantonal inspectors only when they apply federal regulations or those of BiH. -/
theorem conflict_narrow : GenuineConflict withoutOrder (onOrder .cantonalUnderFederalLaw) :=
  ⟨witness, collide_of _ witness rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- If part VII binds federal inspectors only, nothing collides. -/
theorem no_collision_federal_only (i : Inspection) : ¬ Collide withoutOrder (onOrder .federalOnly) i :=
  fun ⟨ha, hb, _⟩ => hb.1 ha.1

/-- Control: in immediate danger (ZI čl. 50 st. 1) nothing collides. -/
theorem no_collision_danger (ρ : Reading) (i : Inspection) (h : i.immediateDanger = true) :
    ¬ Collide withoutOrder (onOrder ρ) i :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

end BihLaw.Findings.Bih1507
