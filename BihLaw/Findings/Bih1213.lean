import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1213 (rejected): external evaluation of adult education organisers in Kanton Sarajevo: by the Ministry (Zakon o obrazovanju odraslih čl. 26 st. 1) vs by the independent accreditation body (čl. 26 st. 12, st. 3)

Formalized in MH-962. Zakon o obrazovanju odraslih, Službene novine Kantona Sarajevo 40/15, 40/20.

* Čl. 26 st. 1: 'Ministarstvo vrši eksternu ocjenu kvaliteta rada Organizatora obrazovanja odraslih svakih pet godina.'
* St. 12: 'Eksternim vrednovanjem kvaliteta se ocjenjuje kvalitet svih oblasti definiranih standardima kvaliteta, a provjeru ispunjenosti
  utvrđenih kriterija i standarda, kao i davanje preporuke za akreditaciju provodi nadležno akreditacijsko tijelo.'
* St. 3: 'Proces akreditacije organizatora i programa obrazovanja odraslih vrši nezavisno akreditacijsko tijelo koje uspostavlja
  Ministarstvo.' St. 15: 'Interno i eksterno vrednovanje kvaliteta se provodi jednom u pet godina.'
* Čl. 34 st. 4: 'Rješenje o ispunjenosti uvjeta za realizaciju Programa obrazovanja kojim se dodjeljuje akreditacija donosi ministar.'

**Why the finding is rejected.** St. 12 gives the body two tasks, the check of the criteria and standards and a recommendation. Of the
assessment itself it says only what it covers, in the passive ('se ocjenjuje'), and names nobody; st. 1 names the Ministry. A recommendation is
made to someone who decides, and čl. 34 st. 4 has the minister decide on the accreditation of a programme. So in the one evaluation of
the five years the body, which the Ministry sets up (st. 3), checks and recommends, and the Ministry gives the assessment on that basis.
That honours both paragraphs (`no_collision`). The body's independence is kept: the Ministry does not do the check. St. 3 gives the body
the process of accreditation, not the assessment of st. 1.

They collide only if the check of st. 12 is taken to be the whole assessment (`collide_if_check_is_assessment`).
-/

namespace BihLaw.Findings.Bih1213

/-- A registered organiser whose external evaluation is or is not due in the year. -/
structure Organiser where
  fiveYearsPassed : Bool

inductive Body where
  | ministry
  | accreditationBody
  deriving DecidableEq, Repr

/-- Who does which part of the external evaluation. -/
structure Evaluation where
  /-- 'provjeru ispunjenosti utvrđenih kriterija i standarda'. -/
  check : Body
  /-- 'davanje preporuke za akreditaciju'. -/
  recommendation : Body
  /-- 'eksternu ocjenu kvaliteta rada'. -/
  assessment : Body

def law (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o obrazovanju odraslih",
    gazette := "Službene novine Kantona Sarajevo 40/15, 40/20", article := article }

/-- Čl. 26 st. 1 (quoted above). -/
def ministryAssesses : Norm Organiser Evaluation :=
  { source := law "čl. 26 st. 1"
    scope := fun o => o.fiveYearsPassed = true
    deontic := .duty fun _ e => e.assessment = .ministry }

/-- Čl. 26 st. 12 with st. 15 (quoted above). -/
def bodyChecks : Norm Organiser Evaluation :=
  { source := law "čl. 26 st. 12"
    scope := fun o => o.fiveYearsPassed = true
    deontic := .duty fun _ e => e.check = .accreditationBody ∧ e.recommendation = .accreditationBody }

/-- The body checks and recommends, the Ministry assesses: both paragraphs are honoured. -/
theorem no_collision (o : Organiser) : ¬ Collide ministryAssesses bodyChecks o :=
  fun ⟨_, _, h⟩ => h ⟨.accreditationBody, .accreditationBody, .ministry⟩ ⟨rfl, rfl, rfl⟩

/-- The rejection of BIH-1213. -/
theorem not_genuine : ∀ o, ¬ GenuineConflictAt ministryAssesses bodyChecks o :=
  fun o h => no_collision o h.1

/-- Both paragraphs govern an organiser whose evaluation is due (the theorem above is not vacuous). -/
theorem both_apply : ministryAssesses.applies ⟨true⟩ ∧ bodyChecks.applies ⟨true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl⟩

/-- The candidate's reading, not taken: whoever checks also gives the assessment. -/
def bodyAssesses : Norm Organiser Evaluation :=
  { bodyChecks with
    deontic := .duty fun _ e =>
      (e.check = .accreditationBody ∧ e.recommendation = .accreditationBody) ∧ e.assessment = e.check }

theorem collide_if_check_is_assessment : Collide ministryAssesses bodyAssesses ⟨true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, ⟨h2, _⟩, h3⟩ => Body.noConfusion (h1.symm.trans (h3.trans h2))⟩

end BihLaw.Findings.Bih1213
