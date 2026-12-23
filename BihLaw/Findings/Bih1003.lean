import BihLaw.Findings.Bih1001

/-!
# BIH-1003: who sits in the scientific council of the University of Zenica's institute (ZDK Zakon o visokom obrazovanju čl. 72 st. 3 vs Zakon o Javnoj ustanovi Univerzitet u Zenici čl. 21e st. 2): the canton's laws leave it to the higher education law

Rejected in MH-903. The acts, their gazettes and the clauses of the ZVO (čl. 155 and 156 st. 1) are those of `Bih1001`.

* ZVO čl. 72 st. 3: 'Naučno vijeće instituta čine šefovi podorganizacionih jedinica instituta i zaposlenici instituta izabrani u naučna
  zvanja ili u zvanje istraživača savjetnika.'
* University law čl. 21e st. 2: 'Naučno vijeće instituta čine šefovi podorganizacionih jedinica instituta i zaposlenici instituta sa
  naučnim stepenom doktora i magistra nauka.'

**What decides the pair.** A third law of the canton says which one regulates these organs. Zakon o naučnoistraživačkoj djelatnosti
(Službene novine Zeničko-dobojskog kantona 11/17, 16/22) čl. 25 st. 4: 'Organi naučnoistraživačkih instituta kao organizacionih jedinica
u okviru visokoškolske ustanove na području Kantona propisani su Zakonom o visokom obrazovanju.' The Institut 'Kemal Kapetanović' is such a
unit (University law čl. 6 st. 1), and the scientific council is an organ of it (ZVO čl. 72 st. 1). That law, of 2017, is itself later than
čl. 21e (2009). ZVO čl. 155 and 156 st. 1 point the same way. The University law's sentence is, word for word, čl. 68 st. 3 of the
higher education law of 2009 (6/09, item 79), which the ZVO ended (čl. 158 st. 2) and replaced with the rule on titles.

Modelling choices. Situation: an employee of an institute that is a unit of a higher education institution in the canton, when the council is
constituted after 15 July 2022. Conduct: whether the employee is seated. Both sentences are read as saying exactly who sits.
'doktora i magistra nauka' is read as either degree.
-/

namespace BihLaw.Findings.Bih1003

open BihLaw.Findings.Bih1001 (zvoSource universitySource zvoFirst)

/-- An employee of a university institute whose council is constituted. -/
structure Employee where
  /-- the institute belongs to the University of Zenica -/
  ofZenica : Bool
  /-- head of a sub-unit of the institute -/
  head : Bool
  /-- elected to a scientific title (naučni saradnik, viši naučni saradnik, naučni savjetnik: research law čl. 33 st. 1) -/
  scientificTitle : Bool
  /-- elected istraživač savjetnik (research law čl. 33 st. 2 tač. a) -/
  researchAdviser : Bool
  /-- has the scientific degree of doctor or of magistar nauka -/
  scientificDegree : Bool

/-- ZVO čl. 72 st. 3. No condition beyond the situation type. -/
def higherEducationLaw : Norm Employee Bool :=
  { source := zvoSource "čl. 72 st. 3"
    enacted := 20220715
    scope := fun _ => True
    deontic := .duty fun e seat =>
      seat = true ↔ e.head = true ∨ e.scientificTitle = true ∨ e.researchAdviser = true }

/-- University law čl. 21e st. 2. Condition: the University of Zenica's institute. -/
def universityLaw (exceptions : List (Exception Employee)) : Norm Employee Bool :=
  { source := universitySource "čl. 21e st. 2"
    enacted := 20090505
    scope := fun e => e.ofZenica = true
    exceptions := exceptions
    deontic := .duty fun e seat => seat = true ↔ e.head = true ∨ e.scientificDegree = true }

/-- Research law čl. 25 st. 4 (quoted above): the organs of every institute that is a unit of an institution in the canton. -/
def organsUnderZvo : Exception Employee :=
  { source := { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o naučnoistraživačkoj djelatnosti",
                gazette := "Službene novine Zeničko-dobojskog kantona 11/17, 16/22", article := "čl. 25 st. 4" }
    holds := fun _ => True }

/-- ZVO čl. 155 and 156 st. 1: the ZVO regulates the council's composition. -/
def zvoClause : Exception Employee := zvoFirst fun e => higherEducationLaw.scope e

/-- The rejection, on the research law's clause alone. -/
theorem not_genuine : ¬ GenuineConflict (universityLaw [organsUnderZvo]) higherEducationLaw :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inl ⟨organsUnderZvo, List.mem_singleton.mpr rfl, trivial⟩) h

/-- The ZVO's own clauses give the same result alone. -/
theorem not_genuine_by_zvo : ¬ GenuineConflict (universityLaw [zvoClause]) higherEducationLaw :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inl ⟨zvoClause, List.mem_singleton.mpr rfl, trivial⟩) h

/-- A magistar nauka elected only viši istraživač saradnik, who heads no sub-unit. -/
def witness : Employee :=
  { ofZenica := true, head := false, scientificTitle := false, researchAdviser := false, scientificDegree := true }

/-- Without any of these clauses the pair would be a genuine conflict. -/
theorem genuine_without_clause : GenuineConflict (universityLaw []) higherEducationLaw := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ _ => trivial, { witness with ofZenica := false }, trivial, fun h => Bool.noConfusion h⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩
  intro seat ⟨hu, hz⟩
  have h := hz.1 (hu.2 (Or.inr rfl))
  rcases h with h | h | h <;> exact Bool.noConfusion h

end BihLaw.Findings.Bih1003
