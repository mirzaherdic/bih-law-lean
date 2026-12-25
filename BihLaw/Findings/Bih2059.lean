import BihLaw.Defeasible

/-!
# BIH-2059 (rejected): electrical engineers as health associates who may specialise (FBiH Pravilnik o specijalizacijama 75/20 čl. 1 st. 3 tač. c, čl. 2 st. 2) and the condition of a degree in physics for medical physics (Prilog 3)

* Čl. 1 st. 3: health associates are psychologists, engineers of physics and 'c) elektroinžinjeri sa završenom VSS (VII stepen) …'.
* Čl. 2 st. 1: health workers 'mogu se stručno usavršavati u obliku specijalizacije i subspecijalizacije'; st. 2: 'Zdravstveni saradnici iz stava (3) člana 1. ovog
  pravilnika mogu se stručno usavršavati u obliku specijalizacije.' St. 3: a specialisation is learning 'prema propisanom programu'. St. 6: the 'plan i
  program specijalizacija za zdravstvene saradnike' is in Prilog 3, a part of the rulebook.
* Prilog 3: medical physics, 'Uvjeti za kandidate Prirodno-matematički fakultet; Odsjek fizika, 240 ETC bodova'; clinical psychology, no condition printed.
* Čl. 45b st. 1 (99/21): 'Изузетно од одредби овог правилника' the specialisation in medical physics may be recognised to an 'електроинжињеру' too.

Formalized in MH-1487.

**No collision.** Čl. 2 st. 2 says in which form associates may train: specialisation, not also subspecialisation as health workers in st. 1. It
grants nobody a given branch: st. 3 and 6 send to the programme, whose table states who may be a candidate, as čl. 11 and 12 add the annual plan and the year
of work. Read so, the permission reaches only branches whose conditions the person meets, and nothing collides (`no_collision`).

**Read as unconditional**, the permission would collide with the condition for medical physics (`collide_if_unconditional`), but the annex's row, for one branch, is
strictly narrower than a paragraph on all branches in the same act and prevails (`settled_if_unconditional`). Only if tač. c were cut out of the paragraph as a rule of its
own would the conditions cross and the pair be genuine (`genuine_if_by_profession`). Čl. 2 st. 2 speaks of the associates of čl. 1 st. 3 as one class, so it is
compared whole.

**Tač. c keeps an effect**: it makes the electrical engineer a health associate for the whole rulebook, and čl. 45b gives this profession
a way to the specialisation. What is left is a gap in the annex (no programme written for electrical engineers), not a contradiction. Čl. 1 of 99/21 has not been
found (MH-1186); had it opened the programme to them or removed tač. c, there would be no pair at all, so the rejection does not depend on it.
-/

namespace BihLaw.Findings.Bih2059

open BihLaw

inductive Profession where
  | psychologist
  | physicist
  | electricalEngineer
  deriving DecidableEq, Repr

inductive Branch where
  | medicalPhysics
  | clinicalPsychology
  deriving DecidableEq, Repr

/-- A health associate (čl. 1 st. 3) and the branch asked for. The other conditions (čl. 11, 12) are met. -/
structure Applicant where
  profession : Profession
  branch : Branch
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o specijalizacijama i subspecijalizacijama zdravstvenih radnika i zdravstvenih saradnika"
    gazette := "Službene novine Federacije BiH 75/20, 99/21, 53/26, 84/26", article }

/-- The condition for candidates printed in Prilog 3: physics for medical physics, none for clinical psychology. -/
def admitted (a : Applicant) : Prop := a.branch = .medicalPhysics → a.profession = .physicist

/-- Prilog 3, row 1. Condition: the branch is medical physics. Compliant: training in it only for graduates in physics. -/
def physicsOnly : Norm Applicant Bool :=
  { source := src "Prilog 3"
    enacted := 20201027
    scope := fun a => a.branch = .medicalPhysics
    deontic := .duty fun a trains => trains = true → a.profession = .physicist }

/-- Čl. 2 st. 2 with st. 3 and 6: every health associate may specialise, in a branch whose programme admits the person. -/
def associatesMaySpecialise : Norm Applicant Bool :=
  { source := src "čl. 2 st. 2"
    enacted := 20201027
    scope := fun _ => True
    deontic := .permission fun a trains => trains = true ∧ admitted a }

theorem no_collision (a : Applicant) : ¬ Collide associatesMaySpecialise physicsOnly a :=
  fun ⟨_, hb, _, hp, hn⟩ => hn fun _ => hp.2 hb.1

/-- **BIH-2059 is no genuine conflict.** -/
theorem not_genuine : ¬ GenuineConflict associatesMaySpecialise physicsOnly :=
  fun ⟨a, h⟩ => no_collision a h.1

/-- Čl. 2 st. 2 read as a permission for any branch. -/
def unconditional : Norm Applicant Bool :=
  { associatesMaySpecialise with deontic := .permission fun _ trains => trains = true }

theorem collide_if_unconditional : Collide unconditional physicsOnly ⟨.electricalEngineer, .medicalPhysics⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, true, rfl, fun h => Profession.noConfusion (h rfl)⟩

/-- Also then the row on one branch prevails over the paragraph on all of them. -/
theorem settled_if_unconditional : Settled physicsOnly unconditional :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨.psychologist, .clinicalPsychology⟩, trivial, fun h => Branch.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- What the rejection rests on: a rule for electrical engineers alone, in any branch, would cross with the row and leave the pair unsettled. -/
def engineersOnly : Norm Applicant Bool :=
  { unconditional with scope := fun a => a.profession = .electricalEngineer }

theorem genuine_if_by_profession : GenuineConflict engineersOnly physicsOnly :=
  ⟨⟨.electricalEngineer, .medicalPhysics⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, true, rfl, fun h => Profession.noConfusion (h rfl)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.electricalEngineer, .clinicalPsychology⟩) rfl (fun h => Branch.noConfusion h))
      (not_moreSpecific_of (t := ⟨.physicist, .medicalPhysics⟩) rfl (fun h => Profession.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih2059
