import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1748 (rejected): supervision of the decree on technical properties of buildings by the 'nadležna urbanističko-ekološka inspekcija' (Uredba čl. 18) and by the federal building inspector (Zakon o prostornom planiranju čl. 89 st. 2)

FBiH Uredba o tehničkim svojstvima koje građevine moraju zadovoljavati u pogledu sigurnosti te načinu korištenja i održavanja građevina
(Službene novine Federacije BiH 29/07, 51/08, 99/14); Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i
Hercegovine ("ZPP", 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24); Zakon o inspekcijama Federacije Bosne i Hercegovine ("ZI",
73/14, 19/17). Decided in MH-1274.

* Uredba čl. 18: "Nadzor nad provođenjem odredaba ove Uredbe vrši nadležna urbanističko-ekološka inspekcija."
* ZPP čl. 89 st. 2: "Federalni građevinski inspektor vrši inspekcijski nadzor nad radom sudionika u građenju i održavanju građevine u skladu sa
  propisom Vlade donesenim na osnovu člana 81. st. 2. i 4. ovog Zakona".
* ZI čl. 17 st. 2: "Federalne inspekcije određene ovim zakonom u sastavu su Federalne uprave." Čl. 23: among the chief federal inspectors
  "5. urbanističko-ekološki inspektor". Čl. 24: among the federal inspectors "10) urbanistički inspektor, 11) građevinski inspektor, 12)
  inspektor zaštite okoliša". Čl. 25: among the inspectorates "(5) Federalni urbanističko-ekološki inspektorat".

**Why it is no conflict.** The candidate rested on the statement that no act names an 'urbanističko-ekološka' inspection. The ZI does. It
is the inspectorate for town planning, building and the environment in the Federal Administration for Inspection Affairs: of the eleven
inspectorates of čl. 25 it is the only one a building inspector fits, though the ZI does not print the assignment. The decree names the
inspection, the law names the inspector who acts for it. An act of supervision by the federal building inspector is one by that
inspection, and honours both (`not_genuine`).

**Without that assignment** the result is the same: neither provision says that only the named body supervises ("samo", "isključivo"), and
where each body supervises both are honoured (`apart_if_separate_bodies`). Čl. 18 speaks of the *competent* ("nadležna") inspection, so
it takes the competence from the laws. Only a reading of čl. 18 as an exclusive competence of an inspection without building
inspectors would collide with the law (`conflict_if_exclusive`); no text supports it.
-/

namespace BihLaw.Findings.Bih1748

open BihLaw

/-- A case for supervision. -/
structure Matter where
  /-- it concerns a duty of the decree on technical properties, use and maintenance (made on ZPP čl. 81 st. 4) -/
  underDecree : Bool
  /-- it concerns the work of a participant in building or maintenance (ZPP čl. 89 st. 2) -/
  participantsWork : Bool
  deriving Repr

/-- Who carries out the supervision. -/
structure Supervision where
  /-- the federal building inspector -/
  buildingInspector : Bool
  /-- another inspector of the town-planning and ecology inspection -/
  otherOfInspection : Bool
  deriving Repr

def decreeSrc : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o tehničkim svojstvima koje građevine moraju zadovoljavati u pogledu sigurnosti te načinu korištenja i održavanja građevina",
    gazette := "Službene novine Federacije BiH 29/07, 51/08, 99/14", article := "čl. 18" }

def lawSrc : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24", article := "čl. 89 st. 2" }

/-- Čl. 18 of the decree (quoted above), with ZI čl. 23 to 25. Condition encoded: a duty of the decree. Compliant: an inspector of the town-planning
and ecology inspection supervises, the building inspector or another. -/
def byInspection : Norm Matter Supervision :=
  { source := decreeSrc
    scope := fun m => m.underDecree = true
    deontic := .duty fun _ s => s.buildingInspector = true ∨ s.otherOfInspection = true }

/-- ZPP čl. 89 st. 2 (quoted above). Conditions encoded: the work of a participant in building or maintenance, under the Government's regulation.
Compliant: the federal building inspector supervises. -/
def byBuildingInspector : Norm Matter Supervision :=
  { source := lawSrc
    scope := fun m => m.underDecree = true ∧ m.participantsWork = true
    deontic := .duty fun _ s => s.buildingInspector = true }

/-- Supervision by the federal building inspector honours both, so in no situation is there a conflict. -/
theorem not_genuine : ¬ GenuineConflict byInspection byBuildingInspector :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h ⟨true, false⟩ ⟨Or.inl rfl, rfl⟩

/-- Čl. 18 if the building inspector did not belong to the inspection it names. -/
def bySeparateInspection : Norm Matter Supervision :=
  { byInspection with deontic := .duty fun _ s => s.otherOfInspection = true }

/-- Two bodies can both supervise. -/
theorem apart_if_separate_bodies (m : Matter) : ¬ Collide bySeparateInspection byBuildingInspector m :=
  fun ⟨_, _, h⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

/-- The reading **not** taken: only an inspection without the building inspector may supervise. -/
def byThatInspectionOnly : Norm Matter Supervision :=
  { byInspection with deontic := .duty fun _ s => s.otherOfInspection = true ∧ s.buildingInspector = false }

/-- Only on that reading would the decree and the law collide. -/
theorem conflict_if_exclusive : ∃ m, Collide byThatInspectionOnly byBuildingInspector m :=
  ⟨⟨true, true⟩, Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.2.symm.trans h2)⟩

end BihLaw.Findings.Bih1748
