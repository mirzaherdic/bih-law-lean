import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0583, cross-check (MH-652)

Second formalization, written without reading `BihLaw.Findings.Bih0583` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-652 (the finding's `defect`) and the text in
`corpus/state/zakon-o-lijekovima-i-medicinskim-sredstvima/` (Službeni glasnik BiH 58/08, no amendment found, see its
`meta.json`).

**The texts.**

* čl. 137: "Direktor Agencije je dužan, u roku od 30 dana od imenovanja, utvrditi Prijedlog pravilnika o unutrašnjoj
  organizaciji i sistematizaciji radnih mjesta Agencije i bez odgađanja ga podnijeti na mišljenje Stručnom vijeću.
  Stručno vijeće dat će mišljenje najkasnije u roku od 30 dana od dana održavanja konstituirajuće sjednice. Direktor
  će podnijeti Prijedlog pravilnika, zajedno s mišljenjem Stručnog vijeća, na saglasnost Vijeću ministara BiH."
* čl. 136 st. 1: "Vijeće ministara BiH će, u roku od 60 dana od dana stupanja na snagu ovog Zakona, imenovati
  direktora, zamjenika direktora Agencije i članove Stručnog vijeća Agencije. …"; st. 2: "Stručno vijeće održat će
  konstituirajuću sjednicu najkasnije 30 dana od dana imenovanja."
* čl. 17 st. 4: "Direktora i zamjenika imenuje Vijeće ministara BiH, na prijedlog Stručnog vijeća, …": the Council
  proposes the director, so it meets before the director is appointed (it decides in session, čl. 15 st. 6).
* čl. 142: in force on the eighth day after publication (58/08, 21. 7. 2008); days below count from that day (day 0).

**The duty.** The Expert Council's: give its opinion on the director's proposal "najkasnije u roku od 30 dana od dana
održavanja konstituirajuće sjednice". It governs once the Council has been appointed and held its constituent session
and the director, appointed, has submitted the proposal to it.

**What complying means.** The Council gives an opinion on the proposal on a day no later than 30 days after the
constituent session. An opinion on the proposal can be given only once the director has submitted it ("podnijeti na
mišljenje Stručnom vijeću"): no earlier than the day of submission.

**The situation class.** The proposal reaches the Council more than 30 days after its constituent session. The
witness (the claim's): members appointed on day 10, constituent session on day 11, director appointed on day 45 on the
Council's proposal, proposal drawn up and submitted on day 70. Every time limit of čl. 136 and the director's own of
čl. 137 is met (`witness_lawful`): the appointment periods (60 days) and the director's period (30 days from his
appointment) are not tied to the Council's session, so the lawful timetable can bring the proposal after the Council's
deadline (day 41).

**The defect.** In every situation of the class, no opinion meets both the submission day and the deadline
(`impossibleAt_of_late`), so the duty is impossible (`defect`).

**Control.** Had the period run from the submission of the proposal, the duty would be meetable
(`from_submission_meetable`).
-/

namespace BihLaw.Findings.Bih0583CrossCheck

open BihLaw

/-- The first appointments under čl. 136, days counted from the law's entry into force. -/
structure Situation where
  /-- the day the Council of Ministers appointed the members of the Expert Council -/
  membersAppointed : Nat
  /-- the day of the Expert Council's constituent session -/
  session : Nat
  /-- the day the director was appointed -/
  directorAppointed : Nat
  /-- the day the director submitted the proposal of the staffing rulebook to the Council -/
  submitted : Nat
  deriving Repr, DecidableEq

/-- What the Council does: whether and on which day it gives its opinion. -/
structure Conduct where
  opinion : Bool
  day : Nat
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

/-- The time limits of čl. 136 and čl. 137 (first sentence), and čl. 17 st. 4 (the Council proposes the director). -/
def Lawful (s : Situation) : Prop :=
  s.membersAppointed ≤ 60 ∧ s.directorAppointed ≤ 60 ∧
  s.membersAppointed ≤ s.session ∧ s.session ≤ s.membersAppointed + 30 ∧
  s.session ≤ s.directorAppointed ∧
  s.directorAppointed ≤ s.submitted ∧ s.submitted ≤ s.directorAppointed + 30

/-- An opinion on the proposal, given no earlier than its submission and no later than `deadline s`. -/
def CompliantBy (deadline : Situation → Nat) (s : Situation) (c : Conduct) : Prop :=
  c.opinion = true ∧ s.submitted ≤ c.day ∧ c.day ≤ deadline s

/-- čl. 137, second sentence, with its period ending on `deadline s`. Conditions: the Expert Council appointed and
constituted (the session after the appointment, čl. 136 st. 2), the director appointed and the proposal submitted to
the Council. No exceptions. -/
def dutyBy (deadline : Situation → Nat) : Norm Situation Conduct :=
  { source := zakon "čl. 137"
    scope := fun s => s.membersAppointed ≤ s.session ∧ s.directorAppointed ≤ s.submitted
    deontic := .duty (CompliantBy deadline) }

/-- čl. 137 as written: "najkasnije u roku od 30 dana od dana održavanja konstituirajuće sjednice". -/
def duty : Norm Situation Conduct := dutyBy fun s => s.session + 30

/-- The claim's witness. -/
def witness : Situation :=
  { membersAppointed := 10, session := 11, directorAppointed := 45, submitted := 70 }

theorem witness_lawful : Lawful witness := by
  unfold Lawful witness
  decide

/-- Every situation in the duty's scope in which the proposal arrives more than 30 days after the constituent session
is a case of the defect. -/
theorem impossibleAt_of_late (s : Situation) (hm : s.membersAppointed ≤ s.session)
    (hd : s.directorAppointed ≤ s.submitted) (hlate : s.session + 30 < s.submitted) :
    ImpossibleDutyAt duty s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hm, hd⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  dsimp only at h2
  omega

/-- čl. 137 is an impossible duty of the Expert Council: in the lawful witness the proposal arrives on day 70, the
Council's period ended on day 41. -/
theorem defect : ImpossibleDuty duty :=
  ⟨witness, impossibleAt_of_late witness (by decide) (by decide) (by decide)⟩

/-- Control: a period of 30 days from the submission of the proposal can always be met. -/
theorem from_submission_meetable : ¬ ImpossibleDuty (dutyBy fun s => s.submitted + 30) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy fun s => s.submitted + 30) rfl
    fun s _ => ⟨⟨true, s.submitted⟩, rfl, Nat.le_refl _, Nat.le_add_right _ _⟩

end BihLaw.Findings.Bih0583CrossCheck
