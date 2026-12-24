import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1509: Undercover checks by a cantonal inspector in Zapadnohercegovački kanton: may use a service or buy goods without showing the card and the order (Zakon o inspekcijama čl. 117a st. 1) vs must introduce themselves with the card before the inspection begins (FBiH Zakon o inspekcijama čl. 94)

Formalized in MH-1063. Cantonal law ("ZIŽ"): Narodne novine Županije Zapadnohercegovačke 4/09, 12/25 (12/25 applied in `corpus/`, no
official consolidation). Federal law ("ZI"): Službene novine Federacije BiH 73/14 with the judgment U-1/15 (19/17), which did not touch
the articles used here.

ZIŽ čl. 117a st. 1 (12/25): 'Ako postoji osnovana sumnja da subjekt nadzora obavlja djelatnost u suprotnosti sa zakonom, županijski
inspektor može, radi utvrđivanja činjeničnog stanja, izvršiti sve potrebne mjere i radnje, koristiti uslugu ili kupiti robu, bez
prethodne najave i predočavanja subjektu nadzora službene iskaznice i naloga za obavljanje inspekcijskog nadzora.' St. 3: 'Nakon
završenog inspekcijskog nadzora iz stavka (1) ovog članka …, županijski inspektor predočava subjektu nadzora službenu iskaznicu …'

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

**The purchase is an inspection.** ZIŽ čl. 117a says so in its heading ('Obavljanje inspekcijskog nadzora bez predstavljanja subjektu
nadzora') and in st. 3, and ZI čl. 2 tač. 3 and čl. 62 st. 1 tač. 4 cover direct observation of the services rendered. ZI has no
exception from čl. 94: part VII up to the record, čl. 60 to 111, was read for one. No federal law in `corpus/` was found to allow an inspector a covert
purchase (searched by words, not read whole); such a law would be an exception for its own field.

**Open term.** 'Osnovana sumnja' is for the inspector to judge, so the theorem takes it as a hypothesis (`suspicion`).

**Priority.** Two legal orders, and neither provision gives way in its own words: `unsettled_of_order_ne`. ZIŽ čl. 188 gives the
cantonal law precedence over other cantonal rules only.
-/

namespace BihLaw.Findings.Bih1509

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

/-- An inspection of a subject. -/
structure Case where
  cantonalInspector : Bool
  /-- The inspector applies federal regulations or those of BiH. -/
  underFederalOrStateLaw : Bool
  /-- Someone is there to whom the inspector can introduce themselves as to the subject (ZI čl. 67 st. 3). -/
  subjectPresent : Bool
  deriving Repr

/-- When the inspector shows the subject the service card. -/
inductive Introduction where
  | beforeInspection
  /-- Only after using the service or buying the goods and establishing the facts. -/
  | afterInspection
  deriving DecidableEq, Repr

/-- ZIŽ čl. 117a st. 1: the reasonable suspicion. -/
def suspicion : OpenTerm Case :=
  { term := "osnovana sumnja da subjekt nadzora obavlja djelatnost u suprotnosti sa zakonom"
    source := zizSource "čl. 117a st. 1"
    decidedBy := "the cantonal inspector, under review on appeal and by the courts"
    why := "the law does not say what makes a suspicion 'osnovana'" }

/-- ZIŽ čl. 117a st. 1, 3 (quoted above). Conditions: a cantonal inspector; the reasonable suspicion. Allowed: to inspect by using a
service or buying goods and show the card only afterwards. -/
def undercover : Norm Case Introduction :=
  { source := zizSource "čl. 117a st. 1, 3"
    scope := fun c => c.cantonalInspector = true ∧ suspicion.Holds c
    deontic := .permission fun _ x => x = .afterInspection }

/-- ZI čl. 94 (quoted above). Conditions: part VII binds the inspector; the subject is there. Compliant: the card is shown before the
inspection begins. -/
def cardFirst (ρ : Reading) : Norm Case Introduction :=
  { source := ziSource "čl. 94"
    scope := fun c => (c.cantonalInspector = true → ρ.Binds c.underFederalOrStateLaw) ∧ c.subjectPresent = true
    deontic := .duty fun _ x => x = .beforeInspection }

/-- Every case of reasonable suspicion in which part VII binds the cantonal inspector and the subject is there. -/
theorem collide_of (ρ : Reading) (c : Case) (hc : c.cantonalInspector = true) (hb : ρ.Binds c.underFederalOrStateLaw)
    (hs : c.subjectPresent = true) (hh : suspicion.Holds c) : Collide undercover (cardFirst ρ) c :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hc, hh⟩, Norm.applies_of_no_exceptions rfl ⟨fun _ => hb, hs⟩,
    .afterInspection, rfl, fun h => Introduction.noConfusion h⟩

/-- A cantonal inspector checking compliance with a federal law suspects a café in Široki Brijeg of not issuing receipts, orders a
coffee, pays and shows the card afterwards. The owner is there. -/
def witness : Case :=
  { cantonalInspector := true, underFederalOrStateLaw := true, subjectPresent := true }

/-- If the suspicion in the witness's case is reasonable, ZIŽ čl. 117a allows the inspector to show the card only after the purchase;
ZI čl. 94 requires it before the inspection begins. -/
theorem conflict (h : Determined [suspicion] witness) : GenuineConflict undercover (cardFirst .bothLevels) :=
  ⟨witness, collide_of _ witness rfl trivial rfl (h _ (List.mem_singleton.2 rfl)),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same if part VII binds cantonal inspectors only when they apply federal regulations or those of BiH. -/
theorem conflict_narrow (h : Determined [suspicion] witness) : GenuineConflict undercover (cardFirst .cantonalUnderFederalLaw) :=
  ⟨witness, collide_of _ witness rfl rfl rfl (h _ (List.mem_singleton.2 rfl)),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- If part VII binds federal inspectors only, nothing collides. -/
theorem no_collision_federal_only (c : Case) : ¬ Collide undercover (cardFirst .federalOnly) c :=
  fun ⟨ha, hb, _⟩ => hb.1.1 ha.1.1

end BihLaw.Findings.Bih1509
