import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1510: Inspection outside the inspected person's working hours in Zapadnohercegovački kanton: at any time of day or night (Zakon o inspekcijama čl. 109 st. 1) vs only exceptionally, where a justified need is stated in the order (FBiH Zakon o inspekcijama čl. 96 st. 1)

Formalized in MH-1063. Cantonal law ("ZIŽ"): Narodne novine Županije Zapadnohercegovačke 4/09, 12/25 (12/25 applied in `corpus/`, no
official consolidation). Federal law ("ZI"): Službene novine Federacije BiH 73/14 with the judgment U-1/15 (19/17), which did not touch
the articles used here.

ZIŽ čl. 109 st. 1: 'Županijski inspektor dolazi slobodno i bez prethodne najave u bilo koje doba dana ili noći na mjesta koja su podložna
inspekcijskom nadzoru.'

ZI čl. 96 st. 1: 'Inspektor može vršiti inspekcijski nadzor kod subjekta nadzora bez prethodne najave u bilo koje doba dana i noći u toku
njegovog radnog vremena, na mjestu koje je podložno inspekcijskom nadzoru, a, izuzetno, i izvan radnog vremena ukoliko postoji
opravdana potreba za vršenje inspekcijskog nadzora kako je to navedeno u nalogu za inspekcijski nadzor.'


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

**The federal norm as a prohibition.** 'Izuzetno … ukoliko' allows an inspection outside working hours in one case only, so it forbids it
in the others. Of its two conditions, a justified need and its statement in the order, only the second is encoded: this makes the
federal norm more lenient, and the witness's order does not state the need.

**What ZIŽ says elsewhere.** The heading of čl. 109 is 'Vrijeme obavljanja inspekcijskog nadzora', so 'dolazi' is about carrying out
the inspection. Its st. 3 reckons with the subject's working hours only for an inspection that cannot be finished in them. The content
of the order (čl. 102 st. 3) has no place for a reason to come outside working hours.

**Immediate danger.** ZI čl. 50 st. 1 sends the nearest inspector where there is immediate danger and says nothing of the hour: given as
an exception.

**Priority.** Two legal orders, and neither provision gives way in its own words: `unsettled_of_order_ne`. ZIŽ čl. 188 gives the
cantonal law precedence over other cantonal rules only.
-/

namespace BihLaw.Findings.Bih1510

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

/-- An inspector's visit to a place. -/
structure Visit where
  cantonalInspector : Bool
  /-- The inspector applies federal regulations or those of BiH. -/
  underFederalOrStateLaw : Bool
  /-- The place is subject to inspection (ZIŽ čl. 109 st. 1, ZI čl. 96 st. 1). -/
  placeSubject : Bool
  /-- The time falls in the subject's working hours. -/
  inWorkingHours : Bool
  /-- The order states a justified need to inspect outside working hours. -/
  needInOrder : Bool
  /-- Immediate danger to health, life, property, environment or the public interest (ZI čl. 50 st. 1). -/
  immediateDanger : Bool
  deriving Repr

inductive Act where
  | inspects
  | staysAway
  deriving DecidableEq, Repr

/-- ZIŽ čl. 109 st. 1 (quoted above). Conditions: a cantonal inspector; a place subject to inspection. Allowed: to inspect, whatever the
hour. -/
def anyHour : Norm Visit Act :=
  { source := zizSource "čl. 109 st. 1"
    scope := fun v => v.cantonalInspector = true ∧ v.placeSubject = true
    deontic := .permission fun _ a => a = .inspects }

/-- ZI čl. 96 st. 1 (quoted above). Conditions: part VII binds the inspector; a place subject to inspection, outside the subject's
working hours. Exception: čl. 50 st. 1. Compliant: an inspection only where the order states the justified need. -/
def workingHours (ρ : Reading) : Norm Visit Act :=
  { source := ziSource "čl. 96 st. 1"
    scope := fun v => (v.cantonalInspector = true → ρ.Binds v.underFederalOrStateLaw) ∧ v.placeSubject = true ∧
      v.inWorkingHours = false
    exceptions := [{ source := ziSource "čl. 50 st. 1", holds := fun v => v.immediateDanger = true }]
    deontic := .duty fun v a => a = .inspects → v.needInOrder = true }

/-- Every visit outside working hours, without the need stated in the order and without danger, for which part VII binds the cantonal
inspector. -/
theorem collide_of (ρ : Reading) (v : Visit) (hc : v.cantonalInspector = true) (hb : ρ.Binds v.underFederalOrStateLaw)
    (hp : v.placeSubject = true) (hw : v.inWorkingHours = false) (hn : v.needInOrder = false) (hd : v.immediateDanger = false) :
    Collide anyHour (workingHours ρ) v := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hc, hp⟩, ⟨⟨fun _ => hb, hp, hw⟩, ?_⟩, .inspects, rfl,
    fun h => Bool.noConfusion (hn.symm.trans (h rfl))⟩
  intro e he
  simp only [workingHours, List.mem_singleton] at he
  subst he
  simp [hd]

/-- A cantonal inspector comes at night to a company's closed warehouse in Široki Brijeg to check compliance with a federal law. The
order says nothing about the hour, and there is no danger. -/
def witness : Visit :=
  { cantonalInspector := true, underFederalOrStateLaw := true, placeSubject := true, inWorkingHours := false, needInOrder := false,
    immediateDanger := false }

/-- ZIŽ čl. 109 st. 1 allows the witness's night inspection; ZI čl. 96 st. 1 forbids it, as the order states no need for it. -/
theorem conflict : GenuineConflict anyHour (workingHours .bothLevels) :=
  ⟨witness, collide_of _ witness rfl trivial rfl rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same if part VII binds cantonal inspectors only when they apply federal regulations or those of BiH. -/
theorem conflict_narrow : GenuineConflict anyHour (workingHours .cantonalUnderFederalLaw) :=
  ⟨witness, collide_of _ witness rfl rfl rfl rfl rfl rfl,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- If part VII binds federal inspectors only, nothing collides. -/
theorem no_collision_federal_only (v : Visit) : ¬ Collide anyHour (workingHours .federalOnly) v :=
  fun ⟨ha, hb, _⟩ => hb.1.1 ha.1.1

/-- Control: where the order states the need, nothing collides. -/
theorem no_collision_need_in_order (ρ : Reading) (v : Visit) (h : v.needInOrder = true) :
    ¬ Collide anyHour (workingHours ρ) v :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih1510
