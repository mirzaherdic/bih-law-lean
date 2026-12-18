import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0298, cross-check (MH-561)

Second formalization, written without reading `BihLaw.Findings.Bih0298` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik
BiH 18/03):

* čl. 12 st. 1: "Sve javne osnovne škole imaju upisno područje. Svi učenici u dobi obaveznog pohađanja
  nastave upisuju se u školu u upisnom području u kojem su nastanjeni."
* čl. 12 st. 2: "Pohađanje određene škole je obavezno, osim ako učenik ne pohađa privatnu školu ili je
  izuzet od pohađanja škole kao što je to predviđeno ovim zakonom." Two exceptions: a private school, and
  the exemption of st. 3.
* čl. 12 st. 3: "Na zahtjev roditelja djeteta, nadležno ministarstvo može, u iznimnim slučajevima, dijete
  izuzeti od obaveze pohađanja određene škole iz ovog člana, ako je to potrebno da bi se zaštitila prava
  djeteta i ako se nađe da je to najbolje u interesu djeteta." The exception holds where the competent
  ministry has granted the exemption (its own conditions, exceptional case, protection of the child's
  rights, best interest, are the ministry's to determine; the witness has no such decision, so they need
  not be modelled as open terms).
* čl. 1 st. 16: the authorities competent for the education system in "Republici Srpskoj" and the schools
  registered for primary education must apply the norms of this law.

**RS law.** Zakon o osnovnom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 81/22, 59/26):

* čl. 32 st. 1-2: public schools have catchment areas, fixed by the minister; public schools must respect
  them at enrolment.
* čl. 32 st. 5: "U slučaju da je škola čijem upisnom području dijete ne pripada teritorijalno bliža ili
  saobraćajno i komunikaciono bolje povezana sa mjestom stanovanja djeteta, nadležna služba jedinice
  lokalne samouprave u saradnji sa školama može, na zahtjev roditelja, dati saglasnost da dijete bude
  upisano u školu kojoj ne pripada po upisnom području."
* čl. 32 st. 6: where that school is in another local self-government unit, the unit of the child's
  residence gives the consent. The witness stays in one unit, so st. 5 is the provision.
* čl. 72 st. 1: a pupil may be transferred to another school with the consent of the local self-government
  service. Not needed for the witness (enrolment, not transfer).

**The conduct.** Whether the child attends (is enrolled in) a public primary school outside the catchment
area where the child lives.

**Reading.** The RS consent is given by a local self-government service, not by the ministry, on the
ground of distance or transport alone; it is not an exemption by the "nadležno ministarstvo" under čl. 12
st. 3. A reading on which the RS law may hand the ministry's power to a local service and replace the
exceptional-case test by proximity would remove the conflict; it is not taken, because čl. 12 st. 3 names
the body and the test and čl. 1 st. 17 forbids lowering the law's standards. Neither law yields to the
other.
-/

namespace BihLaw.Findings.Bih0298CrossCheck

open BihLaw

/-- A child of compulsory school age living in the RS, and the school the parents want. -/
structure Situation where
  /-- the child is of compulsory school age (Okvirni zakon čl. 12 st. 1, čl. 16) -/
  compulsoryAge : Bool
  /-- the child lives in the catchment area of a public primary school (čl. 12 st. 1) -/
  hasCatchmentSchool : Bool
  /-- the school sought is a public primary school registered for primary education -/
  otherSchoolPublic : Bool
  /-- the child attends a private school instead (čl. 12 st. 2) -/
  privateSchool : Bool
  /-- the competent ministry exempted the child from attending the catchment school (čl. 12 st. 3) -/
  ministryExemption : Bool
  /-- the school sought is nearer, or better connected by transport, to the child's home (RS čl. 32 st. 5) -/
  otherSchoolNearer : Bool
  /-- the parents requested enrolment there (RS čl. 32 st. 5) -/
  parentsRequest : Bool
  /-- the local self-government service consented, in cooperation with the schools (RS čl. 32 st. 5) -/
  localConsent : Bool
  /-- the school sought is in the same local self-government unit as the catchment school (RS čl. 32 st. 6) -/
  sameUnit : Bool
  deriving Repr, DecidableEq

/-- Whether the child attends the public school outside the catchment area. -/
structure Conduct where
  attendsOtherSchool : Bool
  deriving Repr, DecidableEq

def ozoso (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

def zovo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o osnovnom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 81/22, 59/26", article }

/-- Okvirni zakon čl. 12 st. 2: "osim ako učenik ne pohađa privatnu školu". -/
def privateEx : Exception Situation :=
  { source := ozoso "čl. 12 st. 2", holds := fun s => s.privateSchool = true }

/-- Okvirni zakon čl. 12 st. 3: the competent ministry "može, u iznimnim slučajevima, dijete izuzeti od
obaveze pohađanja određene škole". -/
def exemptionEx : Exception Situation :=
  { source := ozoso "čl. 12 st. 3", holds := fun s => s.ministryExemption = true }

/-- Okvirni zakon čl. 12 st. 1-2: pupils of compulsory age "upisuju se u školu u upisnom području u kojem su
nastanjeni"; "Pohađanje određene škole je obavezno". Conditions: compulsory age, a catchment school.
Compliance: not attending a public school outside the catchment area. Exceptions: st. 2 (private school),
st. 3 (ministry exemption). -/
def stateCatchment : Norm Situation Conduct :=
  { source := ozoso "čl. 12 st. 2",
    scope := fun s => s.compulsoryAge = true ∧ s.hasCatchmentSchool = true ∧ s.otherSchoolPublic = true,
    exceptions := [privateEx, exemptionEx],
    deontic := .duty fun _ c => c.attendsOtherSchool = false }

/-- RS čl. 32 st. 5: where the other school is "teritorijalno bliža ili saobraćajno i komunikaciono bolje
povezana", the local self-government service "može, na zahtjev roditelja, dati saglasnost da dijete bude
upisano u školu kojoj ne pripada po upisnom području". Conditions: a public school with a catchment area
(st. 1), nearer or better connected, parents' request, consent, same unit (else st. 6). -/
def rsConsent : Norm Situation Conduct :=
  { source := zovo "čl. 32 st. 5",
    scope := fun s => s.hasCatchmentSchool = true ∧ s.otherSchoolPublic = true ∧
      s.otherSchoolNearer = true ∧ s.parentsRequest = true ∧ s.localConsent = true ∧ s.sameUnit = true,
    deontic := .permission fun _ c => c.attendsOtherSchool = true }

/-- The witness: a seven-year-old in an RS municipality whose home is nearer to a public primary school of
the neighbouring catchment area; the parents ask, the municipal service consents; no ministry exemption,
no private school. -/
def witness : Situation :=
  { compulsoryAge := true, hasCatchmentSchool := true, otherSchoolPublic := true, privateSchool := false,
    ministryExemption := false, otherSchoolNearer := true, parentsRequest := true, localConsent := true,
    sameUnit := true }

theorem state_applies : stateCatchment.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [stateCatchment, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [privateEx, exemptionEx, witness]

theorem rs_applies : rsConsent.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

/-- Enrolment outside the catchment area with the local service's consent on the ground of proximity:
allowed by RS čl. 32 st. 5, excluded by Okvirni zakon čl. 12 st. 1-3. Genuine. -/
theorem conflict : GenuineConflict stateCatchment rsConsent :=
  ⟨witness, ⟨state_applies, rs_applies, ⟨⟨true⟩, rfl, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0298CrossCheck
