import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1205: who elects the chair of an expert group (stručni aktiv) in a preschool institution of Kanton Sarajevo: the educators' council (Zakon o predškolskom odgoju i obrazovanju čl. 44 st. 2) vs the members of the group (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 34 st. 3)

Formalized in MH-960, in the shape of BIH-1034 (Bosansko-podrinjski kanton).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 34 st. 1:
'Stručni aktivi formiraju se od stručnih radnika po uzrasnim grupama u kojima se realizira odgojnoobrazovni proces.'
st. 3: 'Stručnim aktivom rukovodi predsjednik aktiva kojeg biraju članovi aktiva.' čl. 3 binds the cantons' education
authorities and the registered institutions; čl. 51: cantonal laws to be aligned within six months.

Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22;
no amendment touched čl. 42 to 44), čl. 43 st. 1: 'Stručno vijeće odgajatelja čine svi zaposlenici koji učestvuju u
neposrednom odgojno-obrazovnom radu u predškolskoj ustanovi, a obavlja sljedeće poslove: … e) formira, prati i analizira rad
stručnih tijela, komisija, odbora i aktiva'. čl. 44 st. 1: 'Stručni aktiv čine zaposlenici koji učestvuju u neposrednom
odgojno obrazovnom radu po uzrasnim grupama …'. st. 2: 'Stručnim aktivom rukovodi predsjednik aktiva izabran na stručnom
vijeću odgajatelja.'

Modelling choices.
* Situation: an expert group in a preschool institution of the canton, with the person its members choose and the person the
  educators' council chooses. The choices are facts of the situation, not of the conduct, as in BIH-1034: each law leaves the
  choice to a body, and no one else can make it for that body. Conduct: the person who leads the group.
* `Reading.council`: 'izabran na stručnom vijeću' says that the council elects. An organ is named by its session ('izabran
  na skupštini'); the council is one of the two 'stručni organi' (čl. 42), it forms the groups and follows their work
  (čl. 43 st. 1 tač. e), and the sentence names no other elector. `Reading.venue`: the words name only the session at which
  the group's own members elect. Then both laws are honoured (`no_collision_venue`). The first is taken: on the second the
  law would say where the vote is held and not who votes. The finding rests on this reading.
* The council holds all staff in direct educational work, a group only those of its age group, so in an institution with
  several groups the two bodies differ and can choose differently. Where they choose the same person, as they do where the
  institution has a single group and the bodies coincide, nothing collides (`no_collision_same_choice`).
* Binding force: framework čl. 3, čl. 51. No provision in corpus ranks the framework law above cantonal law; whether the
  State could bind the cantons in preschool education is a constitutional question this module does not decide. No clause
  of either act yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1205

/-- Two members of the expert group. -/
inductive Person where
  | educatorA
  | educatorB
  deriving Repr, DecidableEq

/-- An age group's staff in a preschool institution of the canton. -/
structure Group where
  /-- An expert group exists for it. -/
  groupExists : Bool
  /-- The person the members of the group choose as chair. -/
  membersChoice : Person
  /-- The person the educators' council chooses as chair. -/
  councilChoice : Person
  deriving Repr

/-- The two readings of 'izabran na stručnom vijeću odgajatelja'. -/
inductive Reading where
  /-- The council elects. -/
  | council
  /-- The members of the group elect, at the council's session. -/
  | venue
  deriving Repr, DecidableEq

/-- 88/07 čl. 34 st. 3: 'Stručnim aktivom rukovodi predsjednik aktiva kojeg biraju članovi aktiva.'

Conditions encoded: an expert group exists. Compliant: the chair the members choose leads it. -/
def framework : Norm Group Person :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 88/07",
        article := "čl. 34 st. 3" }
    scope := fun g => g.groupExists = true
    deontic := .duty fun g leader => leader = g.membersChoice }

/-- KS čl. 44 st. 2: 'Stručnim aktivom rukovodi predsjednik aktiva izabran na stručnom vijeću odgajatelja.'

Conditions encoded: an expert group exists. Compliant: on `.council`, the chair the council chooses leads it; on `.venue`,
the chair the members choose. -/
def cantonLaw (r : Reading) : Norm Group Person :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law,
        act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
        gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22",
        article := "čl. 44 st. 2" }
    scope := fun g => g.groupExists = true
    deontic := .duty fun g leader =>
      match r with
      | .council => leader = g.councilChoice
      | .venue => leader = g.membersChoice }

/-- Witness: in a kindergarten in Sarajevo with several age groups, the council elects educator A to chair the expert group
for the oldest children; the group's own members, a minority in the council, choose educator B. -/
def witness : Group := { groupExists := true, membersChoice := .educatorB, councilChoice := .educatorA }

/-- In the witness the group exists, so both norms govern. The framework law has the members' choice, B, lead it, the
cantonal law the council's, A: no one person is both. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict framework (cantonLaw .council) := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  exact Person.noConfusion (h1.symm.trans h2)

/-- Control: where both bodies choose the same person, that person's lead honours both. -/
theorem no_collision_same_choice (p : Person) (r : Reading) :
    ¬ Collide framework (cantonLaw r) { groupExists := true, membersChoice := p, councilChoice := p } :=
  fun ⟨_, _, h⟩ => h p ⟨rfl, by cases r <;> rfl⟩

/-- On the reading that the cantonal words name only the session at which the members vote, nothing collides. -/
theorem no_collision_venue (g : Group) : ¬ Collide framework (cantonLaw .venue) g :=
  fun ⟨_, _, h⟩ => h g.membersChoice ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1205
