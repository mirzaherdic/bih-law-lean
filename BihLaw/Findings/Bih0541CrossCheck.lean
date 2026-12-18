import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0541, cross-check (MH-585)

Second formalization, written without reading `BihLaw.Findings.Bih0541` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH
88/07; no amending law):

* čl. 29 st. 2: "Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom sektoru realiziraju
  odgajatelji, specijalizirani stručnjaci različitih profila (pedagozi, specijalni pedagozi, logopedi, psiholozi,
  ljekari, socijalni radnici) s visokom stručnom spremom."
* čl. 30: "U realizaciji programa odgojno-obrazovnog rada mogu učestvovati i lica s visokom, višom i srednjom
  stručnom spremom vaspitno-obrazovnog i medicinskog smjera u svojstvu asistenta i volontera."
* čl. 23 tač. e: among the programmes used in preschool institutions, "programi za djecu pred polazak u školu
  ako nisu obuhvaćena nekim oblikom predškolskog odgoja i obrazovanja".
* čl. 54 st. 1: "odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu spremu
  u oblasti predškolskog odgoja"; st. 2 lets educators with more than 20 years of service and a higher (viša) or
  secondary qualification stay until retirement; st. 3: "Prijelazni period za zaposlene s neodgovarajućom stručnom
  spremom regulira se zakonom koji utvrde nadležne obrazovne vlasti."
* čl. 3: the education authorities of the RS (among others) "odnosno ustanove koje su … registrirane za pružanje
  usluga u oblasti predškolskog odgoja i obrazovanja, obavezni su primjenjivati i poštivati principe i norme
  utvrđene ovim zakonom"; čl. 53 st. 2: the act applies to private preschool institutions too.
* čl. 1 st. 2: "Principi, ciljevi i standardi utvrđeni ovim zakonom i na osnovu ovog zakona ne mogu se smanjivati."

*Reading.* Čl. 29 st. 2 names who carries out (realizira) the programmes: educators and the listed specialists
with higher education. Čl. 30 lets other persons of educational or medical orientation, even with higher
education, take part only "u svojstvu asistenta i volontera". Read together, the list of čl. 29 st. 2 is closed
for the person who carries out a programme: a duty, binding RS institutions through čl. 3. An "odgajatelj" is a
person qualified for the educator's post under čl. 54 (higher education in preschool education, or an educator
kept on by st. 2); a class teacher (nastavnik razredne nastave) is neither an educator in that sense nor one of
the listed specialists, so under the state act a class teacher may take part only as an assistant or volunteer.

Čl. 54 st. 3 is an exception: a transitional period, set by entity law, for *employees* with an inadequate
qualification. It is modelled as an `Exception`; it does not reach the witness (RS čl. 30 st. 7: the persons of
st. 5 are engaged by contract, "bez zasnivanja radnog odnosa", and st. 5 is a permanent rule, not a transitional
period). Čl. 24 st. 2 (programmes set the "profili i školska sprema zaposlenih koji realiziraju svaki od ovih
programa") and čl. 16 st. 2 (the authorities regulate the programmes of the compulsory year by law) are read as
working inside čl. 29 st. 2: they choose among the profiles the act allows and are no clause by which the state
act gives way to entity law ('ako zakonom nije drugačije određeno'). That is a reading; on the other one (čl. 24
st. 2 hands the choice of profiles wholly to the programme, and so to the entity) the duty would not reach the
programme for children before school and there would be no conflict.

**RS law.** Zakon o predškolskom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 100/25, 59/26),
čl. 30:

* st. 1: the programme for children before school "organizuje se za djecu koja nisu obuhvaćena nekim oblikom
  predškolskog vaspitanja i obrazovanja i koja nisu pohađala cjeloviti razvojni program, a koja … u narednoj
  školskoj godini stiču uslove za polazak u prvi razred osnovne škole".
* st. 4: the work is carried out by a person who meets the conditions for a vaspitač, is fit for work (health
  certificate not older than six months) and has no conviction of the listed offences.
* st. 5: "U slučaju kada ne postoji mogućnost angažovanja vaspitača u skladu sa stavom 4. ovog člana, Program
  iz stava 1. ovog člana može da realizuje i lice koje ispunjava uslove za obavljanje poslova stručnog saradnika u
  ustanovi, nastavnik razredne nastave ili uz prethodnu saglasnost ministra i drugo lice osposobljeno za rad u
  vaspitno-obrazovnom procesu koje ispunjava uslove u vezi sa radnim sposobnostima iz stava 4. ovog člana."
* čl. 3 st. 3: the programme is carried out in preschool institutions, primary schools and the other
  "ustanove" listed.

*Reading.* St. 5 is a permission ("može da realizuje"), on the condition that no vaspitač can be engaged. Whether
the closing condition (work capacity of st. 4) binds all three kinds of person or only the "drugo lice" is left
open: the witness meets it, so both readings give the same answer.

**Conduct.** The person who carries out the programme (as its realizer, not as an assistant).
-/

namespace BihLaw.Findings.Bih0541CrossCheck

open BihLaw

/-- Programmes of preschool institutions (Okvirni zakon čl. 23). -/
inductive Programme where
  | integral
  | specialised
  | intervention
  | parental
  | beforeSchool
  | abroad
  deriving Repr, DecidableEq

/-- A programme of educational work with children (čl. 24 st. 1); the programmes for parents (čl. 23 tač. d)
are left out of the state duty, so its scope is not wider than the claim. -/
def Programme.forChildren : Programme → Bool
  | .parental => false
  | _ => true

structure Situation where
  /-- the provider is a public or private institution registered for preschool education services
  (Okvirni zakon čl. 3, čl. 53 st. 2) -/
  registeredProvider : Bool
  /-- an institution under the RS law (RS čl. 3 st. 3, "ustanove") -/
  rsInstitution : Bool
  programme : Programme
  /-- the children are not covered by any form of preschool education, did not attend the integral
  programme, and start first grade next school year (RS čl. 30 st. 1) -/
  childrenNotCovered : Bool
  /-- no vaspitač can be engaged in accordance with RS čl. 30 st. 4 (RS čl. 30 st. 5) -/
  noEducatorAvailable : Bool
  /-- the Minister gave prior consent (RS čl. 30 st. 5, for "drugo lice") -/
  ministerConsent : Bool
  /-- the realizer is an employee with an inadequate qualification within a transitional period set by
  entity law (Okvirni zakon čl. 54 st. 3) -/
  entityTransitional : Bool
  deriving Repr, DecidableEq

structure Person where
  /-- qualified as an odgajatelj under Okvirni zakon čl. 54 (higher education in preschool education, or an
  educator kept on under st. 2) -/
  educator : Bool
  /-- pedagog, specijalni pedagog, logoped, psiholog, ljekar or socijalni radnik (Okvirni zakon čl. 29 st. 2) -/
  listedSpecialist : Bool
  /-- visoka stručna sprema -/
  higherEducation : Bool
  /-- meets the conditions for a stručni saradnik in the institution (RS čl. 30 st. 5, čl. 53 st. 2) -/
  associateQualified : Bool
  /-- nastavnik razredne nastave -/
  classTeacher : Bool
  /-- another person trained for educational work (RS čl. 30 st. 5) -/
  otherTrained : Bool
  /-- fit for work and without conviction of the offences of RS čl. 30 st. 4 -/
  workCapable : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the person who carries out the programme -/
  realizer : Person
  deriving Repr, DecidableEq

def ozpo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

def zpvoRS (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o predškolskom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 100/25, 59/26", article }

/-- Okvirni zakon čl. 54 st. 3: a transitional period for employees with an inadequate qualification, set by
the law of the competent education authorities. -/
def transitional : Exception Situation :=
  { source := ozpo "čl. 54 st. 3", holds := fun s => s.entityTransitional = true }

/-- Okvirni zakon čl. 29 st. 2 with čl. 30 (and čl. 3, čl. 54 st. 1-2): "Različite programe predškolskog odgoja
i obrazovanja u javnom i privatnom sektoru realiziraju odgajatelji, specijalizirani stručnjaci različitih profila
(…) s visokom stručnom spremom"; others take part "u svojstvu asistenta i volontera". Conditions: a programme of
educational work with children of a registered preschool provider. Duty: the realizer is an educator, or a listed
specialist with higher education. Exception: čl. 54 st. 3. -/
def stateWho : Norm Situation Conduct :=
  { source := ozpo "čl. 29 st. 2, čl. 30",
    scope := fun s => s.registeredProvider = true ∧ s.programme.forChildren = true,
    exceptions := [transitional],
    deontic := .duty fun _ c =>
      c.realizer.educator = true ∨
        (c.realizer.listedSpecialist = true ∧ c.realizer.higherEducation = true) }

/-- RS čl. 30 st. 5 (with st. 1 and 4): where no vaspitač can be engaged, the programme for children before
school "može da realizuje i lice koje ispunjava uslove za obavljanje poslova stručnog saradnika u ustanovi,
nastavnik razredne nastave ili uz prethodnu saglasnost ministra i drugo lice osposobljeno za rad u
vaspitno-obrazovnom procesu koje ispunjava uslove u vezi sa radnim sposobnostima iz stava 4". -/
def rsClassTeacher : Norm Situation Conduct :=
  { source := zpvoRS "čl. 30 st. 5",
    scope := fun s => s.rsInstitution = true ∧ s.programme = .beforeSchool ∧
      s.childrenNotCovered = true ∧ s.noEducatorAvailable = true,
    deontic := .permission fun s c =>
      (c.realizer.associateQualified = true ∨ c.realizer.classTeacher = true ∨
          (c.realizer.otherTrained = true ∧ s.ministerConsent = true)) ∧
        c.realizer.workCapable = true }

/-- An RS preschool institution (registered for preschool services) running the programme for children
before school where no vaspitač can be engaged. -/
def witness : Situation :=
  { registeredProvider := true, rsInstitution := true, programme := .beforeSchool,
    childrenNotCovered := true, noEducatorAvailable := true, ministerConsent := false,
    entityTransitional := false }

/-- A class teacher with higher education, fit for work, neither an educator nor a listed specialist. -/
def classTeacher : Person :=
  { educator := false, listedSpecialist := false, higherEducation := true, associateQualified := false,
    classTeacher := true, otherTrained := false, workCapable := true }

theorem state_applies : stateWho.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [stateWho, List.mem_singleton] at he
  subst he
  simp [transitional, witness]

theorem rs_applies : rsClassTeacher.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

/-- The RS law allows the class teacher to carry out the programme; the state act does not. -/
theorem clash : Deontic.Clash rsClassTeacher.deontic stateWho.deontic witness :=
  ⟨⟨classTeacher⟩, by decide, by decide⟩

/-- A state law and an RS law, neither yielding: no reconciling rule. -/
theorem unsettled : ¬ Settled rsClassTeacher stateWho ∧ ¬ Settled stateWho rsClassTeacher :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: an RS preschool institution runs the programme for children before school for children not
covered by preschool education, and no vaspitač can be engaged. RS čl. 30 st. 5 allows a class teacher (with
higher education, fit for work) to carry out the programme; Okvirni zakon čl. 29 st. 2 with čl. 30 lets only
educators and the listed specialists with higher education carry it out, a class teacher only assisting. The
class teacher is engaged by contract, not as an employee in a transitional period (čl. 54 st. 3). Different
legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict rsClassTeacher stateWho :=
  ⟨witness, ⟨rs_applies, state_applies, clash⟩, unsettled⟩

/-- A pedagogue with higher education who meets the stručni saradnik conditions. -/
def pedagogue : Person :=
  { educator := false, listedSpecialist := true, higherEducation := true, associateQualified := true,
    classTeacher := false, otherTrained := false, workCapable := true }

/-- Control: the pedagogue is allowed by the RS law and compliant with the state act. -/
theorem pedagogue_allowed_and_compliant :
    ((pedagogue.associateQualified = true ∨ pedagogue.classTeacher = true ∨
        (pedagogue.otherTrained = true ∧ witness.ministerConsent = true)) ∧
      pedagogue.workCapable = true) ∧
    (pedagogue.educator = true ∨
      (pedagogue.listedSpecialist = true ∧ pedagogue.higherEducation = true)) := by
  decide

/-- Control: where an entity's transitional period for employees applies, the state norm is defeated and
there is no conflict. -/
theorem no_conflict_transitional :
    ¬ GenuineConflictAt rsClassTeacher stateWho { witness with entityTransitional := true } :=
  not_genuine_of_defeated (Or.inr ⟨transitional, by simp [stateWho], rfl⟩)

/-- Control: where a vaspitač can be engaged, the RS permission does not apply. -/
theorem no_collision_educator_available :
    ¬ Collide rsClassTeacher stateWho { witness with noEducatorAvailable := false } := by
  intro ⟨⟨⟨_, _, _, h⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0541CrossCheck
