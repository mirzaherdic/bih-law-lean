import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0884: a general hospital without a paediatrics unit where a children's hospital is near (Kanton 10 Zakon o zdravstvenoj zaštiti čl. 64 st. 3) vs a general hospital must have an organised hospital department for paediatrics (FBiH Pravilnik o bližim uvjetima prostora, opreme i kadra čl. 149 st. 2; FBiH Zakon o zdravstvenoj zaštiti čl. 98 st. 1)

Formalized in MH-831.

Kanton 10 Zakon o zdravstvenoj zaštiti (Narodne novine Hercegbosanske županije 11/05, 10/22; čl. 64 is the 11/05 text):
* čl. 64 st. 2: 'Opća bolnica je zdravstvena ustanova koja … ima i specijalističko-konzultativnu službu i posteljne
  mogućnosti, najmanje za područje interne medicine, kirurgije, pedijatrije, ginekologije i porodiljstva.'
* čl. 64 st. 3: '… Ako u mjestu ili neposrednoj blizini opće bolnice postoji dječja bolnica, opća bolnica ne mora imati
  jedinicu za pedijatriju.'

FBiH Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13):
* čl. 98 st. 1: 'Opšta bolnica je zdravstvena ustanova koja obavlja najmanje djelatnosti hirurgije, interne medicine,
  pedijatrije, te ginekologije i porođajnog i ima posteljne, dijagnostičke i druge mogućnosti prilagođene svojoj namjeni.'
* čl. 55 st. 4: the conditions of premises, equipment and staff are set by the federal minister's rulebook; čl. 57 st. 1
  and 3: an institution may work only once the competent minister, for a municipality's, a canton's or a private one the
  cantonal minister, establishes by rješenje that the conditions are met.

FBiH Pravilnik (Službene novine Federacije BiH 5/20, 1/26), issued under čl. 55 st. 4:
* čl. 1 st. 2: its conditions 'predstavljaju minimum uvjeta koje mora ispunjavati zdravstvena ustanova'.
* čl. 149 st. 1 repeats the definition; st. 2: 'Opća bolnica mora imati organizirane bolničke odjele za djelatnosti iz
  stava (1) ovog člana, …'.
* čl. 219: institutions 'koje odobrenje za obavljanje djelatnosti nisu stekle u skladu sa ranijim propisima iz ove
  oblasti' align their work within 12 months. A contrario, a hospital approved under the earlier rules may keep to them;
  such a hospital is an `Exception` to čl. 149 st. 2 here, and the witness is a new one. Čl. 220 (applications filed before
  the Pravilnik) is covered by the same flag.

Modelling choices.
* Conduct: the organisation of the hospital: whether it has a paediatrics unit or department, and whether it performs the
  activity of paediatrics.
* 'jedinica za pedijatriju' is the organisational unit for that field, of which the 'bolnički odjel' is the kind the
  Pravilnik asks for: a hospital with no unit has no department (`Organisation.department` implies `Organisation.unit`,
  stated in `allowed_lacks_department`).
* Čl. 98 st. 1 is a definition. Read with čl. 57 it is also a condition: what is founded and approved as a general hospital
  performs at least the four activities. An activity done with no unit at all is conceivable under the law alone, so the
  main theorem is against the Pravilnik; `conflict_law` is the collision with the law, for a hospital that, as čl. 64 st. 3
  lets it, has no unit and leaves paediatrics to the children's hospital.
* Čl. 64 st. 3 is the exception to st. 2 inside the cantonal act; the two are not compared.
* Priority: two legal orders, so *specialis* and *posterior* do not order them; no clause gives way. Both govern the case:
  the federal law applies 'na teritoriji Federacije' (čl. 1), and čl. 57 st. 3 names cantonal, municipal and private
  institutions.
-/

namespace BihLaw.Findings.Bih0884

open BihLaw

/-- A health institution in Kanton 10 that is to be founded or works. -/
structure Hospital where
  /-- 'opća bolnica' / 'opšta bolnica' -/
  general : Bool
  /-- 'u mjestu ili neposrednoj blizini opće bolnice postoji dječja bolnica' -/
  childrensHospitalNear : Bool
  /-- Approved, or its application filed, under the rules before the Pravilnik 5/20 (its čl. 219, 220). -/
  underEarlierRules : Bool
  deriving DecidableEq, Repr

/-- How the hospital is organised as to paediatrics. -/
structure Organisation where
  /-- Any unit for paediatrics ('jedinica za pedijatriju'). -/
  unit : Bool
  /-- The unit is an organised hospital department ('organiziran bolnički odjel'). -/
  isDepartment : Bool
  /-- The hospital performs the activity of paediatrics ('obavlja … djelatnosti … pedijatrije'). -/
  performs : Bool
  deriving DecidableEq, Repr

/-- A department is a unit organised as one. -/
def Organisation.department (o : Organisation) : Prop := o.unit = true ∧ o.isDepartment = true

/-- Kanton 10 čl. 64 st. 3, second sentence (quoted above).

Conditions encoded: a general hospital; a children's hospital in the place or its immediate vicinity. Allows: having no
unit for paediatrics. -/
def cantonal : Norm Hospital Organisation :=
  { source :=
      { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article := "čl. 64 st. 3" }
    enacted := 20051228
    scope := fun h => h.general = true ∧ h.childrensHospitalNear = true
    deontic := .permission fun _ o => o.unit = false }

def pravilnikSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama",
    gazette := "Službene novine Federacije BiH 5/20, 1/26", article }

/-- Pravilnik čl. 219 and 220: hospitals approved, or whose application was filed, under the earlier rules. -/
def earlierRules : Exception Hospital :=
  { source := pravilnikSource "čl. 219, 220", holds := fun h => h.underEarlierRules = true }

/-- FBiH Pravilnik čl. 149 st. 2 (quoted above).

Conditions encoded: a general hospital; exception čl. 219, 220. Compliant: an organised hospital department for paediatrics
(the other departments st. 2 asks for are not in issue). -/
def pravilnik : Norm Hospital Organisation :=
  { source := pravilnikSource "čl. 149 st. 2"
    enacted := 20200130
    scope := fun h => h.general = true
    exceptions := [earlierRules]
    deontic := .duty fun _ o => o.department }

/-- FBiH law čl. 98 st. 1 (quoted above), read with čl. 57 as a condition of a general hospital.

Conditions encoded: a general hospital. Compliant: it performs the activity of paediatrics (the other three activities are
not in issue). -/
def federalLaw : Norm Hospital Organisation :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
        gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 98 st. 1" }
    enacted := 20100810
    scope := fun h => h.general = true
    deontic := .duty fun _ o => o.performs = true }

/-- Whatever čl. 64 st. 3 allows lacks the department of the Pravilnik. -/
theorem allowed_lacks_department (o : Organisation) (h : o.unit = false) : ¬ o.department :=
  fun d => Bool.noConfusion (h.symm.trans d.1)

/-- Witness: a new general hospital founded in 2026 in a place where a children's hospital works. -/
def witness : Hospital := { general := true, childrensHospitalNear := true, underEarlierRules := false }

/-- The hospital has no paediatrics unit and leaves paediatrics to the children's hospital. -/
def withoutPaediatrics : Organisation := { unit := false, isDepartment := false, performs := false }

/-- A general hospital is founded in Kanton 10 in 2026 near a children's hospital, with no unit for paediatrics. Čl. 64
st. 3 of the cantonal law allows it; the Pravilnik requires every general hospital to have an organised department for
paediatrics. The norms are of two legal orders and neither yields: genuine. -/
theorem conflict : GenuineConflict cantonal pravilnik :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨rfl, by simp [pravilnik, earlierRules, witness]⟩,
    withoutPaediatrics, rfl, allowed_lacks_department _ rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same hospital against the federal law itself: it does not perform one of the four activities every general hospital
performs. -/
theorem conflict_law : GenuineConflict cantonal federalLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    withoutPaediatrics, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with no children's hospital near, the cantonal law allows nothing and the texts agree. -/
theorem no_collision_without_childrens_hospital (h : Hospital) (hn : h.childrensHospitalNear = false) :
    ¬ Collide cantonal pravilnik h :=
  fun ⟨hc, _, _⟩ => Bool.noConfusion (hn.symm.trans hc.1.2)

/-- Control: a hospital approved under the earlier rules is outside čl. 149 st. 2 as read here. -/
theorem no_collision_earlier_rules (h : Hospital) (he : h.underEarlierRules = true) :
    ¬ Collide cantonal pravilnik h :=
  not_collide_of_defeated_right ⟨earlierRules, List.Mem.head _, he⟩

end BihLaw.Findings.Bih0884
