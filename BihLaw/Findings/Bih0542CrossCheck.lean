import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0542, cross-check (MH-585)

Second formalization, written without reading `BihLaw.Findings.Bih0542` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH
88/07; no amending law):

* čl. 29 st. 2: "Različite programe predškolskog odgoja i obrazovanja u javnom i privatnom sektoru realiziraju
  odgajatelji, specijalizirani stručnjaci različitih profila (pedagozi, specijalni pedagozi, logopedi, psiholozi,
  ljekari, socijalni radnici) s visokom stručnom spremom."
* čl. 30: "U realizaciji programa odgojno-obrazovnog rada mogu učestvovati i lica s visokom, višom i srednjom
  stručnom spremom vaspitno-obrazovnog i medicinskog smjera u svojstvu asistenta i volontera."
* čl. 23 tač. b: "specijalizirani razvojni programi" are among the programmes used in preschool institutions.
* čl. 54 st. 1-2: educators must have higher education in preschool education (educators with more than 20 years
  of service and a higher (viša) or secondary qualification may stay until retirement); st. 3: "Prijelazni period
  za zaposlene s neodgovarajućom stručnom spremom regulira se zakonom koji utvrde nadležne obrazovne vlasti."
* čl. 3: the RS education authorities and the institutions registered for preschool education services
  "obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom"; čl. 53 st. 2: private
  preschool institutions too.
* čl. 1 st. 2: the act's principles, goals and standards "ne mogu se smanjivati".

*Reading.* As for BIH-0541 (`Bih0541CrossCheck`): čl. 29 st. 2 with čl. 30 closes the list of persons who carry
out a programme, specialised programmes (čl. 23 tač. b) included; a person with only a secondary qualification
may take part only as an assistant or volunteer. Čl. 26 st. 2 (the institutions' freedom to create content of
their choice) works "u skladu s odredbama ovog zakona" and changes nothing. Čl. 54 st. 3 is an exception for
employees in an entity's transitional period (an `Exception`; the witness is not such a case). Čl. 24 st. 2 and
čl. 16 st. 2 are read as working inside čl. 29 st. 2, not as a clause by which the state act gives way.

**RS law.** Zakon o predškolskom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 100/25, 59/26),
čl. 28:

* st. 1: "U ustanovi mogu se ostvariti specijalizovani razvojni programi za nadarenu djecu, prema
  interesovanjima, potrebama i sposobnostima djeteta."
* st. 2: "Za realizaciju programa iz stava 1. ovog člana mogu se angažovati stručnjaci iz različitih oblasti,
  što se određuje na osnovu konkretnih potreba."
* st. 3: "Specijalizovani razvojni programi mogu biti programi za vaspitne grupe koje vode obučena fizička lica
  ili pravna lica registrovana za obavljanje djelatnosti u oblasti vaspitanja, kao što su: jezički, muzički,
  plesno-ritmički, dramski, umjetnički, sportski i rekreativni, informatički i drugi programi."
* st. 4: the person engaged may not have been convicted of the listed offences nor be in the register of
  persons convicted of the sexual abuse and exploitation of children.

*Reading.* St. 3 is a permission: a specialised programme may be run for a group led by a trained natural person
("obučena fizička lica"), with no level of education named; st. 4 adds one condition on that person. The act
names no other qualification for the leader of such a group (vaspitači are qualified under čl. 53 st. 1, but
st. 3 does not require one). So a trained person with a secondary qualification may lead the group.

**Conduct.** The person who leads the group in the programme (who carries it out, not an assistant).
-/

namespace BihLaw.Findings.Bih0542CrossCheck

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

/-- A programme of educational work with children (čl. 24 st. 1); programmes for parents left out. -/
def Programme.forChildren : Programme → Bool
  | .parental => false
  | _ => true

structure Situation where
  /-- a public or private institution registered for preschool education services (Okvirni zakon čl. 3,
  čl. 53 st. 2) -/
  registeredProvider : Bool
  /-- an institution under the RS law (RS čl. 3 st. 3) -/
  rsInstitution : Bool
  programme : Programme
  /-- the leader is an employee with an inadequate qualification within a transitional period set by entity
  law (Okvirni zakon čl. 54 st. 3) -/
  entityTransitional : Bool
  deriving Repr, DecidableEq

structure Person where
  /-- qualified as an odgajatelj under Okvirni zakon čl. 54 -/
  educator : Bool
  /-- pedagog, specijalni pedagog, logoped, psiholog, ljekar or socijalni radnik (čl. 29 st. 2) -/
  listedSpecialist : Bool
  /-- visoka stručna sprema -/
  higherEducation : Bool
  /-- trained ("obučeno") for the programme (RS čl. 28 st. 3) -/
  trained : Bool
  /-- no conviction and not in the register of RS čl. 28 st. 4 -/
  cleanRecord : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the natural person who leads the group -/
  leader : Person
  deriving Repr, DecidableEq

def ozpo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07", article }

def zpvoRS (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o predškolskom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 100/25, 59/26", article }

/-- Okvirni zakon čl. 54 st. 3: the entity's transitional period for employees with an inadequate
qualification. -/
def transitional : Exception Situation :=
  { source := ozpo "čl. 54 st. 3", holds := fun s => s.entityTransitional = true }

/-- Okvirni zakon čl. 29 st. 2 with čl. 30 (čl. 3, čl. 23 tač. b, čl. 54 st. 1-2): programmes are carried out by
educators and the listed specialists "s visokom stručnom spremom"; persons with "srednjom stručnom spremom" take
part "u svojstvu asistenta i volontera". Conditions: a programme of educational work with children of a
registered preschool provider. Duty: the leader is an educator, or a listed specialist with higher education.
Exception: čl. 54 st. 3. -/
def stateWho : Norm Situation Conduct :=
  { source := ozpo "čl. 29 st. 2, čl. 30",
    scope := fun s => s.registeredProvider = true ∧ s.programme.forChildren = true,
    exceptions := [transitional],
    deontic := .duty fun _ c =>
      c.leader.educator = true ∨ (c.leader.listedSpecialist = true ∧ c.leader.higherEducation = true) }

/-- RS čl. 28 st. 3 (with st. 1 and 4): "Specijalizovani razvojni programi mogu biti programi za vaspitne grupe
koje vode obučena fizička lica …". Conditions: a specialised development programme in an RS institution.
Permission: the group is led by a trained natural person without the convictions of st. 4. -/
def rsTrained : Norm Situation Conduct :=
  { source := zpvoRS "čl. 28 st. 3",
    scope := fun s => s.rsInstitution = true ∧ s.programme = .specialised,
    deontic := .permission fun _ c => c.leader.trained = true ∧ c.leader.cleanRecord = true }

/-- An RS preschool institution runs a specialised development programme (a music programme, say). -/
def witness : Situation :=
  { registeredProvider := true, rsInstitution := true, programme := .specialised,
    entityTransitional := false }

/-- A trained instructor with a secondary qualification only, not an educator nor a listed specialist. -/
def instructor : Person :=
  { educator := false, listedSpecialist := false, higherEducation := false, trained := true,
    cleanRecord := true }

theorem state_applies : stateWho.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [stateWho, List.mem_singleton] at he
  subst he
  simp [transitional, witness]

theorem rs_applies : rsTrained.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem clash : Deontic.Clash rsTrained.deontic stateWho.deontic witness :=
  ⟨⟨instructor⟩, by decide, by decide⟩

/-- A state law and an RS law, neither yielding: no reconciling rule. -/
theorem unsettled : ¬ Settled rsTrained stateWho ∧ ¬ Settled stateWho rsTrained :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: an RS preschool institution runs a specialised development programme for a group led by a
trained instructor with a secondary qualification and a clean record. RS čl. 28 st. 3 allows it; Okvirni zakon
čl. 29 st. 2 with čl. 30 lets such a person only assist, the programme being carried out by an educator or a
listed specialist with higher education. Different legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict rsTrained stateWho :=
  ⟨witness, ⟨rs_applies, state_applies, clash⟩, unsettled⟩

/-- Control: a trained psychologist with higher education leading the group honours both norms. -/
theorem psychologist_honours_both :
    let p : Person := { instructor with listedSpecialist := true, higherEducation := true }
    (p.trained = true ∧ p.cleanRecord = true) ∧
      (p.educator = true ∨ (p.listedSpecialist = true ∧ p.higherEducation = true)) := by
  decide

/-- Control: in another programme than a specialised one the RS permission does not apply. -/
theorem no_collision_other_programme :
    ¬ Collide rsTrained stateWho { witness with programme := .integral } := by
  intro ⟨⟨⟨_, h⟩, _⟩, _⟩
  exact absurd h (by decide)

/-- Control: the entity's transitional period for employees defeats the state norm. -/
theorem no_conflict_transitional :
    ¬ GenuineConflictAt rsTrained stateWho { witness with entityTransitional := true } :=
  not_genuine_of_defeated (Or.inr ⟨transitional, by simp [stateWho], rfl⟩)

end BihLaw.Findings.Bih0542CrossCheck
