import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0347, cross-check (MH-535)

Second formalization, written without reading `BihLaw.Findings.Bih0347` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik
BiH 88/07), čl. 54:

* st. 1: "Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom procesu
  moraju imati visoku stručnu spremu u oblasti predškolskog odgoja."
* st. 2: "Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom školskom spremom mogu ostati
  u odgojno-obrazovnom procesu do odlaska u penziju." An exception.
* st. 3: "Prijelazni period za zaposlene s neodgovarajućom stručnom spremom regulira se zakonom koji
  utvrde nadležne obrazovne vlasti." An exception too, read here as covering those *employed* (zaposleni)
  with an inadequate qualification when the Okvirni zakon entered into force (2007): it sits beside st. 2,
  among provisions running from "Stupanjem na snagu ovog zakona", and speaks of a transitional period, a
  passage from the old rules to the new. It is not read as a general licence for entity laws to admit new
  educators without the qualification; that would empty st. 1. See "Reading" below.
* čl. 3: the education authorities of the "Republici Srpskoj" and the institutions registered in BiH for
  preschool education "obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom".
* čl. 29 st. 2: "Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom sektoru
  realiziraju odgajatelji, specijalizirani stručnjaci različitih profila (pedagozi, specijalni pedagozi,
  logopedi, psiholozi, ljekari, socijalni radnici) s visokom stručnom spremom." The state law itself lets
  these specialists carry out programmes, so a specialist of that list working with a group is treated as
  outside čl. 54 st. 1 (an `Exception`; it only narrows the state norm). Added after the comparison: the
  blind version of this module had no such exception and a pedagogue as witness; the first module's doubt
  (3) pointed to čl. 29 st. 2, and the witness is now a class teacher, whom čl. 29 st. 2 does not list.
  čl. 30 admits persons of an educational orientation only "u svojstvu asistenta i volontera", not as
  educators.

**RS law.** Zakon o predškolskom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 100/25,
59/26):

* čl. 66 st. 4: "U slučajevima kada se na javni konkurs za prijem vaspitača, u javnoj ili privatnoj
  predškolskoj ustanovi, ne prijavi lice koje ispunjava uslove iz člana 53. stav 1. ovog zakona, direktor
  raspisuje novi javni konkurs putem kojeg se može na određeno vrijeme primiti lice koje ispunjava uslove
  za rad na radnom mjestu stručnog saradnika ili nastavnika razredne nastave pod uslovom da u roku od dvije
  godine od dana zasnivanja radnog odnosa stekne zvanje iz člana 53. ovog zakona."
* čl. 66 st. 6: if the person does not acquire the title within two years, the employment ends. So the
  permission lasts at most two years.
* čl. 66 st. 8: each organisational unit must employ at least one educator who meets čl. 53 st. 1;
  encoded as a condition of the permission (it only narrows it).
* čl. 53 st. 1 tač. 1: educators must have "završen prvi ciklus studija na studijskom programu predškolskog
  vaspitanja i obrazovanja ili programu za obrazovanje vaspitača i ostvarenih najmanje 180 ECTS bodova".
* čl. 49 st. 1: "Vaspitno-obrazovni rad u jasličkim, odnosno vrtićkim grupama obavljaju vaspitači." A
  person employed as educator works with the children in the educational process.

**The conduct.** Whether the person works as an educator with children in the educational process.

**Reading.** The person admitted under RS čl. 66 st. 4 holds no higher education in preschool education
(else čl. 53 st. 1 tač. 1 would be met). A person hired in 2026 was not employed when the Okvirni zakon
entered into force, so st. 3 does not reach the case on the reading above. If st. 3 were read as leaving
every entity free to set transitional arrangements for any educator without the qualification, at any time,
the state norm would not apply to the witness and there would be no conflict: this reading is the one the
proof depends on. Neither law otherwise gives way to the other.
-/

namespace BihLaw.Findings.Bih0347CrossCheck

open BihLaw

/-- A person engaged as an educator in a preschool institution. -/
structure Situation where
  /-- an institution registered in BiH for preschool education (Okvirni zakon čl. 3) -/
  registeredPreschool : Bool
  /-- a public or private preschool institution under the RS law -/
  rsPreschool : Bool
  /-- the person has higher education in preschool education -/
  vssPreschool : Bool
  /-- the person has more than 20 years' service with a higher (viša) or secondary qualification
  (Okvirni zakon čl. 54 st. 2) -/
  twentyYearsOlderQualification : Bool
  /-- the person was employed with an inadequate qualification when the Okvirni zakon entered into force
  (Okvirni zakon čl. 54 st. 3) -/
  employedAtEntryIntoForce : Bool
  /-- no one meeting RS čl. 53 st. 1 applied to the public competition for educator -/
  noQualifiedApplicant : Bool
  /-- the director announced the new public competition (RS čl. 66 st. 4) -/
  newCompetition : Bool
  /-- the person meets the conditions for a stručni saradnik or a class teacher post -/
  saradnikOrClassTeacher : Bool
  /-- the person is a specialist listed in Okvirni zakon čl. 29 st. 2 (pedagogue, special pedagogue,
  speech therapist, psychologist, doctor, social worker) with higher education -/
  listedSpecialist : Bool
  /-- fewer than two years have passed since the employment began (RS čl. 66 st. 4, 6) -/
  withinTwoYears : Bool
  /-- the organisational unit employs at least one educator meeting čl. 53 st. 1 (RS čl. 66 st. 8) -/
  unitHasQualifiedEducator : Bool
  deriving Repr, DecidableEq

/-- Whether the person works as an educator with children. -/
structure Conduct where
  worksAsEducator : Bool
  deriving Repr, DecidableEq

def ozpoo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

def zpvo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o predškolskom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 100/25, 59/26", article }

/-- Okvirni zakon čl. 54 st. 2: educators with more than 20 years' service with a higher or secondary
qualification may remain until retirement. -/
def longService : Exception Situation :=
  { source := ozpoo "čl. 54 st. 2", holds := fun s => s.twentyYearsOlderQualification = true }

/-- Okvirni zakon čl. 29 st. 2: programmes are carried out by educators and by "specijalizirani
stručnjaci različitih profila (pedagozi, specijalni pedagozi, logopedi, psiholozi, ljekari, socijalni
radnici) s visokom stručnom spremom". -/
def specialist : Exception Situation :=
  { source := ozpoo "čl. 29 st. 2", holds := fun s => s.listedSpecialist = true }

/-- Okvirni zakon čl. 54 st. 3: "Prijelazni period za zaposlene s neodgovarajućom stručnom spremom
regulira se zakonom koji utvrde nadležne obrazovne vlasti." (Those employed when the law entered into
force.) -/
def transitional : Exception Situation :=
  { source := ozpoo "čl. 54 st. 3", holds := fun s => s.employedAtEntryIntoForce = true }

/-- Okvirni zakon čl. 54 st. 1: "odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati
visoku stručnu spremu u oblasti predškolskog odgoja." Condition: an institution registered for preschool
education (čl. 3). Only a person with that qualification may work as educator. Exceptions: st. 2, st. 3,
and the specialists of čl. 29 st. 2. -/
def stateQualification : Norm Situation Conduct :=
  { source := ozpoo "čl. 54 st. 1",
    scope := fun s => s.registeredPreschool = true,
    exceptions := [longService, transitional, specialist],
    deontic := .duty fun s c => c.worksAsEducator = true → s.vssPreschool = true }

/-- RS čl. 66 st. 4 (with st. 6, st. 8 and čl. 49 st. 1): where no one meeting čl. 53 st. 1 applied, "se
može na određeno vrijeme primiti lice koje ispunjava uslove za rad na radnom mjestu stručnog saradnika ili
nastavnika razredne nastave pod uslovom da u roku od dvije godine … stekne zvanje". Conditions: an RS
preschool institution, no qualified applicant, the new competition, the person meets the stručni saradnik
or class teacher conditions, within two years, a qualified educator in the unit. -/
def rsSubstitute : Norm Situation Conduct :=
  { source := zpvo "čl. 66 st. 4",
    scope := fun s => s.rsPreschool = true ∧ s.noQualifiedApplicant = true ∧ s.newCompetition = true ∧
      s.saradnikOrClassTeacher = true ∧ s.withinTwoYears = true ∧ s.unitHasQualifiedEducator = true,
    deontic := .permission fun _ c => c.worksAsEducator = true }

/-- The witness: in 2026 a kindergarten in the RS, registered for preschool education, advertises an
educator post; no one with a preschool education degree applies; the director advertises again and hires
a graduate class teacher (nastavnik razredne nastave), for a fixed term, in a unit that already has a
qualified educator. A year later the teacher still works with a group of children. The teacher was not
employed in 2007, has no 20 years' service and is none of the specialists of Okvirni zakon čl. 29 st. 2. -/
def witness : Situation :=
  { registeredPreschool := true, rsPreschool := true, vssPreschool := false,
    twentyYearsOlderQualification := false, employedAtEntryIntoForce := false,
    noQualifiedApplicant := true, newCompetition := true, saradnikOrClassTeacher := true,
    listedSpecialist := false, withinTwoYears := true, unitHasQualifiedEducator := true }

theorem state_applies : stateQualification.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [stateQualification, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [longService, transitional, specialist, witness]

theorem rs_applies : rsSubstitute.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem clash : Deontic.Clash stateQualification.deontic rsSubstitute.deontic witness :=
  ⟨⟨true⟩, rfl, by simp [witness]⟩

/-- A class teacher working as an educator in an RS kindergarten under čl. 66 st. 4: allowed by the RS law,
excluded by Okvirni zakon čl. 54 st. 1. Different legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict stateQualification rsSubstitute :=
  ⟨witness, ⟨state_applies, rs_applies, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0347CrossCheck
