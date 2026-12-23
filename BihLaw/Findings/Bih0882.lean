import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0882: appointment of the doctors who establish the fact, time and cause of deaths outside a health institution: by the competent municipal administrative body (HBŽ Zakon o zdravstvenoj zaštiti čl. 118 st. 1) vs by the cantonal ministry (FBiH Zakon o zdravstvenoj zaštiti čl. 205 st. 1)

Kanton 10 (Hercegbosanska županija): Zakon o zdravstvenoj zaštiti (Narodne novine Hercegbosanske županije 11/05, 10/22;
11/05 with 10/22 applied in `corpus/`, not an official consolidation). Federation: Zakon o zdravstvenoj zaštiti (Službene
novine Federacije BiH 46/10, 75/13; 75/13 replaces only čl. 53). Formalized in MH-829.

Dates. Cantonal čl. 118 and 139 are the text of 11/05 (in force 28 December 2005, čl. 141), untouched by 10/22. Federal
čl. 205 and 245 are the text of 46/10 (in force 10 August 2010, čl. 249). The witness is of 2026.

Why both texts govern the case. Both name the same function, establishing 'nastup, vrijeme i uzrok smrti' of persons who
died 'izvan zdravstvene ustanove'; the federal one 'na području kantona', the cantonal one on the canton's territory. For
deaths in an institution both leave it to the institution's own doctor (cantonal čl. 118 st. 3, federal čl. 205 st. 2).

The reading: the appointment is exclusive. 'Imenuje' is read as giving the appointment to the body named. If each body
could appoint its own persons beside the other's, both texts could be met by two sets of appointees. The federal law speaks
against that: the ministry's appointees are those who establish the deaths outside institutions 'na području kantona', in
the number needed ('potreban broj'), and čl. 245 lets the persons appointed by the municipal body work only 'do imenovanja
potrebnog broja doktora medicine, u skladu s odredbama ovog zakona'. The cantonal čl. 118 st. 2 likewise treats the
municipal list as the list of the mrtvozornici, sent to courts and police. The reading is stated in `explanation`.

The transitional clauses are exceptions (`Service`). Federal čl. 245 keeps the municipal body's earlier appointees at work
until the new appointments; cantonal čl. 139 does the same for those appointed before the cantonal law. Neither lets the
municipal body make new appointments, which is the witness.

Why no reconciling rule decides. Two legal orders (`unsettled_of_order_ne`); neither article defers to the other's law. No
priority clause of the Constitution is encoded, as in BIH-0458 and BIH-0460.

Modelling choices.
* Situation: where the deaths occur that the appointee is to establish, and whether a new appointment is made or earlier
  appointees carry on. Conduct: who appoints, and whether the appointee is a doctor of medicine or another health worker.
* The cantonal norm also allows 'drugog zdravstvenog djelatnika'; the federal one says 'doktora medicine'. The collision
  does not rest on that difference (the witness's clash is over the appointing body whoever is appointed).
-/

namespace BihLaw.Findings.Bih0882

open BihLaw

/-- How the service is staffed. -/
inductive Service where
  /-- A new appointment is made. -/
  | newAppointment
  /-- Persons the municipal body appointed before the cantonal law (before 28 December 2005) carry on. -/
  | appointedBeforeCantonalLaw
  /-- Persons the municipal body appointed under the cantonal law, before the federal law of 2010, carry on. -/
  | appointedBeforeFederalLaw
  deriving DecidableEq, Repr

/-- The deaths to be examined in an area of Kanton 10. -/
structure Case where
  /-- The persons died outside a health institution. -/
  outsideInstitution : Bool
  service : Service
  deriving Repr

/-- The body that appoints. -/
inductive Body where
  /-- 'Nadležno općinsko tijelo uprave'. -/
  | municipalBody
  /-- 'Kantonalno ministarstvo' (of health). -/
  | cantonalMinistry
  deriving DecidableEq, Repr

/-- The profession of the person appointed. -/
inductive Profession where
  | doctorOfMedicine
  | otherHealthWorker
  deriving DecidableEq, Repr

/-- An appointment of the person who establishes the deaths. -/
structure Appointment where
  appointedBy : Body
  appointee : Profession
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Cantonal čl. 139: "Osobe imenovane za obavljanje pregleda umrlih izvan zdravstvene ustanove, od općinskog tijela
nadležnog za poslove zdravstva, nastavljaju s radom do imenovanja potrebnog broja doktora medicine, odnosno drugih
zdravstvenih djelatnika iz članka 118. stavka 1. ovoga Zakona." -/
def cantonalTransition : Exception Case :=
  { source := cantonSrc "čl. 139"
    holds := fun c => c.service = .appointedBeforeCantonalLaw }

/-- Federal čl. 245: "Lica imenovana za obavljanje pregleda umrlih izvan zdravstvene ustanove od opštinskog organa nadležnog
za poslove zdravstva nastavljaju raditi do imenovanja potrebnog broja doktora medicine, u skladu s odredbama ovog
zakona." -/
def federalTransition : Exception Case :=
  { source := fbihSrc "čl. 245"
    holds := fun c => c.service = .appointedBeforeCantonalLaw ∨ c.service = .appointedBeforeFederalLaw }

/-- Cantonal čl. 118 st. 1: "Nadležno općinsko tijelo uprave imenuje doktora medicine, odnosno drugog zdravstvenog
djelatnika, koji utvrđuje nastup, vrijeme i uzrok smrti građana umrlih izvan zdravstvene ustanove."

Conditions encoded: deaths outside a health institution. Exception: čl. 139. Compliant: the municipal body appoints (a
doctor of medicine or another health worker: no limit on `appointee`). -/
def municipalAppoints : Norm Case Appointment :=
  { source := cantonSrc "čl. 118 st. 1"
    enacted := 20051228
    scope := fun c => c.outsideInstitution = true
    exceptions := [cantonalTransition]
    deontic := .duty fun _ a => a.appointedBy = .municipalBody }

/-- Federal čl. 205 st. 1: "Kantonalno ministarstvo imenuje potreban broj doktora medicine koji utvrđuju nastup smrti,
vrijeme i uzrok smrti lica umrlih izvan zdravstvene ustanove na području kantona i o tome je dužno informisati javnost."

Conditions encoded: deaths outside a health institution, in the canton. Exception: čl. 245. Compliant: the cantonal ministry
appoints a doctor of medicine. -/
def ministryAppoints : Norm Case Appointment :=
  { source := fbihSrc "čl. 205 st. 1"
    enacted := 20100810
    scope := fun c => c.outsideInstitution = true
    exceptions := [federalTransition]
    deontic := .duty fun _ a => a.appointedBy = .cantonalMinistry ∧ a.appointee = .doctorOfMedicine }

/-- Every new appointment for deaths outside an institution collides. -/
theorem collide_of (c : Case) (ho : c.outsideInstitution = true) (hn : c.service = .newAppointment) :
    Collide municipalAppoints ministryAppoints c := by
  refine ⟨⟨ho, ?_⟩, ⟨ho, ?_⟩, ?_⟩
  · intro e he h
    simp only [municipalAppoints, List.mem_singleton] at he
    subst he
    simp [cantonalTransition, hn] at h
  · intro e he h
    simp only [ministryAppoints, List.mem_singleton] at he
    subst he
    simp [federalTransition, hn] at h
  · intro a ⟨h1, h2, _⟩
    have h1' : a.appointedBy = .municipalBody := h1
    rw [h1'] at h2
    exact Body.noConfusion h2

/-- Witness: a new mrtvozornik for a municipality's area. -/
def witness : Case := { outsideInstitution := true, service := .newAppointment }

/-- The witness in words: in 2026 a doctor of medicine is to be newly appointed to establish the fact, time and cause of
death of persons who die outside a health institution in the area of a municipality of Kanton 10. Cantonal čl. 118 st. 1
gives the appointment to the municipality's administrative body, federal čl. 205 st. 1 to the cantonal ministry, for the
canton's whole area. One appointment is made by one body. Neither transitional clause covers a new appointment; two legal
orders, neither yields: no reconciling rule decides. -/
theorem conflict : GenuineConflict municipalAppoints ministryAppoints :=
  ⟨witness, collide_of witness rfl rfl, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: while earlier municipal appointees carry on (federal čl. 245), the federal norm does not govern. -/
theorem no_collision_transition (c : Case) (h : c.service ≠ .newAppointment) :
    ¬ Collide municipalAppoints ministryAppoints c := by
  refine not_collide_of_defeated_right ⟨federalTransition, List.mem_singleton.mpr rfl, ?_⟩
  cases hs : c.service with
  | newAppointment => exact absurd hs h
  | appointedBeforeCantonalLaw => exact Or.inl hs
  | appointedBeforeFederalLaw => exact Or.inr hs

/-- Control: deaths in a health institution are under neither norm. -/
theorem no_collision_in_institution (c : Case) (h : c.outsideInstitution = false) :
    ¬ Collide municipalAppoints ministryAppoints c := by
  intro ⟨⟨ho, _⟩, _⟩
  have ho' : c.outsideInstitution = true := ho
  rw [h] at ho'
  exact Bool.noConfusion ho'

end BihLaw.Findings.Bih0882
