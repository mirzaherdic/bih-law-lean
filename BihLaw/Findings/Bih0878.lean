import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0878: temporary suspension of private practice: permitted for illness or another justified reason, with notice to the ministry only if absent more than 30 working days (HBŽ Zakon o zdravstvenoj zaštiti čl. 100 st. 1) vs an offence to suspend work 'bez rješenja ministarstva zdravstva (članak 100. stavak 2.)' (čl. 129 alineja 7)

Kanton 10: Zakon o zdravstvenoj zaštiti (Narodne novine Hercegbosanske županije 11/05, 10/22; 11/05 with 10/22 applied in
`corpus/`, not an official consolidation; 10/22 changes only čl. 43–46, so both provisions are the 11/05 text and have
governed together since December 2005). Formalized in MH-830.

The texts.
* Čl. 100 st. 1: 'Zdravstveni djelatnici, koji obavljaju privatnu praksu, mogu privremeno obustaviti rad zbog bolesti,
  vojne obaveze ili drugog opravdanog razloga. O toj činjenici dužni su izvijestiti ministarstvo zdravstva, ako su
  odsutni više od 30 radnih dana u tijeku godine.'
* Čl. 100 st. 2: 'Ministarstvo zdravstva će utvrditi postoje li uvjeti za privremenu obustavu rada i o tome donijeti
  rješenje.'
* Čl. 129: 'Novčanom kaznom u iznosu od 500 do 2.000 KM kaznit će se za prekršaj privatni zdravstveni djelatnik ako: …
  privremeno obustavi rad bez rješenja ministarstva zdravstva (članak 100. stavak 2.);'. A penal provision states the
  prohibition it sanctions.

Readings of čl. 100 (`Reading`).
* `notice` (taken): st. 1 permits the suspension on its grounds, with the notice where it is due; the ministry checks
  under st. 2 once it learns of it. St. 1 names no rješenje and no request for one, only a notice of a 'činjenica', due
  only above 30 working days; illness begins without notice.
* `priorDecision`: every suspension needs the rješenje first. Nothing collides (`no_collision_priorDecision`), but a
  practitioner who falls ill suddenly may then not stop work at all.

Readings of alineja 7 (`Offence`).
* `literal`: every suspension without a rješenje.
* `bracket`: '(članak 100. stavak 2.)' confines it to suspensions st. 2 calls a rješenje for, those the ministry must be
  told of (over 30 working days). The conflict is proved on both (`conflict`, `conflict_bracket`).
* `culpable`: only a suspension over 30 working days without the notice, or after the ministry refused. This is how the
  federal twin was read when BIH-0166 was rejected (FBiH čl. 173, 229). Nothing collides on it
  (`no_collision_culpable`). It is not taken here: FBiH čl. 173 makes the practitioner file a request, so that the offence
  can be read as failing to do so, and the federal offence cites the whole article; here the offence cites st. 2 alone,
  which puts no duty on the practitioner, and its words punish the missing rješenje, not the missing notice of st. 1.

Why no reconciling rule decides. One act, so *lex posterior* does not order the norms. Whether the ministry has decided is
not in the practitioner's hands, so it is part of the situation; the conditions then cross (a sick practitioner with a
favourable rješenje is under the permission only, one with no ground and no rješenje under the prohibition only), so
neither is *lex specialis* (`unsettled_within_act_of_incomparable`). Neither has an exception or deferring clause.

Modelling choices.
* 'drugog opravdanog razloga' is left out of the situation type for both norms alike (an open term the ministry decides);
  it only widens the permission, and the claim rests on illness.
* The permission is read in full: the notice where it is due, and no refusal by the ministry, are conditions of it.
-/

namespace BihLaw.Findings.Bih0878

open BihLaw

/-- The ground for suspending work named in čl. 100 st. 1 ('drugi opravdani razlog' not modelled). -/
inductive Ground where
  | illness
  | militaryService
  | none
  deriving DecidableEq, Repr

/-- The state of the ministry's rješenje under čl. 100 st. 2 while the work is suspended. -/
inductive Decision where
  /-- No rješenje yet. -/
  | pending
  /-- A rješenje finding that the conditions exist. -/
  | approved
  /-- A rješenje finding that they do not. -/
  | refused
  deriving DecidableEq, Repr

/-- A suspension of work a practitioner considers. -/
structure Case where
  /-- 'Zdravstveni djelatnici, koji obavljaju privatnu praksu'. -/
  privatePractice : Bool
  ground : Ground
  /-- Working days of absence in the year. -/
  absentWorkingDays : Nat
  /-- The ministry was notified. -/
  notified : Bool
  decision : Decision
  deriving Repr

/-- Whether the practitioner suspends work. -/
structure Conduct where
  suspends : Bool
  deriving DecidableEq, Repr

/-- Two readings of čl. 100 st. 1–2. -/
inductive Reading where
  /-- The rješenje follows the suspension. -/
  | notice
  /-- Every suspension needs a rješenje first. -/
  | priorDecision
  deriving DecidableEq, Repr

/-- What the permission asks of the ministry's decision, on a reading. -/
def Reading.permits : Reading → Decision → Prop
  | .notice, d => d ≠ .refused
  | .priorDecision, d => d = .approved

/-- Three readings of čl. 129 alineja 7. -/
inductive Offence where
  | literal
  | bracket
  | culpable
  deriving DecidableEq, Repr

/-- The suspensions 'bez rješenja' the offence reaches, on a reading. -/
def Offence.reaches : Offence → Case → Prop
  | .literal, c => c.decision ≠ .approved
  | .bracket, c => 30 < c.absentWorkingDays ∧ c.decision ≠ .approved
  | .culpable, c => 30 < c.absentWorkingDays ∧ (c.notified = false ∨ c.decision = .refused)

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Hercegbosanske županije 11/05, 10/22", article }

/-- Čl. 100 st. 1 (quoted above), read with st. 2.

Conditions encoded: a health worker in private practice; illness or military service; the notice where the absence is over
30 working days; the ministry has not refused (on `priorDecision`: has approved). Allowed: suspending work. -/
def suspension (r : Reading) : Norm Case Conduct :=
  { source := src "čl. 100 st. 1"
    scope := fun c => c.privatePractice = true ∧ (c.ground = .illness ∨ c.ground = .militaryService) ∧
      (30 < c.absentWorkingDays → c.notified = true) ∧ r.permits c.decision
    deontic := .permission fun _ x => x.suspends = true }

/-- Čl. 129 alineja 7: "… kaznit će se za prekršaj privatni zdravstveni djelatnik ako: … privremeno obustavi rad bez
rješenja ministarstva zdravstva (članak 100. stavak 2.);"

Conditions encoded: a private health worker; a suspension without the rješenje, as reading `o` takes it. Compliant: he
does not suspend work. -/
def penalty (o : Offence) : Norm Case Conduct :=
  { source := src "čl. 129 alineja 7"
    scope := fun c => c.privatePractice = true ∧ o.reaches c
    deontic := .duty fun _ x => x.suspends = false }

/-- Witness: a private general practitioner in Livno is ill for 40 working days and has notified the ministry, which has
not yet decided. -/
def witness : Case :=
  { privatePractice := true, ground := .illness, absentWorkingDays := 40, notified := true, decision := .pending }

theorem suspension_applies : (suspension .notice).applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, fun _ => rfl, Decision.noConfusion⟩

theorem collide : Collide (suspension .notice) (penalty .literal) witness :=
  ⟨suspension_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, Decision.noConfusion⟩,
    ⟨⟨true⟩, rfl, Bool.noConfusion⟩⟩

theorem collide_bracket : Collide (suspension .notice) (penalty .bracket) witness :=
  ⟨suspension_applies,
    Norm.applies_of_no_exceptions rfl ⟨rfl, (by decide : 30 < 40), Decision.noConfusion⟩,
    ⟨⟨true⟩, rfl, Bool.noConfusion⟩⟩

/-- Under the permission only: the same practitioner once the ministry has approved. -/
def approvedIllness : Case := { witness with decision := .approved }

/-- Under the prohibition only: a practitioner with no ground and no rješenje. -/
def noGround : Case := { witness with ground := .none }

theorem not_specialis_permission {o : Offence} (h : ¬ o.reaches approvedIllness) :
    ¬ MoreSpecific (suspension .notice) (penalty o) :=
  not_moreSpecific_of (t := approvedIllness)
    ⟨rfl, Or.inl rfl, fun _ => rfl, Decision.noConfusion⟩ (fun ⟨_, hr⟩ => h hr)

theorem not_specialis_penalty {o : Offence} (h : o.reaches noGround) :
    ¬ MoreSpecific (penalty o) (suspension .notice) :=
  not_moreSpecific_of (t := noGround) ⟨rfl, h⟩
    (fun ⟨_, hg, _⟩ => by rcases hg with hg | hg <;> exact Ground.noConfusion hg)

/-- The witness in words: in 2026 a private general practitioner in Livno falls ill and is absent for 40 working days. He
notifies the ministry, as čl. 100 st. 1 asks for absences over 30 working days, and the ministry has not yet issued the
rješenje of st. 2. St. 1 lets him suspend work for illness; čl. 129 alineja 7 fines him (500 to 2.000 KM) for suspending
it without the ministry's rješenje. One act, conditions that cross, no exception or deferring clause: no reconciling rule
decides. Proved on the reading that the rješenje follows the suspension (`Reading.notice`). -/
theorem conflict : GenuineConflict (suspension .notice) (penalty .literal) :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_specialis_permission fun h => h rfl) (not_specialis_penalty Decision.noConfusion)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same where the bracket confines the offence to absences over 30 working days. -/
theorem conflict_bracket : GenuineConflict (suspension .notice) (penalty .bracket) :=
  ⟨witness, collide_bracket,
    unsettled_within_act_of_incomparable rfl
      (not_specialis_permission fun h => h.2 rfl)
      (not_specialis_penalty ⟨(by decide : 30 < 40), Decision.noConfusion⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the literal reading a short absence, of which the ministry need not learn, collides too. -/
theorem collide_short :
    Collide (suspension .notice) (penalty .literal) { witness with absentWorkingDays := 10, notified := false } :=
  ⟨Norm.applies_of_no_exceptions rfl
      ⟨rfl, Or.inl rfl, fun h => absurd h (by decide : ¬ 30 < 10), Decision.noConfusion⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Decision.noConfusion⟩, ⟨⟨true⟩, rfl, Bool.noConfusion⟩⟩

/-- If every suspension needs a prior rješenje, nothing collides, whatever the reading of the offence. -/
theorem no_collision_priorDecision (o : Offence) (c : Case) :
    ¬ Collide (suspension .priorDecision) (penalty o) c := by
  intro ⟨⟨⟨_, _, hn, hd⟩, _⟩, ⟨⟨_, hr⟩, _⟩, _⟩
  have hd' : c.decision = .approved := hd
  cases o with
  | literal => exact hr hd'
  | bracket => exact hr.2 hd'
  | culpable =>
    rcases hr.2 with h | h
    · rw [hn hr.1] at h
      exact Bool.noConfusion h
    · rw [hd'] at h
      exact Decision.noConfusion h

/-- If the offence reaches only a missing notice or a refusal (as BIH-0166 read the federal twin), nothing collides. -/
theorem no_collision_culpable (r : Reading) (c : Case) : ¬ Collide (suspension r) (penalty .culpable) c := by
  intro ⟨⟨⟨_, _, hn, hd⟩, _⟩, ⟨⟨_, hr⟩, _⟩, _⟩
  rcases hr.2 with h | h
  · rw [hn hr.1] at h
    exact Bool.noConfusion h
  · cases r with
    | notice => exact hd h
    | priorDecision =>
      have hd' : c.decision = .approved := hd
      rw [hd'] at h
      exact Decision.noConfusion h

/-- Control: once the ministry has approved, the prohibition does not govern. -/
theorem no_collision_approved (r : Reading) : ¬ Collide (suspension r) (penalty .literal) approvedIllness :=
  fun ⟨_, ⟨⟨_, h⟩, _⟩, _⟩ => h rfl

end BihLaw.Findings.Bih0878
