import BihLaw.Defeasible

/-!
# BIH-3731 (rejected): Brčko employer with neither a worker nor an organisation for safety at work: 1.000 to 7.000 KM (Zakon o sigurnosti i zaštiti zdravlja radnika na radu čl. 67 st. 1 tač. d) vs 500 to 5.000 KM (čl. 68 st. 1 tač. g)

Rejected in MH-2471: settled by *lex specialis*.

* Čl. 67 st. 1: 'Novčanom kaznom od 1.000 do 7.000 KM kaznit će se za prekršaj poslodavac ako: … d) aktom u pisanoj formi ne imenuje radnika za obavljanje poslova za sigurnost i zaštitu
  zdravlja (član 13 stav 1 tačka a))'.
* Čl. 68 st. 1: 'Novčanom kaznom od 500 do 5.000 KM kaznit će se za prekršaj poslodavac ako: … g) za obavljanje poslova sigurnosti i zaštite zdravlja ne odredi radnika za sigurnost i
  zaštitu zdravlja ili angažuje ovlaštenu organizaciju (član 37 stav 2)'.

Item g needs two omissions, no worker and no organisation (čl. 37 st. 2, which it cites, is met by either). Every such employer has also named nobody in writing (item d), but item d
also covers one that has an organisation, or a worker without a written act. Item g is strictly narrower and stands in the same act, so its range applies (`settled`). The result is
odd, since the graver omission has the lower fine; that is a matter of policy, not a conflict.

The other readings leave nothing either: two misdemeanours, each with its fine (Zakon o prekršajima Brčko distrikta BiH čl. 14: 'novčana kazna se utvrđuje za svaki pojedini prekršaj';
`no_collision_if_two`), or item d only for an employer that uses its own worker and gives no written act (`no_collision_if_form_only`). The ranges of the responsible person (st. 2 of each article)
follow the same items.
-/

namespace BihLaw.Findings.Bih3731

inductive OwnWorker where
  | none
  | withoutAct
  | inWriting
  deriving Repr, DecidableEq

/-- An employer in the District that may not do the safety work itself (čl. 37 st. 3), before the court. -/
structure Employer where
  own : OwnWorker
  organisation : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o sigurnosti i zaštiti zdravlja radnika na radu",
    gazette := "Službeni glasnik Brčko distrikta BiH 20/13, 7/21", article }

/-- Čl. 67 st. 1 tač. d (quoted above). Condition: no worker named in writing. Allowed: a fine from 1.000 to 7.000 KM. -/
def range67 : Norm Employer Nat :=
  { source := src "čl. 67 st. 1 tač. d"
    scope := fun e => e.own ≠ .inWriting
    deontic := .permission fun _ f => 1000 ≤ f ∧ f ≤ 7000 }

/-- Čl. 68 st. 1 tač. g (quoted above). Conditions: no worker and no organisation. Compliant: a fine from 500 to 5.000 KM. -/
def range68 : Norm Employer Nat :=
  { source := src "čl. 68 st. 1 tač. g"
    scope := fun e => e.own = .none ∧ e.organisation = false
    deontic := .duty fun _ f => 500 ≤ f ∧ f ≤ 5000 }

def witness : Employer := { own := .none, organisation := false }

/-- The items do collide: 6.000 KM is allowed by one and too much for the other. -/
theorem collide : Collide range67 range68 witness :=
  ⟨Norm.applies_of_no_exceptions rfl (fun h => OwnWorker.noConfusion h), Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
   6000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem narrower : MoreSpecific range68 range67 :=
  ⟨fun t h h' => by rw [h.1] at h'; exact OwnWorker.noConfusion h',
   { own := .none, organisation := true }, fun h => OwnWorker.noConfusion h, fun h => Bool.noConfusion h.2⟩

/-- The narrower item g prevails. -/
theorem settled : Settled range68 range67 :=
  settled_specialis_within_act rfl rfl rfl narrower (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict range67 range68 :=
  fun ⟨_, h⟩ => not_genuine_of_settled (.inr settled) h

/-- A fine fixed for one of two misdemeanours. -/
structure Fixing where
  forItemG : Bool
  amount : Nat
  deriving Repr, DecidableEq

def range67IfTwo : Norm Employer Fixing :=
  { source := range67.source, scope := range67.scope
    deontic := .permission fun _ f => f.forItemG = false ∧ 1000 ≤ f.amount ∧ f.amount ≤ 7000 }

def range68IfTwo : Norm Employer Fixing :=
  { source := range68.source, scope := range68.scope
    deontic := .duty fun _ f => f.forItemG = true → 500 ≤ f.amount ∧ f.amount ≤ 5000 }

theorem no_collision_if_two (e : Employer) : ¬ Collide range67IfTwo range68IfTwo e :=
  fun ⟨_, _, _, h, hn⟩ => hn fun h' => Bool.noConfusion (h.1.symm.trans h')

/-- Item d read as punishing only the missing written form. -/
def range67FormOnly : Norm Employer Nat := { range67 with scope := fun e => e.own = .withoutAct }

theorem no_collision_if_form_only (e : Employer) : ¬ Collide range67FormOnly range68 e :=
  fun ⟨h, h', _⟩ => OwnWorker.noConfusion ((h.1 : e.own = .withoutAct).symm.trans h'.1.1)

end BihLaw.Findings.Bih3731
