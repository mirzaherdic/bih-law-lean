import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3729, cross-check (MH-2556)

Second formalization, written without reading `BihLaw.Findings.Bih3729` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and `corpus/rs/zakon-o-zastiti-na-radu/`.

* čl. 15 st. 1 tač. a: "Poslodavac je dužan da: a) pisanim aktom odredi radnika za obavljanje poslova za zaštitu i zdravlje na
  radu". čl. 64 st. 1 tač. d fines the employer that "aktom ne odredi lice za zaštitu i zdravlje na radu (član 15. stav 1.
  tačka a)", apart from tač. s, the fine for not organising the work of čl. 37.
* čl. 37 st. 2: "Za obavljanje poslova zaštite i zdravlja na radu poslodavac može da odredi jednog ili više od svojih radnika
  (u daljem tekstu: radnik za zaštitu i zdravlje na radu) ili da angažuje ovlašćene organizacije koje imaju licencu."
  St. 4: "Poslodavac odlučuje o načinu organizovanja poslova …".
* čl. 3 st. 1: the employer is "svako pravno i fizičko lice koje zapošljava jednog ili više radnika, uključujući i javne službe
  …, državni i drugi organi ako zakonom nije drugačije određeno".

No article limits čl. 15 st. 1 tač. a to employers without an organisation, and none exempts an employer that has one.
-/

namespace BihLaw.Findings.Bih3729CrossCheck

open BihLaw

/-- Who employs (čl. 3 st. 1). -/
inductive Lice where
  | pravno
  | fizicko
  /-- a state or other body; `drugacije`: a law provides otherwise for it -/
  | organ (drugacije : Bool)
  deriving Repr, DecidableEq

structure Situation where
  lice : Lice
  brojRadnika : Nat

/-- How the employer arranges the work of safety and health. -/
structure Organizacija where
  /-- one or more of its workers appointed for it by a written act -/
  radnikPisanimAktom : Bool
  /-- an authorised organisation with a licence engaged for it -/
  licenciranaOrganizacija : Bool

/-- čl. 3 st. 1: the employer, to whom both articles speak. -/
def poslodavac (s : Situation) : Prop := 1 ≤ s.brojRadnika ∧ s.lice ≠ .organ true

def src (article : String) : Source :=
  { jurisdiction := .rs
    rank := .law
    act := "Zakon o zaštiti na radu"
    gazette := "Službeni glasnik Republike Srpske 1/08, 13/10"
    article := article }

/-- čl. 15 st. 1 tač. a. Condition: an employer. A worker is appointed by a written act. -/
def appoint : Norm Situation Organizacija :=
  { source := src "čl. 15 st. 1 tač. a"
    enacted := 20080112
    scope := poslodavac
    deontic := .duty fun _ c => c.radnikPisanimAktom = true }

/-- čl. 37 st. 2. Condition: an employer. Its own worker, or a licensed organisation: either is allowed. -/
def choose : Norm Situation Organizacija :=
  { source := src "čl. 37 st. 2"
    enacted := 20080112
    scope := poslodavac
    deontic := .permission fun _ c => c.radnikPisanimAktom = true ∨ c.licenciranaOrganizacija = true }

/-- A company with 30 workers. -/
def witness : Situation := { lice := .pravno, brojRadnika := 30 }

/-- It engages a licensed organisation and appoints no worker. -/
def organisationOnly : Organizacija := { radnikPisanimAktom := false, licenciranaOrganizacija := true }

theorem clash (s : Situation) : Deontic.Clash appoint.deontic choose.deontic s :=
  ⟨organisationOnly, Or.inr rfl, by simp [organisationOnly]⟩

/-- One act, the same conditions, no clause on priority. -/
theorem unsettled : ¬ Settled appoint choose ∧ ¬ Settled choose appoint :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem witness_employer : poslodavac witness := ⟨by decide, by decide⟩

/-- **The conflict.** The company in `witness` engages a licensed organisation and appoints no worker. čl. 37 st. 2 lets it
choose so; čl. 15 st. 1 tač. a, which binds every employer, forbids it. -/
theorem conflict : GenuineConflict appoint choose :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_employer, Norm.applies_of_no_exceptions rfl witness_employer,
    clash witness⟩, unsettled⟩

/-- čl. 15 st. 1 tač. a read as a rule of form only: a worker, if the employer relies on one, is appointed in writing. -/
def formOnly : Norm Situation Organizacija :=
  { appoint with deontic := .duty fun _ c => c.licenciranaOrganizacija = false → c.radnikPisanimAktom = true }

/-- Control: on that reading, which neither čl. 15 nor the fine of čl. 64 st. 1 tač. d writes, nothing collides. -/
theorem no_collision_if_form_only (s : Situation) : ¬ Collide formOnly choose s := by
  intro ⟨_, _, c, hp, hn⟩
  apply hn
  intro h
  cases hp with
  | inl h' => exact h'
  | inr h' => rw [h] at h'; cases h'

end BihLaw.Findings.Bih3729CrossCheck
