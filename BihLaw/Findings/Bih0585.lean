import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0585: which parts of the professional exam a candidate sits who passed both the federal professional exam (or acquired a higher degree after it) and the stručni upravni ispit: only the special part (čl. 29 st. 2, st. 1) or the general part limited to the planning and building laws (čl. 29 st. 3)

Federation of BiH, Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike,
mašinstva i saobraćaja (Službene novine Federacije BiH 41/18, 77/19, 1/22, 76/22; amendments applied in `corpus/`,
no official consolidated text; čl. 29 st. 3 as replaced by 76/22).

The texts.
* čl. 4 st. 1: "Ispit se sastoji od pismenog i usmenog dijela."; čl. 5 st. 1: "Usmeni dio ispita sastoji se od
  posebnog i općeg dijela."; čl. 26 odjeljak 3 A st. 1: "Posebni dio ispita predstavlja odbranu pismenog rada.";
  odjeljak 3 B st. 2: the general part covers a) and b) the constitutional order of BiH and of the Federation,
  c) the Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine, d) labour
  relations, e) administrative procedure and disputes, f) office management.
* čl. 6 st. 1: "Zahtjev za polaganje ispita podnosi se Federalnom ministarstvu prostornog uređenja …"
* čl. 29 st. 1: "Kandidat koji je poslije položenog stručnog ispita stekao viši stepen stručne spreme da bi mogao
  obavljati poslove uslovljene tim stepenom stručne spreme, polaže samo posebni dio ispita."
* čl. 29 st. 2: "Kandidat koji je položio stručni ispit iz određene oblasti i koji podnese zahtjev za polaganje
  stručnog ispita iz druge oblasti ili drugog odsjeka iste oblasti, polaže samo posebni dio stručnog ispita."
* čl. 29 st. 3 (76/22): "Kandidat koji je položio stručni upravni ispit, ispit općeg znanja ili stručni ispit pred
  drugim organima u Bosni i Hercegovini i koji podnese zahtjev ovom federalnom ministarstvu za polaganje stručnog
  ispita ili stručnog ispita drugog odsjeka iste oblasti polaže opći dio ispita samo u dijelu koji se odnosi na
  odredbe zakona iz nadležnosti ministarstva koji se odnose na oblast prostornog uređenja i građenja."

**The reading.** 'polaže' is the same indicative in all three paragraphs, without 'može': each fixes what the
candidate sits on the application, so each is written as a duty on the scope of the exam. St. 1 and 2: only the
special part, so no general part at all. St. 3: the general part, limited to the planning and building laws; it
reduces only the general part and says nothing of the special part. Read instead as three reliefs a candidate may
claim cumulatively (the most favourable one applying), the collisions disappear; the act has no such rule, and
nothing in čl. 29 says which paragraph yields. 'Kandidat koji je položio stručni ispit iz određene oblasti' in st. 2
is read as the professional exam under this rulebook (the witness passed it), and the purpose words of st. 1 ('da
bi mogao obavljati poslove uslovljene tim stepenom') as describing why the candidate applies; the witness of st. 1
applies for that reason.

**Why genuine.** The norms are of one act (76/22 consolidated into it, so no *posterior*); neither scope is
narrower (st. 2 needs the federal exam and an application for another field or department, st. 3 another exam;
st. 1 needs a higher degree acquired after the exam, st. 3 another exam), and no paragraph says it yields to or
overrides another (`unsettled_within_act_of_incomparable`).
-/

namespace BihLaw.Findings.Bih0585

open BihLaw

/-- A candidate who applies to sit the professional exam, by the facts čl. 29 asks about. -/
structure Candidate where
  /-- the application is made to the Federal Ministry of Physical Planning (čl. 6 st. 1; st. 3 "ovom federalnom
  ministarstvu") -/
  appliesToMinistry : Bool
  /-- "položio stručni ispit iz određene oblasti" (st. 2), the professional exam under this rulebook -/
  passedProfessionalExam : Bool
  /-- "poslije položenog stručnog ispita stekao viši stepen stručne spreme da bi mogao obavljati poslove uslovljene
  tim stepenom stručne spreme" (st. 1) -/
  higherDegreeAfterExam : Bool
  /-- the application is "za polaganje stručnog ispita iz druge oblasti ili drugog odsjeka iste oblasti" (st. 2) -/
  forOtherFieldOrDepartment : Bool
  /-- the application is "za polaganje stručnog ispita ili stručnog ispita drugog odsjeka iste oblasti" (st. 3): any
  application to sit the professional exam -/
  forProfessionalExam : Bool
  /-- "položio stručni upravni ispit" (st. 3) -/
  passedAdministrativeExam : Bool
  /-- "ispit općeg znanja" (st. 3) -/
  passedGeneralKnowledgeExam : Bool
  /-- "stručni ispit pred drugim organima u Bosni i Hercegovini" (st. 3) -/
  passedExamBeforeOtherBodies : Bool
  deriving DecidableEq, Repr

/-- Conduct: which parts of the oral exam the candidate sits on the application. -/
structure Sits where
  /-- the special part, the defence of the written paper (čl. 26 odjeljak 3 A) -/
  specialPart : Bool
  /-- the part of the general part on the laws on spatial planning and building (čl. 26 odjeljak 3 B st. 2 c) -/
  generalPlanning : Bool
  /-- the rest of the general part (čl. 26 odjeljak 3 B st. 2 a, b, d–f) -/
  generalRest : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike, mašinstva i saobraćaja",
    gazette := "Službene novine Federacije BiH 41/18, 77/19, 1/22, 76/22", article }

/-- 41/18 entered into force on 31. 5. 2018 (čl. 31). One act: the same `enacted` for every paragraph. -/
def enacted41_18 : Nat := 20180531

/-- "polaže samo posebni dio (stručnog) ispita": the special part and no general part. -/
def onlySpecial (c : Sits) : Prop :=
  c.specialPart = true ∧ c.generalPlanning = false ∧ c.generalRest = false

/-- čl. 29 st. 1 (quoted above). Conditions encoded: an application to the Ministry, and a higher degree acquired
after passing the professional exam. Compliant: only the special part. -/
def st1 : Norm Candidate Sits :=
  { source := src "čl. 29 st. 1", enacted := enacted41_18,
    scope := fun s => s.appliesToMinistry = true ∧ s.higherDegreeAfterExam = true,
    deontic := .duty fun _ c => onlySpecial c }

/-- čl. 29 st. 2 (quoted above). Conditions encoded: an application to the Ministry, the professional exam passed
in a field, and the application for another field or another department of the same field. Compliant: only the
special part. -/
def st2 : Norm Candidate Sits :=
  { source := src "čl. 29 st. 2", enacted := enacted41_18,
    scope := fun s => s.appliesToMinistry = true ∧ s.passedProfessionalExam = true ∧
      s.forOtherFieldOrDepartment = true,
    deontic := .duty fun _ c => onlySpecial c }

/-- čl. 29 st. 3 as replaced by 76/22 (quoted above). Conditions encoded: the stručni upravni ispit, the ispit općeg
znanja or a professional exam before other bodies in BiH passed ('ili'), an application to this Ministry, for the
professional exam or that of another department of the same field. Compliant: the general part on the planning and
building laws and not the rest of it (the special part is left as the exam has it). -/
def st3 : Norm Candidate Sits :=
  { source := src "čl. 29 st. 3", enacted := enacted41_18,
    scope := fun s => (s.passedAdministrativeExam = true ∨ s.passedGeneralKnowledgeExam = true ∨
        s.passedExamBeforeOtherBodies = true) ∧ s.appliesToMinistry = true ∧ s.forProfessionalExam = true,
    deontic := .duty fun _ c => c.generalPlanning = true ∧ c.generalRest = false }

/-- A civil engineer who passed the federal professional exam in the department 'konstruktivni' and, as a civil
servant, the stručni upravni ispit, and applies to the Ministry for the exam of the department 'hidrotehnički'. -/
def engineer : Candidate :=
  { appliesToMinistry := true, passedProfessionalExam := true, higherDegreeAfterExam := false,
    forOtherFieldOrDepartment := true, forProfessionalExam := true, passedAdministrativeExam := true,
    passedGeneralKnowledgeExam := false, passedExamBeforeOtherBodies := false }

/-- An engineer who passed the federal exam with a first-cycle degree, later acquired a master's degree to do the
work that degree conditions, also passed the stručni upravni ispit, and applies to the Ministry for the exam. -/
def graduate : Candidate :=
  { engineer with higherDegreeAfterExam := true, forOtherFieldOrDepartment := false }

/-- A candidate who passed only the federal exam and applies for another department (for the comparison of scopes). -/
def federalOnly : Candidate := { engineer with passedAdministrativeExam := false }

/-- A candidate who passed only the stručni upravni ispit and applies for a first exam (for the comparison of
scopes). -/
def administrativeOnly : Candidate :=
  { engineer with passedProfessionalExam := false, forOtherFieldOrDepartment := false }

/-- **The conflict.** The engineer falls under st. 2 (federal exam passed, application for another department of
the same field) and under st. 3 (stručni upravni ispit passed, application to this Ministry for the exam of another
department of the same field). St. 2 lets the engineer sit no general part, st. 3 requires its part on the planning
and building laws: no way of sitting the exam meets both. One act, crossing scopes, no clause that yields or
overrides. -/
theorem conflict : GenuineConflict st2 st3 :=
  ⟨engineer,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩,
      fun c ⟨⟨_, h, _⟩, h', _⟩ => by rw [h] at h'; exact Bool.noConfusion h'⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := federalOnly) ⟨rfl, rfl, rfl⟩
        (fun ⟨h, _⟩ => by
          rcases h with h | h | h <;> exact Bool.noConfusion h))
      (not_moreSpecific_of (t := administrativeOnly) ⟨Or.inl rfl, rfl, rfl⟩
        (fun ⟨_, h, _⟩ => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A candidate who acquired a higher degree after the federal exam and passed nothing else (for the comparison of
scopes). -/
def degreeOnly : Candidate := { graduate with passedAdministrativeExam := false }

/-- **The other pair** (the schedule's second raw collision): the graduate falls under st. 1 (a higher degree after
the exam) and under st. 3 (stručni upravni ispit passed, application to this Ministry for the exam). St. 1 lets the
graduate sit no general part, st. 3 requires its part on the planning and building laws. -/
theorem conflict_higherDegree : GenuineConflict st1 st3 :=
  ⟨graduate,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩,
      fun c ⟨⟨_, h, _⟩, h', _⟩ => by rw [h] at h'; exact Bool.noConfusion h'⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := degreeOnly) ⟨rfl, rfl⟩
        (fun ⟨h, _⟩ => by
          rcases h with h | h | h <;> exact Bool.noConfusion h))
      (not_moreSpecific_of (t := administrativeOnly) ⟨Or.inl rfl, rfl, rfl⟩
        (fun ⟨_, h⟩ => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0585
