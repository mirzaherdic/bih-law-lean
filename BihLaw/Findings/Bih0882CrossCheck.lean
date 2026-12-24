import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0882, cross-check (MH-1158)

Second formalization, written without reading `BihLaw.Findings.Bih0882` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1158 and the texts in
`corpus/canton-10/zakon-o-zdravstvenoj-zastiti/` (Narodne novine Hercegbosanske županije 11/05, 10/22) and
`corpus/fbih/zakon-o-zdravstvenoj-zastiti/` (Službene novine Federacije BiH 46/10, 75/13).

**The texts.**

* Cantonal čl. 118 st. 1: "Nadležno općinsko tijelo uprave imenuje doktora medicine, odnosno drugog zdravstvenog djelatnika,
  koji utvrđuje nastup, vrijeme i uzrok smrti građana umrlih izvan zdravstvene ustanove."
* Cantonal čl. 117 st. 2 and 3: a doctor of medicine establishes the cause and time of death; exceptionally another trained
  health worker may, "na način koji pravilnikom propiše ministar zdravstva".
* Federal čl. 205 st. 1: "Kantonalno ministarstvo imenuje potreban broj doktora medicine koji utvrđuju nastup smrti, vrijeme i
  uzrok smrti lica umrlih izvan zdravstvene ustanove na području kantona i o tome je dužno informisati javnost."; čl. 204
  st. 2: "Vrijeme i uzrok smrti utvrđuje doktor medicine."
* Federal čl. 245: "Lica imenovana za obavljanje pregleda umrlih izvan zdravstvene ustanove od opštinskog organa nadležnog za
  poslove zdravstva nastavljaju raditi do imenovanja potrebnog broja doktora medicine, u skladu s odredbama ovog zakona."
* Cantonal čl. 139: the earlier municipal appointees continue until those of čl. 118 st. 1 are appointed.
* Deaths in a health institution: a doctor of that institution, under both laws (cantonal čl. 118 st. 3, federal čl. 205 st. 2).

**Readings.**

* Each article says who makes the appointment, and with it who does not. Federal čl. 245 shows this for the federal law:
  municipal appointees stay only until the doctors are appointed under the new law, so there is no second, municipal list
  beside the ministry's. The situation is therefore one new appointment, made by one body.
* Čl. 245 and čl. 139 keep earlier appointees at work. They do not say who appoints anew, so they are no exception to
  the two norms; the situations are new appointments.
* Federal čl. 13 st. 1 tač. 13 gives "organizaciju i rad mrtvozorničke službe" to the canton's care for health. It is no
  clause letting a cantonal law move the appointment from the ministry čl. 205 names to the municipalities.

**The witness.** After both laws are in force a municipality in Kanton 10 needs a doctor to examine persons who die at home.
-/

namespace BihLaw.Findings.Bih0882CrossCheck

open BihLaw

/-- Someone is to be newly appointed to establish the fact, time and cause of deaths. -/
structure Situation where
  /-- the area is in Kanton 10 -/
  inCanton10 : Bool
  /-- the deaths are those outside a health institution -/
  outsideInstitution : Bool
  deriving DecidableEq, Repr

inductive Body where
  /-- 'nadležno općinsko tijelo uprave' -/
  | municipalBody
  /-- 'kantonalno ministarstvo' (of health) -/
  | cantonalMinistry
  deriving DecidableEq, Repr

inductive Profession where
  | doctorOfMedicine
  /-- 'drugi zdravstveni djelatnik' -/
  | otherHealthWorker
  | none
  deriving DecidableEq, Repr

/-- The appointment: who makes it and whom it names. -/
structure Appointment where
  madeBy : Body
  appointee : Profession
  deriving DecidableEq, Repr

def cantonSrc : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article := "čl. 118 st. 1" }

def fbihSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article := "čl. 205 st. 1" }

/-- Cantonal čl. 118 st. 1: the municipal body appoints a doctor of medicine or another health worker. -/
def cantonAppointment : Norm Situation Appointment where
  source := cantonSrc
  enacted := 20051228
  scope s := s.inCanton10 = true ∧ s.outsideInstitution = true
  deontic := .duty fun _ c =>
    c.madeBy = .municipalBody ∧ (c.appointee = .doctorOfMedicine ∨ c.appointee = .otherHealthWorker)

/-- Federal čl. 205 st. 1: the cantonal ministry appoints doctors of medicine, in every canton. -/
def fbihAppointment : Norm Situation Appointment where
  source := fbihSrc
  enacted := 20100810
  scope s := s.outsideInstitution = true
  deontic := .duty fun _ c => c.madeBy = .cantonalMinistry ∧ c.appointee = .doctorOfMedicine

def deathsAtHome : Situation := { inCanton10 := true, outsideInstitution := true }

/-- A new appointment for deaths outside health institutions in Kanton 10: the cantonal law has the municipal body make it, the
federal law the cantonal ministry, even where both would name a doctor. The laws are of two legal orders and neither
yields. -/
theorem conflict : GenuineConflict cantonAppointment fbihAppointment := by
  refine ⟨deathsAtHome, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by simp [cantonAppointment, fbihAppointment, cantonSrc, fbihSrc]) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨h1, _⟩, ⟨h2, _⟩⟩
  have h : Body.municipalBody = Body.cantonalMinistry := h1.symm.trans h2
  cases h

/-- The second difference stands by itself: an appointee who is not a doctor meets the cantonal condition on the person and
never the federal norm, whoever appoints. -/
theorem other_worker_not_federal (s : Situation) (b : Body) :
    ∀ f, fbihAppointment.deontic = .duty f → ¬ f s ⟨b, .otherHealthWorker⟩ := by
  intro f hf h
  cases hf
  cases h.2

end BihLaw.Findings.Bih0882CrossCheck
