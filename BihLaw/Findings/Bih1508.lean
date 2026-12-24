import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1508: When a cantonal labour inspector in Zapadnohercegovački kanton introduces themselves with card and badge: after identifying the workers found (Zakon o inspekcijama čl. 105) vs before the inspection begins (FBiH Zakon o inspekcijama čl. 94)

Formalized in MH-1063. Cantonal law ("ZIŽ"): Narodne novine Županije Zapadnohercegovačke 4/09, 12/25 (12/25 applied in `corpus/`, no
official consolidation). Federal law ("ZI"): Službene novine Federacije BiH 73/14 with the judgment U-1/15 (19/17), which did not touch
the articles used here.

ZIŽ čl. 105: 'Prije početka obavljanja inspekcijskog nadzora županijski inspektor će se predstaviti subjektu nadzora uz predočenje
službene iskaznice i značke, osim kod obavljanja inspekcijskih poslova radne inspekcije gdje se radni inspektor predstavlja subjektu
nadzora nakon izvršene identifikacije zatečenih djelatnika kod subjekta nadzora, s tim što je inspektor dužan predstaviti se
predočenjem službene iskaznice i značke identificiranim djelatnicima.'

ZI čl. 94: 'Prije početka vršenja inspekcijskog nadzora inspektor će se predstaviti subjektu nadzora uz predočenu službenu iskaznicu i
značku.'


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

**Identifying the workers belongs to the inspection.** Establishing the identity of the subject and of other persons is the first of
the inspector's powers in it (ZI čl. 62 st. 1 tač. 1), and ZIŽ čl. 105 itself writes the labour inspector's case as an exception to
'prije početka obavljanja inspekcijskog nadzora'. So the inspection has begun, at the latest, when the workers are identified
(`Visit.begun`). If the identification is held to come before the inspection proper, both orders can be kept
(`compatible_if_identification_precedes`).

**Kind.** ZIŽ čl. 105 is read as a duty ('se … predstavlja … nakon'). Read as leave to introduce oneself later it collides too
(`conflict_as_permission`). ZIŽ čl. 105 adds that the card is shown to the identified workers: that is also after the identification.

**Priority.** Two legal orders, and neither provision gives way in its own words: `unsettled_of_order_ne`. ZIŽ čl. 188 gives the
cantonal law precedence over other cantonal rules only.
-/

namespace BihLaw.Findings.Bih1508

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

/-- An inspector's visit to a subject. -/
structure Case where
  cantonalInspector : Bool
  /-- The inspector applies federal regulations or those of BiH. -/
  underFederalOrStateLaw : Bool
  /-- The inspector carries out the tasks of the labour inspection. -/
  labourInspection : Bool
  /-- Workers are found at the subject's place. -/
  workersFound : Bool
  /-- Someone is there to whom the inspector can introduce themselves as to the subject (ZI čl. 67 st. 3). -/
  subjectPresent : Bool
  deriving Repr

/-- The order of events in a visit, as moments in time. -/
structure Visit where
  /-- The inspection begins. -/
  start : Nat
  /-- The workers found have been identified. -/
  identified : Nat
  /-- The inspector introduces themselves to the subject with card and badge. -/
  introduced : Nat
  /-- Identifying the workers is an act of the inspection (see the module's comment). -/
  begun : start ≤ identified

/-- ZIŽ čl. 105, second half (quoted above). Conditions: a cantonal inspector doing labour inspection, workers found, the subject there.
Compliant: the introduction to the subject follows the identification. -/
def afterIdentification : Norm Case Visit :=
  { source := zizSource "čl. 105"
    scope := fun c => c.cantonalInspector = true ∧ c.labourInspection = true ∧ c.workersFound = true ∧ c.subjectPresent = true
    deontic := .duty fun _ v => v.identified < v.introduced }

/-- The same words read as a permission. -/
def mayAfterIdentification : Norm Case Visit :=
  { afterIdentification with deontic := .permission fun _ v => v.identified < v.introduced }

/-- ZI čl. 94 (quoted above). Conditions: part VII binds the inspector; the subject is there. Compliant: the introduction precedes the
beginning of the inspection. -/
def beforeStart (ρ : Reading) : Norm Case Visit :=
  { source := ziSource "čl. 94"
    scope := fun c => (c.cantonalInspector = true → ρ.Binds c.underFederalOrStateLaw) ∧ c.subjectPresent = true
    deontic := .duty fun _ v => v.introduced < v.start }

/-- Every labour inspection with workers found in which part VII binds the cantonal inspector. -/
theorem collide_of (ρ : Reading) (c : Case) (hc : c.cantonalInspector = true) (hb : ρ.Binds c.underFederalOrStateLaw)
    (hl : c.labourInspection = true) (hw : c.workersFound = true) (hs : c.subjectPresent = true) :
    Collide afterIdentification (beforeStart ρ) c :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hc, hl, hw, hs⟩, Norm.applies_of_no_exceptions rfl ⟨fun _ => hb, hs⟩,
    fun v ⟨h1, h2⟩ => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (Nat.lt_trans h1 h2) v.begun)⟩

/-- A cantonal labour inspector enters a building site in Široki Brijeg to check compliance with the FBiH labour law. Workers are found
there and the employer's responsible person is present. -/
def witness : Case :=
  { cantonalInspector := true, underFederalOrStateLaw := true, labourInspection := true, workersFound := true, subjectPresent := true }

/-- On the witness's site ZIŽ čl. 105 has the inspector first identify the workers and then introduce themselves to the employer; ZI
čl. 94 has the introduction come before the inspection, of which the identification is a part. -/
theorem conflict : GenuineConflict afterIdentification (beforeStart .bothLevels) :=
  ⟨witness, collide_of _ witness rfl trivial rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same if part VII binds cantonal inspectors only when they apply federal regulations or those of BiH. -/
theorem conflict_narrow : GenuineConflict afterIdentification (beforeStart .cantonalUnderFederalLaw) :=
  ⟨witness, collide_of _ witness rfl rfl rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same if ZIŽ čl. 105 only allows the later introduction. -/
theorem conflict_as_permission : GenuineConflict mayAfterIdentification (beforeStart .bothLevels) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨fun _ => trivial, rfl⟩,
    ⟨⟨1, 1, 2, by decide⟩, by show 1 < 2; decide, by show ¬ 2 < 1; decide⟩⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- If part VII binds federal inspectors only, nothing collides. -/
theorem no_collision_federal_only (c : Case) : ¬ Collide afterIdentification (beforeStart .federalOnly) c :=
  fun ⟨ha, hb, _⟩ => hb.1.1 ha.1.1

/-- Were the workers identified before the inspection begins, the introduction could follow the one and precede the other. -/
theorem compatible_if_identification_precedes :
    ∃ start identified introduced : Nat, identified < introduced ∧ introduced < start :=
  ⟨3, 1, 2, by decide, by decide⟩

end BihLaw.Findings.Bih1508
