import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0701, cross-check (MH-1114)

Second formalization, written without reading `BihLaw.Findings.Bih0701` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07, 59/09) and
`corpus/canton-zenicko-dobojski/zakon-o-visokom-obrazovanju/` (12/22 with the later amendments applied, up to 19/26).

**State law.** čl. 18 st. 1, 3: the senate elects the rector of a public university and the director of a public college
by public competition. St. 5: "Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran."
čl. 65: not for theological faculties, schools and academies.

**Cantonal law.** čl. 58 st. 1: elected by the senate by public competition "na mandat od četiri godine, i može biti
ponovo izabran". St. 2: "Ista osoba se može imenovati na dva uzastopna mandata u istoj visokoškolskoj ustanovi."
čl. 157 st. 2: a mandate running when the law entered into force counts as the first. čl. 154 st. 1: not for theological
institutions.

**The collision.** The election, for a third consecutive mandate at the same institution, of the person in office.

**Readings.**

* Cantonal st. 2 is a limit: after st. 1 has already allowed re-election, a sentence allowing two consecutive mandates
  adds something only if it allows no more; čl. 157 st. 2, which says how to count the mandate already running, needs a
  number that can be used up. The text does not say 'najviše'.
* State st. 5 allows re-election without a number and sets no limit left for others to fill in. It regulates both the
  length of the mandate and its repetition, so a limit is not an unregulated question under čl. 63 st. 2.
* The limit binds consecutive mandates at one institution; a person who comes back after a break is not caught.

**Priority.** Two legal orders. State čl. 63 st. 1 has the cantonal laws brought into line with the state law; st. 2
leaves to them only "pitanja … koja nisu regulirana ovim zakonom". Cantonal čl. 155 applies the state law to "pitanja
koja nisu bliže uređena ovim zakonom", so it does not give way on a question it regulates itself. No reconciling rule
applies.
-/

namespace BihLaw.Findings.Bih0701CrossCheck

open BihLaw

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26, 19/26",
    article }

/-- The senate's decision on one applicant in a competition for rector or director. -/
structure Applicant where
  /-- the institution is in Zeničko-dobojski kanton -/
  inCanton : Bool
  /-- a public university or a public college -/
  publicInstitution : Bool
  /-- a theological faculty, school or academy -/
  theological : Bool
  /-- meets the conditions for the office (state čl. 18 st. 2, 4; cantonal čl. 57) and applied in the competition -/
  eligible : Bool
  /-- has held the office at this institution before -/
  heldBefore : Bool
  /-- in the unbroken series up to now: a mandate that was running when the cantonal law entered into force -/
  runningAtEntry : Bool
  /-- in the same unbroken series at this institution: mandates begun under the cantonal law -/
  mandatesSince : Nat
  deriving Repr, DecidableEq

/-- Consecutive mandates as cantonal čl. 157 st. 2 counts them: the one running at entry into force is the first. -/
def Applicant.consecutive (s : Applicant) : Nat := (if s.runningAtEntry then 1 else 0) + s.mandatesSince

structure Decision where
  elected : Bool
  mandateYears : Nat
  deriving Repr, DecidableEq

/-- čl. 18 st. 5 (with st. 1 to 4, čl. 65): a former or present rector or director of a public institution may be elected
again, for four years. -/
def stateReelection : Norm Applicant Decision :=
  { source := stateSrc "čl. 18 st. 5",
    scope := fun s => s.publicInstitution = true ∧ s.eligible = true ∧ s.heldBefore = true,
    exceptions := [{ source := stateSrc "čl. 65", holds := fun s => s.theological = true }],
    deontic := .permission fun _ d => d.elected = true ∧ d.mandateYears = 4 }

/-- čl. 58 st. 2 (with st. 1, čl. 157 st. 2, čl. 154): at a public institution in the canton, a person who has had two
consecutive mandates is not elected for the next one; every mandate is four years. -/
def cantonLimit : Norm Applicant Decision :=
  { source := cantonSrc "čl. 58 st. 2",
    scope := fun s => s.inCanton = true ∧ s.publicInstitution = true,
    exceptions := [{ source := cantonSrc "čl. 154 st. 1", holds := fun s => s.theological = true }],
    deontic := .duty fun s d => d.elected = true → d.mandateYears = 4 ∧ s.consecutive < 2 }

/-- Every eligible applicant with two or more consecutive mandates at the public institution. -/
theorem collide_of (s : Applicant) (hc : s.inCanton = true) (hp : s.publicInstitution = true)
    (ht : s.theological = false) (he : s.eligible = true) (hb : s.heldBefore = true) (hm : 2 ≤ s.consecutive) :
    Collide stateReelection cantonLimit s := by
  refine ⟨⟨⟨hp, he, hb⟩, ?_⟩, ⟨⟨hc, hp⟩, ?_⟩, ⟨true, 4⟩, ⟨rfl, rfl⟩, fun h => ?_⟩
  · intro e hm
    cases List.mem_singleton.1 hm
    show ¬ s.theological = true
    simp [ht]
  · intro e hm
    cases List.mem_singleton.1 hm
    show ¬ s.theological = true
    simp [ht]
  · exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le (h rfl).2 hm)

theorem unsettled : ¬ Settled stateReelection cantonLimit ∧ ¬ Settled cantonLimit stateReelection :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The rector of the public university in the canton at the end of the second consecutive mandate, both begun under the
cantonal law. -/
def witness : Applicant :=
  { inCanton := true, publicInstitution := true, theological := false, eligible := true, heldBefore := true,
    runningAtEntry := false, mandatesSince := 2 }

/-- A rector at the end of a second consecutive mandate applies again: čl. 18 st. 5 of the state law allows the senate to
elect them for four more years, čl. 58 st. 2 of the cantonal law does not. -/
theorem conflict : GenuineConflict stateReelection cantonLimit :=
  ⟨witness, collide_of witness rfl rfl rfl rfl rfl (by decide), unsettled⟩

end BihLaw.Findings.Bih0701CrossCheck
