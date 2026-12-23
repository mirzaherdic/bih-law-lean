import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1034: who heads the expert group (stručni aktiv) of a preschool institution in Bosansko-podrinjski kanton Goražde: the head of the educational process (Zakon o predškolskom odgoju i obrazovanju čl. 53 st. 3) vs a chair whom the members of the group elect (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 34 st. 3)

Formalized in MH-915.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 34 st. 1:
'Stručni aktivi formiraju se od stručnih radnika po uzrasnim grupama u kojima se realizira odgojnoobrazovni proces.'
st. 3: 'Stručnim aktivom rukovodi predsjednik aktiva kojeg biraju članovi aktiva.' čl. 33 st. 2: 'Stručnim vijećem
rukovodi direktor predškolske ustanove.' čl. 3 binds the cantons' education authorities and the registered institutions;
čl. 51: cantonal laws to be aligned within six months.

Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog
kantona Goražde 15/09, 7/14; 7/14 did not touch the article), čl. 53 st. 1: 'Stručni aktivi formiraju se od stručnih
radnika po uzrasnim grupama u kojima se realizira odgojno obrazovni proces.' st. 3: 'Stručnim aktivom rukovodi
rukovodilac odgojno-obrazovnog procesa.' st. 4: 'U predškolskim ustanovama u kojima zbog kapaciteta i veličine ustanove
ne postoje stručni aktivi, poslove stručnih aktiva obavljat će stručno vijeće.' čl. 52 st. 2: 'Stručnim vijećem rukovodi
direktor predškolske ustanove.'

Modelling choices.
* Situation: a preschool institution of the canton and one age group's staff, after the members have made their choice of
  chair. The members' choice is a fact of the situation, not of the conduct: the framework law leaves it to them, and no
  one else can make it for them. Conduct: the person who leads the group.
* Both rules presuppose that the group exists; čl. 53 st. 4 says what happens where it does not. That is a condition of
  both norms (`groupExists`), not an exception to one.
* `Reading.office`: 'rukovodilac odgojno-obrazovnog procesa' is the person who heads the institution's educational
  process. The words occur once in the act and are not defined; the educational process is what the institution carries
  out in all its age groups (čl. 53 st. 1 'po uzrasnim grupama u kojima se realizira odgojno obrazovni proces'), so its
  head is a post in the institution and holds the lead by office. Whether the post is the director's or another's makes no
  difference. `Reading.groupLeader`: the words merely name whoever leads the group, however chosen. Then the sentence
  would say that the group is led by its leader; it is not the reading taken, but `no_collision_groupLeader` shows that
  the finding depends on it.
* Where the members elect the head of the process both laws are honoured (`no_collision_same_person`); the finding is
  about the other choices, which the framework law leaves open and the cantonal law closes.
* Binding force: framework čl. 3, čl. 51. No provision in corpus ranks the framework law above cantonal law; whether the
  State could bind the cantons in preschool education is a constitutional question this module does not decide. No clause
  of either act yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1034

/-- A member of the staff who may lead the expert group. -/
inductive Person where
  /-- the head of the institution's educational process -/
  | headOfProcess
  /-- an educator of the age group who does not hold that post -/
  | educator
  deriving Repr, DecidableEq

/-- An age group's staff in a preschool institution of the canton. -/
structure Group where
  /-- An expert group exists for it (false where the institution is too small, BPK čl. 53 st. 4). -/
  groupExists : Bool
  /-- The person the members elected as chair. -/
  elected : Person
  deriving Repr

inductive Reading where
  | office
  | groupLeader
  deriving Repr, DecidableEq

/-- 88/07 čl. 34 st. 3: 'Stručnim aktivom rukovodi predsjednik aktiva kojeg biraju članovi aktiva.'

Conditions encoded: an expert group exists. Compliant: the chair elected by the members leads it. -/
def framework : Norm Group Person :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 88/07",
        article := "čl. 34 st. 3" }
    scope := fun g => g.groupExists = true
    deontic := .duty fun g leader => leader = g.elected }

/-- BPK čl. 53 st. 3: 'Stručnim aktivom rukovodi rukovodilac odgojno-obrazovnog procesa.'

Conditions encoded: an expert group exists (st. 4). Compliant: on the office reading, the head of the educational process
leads it; on the other reading, anyone who does. -/
def cantonLaw (r : Reading) : Norm Group Person :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
        act := "Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde",
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 15/09, 7/14",
        article := "čl. 53 st. 3" }
    scope := fun g => g.groupExists = true
    deontic := .duty fun _ leader =>
      match r with
      | .office => leader = .headOfProcess
      | .groupLeader => True }

/-- Witness: in a kindergarten in Goražde with several age groups, the educators of the oldest group form an expert group
and elect one of themselves, who is not the head of the educational process. -/
def witness : Group := { groupExists := true, elected := .educator }

/-- In the witness the group exists, so both norms govern. The framework law has the elected educator lead it, the
cantonal law the head of the educational process: no one person is both. Different legal orders and no deferring clause:
genuine. -/
theorem conflict : GenuineConflict framework (cantonLaw .office) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  exact Person.noConfusion (h1.symm.trans h2)

/-- Control: where the members elect the head of the process, that person's lead honours both. -/
theorem no_collision_same_person :
    ¬ Collide framework (cantonLaw .office) { groupExists := true, elected := .headOfProcess } :=
  fun ⟨_, _, h⟩ => h .headOfProcess ⟨rfl, rfl⟩

/-- Control: in an institution without expert groups (čl. 53 st. 4) neither rule governs. -/
theorem no_collision_no_group (p : Person) (r : Reading) :
    ¬ Collide framework (cantonLaw r) { groupExists := false, elected := p } :=
  fun ⟨h, _⟩ => Bool.noConfusion h.1

/-- On the reading that the cantonal words name whoever leads the group, nothing collides. -/
theorem no_collision_groupLeader (g : Group) : ¬ Collide framework (cantonLaw .groupLeader) g :=
  fun ⟨_, _, h⟩ => h g.elected ⟨rfl, trivial⟩

end BihLaw.Findings.Bih1034
