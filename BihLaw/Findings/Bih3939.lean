import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-3939 (rejected): prisoner who returns up to 24 hours late from a benefit outside the prison: no collision, or the 24-hour rule is the special one (RS law on the execution of sanctions čl. 184 st. 3, čl. 142 st. 8)

Decided in MH-2634. Text: 63/18 with 55/23 and 29/26 applied in this project; no official consolidated text exists.

* Čl. 184 st. 3: 'Bjekstvom se smatra i svako samovoljno udaljenje iz Ustanove …, nedolazak na vrijeme sa odobrenog korišćenja pogodnosti van Ustanove, …'
* Čl. 142 st. 8: 'Svako neopravdano kašnjenje sa odobrene pogodnosti duže od 24 sata, kao i svako samovoljno udaljavanje iz Ustanove, smatra se bjekstvom.'
* Čl. 157 st. 1 lists 'bjekstvo' (tač. 3) and 'neopravdano kašnjenje sa pogodnosti van kruga Ustanove' (tač. 12) as separate serious offences.

Why the finding fails, on either reading of čl. 142 st. 8.
* As written it says when a delay **is** an escape and nothing of a shorter one. Čl. 184 st. 3 then only adds cases ('i'): `no_collision_as_written`.
* Read a contrario (a shorter unjustified delay is no escape; otherwise the 24 hours and čl. 157 st. 1 tač. 12 would have no effect) it does collide with čl. 184 st. 3 (`collide`). But that rule
  governs only unjustified delays of at most 24 hours, while čl. 184 st. 3 governs every late return, longer or excused ones too. Every case of the first is a case of the second and not the other way, so within
  the act the 24-hour rule is the special one and prevails: `settled`. Čl. 184 st. 3 keeps the longer delays.

The reading not taken: čl. 142 st. 8 compared as one rule for all unjustified delays, **and** the word 'neopravdano' read into čl. 184 st. 3, which lacks it. Then both have the same conditions and the
collision would be genuine (`conflict_if_whole_and_fault_read_in`). With čl. 184 st. 3 as written, the whole rule is still the narrower (`settled_whole`).
-/

namespace BihLaw.Findings.Bih3939

open BihLaw

/-- A prisoner's return from an approved benefit outside the prison. -/
structure Return where
  /-- The delay after the time set, in minutes. -/
  delay : Nat
  /-- The delay has no good reason ('neopravdano'). -/
  unjustified : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

/-- 24 hours, in minutes. -/
def day : Nat := 1440

/-- Čl. 184 st. 3, the limb on benefits: 'Bjekstvom se smatra i … nedolazak na vrijeme sa odobrenog korišćenja pogodnosti van Ustanove'. No word on the reason or the length of the delay.
Conduct: whether the prison treats the late return as an escape. -/
def lateIsEscape : Norm Return Bool :=
  { source := src "čl. 184 st. 3"
    scope := fun r => 0 < r.delay
    deontic := .duty fun _ escape => escape = true }

/-- Čl. 142 st. 8 as written: 'Svako neopravdano kašnjenje … duže od 24 sata … smatra se bjekstvom.' -/
def longDelayIsEscape : Norm Return Bool :=
  { source := src "čl. 142 st. 8"
    scope := fun r => r.unjustified = true ∧ day < r.delay
    deontic := .duty fun _ escape => escape = true }

/-- Čl. 142 st. 8 a contrario, with čl. 157 st. 1 tač. 12: an unjustified delay of at most 24 hours is no escape. -/
def shortDelayIsNot : Norm Return Bool :=
  { source := src "čl. 142 st. 8 (a contrario)"
    scope := fun r => r.unjustified = true ∧ 0 < r.delay ∧ r.delay ≤ day
    deontic := .duty fun _ escape => escape = false }

/-- As written the two articles say the same where both apply. -/
theorem no_collision_as_written (r : Return) : ¬ Collide longDelayIsEscape lateIsEscape r :=
  fun h => h.2.2 true ⟨rfl, rfl⟩

/-- Back three hours late without a good reason. -/
def witness : Return := { delay := 180, unjustified := true }

/-- A contrario they do collide in the case of the finding. -/
theorem collide : Collide shortDelayIsNot lateIsEscape witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
    Norm.applies_of_no_exceptions rfl (show 0 < 180 by decide),
    fun _ ⟨(h₁ : _ = false), (h₂ : _ = true)⟩ => absurd (h₁.symm.trans h₂) (by decide)⟩

/-- A delay of 30 hours is governed by čl. 184 st. 3 and not by the a contrario rule. -/
theorem more_specific : MoreSpecific shortDelayIsNot lateIsEscape :=
  ⟨fun _ h => h.2.1, { delay := 1800, unjustified := true }, (by decide : 0 < 1800),
    fun h => absurd h.2.2 (by decide)⟩

/-- The rule on delays up to 24 hours is the special one of the act. -/
theorem settled : Settled shortDelayIsNot lateIsEscape :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict shortDelayIsNot lateIsEscape :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

theorem not_genuine_as_written : ¬ GenuineConflict longDelayIsEscape lateIsEscape :=
  fun ⟨r, h, _⟩ => no_collision_as_written r h

/-- Čl. 142 st. 8 as one rule for all unjustified delays: an escape if and only if longer than 24 hours. -/
def wholeRule : Norm Return Bool :=
  { source := src "čl. 142 st. 8"
    scope := fun r => r.unjustified = true ∧ 0 < r.delay
    deontic := .duty fun r escape => escape = decide (day < r.delay) }

/-- So compared it is still narrower than čl. 184 st. 3, which does not ask for a missing reason. -/
theorem settled_whole : Settled wholeRule lateIsEscape :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, { delay := 180, unjustified := false }, (by decide : 0 < 180),
      fun h => absurd h.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: the reading not taken, with 'neopravdano' also read into čl. 184 st. 3. -/
theorem conflict_if_whole_and_fault_read_in :
    GenuineConflict wholeRule { lateIsEscape with scope := fun r => r.unjustified = true ∧ 0 < r.delay } :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
      fun _ ⟨(h₁ : _ = decide (day < 180)), (h₂ : _ = true)⟩ => absurd (h₁.symm.trans h₂) (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3939
