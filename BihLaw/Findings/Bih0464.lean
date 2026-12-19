import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0464: temporary suspension of private practice: permitted for illness or another justified reason, with notice to the Ministry only if absent more than 30 working days (ŽP Zakon o zdravstvenoj zaštiti čl. 95 st. 1) vs an offence to suspend work 'bez rješenja nadležnog tijela' (čl. 123 tač. 7, citing čl. 95 st. 1)

Županija Posavska: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26; 6/03 with the
three amending laws applied in `corpus/`, not an official consolidation). Formalized in MH-614.

Dates and wording. Čl. 95 and čl. 123 are the text of 6/03 (in force on the eighth day after the issue of
3 December 2003, čl. 136); none of the amending laws 1/13, 13/19, 7/26 touches them (no edit in
`scripts/corpus/amendments/canton-posavski-zakon-o-zdravstvenoj-zastiti.json`; checked against the 6/03 text). Both have
governed together since December 2003; the witness is of 2026.

The texts.
* Čl. 95 st. 1: 'Zdravstveni djelatnici koji obavljaju privatnu praksu mogu privremeno obustaviti rad zbog bolesti,
  vojne obveze ili drugog opravdanog razloga. O toj činjenici dužni su izvijestiti Županijsko ministarstvo, ako su
  odsutni više od 30 radnih dana u tijeku godine.'
* Čl. 95 st. 2: 'Županijsko ministarstvo će utvrditi postoje li razlozi za privremenu obustavu rada i o tome donijeti
  rješenje.'
* Čl. 123 st. 1: 'Novčanom kaznom u iznosu od 500 do 2.000 KM kaznit će se za prekršaj privatni zdravstveni djelatnik
  ako: … 7. privremeno obustavi rad bez rješenja nadležnog tijela (članak 95. stavak 1.);'. A penal provision states
  the prohibition it sanctions: a private health worker must not suspend work without a rješenje of the competent body.

The reading of čl. 95 st. 2 decides the claim (`Reading`).
* `Reading.notice` (taken): st. 1 permits the suspension on its grounds with no prior decision; st. 2 is a duty of the
  Ministry to check the grounds and decide, once it learns of the suspension. The text supports it: st. 1 names no
  rješenje; its own notice duty arises only for absences over 30 working days in a year, so for shorter absences the
  Ministry need not even learn of the suspension and cannot decide under st. 2; and the grounds (illness, military
  service) are ones that begin without notice. On this reading the permission and the prohibition collide.
* `Reading.priorDecision`: st. 2 makes every suspension subject to a rješenje, so st. 1 permits suspension only once the
  Ministry has found the grounds by rješenje. For it speaks čl. 123 tač. 7 itself, which cites st. 1 as the rule broken
  by suspending without a rješenje. On this reading nothing collides anywhere (`no_collision_priorDecision`), but a
  practitioner who falls ill suddenly and has no rješenje must not suspend at all; that is not this claim.
* Both readings are stated in `explanation`; the theorem `conflict` is proved on `Reading.notice`.

Why no reconciling rule decides. The two norms are of one act, so *lex posterior* does not order them. Their conditions
cross: the permission needs a ground (illness, military service) and no rješenje is in it, the prohibition needs no
ground and only the absence of a rješenje; a practitioner with no ground and no rješenje is under the prohibition only, a
sick one with a rješenje under the permission only. So neither is *lex specialis* to the other
(`unsettled_within_act_of_incomparable`). Neither text has an exception clause or defers to the other ('osim',
'izuzetno', 'ako … nije drugačije'); `yields` and `overrides` stay unset.

Modelling choices.
* Situation: whether the person is a private health worker in private practice; the ground (illness, military service,
  or none); whether a rješenje of the competent body under st. 2 exists when the work is suspended; the working days of
  absence in the year; whether the Ministry was notified. Conduct: whether the practitioner suspends work.
* 'drugog opravdanog razloga' is left out of the situation type (it would be an open term, decided by the Ministry under
  st. 2): it only widens the permission, and the claim rests on illness. The prohibition does not depend on the ground,
  so the restriction applies to both norms alike.
* The notice duty of st. 1 sentence 2 is a separate duty, met in the witness (absence of ten working days needs none); it
  is not a condition of the permission.
* 'nadležno tijelo' in čl. 123 tač. 7 is the Županijsko ministarstvo of čl. 95 st. 2.
-/

namespace BihLaw.Findings.Bih0464

open BihLaw

/-- The ground for suspending work named in čl. 95 st. 1 ('drugi opravdani razlog' not modelled). -/
inductive Ground where
  | illness
  | militaryService
  | none
  deriving DecidableEq, Repr

/-- A private health worker's suspension of work. -/
structure Case where
  /-- A health worker who carries on private practice ('Zdravstveni djelatnici koji obavljaju privatnu praksu'). -/
  privatePractice : Bool
  ground : Ground
  /-- A rješenje of the Županijsko ministarstvo under čl. 95 st. 2 exists when the work is suspended. -/
  rjesenje : Bool
  /-- Working days of absence in the year. -/
  absentWorkingDays : Nat
  /-- The Županijsko ministarstvo was notified. -/
  notified : Bool
  deriving Repr

/-- Whether the practitioner suspends work. -/
structure Conduct where
  suspends : Bool
  deriving DecidableEq, Repr

/-- Two readings of čl. 95 st. 2. -/
inductive Reading where
  /-- The rješenje follows the suspension; st. 1 permits it on its grounds alone. -/
  | notice
  /-- Every suspension needs a prior rješenje; st. 1 permits it only once decided. -/
  | priorDecision
  deriving DecidableEq, Repr

/-- Whether the permission's conditions beyond the ground hold, on a reading. -/
def Reading.decided : Reading → Case → Prop
  | .notice, _ => True
  | .priorDecision, c => c.rjesenje = true

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

/-- Čl. 95 st. 1: "Zdravstveni djelatnici koji obavljaju privatnu praksu mogu privremeno obustaviti rad zbog bolesti,
vojne obveze ili drugog opravdanog razloga." (read with st. 2: "Županijsko ministarstvo će utvrditi postoje li razlozi
za privremenu obustavu rada i o tome donijeti rješenje.")

Conditions encoded: a health worker in private practice; illness or military service; on `Reading.priorDecision` also a
rješenje under st. 2. Allowed: suspending work. -/
def suspension (r : Reading) : Norm Case Conduct :=
  { source := src "čl. 95 st. 1"
    scope := fun c => c.privatePractice = true ∧ (c.ground = .illness ∨ c.ground = .militaryService) ∧ r.decided c
    deontic := .permission fun _ x => x.suspends = true }

/-- Čl. 123 st. 1 tač. 7: "Novčanom kaznom u iznosu od 500 do 2.000 KM kaznit će se za prekršaj privatni zdravstveni
djelatnik ako: … 7. privremeno obustavi rad bez rješenja nadležnog tijela (članak 95. stavak 1.);"

Conditions encoded: a private health worker; no rješenje of the competent body. Compliant: he does not suspend work. -/
def penalty : Norm Case Conduct :=
  { source := src "čl. 123 tač. 7"
    scope := fun c => c.privatePractice = true ∧ c.rjesenje = false
    deontic := .duty fun _ x => x.suspends = false }

/-- Witness: a private general practitioner falls ill and closes the surgery for ten working days, the only absence of
the year; no rješenje is issued and nobody is notified (not required for 30 working days or fewer). -/
def witness : Case :=
  { privatePractice := true, ground := .illness, rjesenje := false, absentWorkingDays := 10, notified := false }

theorem collide : Collide (suspension .notice) penalty witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, trivial⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨⟨true⟩, rfl, Bool.noConfusion⟩⟩

/-- Under the prohibition only: a private practitioner with no ground and no rješenje. -/
def noGround : Case := { witness with ground := .none }

/-- Under the permission only: a sick practitioner whose suspension the Ministry has found justified by rješenje. -/
def decidedIllness : Case := { witness with rjesenje := true }

theorem incomparable :
    ¬ MoreSpecific (suspension .notice) penalty ∧ ¬ MoreSpecific penalty (suspension .notice) :=
  ⟨fun ⟨h, _⟩ => by
      have ⟨_, hr⟩ : decidedIllness.privatePractice = true ∧ decidedIllness.rjesenje = false :=
        h decidedIllness ⟨rfl, Or.inl rfl, trivial⟩
      exact Bool.noConfusion hr,
    fun ⟨h, _⟩ => by
      have ⟨_, hg, _⟩ := h noGround ⟨rfl, rfl⟩
      rcases hg with hg | hg <;> exact Ground.noConfusion hg⟩

/-- The witness in words: in 2026 a doctor of private general practice in Orašje falls ill and closes his surgery for
ten working days, his only absence that year. Čl. 95 st. 1 lets a private health worker suspend work for illness, and
asks for a notice to the Ministry only for absences over 30 working days; so he notifies nobody and the Ministry issues
no rješenje under st. 2. Čl. 123 tač. 7 makes it an offence (500 to 2,000 KM) to suspend work without a rješenje of the
competent body, citing čl. 95 st. 1. The one suspension is allowed by the one norm and forbidden by the other. One act,
conditions that cross, no exception or deferring clause: no reconciling rule decides. Proved on the reading that the
rješenje of st. 2 follows the suspension (`Reading.notice`). -/
theorem conflict : GenuineConflict (suspension .notice) penalty :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On the reading that every suspension needs a prior rješenje, the permission governs only where a rješenje exists
and the prohibition only where none does: nothing collides anywhere. -/
theorem no_collision_priorDecision (c : Case) : ¬ Collide (suspension .priorDecision) penalty c := by
  intro ⟨⟨⟨_, _, hd⟩, _⟩, ⟨⟨_, hn⟩, _⟩, _⟩
  have hd' : c.rjesenje = true := hd
  rw [hn] at hd'
  exact Bool.noConfusion hd'

/-- The collision does not depend on the length of the absence or the notice: a practitioner ill for 40 working days
who notified the Ministry and suspends before it decides collides too. -/
theorem collide_long_notified :
    Collide (suspension .notice) penalty { witness with absentWorkingDays := 40, notified := true } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, trivial⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨⟨true⟩, rfl, Bool.noConfusion⟩⟩

/-- Control: with a rješenje of the Ministry the prohibition does not govern. -/
theorem no_collision_decided (r : Reading) : ¬ Collide (suspension r) penalty decidedIllness := by
  intro ⟨_, ⟨⟨_, hn⟩, _⟩, _⟩
  exact Bool.noConfusion hn

/-- Control: a practitioner with no ground of st. 1 is under the prohibition alone. -/
theorem no_collision_noGround (r : Reading) : ¬ Collide (suspension r) penalty noGround := by
  intro ⟨⟨⟨_, hg, _⟩, _⟩, _⟩
  rcases hg with hg | hg <;> exact Ground.noConfusion hg

end BihLaw.Findings.Bih0464
