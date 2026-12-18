import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0308, cross-check (MH-579)

Second formalization, written without reading `BihLaw.Findings.Bih0308` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26):

* čl. 106 st. 1: "Direktor raspisuje javni konkurs za upražnjeno radno mjesto nastavnika, stručnog saradnika,
  sekretara i računovođe, obavezno posredstvom Zavoda za zapošljavanje Republike Srpske."
* čl. 107 st. 1: "Prije raspisivanja konkursa za popunu upražnjenog radnog mjesta za radnike iz člana 106.
  stav 1. ovog zakona, sa punim ili nepunim radnim vremenom, direktor je dužan rasporediti: 1) nastavnika koji
  je ostao bez norme ili ima nepunu normu časova za određeni nastavni predmet u školi, 2) nastavnika škole sa
  područja aktiva direktora za čijim radom je djelimično ili potpuno prestala potreba u drugoj školi."
* čl. 107 st. 2: "Raspoređivanje radnika iz stava 1. ovog člana vrši se za radnike koji imaju zaključen ugovor
  o radu na neodređeno vrijeme sa školom."
* čl. 107 st. 4 and 5: if the post is still not filled after st. 1, the directors' aktiv exchanges information
  on available teachers (st. 4), and only "nakon raspoređivanja radnika iz stava 4." the presidents of the
  aktivs exchange it with the directors of primary schools of the local self-government unit (st. 5).
* čl. 109 st. 1: in a sudden absence (illness, other justified absence) "kada obavljanje poslova ne trpi
  odgađanje, direktor škole može, bez raspisivanja javnog konkursa, zaključiti ugovor o radu na određeno
  vrijeme … a najduže do 60 dana" (an exception to the competition).

*Reading.* Čl. 106 st. 1 ("raspisuje", indicative) is the director's duty to fill a vacant post by public
competition; čl. 107 puts a duty to assign certain teachers before it, and st. 2 limits that assignment to
workers with a contract of indefinite duration with the school. So where the only teacher of the school
without a full norm for the subject has a fixed-term contract, and no teacher of st. 1 t. 2, st. 4 or st. 5 is
available, nobody may be assigned under čl. 107 and the director must announce the competition. The vacant
post "sa punim ili nepunim radnim vremenom" includes surplus hours of a subject that make a part-time post: the
Pravilnik itself (čl. 21 st. 2, below) calls what is left of the surplus "упражњено мјесто наставника".

**Bylaw.** Правилник о 40-часовној радној седмици у средњој школи (Službeni glasnik Republike Srpske 82/21,
74/22, 70/23, 80/25), čl. 21 st. 2: "Приje пoдjeлe чaсoвa прeкo нoрмe, шкoлa je oбaвeзнa вишaк чaсoвa
распоредити наставнику који је остао без норме или има непуну норму часова за одређени наставни предмет у
школи, наставнику средње школе са подручја актива директора за чијим радом је дјелимично или потпуно престала
потреба у другој школи или наставнику основне школе за чијим радом је дјелимично или потпуно престала потреба у
другој школи са подручја јединице локалне самоуправе на којој се средња школа налази, a aкo тaквих нaстaвникa
нeмa, школа је обавезна рaсписaти jaвни кoнкурс …".

*Reading.* The three kinds of teacher are alternatives ("или"), with no condition on the contract; the
competition comes only "aкo тaквих нaстaвникa нeмa". So a teacher of the school without a full norm on a
fixed-term contract must be given the surplus hours, and no competition is announced.

**The pair.** Where the school has surplus hours of a subject forming a vacant part-time post and the only
teacher available is a teacher of the school without a full norm employed for a fixed term, the Pravilnik
requires the hours to go to that teacher and the law requires a public competition. The other difference of the
claim (the law puts the directors' area before primary teachers, the Pravilnik lists them as alternatives) is
not a clash of two duties: assigning the area teacher honours both. It is not modelled.

**Conduct.** How the surplus hours are filled.
-/

namespace BihLaw.Findings.Bih0308CrossCheck

open BihLaw

/-- Surplus hours of one subject in an RS secondary school, before the distribution of over-norm hours, and
the teachers available for them. -/
structure Situation where
  /-- a public or private secondary school under the law -/
  secondarySchool : Bool
  /-- surplus hours of a subject, forming a vacant post with full or part-time hours (law čl. 107 st. 1;
  Pravilnik čl. 21 st. 2 "вишaк чaсoвa", "упражњено мјесто наставника") -/
  surplusHours : Bool
  /-- a teacher of the school without a (full) norm for the subject -/
  schoolTeacherWithoutNorm : Bool
  /-- that teacher has a contract of indefinite duration with the school (law čl. 107 st. 2) -/
  schoolTeacherIndefinite : Bool
  /-- a secondary teacher of the directors' area for whose work the need ceased in another school -/
  areaTeacher : Bool
  /-- that area teacher has a contract of indefinite duration with their school -/
  areaTeacherIndefinite : Bool
  /-- a primary teacher of the local self-government unit for whose work the need ceased -/
  primaryTeacher : Bool
  /-- the teacher concerned agrees to the assignment (law čl. 107 st. 3) -/
  teacherAgrees : Bool
  /-- the hours are needed because of a sudden absence that cannot wait (law čl. 109 st. 1) -/
  suddenAbsence : Bool
  deriving Repr, DecidableEq

inductive Conduct where
  | assignSchoolTeacher
  | assignAreaTeacher
  | assignPrimaryTeacher
  | publicCompetition
  | other
  deriving Repr, DecidableEq

def zsov (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о 40-часовној радној седмици у средњој школи",
    gazette := "Službeni glasnik Republike Srpske 82/21, 74/22, 70/23, 80/25", article }

/-- Law čl. 109 st. 1: a sudden absence lets the director hire for up to 60 days "bez raspisivanja javnog
konkursa". -/
def suddenAbsenceException : Exception Situation :=
  { source := zsov "čl. 109 st. 1", holds := fun s => s.suddenAbsence = true }

/-- Some teacher the law lets the director assign before the competition: of čl. 107 st. 1 t. 1 or t. 2 (st. 4)
with a contract of indefinite duration (st. 2, which speaks of "radnika iz stava 1."), or a primary teacher of
st. 5, for whom the law states no contract condition. (The blind version also required the primary teacher's
contract to be of indefinite duration; corrected after the comparison with `BihLaw.Findings.Bih0308`, whose
reading follows the text. The witness has no primary teacher, so the proof is unchanged.) -/
def lawAssignable (s : Situation) : Prop :=
  (s.schoolTeacherWithoutNorm = true ∧ s.schoolTeacherIndefinite = true) ∨
    (s.areaTeacher = true ∧ s.areaTeacherIndefinite = true) ∨
    s.primaryTeacher = true

/-- Law čl. 106 st. 1 with čl. 107 st. 1, 2, 4, 5: a vacant post of a teacher in a secondary school, with no
teacher assignable under čl. 107, is filled by a public competition. Exception: čl. 109 st. 1. -/
def lawCompetition : Norm Situation Conduct :=
  { source := zsov "čl. 106 st. 1; čl. 107 st. 1, 2, 4, 5",
    scope := fun s => s.secondarySchool = true ∧ s.surplusHours = true ∧ ¬ lawAssignable s,
    exceptions := [suddenAbsenceException],
    deontic := .duty fun _ c => c = .publicCompetition }

/-- Pravilnik čl. 21 st. 2: before over-norm hours are distributed the school "je oбaвeзнa вишaк чaсoвa
распоредити" to a teacher of the school without a (full) norm, a secondary teacher of the directors' area or a
primary teacher of the local unit, whatever their contract. Conditions: surplus hours in a secondary school and
at least one such teacher. Compliant: assigning a teacher of a kind that is available. -/
def pravilnikAssignment : Norm Situation Conduct :=
  { source := pravilnik "čl. 21 st. 2",
    scope := fun s => s.secondarySchool = true ∧ s.surplusHours = true ∧
      (s.schoolTeacherWithoutNorm = true ∨ s.areaTeacher = true ∨ s.primaryTeacher = true),
    deontic := .duty fun s c =>
      (c = .assignSchoolTeacher ∧ s.schoolTeacherWithoutNorm = true) ∨
      (c = .assignAreaTeacher ∧ s.areaTeacher = true) ∨
      (c = .assignPrimaryTeacher ∧ s.primaryTeacher = true) }

/-- Surplus hours in an RS secondary school; the only teacher available is a teacher of the school without a
full norm on a fixed-term contract, who agrees; no sudden absence. -/
def witness : Situation :=
  { secondarySchool := true, surplusHours := true, schoolTeacherWithoutNorm := true,
    schoolTeacherIndefinite := false, areaTeacher := false, areaTeacherIndefinite := false,
    primaryTeacher := false, teacherAgrees := true,
    suddenAbsence := false }

theorem law_applies (s : Situation) (h : lawCompetition.scope s) (ha : s.suddenAbsence = false) :
    lawCompetition.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [lawCompetition, List.mem_singleton] at he
  subst he
  simp [suddenAbsenceException, ha]

theorem not_assignable_witness : ¬ lawAssignable witness := by
  simp [lawAssignable, witness]

/-- The competition the law requires is no assignment the Pravilnik requires. -/
theorem clash (s : Situation) : Deontic.Clash lawCompetition.deontic pravilnikAssignment.deontic s := by
  intro c ⟨hl, hp⟩
  simp only [lawCompetition] at hl
  subst hl
  simp [pravilnikAssignment] at hp

/-- A law and its bylaw (different ranks), neither yielding: no reconciling rule; the law prevails by
*lex superior*, so the Pravilnik is unlawful where they collide. -/
theorem unsettled :
    ¬ Settled lawCompetition pravilnikAssignment ∧ ¬ Settled pravilnikAssignment lawCompetition :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: surplus hours of a subject in an RS secondary school, and the only teacher available is a
teacher of the school without a full norm employed for a fixed term. The law excludes that teacher from
assignment (čl. 107 st. 2) and requires the competition (čl. 106 st. 1); the Pravilnik requires the hours to go
to that teacher and a competition only "aкo тaквих нaстaвникa нeмa" (čl. 21 st. 2). No conduct does both.
Different ranks, neither yielding: genuine. -/
theorem conflict : GenuineConflict lawCompetition pravilnikAssignment :=
  ⟨witness,
    ⟨law_applies witness ⟨rfl, rfl, not_assignable_witness⟩ rfl,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩, clash witness⟩,
    unsettled⟩

/-- Control: if that teacher has a contract of indefinite duration, the law assigns them too and does not
require the competition: no collision. -/
theorem no_collision_indefinite :
    ¬ Collide lawCompetition pravilnikAssignment { witness with schoolTeacherIndefinite := true } := by
  intro ⟨⟨⟨_, _, h⟩, _⟩, _⟩
  exact h (Or.inl ⟨rfl, rfl⟩)

/-- Control: in a sudden absence the law's competition yields (čl. 109 st. 1). -/
theorem no_collision_sudden_absence :
    ¬ Collide lawCompetition pravilnikAssignment { witness with suddenAbsence := true } :=
  not_collide_of_defeated_left ⟨suddenAbsenceException, List.mem_singleton.mpr rfl, rfl⟩

end BihLaw.Findings.Bih0308CrossCheck
