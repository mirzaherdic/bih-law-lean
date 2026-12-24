import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0985: parents' council in preschool institutions of Zeničko-dobojski kanton with one or two groups: formed only where there are at least three groups, a general parents' meeting replacing it elsewhere (Zakon o predškolskom odgoju i obrazovanju čl. 66 st. 5–6) vs parents have the right to found a parents' council and the institution must help them (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 38 st. 1)

Formalized in MH-905.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 38 st. 1:
'Roditelji imaju pravo osnovati vijeće roditelja, a predškolska ustanova ima obavezu da im u tome pomogne. Članove ovog
vijeća biraju roditelji.' st. 2: 'Način i procedura osnivanja i rada vijeća roditelja utvrđuje se općim aktom predškolske
ustanove.' st. 3: the council's tasks (it presents the parents' views to the governing board, nominates the parents'
representative to it, …). čl. 53 st. 2: the act covers private institutions too. čl. 3 and čl. 51 bind the cantons.

Zakon o predškolskom odgoju i obrazovanju (Službene novine Zeničko-dobojskog kantona 12/26, not amended), čl. 66 st. 1:
'Roditelji imaju pravo osnovati vijeće roditelja, a predškolska ustanova ima obavezu pomoći im u tome.' st. 3: 'Broj
članova u vijeću roditelja mora biti paritetan broju odgojnih grupa.' st. 5: 'Vijeće roditelja se formira u predškolskim
ustanovama koje imaju minimalno tri odgojne grupe.' st. 6: 'U ustanovama s manjim brojem grupa uloga Vijeća roditelja
mijenja se općim roditeljskim sastankom.'

Modelling choices.
* Situation: a preschool institution, public or private, with a number of groups.
* Conduct: whether a council is founded, whether it acts for the parents (the tasks of framework čl. 38 st. 3), and
  whether the general parents' meeting takes that role.
* **Where a council is allowed, or where it is compulsory** (`Reading`). `.onlyFromThree` (taken): st. 5 says where a
  council is formed and st. 6 what stands in its place elsewhere, with no 'ako vijeće nije osnovano'; a council whose
  size follows the number of groups (st. 3) would have one or two members there. `.compulsoryFromThree`: st. 5 only makes
  the council compulsory from three groups and the right of st. 1 stays in smaller institutions; but st. 6 still hands
  the council's role to the meeting, so a council the parents found there may not do what framework čl. 38 st. 3 gives
  it, and the collision remains (`conflict_compulsoryFromThree`). Only if st. 6 is read as a fallback for want of a
  council (`.fallback`), words it does not have, does nothing collide (`no_collision_fallback`).
* ZDK čl. 66 st. 1 repeats the framework's right; st. 5–6 are the special rule for its own act and do not become milder
  by it. The framework's rule has no threshold, and st. 2 leaves to the institution's general act the manner and
  procedure of founding, not whether a council may exist.
* Binding force and priority: framework čl. 3, čl. 51. The norms belong to different legal orders and no clause orders
  them (`unsettled_of_order_ne`); whether the State could bind the cantons in preschool education is a constitutional
  question this module does not decide (as BIH-0261, BIH-0346).
-/

namespace BihLaw.Findings.Bih0985

/-- A preschool institution of the canton. -/
structure Institution where
  /-- A public or private preschool institution (framework čl. 18 st. 1, čl. 53 st. 2; ZDK čl. 85 st. 1). -/
  preschoolInstitution : Bool
  /-- Number of groups ('odgojne grupe'). -/
  groups : Nat
  /-- Founded after the law of 12/26 entered into force, or the six months ZDK čl. 83 st. 1 gives existing institutions
  to align their organisation and acts (to 6. 12. 2026) are over (condition added in the cross-check, MH-1204). -/
  alignmentOver : Bool
  deriving Repr

/-- How the parents are represented in it. -/
structure Representation where
  /-- The parents found a council. -/
  councilFounded : Bool
  /-- The council does the tasks of framework čl. 38 st. 3. -/
  councilActs : Bool
  /-- The general parents' meeting takes the council's role. -/
  meetingActs : Bool
  deriving Repr

/-- Three readings of ZDK čl. 66 st. 5–6 for institutions with fewer than three groups. -/
inductive Reading where
  /-- No council is formed there; the meeting takes its place. -/
  | onlyFromThree
  /-- A council is not compulsory there, but its role belongs to the meeting. -/
  | compulsoryFromThree
  /-- The meeting takes the role only where no council has been founded. -/
  | fallback
  deriving Repr, DecidableEq

/-- What each reading requires in an institution with fewer than three groups. -/
def Reading.requires : Reading → Representation → Prop
  | .onlyFromThree, c => c.councilFounded = false ∧ c.meetingActs = true
  | .compulsoryFromThree, c => c.councilActs = false ∧ c.meetingActs = true
  | .fallback, c => c.councilFounded = false → c.meetingActs = true

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/26",
    article := article }

/-- Framework čl. 38 st. 1 with st. 3 (quoted above).

Conditions encoded: a preschool institution, public or private; no number of groups. Allowed: the parents found a
council and it does its tasks. -/
def frameworkRight : Norm Institution Representation :=
  ({ source := frameworkSource "čl. 38 st. 1"
     applies := fun i => i.preschoolInstitution = true
     allows := fun _ c => c.councilFounded = true ∧ c.councilActs = true } :
    Permission Institution Representation).toNorm

/-- ZDK čl. 66 st. 6 with st. 5 (quoted above).

Conditions encoded: a preschool institution with at least one and fewer than three groups, its time to align (čl. 83 st. 1)
over. Compliant: as the reading
`r` requires. -/
def cantonMeeting (r : Reading) : Norm Institution Representation :=
  ({ source := cantonSource "čl. 66 st. 6"
     applies := fun i => i.preschoolInstitution = true ∧ 1 ≤ i.groups ∧ i.groups < 3 ∧
       i.alignmentOver = true
     compliant := fun _ c => r.requires c } : Duty Institution Representation).toNorm

/-- Witness: a private kindergarten in the canton with two groups, whose parents ask it to help them found a
council. -/
def witness : Institution := { preschoolInstitution := true, groups := 2, alignmentOver := true }

/-- Both norms govern the kindergarten with two groups: the framework law lets the parents found a council, the cantonal
law has none formed there and puts the general meeting in its place. Different legal orders and no deferring clause:
genuine. -/
theorem conflict : GenuineConflict frameworkRight (cantonMeeting .onlyFromThree) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide, rfl⟩,
    ⟨⟨true, true, false⟩, ⟨rfl, rfl⟩, fun hc => Bool.noConfusion hc.1⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The collision remains if st. 5 only says where a council is compulsory: st. 6 takes its role away in the smaller
institutions. -/
theorem conflict_compulsoryFromThree : GenuineConflict frameworkRight (cantonMeeting .compulsoryFromThree) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide, rfl⟩,
    ⟨⟨true, true, false⟩, ⟨rfl, rfl⟩, fun hc => Bool.noConfusion hc.1⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If the meeting only stands in where no council was founded, nothing collides. -/
theorem no_collision_fallback (i : Institution) : ¬ Collide frameworkRight (cantonMeeting .fallback) i := by
  intro ⟨_, _, _, ha, hn⟩
  exact hn fun hf => Bool.noConfusion (ha.1.symm.trans hf)

/-- Control: from three groups on the cantonal rule does not govern. -/
theorem no_collision_three_groups (r : Reading) (i : Institution) (h : 3 ≤ i.groups) :
    ¬ Collide frameworkRight (cantonMeeting r) i := by
  intro ⟨_, hb, _⟩
  exact absurd hb.1.2.2.1 (Nat.not_lt.mpr h)

end BihLaw.Findings.Bih0985
