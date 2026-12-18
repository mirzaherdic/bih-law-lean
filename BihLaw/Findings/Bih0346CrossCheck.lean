import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0346, cross-check (MH-561)

Second formalization, written without reading `BihLaw.Findings.Bih0346` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik
BiH 88/07):

* čl. 23 tač. e: among the programmes used in preschool institutions in BiH, "programi za djecu pred
  polazak u školu ako nisu obuhvaćena nekim oblikom predškolskog odgoja i obrazovanja".
* čl. 29 st. 2: "Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom sektoru
  realiziraju odgajatelji, specijalizirani stručnjaci različitih profila (pedagozi, specijalni pedagozi,
  logopedi, psiholozi, ljekari, socijalni radnici) s visokom stručnom spremom."
* čl. 30: "U realizaciji programa odgojno-obrazovnog rada mogu učestvovati i lica s visokom, višom i
  srednjom stručnom spremom vaspitno-obrazovnog i medicinskog smjera u svojstvu asistenta i volontera."
  Read with čl. 29 st. 2: the list of čl. 29 st. 2 is closed; other persons take part only as assistants
  and volunteers, not as the person who carries out the programme.
* čl. 54 st. 1: educators working with children must have higher education (visoka stručna sprema) in
  preschool education; st. 2 lets educators with more than 20 years' service with a viša or srednja
  qualification stay until retirement; st. 3 leaves the transitional period for those employed with an
  inadequate qualification to the competent authorities' laws. St. 2 and st. 3 are encoded as exceptions
  (the witness falls under neither: a person engaged by contract for the programme today, not an educator
  employed in 2007).
* čl. 3: the education authorities of the "Republici Srpskoj" and the registered preschool institutions
  "obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom".
* čl. 1 st. 2: "Principi, ciljevi i standardi utvrđeni ovim zakonom i na osnovu ovog zakona ne mogu se
  smanjivati."

**RS law.** Zakon o predškolskom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 100/25,
59/26):

* čl. 30 st. 1: the programme for children before school is organised for children not covered by
  preschool education who start primary school the next school year.
* čl. 30 st. 4: the programme is carried out by a person meeting the conditions for an educator, fit for
  work and without the convictions listed.
* čl. 30 st. 5: "U slučaju kada ne postoji mogućnost angažovanja vaspitača u skladu sa stavom 4. ovog
  člana, Program iz stava 1. ovog člana može da realizuje i lice koje ispunjava uslove za obavljanje
  poslova stručnog saradnika u ustanovi, nastavnik razredne nastave ili uz prethodnu saglasnost ministra i
  drugo lice osposobljeno za rad u vaspitno-obrazovnom procesu koje ispunjava uslove u vezi sa radnim
  sposobnostima iz stava 4. ovog člana." The claim concerns the third group, "drugo lice", for which no
  level of education is named.

**The conduct.** Whether the person carries out (realizuje) the programme, as the one leading the
educational work and not as an assistant.

**Reading.** The witness is a person with secondary education of an educational orientation: not an
educator under the state law (čl. 54 st. 1 needs higher education), not one of the specialists of čl. 29
st. 2, without higher education, so čl. 30 admits the person only as an assistant or volunteer. The
conflict depends on reading čl. 29 st. 2 as closed (who carries out programmes) and on reading "drugo
lice" as reaching persons without higher education (the RS text names no level; persons with higher
education of the other two groups are listed separately). Neither law yields to the other.

**Changed after the comparison.** The blind version encoded "osposobljeno za rad u vaspitno-obrazovnom
procesu" as a plain fact (`trained : Bool`). The law names no level or kind of training, and the minister
judges it when giving the prior consent: a condition only a body can decide, so an `OpenTerm`
(docs/method.md, "Open terms"), as the first module has it. `conflict` now takes `qualified.Holds witness`
as a hypothesis; nothing else changed.
-/

namespace BihLaw.Findings.Bih0346CrossCheck

open BihLaw

/-- A person engaged to carry out the programme for children before school in an RS institution. -/
structure Situation where
  /-- an institution registered in BiH for preschool education (Okvirni zakon čl. 3) -/
  registeredPreschool : Bool
  /-- a preschool institution under the RS law that organises the programme of RS čl. 30 st. 1 -/
  rsProgramme : Bool
  /-- the person is an educator (odgajatelj) with the qualification the state law requires -/
  educator : Bool
  /-- the person is a specialist of Okvirni zakon čl. 29 st. 2 (pedagogue, special pedagogue, speech
  therapist, psychologist, doctor, social worker) -/
  listedSpecialist : Bool
  /-- the person has higher education (visoka stručna sprema) -/
  higherEducation : Bool
  /-- more than 20 years' service as educator with a viša or srednja qualification (čl. 54 st. 2) -/
  longService : Bool
  /-- employed with an inadequate qualification when the Okvirni zakon entered into force (čl. 54 st. 3) -/
  employedAtEntryIntoForce : Bool
  /-- no educator could be engaged under RS čl. 30 st. 4 -/
  noEducatorAvailable : Bool
  /-- the person meets the conditions for a stručni saradnik or is a class teacher (RS čl. 30 st. 5) -/
  saradnikOrClassTeacher : Bool
  /-- the minister gave prior consent (RS čl. 30 st. 5) -/
  ministerConsent : Bool
  /-- fit for work and without the convictions of RS čl. 30 st. 4 -/
  fitAndClean : Bool
  deriving Repr, DecidableEq

/-- Whether the person carries out the programme (not as assistant). -/
structure Conduct where
  carriesOut : Bool
  deriving Repr, DecidableEq

def ozpoo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

def zpvo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o predškolskom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 100/25, 59/26", article }

/-- Okvirni zakon čl. 54 st. 2: educators with more than 20 years' service "sa višom i srednjom školskom
spremom mogu ostati u odgojno-obrazovnom procesu do odlaska u penziju". -/
def longServiceEx : Exception Situation :=
  { source := ozpoo "čl. 54 st. 2", holds := fun s => s.longService = true }

/-- Okvirni zakon čl. 54 st. 3: "Prijelazni period za zaposlene s neodgovarajućom stručnom spremom regulira
se zakonom koji utvrde nadležne obrazovne vlasti." -/
def transitionalEx : Exception Situation :=
  { source := ozpoo "čl. 54 st. 3", holds := fun s => s.employedAtEntryIntoForce = true }

/-- Okvirni zakon čl. 29 st. 2 with čl. 30 and čl. 23 tač. e: programmes, the programme for children before
school among them, "realiziraju odgajatelji, specijalizirani stručnjaci različitih profila … s visokom
stručnom spremom"; others take part "u svojstvu asistenta i volontera". Condition: a registered preschool
institution (čl. 3). Compliance: whoever carries out the programme is an educator or listed specialist
with higher education. Exceptions: čl. 54 st. 2 and st. 3. -/
def stateWho : Norm Situation Conduct :=
  { source := ozpoo "čl. 29 st. 2",
    scope := fun s => s.registeredPreschool = true,
    exceptions := [longServiceEx, transitionalEx],
    deontic := .duty fun s c =>
      c.carriesOut = true → (s.educator = true ∨ s.listedSpecialist = true) ∧ s.higherEducation = true }

/-- RS čl. 30 st. 5: "drugo lice osposobljeno za rad u vaspitno-obrazovnom procesu". -/
def qualified : OpenTerm Situation :=
  { term := "drugo lice osposobljeno za rad u vaspitno-obrazovnom procesu",
    source := zpvo "čl. 30 st. 5",
    decidedBy := "the RS minister, when giving the prior consent st. 5 requires",
    why := "the law names no level or kind of training for 'drugo lice'" }

/-- RS čl. 30 st. 5: where no educator can be engaged, the programme "može da realizuje … uz prethodnu
saglasnost ministra i drugo lice osposobljeno za rad u vaspitno-obrazovnom procesu koje ispunjava uslove u
vezi sa radnim sposobnostima iz stava 4". Conditions: the programme of st. 1, no educator available,
trained (open term), the minister's prior consent, fit and without convictions. -/
def rsOtherPerson : Norm Situation Conduct :=
  { source := zpvo "čl. 30 st. 5",
    scope := fun s => s.rsProgramme = true ∧ s.noEducatorAvailable = true ∧ qualified.Holds s ∧
      s.ministerConsent = true ∧ s.fitAndClean = true,
    deontic := .permission fun _ c => c.carriesOut = true }

/-- The witness: an RS kindergarten (registered for preschool education) runs the programme for children
before school in 2026; no educator can be engaged; with the minister's prior consent it engages by
contract a person with secondary education of an educational orientation, trained for educational work,
fit and without convictions; neither an educator nor a listed specialist; no 20 years' service; not
employed in 2007. -/
def witness : Situation :=
  { registeredPreschool := true, rsProgramme := true, educator := false, listedSpecialist := false,
    higherEducation := false, longService := false, employedAtEntryIntoForce := false,
    noEducatorAvailable := true, saradnikOrClassTeacher := false,
    ministerConsent := true, fitAndClean := true }

theorem state_applies : stateWho.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [stateWho, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [longServiceEx, transitionalEx, witness]

theorem rs_applies (h : qualified.Holds witness) : rsOtherPerson.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h, rfl, rfl⟩

/-- A person without higher education, neither educator nor listed specialist, carrying out the programme
for children before school with the minister's consent: allowed by RS čl. 30 st. 5, excluded by Okvirni
zakon čl. 29 st. 2 and čl. 30, once the minister has judged the person trained. Genuine. -/
theorem conflict (h : qualified.Holds witness) : GenuineConflict stateWho rsOtherPerson :=
  ⟨witness, ⟨state_applies, rs_applies h, ⟨⟨true⟩, rfl, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0346CrossCheck
