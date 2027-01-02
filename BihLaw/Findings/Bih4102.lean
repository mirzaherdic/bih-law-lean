import BihLaw.Defeasible

/-!
# BIH-4102: exercises in the social sciences held by one person: groups of 50 allowed (Kanton Sarajevo, Normativi i standardi čl. 7 st. 5) vs no more students than the table sets for one group, 25 (čl. 7 st. 6, third sentence)

Normativi i standardi za obavljanje djelatnosti visokog obrazovanja na području Kantona Sarajevo, Službene novine Kantona Sarajevo
41/26; adopted and in force on 1 October 2026. Formalized in MH-3643.

**Does the third sentence of st. 6 speak only of several groups taught together?** No words decide.
* For that reading: the paragraph opens with 'Istovremena realizacija vježbi za više nastavnih grupa u istom terminu i/ili prostoru', and
  its second sentence goes on with 'U tom slučaju'. 'Ukupan broj studenata' is a natural expression for several groups added up. On the other
  reading one person could never hold a group of 50, and could not take the group of 26 to 37 that st. 3 leaves undivided.
* Against it: the third sentence opens with a condition of its own ('Ukoliko vježbe realizuje jedan nastavnik, saradnik …'), does not
  repeat 'u tom slučaju', and names the limit for 'jednu nastavnu grupu iz tabele', not the limit of the groups joined.
`conflict` takes the words as they stand; `no_collision_if_only_joined` is the other reading.

**Does st. 5 change the number st. 6 refers to?** Also open: st. 5 departs from the numbers 'definisani u tabeli iz stava (1)' for the
social sciences, but leaves the table as it is, and st. 6 refers to the table and not to st. 5 (`no_collision_if_table_replaced`).

**Priority.** One act and one date. The conditions cross: st. 5 is for one field and any number of staff, st. 6 for every field and one
person. If st. 5 is compared only for groups held by one person, it is the narrower rule and prevails (`settled_if_one_person_compared`).
No clause of either paragraph gives way.

Modelling choices.
* 'Optimalan broj' (st. 1) is no limit by itself; st. 6 makes the table's number one ('ne može prelaziti').
* St. 6 speaks of 'vježbe', so seminars are left out of its scope. St. 5 speaks of 'nastavne grupe' and covers every row of its field.
* 'I sa 50 studenata' allows groups of up to 50. 'Što se preciznije utvrđuje statutom i općim aktom' is taken as done by the institution.
-/

namespace BihLaw.Findings.Bih4102

/-- The groups of sciences of the table in čl. 7 st. 1. -/
inductive Field where
  | arts
  | humanities
  | natural
  | medical
  | technical
  | social
  deriving DecidableEq, Repr

/-- The rows used here: 'auditorne vježbe, računske vježbe i sl.' and 'seminari', which every field has, and the rows of a field of its
own, by the number printed there (in the social sciences: 'predmeti iz oblasti kinezologije', 15). -/
inductive Work where
  | auditory
  | seminar
  | special (number : Nat)
  deriving DecidableEq, Repr

/-- Teaching in groups that an institution organizes. -/
structure Teaching where
  field : Field
  work : Work
  /-- Teachers, associates or other teaching staff who hold it together. -/
  staff : Nat
  /-- The institution's statute and general act provide for groups of 50 (st. 5, 'što se preciznije utvrđuje'). -/
  providedByStatute : Bool
  deriving Repr

/-- Who is taught at one time and place: how many groups, and how many students in each. -/
structure Session where
  groups : Nat
  perGroup : Nat
  deriving Repr

/-- 'Ukupan broj studenata'. -/
def Session.total (c : Session) : Nat := c.groups * c.perGroup

/-- The number of the table in čl. 7 st. 1: 25 for auditory exercises and for seminars in all six fields. -/
def table (s : Teaching) : Nat :=
  match s.work with
  | .auditory => 25
  | .seminar => 25
  | .special n => n

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Normativi i standardi za obavljanje djelatnosti visokog obrazovanja na području Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 41/26", article }

/-- Čl. 7 st. 5: "U odnosu na broj studenata u grupama koji su definisani u tabeli iz stava (1) ovog člana, visokoškolske ustanove za
grupaciju društvenih nauka mogu formirati nastavne grupe i sa 50 studenata, što se preciznije utvrđuje statutom i općim aktom
visokoškolske ustanove."

Conditions encoded: the social sciences; the statute provides for it. Allowed: one group of up to 50. `only` restricts the cases compared (for the
control). -/
def groupsOf50With (only : Teaching → Prop) : Norm Teaching Session :=
  { source := src "čl. 7 st. 5"
    enacted := 20261001
    scope := fun s => s.field = .social ∧ s.providedByStatute = true ∧ only s
    deontic := .permission fun _ c => c.groups = 1 ∧ c.perGroup ≤ 50 }

def groupsOf50 : Norm Teaching Session := groupsOf50With fun _ => True

/-- Čl. 7 st. 6, third sentence: "Ukoliko vježbe realizuje jedan nastavnik, saradnik ili drugo stručno-nastavno osoblje, ukupan broj
studenata ne može prelaziti broj studenata propisan za jednu nastavnu grupu iz tabele iz stava (1) ovog člana."

Conditions encoded: exercises (not a seminar); one person holds them. `content` is the limit, so that the controls can read it otherwise. -/
def onePersonWith (content : Teaching → Session → Prop) : Norm Teaching Session :=
  { source := src "čl. 7 st. 6"
    enacted := 20261001
    scope := fun s => s.work ≠ .seminar ∧ s.staff = 1
    deontic := .duty content }

/-- The words as they stand: the total never exceeds the table's number. -/
def onePerson : Norm Teaching Session := onePersonWith fun s c => c.total ≤ table s

/-- Auditory exercises in the social sciences held by one associate, at an institution whose statute provides for groups of 50. -/
def witness : Teaching := { field := .social, work := .auditory, staff := 1, providedByStatute := true }

/-- The same with two members of staff. -/
def twoStaff : Teaching := { witness with staff := 2 }

/-- Auditory exercises in the technical sciences held by one associate. -/
def technical : Teaching := { witness with field := .technical }

theorem collide_witness : Collide groupsOf50 onePerson witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, trivial⟩,
    Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩,
    ⟨1, 50⟩, ⟨rfl, by decide⟩, by show ¬ (1 * 50 ≤ 25); decide⟩

/-- The witness in words: a faculty of social sciences whose statute provides for groups of 50 holds auditory exercises, in the academic
year 2026/27, for one group of 50 students with one associate. Čl. 7 st. 5 governs it by its field and allows the group. Čl. 7 st. 6 governs
it because one associate holds the exercises, and forbids more than the table's 25. -/
theorem conflict : GenuineConflict groupsOf50 onePerson :=
  ⟨witness, collide_witness,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := twoStaff) ⟨rfl, rfl, trivial⟩ (fun h => absurd h.2 (by decide)))
      (not_moreSpecific_of (t := technical) ⟨by decide, rfl⟩ (fun h => absurd h.1 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- If the third sentence of st. 6 only limits the joining of several groups, nothing collides: st. 5 allows one group. -/
theorem no_collision_if_only_joined (s : Teaching) :
    ¬ Collide groupsOf50 (onePersonWith fun s c => 1 < c.groups → c.total ≤ table s) s := by
  intro ⟨_, _, c, hc, hn⟩
  exact hn fun h => absurd hc.1 (by omega)

/-- If st. 5 puts 50 in the place of the table's number also where st. 6 refers to it, nothing collides. -/
theorem no_collision_if_table_replaced (s : Teaching) :
    ¬ Collide groupsOf50
      (onePersonWith fun s c => c.total ≤ if s.field = .social ∧ s.providedByStatute = true then 50 else table s) s := by
  intro ⟨ha, _, c, hc, hn⟩
  apply hn
  show c.groups * c.perGroup ≤ _
  rw [if_pos ⟨ha.1.1, ha.1.2.1⟩, hc.1, Nat.one_mul]
  exact hc.2

/-- St. 5 for exercises held by one person, compared alone, is strictly narrower than st. 6 and prevails. -/
theorem settled_if_one_person_compared :
    Settled (groupsOf50With fun s => s.work ≠ .seminar ∧ s.staff = 1) onePerson :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2.2, technical, ⟨by decide, rfl⟩, fun h => absurd h.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Two members of staff with one group of 50: st. 6, third sentence, does not reach them. -/
theorem no_collision_two_staff : ¬ Collide groupsOf50 onePerson twoStaff :=
  fun h => absurd h.2.1.1.2 (by decide)

end BihLaw.Findings.Bih4102
