import BihLaw.Defeasible

/-!
# BIH-3729: RS employer that hires a licensed organisation for safety at work: it must still appoint a worker by written act (Zakon o zaštiti na radu čl. 15 st. 1 tač. a) vs it may choose the organisation instead (čl. 37 st. 2)

Formalized in MH-2471. Zakon o zaštiti na radu, Službeni glasnik Republike Srpske 1/08, 13/10 (no official consolidation).

* Čl. 15 st. 1: 'Poslodavac je dužan da: a) pisanim aktom odredi radnika za obavljanje poslova za zaštitu i zdravlje na radu, …'
* Čl. 37 st. 2: 'Za obavljanje poslova zaštite i zdravlja na radu poslodavac može da odredi jednog ili više od svojih radnika (u daljem tekstu: radnik za zaštitu i zdravlje na
  radu) ili da angažuje ovlašćene organizacije koje imaju licencu.' St. 4: 'Poslodavac odlučuje o načinu organizovanja poslova …'. St. 5 makes the employer that hires an
  organisation jointly liable for the work given to it.
* Čl. 64 st. 1 tač. d (2.500 to 15.000 KM): 'aktom ne odredi lice za zaštitu i zdravlje na radu (član 15. stav 1. tačka a)'.
* Čl. 3 st. 1: an employer is 'svako pravno i fizičko lice koje zapošljava jednog ili više radnika'.

Readings.
* **Literal (formalized).** Čl. 15 has no reservation for čl. 37 and is fined on its own.
* **Form only.** Čl. 15 says how the worker is appointed when the employer uses its own. Then nothing collides (`no_collision_if_form_only`). This is how čl. 37 st. 4 and 5 and čl. 39 and
  40 ('Radnik za zaštitu i zdravlje na radu ili ovlašćena organizacija') suggest the law is meant, but no words of čl. 15 or 64 say so.
* 'Lice' in čl. 64 does not reach a person of the organisation: čl. 40 st. 3 sets 'lice za zaštitu i zdravlje na radu' beside 'ovlašćena organizacija'.

Priority: one act; both rules speak to every employer about the same work; no clause.
-/

namespace BihLaw.Findings.Bih3729

/-- A person in Republika Srpska with so many workers. -/
structure Employer where
  workers : Nat
  deriving Repr, DecidableEq

/-- Whether an own worker does the safety work, and how that worker was appointed. -/
inductive OwnWorker where
  | none
  | withoutAct
  | byWrittenAct
  deriving Repr, DecidableEq

/-- How the employer organises the safety work. -/
structure Arrangement where
  own : OwnWorker
  /-- A licensed organisation is hired. -/
  organisation : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti na radu",
    gazette := "Službeni glasnik Republike Srpske 1/08, 13/10", article }

/-- Čl. 15 st. 1 tač. a with čl. 3 st. 1 (quoted above). Condition: an employer. Compliant: an own worker is appointed by written act. -/
def appointWorker : Norm Employer Arrangement :=
  { source := src "čl. 15 st. 1 tač. a"
    scope := fun e => 1 ≤ e.workers
    deontic := .duty fun _ c => c.own = .byWrittenAct }

/-- Čl. 37 st. 2 with čl. 3 st. 1 (quoted above). Condition: an employer. Allowed: an own worker, properly appointed, or, instead, a licensed organisation. -/
def workerOrOrganisation : Norm Employer Arrangement :=
  { source := src "čl. 37 st. 2"
    scope := fun e => 1 ≤ e.workers
    deontic := .permission fun _ c => c.own = .byWrittenAct ∨ (c.own = .none ∧ c.organisation = true) }

/-- A firm with sixty workers. -/
def witness : Employer := { workers := 60 }

theorem collide : Collide workerOrOrganisation appointWorker witness :=
  ⟨Norm.applies_of_no_exceptions rfl (by decide : 1 ≤ 60), Norm.applies_of_no_exceptions rfl (by decide : 1 ≤ 60),
   { own := .none, organisation := true }, .inr ⟨rfl, rfl⟩, fun h => OwnWorker.noConfusion h⟩

/-- The witness in words: a firm with sixty workers contracts all its safety work to a licensed organisation and appoints no worker of its own. Čl. 37 st. 2 lets it choose so; under
čl. 15 st. 1 tač. a it has failed a duty, which čl. 64 fines. One act, the same conditions, no clause: the conflict is genuine. -/
theorem conflict : GenuineConflict workerOrOrganisation appointWorker :=
  ⟨witness, collide, unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The reading not taken: čl. 15 only gives the form in which an own worker is appointed. -/
def formOnly : Norm Employer Arrangement :=
  { appointWorker with deontic := .duty fun _ c => c.own ≠ .withoutAct }

theorem no_collision_if_form_only (e : Employer) : ¬ Collide workerOrOrganisation formOnly e := by
  intro ⟨_, _, c, h, hn⟩
  apply hn
  intro h'
  rcases h with h | ⟨h, _⟩ <;> rw [h'] at h <;> exact OwnWorker.noConfusion h

end BihLaw.Findings.Bih3729
