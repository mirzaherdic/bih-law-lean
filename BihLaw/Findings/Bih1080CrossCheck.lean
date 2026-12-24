import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1080, cross-check (MH-1224)

Second formalization, written without reading `BihLaw.Findings.Bih1080` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in
`corpus/canton-srednjobosanski/zakon-o-predskolskom-odgoju-i-obrazovanju/` (10/17 with 11/21 applied; 11/21 changed only
čl. 25 and 32 and added čl. 32a) and
`corpus/state/okvirni-zakon-o-predskolskom-odgoju-i-obrazovanju-u-bosni-i-hercegovini/` (88/07, no amending law).

**Why the state norm binds the canton's institutions.** State čl. 3: the competent authorities of the cantons and the
registered preschool institutions "obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom"; čl. 51:
the cantons "obavezni su donijeti svoje zakone i uskladiti ih s ovim zakonom" within six months.

**Readings.**

* The canton allows ("može biti imenovano lice koje …") a degree from the four fields of the state law "ili drugih
  društvenih nauka", with the general conditions of law and five years of educational work after graduation.
* The state law lists the four fields exhaustively ("mora imati"); its one exception is the outstanding teacher proven in
  practice. Čl. 37 st. 1 leaves the cantons the *procedure* of appointment, not the qualification.
* The transitional rules (state čl. 54 st. 3, staff with an inadequate degree; canton čl. 75 st. 4, a director found in
  office stays until the end of the term) concern people already employed. The state one is an `Exception` here; the
  cantonal one is not the permission examined. The situation is an appointment of a director, not of an acting one
  (canton čl. 58), in a preschool institution (a playroom is not one, canton čl. 32 st. 4).

**Priority.** Two legal orders, no clause of either text yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih1080CrossCheck

open BihLaw

def sbkSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službene novine Srednjobosanskog kantona 10/17, 11/21", article }

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

/-- The field of the candidate's higher-education degree. -/
inductive Field where
  | preschool | pedagogy | specialPedagogy | psychology
  /-- "drugih društvenih nauka": a social science other than the four -/
  | otherSocialScience
  | otherField
  deriving Repr, DecidableEq

/-- A candidate considered for appointment as director of an institution. -/
structure Situation where
  /-- the institution is a registered preschool institution in the canton, public or private -/
  preschoolInstitution : Bool
  /-- "visoko obrazovanje" / "visoku stručnu spremu", and its field; `none` without one -/
  degree : Option Field
  /-- canton: "općih uvjeta predviđenih zakonom" -/
  generalConditions : Bool
  /-- canton: years "na odgojno-obrazovnim poslovima nakon diplomiranja" -/
  yearsAfterDegree : Nat
  /-- both: "istaknuti, u praksi dokazani nastavnik predškolskog odgoja i obrazovanja" -/
  outstandingPreschoolTeacher : Bool
  /-- state čl. 54 st. 3: already employed when the law took effect, under a transitional rule for inadequate degrees -/
  transitionalStaff : Bool
  deriving Repr, DecidableEq

/-- Whether the candidate is appointed director. -/
structure Conduct where
  appointed : Bool
  deriving Repr, DecidableEq

/-- State čl. 37 st. 2: "iz oblasti predškolskog odgoja, pedagogije, specijalne pedagogije ili psihologije". -/
def stateField : Field → Bool
  | .preschool | .pedagogy | .specialPedagogy | .psychology => true
  | _ => false

/-- Canton čl. 57 st. 2: the same four "ili drugih društvenih nauka". -/
def cantonField : Field → Bool
  | .otherField => false
  | _ => true

/-- Canton čl. 57 st. 2: "Direktorom predškolske ustanove može biti imenovano lice koje, osim općih uvjeta predviđenih
zakonom, ima visoko obrazovanje iz oblasti predškolskoga odgoja, pedagogije, specijalne pedagogije, psihologije ili
drugih društvenih nauka, te najmanje pet godina radnoga iskustva na odgojno-obrazovnim poslovima nakon diplomiranja, a
iznimno, direktorom predškolske ustanove može biti imenovan istaknuti, u praksi dokazani nastavnik predškolskoga odgoja i
obrazovanja." -/
def cantonMayAppoint : Norm Situation Conduct :=
  { source := sbkSrc "čl. 57 st. 2",
    enacted := 20170816,
    scope := fun s => s.preschoolInstitution = true ∧
      ((s.generalConditions = true ∧ s.degree.any cantonField = true ∧ 5 ≤ s.yearsAfterDegree) ∨
        s.outstandingPreschoolTeacher = true),
    deontic := .permission fun _ c => c.appointed = true }

/-- State čl. 37 st. 2: "Direktor predškolske ustanove mora imati visoku stručnu spremu iz oblasti predškolskog odgoja,
pedagogije, specijalne pedagogije ili psihologije." Duty: no one without such a degree is appointed. Exceptions: the
paragraph's second sentence ("Izuzetno, za direktora predškolske ustanove može biti imenovan istaknuti, u praksi dokazani
nastavnik predškolskog odgoja i obrazovanja") and čl. 54 st. 3 (staff in a transitional period). Čl. 53 st. 2: private
institutions too. -/
def stateDegree : Norm Situation Conduct :=
  { source := stateSrc "čl. 37 st. 2",
    enacted := 20071121,
    scope := fun s => s.preschoolInstitution = true,
    exceptions :=
      [{ source := stateSrc "čl. 37 st. 2", holds := fun s => s.outstandingPreschoolTeacher = true },
       { source := stateSrc "čl. 54 st. 3", holds := fun s => s.transitionalStaff = true }],
    deontic := .duty fun s c => c.appointed = true → s.degree.any stateField = true }

/-- A sociologist with six years of educational work after the degree, meeting the general conditions, no preschool
teacher and not on transitional terms. -/
def witness : Situation :=
  { preschoolInstitution := true, degree := some .otherSocialScience, generalConditions := true, yearsAfterDegree := 6,
    outstandingPreschoolTeacher := false, transitionalStaff := false }

theorem collide : Collide cantonMayAppoint stateDegree witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl ⟨rfl, rfl, by decide⟩⟩, ⟨rfl, ?_⟩, ⟨true⟩, rfl, ?_⟩
  · intro e he
    simp [stateDegree] at he
    rcases he with rfl | rfl <;> intro h <;> cases h
  · intro h
    exact absurd (h rfl) (by decide)

theorem unsettled : ¬ Settled cantonMayAppoint stateDegree ∧ ¬ Settled stateDegree cantonMayAppoint :=
  unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-- A sociologist with six years of educational work is a candidate for director of a preschool institution: canton čl. 57
st. 2 allows the appointment ("drugih društvenih nauka"); state čl. 37 st. 2 forbids it, the degree being in none of its
four fields and the exception for the outstanding preschool teacher not being met. -/
theorem conflict : GenuineConflict cantonMayAppoint stateDegree :=
  ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- With a degree in one of the four fields nothing collides. -/
theorem no_collision_state_field (s : Situation) (h : s.degree.any stateField = true) :
    ¬ Collide cantonMayAppoint stateDegree s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => h

/-- An outstanding preschool teacher may be appointed under both laws. -/
theorem no_collision_outstanding (s : Situation) (h : s.outstandingPreschoolTeacher = true) :
    ¬ Collide cantonMayAppoint stateDegree s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

end BihLaw.Findings.Bih1080CrossCheck
