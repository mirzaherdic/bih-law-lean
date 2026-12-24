import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1334: every student may take part in the elections for student seats in student representative bodies (Okvirni zakon o visokom obrazovanju čl. 36 st. 2) vs in Kanton Sarajevo only one who has paid the membership fee and has 60 ECTS in the last two study years may stand (Zakon o studentskom organizovanju čl. 39 st. 2 with čl. 8 st. 1, čl. 9 st. 3, 4)

Formalized in MH-997.

Modelling choices.
* Situation: an enrolled student and the election of a student representative body of the institution. Conduct: the student votes or
  stands.
* `Reading` of 'učestvovati na izborima za studentska mjesta': it covers standing for a seat (`.standing`, on which the theorem
  rests: the seats are the students', and without candidates there is no taking part), or only voting (`.voting`; then čl. 39 st. 2,
  which is about candidates, takes nothing away).
* The right 'može biti dodatno razrađena u statutu ustanove': an elaboration by the institution's statute, which the cantonal law is
  not. Whether a bar on some students could be an elaboration at all is a doubt kept in the finding's explanation.
* The bodies: the students' parliament and councils are the representative body of framework čl. 40 st. 1, set up under the
  institution's general act (KS čl. 25 st. 1, 37 st. 2).
* Binding force: framework čl. 63 st. 1 has cantonal laws on higher education harmonised with it. Whether the State could bind the
  cantons is a constitutional question not decided here. No clause of either act orders the norms.
-/

namespace BihLaw.Findings.Bih1334

/-- An enrolled student and an election of student representatives. -/
structure Student where
  /-- The body is a student representative body set up under the institution's statute (framework čl. 36 st. 2). -/
  statutoryBody : Bool
  /-- The institution is a theological faculty, school or academy (framework čl. 65). -/
  theological : Bool
  /-- The body is one of a student organisation of the KS law (čl. 13). -/
  studentOrganisation : Bool
  /-- The membership fee is paid (KS čl. 9 st. 3). -/
  feePaid : Bool
  /-- ECTS credits collected in the last two study years (KS čl. 8 st. 1). -/
  credits : Nat
  /-- Studies by the old curriculum (KS čl. 8 st. 1). -/
  oldCurriculum : Bool
  /-- Repeated one study year twice (KS čl. 8 st. 1). -/
  repeatedTwice : Bool
  deriving Repr

inductive Act where
  | vote
  | stand
  deriving Repr, DecidableEq

inductive Reading where
  | standing
  | voting
  deriving Repr, DecidableEq

/-- Framework čl. 36 st. 2: 'Studenti imaju sljedeća prava, koja mogu biti dodatno razrađena u statutu ustanove: … učestvovati na
izborima za studentska mjesta u studentskim predstavničkim i drugim tijelima ustanovljenim u skladu sa statutom ustanove'.

Conditions encoded: a student (every situation), a body set up under the statute. Exception (added by the cross-check, MH-1287):
čl. 65, 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' Allowed: voting and, on `.standing`, standing. -/
def right (r : Reading) : Norm Student Act :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 59/07, 59/09", article := "čl. 36 st. 2" }
    scope := fun s => s.statutoryBody = true
    exceptions := [
      { source :=
          { jurisdiction := .state, rank := .law,
            act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
            gazette := "Službeni glasnik BiH 59/07, 59/09", article := "čl. 65" }
        holds := fun s => s.theological = true }]
    deontic := .permission fun _ a => a = .stand → r = .standing }

/-- KS čl. 8 st. 1 (60 ECTS in the last two study years 'odnosno' no year repeated twice, for the old curriculum) and čl. 9 st. 3, 4
(the fee). -/
def Qualified (s : Student) : Prop :=
  s.feePaid = true ∧ (60 ≤ s.credits ∨ (s.oldCurriculum = true ∧ s.repeatedTwice = false))

/-- KS čl. 39 st. 2: 'Za članstvo u studentskoj organizaciji ne može se kandidovati student koji ne ispunjava uslove iz čl. 8. i 9.
ovog Zakona.'

Conditions encoded: an election in a student organisation, a student who does not meet čl. 8 and 9. Compliant: does not stand. -/
def bar : Norm Student Act :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law,
        act := "Zakon o studentskom organizovanju na području Kantona Sarajevo",
        gazette := "Službene novine Kantona Sarajevo 11/10", article := "čl. 39 st. 2" }
    scope := fun s => s.studentOrganisation = true ∧ ¬ Qualified s
    deontic := .duty fun _ a => a ≠ .stand }

/-- A second-year student with 40 ECTS in all, fee paid, and the election of the faculty's students' council. -/
def witness : Student :=
  { statutoryBody := true, theological := false, studentOrganisation := true, feePaid := true, credits := 40, oldCurriculum := false,
    repeatedTwice := false }

/-- In the witness the framework law lets the student stand and the cantonal law forbids it. Different legal orders and no
deferring clause: genuine. -/
theorem conflict : GenuineConflict (right .standing) bar :=
  ⟨witness, ⟨⟨rfl, fun e he => by
      simp only [right, List.mem_singleton] at he
      subst he
      exact fun h => Bool.noConfusion h⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by simp [Qualified, witness]⟩,
    ⟨.stand, fun _ => rfl, fun h => h rfl⟩⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- If taking part means voting, nothing collides. -/
theorem no_collision_voting (s : Student) : ¬ Collide (right .voting) bar s :=
  fun ⟨_, _, ⟨_, ha, hn⟩⟩ => hn fun h => Reading.noConfusion (ha h)

/-- Control: a student who meets čl. 8 and 9 stands under both laws. -/
theorem no_collision_qualified (r : Reading) (s : Student) (h : Qualified s) : ¬ Collide (right r) bar s :=
  fun ⟨_, hb, _⟩ => hb.1.2 h

end BihLaw.Findings.Bih1334
