import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3730, cross-check (MH-2556)

Second formalization, written without reading `BihLaw.Findings.Bih3730` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and
`corpus/brcko/zakon-o-sigurnosti-i-zastiti-zdravlja-radnika-na-radu/`.

* čl. 13 st. 1 tač. a: "Poslodavac je dužan da: a) aktom u pismenoj formi, imenuje radnika za obavljanje poslova za sigurnost i
  zaštitu zdravlja". čl. 67 st. 1 tač. d fines the employer that does not.
* čl. 37 st. 2: "Za obavljanje poslova sigurnosti i zaštite zdravlja poslodavac je dužan odrediti radnika za sigurnost i zaštitu
  zdravlja ili angažovati ovlaštenu organizaciju."
* čl. 37 st. 3: an employer in listed activities, with up to twenty workers and trained for it, 'može sam obavljati' the work.
* čl. 2 st. 1 tač. c: the employer is "svako pravno i fizičko lice koje zapošljava jednog ili više radnika uključujući i javne
  službe". čl. 13 st. 2 makes an exception from tač. f only.

čl. 37 st. 2 is a duty with a choice. As a bare duty it would not collide (naming a worker meets both); what collides is the
choice it gives, so it is written as the permission of either way.
-/

namespace BihLaw.Findings.Bih3730CrossCheck

open BihLaw

structure Situation where
  brojRadnika : Nat
  /-- an activity listed in čl. 37 st. 3 -/
  djelatnostIzStava3 : Bool
  /-- the employer is itself trained for the work of safety (čl. 37 st. 3) -/
  poslodavacObucen : Bool

/-- How the employer arranges the work of safety and health. -/
structure Organizacija where
  /-- a worker named for it by a written act -/
  imenovanRadnik : Bool
  /-- an authorised organisation, with a licence (čl. 2 st. 1 tač. w), engaged for it -/
  ovlastenaOrganizacija : Bool

/-- čl. 2 st. 1 tač. c. -/
def poslodavac (s : Situation) : Prop := 1 ≤ s.brojRadnika

def src (article : String) : Source :=
  { jurisdiction := .brcko
    rank := .law
    act := "Zakon o sigurnosti i zaštiti zdravlja radnika na radu"
    gazette := "Službeni glasnik Brčko distrikta BiH 20/13, 7/21"
    article := article }

/-- čl. 37 st. 3: the small employer that may do the work itself. -/
def smallEmployer : Exception Situation :=
  { source := src "čl. 37 st. 3"
    holds := fun s => s.djelatnostIzStava3 = true ∧ s.brojRadnika ≤ 20 ∧ s.poslodavacObucen = true }

/-- čl. 13 st. 1 tač. a. Condition: an employer. The exception of čl. 37 st. 3 is read into it, in the employer's favour. -/
def name : Norm Situation Organizacija :=
  { source := src "čl. 13 st. 1 tač. a"
    scope := poslodavac
    exceptions := [smallEmployer]
    deontic := .duty fun _ c => c.imenovanRadnik = true }

/-- čl. 37 st. 2. Condition: an employer. A worker or an authorised organisation, as it chooses. -/
def choose : Norm Situation Organizacija :=
  { source := src "čl. 37 st. 2"
    scope := poslodavac
    deontic := .permission fun _ c => c.imenovanRadnik = true ∨ c.ovlastenaOrganizacija = true }

/-- An employer with 50 workers in another activity. -/
def witness : Situation := { brojRadnika := 50, djelatnostIzStava3 := false, poslodavacObucen := false }

/-- It engages an authorised organisation and names no worker. -/
def organisationOnly : Organizacija := { imenovanRadnik := false, ovlastenaOrganizacija := true }

theorem clash (s : Situation) : Deontic.Clash name.deontic choose.deontic s :=
  ⟨organisationOnly, Or.inr rfl, by simp [organisationOnly]⟩

/-- One act, the same conditions, no clause on priority. -/
theorem unsettled : ¬ Settled name choose ∧ ¬ Settled choose name :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem name_witness : name.applies witness := by
  refine ⟨(by decide : 1 ≤ 50), ?_⟩
  intro e he
  simp only [name, List.mem_singleton] at he
  subst he
  simp [smallEmployer, witness]

/-- **The conflict.** The employer in `witness` engages an authorised organisation and names no worker. čl. 37 st. 2 leaves it that
choice; čl. 13 st. 1 tač. a, which binds every employer, forbids it, and čl. 37 st. 3 does not reach it. -/
theorem conflict : GenuineConflict name choose :=
  ⟨witness, ⟨name_witness, Norm.applies_of_no_exceptions rfl (by decide : 1 ≤ 50), clash witness⟩, unsettled⟩

/-- čl. 13 st. 1 tač. a read as a rule of form only: a worker, if the employer relies on one, is named in writing. -/
def formOnly : Norm Situation Organizacija :=
  { name with deontic := .duty fun _ c => c.ovlastenaOrganizacija = false → c.imenovanRadnik = true }

/-- Control: on that reading, which neither čl. 13 nor the fine of čl. 67 st. 1 tač. d writes, nothing collides. -/
theorem no_collision_if_form_only (s : Situation) : ¬ Collide formOnly choose s := by
  intro ⟨_, _, c, hp, hn⟩
  apply hn
  intro h
  cases hp with
  | inl h' => exact h'
  | inr h' => rw [h] at h'; cases h'

end BihLaw.Findings.Bih3730CrossCheck
