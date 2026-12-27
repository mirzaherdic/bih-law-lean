import BihLaw.Defeasible

/-!
# BIH-3730: Brčko employer that engages an authorised organisation for safety at work: it must still name a worker in writing (Zakon o sigurnosti i zaštiti zdravlja radnika na radu čl. 13 st. 1 tač. a) vs a worker or an organisation, as it chooses (čl. 37 st. 2)

Formalized in MH-2471. Službeni glasnik Brčko distrikta BiH 20/13, 7/21 (no official consolidation).

* Čl. 13 st. 1: 'Poslodavac je dužan da: a) aktom u pismenoj formi, imenuje radnika za obavljanje poslova za sigurnost i zaštitu zdravlja, …'
* Čl. 37 st. 2: 'Za obavljanje poslova sigurnosti i zaštite zdravlja poslodavac je dužan odrediti radnika za sigurnost i zaštitu zdravlja ili angažovati ovlaštenu organizaciju.'
* Čl. 37 st. 3: an employer in listed activities, with up to twenty workers and itself trained, 'može sam obavljati poslove sigurnosti i zaštite zdravlja'.
* Čl. 67 st. 1 tač. d (1.000 to 7.000 KM): 'aktom u pisanoj formi ne imenuje radnika … (član 13 stav 1 tačka a))'. Čl. 68 st. 1 tač. g (500 to 5.000 KM): 'ne odredi radnika …
  ili angažuje ovlaštenu organizaciju (član 37 stav 2)'.
* Čl. 2 st. 1 tač. c: an employer is 'svako pravno i fizičko lice koje zapošljava jednog ili više radnika'.

Readings.
* **The 'ili' gives a choice (formalized).** Unlike the RS law ('može'), čl. 37 st. 2 is a duty that can be met in two ways. Which way is the employer's to choose: the act names nobody else who
  chooses, and čl. 68 fines only the employer that did neither. The choice is written as a permission. If čl. 37 st. 2 is only a duty beside čl. 13, an employer that names a worker keeps both
  and nothing collides (`no_collision_if_two_duties`).
* **Form only.** Čl. 13 says how a worker is named when the employer uses its own (`no_collision_if_form_only`). No words of čl. 13 or 67 say so. Čl. 13 st. 2 makes an exception to st. 1 tač. f
  and none to tač. a.

The employer of čl. 37 st. 3 needs neither; it is taken out of both rules alike. Priority: one act, the same conditions, no clause.
-/

namespace BihLaw.Findings.Bih3730

/-- A person in the District with so many workers. -/
structure Employer where
  workers : Nat
  /-- The employer does the safety work itself under čl. 37 st. 3. -/
  doesItself : Bool
  deriving Repr, DecidableEq

/-- Whether an own worker does the safety work, and how that worker was named. -/
inductive OwnWorker where
  | none
  | withoutAct
  | inWriting
  deriving Repr, DecidableEq

/-- How the employer organises the safety work. -/
structure Arrangement where
  own : OwnWorker
  /-- An authorised organisation is engaged. -/
  organisation : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o sigurnosti i zaštiti zdravlja radnika na radu",
    gazette := "Službeni glasnik Brčko distrikta BiH 20/13, 7/21", article }

/-- Čl. 37 st. 3 (quoted above): the small trained employer does the work itself. -/
def ownWork : Exception Employer :=
  { source := src "čl. 37 st. 3", holds := fun e => e.doesItself = true ∧ e.workers ≤ 20 }

/-- Čl. 13 st. 1 tač. a with čl. 2 st. 1 tač. c (quoted above). Condition: an employer. Compliant: a worker is named in writing. -/
def nameWorker : Norm Employer Arrangement :=
  { source := src "čl. 13 st. 1 tač. a"
    scope := fun e => 1 ≤ e.workers
    exceptions := [ownWork]
    deontic := .duty fun _ c => c.own = .inWriting }

/-- What čl. 37 st. 2 accepts: a worker, properly named, or, instead, an authorised organisation. -/
def Suffices (c : Arrangement) : Prop := c.own = .inWriting ∨ (c.own = .none ∧ c.organisation = true)

/-- Čl. 37 st. 2 with čl. 2 st. 1 tač. c (quoted above). Condition: an employer. Allowed: either way. -/
def workerOrOrganisation : Norm Employer Arrangement :=
  { source := src "čl. 37 st. 2"
    scope := fun e => 1 ≤ e.workers
    exceptions := [ownWork]
    deontic := .permission fun _ c => Suffices c }

/-- A firm with sixty workers. -/
def witness : Employer := { workers := 60, doesItself := false }

theorem not_own_work : ∀ e ∈ [ownWork], ¬ e.holds witness := by
  intro e he h
  cases he with
  | head => exact Bool.noConfusion h.1
  | tail _ he => cases he

theorem collide : Collide workerOrOrganisation nameWorker witness :=
  ⟨⟨(by decide : 1 ≤ 60), not_own_work⟩, ⟨(by decide : 1 ≤ 60), not_own_work⟩,
   { own := .none, organisation := true }, .inr ⟨rfl, rfl⟩, fun h => OwnWorker.noConfusion h⟩

/-- The witness in words: a firm with sixty workers engages an authorised organisation and names no worker. It has done what čl. 37 st. 2 asks; under čl. 13 st. 1 tač. a it has failed
a duty, which čl. 67 fines. One act, the same conditions, no clause: the conflict is genuine. -/
theorem conflict : GenuineConflict workerOrOrganisation nameWorker :=
  ⟨witness, collide, unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The reading not taken: čl. 37 st. 2 is a duty and gives no leave to pass over čl. 13. -/
def workerOrOrganisationDuty : Norm Employer Arrangement :=
  { workerOrOrganisation with deontic := .duty fun _ c => Suffices c }

theorem no_collision_if_two_duties (e : Employer) : ¬ Collide workerOrOrganisationDuty nameWorker e :=
  fun ⟨_, _, h⟩ => h { own := .inWriting, organisation := false } ⟨.inl rfl, rfl⟩

/-- The other reading not taken: čl. 13 only gives the form in which an own worker is named. -/
def formOnly : Norm Employer Arrangement :=
  { nameWorker with deontic := .duty fun _ c => c.own ≠ .withoutAct }

theorem no_collision_if_form_only (e : Employer) : ¬ Collide workerOrOrganisation formOnly e := by
  intro ⟨_, _, c, h, hn⟩
  apply hn
  intro h'
  rcases h with h | ⟨h, _⟩ <;> rw [h'] at h <;> exact OwnWorker.noConfusion h

end BihLaw.Findings.Bih3730
