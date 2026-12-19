import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0411, cross-check (MH-632)

Second formalization, written without reading `BihLaw.Findings.Bih0411` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-632 and the texts in `corpus/`.

**The texts.**

* USK Pravilnik o uvjetima za rad Kantonalne bolnice (Službeni glasnik USK 21/17, 24/20), čl. 1: the rulebook sets the
  conditions of space, staff and equipment "koje treba ispunjavati kantonalna bolnica". čl. 3 st. 3 tač. 10: the
  hospital must have the "Odjel anestezije i reanimaciju" [sic]; st. 5: it has a section "za reanimaciju i intenzivno
  liječenje". čl. 43 st. 3: "Odjel anestezije i reanimacije može imati sobu za izolaciju."
* FBiH Pravilnik o bližim uvjetima prostora, opreme i kadra … (Službene novine Federacije BiH 5/20; 1/26 did not
  change the articles read here), čl. 150: "Opća bolnica se može oformiti i obavljati zdravstvenu djelatnost ako
  ispunjava opće uvjete za bolnicu iz čl. 136.-148. ovog pravilnika, te dodatne prostore … kako slijedi: … e) …
  Odjel anesteziologije, reanimatologije i intenzivnog liječenja mora imati sobu za izolaciju." čl. 147 st. 1:
  "Bolnički odjel treba imati sobu za izolaciju pacijenata koji su oboljeli ili se sumnja da boluju od zaraznih
  bolesti." čl. 136 st. 2 counts cantonal hospitals among hospitals.
* FBiH Zakon o zdravstvenoj zaštiti (46/10, 75/13), čl. 100 st. 1: a cantonal hospital is one "koja, pored uslova
  predviđenih za opštu i specijalnu bolnicu, ispunjava posteljne, dijagnostičke i druge uslove utvrđene kantonalnim
  zakonom". So the conditions for a general hospital bind the cantonal hospital.
* USK Zakon o uvjetima za rad Kantonalne bolnice (12/17), čl. 6: the conditions "za opću i specijalnu bolnicu
  propisani Zakonom o zdravstvenoj zaštiti … i Pravilnikom o bližim uvjetima prostora, opreme i kadra …" (it cites the
  rulebook 26/12 … 83/15, which 5/20 čl. 221 repealed and replaced) "primjenjuju se i na Kantonalnu bolnicu". čl. 5 st. 1
  leaves to the cantonal rulebook the conditions "iznad nivoa opće i specijalne bolnice".

**Readings.**

* The USK department "anestezije i reanimacije" (with its intensive-care section) is the department the FBiH rulebook
  calls "anesteziologije, reanimatologije i intenzivnog liječenja": same function, the cantonal rulebook copies the
  federal text of čl. 150 tač. e nearly word for word (the JIL and the anaesthesia ambulance of čl. 43 st. 1, 2), and
  turns 'mora imati' into 'može imati' for the isolation room.
* 'može imati' in a list of conditions the hospital must meet makes the room optional: the cantonal rulebook allows the
  department to work without one (as 'Bolnica može imati i …' elsewhere in such rulebooks).
* FBiH rulebook čl. 137 st. 2: "Uvjeti prostora, kadra i opreme za kantonalnu bolnicu uređuju se kantonalnim propisom
  na osnovu člana 100. Zakona o zdravstvenoj zaštiti." Read with čl. 100 st. 1 it names, which keeps the general-
  hospital conditions and lets the canton add to them ('pored uslova'), and with USK Zakon čl. 5 and 6: the cantonal
  regulation governs the conditions above the general-hospital level; it does not take the cantonal hospital out of
  čl. 150. If čl. 137 st. 2 were read as taking cantonal hospitals out of the federal rulebook entirely, the
  collision would disappear (`no_collision_if_137_excludes`).

**The collision.** The anaesthesia and resuscitation department of the USK Cantonal Hospital without an isolation
room: allowed by čl. 43 st. 3; the federal rulebook (čl. 150 tač. e, through ZZZ čl. 100 st. 1) requires one.

**Priority.** Different legal orders (canton, Federation), neither norm yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0411CrossCheck

open BihLaw

/-- A hospital department. -/
structure Situation where
  /-- the hospital is a general hospital ('opća bolnica', ZZZ čl. 98) -/
  generalHospital : Bool
  /-- the hospital is the USK Cantonal Hospital (USK Zakon čl. 1; Pravilnik čl. 1) -/
  cantonalHospital : Bool
  /-- a hospital (bed) department ('bolnički odjel') -/
  hospitalDepartment : Bool
  /-- the department of anaesthesia, resuscitation and intensive care -/
  anaesthesiaDepartment : Bool
  deriving Repr, DecidableEq

/-- How the department is fitted. -/
structure Conduct where
  isolationRoom : Bool
  deriving Repr, DecidableEq

def uskPravilnik (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pravilnik o uvjetima za rad Kantonalne bolnice",
    gazette := "Službeni glasnik Unsko-sanskog kantona 21/17, 24/20", article }

def fbihPravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama",
    gazette := "Službene novine Federacije BiH 5/20, 1/26", article }

/-- The general-hospital conditions bind the hospital: a general hospital (čl. 150 lead-in), or a cantonal hospital,
which meets them "pored" its own (ZZZ čl. 100 st. 1; USK Zakon o uvjetima za rad Kantonalne bolnice čl. 6). -/
def generalConditionsBind (s : Situation) : Prop :=
  s.generalHospital = true ∨ s.cantonalHospital = true

/-- USK Pravilnik čl. 43 st. 3. Conditions: the "Odjel anestezije i reanimacije" of the cantonal hospital (čl. 1,
čl. 3 st. 3 tač. 10). Permission: it "može imati sobu za izolaciju", so it may work without one. -/
def optionalIsolation : Norm Situation Conduct :=
  { source := uskPravilnik "čl. 43 st. 3"
    scope := fun s => s.cantonalHospital = true ∧ s.anaesthesiaDepartment = true
    deontic := .permission fun _ _ => True }

/-- FBiH Pravilnik čl. 150 tač. e (with ZZZ čl. 100 st. 1). Conditions: the "Odjel anesteziologije, reanimatologije
i intenzivnog liječenja" of a hospital the general-hospital conditions bind. Duty: it "mora imati sobu za
izolaciju". -/
def requiredIsolation : Norm Situation Conduct :=
  { source := fbihPravilnik "čl. 150 tač. e"
    scope := fun s => generalConditionsBind s ∧ s.anaesthesiaDepartment = true
    deontic := .duty fun _ c => c.isolationRoom = true }

/-- FBiH Pravilnik čl. 147 st. 1. Conditions: a "Bolnički odjel" of a hospital the rulebook's general conditions
bind. Duty: it "treba imati sobu za izolaciju". -/
def everyDepartmentIsolation : Norm Situation Conduct :=
  { source := fbihPravilnik "čl. 147 st. 1"
    scope := fun s => generalConditionsBind s ∧ s.hospitalDepartment = true
    deontic := .duty fun _ c => c.isolationRoom = true }

/-- The anaesthesia and resuscitation department (a bed department, with intensive care) of the USK Cantonal
Hospital. -/
def witness : Situation :=
  { generalHospital := false, cantonalHospital := true, hospitalDepartment := true, anaesthesiaDepartment := true }

theorem collide : Collide optionalIsolation requiredIsolation witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩,
    ⟨false⟩, trivial, by decide⟩

theorem unsettled : ¬ Settled optionalIsolation requiredIsolation ∧ ¬ Settled requiredIsolation optionalIsolation :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The anaesthesia and resuscitation department of the USK Cantonal Hospital without an isolation room: the
cantonal rulebook allows it ('može imati', čl. 43 st. 3); the federal rulebook, whose general-hospital conditions the
cantonal hospital must meet (ZZZ čl. 100 st. 1), requires the room ('mora imati', čl. 150 tač. e). Two legal orders,
neither norm yields. -/
theorem conflict : GenuineConflict optionalIsolation requiredIsolation :=
  ⟨witness, collide, unsettled⟩

/-- The same collision with čl. 147 st. 1, the duty for every hospital department. -/
theorem conflict_every_department : GenuineConflict optionalIsolation everyDepartmentIsolation :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl⟩, ⟨false⟩, trivial, by decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other reading of FBiH Pravilnik čl. 137 st. 2: cantonal hospitals taken out of the federal rulebook. -/
def cantonalLeftToCanton : Exception Situation :=
  { source := fbihPravilnik "čl. 137 st. 2", holds := fun s => s.cantonalHospital = true }

/-- On that reading the federal duty does not govern the cantonal hospital: no collision anywhere. -/
theorem no_collision_if_137_excludes (s : Situation) :
    ¬ Collide optionalIsolation { requiredIsolation with exceptions := [cantonalLeftToCanton] } s := by
  intro ⟨ha, hb, _⟩
  exact hb.2 cantonalLeftToCanton (by simp) ha.1.1

end BihLaw.Findings.Bih0411CrossCheck
